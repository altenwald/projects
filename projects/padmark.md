id      : padmark
title   : Padmark
category: 0-deps
order   : 8
version : 1.4.51
released: 2026-11-23
language: Elixir
license : Apache-2.0
logo    : padmark.svg
tagline : Pure-Elixir Markdown to HTML converter with zero NIFs or native dependencies.
github  : https://github.com/lambdapad/padmark
hex     : https://hex.pm/packages/padmark
docs    : https://hexdocs.pm/padmark

**Padmark** is a pure-Elixir Markdown to HTML converter maintained under Lambdapad. It has no native dependencies, no NIFs, and no external binaries, so it compiles and runs anywhere Elixir does — including inside a Mix escript like `lpad`.

Forked from Earmark to preserve a pure-Elixir Markdown parser, Padmark includes security fixes (stored XSS via unescaped HTML attribute values), bug fixes, and expanded test coverage.

## Installation

```elixir
def deps do
  [
    {:padmark, "~> 1.4"}
  ]
end
```

## Usage

```elixir
Padmark.as_html!("# Hello Padmark")
# "<h1>\nHello Padmark</h1>\n"

{:ok, html, []} = Padmark.as_html("*emphasis* and **strong**")
```
