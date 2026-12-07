# <Nome do projeto>

Princípios, barra de qualidade e convenções: @docs/constitution.md

## Comandos
- Verificação rápida (o mesmo que o hook roda): `bash .claude/verify.sh`
- Build: `<comando>`
- Um arquivo/classe de teste: `<comando com filtro>`
- Testes de integração (precisam de Docker): `<comando>`
- Rodar localmente: `<comando>`

## Armadilhas
- <ex.: testes de integração precisam do Docker rodando>
- <ex.: src/Legacy ainda é usado, mas não copie os padrões dele>

## Fluxo
- Features seguem `/devflow:feature`: spec em `docs/specs/`, plano e tarefas na mesma pasta.
- Decisões de arquitetura: `docs/adr/`. Diagramas: `docs/architecture/`.
