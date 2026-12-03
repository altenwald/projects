id      : hemdal
title   : Hemdal
category: tools
order   : 21
version : 1.5.1
released: 2026-11-19
language: Elixir
license : MIT
logo    : hemdal.png
tagline : Extensible alerts and alarms monitoring library for Elixir with health checks, GenStage pipelines, and notifiers.
github  : https://github.com/altenwald/hemdal
hex     : https://hex.pm/packages/hemdal
docs    : https://hexdocs.pm/hemdal

**Hemdal** is an extensible alerts and alarms monitoring library for Elixir applications. It proactively monitors local and remote hosts, evaluates health check rules, tracks state transitions, and sends notifications when issues or recoveries occur.

- **Robust State Machine (`Hemdal.Check`)**: manages check lifecycles with configurable check/recheck intervals and retry thresholds (`:normal`, `:failing`, `:broken`, `:disabled`).
- **GenStage Event Pipeline (`Hemdal.Event`)**: reliable event production and consumption with logging and notification dispatchers.
- **Notifiers & Config Backends**: built-in Slack and Mattermost integrations, custom notifier behaviours, and `Env` or `Json` configuration backends with runtime reload (`Hemdal.reload_all/0`).
- **Extensible Host Execution (`Hemdal.Host`)**: local checks out of the box, plus remote SSH/SFTP host execution via the **[hemdal_trooper](https://github.com/altenwald/hemdal_trooper)** extension ([Hex](https://hex.pm/packages/hemdal_trooper) · [HexDocs](https://hexdocs.pm/hemdal_trooper/)).

## Installation

Add `hemdal` (and optionally `hemdal_trooper` for remote SSH checks) to your `mix.exs` dependencies:

```elixir
def deps do
  [
    {:hemdal, "~> 1.5"},
    {:hemdal_trooper, "~> 1.3"} # optional SSH/SFTP extension
  ]
end
```
