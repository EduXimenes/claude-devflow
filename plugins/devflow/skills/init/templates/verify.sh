#!/usr/bin/env bash
# Verificação rápida do projeto. Rodada pelo hook Stop do devflow sempre que o Claude
# edita arquivos, e por você a qualquer momento. Mantenha abaixo de ~2 minutos:
# testes lentos (integração, e2e, mutação) ficam no CI.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n==> %s\n' "$1"; }

# Substitua pelos comandos da stack (veja exemplos no skill init/stacks.md).
step "build"
# dotnet build --nologo -warnaserror

step "testes de unidade"
# dotnet test --nologo --no-build --filter "Category!=Integration"

step "formatação / lint"
# dotnet format --verify-no-changes --no-restore

printf '\nverify: OK\n'
