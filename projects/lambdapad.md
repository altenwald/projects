id      : lambdapad
title   : Lambdapad
category: tools
order   : 18
version : 0.13.0
released: 2026-11-23
language: Elixir
license : Apache-2.0
logo    : lambdapad.png
tagline : Static website generator using Elixir or Erlang — explicit, fast, and powering this site.
github  : https://github.com/lambdapad/lambdapad

**Lambdapad** is a static website generator using **Elixir** or **Erlang**, designed around explicit configuration and minimal magic. In fact, it powers this very site!

- **Elixir & Erlang configs**: write your site definition in `lambdapad.exs` or `index.erl`.
- **Django / ErlyDTL & EEx templates**: full template inheritance, partials, filters, and custom widgets.
- **Asset pipelines**: built-in support for `esbuild`, `tailwind`, `npm`, and static asset copying.
- **Local preview**: `lpad http` serves the generated site with interactive recompilation.

## Installation

Install the `lpad` escript directly from GitHub:

```sh
MIX_ENV=prod mix escript.install github lambdapad/lambdapad
```
