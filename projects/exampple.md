id      : exampple
title   : eXaMPPle
category: xmpp
order   : 10
version : 0.10.6
released: 2022-06-03
language: Elixir
license : LGPL-2.1
logo    : exampple.svg
tagline : XMPP Component Framework in Elixir for building scalable XMPP services and extensions.
github  : https://github.com/altenwald/exampple
hex     : https://hex.pm/packages/exampple
docs    : https://hexdocs.pm/exampple

**eXaMPPle** is an Elixir framework for building XMPP external components (XEP-0114) and services with a clean router, controllers, and OTP supervision.

- **Component routing**: route `<iq/>`, `<message/>`, and `<presence/>` stanzas declaratively to Elixir controllers.
- **Extensible**: forms the foundation for XMPP extensions like `malm` (XEP-0313) and `mixite` (XEP-0369).

## Installation

```elixir
def deps do
  [
    {:exampple, "~> 0.10"}
  ]
end
```
