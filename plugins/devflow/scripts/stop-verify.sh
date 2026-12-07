#!/usr/bin/env bash
# Stop: se o Claude editou arquivos nesta sessão e o projeto tem .claude/verify.sh,
# roda a verificação. Se falhar, exit 2 devolve o erro ao Claude e ele continua corrigindo.
# Desligar: DEVFLOW_STOP_VERIFY=0 no ambiente, ou remover .claude/verify.sh.
source "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
SESSION="$(json_get "$INPUT" '.session_id')"
PROJECT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
MARKER="$(state_dir)/dirty-${SESSION:-default}"
VERIFY="$PROJECT/.claude/verify.sh"

[ "${DEVFLOW_STOP_VERIFY:-1}" = "0" ] && exit 0
[ -f "$MARKER" ] || exit 0          # nada foi editado neste turno: não gasta tempo
[ -f "$VERIFY" ] || { rm -f "$MARKER"; exit 0; }

LOG="$(state_dir)/verify-${SESSION:-default}.log"
if (cd "$PROJECT" && bash "$VERIFY") >"$LOG" 2>&1; then
  rm -f "$MARKER"
  exit 0
fi

{
  echo "devflow: .claude/verify.sh falhou. Corrija antes de encerrar (últimas linhas abaixo; log completo em $LOG)."
  echo "Se a falha não tiver relação com a sua mudança, explique isso ao usuário em vez de mascarar o problema."
  echo "-----"
  tail -n 60 "$LOG"
} >&2
exit 2
