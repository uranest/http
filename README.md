<p align="center">
  <img src="https://raw.githubusercontent.com/uranest/core/main/assets/logo.png" width="110" alt="Ura">
</p>

<h1 align="center">http</h1>

<p align="center">
  A small HTTP server and client for <a href="https://github.com/uranest/ura">ura</a>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.0.2-2F74E8" alt="version 0.0.2">
  <img src="https://img.shields.io/badge/deps-core%20json-555" alt="deps core json">
  <img src="https://img.shields.io/badge/links-ssl%20crypto%20crypt-555" alt="links ssl crypto crypt">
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

type Req = Http::Request
type Res = Http::Response

app Http = Http::new()

app.get("/", req &Req) Res:
    return Res::ok().html("<h1>notes</h1>")

app.get("/health", req &Req) Res:
    return Res::ok().json()

app.get("/notes/:id", req &Req) Res:
    id String = req.param("id")
    return Res::ok().text($"note {id}\n")

match app.listen(8080):
    case fail(why): io::fatal(why)
    case ok():
```

`app.listen(8080)` serves until the process stops. The listen line and each request use `@/term`.

Write `type Req = Http::Request` and `type Res = Http::Response` in your own file. Handlers can then use `Req` and `Res`, and the route lines stay short. The library keeps the full names.

## Replies

| Call | Body |
|---|---|
| `Res::ok().json()` | `{"ok":true}` |
| `Res::created().json(doc)` | the JSON value |
| `Res::notFound().json("no route")` | `{"error":"no route"}` |
| `Res::ok().text("hi")` | plain text |
| `Res::ok().html("<h1>hi</h1>")` | HTML |

A status of `400` or above turns `json("…")` into an error object. A success status writes that string as the JSON body.

## Client

```ura
use "@/core"
use "@/http"

client Http::Client = Http::Client::tcp("127.0.0.1", 8080)

match client.get("/health"):
    case fail(why):
        io::err(why.chars())
    case pending():
        io::err("pending\n")
    case ok(reply):
        io::out(reply.body.chars())
```

Unix sockets use `Http::Client::unix("/var/run/docker.sock")`.

HTTPS uses `Http::Client::tls("example.com", 443)`. The client sends the real Host, keeps cookies, and follows redirects. `client.follow(False)` stops that. `client.header(name, value)` adds a request header. `client.download(path, dest)` writes the body to a file as it arrives. `client.insecure()` skips certificate checks, for a local test only.

## Routes

| Call | What it does |
|---|---|
| `app.get/post/put/delete(path, handler)` | add a route; `:id` is a path slot |
| `req.param("id")` / `req.query("q")` | read a path slot or a query value |
| `urlEncode(text)` / `urlDecode(text)` | percent-encode or decode one query value |
| `req.doc()` | read a JSON object body |
| `req.parts()` / `req.part(name)` | read a multipart upload |
| `app.cors(origins)` | allow those browser origins |
| `app.mount(router)` | attach another router |
| `GET /docs` | Swagger UI for the routes you registered |

## Also there

Cookies, sessions, password hashes, multipart uploads, static files, and request limits are in the library. `crypt::hashBcrypt(pass)` writes a `$2b$` hash, and `crypt::checkBcrypt(pass, stored)` reads one. `crypt::fernetSeal(key, plain)` and `crypt::fernetOpen(key, token)` keep a saved secret readable. The default body limit is 32 MiB. `import(".env")` loads `KEY=value` lines when you call it. The server does not read `.env` on its own.

The client can speak HTTPS. The server still has no TLS. Put the server behind a proxy that terminates TLS, and pass that proxy to `app.trust`.

## Native library

HTTPS and Fernet use OpenSSL: `libssl` and `libcrypto`. bcrypt uses `libcrypt`.

```
make          # install libssl, libcrypto, and libcrypt if they are missing
make check    # report os, arch, and whether those libraries are present
```

`ura install` installs the Ura package. The C libraries are installed by `make` in that package folder. If a C library is missing, run `make -C` followed by that folder path.

`make` writes the shared libraries into `./native`. Point `URA_LIBC` at that folder when they are not on the system path.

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
