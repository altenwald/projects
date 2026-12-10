id      : prisma
title   : Prisma
category: 0-deps
order   : 3
version : 0.2.14
released: 2026-12-10
language: Erlang
license : MIT
logo    : prisma.svg
tagline : Hybrid Success & Gradual Type Analyzer with Modular PLTs for Erlang and Elixir.
github  : https://github.com/altenwald/prisma
hex     : https://hex.pm/packages/prisma
docs    : https://hexdocs.pm/prisma

**Prisma** is a fast, modular static type and specification analyzer for Erlang and Elixir, designed as a modern alternative to Dialyzer.

- **Modular PLTs (`.pplt`)**: isolated, portable persistent lookup tables per dependency so incremental checks stay fast.
- **Hybrid analysis**: combines success typing with gradual type checking.
- **Elixir & Erlang**: works seamlessly across BEAM projects via `rebar3` or `mix`.

## Installation

Add `prisma` to your `rebar.config` plugins or `mix.exs` dependencies:

```elixir
def deps do
  [
    {:prisma, "~> 0.2", only: [:dev, :test], runtime: false}
  ]
end
```
