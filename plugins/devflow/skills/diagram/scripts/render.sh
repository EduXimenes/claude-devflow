#!/usr/bin/env bash
# Renderiza diagramas Mermaid (.mmd) em SVG (e PNG com --png).
# Uso: render.sh <arquivo.mmd | pasta> [--png]
# Saída: <pasta do arquivo>/img/<nome>.svg
# Requer Node.js. Usa mmdc se instalado; senão, npx @mermaid-js/mermaid-cli (baixa na primeira vez).
set -uo pipefail

TARGET="${1:-}"
PNG=0
[ "${2:-}" = "--png" ] && PNG=1
if [ -z "$TARGET" ]; then
  echo "uso: render.sh <arquivo.mmd | pasta> [--png]" >&2
  exit 1
fi

if command -v mmdc >/dev/null 2>&1; then
  MMDC=(mmdc)
elif command -v npx >/dev/null 2>&1; then
  MMDC=(npx -y @mermaid-js/mermaid-cli)
else
  echo "render.sh: Node.js não encontrado. Instale o Node (https://nodejs.org) ou o mermaid-cli (npm i -g @mermaid-js/mermaid-cli)." >&2
  exit 1
fi

# Configuração do Puppeteer: necessária quando roda como root/em container (sandbox do Chromium).
PUPPETEER_CFG="$(mktemp 2>/dev/null || echo /tmp/devflow-puppeteer.json)"
echo '{ "args": ["--no-sandbox", "--disable-setuid-sandbox"] }' > "$PUPPETEER_CFG"

render_one() {
  local src="$1" dir name out
  dir="$(dirname "$src")"
  name="$(basename "$src" .mmd)"
  mkdir -p "$dir/img"
  out="$dir/img/$name.svg"
  if "${MMDC[@]}" -q -i "$src" -o "$out" -b transparent -p "$PUPPETEER_CFG" >/dev/null 2>&1 \
     || "${MMDC[@]}" -i "$src" -o "$out" -b transparent -p "$PUPPETEER_CFG"; then
    echo "ok   $out"
  else
    echo "ERRO $src (verifique a sintaxe em https://mermaid.live)" >&2
    return 1
  fi
  if [ "$PNG" -eq 1 ]; then
    "${MMDC[@]}" -q -i "$src" -o "$dir/img/$name.png" -b white -s 2 -p "$PUPPETEER_CFG" >/dev/null 2>&1 \
      && echo "ok   $dir/img/$name.png"
  fi
}

status=0
if [ -d "$TARGET" ]; then
  found=0
  while IFS= read -r -d '' f; do
    found=1
    render_one "$f" || status=1
  done < <(find "$TARGET" -maxdepth 1 -name '*.mmd' -print0 | sort -z)
  [ "$found" -eq 0 ] && echo "nenhum .mmd em $TARGET" >&2
else
  render_one "$TARGET" || status=1
fi
rm -f "$PUPPETEER_CFG"
exit "$status"
