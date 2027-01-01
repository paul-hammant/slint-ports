# slint-ports

Two desktop apps, a music studio and a video editor, written in
[Aether](https://github.com/aether-lang-dev/aether) with its
[aether-ui](https://github.com/aether-lang-dev/aether-ui) toolkit. Both began as Rust and
[Slint](https://slint.dev) and were ported by hand: no Rust and no Slint is left, and
neither is the C++ of the studio's engine. Each is the core of its original and not all
of it.

| Upstream | Whose it is | Written in | Its port here, in Aether and aether-ui | Licence, of both |
|---|---|---|---|---|
| **[github.com/jub0t/Concat](https://github.com/jub0t/Concat)** | **Jareer Abdullah**, © 2026, and Concat contributors | Rust, and the Slint UI framework | **Concaet**, in [`concaet-app/`](concaet-app/README.md) | **GNU Affero GPL**, [AGPL-3.0-or-later](concaet-app/LICENSE) |
| **[github.com/devicedaw/device](https://github.com/devicedaw/device)** | **Chris Laupama**, © 2026, and the Device DAW contributors | Rust, the Slint UI framework, and C++ | [`daw-app/`](daw-app/README.md) | **GNU Affero GPL**, [AGPL-3.0-or-later](daw-app/LICENSE) |

Concat is the work of Jareer Abdullah, who designed it and wrote it in Rust with the Slint UI
framework. The port here is called Concaet, and is neither now: every line of the app is Aether,
and its window is aether-ui's. What it does and how it looks are still Concat's.

The Affero GPL asks that whoever passes on a changed version, or lets people use one over a
network, offers them its source under the same licence.

What the originals are, and what each is for, is best read from their authors:
[Device DAW](https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/README.md) and [Concat](https://github.com/jub0t/Concat/blob/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/README.md). The links from here on go to the
commits that were ported. Neither author has a part in these ports or endorses them.

| Port | Screenshots | Uses | Tests | Original |
|---|---|---|---|---|
| [`daw-app/`](daw-app/README.md), a digital audio workstation | 9 | `scene-kit`; `std.audio`, `contrib.midi`, and an engine of its own | 808 | [Device DAW's window](https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/crates/dstudio-app/ui/app.slint) and [engine](https://github.com/devicedaw/device/tree/2988be7fbffcc00a51604752149894da3efd2ad3/engine/src) |
| [`concaet-app/`](concaet-app/README.md), Concaet, a video editor | 17 | `scene-kit`; `contrib.avcodec` over FFmpeg, and a compositor of its own | 415 | [Concat's window](https://github.com/jub0t/Concat/blob/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat/ui/app.slint) and [core](https://github.com/jub0t/Concat/tree/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat-core/src) |

[![The studio, with its demo song](daw-app/screenshots/song.png)](daw-app/README.md)
[![The editor, with its demo film](concaet-app/screenshots/editor.png)](concaet-app/README.md)

## The markup

The panes are in Aether's
[builder DSL](vendor/aether/docs/closures-and-builder-dsl.md), and stay near the Slint
components they came from: elements nest, and handlers sit where Slint has them. This is
the "Add track" button in each, whole.

Slint, from [`app.slint`](https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/crates/dstudio-app/ui/app.slint):

<!-- from https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/crates/dstudio-app/ui/app.slint -->
```slint
component AddTrackButton inherits Rectangle {
    property <color> ink: ta.has-hover ? Tokens.ink(#ffffffb3) : Tokens.ink(#ffffff66);
    Path {
        x: 10.2px; y: (root.height - 10.2px) / 2; width: 10.2px; height: 10.2px;
        viewbox-width: 12; viewbox-height: 12;
        commands: "M6 1.75V10.25M1.75 6H10.25"; stroke: root.ink; stroke-width: 1.36px; stroke-line-cap: round;
    }
```

Aether, from [`ui/timeline.ae`](daw-app/ui/timeline.ae):

<!-- from daw-app/ui/timeline.ae -->
```
element(0.0, TOP, tokens.LANE_X, 39.0) {
    ink = 0x747579
    if hovering("Add track") { ink = 0xbababc }
    path_icon(icons.PLUS, 8.0, 13.5, 12.0, 1.6, ink)
    text_at(25.5, 19.5, "Add track", 10.2, paint.BOLD, ink)
    mx, my = menu.window_xy(8.0, 30.0)
    touch_area("Add track") { clicked() callback { _add_menu(st, mx, my) } }
}
```

The difference is that nothing is bound. A pane is a function of the state, and is built
again when that changes. Panes keep nothing and touch no file: one file in each app holds
the state, and whatever is outside the window is handed to it as a struct of functions,
which is how the tests press every pane with no window at all.

## Running them

    ./build.sh              # the first time builds the vendored Aether too
    build/daw-app.sh        # or build/concaet-app.sh

Linux, with GTK 4. On Debian or Ubuntu the packages are:

    apt install build-essential pkg-config libgtk-4-dev libavformat-dev libavcodec-dev \
        libavutil-dev libswscale-dev libswresample-dev libpcre2-dev ffmpeg xvfb pulseaudio

aether-ui also has macOS and Windows backends; the apps have only been run on Linux.

## What is here

| | |
|---|---|
| [`daw-app/`](daw-app/README.md), [`concaet-app/`](concaet-app/README.md) | an app each: `core/` its document, `engine/` its sound or pictures, `ui/` its panes, `tests/` |
| [`scene-kit/`](scene-kit) | what both share: a drawn element tree, menus, sound in and out |
| [`vendor/`](vendor/README.md) | Aether, aether-ui and the ae2d it draws with |
| [`build.sh`](build.sh) | builds the apps |
| [`run-tests.sh`](run-tests.sh) | every test |
| [`screenshots.sh`](screenshots.sh) | makes the pictures again |
| [`card-speed.sh`](card-speed.sh) | times Concaet's effects and whole frames by your graphics card and by the processor, and says whether they look the same |
| [`check-docs.sh`](check-docs.sh) | that the links, numbers and excerpts in these pages are right |
| [`CHECK.md`](CHECK.md) | how a port is checked, and what that leaves out |
| [`GAPS.md`](GAPS.md) | what is still in the way in Aether and aether-ui |

## How a port is checked

`./run-tests.sh` runs all of it, in a couple of minutes: the documents, files, sound and
pictures by themselves; every pane pressed, dragged and typed into against a stand-in for
the world outside; and a few journeys through the real window, on a display nobody sees.
Nobody has judged the sound by ear, nor set the ports beside the originals running.
[`CHECK.md`](CHECK.md) says what is covered and what is not.

## Branches and licence

Everything is on one branch. The originals are in their own repositories. Of their files,
Concat's effects are here as it has them, in
[`concaet-app/assets/effects`](concaet-app/assets/effects/README.md), and so are the shader functions
those use, in [`shader_library.ae`](concaet-app/engine/shader_library.ae).

Both apps stay under the GNU Affero General Public License, AGPL-3.0-or-later, as their
originals are, and so is `scene-kit`: [LICENSE](LICENSE). Copyright in the originals stays with
their authors, named at the head of each file and in each app's README. One file,
[`bungee.ae`](concaet-app/engine/bungee.ae), is not under the AGPL: it is ported from Bungee, and
stays under Bungee's [MPL-2.0](concaet-app/engine/LICENSE-Bungee.txt) wherever it is. The weights
of the network that hears beats, in [`beat-this`](concaet-app/assets/beat-this), are
[MIT](concaet-app/assets/beat-this/LICENSE), as are those of the one that tells speech, in
[`silero`](concaet-app/assets/silero/LICENSE). Aether,
aether-ui and ae2d are MIT, as [`vendor/`](vendor/README.md) says of each.
