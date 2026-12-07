---
name: failure-drill
description: Exercício de falhas em um fluxo do sistema - mapeia modos de falha (dependência fora, mensagem duplicada, timeout, mensagem inválida, concorrência, crash no meio da operação), escreve testes que reproduzem os mais arriscados e documenta comportamento esperado vs. observado.
disable-model-invocation: true
argument-hint: "<fluxo ou componente>"
---

# devflow: failure-drill

Fluxo alvo: $ARGUMENTS

O objetivo é provar, com testes, o que acontece quando as coisas dão errado, e transformar "acho que funciona" em evidência.

## 1. Mapear (FMEA simplificado)

Leia o código do fluxo, a spec e o plano relacionados. Monte a tabela:

| # | Ponto | Modo de falha | Efeito esperado | Como detectamos | Mitigação existente | Risco (A/M/B) |
|---|---|---|---|---|---|---|

Considere sempre:
- dependência indisponível ou lenta (banco, broker, API externa) e timeouts;
- mensagem/requisição duplicada (idempotência) e fora de ordem;
- mensagem inválida que trava o consumidor (poison message) e esgotamento de retries (DLQ);
- crash entre duas operações (gravou no banco e não publicou; publicou e não gravou);
- concorrência (duas requisições iguais ao mesmo tempo, double spend);
- relógio/expiração, e dados no limite.

Mostre a tabela ao usuário e confirme quais cenários exercitar (padrão: todos os de risco Alto).

## 2. Reproduzir

Delegue ao subagente **qa-engineer** (modo caça a lacunas) a escrita dos testes dos cenários escolhidos, de preferência com dependências reais em container (Testcontainers), derrubando/pausando o container ou injetando falhas na fronteira. Rode os testes.

## 3. Registrar

Escreva `docs/resilience/<AAAA-MM-DD>-<fluxo>.md` com: tabela FMEA, cenários exercitados, resultado (passou / falhou / comportamento surpreendente) e, para cada falha real encontrada, a correção proposta. Para cada correção, sugira criar tarefa (ou spec) em vez de corrigir silenciosamente.

## 4. Aprendizado

Termine com 3 perguntas de entrevista que este drill prepara o usuário para responder, com a resposta curta baseada no que foi observado.
