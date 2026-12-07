#!/usr/bin/env bash
# PostToolUse (Edit|Write|MultiEdit): formata o arquivo editado com o formatador da stack
# e marca a sessão como "suja" para o Stop hook saber que precisa verificar.
# Nunca bloqueia: formatador ausente ou com erro é ignorado.
source "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
FILE="$(normalize_path "$(json_get "$INPUT" '.tool_input.file_path')")"
SESSION="$(json_get "$INPUT" '.session_id')"
PROJECT="${CLAUDE_PROJECT_DIR:-$(pwd)}"

[ -z "$FILE" ] || [ ! -f "$FILE" ] && exit 0

# Marca que houve edição nesta sessão (consumido por stop-verify.sh).
touch "$(state_dir)/dirty-${SESSION:-default}" 2>/dev/null

# Não formata documentação gerada pelo próprio workflow além do básico.
case "$FILE" in */node_modules/*|*/bin/*|*/obj/*|*/.git/*) exit 0 ;; esac

# 1) Override do projeto: .claude/format.sh <arquivo>
if [ -x "$PROJECT/.claude/format.sh" ]; then
  (cd "$PROJECT" && ./.claude/format.sh "$FILE") >/dev/null 2>&1
  exit 0
fi

run() {
  if command -v timeout >/dev/null 2>&1; then
    (cd "$PROJECT" && timeout 60 "$@") >/dev/null 2>&1 || true
  else
    (cd "$PROJECT" && "$@") >/dev/null 2>&1 || true   # macOS sem coreutils
  fi
}
has() { command -v "$1" >/dev/null 2>&1; }

case "$FILE" in
  *.cs)
    if [ -f "$PROJECT/.config/dotnet-tools.json" ] && grep -q '"csharpier"' "$PROJECT/.config/dotnet-tools.json" 2>/dev/null; then
      run dotnet csharpier format "$FILE"
    elif has dotnet; then
      # whitespace --folder não precisa compilar: rápido o suficiente para rodar a cada edição.
      run dotnet format whitespace . --folder --include "$FILE"
    fi
    ;;
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.css|*.scss|*.html|*.vue|*.svelte|*.yml|*.yaml)
    if [ -x "$PROJECT/node_modules/.bin/biome" ]; then run "$PROJECT/node_modules/.bin/biome" format --write "$FILE"
    elif [ -x "$PROJECT/node_modules/.bin/prettier" ]; then run "$PROJECT/node_modules/.bin/prettier" --write --ignore-unknown "$FILE"
    fi
    ;;
  *.py)
    if has ruff; then run ruff format "$FILE"; elif has black; then run black -q "$FILE"; fi
    ;;
  *.go)  has gofmt && run gofmt -w "$FILE" ;;
  *.rs)  has rustfmt && run rustfmt "$FILE" ;;
  *.gd)  has gdformat && run gdformat "$FILE" ;;
  *.sh)  has shfmt && run shfmt -w "$FILE" ;;
esac
exit 0
