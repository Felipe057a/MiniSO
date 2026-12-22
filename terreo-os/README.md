# TerreoOS

TerreoOS é uma distribuição Linux live enxuta para x86_64, baseada no Debian 13, com interface Xfce personalizada, painel vertical à esquerda, wallpaper próprio e integração local com IA.

## Recursos

- Base Debian 13 live com kernel x86_64
- Xfce com painel lateral, ícones grandes e visual escuro
- Ollama 0.9.6 com somente os runners CPU
- Modelo Smollm2 135M incluído por padrão
- Aplicativo Terreo AI em GTK para conversar com modelos locais
- Gerenciador de modelos Ollama no menu de aplicativos
- Wallpaper SVG e ícone próprios
- Build reproduzível com live-build

## Build

Instale as ferramentas de build em um sistema Debian:

```bash
sudo apt-get update
sudo apt-get install live-build xorriso debootstrap qemu-system-x86 ovmf curl git
```

Gere a ISO com o modelo Smollm2 incluído:

```bash
./build.sh
```

Para gerar uma ISO ainda menor, sem modelo de IA:

```bash
INCLUDE_MODEL=0 ./build.sh
```

A ISO será criada em `dist/TerreoOS-x86_64.iso`.

## Uso

Inicie o computador a partir da ISO. O sistema entra automaticamente no desktop Xfce. Abra **Terreo AI** no painel lateral para conversar com o modelo local. O serviço Ollama fica disponível apenas no loopback local.

Para usar outro modelo:

```bash
ollama pull <modelo>
```

## Validação

```bash
./test.sh
```

Para testar em QEMU:

```bash
qemu-system-x86_64 -m 2048 -cdrom dist/TerreoOS-x86_64.iso -boot d
```

## Escopo atual

Esta versão é uma ISO live para teste e uso direto. Não inclui instalador gráfico para gravar o sistema em disco. O Smollm2 é um modelo pequeno para testes locais e não substitui modelos maiores para tarefas complexas.
