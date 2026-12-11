id      : pompa
title   : Pompa
category: xml
order   : 14
version : 0.1.2
released: 2026-12-11
language: Elixir
license : MIT
logo    : pompa.png
tagline : Lightweight SOAP-RPC client and XML envelope handling for Elixir, built on Proximal.
github  : https://github.com/altenwald/pompa
hex     : https://hex.pm/packages/pompa
docs    : https://hexdocs.pm/pompa

**Pompa** is a lightweight SOAP-RPC client and XML envelope encoder/decoder for Elixir, built on top of [Proximal](https://hex.pm/packages/proximal) and Erlang's standard `:httpc`.

- **Envelope Builder (`Pompa`)**: build SOAP 1.1 envelopes with custom namespaces, `SOAPAction`, and `<soap-env:Header>` elements (`%Proximal.Xmlel{}`, tuples, or `Pompa.Argument` structs).
- **Extensible Argument Encoding (`Pompa.Argument`)**: protocol supporting primitives, `Decimal`, nested tuples, and custom structs such as `Pompa.ApacheMap`.
- **Response & Fault Decoding (`Pompa.Decode`)**: decodes SOAP responses, typed arrays, `xsi:nil` values, and `SOAP-ENV:Fault` errors into Elixir maps.
- **HTTP Client (`Pompa.Client`)**: performs SOAP POST requests over `:httpc` with passthrough `:headers`, `:http_opts`, and `:opts`.

## Installation

```elixir
def deps do
  [
    {:pompa, "~> 0.1"}
  ]
end
```
