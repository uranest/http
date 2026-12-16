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
app.get("/", req &Request) Response:
    return Response::status(200).html("<h1>hi</h1>")

app.listen(8080)
```

Then open `http://127.0.0.1:8080`.

Trailing handler on `get` / `post` / … — no extra `fn`, no `main` required for the idea.

## Response helpers

```ura
Response::status(200).text("ok")
Response::status(200).json("{\"ok\":true}")
Response::status(404).html("<h1>missing</h1>")
```

## Methods

| Call | Role |
