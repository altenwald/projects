id      : pitia
title   : Pitia
category: 0-deps
order   : 17
version : 0.1.1
released: 2026-12-03
language: Erlang
license : MIT
logo    : pitia.png
tagline : On-demand TLA+ model-based testing for Erlang and Elixir using PropEr state machines.
github  : https://github.com/altenwald/pitia
hex     : https://hex.pm/packages/pitia
docs    : https://hexdocs.pm/pitia

**Pitia** compiles a supported subset of **TLA+** into an immutable executable model and derives **PropEr** state-machine tests for **Erlang and Elixir** — with no code generation step, no Java installation, and no external TLA+ tools.

- **Native BEAM compiler & evaluator**: lexer, parser, compiler, and evaluator written in pure Erlang/OTP (`0-deps` in runtime).
- **Sequential & parallel testing**: supports sequential state-machine checks, parallel model testing, and temporal safety monitoring.
- **Erlang & Elixir APIs**: call directly from EUnit, Common Test, or ExUnit.

## Installation

Add `pitia` to your `rebar.config` test profile:

```erlang
{profiles, [
    {test, [
        {deps, [
            {pitia, "0.1.0"},
            {proper, "~> 1.5"}
        ]}
    ]}
]}.
```

Or in `mix.exs`:

```elixir
def deps do
  [
    {:pitia, "~> 0.1.0", only: :test},
    {:proper, "~> 1.5", only: :test}
  ]
end
```
