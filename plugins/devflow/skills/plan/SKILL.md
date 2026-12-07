---
name: plan
description: Papel de Tech Lead - transforma uma spec aprovada em plan.md (abordagem, contratos, dados, estratégia de testes, riscos) e tasks.md (fatias verticais pequenas e testáveis), com revisão do arquiteto quando houver decisão estrutural.
disable-model-invocation: true
argument-hint: "<NNN-slug da feature>"
---

# devflow: plan (Tech Lead)

Feature: $ARGUMENTS (pasta `docs/specs/$ARGUMENTS/`; se o argumento estiver vazio ou incompleto, use a spec mais recente com status "aprovada" e confirme com o usuário).

## 1. Pré-condições

- `spec.md` existe e não tem "Perguntas em aberto" que bloqueiem o plano. Se tiver, resolva com o usuário primeiro (AskUserQuestion) e atualize a spec.

## 2. Plano e tarefas

Delegue ao subagente **tech-lead** com um prompt autocontido:
- caminho da pasta da feature;
- modelos a seguir: `${CLAUDE_SKILL_DIR}/templates/plan.md` e `${CLAUDE_SKILL_DIR}/templates/tasks.md` (passe os caminhos absolutos);
- lembrete de ler `docs/constitution.md`, `docs/architecture/` e `docs/adr/`.

## 3. Revisão de arquitetura (condicional)

Se o plano introduz componente novo, muda contrato público, adiciona dependência de infraestrutura ou toca em consistência de dados, peça ao subagente **architect** para revisar `plan.md` contra a arquitetura atual. Incorpore os ajustes no plano; se surgir decisão difícil de reverter, anote em "Decisões que merecem ADR".

## 4. Apresentar ao usuário

Mostre: abordagem em 3 a 5 linhas, lista de tarefas (só títulos), riscos e perguntas em aberto. Pergunte com AskUserQuestion:
- Aprovar o plano / ajustar algo / quebrar diferente.
- Para cada item de "Decisões que merecem ADR": registrar agora com `/devflow:adr`?

Depois de aprovado, atualize o status da spec para "aprovada" (se ainda não estiver) e indique o próximo passo: `/devflow:implement $ARGUMENTS` (de preferência em sessão nova).
