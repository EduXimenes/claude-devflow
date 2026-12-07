---
name: init
description: Prepara um projeto (novo ou existente) para o workflow devflow - cria CLAUDE.md enxuto, docs/constitution.md com a barra de qualidade, estrutura de docs (specs, ADRs, arquitetura), .claude/verify.sh e regras de permissão.
disable-model-invocation: true
argument-hint: "[descrição curta do projeto]"
---

# devflow: inicializar projeto

Objetivo: deixar o projeto pronto para o fluxo spec → plano → tarefas → TDD → revisão, com o mínimo de texto em `CLAUDE.md` e o máximo de verificação automática.

Contexto informado pelo usuário: $ARGUMENTS

## 1. Diagnóstico (sem perguntar nada ainda)

- Detecte a stack pelos arquivos (`*.sln`/`*.csproj`, `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `project.godot`, `ProjectSettings/` do Unity).
- Veja se já existem: `CLAUDE.md`, `docs/`, `.editorconfig`, configuração de analisadores/lint, testes, CI (`.github/workflows/`), `.claude/settings.json`.
- Descubra os comandos reais de build, teste e lint (leia README, scripts, CI).
- Consulte [stacks.md](stacks.md) para os padrões recomendados da stack detectada.

## 2. Entrevista curta

Use AskUserQuestion (no máximo 4 perguntas, só o que não deu para descobrir):
- Idioma de documentação e de nomes no código (ex.: docs em pt-BR, código em inglês; ou tudo em inglês para portfólio internacional).
- Objetivo do projeto (portfólio, produto, estudo, jogo) e nível de rigor (protótipo / produção).
- Commits automáticos por tarefa durante `/devflow:implement`? (padrão: sim, local, nunca push)
- Ferramentas de qualidade a adotar agora (mostre as recomendadas de stacks.md e deixe o usuário escolher).

## 3. Arquivos a criar ou atualizar

Nunca sobrescreva arquivos existentes sem mostrar o diff e pedir confirmação.

1. `docs/constitution.md` a partir de [templates/constitution.md](templates/constitution.md): princípios, barra de qualidade e convenções do projeto. É o documento que todos os agentes leem.
2. `CLAUDE.md` a partir de [templates/CLAUDE.md](templates/CLAUDE.md). **Máximo de ~60 linhas.** Só o que o Claude não descobre lendo o código: comandos exatos, armadilhas, decisões fora do repo, ponteiro para a constitution. Não descreva a estrutura de pastas.
3. Estrutura de docs: `docs/specs/`, `docs/adr/` (com `0000-template.md` do skill adr se ainda não houver), `docs/architecture/`.
4. `.claude/verify.sh` a partir de [templates/verify.sh](templates/verify.sh), com os comandos da stack. Deve ser **rápido** (idealmente < 2 min): build + testes de unidade + verificação de formatação/lint. Testes lentos ficam no CI. Execute-o uma vez para provar que funciona.
5. `.claude/settings.json`: adicione regras `deny` para segredos (veja [templates/settings.json](templates/settings.json)), mesclando com o que já existir.
6. Ferramentas de qualidade escolhidas na entrevista (ex.: `.editorconfig`, `Directory.Build.props` com analisadores, configuração de lint). Rode o build depois de adicioná-las e trate os avisos que aparecerem, ou reporte quantos são.
7. `.gitignore`: garanta `CLAUDE.local.md` e `.claude/settings.local.json`.

## 4. Fechamento

Responda com: o que foi criado/alterado, saída resumida do `verify.sh`, e o próximo passo sugerido (`/devflow:architecture` para projeto novo, `/devflow:feature` para começar uma funcionalidade).
