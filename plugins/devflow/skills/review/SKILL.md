---
name: review
description: Revisão independente de uma feature antes do PR - spec-reviewer, quality-reviewer e (quando aplicável) security-reviewer em paralelo, consolidando os achados em review.md e propondo correções.
disable-model-invocation: true
argument-hint: "<NNN-slug> [branch-base]"
---

# devflow: review

Argumentos: $ARGUMENTS (pasta da feature; branch base opcional, padrão `main`).

Arquivos alterados em relação à base:
!`git diff --name-only "$(git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null || echo HEAD~1)" 2>/dev/null | head -n 100`

## 1. Revisores em paralelo

Dispare ao mesmo tempo, cada um com prompt autocontido (pasta da feature + lista de arquivos alterados):
- **spec-reviewer**: tudo da spec foi entregue e provado?
- **quality-reviewer**: design, robustez, testes, legibilidade, aderência à constitution.
- **security-reviewer**: somente se a mudança toca entrada externa (HTTP, filas, webhooks, arquivos), autenticação/autorização, dinheiro, ou dados pessoais.

Eles não viram a implementação sendo escrita, e é isso que torna a revisão útil. Não passe a eles a sua justificativa do código.

## 2. Consolidar

Escreva `docs/specs/<NNN-slug>/review.md` com:
- tabela de cobertura dos critérios (do spec-reviewer);
- achados deduplicados, ordenados por severidade, cada um com arquivo:linha e origem (qual revisor);
- sua avaliação de cada achado: **corrigir**, **discordo (motivo)** ou **fora de escopo (vira tarefa futura)**. Revisores às vezes erram; não corrija algo só porque foi apontado.

## 3. Correções

Mostre o resumo ao usuário e pergunte (AskUserQuestion) quais grupos corrigir agora: bloqueantes, importantes, sugestões. Corrija os escolhidos (com teste quando for bug), rode `bash .claude/verify.sh` e atualize `review.md`.

## 4. Pronto para PR

Quando não restarem bloqueantes:
- atualize o status da spec para "implementada";
- verifique se a documentação afetada (README, `docs/architecture/`, ADRs) precisa de ajuste;
- gere a descrição do PR: contexto (link da spec), o que mudou, como testar, decisões e riscos, evidências (saída dos testes).
- Lembre o usuário de que o push e o merge são dele.
