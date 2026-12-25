# How the ports are checked

    ./run-tests.sh                  # all of it
    ./run-tests.sh concat-app       # one part: scene-kit, daw-app or concat-app

The parts and their tests run side by side. What failed is said with its first errors, and
the rest of what it wrote is in `build/tests/`.

| | Checks | Needs |
|---|---|---|
| `tests/test_*.ae`, but for `test_ui` | documents, edits, undo and files; the sound of each instrument and effect, measured; pictures, masks and keyframes; decoding | nothing; Concat's `test_media` the `ffmpeg` program |
| `tests/test_ui.ae` | every pane pressed, dragged and typed into, against a mock of all that is outside the window | no display |
| `tests/spec_app.ae` | a few journeys through the real window: play, edit, record, export, save | Xvfb; PulseAudio, for recording, or that part is left out |
| `daw-app/tests/test_desk.ae`, again | that the window and the engine's thread never touch the same thing at once | ThreadSanitizer, or it is skipped |
| `addresses.awk` | the C that is made of each app, for a fault of Aether's that a test can miss: see [`GAPS.md`](GAPS.md) | nothing |
| `./check-docs.sh` | these pages: links, the numbers in the table, and that excerpts are the files' own lines | the network, for the originals' side; `--offline` leaves that out |

Edits are undone and compared with the file they began as, so a command that undoes
nearly everything fails. An effect or an instrument is asked for the same sound in blocks of
different sizes, and has to give the same to the last bit or near it.

## What this does not cover

- Nobody has judged the sound by ear, or set either port beside its original, running.
- No file saved by an original by hand has been opened. The DAW's has been through the
  original's own loader and saver and back, with nothing lost; Concat's was read off its source.
- Real sound cards, microphones and keyboards. The tests have a virtual card whose
  microphone hears its speakers, and a stand-in for ALSA's keyboards.
- macOS and Windows.
- Where a port differs on purpose, each app's `FEATURES.md` says so.

## The vendored Aether

A change made to it here has a test of its own beside upstream's, listed in
[`vendor/README.md`](vendor/README.md). Aether's whole suite is not vendored. It has been
run once with these changes on 0.1029.0, in a full checkout: 2,558 passed, 42 were skipped and
7 failed. Of those, 6 fail without the changes too, on a machine with no IPv6, for one; and one,
about time limits, passes by itself, with them and without.
