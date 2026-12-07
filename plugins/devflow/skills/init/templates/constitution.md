# Constitution — <nome do projeto>

> Princípios e barra de qualidade deste projeto. Todos os agentes do devflow leem este arquivo.
> Mantenha curto. Mude por PR, como código.

## Contexto

- **O que é**: <uma frase>
- **Objetivo**: <portfólio | produto | estudo | jogo>
- **Rigor**: <protótipo | produção>
- **Idioma**: documentação em <pt-BR>; código (nomes, comentários, commits) em <inglês>.

## Princípios

1. **Spec antes de código.** Toda feature nasce em `docs/specs/NNN-slug/spec.md` com critérios de aceite verificáveis.
2. **Teste antes da implementação.** Cada critério de aceite tem um teste que falhou antes de passar.
3. **Simplicidade.** A solução mais simples que atende aos requisitos atuais. Abstração só com dois usos reais ou um motivo registrado em ADR.
4. **Decisões registradas.** Decisões difíceis de reverter viram ADR em `docs/adr/`.
5. **Pronto = verificado.** `.claude/verify.sh` verde, revisão feita, documentação afetada atualizada.

## Arquitetura

- Estilo: <ex.: hexagonal (ports & adapters); domínio sem dependência de infraestrutura>
- Regras verificadas por teste de arquitetura: <ex.: Domain não referencia Infrastructure>
- Integrações externas sempre atrás de uma porta (interface) com adapter substituível.

## Barra de qualidade

- Build sem warnings (warnings como erro).
- Formatação e lint automáticos; nada de discussão de estilo em revisão.
- Testes: unidade para regras de domínio; integração com dependências reais (containers) para persistência, mensageria e HTTP; nomes que descrevem comportamento.
- Cobertura não é meta; critérios de aceite e cenários de falha cobertos são.
- Erros: <ex.: Result/exceções de domínio; ProblemDetails na API; nunca engolir exceção>.
- Logs estruturados, sem dados sensíveis. Traces/métricas em operações de I/O.
- Segurança: entrada externa sempre validada; segredos fora do repositório.

## Fluxo de trabalho

- Commits: Conventional Commits, um por tarefa. Commit automático pelo agente: <sim | não>. Push e merge: sempre o humano.
- Branches: `feat/NNN-slug`, `fix/...`.
- Revisão: spec-reviewer + quality-reviewer em toda feature; security-reviewer quando tocar entrada externa, autenticação, dinheiro ou dados pessoais.

## Fora de escopo / proibido

- <ex.: não usar biblioteca X; não editar código gerado em src/Generated>
