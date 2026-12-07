# Padrões recomendados por stack

Use como cardápio na entrevista do `/devflow:init`. Adote o que o usuário escolher; não instale tudo de uma vez num projeto existente.

## .NET / C#

**verify.sh**
```bash
dotnet build --nologo -warnaserror
dotnet test --nologo --no-build --filter "Category!=Integration"
dotnet format --verify-no-changes --no-restore
```

**Qualidade estática**
- `Directory.Build.props` na raiz: `<Nullable>enable</Nullable>`, `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>`, `<AnalysisLevel>latest-recommended</AnalysisLevel>`, `<EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>`, `<ImplicitUsings>enable</ImplicitUsings>`.
- `.editorconfig` com convenções de nome e estilo (gere com `dotnet new editorconfig` e ajuste).
- Opcional: CSharpier como formatador (`dotnet tool install csharpier` no manifesto local); o hook de formatação o detecta sozinho.
- Gerenciamento central de pacotes: `Directory.Packages.props`.

**Testes**
- xUnit (ou NUnit), FluentAssertions/Shouldly, Bogus para dados, NSubstitute para fronteiras.
- Integração: `WebApplicationFactory` + Testcontainers (Postgres, RabbitMQ, Kafka, Redis reais).
- Arquitetura: NetArchTest ou ArchUnitNET (ex.: Domain não referencia Infrastructure).
- Mutação (CI noturno ou manual): Stryker.NET.
- Carga: k6. Microbenchmark: BenchmarkDotNet.
- Marque testes de integração com `[Trait("Category", "Integration")]` para o verify.sh rápido ignorá-los.

**Observabilidade / resiliência**: OpenTelemetry, Serilog ou logging estruturado nativo, Polly (via `Microsoft.Extensions.Http.Resilience`), health checks, .NET Aspire para orquestração local.

## Node / TypeScript

**verify.sh**
```bash
npx tsc --noEmit
npx vitest run --exclude "**/*.int.test.ts"
npx biome check .        # ou: npx eslint . && npx prettier --check .
```
Testes: Vitest, Testcontainers for Node, Playwright para e2e. Lint: Biome ou ESLint + Prettier. `"strict": true` no tsconfig.

## Python

**verify.sh**
```bash
ruff check .
ruff format --check .
mypy .
pytest -m "not integration" -q
```

## Godot (GDScript)

**verify.sh**
```bash
gdlint .                                  # gdtoolkit
godot --headless -s addons/gut/gut_cmdln.gd -gexit   # se usar GUT
```
Formatação: `gdformat` (o hook detecta). Testes: GUT ou gdUnit4.

## Unity (C#)

Testes via Unity Test Framework em modo batch:
```bash
"$UNITY_PATH" -batchmode -projectPath . -runTests -testPlatform EditMode -testResults results.xml
```
Analisadores Roslyn via `csc.rsp`/pacote. Mantenha lógica de jogo em classes C# puras testáveis fora de MonoBehaviours.

## Qualquer stack: CI recomendado (GitHub Actions)

- No PR: build, testes de unidade e integração, lint/format check, análise estática (SonarCloud grátis para repositório público), cobertura publicada.
- No merge para main: versionamento semântico, artefato/imagem publicado (GHCR), release com changelog.
- Agendado: testes de mutação, auditoria de dependências.
