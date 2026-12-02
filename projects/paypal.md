id      : paypal
title   : Paypal
category: apis
order   : 7
version : 0.3.1
released: 2026-09-28
language: Elixir
license : MIT
logo    : paypal.svg
tagline : Complete, typed PayPal API v2 & Subscriptions API integration for Elixir using Req.
github  : https://github.com/altenwald/paypal
hex     : https://hex.pm/packages/paypal
docs    : https://hexdocs.pm/paypal

**Paypal** provides typed Elixir support for PayPal's REST APIs on top of [Req](https://github.com/wojtekmach/req):

- **Orders API v2**: create, authorize, and capture orders.
- **Payments API v2**: show, capture, void authorizations, and refund captured payments.
- **Subscriptions API v1**: manage recurring billing, subscriptions, plans, and catalog products.

## Installation

```elixir
def deps do
  [
    {:paypal, "~> 0.3"}
  ]
end
```
