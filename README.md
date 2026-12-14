# http

Small HTTP/1.1 server for Ura. Register routes, return a `Response`, listen.

```
  GET /hello
       │
       ▼
  ┌─────────┐     ┌──────────┐
  │  Http   │────▶│ Handler  │  →  Response
  └─────────┘     └──────────┘
       │
       ▼
    @/posix sockets
```

## Install

```
ura install http
```

Needs `@/core` and `@/posix`.

## Mini server

```ura
use "@/core"
use "@/http"

app Http
