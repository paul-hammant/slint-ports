# Fixtures

Made up for the screenshots, and nobody's own.

- `Break.dsproj`: a song with one clip of sound, warped, with two of its markers pulled off
  the beat. Its sound, eight hits at 100 to the minute, is synthesised by `tests/shots.ae`
  and so is not kept here.

`shapes.txt`: notes, and what to do to them, for `test_shape.ae`: made up at random. The sum it
is held to is of what the original's own `shape.rs` gives for them.

`steps.txt`: for `test_steps.ae`, 80 rows of notes made up at random, each with the cells that
the original's own `steps.rs` reads from them and the notes it makes of those again.

`smart.txt`: for `test_smart_quantize.ae`, sixty lots of notes at random, each with what the
original's `smart_quantize.rs` makes of them.

`saved-by-device.json`: a song that this port wrote, opened and saved by the original's own
code at 2988be7 (`dstudio-core`, `persist::load` and `persist::save`).
