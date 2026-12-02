id      : plotto
title   : Plotto
category: 0-deps
order   : 4
version : 0.8.0
released: 2026-11-24
language: Elixir
license : MIT
logo    : plotto.png
tagline : 100% Elixir plotting library for interactive SVG charts and anti-aliased PNG export.
github  : https://github.com/altenwald/plotto
hex     : https://hex.pm/packages/plotto
docs    : https://hexdocs.pm/plotto

**Plotto** is a pure-Elixir charting library with zero NIFs or external binaries.

- **Interactive SVG**: attach arbitrary HTML/SVG attributes (such as `phx-click` or `data-*`) directly to bars and data points for Phoenix LiveView integration.
- **Built-in PNG rasterizer**: render the exact same chart to an anti-aliased PNG binary via `Plotto.to_png/1` with full Unicode text support for emails, Slack, or Telegram.
- **Chart types**: bar charts, line charts, gauge charts, legends, customizable grid guidelines, and automatic zero baselines.

## Installation

```elixir
def deps do
  [
    {:plotto, "~> 0.7"}
  ]
end
```
