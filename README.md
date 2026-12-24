# slint-ports

Two desktop apps written in Rust with [Slint](https://slint.dev), ported to
[Aether](https://github.com/aether-lang-dev/aether) and
[aether-ui](https://github.com/aether-lang-dev/aether-ui). No Slint and no Rust is left.

| | Ported from | What it is |
|---|---|---|
| [`daw-app/`](daw-app/README.md) | [devicedaw/device](https://github.com/devicedaw/device) at `2988be7` | a digital audio workstation |
| [`concat-app/`](concat-app/README.md) | [jub0t/Concat](https://github.com/jub0t/Concat) at `06ae7e5` | a video editor |
| `scene-kit/` | written here | what both share: a drawn element tree, menus, sound output |
| `vendor/` | upstream | Aether and aether-ui, with [the changes made here](vendor/README.md) |

Both are the core of their original and not all of it. Each README lists what is
ported and what is not.

## Build, run, test

Linux with GTK 4. On Debian or Ubuntu:

    apt install build-essential pkg-config libgtk-4-dev libavformat-dev libavcodec-dev \
        libavutil-dev libswscale-dev libswresample-dev libpcre2-dev ffmpeg xvfb pulseaudio

    ./build.sh              # the first time builds the vendored Aether too
    build/daw-app.sh
    build/concat-app.sh
    ./run-tests.sh          # or: ./run-tests.sh concat-app

aether-ui also has macOS and Windows backends; the apps have only been run on Linux.

## The markup

The panes are written in Aether's builder DSL
(`vendor/aether/docs/closures-and-builder-dsl.md`), kept near the Slint
components they came from: elements nest, and handlers sit where Slint has them.

    rectangle(x, y, w, h, tokens.R_SM, fill) {
        text_in(text, tokens.FS, BOLD, CENTER, ink)
        touch_area(label) { clicked() callback { call(press) } }
    }

The difference is that nothing is bound. A pane is a function of the state; when
the state changes the pane is built again. Panes keep nothing and touch no file:
`ui/studio.ae` and `ui/editor.ae` hold the state, and whatever is outside the
window is handed to them as a `Host`, a struct of functions.

## Tests

| | Checks | Needs |
|---|---|---|
| `test_core`, `test_automation`, `test_tempo`, `test_engine`, `test_devices`, `test_dynamics`, `test_modulation`, `test_tone`, `test_space`, `test_notes`, `test_takes`, `test_recorder`, `test_desk`, `test_picture`, `test_animate`, `test_media` | documents, commands, files, sound, pictures, keyframes, masks | nothing; `test_media` the `ffmpeg` program |
| `test_desk`, again | that the window and the engine's thread never touch the same thing at once | ThreadSanitizer; skipped without |
| `test_ui` | every pane pressed, dragged and typed into, against a mock `Host` | no display |
| `spec_app` | a few journeys in the real window | Xvfb; with PulseAudio, recording too |

## Licence

Both apps stay under AGPL-3.0-or-later, as their originals are, and so is
`scene-kit`. Copyright in the originals stays with their authors, named at the
head of each file and in each app's README. Aether and aether-ui are MIT.
