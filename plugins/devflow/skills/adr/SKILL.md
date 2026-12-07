---
name: adr
description: Registra uma decisão de arquitetura como ADR (formato MADR) em docs/adr/ - contexto, opções consideradas com prós e contras, decisão e consequências. Use quando uma decisão técnica for difícil de reverter ou quando alguém precisar entender depois por que algo foi feito assim.
argument-hint: "<decisão ou pergunta>"
---

# devflow: adr

Decisão: $ARGUMENTS

1. Numeração: maior `NNNN` em `docs/adr/` + 1 (comece em `0001`). Nome do arquivo: `NNNN-titulo-em-kebab-case.md`.
2. Se a decisão ainda não foi tomada, apresente 2 ou 3 opções com tradeoffs (peça ao subagente **architect** se o assunto for estrutural) e deixe o usuário escolher com AskUserQuestion.
3. Escreva com [template.md](template.md). Seja concreto: números, limites e consequências reais, não generalidades.
4. Se a decisão substitui um ADR anterior, marque o antigo como `Substituído por NNNN` e linke os dois.
5. Se existir `docs/architecture/README.md`, adicione o link na lista de decisões.
