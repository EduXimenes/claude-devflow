# Convenções de diagramas

## Geral

- Um diagrama responde a uma pergunta. Título no topo (`---\ntitle: ...\n---`).
- No máximo ~12 elementos por diagrama. Passou disso, divida por nível (C4) ou por fluxo.
- Toda seta tem rótulo com **o quê** e **como** (ex.: `"publica CobrancaPaga [AMQP]"`, `"consulta saldo [HTTPS/JSON]"`).
- Nomes iguais aos do código e da linguagem do domínio.
- Diagrama de sequência: inclua pelo menos um caminho de falha (`alt` / `opt`) quando o fluxo tiver integração externa.

## C4 com flowchart (renderização mais estável que a sintaxe C4 experimental)

```mermaid
---
title: Contêineres — Gateway Pix
---
flowchart LR
  lojista["👤 Lojista<br/><small>Pessoa</small>"]:::person
  subgraph sistema["Gateway Pix"]
    api["API<br/><small>.NET 10 / ASP.NET Core</small><br/>Recebe cobranças"]:::container
    worker["Worker de webhooks<br/><small>.NET 10</small><br/>Entrega eventos com retry"]:::container
    db[("PostgreSQL<br/><small>cobranças, ledger, outbox</small>")]:::db
    mq[["RabbitMQ<br/><small>eventos de domínio</small>"]]:::queue
  end
  psp["PSP / banco<br/><small>sistema externo</small>"]:::external

  lojista -- "cria cobrança [HTTPS/JSON]" --> api
  api -- "grava [SQL]" --> db
  api -- "publica via outbox [AMQP]" --> mq
  mq -- "consome [AMQP]" --> worker
  worker -- "POST assinado [HTTPS]" --> lojista
  psp -- "notifica pagamento [HTTPS]" --> api

  classDef person fill:#08427b,color:#fff,stroke:#052e56
  classDef container fill:#1168bd,color:#fff,stroke:#0b4884
  classDef db fill:#1168bd,color:#fff,stroke:#0b4884
  classDef queue fill:#1168bd,color:#fff,stroke:#0b4884
  classDef external fill:#999,color:#fff,stroke:#6b6b6b
  style sistema fill:none,stroke:#0b4884,stroke-dasharray:5 5
```

Cores padrão do C4: pessoa `#08427b`, sistema/contêiner `#1168bd`, componente `#85bbf0` (texto escuro), externo `#999`.

## Sequência

```mermaid
---
title: Confirmação de pagamento
---
sequenceDiagram
  autonumber
  participant PSP
  participant API
  participant DB as PostgreSQL
  participant R as Relay da outbox
  participant MQ as RabbitMQ
  PSP->>API: POST /webhooks/psp (assinado)
  API->>API: valida assinatura e idempotência
  alt evento novo
    API->>DB: atualiza cobrança + grava outbox (mesma transação)
    API-->>PSP: 200
    R->>DB: lê mensagens pendentes da outbox
    R-)MQ: publica CobrancaPaga
  else evento repetido
    API-->>PSP: 200 (sem efeito)
  end
```

## Estados

```mermaid
stateDiagram-v2
  [*] --> Pendente
  Pendente --> Paga: pagamento confirmado
  Pendente --> Expirada: prazo vencido
  Paga --> Devolvida: devolução
  Expirada --> [*]
```
