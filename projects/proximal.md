id      : proximal
title   : proXiMaL
category: xml
order   : 9
version : 1.0.1
released: 2026-11-24
language: Elixir
license : MIT
logo    : proximal.svg
tagline : Advanced 100% Elixir, zero-dependency XML library with ergonomic structs, Access traversal, sigils, and streaming.
github  : https://github.com/altenwald/proximal
hex     : https://hex.pm/packages/proximal
docs    : https://hexdocs.pm/proximal

**proXiMaL** is an advanced XML library for Elixir with ergonomic `%Proximal.Xmlel{}` structs, `Access` traversal, `~x` / `~X` sigils, XML-RPC, and continuous streaming.

100% pure Elixir with **zero runtime dependencies** (`0-deps`), no C or Rust NIFs, and no external binaries — making it ideal for standard BEAM applications as well as embedded targets such as [Nerves](https://www.nerves-project.org/).

## Installation

```elixir
def deps do
  [
    {:proximal, "~> 1.0"}
  ]
end
```
