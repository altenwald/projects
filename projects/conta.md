id      : conta
title   : Conta
category: apps
order   : 20
version : 0.4.10
released: 2026-11-09
language: Elixir
license : MIT
logo    : conta.png
tagline : Full-featured accounting system in Elixir/Phoenix based on CQRS/ES with LiveView, Telegram bot, PDF invoices, and charts.
github  : https://github.com/altenwald/conta

**Conta** is an accounting system built with **Elixir**, **Phoenix Framework**, and **Commanded** (CQRS/ES).

- **Multi-interface**: manage accounting via Phoenix LiveView, REST API, or a Telegram bot.
- **Pure Elixir reporting**: uses [Plotto](https://projects.altenwald.com/projects/plotto/) for SVG/PNG financial charts and [Press](https://projects.altenwald.com/projects/press/) for dependency-free PDF invoices.
- **Full ledger & invoicing**: accounts for assets, liabilities, expenses, revenue, and equities, plus contacts, invoices, and Lua report extensions.
