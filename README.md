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

<p align="center">
  <video src="assets/demo.mp4" width="720" autoplay muted loop playsinline>
    <a href="assets/demo.mp4"><img src="assets/demo.png" width="720" alt="a tasks backend built with ura init --backend, served and called in under a minute"></a>
  </video>
</p>

<p align="center"><sub>A tasks backend in under a minute: <code>ura init --backend</code>, a module with routes and a SQLite table, then a client calling it.</sub></p>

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
app.get("/", req &Http::Request) Http::Response:
    return Http::Response::ok().html("<h1>hi</h1>")
app.get("/slots/:id", req &Http::Request) Http::Response:
    id String = req.param("id")
    return Http::Response::status(Http::Status::ok).json($"{\"id\":\"{id}\"}")
app.docGet<Slot>("/slots/:id")
app.post("/echo", req &Http::Request) Http::Response:
    match req.json():
        case ok(doc):
            return Http::Response::status(Http::Status::ok).json(doc)
        case fail(_):
            return Http::Response::status(Http::Status::badRequest).text("bad json\n")
        case pending():
            return Http::Response::status(Http::Status::internalError).text("pending\n")
match app.listen(8080):
    case fail(e):
        io::err(e.chars())
    case pending():
```

## Client

```ura
use "@/http"

tcp Http::Client = Http::Client::tcp("127.0.0.1", 8080)
unix Http::Client = Http::Client::unix("/var/run/docker.sock")
custom Http::Client = Http::Client::backend(fd)

match unix.get("/_ping"):
    case ok(reply):
        io::out(reply.body.chars())
```

`Http::Client::backend(fd)` uses a connection you already opened.

## API

| Call | Result |
|---|---|
| `app.get/post/put/delete(path, h)` | register route and return `Http` for chaining; `:name` captures a path param |
| `app.cors(origins)` / `mount(...)` / `fallback` | chain on `Http`; `mount` takes one or more routers; assign the result back to keep every step |
| `req.header(name)` / `req.header(name, value)` | read or set a request header |
| `req.hasHeader(name)` | true when that request header is present |
| `req.param(name)` / `req.query(name)` | path param or query value |
| `req.cookie(name)` | value from the Cookie header |
| `req.bearer()` | token from `Authorization: Bearer` |
| `req.session(name)` | bearer token, or that session cookie |
| `res.header(name)` / `res.header(name, value)` | read or set a response header |
| `res.hasHeader(name)` | true when that response header is present |
| `res.cookie(name, value)` / `res.clearCookie(name)` | Set-Cookie; several cookies stay separate |
| `Http::Response::redirect(url)` | `302` with `Location` |
| `reply.header(name)` | header from a client response |
| `newToken()` | session token: 32 bytes from `/dev/urandom`, hex |
| `import(path)` | load `KEY=value` lines from that file into the environment |
| `app.docGet<T>(path)` / `docList<T>(path)` / `docPost<T>(path)` | name the output or input DTO for `/docs` |
| `GET /docs` / `GET /redoc` | Swagger UI and ReDoc over `/openapi.json` |
| `GET /openapi.json` | OpenAPI 3 from the registered routes and `docGet` / `docList` / `docPost` samples |
| `GET /docs/routes` / `GET /docs.json` | route list with input and output shapes |
| `app.hush()` | skip per-request access logs |
| `app.listen(port)` | bind, poll keep-alive sockets, and serve each ready request on a worker pool; each request runs in the worker's arena, `reset` after the reply and freed once it passes 4MB |
| `app.maxBody(bytes)` | largest request body; past it the reply is `413` (default 8MB) |
| `app.peersPerIp(count)` | open connections one address may hold; past it new ones are closed (default 64) |
| `app.trust(ips)` | proxies whose `X-Forwarded-Proto` and `X-Forwarded-For` are believed; `127.0.0.1` always is |
| `req.ip()` | client address: the last `X-Forwarded-For` entry from a trusted proxy, else the socket peer |
| `Http::Client::tcp/unix/backend` | client on that backend |
| `client.get/post/put/delete/call` | `Promise<Http::Reply>` |
| `reply.status` / `reply.body` | response |
| `req.json()` / `reply.json()` | `Promise<Json>` |
| `req.doc()` | JSON object body |
| `req.need(keys)` | JSON object that has every listed field |
| `req.scheme()` / `req.secure()` | `https` when a trusted proxy sends `X-Forwarded-Proto: https` |
| `Http::Response::invalid(keys)` | `422` with a FastAPI-style `detail` list |
| `res.cookie` / `res.secureCookie` | `HttpOnly` cookies; `secureCookie` also sets `Secure` |
| `serveUi(req)` | static files from `frontend/out`, with SPA fallback |
| `deny()` | `401` JSON `sign in first` |
| `hashPass(pass, salt)` / `newSalt()` | PBKDF2-HMAC-SHA256 hash with `crypt::hashRounds` rounds, and a random salt |
| `hashPass(pass, salt, rounds)` | the same with a chosen round count, kept in the hash |
| `checkPass(pass, stored)` | true when `pass` matches; compares in constant time and still reads old `salt$hex` hashes |
| `passIsOld(stored)` | true for an old hash or fewer rounds than `crypt::hashRounds`: hash again after login |
| `crypt::sum(text)` / `crypt::hmac(key, text)` / `crypt::pbkdf2(pass, salt, rounds)` | SHA-256, HMAC-SHA256, PBKDF2 as raw bytes |
| `crypt::random(count)` / `crypt::hex(bytes)` / `crypt::same(left, right)` | random bytes, hex text, constant-time compare |
| `Http::Response.json(String)` / `Http::Response.json(Json)` | JSON reply body |
| `Http::Response::ok()` / `created()` / `badRequest()` / `unauthorized()` / `forbidden()` / `notFound()` / `internalError()` | status, then chain `.json(...)` or `.reply(...)` |
| `Http::JsonReply::ok()` / `Http::JsonReply::fail(text)` | ok or fail JSON body |
| `client.post/put/call` with `String` or `Json` | send that body |
| `Conn::tcp/unix/backend` | one connection |

## Limits

The server answers bad framing itself, before any route runs, then closes the connection:

| Request | Reply |
|---|---|
| request line and headers past 64KB | `431` |
| body past `maxBody` | `413` |
| `Transfer-Encoding` other than `chunked` | `501` |
| `Content-Length` with `Transfer-Encoding`, two lengths, a bad length, folded or malformed headers, a version other than `HTTP/1.0` or `HTTP/1.1` | `400` |

`Transfer-Encoding: chunked` bodies are read and joined before the route sees them. A client that takes more than 10 seconds to send its headers, or sends nothing for 30 seconds, is closed. Replies that do not fit the socket wait in the peer's buffer, so a slow reader never holds a worker. When the process runs out of descriptors the server stops accepting for a second instead of spinning.

Header values and `Location` turn `\r` and `\n` into spaces, and cookie values keep only cookie characters, so text from a request cannot add headers to a reply. Header and cookie names that are not valid tokens are skipped. The client refuses a method or path with spaces or control bytes before it connects.

There is no TLS. Put the server behind a proxy that terminates TLS, and pass that proxy's address to `app.trust`.

## Tests

```
ura tests && ./check
```

`tests/` checks the hashes against the RFC vectors, header and cookie injection, and a live server: framing, limits, slow clients, proxies and connections per address. It uses [test](https://github.com/uranest/test).

## Install

```
ura install http
```

## Used by

This library stays in [uranest](https://github.com/uranest). These apps use it:

- [Atelier](https://github.com/mohammedhrima/booking) — Open studios, held sessions, and notes.

## Ura

- Compiler: [uranest/ura](https://github.com/uranest/ura)
- Site: [uranest.github.io/website](https://uranest.github.io/website)
- Repos: [github.com/uranest](https://github.com/uranest)
