# The original's effects, filters and transitions

From [Concat](https://github.com/jub0t/Concat/tree/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat-effects/packages)
at `06ae7e5`, unchanged, © 2026 Jareer Abdullah and Concat contributors, AGPL-3.0-or-later: the 133 that
do something to a picture, and the 25 on sound.

The app runs these shaders itself, on the processor, and has FFmpeg do those on sound. [EFFECTS.md](../../EFFECTS.md) says how one is
written, and any of these is an example of it. `tests/test_packs.ae` holds each to the reference
values that the original gives for it, and `tests/test_chain.ae` those on sound to its chains.
