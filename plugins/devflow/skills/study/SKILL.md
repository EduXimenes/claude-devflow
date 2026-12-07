---
name: study
description: Modo estudo - transforma um conceito técnico (ex.: outbox, idempotência, saga, circuit breaker, CQRS, pipeline de CI) em uma mini POC isolada e executável, com explicação, experimentos de falha, exercícios para reimplementar do zero e perguntas de entrevista.
disable-model-invocation: true
argument-hint: "<conceito> [stack]"
---

# devflow: study

Conceito: $ARGUMENTS

O objetivo não é entregar código pronto: é o usuário entender o conceito a ponto de reescrevê-lo sozinho e defendê-lo numa entrevista.

## 1. Combinar

Pergunte com AskUserQuestion (uma rodada):
- stack da POC (padrão: a do projeto atual, ou .NET);
- profundidade: visão geral (30 min) / prática (2 h) / profunda (com falhas e medição);
- onde criar: `estudos/<slug>/` neste repositório (adicionando `estudos/` ao `.gitignore` se o usuário quiser) ou uma pasta fora do projeto.

## 2. Criar a POC

Estrutura em `estudos/<slug>/`:
- `README.md`:
  - o problema que o conceito resolve, com um exemplo concreto de quando dá errado sem ele;
  - como funciona, com um diagrama Mermaid (renderize com `bash "${CLAUDE_SKILL_DIR}/../diagram/scripts/render.sh" <pasta>`);
  - tradeoffs e quando **não** usar;
  - como rodar a POC (um comando; dependências via `docker compose` se precisar).
- Código mínimo e executável que demonstra o conceito, sem frameworks além do necessário. Comente o **porquê** das partes centrais, não o quê.
- `EXPERIMENTOS.md`: 3 a 5 experimentos que quebram a POC de propósito (derrubar um container, duplicar uma mensagem, matar o processo no meio). Para cada um: o comando, o que observar e o que isso ensina.
- `EXERCICIOS.md`:
  - "Reimplemente do zero": passos sem código, com critérios para saber se acertou;
  - 2 variações para o usuário implementar sozinho;
  - 5 perguntas de entrevista, com a resposta dentro de `<details>`.

Rode a POC e mostre a saída antes de entregar.

## 3. Fechamento

Explique o conceito em 5 linhas, aponte por onde começar (`README.md`, depois `EXPERIMENTOS.md`) e sugira em que parte do projeto real o conceito se aplica.
