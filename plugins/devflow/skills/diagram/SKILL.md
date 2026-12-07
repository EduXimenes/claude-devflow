---
name: diagram
description: Cria ou atualiza um diagrama de software em Mermaid (C4, sequência, estados, ER, fluxo) e renderiza como imagem SVG/PNG. Use quando precisar explicar arquitetura, um fluxo entre componentes, um ciclo de vida de estados ou um modelo de dados.
argument-hint: "<o que diagramar> [--png]"
---

# devflow: diagram

Pedido: $ARGUMENTS

1. Escolha o tipo certo:
   - estrutura do sistema → C4 (contexto, contêineres ou componentes);
   - interação no tempo entre partes → `sequenceDiagram`;
   - ciclo de vida de uma entidade → `stateDiagram-v2`;
   - dados → `erDiagram`;
   - processo/decisão → `flowchart`.
2. Escreva o arquivo `.mmd` em `docs/architecture/` (ou onde o usuário indicar), seguindo [conventions.md](conventions.md).
3. Renderize:
   ```bash
   bash "${CLAUDE_SKILL_DIR}/scripts/render.sh" <arquivo.mmd ou pasta> [--png]
   ```
   A primeira execução baixa o Mermaid CLI via npx (precisa de Node.js). As imagens vão para `img/` ao lado do arquivo.
4. Abra a imagem gerada com a ferramenta Read e confira a legibilidade. Ajuste e renderize de novo se precisar.
5. Se existir um `README.md` na mesma pasta, atualize o índice com a imagem e o bloco ```mermaid.
