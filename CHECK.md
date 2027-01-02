# How the ports are checked

    ./run-tests.sh                  # all of it
    ./run-tests.sh concaet-app      # one part: scene-kit, daw-app or concaet-app

The parts and their tests run side by side. What failed is said with its first errors, and
the rest of what it wrote is in `build/tests/`.

| | Checks | Needs |
|---|---|---|
| `tests/test_*.ae`, but for `test_ui` | documents, edits, undo and files; the sound of each instrument and effect, measured; pictures, masks and keyframes; decoding | nothing; Concaet's `test_media` the `ffmpeg` program |
| `tests/test_ui.ae` | every pane pressed, dragged and typed into, against a mock of all that is outside the window | no display |
| Concaet's `test_card` | each effect by OpenGL, held to the processor's and to the original's own numbers | EGL with OpenGL 4.1, or it says that nothing was tried; Mesa's, with no card, will do |
| Concaet's `test_whisper` | what is heard and said, by a small made-up network, held to NumPy's sums and to whisper.cpp's choices; and by Whisper's own Tiny on a real recording | for the last, `ggml-tiny.bin` in `~/.config/concaet/models` or `CONCAET_MODELS`, or it says that nothing was tried |
| `tests/spec_app.ae` | a few journeys through the real window: play, edit, record, export, save | Xvfb; PulseAudio, for recording, or that part is left out |
| `daw-app/tests/test_desk.ae` and `test_errand.ae`, again | that the window, the engine's thread and the assistant's never touch the same thing at once | ThreadSanitizer, or it is skipped |
| Concaet's `test_chain`, `test_steady` and `test_packs`, again | the same of its workers; and, of the first, that nothing is used once it has been given back | ThreadSanitizer and AddressSanitizer, or they are skipped |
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
- The translations: nobody who speaks the languages has looked at the window in them.
- macOS and Windows.
- A real graphics card: only Mesa's OpenGL, which is a program. `./card-speed.sh` compares the two
  ways on whatever there is.
- Pauses in real talk: what was listened to is a voice that FFmpeg makes, and a burst of noise.
- Beats in real music: the network says what the original's does of a drum kit made here, and nobody
  has given it a song.
- The DAW's assistant with the real Anthropic API: see below.
- Where a port differs on purpose, each app's `FEATURES.md` says so.

## By hand: the DAW's assistant

The tests answer for the API and the keychain themselves. These want a real Anthropic key, and
what is asked is charged to it:

1. With no `ANTHROPIC_API_KEY` set, open the assistant, paste a key and press Enter. It is
   asked for no more, nor after a restart. On Linux this needs `secret-tool`. Remove API key
   has it asked for again.
2. A wrong key: the answer is an error that says so, and the song is as it was.
3. Assist: "add a bass track with a simple line under the first four bars". It is there, and one
   Undo takes all of it away.
4. Ask for something that follows from that, such as "an octave lower": it knows what is meant.
5. Point: "how do I change the tempo?" The tempo is ringed, and nothing is changed.
6. Smart Fill: drag over a gap in an instrument's track, press Describe… and say what is wanted.
   The new clip keeps to the gap.
7. Settings › General › Let the assistant listen to audio, then "is this too loud?" of a clip:
   the answer has its measure in it.
8. New chat while it is still reasoning: nothing comes of what was asked.
9. `DSTUDIO_ASSISTANT_MODEL` set to a model's id: that one answers.

## The vendored Aether

A change made to it here has a test of its own beside upstream's, listed in
[`vendor/README.md`](vendor/README.md). Aether's whole suite is not vendored. It has been
run once with these changes on 0.1029.0, in a full checkout: 2,560 passed, 42 were skipped and
6 failed, which fail without the changes too, on a machine with no IPv6, for one.
