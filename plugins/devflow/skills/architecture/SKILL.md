---
name: architecture
description: Desenha ou documenta a arquitetura de um sistema - entrevista sobre requisitos e restrições, analisa o código existente com o subagente architect, e produz docs/architecture/ com modelo C4 (contexto, contêineres, componentes), fluxos principais em diagramas de sequência renderizados como imagem, e ADRs das decisões-chave.
disable-model-invocation: true
argument-hint: "[sistema ou parte do sistema]"
---

# devflow: architecture

Escopo: $ARGUMENTS (vazio = o sistema inteiro).

## 1. Entender

- **Projeto existente**: delegue ao subagente **architect** uma análise do código e dos docs atuais (componentes, dependências, fluxos principais, dívidas e riscos). Use o resultado como base; não reescreva o que já está bom.
- **Projeto novo**: entreviste o usuário com AskUserQuestion (rodadas de até 4 perguntas, sempre com opção recomendada):
  - objetivo do sistema, usuários e sistemas externos;
  - requisitos de qualidade que mandam no design (disponibilidade, latência, consistência, volume, segurança, custo, simplicidade de operação);
  - restrições (stack, orçamento, ferramentas gratuitas, prazo, time);
  - integrações (síncronas, assíncronas, webhooks) e dados principais.

## 2. Decidir

Para as 2 a 4 decisões estruturais mais importantes (ex.: monólito modular ou serviços; banco; mensageria; estilo de API; padrão de consistência), peça ao **architect** opções com tradeoffs e uma recomendação. Leve as decisões ao usuário com AskUserQuestion. Cada decisão aceita vira um ADR (siga `${CLAUDE_SKILL_DIR}/../adr/SKILL.md`).

## 3. Documentar em `docs/architecture/`

| Arquivo | Conteúdo |
|---|---|
| `README.md` | Visão geral em uma página: objetivo, requisitos de qualidade, decisões (links para ADRs), índice dos diagramas com as imagens embutidas |
| `c4-1-contexto.mmd` | Sistema, usuários e sistemas externos |
| `c4-2-conteineres.mmd` | Aplicações, bancos, filas e como se comunicam (protocolo em cada seta) |
| `c4-3-componentes-<conteiner>.mmd` | Só para os contêineres com lógica relevante |
| `fluxo-<nome>.mmd` | Diagramas de sequência dos 2 ou 3 fluxos mais importantes, incluindo um caminho de falha |
| `dados.mmd` | Diagrama ER, quando houver persistência relevante |

Siga as convenções de diagrama em `${CLAUDE_SKILL_DIR}/../diagram/conventions.md` e renderize todos com:

```bash
bash "${CLAUDE_SKILL_DIR}/../diagram/scripts/render.sh" docs/architecture
```

O script gera `docs/architecture/img/*.svg` (e `.png` com `--png`). No `README.md`, embuta as imagens (`![Contêineres](img/c4-2-conteineres.svg)`) e também o bloco ```mermaid do diagrama, que o GitHub renderiza sozinho.

Depois de renderizar, abra pelo menos o SVG de contêineres com a ferramenta Read para conferir se ficou legível (setas cruzando demais, textos cortados). Ajuste e renderize de novo se precisar.

## 4. Fechamento

Liste os arquivos gerados, os ADRs criados e os riscos em aberto. Sugira o próximo passo (normalmente `/devflow:feature` para a primeira funcionalidade, começando por um walking skeleton).
