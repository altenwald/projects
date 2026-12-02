id      : press
title   : Press
category: 0-deps
order   : 5
version : 0.1.1
released: 2026-08-20
language: Elixir
license : MIT
logo    : press.png
tagline : Dependency-free Elixir library for rendering HTML+CSS directly into PDF.
github  : https://github.com/altenwald/press
hex     : https://hex.pm/packages/press
docs    : https://hexdocs.pm/press

**Press** renders HTML and CSS directly into PDF documents using only modules that ship with Erlang/OTP (such as `:zlib`) — no headless Chrome, no wkhtmltopdf, and no external binaries.

Designed for structured business documents like invoices, delivery notes, payslips, and reports, with support for embedded PNG and JPEG images.

## Installation

```elixir
def deps do
  [
    {:press, "~> 0.1"}
  ]
end
```

## Usage

```elixir
{:ok, pdf_binary} = Press.render(html)
File.write!("document.pdf", pdf_binary)
```
