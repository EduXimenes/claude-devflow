---
name: implement
description: Executa as tarefas de docs/specs/NNN-slug/tasks.md uma a uma em TDD - o qa-engineer escreve os testes que falham, a sessão implementa o mínimo para passar, refatora, roda o verify e registra o progresso (com commit por tarefa se a constitution permitir).
disable-model-invocation: true
argument-hint: "<NNN-slug> [T3 | T3-T5 | all]"
---

# devflow: implement

Argumentos: $ARGUMENTS
- Primeiro argumento: pasta da feature em `docs/specs/`.
- Segundo (opcional): `T3`, um intervalo `T3-T5`, ou `all`. Padrão: a próxima tarefa não marcada.

Estado atual do repositório:
!`git status --short 2>/dev/null | head -n 20`

## Antes de começar

- Leia `spec.md`, `plan.md`, `tasks.md` e `docs/constitution.md`.
- Se houver alterações não commitadas que não são desta feature, pare e pergunte ao usuário.
- Se não estiver numa branch de feature, sugira criar `feat/<NNN-slug>` (pergunte antes).
- Crie uma tarefa no task list para cada tarefa selecionada, para o usuário acompanhar.

## Ciclo por tarefa

1. **Red — testes primeiro.** Delegue ao subagente **qa-engineer** (modo testes primeiro) com: caminho da feature, ID e texto da tarefa, critérios de aceite cobertos. Confira o resultado: os testes existem e falham pelo motivo certo. Se um teste estiver errado em relação à spec, corrija com o qa-engineer, não "ajuste" o teste para passar depois.
2. **Green — implementação mínima.** Implemente o necessário para os testes passarem, seguindo o plano e os padrões existentes. Não adicione comportamento que nenhum teste ou critério pede.
3. **Refactor.** Com tudo verde, melhore nomes, remova duplicação e ajuste o design, mantendo os testes verdes.
4. **Verificação.** Rode `bash .claude/verify.sh` (e os testes de integração da tarefa, se houver). Mostre o comando e a saída resumida como evidência.
5. **Registro.** Marque a tarefa como `[x]` em `tasks.md` e acrescente uma linha em "Registro" (tarefa, resumo, desvios do plano).
6. **Commit** (se a constitution permitir): `git add` apenas dos arquivos da tarefa e commit em Conventional Commits, ex.: `feat(cobranca): cria cobrança Pix estática (T2)`. Nunca faça push.

## Desvios

- Se o plano se mostrar errado ou incompleto, **pare**, explique o problema e proponha a alteração em `plan.md`/`tasks.md` antes de seguir.
- Se descobrir uma decisão de arquitetura não prevista, sugira `/devflow:adr`.
- Se uma tarefa crescer demais (diff muito acima de ~300 linhas), proponha quebrá-la.

## Fechamento

Ao terminar as tarefas selecionadas: resumo do que foi feito, tarefas restantes e, se todas estiverem concluídas, o próximo passo `/devflow:review <NNN-slug>`.
