#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
CONFIG_DIR="$BUILD_DIR/config"
DIST_DIR="$PROJECT_DIR/dist"
CACHE_DIR="$BUILD_DIR/cache"
OLLAMA_VERSION="v0.9.6"
OLLAMA_ARCHIVE="$CACHE_DIR/ollama-linux-amd64.tgz"
OLLAMA_ROOT="$CACHE_DIR/ollama-$OLLAMA_VERSION"
MODEL="${TERREO_MODEL:-smollm2:135m}"
INCLUDE_MODEL="${INCLUDE_MODEL:-1}"

mkdir -p "$BUILD_DIR" "$DIST_DIR" "$CACHE_DIR"

if [[ ! -f "$CONFIG_DIR/common" ]]; then
  (
    cd "$BUILD_DIR"
    lb config \
      --architectures amd64 \
      --binary-images iso-hybrid \
      --bootloaders syslinux,grub-efi \
      --debian-installer none \
      --distribution trixie \
      --archive-areas main \
      --mirror-bootstrap http://deb.debian.org/debian \
      --mirror-chroot http://deb.debian.org/debian \
      --mirror-binary http://deb.debian.org/debian \
      --apt-recommends false \
      --cache-packages false \
      --linux-packages linux-image \
      --initramfs live-boot \
      --initsystem systemd \
      --bootappend-live 'boot=live components noswap' \
      --iso-volume TerreoOS \
      --iso-application TerreoOS \
      --iso-publisher TerreoOS \
      --iso-preparer TerreoOS \
      --source false \
      --firmware-chroot true \
      --firmware-binary true \
      --memtest none
  )
fi

mkdir -p "$CONFIG_DIR/package-lists" "$CONFIG_DIR/hooks/live" "$CONFIG_DIR/includes.chroot_after_packages"
cp "$PROJECT_DIR/package-lists/terreo.list.chroot" "$CONFIG_DIR/package-lists/"
cp "$PROJECT_DIR/hooks/1100-terreoos.hook.chroot" "$CONFIG_DIR/hooks/live/"
chmod +x "$CONFIG_DIR/hooks/live/1100-terreoos.hook.chroot"

rm -rf "$CONFIG_DIR/includes.chroot_after_packages"
mkdir -p "$CONFIG_DIR/includes.chroot_after_packages"
cp -a "$PROJECT_DIR/rootfs/." "$CONFIG_DIR/includes.chroot_after_packages/"
chmod +x "$CONFIG_DIR/includes.chroot_after_packages/usr/local/bin/terreo-ai"
chmod +x "$CONFIG_DIR/includes.chroot_after_packages/usr/local/bin/terreo-ollama-terminal"

if [[ ! -x "$OLLAMA_ROOT/bin/ollama" ]]; then
  if [[ ! -f "$OLLAMA_ARCHIVE" ]]; then
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT
    if command -v gh >/dev/null 2>&1; then
      gh release download "$OLLAMA_VERSION" --repo ollama/ollama --pattern ollama-linux-amd64.tgz --dir "$TMP_DIR"
    else
      curl -fL "https://github.com/ollama/ollama/releases/download/$OLLAMA_VERSION/ollama-linux-amd64.tgz" -o "$TMP_DIR/ollama-linux-amd64.tgz"
    fi
    mv "$TMP_DIR/ollama-linux-amd64.tgz" "$OLLAMA_ARCHIVE"
    rm -rf "$TMP_DIR"
    trap - EXIT
  fi
  rm -rf "$OLLAMA_ROOT"
  mkdir -p "$OLLAMA_ROOT"
  tar -xzf "$OLLAMA_ARCHIVE" -C "$OLLAMA_ROOT" --wildcards './bin/ollama' './lib/ollama/libggml-base.so' './lib/ollama/libggml-cpu-*.so'
fi

install -m 0755 "$OLLAMA_ROOT/bin/ollama" "$CONFIG_DIR/includes.chroot_after_packages/usr/local/bin/ollama"
mkdir -p "$CONFIG_DIR/includes.chroot_after_packages/usr/local/lib"
rm -rf "$CONFIG_DIR/includes.chroot_after_packages/usr/local/lib/ollama"
cp -a "$OLLAMA_ROOT/lib/ollama" "$CONFIG_DIR/includes.chroot_after_packages/usr/local/lib/"

if [[ "$INCLUDE_MODEL" == "1" ]]; then
  MODEL_HOME="$BUILD_DIR/ollama-home"
  mkdir -p "$MODEL_HOME"
  export HOME="$MODEL_HOME"
  export OLLAMA_HOST="127.0.0.1:11434"
  "$OLLAMA_ROOT/bin/ollama" serve >"$BUILD_DIR/ollama-server.log" 2>&1 &
  SERVER_PID=$!
  cleanup_server() {
    kill "$SERVER_PID" 2>/dev/null || true
  }
  trap cleanup_server EXIT
  for _ in $(seq 1 30); do
    if curl -fsS "http://127.0.0.1:11434/api/tags" >/dev/null 2>&1; then
      break
    fi
    sleep 1
  done
  "$OLLAMA_ROOT/bin/ollama" pull "$MODEL"
  kill "$SERVER_PID" 2>/dev/null || true
  wait "$SERVER_PID" 2>/dev/null || true
  trap - EXIT
  mkdir -p "$CONFIG_DIR/includes.chroot_after_packages/var/lib/ollama/.ollama"
  cp -a "$MODEL_HOME/.ollama/models" "$CONFIG_DIR/includes.chroot_after_packages/var/lib/ollama/.ollama/"
fi

if [[ $EUID -eq 0 ]]; then
  (cd "$BUILD_DIR" && lb build)
else
  (cd "$BUILD_DIR" && sudo lb build)
fi

ISO="$(find "$BUILD_DIR" -maxdepth 2 -name '*.iso' -print -quit)"
if [[ -z "$ISO" ]]; then
  echo "ISO não encontrada em $BUILD_DIR" >&2
  exit 1
fi
cp "$ISO" "$DIST_DIR/TerreoOS-x86_64.iso"
ls -lh "$DIST_DIR/TerreoOS-x86_64.iso"
