id      : penlight
title   : Penlight
category: testing
order   : 16
version : 0.3.0
released: 2026-11-29
language: Gleam
license : Apache-2.0
logo    : penlight.png
tagline : A Gleam test and benchmark runner for Erlang/OTP and Node.js with coverage, HTML reports, and benchmark comparisons.
github  : https://github.com/altenwald/penlight
hex     : https://hex.pm/packages/penlight
docs    : https://hexdocs.pm/penlight

**Penlight** — *Run tests. Illuminate coverage.*

A Gleam test and benchmark runner for Erlang/OTP and JavaScript on Node.js, with native Gleam assertions, optional line coverage, an interactive terminal explorer, HTML reports, and historical benchmark comparisons.

- **Dual runtime**: supports both Erlang/OTP and JavaScript (Node.js) targets, including `--compare` mode.
- **Line coverage & reports**: optional OTP `cover` / V8 profiler integration with self-contained HTML reports (`--coverage --html`).
- **Benchmarks**: historical benchmark comparisons alongside unit tests.

## Installation

Install the published release from Hex:

```sh
gleam add --dev penlight
```

Then in `test/<package_name>_test.gleam`:

```gleam
import gleam/string
import penlight

pub fn main() { penlight.main() }

pub fn greeting_test() {
  assert string.contains("Hello, Gleam!", "Gleam")
}
```
