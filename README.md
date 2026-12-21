<p align="center">
  <img src="https://raw.githubusercontent.com/uranest/core/main/assets/logo.png" width="110" alt="Ura">
</p>

<h1 align="center">http</h1>

<p align="center">
  HTTP/1.1 client and server for <a href="https://github.com/uranest/ura">ura</a>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.0.1-2F74E8" alt="version 0.0.1">
  <img src="https://img.shields.io/badge/deps-core%20json-555" alt="deps core json">
</p>

---

## Env

Load a `.env` file yourself. The server does not read it on its own.

```ura
use "@/core"
use "@/http"

match import(".env"):
    case fail(e):
        io::err(e.chars())
        return 1
    case pending():
        return 1
```

`KEY=value` lines go into the process environment. `#` comments and blank lines are skipped. `export KEY=value` works. A key that is already set stays as it is. Quoted values keep the text inside the quotes.

## Server

```ura
use "@/core"
use "@/http"

app Http
app.cors(["http://127.0.0.1:4321"])
app.get("/", req &Request) Response:
    return Response::ok().html("<h1>hi</h1>")
app.get("/slots/:id", req &Request) Response:
    id String = req.param("id")
    return Response::status(HttpStatus::ok).json($"{\"id\":\"{id}\"}")
app.docGet<Slot>("/slots/:id")
app.post("/echo", req &Request) Response:
    match req.json():
        case ok(doc):
            return Response::status(HttpStatus::ok).json(doc)
        case fail(_):
            return Response::status(HttpStatus::badRequest).text("bad json\n")
        case pending():
            return Response::status(HttpStatus::internalError).text("pending\n")
match app.listen(8080):
    case fail(e):
        io::err(e.chars())
    case pending():
```

## Client

```ura
use "@/http"

tcp Client = Client::tcp("127.0.0.1", 8080)
unix Client = Client::unix("/var/run/docker.sock")
custom Client = Client::backend(fd)

match unix.get("/_ping"):
    case ok(reply):
        io::out(reply.body.chars())
```

`Client::backend(fd)` uses a connection you already opened.

## API

| Call | Result |
|---|---|
| `app.get/post/put/delete(path, h)` | register route and return `Http` for chaining; `:name` captures a path param |
| `app.cors(origins)` / `mount` / `fallback` | chain on `Http`; assign the result back to keep every step |
| `req.header(name)` / `req.param(name)` | request header or path param |
| `res.header(name, value)` | extra response header |
| `import(path)` | load `KEY=value` lines from that file into the environment |
| `app.docGet<T>(path)` / `docList<T>(path)` / `docPost<T>(path)` | name the output or input DTO for `/docs` |
| `GET /docs` / `GET /docs.json` | route list with input and output shapes |
| `app.listen(port)` | bind + accept loop |
| `Client::tcp/unix/backend` | client on that backend |
| `client.get/post/put/delete/call` | `Promise<Reply>` |
| `reply.status` / `reply.body` | response |
| `req.json()` / `reply.json()` | `Promise<Json>` |
| `Response.json(String)` / `Response.json(Json)` | JSON reply body |
| `Response::ok()` / `badRequest()` / `notFound()` / `internalError()` | status, then chain `.json(...)` or `.reply(...)` |
| `JsonReply::ok()` / `JsonReply::fail(text)` | ok or fail JSON body |
| `client.post/put/call` with `String` or `Json` | send that body |
| `Conn::tcp/unix/backend` | one connection |

## Install

```
ura install http
```

## Used by

This library stays in [uranest](https://github.com/uranest). These apps use it:

- [Atelier](https://github.com/mohammedhrima/booking) — Open studios, held sessions, and notes.
