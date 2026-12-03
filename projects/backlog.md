id      : backlog
title   : Backlog
category: tools
order   : 19
version : 1.12.0
released: 2026-11-29
language: Go
license : MIT
logo    : backlog.png
tagline : Visual task and priority manager in Go with native desktop GUI, Burn-Up chart, CLI, and MCP server.
github  : https://github.com/altenwald/backlog

**Backlog** is a high-performance visual task and priority manager engineered for developers and AI agents.

- **Native Desktop GUI**: multiplatform desktop app (GoGPU / Fluent) with searchable, filterable task trees, priority tiers (`T1`–`T5`), effort chips, and a live Burn-Up progress chart.
- **Dependencies & Subtasks**: enforces `depends_on` execution order, detects cycles, marks blocked tasks automatically, and supports hierarchical `parent_id` subtasks.
- **CLI & MCP Server**: fast CLI alongside a built-in Model Context Protocol (MCP) server over SSE (`http://127.0.0.1:8485/sse`) and stdio (`backlog mcp`).
- **SQLite & LAN Sharing**: per-project SQLite databases with local network discovery and pairing.

## Installation

Install directly with Go:

```sh
go install github.com/altenwald/backlog/cmd/backlog@latest
```
