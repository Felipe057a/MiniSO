#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ISO="${1:-$PROJECT_DIR/dist/TerreoOS-x86_64.iso}"

if [[ ! -f "$ISO" ]]; then
  echo "ISO não encontrada: $ISO" >&2
  exit 1
fi

xorriso -indev "$ISO" -report_el_torito plain -report_system_area plain
python3 - "$PROJECT_DIR/rootfs/usr/local/bin/terreo-ai" <<'PY'
import sys
path = sys.argv[1]
compile(open(path).read(), path, "exec")
PY
sh -n "$PROJECT_DIR/hooks/1100-terreoos.hook.chroot"
sh -n "$PROJECT_DIR/rootfs/usr/local/bin/terreo-ollama-terminal"
bash -n "$PROJECT_DIR/build.sh"
