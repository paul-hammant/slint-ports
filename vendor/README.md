# Vendored sources

| Directory | From | Commit | Licence |
|---|---|---|---|
| `aether/` | https://github.com/aether-lang-dev/aether | `f2786adc2bef44418dbf77615d7eca6b2a6863f5` (0.1062.0) | MIT, `aether/LICENSE` |
| `aether-ui/` | https://github.com/aether-lang-dev/aether-ui | `0a8574ca30aa4d70d40d844e942115de16ddb9f3` | MIT, stated in `aether-ui/README.md` |
| `ae2d/`, which aether-ui draws with | https://github.com/aether-lang-dev/ae2d | `76e75fe7a418cba8a3a9a5a5db94d5e406222c75`, the one aether-ui names | MIT, `ae2d/LICENSE` |

The first commit of each, and of each later version, is upstream's files, unchanged. What was left out is
whole directories a build does not read: Aether's `tests`, `docs` (but for
`closures-and-builder-dsl.md`), `examples`, `benchmarks`, `editor` and `contrib`
(but for `avcodec` and `midi`); aether-ui's `apps`, `asks`, `benchmarks`, `examples`, `docs/design`, `vg/test`
and `tests` (but for `tests/lib`), and what it has of its own at its top; ae2d's `tests`, `vg/test`
and `web`.

## Changed here

Nothing, now: each is upstream's files as they are. A change that has to be made here is a commit
of its own after the one that vendors, so that it can be sent back.

What was changed here before, Aether has taken in: capture and `set_period` in `std.audio`, the
mutex of `std.sync`, `contrib.midi`, `seek` in `contrib.avcodec`, six fixes to the compiler, and a
warning, W1014, for a push that is lost. So has aether-ui what was changed in it.

AeVG, `vg`, is in both: its drawing layer is ae2d's, and what of it needs a window aether-ui's. The
two folders are one package, so a build is given both, as the scripts here do.

ae3d is not vendored: neither app draws in 3D.
