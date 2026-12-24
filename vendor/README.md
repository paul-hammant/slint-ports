# Vendored sources

| Directory | From | Commit | Licence |
|---|---|---|---|
| `aether/` | https://github.com/aether-lang-dev/aether | `c6a9f5b0b7a49c61175120d6d19dc24e17e26745` (0.1025.0, by its tag, before its release) | MIT, `aether/LICENSE` |
| `aether-ui/` | https://github.com/aether-lang-dev/aether-ui | `a9cab6f743818620aa87af03d5f66cafda54d83c` | MIT, stated in `aether-ui/README.md` |

The first commit of each, and of each later version, is upstream's files, unchanged. What was left out is
whole directories a build does not read: Aether's `tests`, `docs` (but for
`closures-and-builder-dsl.md`), `examples`, `benchmarks`, `editor` and `contrib`
(but for `avcodec`); aether-ui's `apps`, `examples`, `docs/design`, `vg/test` and
`tests` (but for `tests/lib`).

A change made here is a commit of its own after that one, so `git log -p -- vendor/aether`
back to the last "unchanged" shows what differs from upstream and can be sent back.

## Changed here

- **aether, `compiler/codegen/codegen_stmt.c`**: `return v` from a `-> T!` function
  takes a reference and wraps a variant, as `return v, ""` did. Before, a struct or
  sum holding a slice was freed twice. `tests/syntax/test_result_value_slot_owned.ae`.
- **aether, `compiler/codegen/codegen_stmt.c`**: a struct a call returns, passed where a
  sum, an optional or a tuple holds it, is released once and not twice
  (`test_variant_argument_owned_once.ae`).
- **aether, `compiler/codegen/codegen_expr.c`**: `f([1, 2][..])` compiles
  (`test_array_literal_viewed.ae`).
- **aether, `compiler/codegen/codegen_expr.c`**: a variable that a closure writes is the
  same one in the closures within a sibling, where it did not compile; and `Out { v: k.a }`
  is no write of `k` (`test_shared_capture_nested.ae`).
- **aether, `compiler/parser/parser.c`**: `for (long i = …)` (`test_for_long.ae`).
- **aether, `compiler/analysis/typechecker.c`**: W1009, for a push into a struct
  parameter's slice that nothing sees (`test_lost_push_warns.sh`).
- **aether, `contrib/avcodec`**: `seek` to the keyframe before a time and `duration_ms`;
  it only decoded forward from the start. `pts_ms` is set for the frames a decoder
  held back to the end of the file, counts from the stream's start and is rounded.
- **aether, `std/audio`**: capture (`capture_devices`, `capture_open`, `capture_read`), and
  `stream_heard_at` and `capture_taken_at`, which say what was being played as each
  captured frame was heard. `test_audio_capture.ae` plays clicks and finds them where
  there is a loopback.
  `set_period` chooses how much the device asks for at a time, so how soon it is heard.
- **aether, `std/sync`**: `mutex_new`, `mutex_lock`, `mutex_unlock`, `mutex_free`.
- **aether, `contrib/midi`** (new): MIDI inputs by the ALSA sequencer, each message
  with the time it came. `fake_seq.c` is a keyboard for tests.
- **aether-ui, `backend/aether_ui_gtk4.c`**: a file dialog takes the answer a driver has
  queued (`POST /prompts/answer`) in a window on screen, not only headless, where GTK
  lays nothing out for a spec to read.
- **aether-ui, `vg/module.ae`**: `nodes_wanted` and `nodes_publish`, so a canvas drawn
  without a scene can answer `GET /canvas/{id}/nodes`.

ae3d is not vendored: neither app draws in 3D.
