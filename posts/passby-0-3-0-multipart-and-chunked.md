id      : passby-0-3-0-multipart-and-chunked
project : passby
title   : Passby 0.3.0: Multipart Uploads and Chunked Transfer-Encoding
date    : 2026-12-09
author  : Manuel Rubio (Altenwald)
excerpt : Passby 0.3.0 brings zero-dependency multipart/form-data parsing, %Passby.Upload{} structs, and chunked request/response streaming — still with zero runtime dependencies.

**[Passby 0.3.0](/projects/passby/)** is out!

Passby is a 100% pure-Elixir, zero-dependency HTTP mock server designed as a lightweight drop-in replacement for `Bypass` — without pulling in `plug`, `cowboy`, `ranch`, or `telemetry`.

With **0.3.0**, Passby closes two of the biggest remaining gaps when testing real-world HTTP clients: **multipart file uploads** and **chunked transfer-encoding** (both incoming requests and streaming responses).

## What's New in 0.3.0

### 1. Multipart Uploads (`conn.body_params` and `Passby.Upload`)

`multipart/form-data` request bodies are now automatically parsed into `conn.body_params` and merged into `conn.params` (following Plug's precedence: `path_params > body_params > query_params`).

Uploaded files are written to temporary files and exposed as `%Passby.Upload{}` structs, just like `Plug.Upload`:

```elixir
Passby.expect_once(bypass, "POST", "/upload", fn conn ->
  assert conn.params["title"] == "Quarterly Report"
  assert %Passby.Upload{filename: "report.pdf", path: path} = conn.params["file"]
  bytes = File.read!(path)
  Passby.resp(conn, 201, "Uploaded #{byte_size(bytes)} bytes")
end)
```

Bracket notation (`filter[name]=...`) and list parameters (`tags[]=...`) work consistently across both query strings and multipart form fields, and `fetch_body_params/1,2` is also available when you want explicit control.

### 2. Chunked Requests & Streaming Responses (`send_chunked/2` and `chunk/2`)

Incoming `Transfer-Encoding: chunked` requests — including chunk extensions and trailing headers — are automatically decoded into `conn.req_body` (and parsed into `conn.body_params` for `multipart/form-data` payloads).

On the response side, handlers can now stream chunked responses using `Passby.send_chunked/2` and `Passby.chunk/2`:

```elixir
Passby.expect_once(bypass, "GET", "/stream", fn conn ->
  conn = Passby.send_chunked(conn, 200)
  {:ok, conn} = Passby.chunk(conn, "first chunk\n")
  {:ok, conn} = Passby.chunk(conn, "second chunk\n")
  conn
end)
```

### 3. Cleaner `down/1` Handling for In-Flight Requests

Calling `Passby.down(bypass)` from inside an active request handler now closes tracked in-flight client sockets immediately, ensuring simulated outages behave deterministically across OTP versions without racing a `200 OK` response.

## Upgrading

Update your `:passby` dependency in `mix.exs`:

```elixir
def deps do
  [
    {:passby, "~> 0.3", only: :test}
  ]
end
```

Check out the full documentation on [HexDocs](https://hexdocs.pm/passby) or browse the source on [GitHub](https://github.com/altenwald/passby).
