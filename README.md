# devflow

Workflow de desenvolvimento assistido por IA para o Claude Code, agnóstico de stack.
Um plugin, instalado uma vez, que vale para todos os projetos.

**Ideia central:** a IA escreve rápido; o que garante qualidade é o processo em volta dela.
Spec antes de código, teste antes da implementação, revisão por quem não escreveu, e verificação automática que o modelo não consegue "esquecer".

```
/devflow:feature "descrição"
   │
   ├─ 1. spec        (PO)          → docs/specs/NNN-slug/spec.md        ── você aprova
   ├─ 2. plan        (Tech Lead    → plan.md + tasks.md                 ── você aprova
   │                  + Arquiteto)
   ├─ 3. implement   (QA escreve   → código + testes + commits por tarefa
   │                  os testes,     (verify.sh roda a cada turno)
   │                  dev implementa)
   ├─ 4. review      (3 revisores  → review.md
   │                  em paralelo)
   └─ 5. fechamento                → descrição do PR; push/merge é seu
```

## Exemplo de saída do `/devflow:architecture`

Diagramas escritos em Mermaid (versionados como texto, o GitHub renderiza) e exportados como imagem:

![Contêineres](docs/exemplos/img/c4-2-conteineres.svg)

![Fluxo de confirmação de pagamento](docs/exemplos/img/fluxo-confirmacao-pagamento.svg)

## Instalação

### Pelo GitHub (recomendado)

1. Suba esta pasta para um repositório seu, ex.: `github.com/<seu-usuario>/claude-devflow`.
2. No terminal:
   ```bash
   claude plugin marketplace add <seu-usuario>/claude-devflow
   claude plugin install devflow@edu-devflow
   ```
   O plugin fica ativo em todos os projetos (escopo de usuário). Para atualizar depois: `claude plugin marketplace update edu-devflow`.

### Local, para testar ou editar

```bash
claude plugin validate ./claude-devflow
claude plugin marketplace add ./claude-devflow
claude plugin install devflow@edu-devflow
```
Ou só numa sessão, sem instalar: `claude --plugin-dir ./claude-devflow/plugins/devflow`.
Depois de editar arquivos do plugin com a sessão aberta: `/reload-plugins`.

### Requisitos

- Claude Code atualizado.
- `bash` (no Windows, o Git Bash que vem com o Git for Windows).
- Node.js, só para renderizar diagramas (`npx` baixa o Mermaid CLI e um Chromium na primeira vez).
- `jq` ou Python são opcionais; os hooks funcionam sem eles.

## Comandos

| Comando | Papel | O que faz |
|---|---|---|
| `/devflow:init` | — | Prepara o projeto: `CLAUDE.md` enxuto, `docs/constitution.md`, pastas de docs, `.claude/verify.sh`, regras de permissão, ferramentas de qualidade da stack |
| `/devflow:architecture` | Arquiteto | C4 + fluxos + ER em `docs/architecture/`, renderizados como SVG/PNG, e ADRs das decisões |
| `/devflow:feature <descrição>` | Todos | Fluxo completo com portões de aprovação |
| `/devflow:spec <descrição>` | PO | Entrevista e escreve a spec com critérios de aceite Given/When/Then |
| `/devflow:plan <NNN-slug>` | Tech Lead | Plano técnico + tarefas em fatias verticais |
| `/devflow:implement <NNN-slug> [T3\|T3-T5\|all]` | QA + Dev | TDD por tarefa, verify, registro e commit |
| `/devflow:review <NNN-slug>` | Revisores | Revisão de spec, qualidade e segurança em paralelo; `review.md` |
| `/devflow:adr <decisão>` | Arquiteto | Registro de decisão (MADR) |
| `/devflow:diagram <o quê>` | — | Diagrama Mermaid renderizado em imagem |
| `/devflow:failure-drill <fluxo>` | QA | Mapeia modos de falha, escreve testes que os reproduzem, documenta |
| `/devflow:study <conceito>` | Mentor | Mini POC executável + experimentos de falha + exercícios + perguntas de entrevista |

`adr` e `diagram` também podem ser chamados pelo Claude sozinho quando fizer sentido. Os outros só rodam quando você digita o comando, e por isso não ocupam contexto nas sessões em que não são usados.

## Agentes

| Agente | Ferramentas | Por que é um subagente |
|---|---|---|
| `architect` | só leitura + web | Analisa e propõe opções sem "contaminar" a sessão principal com a leitura do código inteiro |
| `tech-lead` | leitura + escrita de docs | Quebra a spec em contexto limpo, sem o viés da conversa |
| `qa-engineer` | leitura, escrita, bash | Escreve os testes **sem ver a implementação**: testa a spec, não o código |
| `spec-reviewer` | só leitura | A spec foi entregue e provada? Ignora estilo |
| `quality-reviewer` | só leitura | Design, robustez, testes, legibilidade, com olhar de sênior |
| `security-reviewer` | só leitura | OWASP, webhooks, dinheiro, dados pessoais |

Por que o PO não é um subagente: ele precisa te entrevistar, e a entrevista acontece na conversa principal. Por isso o PO é o skill `spec`.

Os revisores são só leitura por configuração (`tools:`), não por pedido no prompt: o Claude Code impede que editem.

## Hooks (o que é garantido, não sugerido)

| Evento | Script | Efeito |
|---|---|---|
| Antes de Read/Edit/Write | `guard-secrets.sh` | Bloqueia `.env`, chaves, certificados, `secrets.json` etc. Exceções por projeto em `.claude/devflow-allow-secrets` |
| Depois de Edit/Write | `format-edited.sh` | Formata o arquivo com a ferramenta da stack (dotnet format/CSharpier, Biome/Prettier, Ruff, gofmt, rustfmt, gdformat). Override por projeto: `.claude/format.sh` |
| Ao encerrar o turno | `stop-verify.sh` | Se houve edição e o projeto tem `.claude/verify.sh`, roda; se falhar, o Claude volta a trabalhar com o erro em mãos |

Desligar a verificação temporariamente: `DEVFLOW_STOP_VERIFY=0 claude`.

## Estrutura que o workflow cria em cada projeto

```
CLAUDE.md                    # curto: comandos, armadilhas, ponteiro para a constitution
docs/
  constitution.md            # princípios e barra de qualidade (lida por todos os agentes)
  architecture/              # README + .mmd + img/*.svg
  adr/                       # NNNN-decisao.md
  specs/NNN-slug/            # spec.md, plan.md, tasks.md, review.md
  resilience/                # relatórios de failure drill
.claude/
  verify.sh                  # verificação rápida da stack
  settings.json              # deny para segredos, ask para push
```

## Customizar por projeto

O plugin cobre o desenvolvimento geral. Coisas específicas de um projeto ficam no próprio repositório e convivem com o plugin:
- agentes: `.claude/agents/<nome>.md` (ex.: um `game-designer` ou `balance-reviewer` num jogo);
- skills: `.claude/skills/<nome>/SKILL.md` (ex.: `/release`, `/gerar-sprite`);
- regras por pasta: `.claude/rules/*.md` com `paths:` (carregam só quando o Claude mexe naquela pasta).

## Boas práticas que guiaram o desenho

- `CLAUDE.md` só com o que o Claude não descobre lendo o código; regras sem exceção viram hook.
- Dar ao Claude uma verificação que retorna passa/falha (verify.sh + Stop hook).
- Spec escrita a partir de entrevista; implementação em sessão limpa a partir da spec.
- Revisor que não viu o código ser escrito, com instrução para ignorar estilo e não inventar problema.
- Spec-driven development (spec → plano → tarefas → código), na linha do GitHub Spec Kit, com menos agentes que o BMAD para não multiplicar coordenação.

Referência: [Claude Code — Best practices](https://code.claude.com/docs/en/best-practices.md).
