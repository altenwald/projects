id      : page
title   : Page
category: 0-deps
order   : 1
version : 0.1.1
released: 2026-11-24
language: Elixir
license : MIT
logo    : page.svg
tagline : Files sealed with age, in pure Elixir — encrypt with a public key, open only with the private one.
github  : https://github.com/altenwald/page
hex     : https://hex.pm/packages/page
docs    : https://hexdocs.pm/page

A *page* sealed with [age](https://age-encryption.org): the server that seals needs only the public key, so it can write archives it cannot read.

Pure Elixir, with no external commands or NIFs: it uses only Erlang's `:crypto` (X25519 recipients, HKDF-SHA256, ChaCha20-Poly1305 STREAM, and Bech32). Files sealed by `Page` can be opened with `age -d -i key.txt`, and files sealed by `age -r age1...` can be opened with `Page`.

## Installation

```elixir
def deps do
  [
    {:page, "~> 0.1"}
  ]
end
```

## Usage

```elixir
%{identity: identity, recipient: recipient} = Page.generate_identity()

{:ok, sealed} = Page.seal("secret", recipient)
{:ok, "secret"} = Page.open(sealed, identity)

:ok = Page.seal_file("archive.tsv", "archive.tsv.age", recipient)
:ok = Page.open_file("archive.tsv.age", "archive.tsv", identity)
```
