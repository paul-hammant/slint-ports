# Vendored sources

| Directory | From | Commit | Licence |
|---|---|---|---|
| `aether/` | https://github.com/aether-lang-dev/aether | `d0927db2d922d07976228f022d7bad4b90da1f02` (0.1022.0) | MIT, `aether/LICENSE` |
| `aether-ui/` | https://github.com/aether-lang-dev/aether-ui | `a9cab6f743818620aa87af03d5f66cafda54d83c` | MIT, stated in `aether-ui/README.md` |

The first commit of each is upstream's files, unchanged. What was left out is
whole directories a build does not read: Aether's `tests`, `docs` (but for
`closures-and-builder-dsl.md`), `examples`, `benchmarks`, `editor` and `contrib`
(but for `avcodec`); aether-ui's `apps`, `examples`, `docs/design`, `vg/test` and
`tests` (but for `tests/lib`).

A change made here is a commit of its own after that one, so
`git log -p -- vendor/aether` shows what differs from upstream and can be sent back.

ae3d is not vendored: neither app draws in 3D.
