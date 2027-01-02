# Vendored sources

| Directory | From | Commit | Licence |
|---|---|---|---|
| `aether/` | https://github.com/aether-lang-dev/aether | `38efac3e0b944a3668d50ec113bd53091fdb1781` (0.1061.0) | MIT, `aether/LICENSE` |
| `aether-ui/` | https://github.com/aether-lang-dev/aether-ui | `243b42a08bd7e253fd2b0b68d1bfa99e9c02da96` | MIT, stated in `aether-ui/README.md` |
| `ae2d/`, which aether-ui draws with | https://github.com/aether-lang-dev/ae2d | `1f3ae227e839487b15e60b51aa3629e24b1184fc`, the one aether-ui names | MIT, `ae2d/LICENSE` |

The first commit of each, and of each later version, is upstream's files, unchanged. What was left out is
whole directories a build does not read: Aether's `tests`, `docs` (but for
`closures-and-builder-dsl.md`), `examples`, `benchmarks`, `editor` and `contrib`
(but for `avcodec` and `midi`); aether-ui's `apps`, `asks`, `benchmarks`, `examples`, `docs/design`, `vg/test`
and `tests` (but for `tests/lib`), and what it has of its own at its top; ae2d's `tests`, `vg/test`
and `web`.

A change made here is a commit of its own after that one, so `git log -p -- vendor/aether`
back to the last "unchanged" shows what differs from upstream and can be sent back.

## Changed here

- **aether, `compiler/analysis/typechecker.c`**: W1901, for a push into a struct
  parameter's slice that nothing sees (`test_lost_push_warns.sh`).

What else was changed here before, Aether has taken in: capture and `set_period` in `std.audio`,
the mutex of `std.sync`, `contrib.midi`, `seek` in `contrib.avcodec`, and six fixes to the
compiler.

What was changed in aether-ui here before, it has taken in, and nothing is changed now.

AeVG, `vg`, is in both: its drawing layer is ae2d's, and what of it needs a window aether-ui's. The
two folders are one package, so a build is given both, as the scripts here do.

ae3d is not vendored: neither app draws in 3D.
