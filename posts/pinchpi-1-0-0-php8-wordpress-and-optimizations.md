id      : pinchpi-1-0-0-php8-wordpress-and-optimizations
project : pinchpi
title   : PinchPi 1.0.0: Full PHP 8 Support, WordPress Tests, and the BEAM Optimization Journey
date    : 2026-12-10
author  : Manuel Rubio (Altenwald)
excerpt : PinchPi 1.0.0 lands with full PHP 8 support, WordPress compatibility milestones, deep BEAM runtime optimizations, and a peek at WordPress themes coming to Lambdapad.

**[PinchPi 1.0.0](/projects/pinchpi/)** is out!

What started as a clean-slate PHP 8 interpreter in pure **Erlang/OTP** for the **BEAM** virtual machine has reached `1.0.0` — with zero external runtime dependencies, full PHP 8 semantics, and successful first tests running real **WordPress** code.

## Full PHP 8 & WordPress Milestones

Getting from an initial parser to running real-world PHP 8 codebases meant closing hundreds of subtle language and standard-library details:

- **WordPress corpus parsing:** 1,511 out of 1,512 WordPress PHP files parsed cleanly (99.93%).
- **PHP 8 OOP & SPL:** `tests/classes` reached 276/276 (100%), including property ordering, doc comments, `DateTimeInterface`, `ArrayAccess` reference aliasing, `is_callable()` for arrays/objects/`Class::method`, autoloading in `class_alias()`, and standard SPL interfaces.
- **Standard library & extensions:** implemented core, PCRE (including named captures), hash/crypto, date (`DATE_*` constants), zlib, ctype, filter, and mbstring builtins, plus a `pinchpi_extension` behaviour (with `overridden/0`) so host applications can inject or override PHP functions cleanly.
- **Sandboxed HTTP & snapshots:** added `fs_sandbox`, `pinchpi_io` (`display_errors => stderr`), `eval_http/2`, and `eval_snapshot` / `eval_snapshot_http` to evaluate requests against pre-warmed sandbox states.

## Inside the Optimization Journey on the BEAM

Running WordPress templates and large PHP scripts inside an Erlang VM quickly highlighted where an interpreter spends its time. Across a focused series of optimization commits, we systematically removed bottlenecks:

1. **Zero-copy `persistent_term` & shareable ETS AST caches:** parsed ASTs live in a shareable `code_cache` owned by `pinchpi_sup` and zero-copy `persistent_term` storage, avoiding repeated parsing across workers and requests.
2. **Process-dictionary heap by default:** `pinchpi` uses a zero-copy process-dictionary (`pdict`) heap for fast local state and promotes to ETS only when `Fiber::start` is invoked.
3. **O(1) scopes & indexed class maps:** global scope lookups in `pinchpi_context` became O(1), class property/method tables are pre-indexed, and array key handling uses fast paths.
4. **Destructor GC pruning:** instead of scanning the entire heap on every object release, destructor GC scans are restricted to `runtime_roots` — and `obj_is_referenced` scans are skipped completely when an object has no pending destructor.
5. **Byte-level hot paths & ASCII lowercase memoization:** replaced hot `string:lowercase` calls in `has_builtin`, `strtolower`, and namespace operations with a memoized `ascii_lower` fast path, byte-level `trim`, direct `schema/1`, and a fast `/**` prefix check in `fs_sandbox`.
6. **Precomputed AST flags & opt-in BEAM compiler:** precomputed `has_yield` and short-circuited `has_obj_id`, alongside `pinchpi_compiler` (opt-in via `compile: true`) to compile PHP functions, loops (`while`, `foreach`), and expressions directly into BEAM modules.

## Quick Example

```erlang
{ok, Body, Meta, _Res} = pinchpi:eval_http(Code, #{
    cwd => <<"/var/www/app">>,
    filename => <<"/var/www/app/index.php">>,
    include_paths => [<<"/var/www/app/**">>],
    get => #{<<"page">> => <<"1">>},
    server => #{<<"REQUEST_URI">> => <<"/?page=1">>}
}).
```

Or from Elixir:

```elixir
{:ok, output, return_val} = :pinchpi.eval("<?php echo 'Hello, ' . (1 + 2); return 42;")
```

## Coming Soon: WordPress Themes in Lambdapad

Now that **PinchPi 1.0.0** is live on [Hex](https://hex.pm/packages/pinchpi) and able to execute WordPress templates inside the BEAM, the next major feature coming to **[Lambdapad](/projects/lambdapad/)** is **native WordPress theme rendering**.

Early prototypes on the `pinchpi-wordpress-themes` branch already render real WordPress themes such as **Twenty Twenty-One** and **Hemingway** directly from Elixir — handling `WP_Post`, WordPress loop helpers, `wp_head`, `wp_print_styles`, style/script enqueuing, and theme asset copying without ever leaving the BEAM or spawning a PHP-FPM process.

Stay tuned!
