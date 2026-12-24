<p align="center">
  <img src="https://raw.githubusercontent.com/uranest/core/main/assets/logo.png" width="110" alt="Ura">
</p>

<h1 align="center">http</h1>

<p align="center">
  A small HTTP server and client for <a href="https://github.com/uranest/ura">ura</a>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.0.1-2F74E8" alt="version 0.0.1">
  <img src="https://img.shields.io/badge/deps-core%20json-555" alt="deps core json">
</p>

<p align="center">
  <a href="assets/demo.mp4"><img src="assets/demo.png" width="720" alt="a tasks backend built with ura init --backend, served and called in under a minute"></a>
</p>

<p align="center"><sub>▶ <a href="assets/demo.mp4">Watch the video</a>: <code>ura init --backend</code>, a few routes, then a client calling them.</sub></p>

---

## Install

```
ura install http
```

## Server

```ura
use "@/core"
use "@/http"

fn main():
    app Http = Http::new()

    app.get("/", req &Http::Request) Http::Response:
        return Http::Response::ok().html("<h1>notes</h1>")

    app.get("/health", req &Http::Request) Http::Response:
        return Http::Response::ok().json()

    app.get("/notes/:id", req &Http::Request) Http::Response:
        id String = req.param("id")
        return Http::Response::ok().text($"note {id}\n")

    match app.listen(8080):
        case fail(why): io::err(why.chars())
        case pending(): io::err("listen pending\n")
```

`app.listen(8080)` serves until the process stops.

## Replies

| Call | Body |
|---|---|
| `Http::Response::ok().json()` | `{"ok":true}` |
| `Http::Response::created().json(doc)` | the JSON value |
| `Http::Response::notFound().json("no route")` | `{"error":"no route"}` |
| `Http::Response::ok().text("hi")` | plain text |
| `Http::Response::ok().html("<h1>hi</h1>")` | HTML |

A status of `400` or above turns `json("…")` into an error object. A success status writes that string as the JSON body.

## Client

```ura
use "@/core"
use "@/http"

fn main():
    client Http::Client = Http::Client::tcp("127.0.0.1", 8080)

    match client.get("/health"):
        case fail(why):   io::err(why.chars())
        case pending():   io::err("pending\n")
        case ok(reply):   io::out(reply.body.chars())
```

Unix sockets use `Http::Client::unix("/var/run/docker.sock")`.

## Routes

| Call | What it does |
|---|---|
| `app.get/post/put/delete(path, handler)` | add a route; `:id` is a path slot |
| `req.param("id")` / `req.query("q")` | read a path slot or a query value |
| `req.doc()` | read a JSON object body |
| `app.cors(origins)` | allow those browser origins |
| `app.mount(router)` | attach another router |
| `GET /docs` | Swagger UI for the routes you registered |

## Also there

Cookies, sessions, password hashes, static files, and request limits are in the library. `import(".env")` loads `KEY=value` lines when you call it. The server does not read `.env` on its own.

There is no TLS. Put the server behind a proxy that terminates TLS, and pass that proxy to `app.trust`.

## Tests

```
ura tests && ./check
```

## Used by

- [Atelier](https://github.com/mohammedhrima/ura-booking) — open studios, held sessions, and notes.

## Ura

- Compiler: [uranest/ura](https://github.com/uranest/ura)
- Site: [uranest.github.io/website](https://uranest.github.io/website)
- Repos: [github.com/uranest](https://github.com/uranest)
