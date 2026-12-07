---
name: feature
description: Fluxo completo de uma funcionalidade com portões de aprovação humana - spec (PO) → plano e tarefas (Tech Lead + Arquiteto) → implementação em TDD (QA + dev) → revisão independente → pronto para PR.
disable-model-invocation: true
argument-hint: "<descrição da funcionalidade>"
---

# devflow: feature

Funcionalidade pedida: $ARGUMENTS

Este skill encadeia os outros skills do devflow. Siga as instruções de cada etapa lendo o SKILL.md correspondente na pasta irmã:
- `${CLAUDE_SKILL_DIR}/../spec/SKILL.md`
- `${CLAUDE_SKILL_DIR}/../plan/SKILL.md`
- `${CLAUDE_SKILL_DIR}/../implement/SKILL.md`
- `${CLAUDE_SKILL_DIR}/../review/SKILL.md`

Crie no task list as etapas abaixo e atualize conforme avança.

## Etapas e portões

| # | Etapa | Papel | Saída | Portão |
|---|---|---|---|---|
| 1 | Spec | PO (você, entrevistando) | `spec.md` | usuário aprova a spec |
| 2 | Plano | tech-lead + architect | `plan.md`, `tasks.md` | usuário aprova o plano |
| 3 | Implementação | qa-engineer + você (TDD) | código, testes, commits | verify verde em cada tarefa |
| 4 | Revisão | spec/quality/security reviewers | `review.md` | nenhum bloqueante |
| 5 | Fechamento | você | descrição de PR, docs atualizadas | usuário faz push/merge |

Regras dos portões:
- Nunca avance de etapa sem a aprovação explícita do usuário nos portões 1 e 2 (AskUserQuestion).
- Se o usuário pedir modo direto ("pode seguir sem perguntar"), continue até o fim, mas pare em qualquer decisão difícil de reverter.

## Contexto entre etapas

Cada etapa grava seus artefatos em `docs/specs/NNN-slug/`, então o trabalho pode ser retomado em outra sessão. Ao fim da etapa 2, ofereça ao usuário seguir na mesma sessão ou recomeçar limpo (`/clear` e `/devflow:implement NNN-slug all`). Para features grandes, recomende a sessão limpa.

## Tamanho da feature

Se, durante a spec, a feature se mostrar grande demais (mais de ~10 tarefas ou várias capacidades independentes), proponha dividi-la em specs menores e entregue uma por vez.
