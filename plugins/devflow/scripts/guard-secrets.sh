#!/usr/bin/env bash
# PreToolUse (Read|Edit|Write|MultiEdit): bloqueia acesso a arquivos de segredo.
# Exit 2 = bloqueia e devolve a mensagem do stderr ao Claude.
source "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
FILE="$(normalize_path "$(json_get "$INPUT" '.tool_input.file_path')")"
[ -z "$FILE" ] && exit 0

NAME="${FILE##*[/\\]}"   # aceita separador / e \ (caminho do Windows sem cygpath)
NAME_LC="$(printf '%s' "$NAME" | tr '[:upper:]' '[:lower:]')"

# Exemplos/templates são permitidos.
case "$NAME_LC" in
  *.example|*.sample|*.template|*.dist|.env.example|.env.sample) exit 0 ;;
esac

blocked=0
case "$NAME_LC" in
  .env|.env.*|*.pfx|*.p12|*.pem|*.key|*.jks|*.keystore) blocked=1 ;;
  id_rsa|id_rsa.*|id_ed25519|id_ed25519.*|id_ecdsa|id_ecdsa.*) blocked=1 ;;
  secrets.json|secrets.*.json|credentials.json|*.secrets.json) blocked=1 ;;
  appsettings.*.local.json|local.settings.json) blocked=1 ;;
  *.tfstate|*.tfstate.backup|.npmrc|.pypirc|.netrc) blocked=1 ;;
esac

# Permite liberar caminhos específicos por projeto: .claude/devflow-allow-secrets (um glob por linha).
ALLOW_FILE="${CLAUDE_PROJECT_DIR:-.}/.claude/devflow-allow-secrets"
if [ "$blocked" -eq 1 ] && [ -f "$ALLOW_FILE" ]; then
  while IFS= read -r pattern; do
    [ -z "$pattern" ] && continue
    case "$pattern" in \#*) continue ;; esac
    # shellcheck disable=SC2053
    if [[ "$FILE" == $pattern || "$NAME" == $pattern ]]; then blocked=0; break; fi
  done < "$ALLOW_FILE"
fi

if [ "$blocked" -eq 1 ]; then
  echo "devflow: acesso bloqueado a '$NAME' (arquivo de segredo/credencial). Use um arquivo .example ou peça ao usuário o valor necessário. Para liberar, o usuário pode adicionar o caminho em .claude/devflow-allow-secrets." >&2
  exit 2
fi
exit 0
