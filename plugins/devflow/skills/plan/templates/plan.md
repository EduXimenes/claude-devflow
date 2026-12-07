# Plano — NNN <Título>

Spec: [spec.md](spec.md)

## Abordagem técnica

<Como será construído e por quê, em poucos parágrafos. Cite padrões já existentes no código que serão seguidos.>

## Componentes afetados

| Componente / arquivo | Novo ou alterado | Responsabilidade |
|---|---|---|
| | | |

## Contratos

### <Endpoint / evento / interface>
- Entrada: ...
- Saída: ...
- Erros: ...

```json
{ "exemplo": "payload" }
```

## Modelo de dados

<Entidades, campos, invariantes, migrações, índices.>

## Diagrama (opcional)

```mermaid
sequenceDiagram
  participant C as Cliente
  participant A as API
  C->>A: requisição
  A-->>C: resposta
```

## Estratégia de testes

| Critério | Tipo de teste | Cenário |
|---|---|---|
| CA-01 | unidade | |
| CA-02 | integração | |

Cenários de falha cobertos: ...

## Riscos e mitigação

- ...

## Decisões que merecem ADR

- ...

## Perguntas em aberto

- ...
