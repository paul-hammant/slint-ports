# Vendored sources

| Directory | From | Commit | Licence |
|---|---|---|---|
| `aether/` | https://github.com/aether-lang-dev/aether | `5ee11d532edb74737715a67d8383071310abb9e9` (0.1029.0) | MIT, `aether/LICENSE` |
| `aether-ui/` | https://github.com/aether-lang-dev/aether-ui | `6ab7fbe0f04a6b9641c8a06aef290039371014b5` | MIT, stated in `aether-ui/README.md` |

The first commit of each, and of each later version, is upstream's files, unchanged. What was left out is
whole directories a build does not read: Aether's `tests`, `docs` (but for
`closures-and-builder-dsl.md`), `examples`, `benchmarks`, `editor` and `contrib`
(but for `avcodec` and `midi`); aether-ui's `apps`, `examples`, `docs/design`, `vg/test` and
`tests` (but for `tests/lib`).

A change made here is a commit of its own after that one, so `git log -p -- vendor/aether`
back to the last "unchanged" shows what differs from upstream and can be sent back.

## Changed here

- **aether, `compiler/codegen/codegen_stmt.c`**: a struct a call returns, passed where a
  sum, an optional or a tuple holds it, is released once and not twice
  (`test_variant_argument_owned_once.ae`).
- **aether, `compiler/codegen/codegen_expr.c`**: so is one that a field of the literal takes,
  `apply(p, Add { d: mk() })` (`test_variant_field_owned_once.ae`).
- **aether, `compiler/analysis/typechecker.c`**: W1009, for a push into a struct
  parameter's slice that nothing sees (`test_lost_push_warns.sh`).
- **aether, `compiler/codegen/codegen_expr.c`**: a variable that a closure writes is the
  same one in the closures within a sibling, where it did not compile; and `Out { v: k.a }`
  is no write of `k` (`test_shared_capture_nested.ae`).

What else was changed here before, Aether has taken in: capture and `set_period` in `std.audio`,
the mutex of `std.sync`, `contrib.midi`, `seek` in `contrib.avcodec`, and three fixes to the
compiler.

Nothing of aether-ui is changed: it has taken in what was changed here before.

ae3d is not vendored: neither app draws in 3D.
