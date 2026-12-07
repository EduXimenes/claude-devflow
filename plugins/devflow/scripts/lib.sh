#!/usr/bin/env bash
# Funções compartilhadas pelos hooks do devflow.
# Funciona em Linux, macOS e Windows (Git Bash). jq é opcional.

# Lê um campo do JSON recebido no stdin do hook.
# Uso: json_get "$INPUT" '.tool_input.file_path'
json_get() {
  local json="$1" path="$2"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$json" | jq -r "$path // empty" 2>/dev/null
    return
  fi
  local py=""
  command -v python3 >/dev/null 2>&1 && py=python3
  [ -z "$py" ] && command -v python >/dev/null 2>&1 && py=python
  if [ -n "$py" ]; then
    printf '%s' "$json" | "$py" -c '
import json, sys
data = json.load(sys.stdin)
for key in sys.argv[1].lstrip(".").split("."):
    data = data.get(key) if isinstance(data, dict) else None
    if data is None:
        break
print("" if data is None else (str(data).lower() if isinstance(data, bool) else data))
' "$path" 2>/dev/null
    return
  fi
  # Último recurso: regex pela última chave do caminho (suficiente para campos string/bool simples).
  local key="${path##*.}"
  printf '%s' "$json" | tr -d '\n' \
    | sed -n "s/.*\"$key\"[[:space:]]*:[[:space:]]*\"\{0,1\}\([^\",}]*\)\"\{0,1\}.*/\1/p" \
    | head -n1 | sed 's/\\\\/\\/g'
}

# Normaliza caminho do Windows (C:\x\y) para o formato do Git Bash (/c/x/y) quando necessário.
normalize_path() {
  local p="$1"
  if [[ "$p" =~ ^[A-Za-z]:\\ ]] && command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$p"
  else
    printf '%s' "$p"
  fi
}

# Diretório de estado do plugin (marcadores entre hooks).
state_dir() {
  local d="${CLAUDE_PLUGIN_DATA:-${TMPDIR:-/tmp}/devflow}"
  mkdir -p "$d" 2>/dev/null
  printf '%s' "$d"
}
