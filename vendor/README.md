# Vendored sources

| Directory | From | Commit | Licence |
|---|---|---|---|
| `aether/` | https://github.com/aether-lang-dev/aether | `a54ea178f4dee4b4ac42680944ddf323ba8ae487` (0.1055.0) | MIT, `aether/LICENSE` |
| `aether-ui/` | https://github.com/aether-lang-dev/aether-ui | `89cc3e3d17842110b7c4d77a350eb87003e5f57e` | MIT, stated in `aether-ui/README.md` |
| `ae2d/`, which aether-ui draws with | https://github.com/aether-lang-dev/ae2d | `cb746a26ed2c56e044cb80afdf6602c933702b2f`, the one aether-ui names | MIT, `ae2d/LICENSE` |

The first commit of each, and of each later version, is upstream's files, unchanged. What was left out is
whole directories a build does not read: Aether's `tests`, `docs` (but for
`closures-and-builder-dsl.md`), `examples`, `benchmarks`, `editor` and `contrib`
(but for `avcodec` and `midi`); aether-ui's `apps`, `examples`, `docs/design`, `vg/test`
and `tests` (but for `tests/lib`), and what it has of its own at its top; ae2d's `tests`.

A change made here is a commit of its own after that one, so `git log -p -- vendor/aether`
back to the last "unchanged" shows what differs from upstream and can be sent back.

## Changed here

- **aether, `compiler/analysis/typechecker.c`**: W1901, for a push into a struct
  parameter's slice that nothing sees (`test_lost_push_warns.sh`).

What else was changed here before, Aether has taken in: capture and `set_period` in `std.audio`,
the mutex of `std.sync`, `contrib.midi`, `seek` in `contrib.avcodec`, and six fixes to the
compiler.

What was changed in aether-ui here before, it has taken in, and nothing is changed now.

When aether-ui is next moved, it is to `fec168bc` or later, with the ae2d that it names. AeVG's
drawing layer is in ae2d from there on, so `vg/` of ae2d is to be copied as well as `ae2d/`, its
`host.c` too, and aether-ui's own `vg/` has only what needs a window. Names and calls are the same.
The pictures are to be looked at again then.

ae3d is not vendored: neither app draws in 3D.
