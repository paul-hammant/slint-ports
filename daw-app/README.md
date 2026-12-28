# daw-app

A digital audio workstation: a timeline of sound and notes, a piano roll, a mixer, 45
instruments and effects, and recording. It is a port of
[Device DAW](https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/README.md) from Rust, Slint and C++.

![Four tracks and a return on the timeline, with the bass track's devices below](screenshots/song.png)
*The demo song. The bass track is selected, and below are its strip, synth and distortion.*

| | |
|---|---|
| Upstream | **[github.com/devicedaw/device](https://github.com/devicedaw/device)**, © 2026 Chris Laupama and the Device DAW contributors |
| Licence | **GNU Affero GPL**, [AGPL-3.0-or-later](LICENSE), as upstream |
| Ported from | [devicedaw/device](https://github.com/devicedaw/device/tree/2988be7fbffcc00a51604752149894da3efd2ad3), commit `2988be7`: [window](https://github.com/devicedaw/device/tree/2988be7fbffcc00a51604752149894da3efd2ad3/crates/dstudio-app/ui), [document](https://github.com/devicedaw/device/tree/2988be7fbffcc00a51604752149894da3efd2ad3/crates/dstudio-core/src), [engine](https://github.com/devicedaw/device/tree/2988be7fbffcc00a51604752149894da3efd2ad3/engine/src) |
| Port | [`main.ae`](main.ae); `core/` the document, `engine/` the sound, `ui/` the panes, with [`studio.ae`](ui/studio.ae) the state behind them and [`host.ae`](ui/host.ae) all that is outside the window |
| Uses | [`scene-kit`](../scene-kit), `std.audio`, `contrib.midi` |
| Checked | by [`tests/`](tests); the engine's thread also by ThreadSanitizer |

[`FEATURES.md`](FEATURES.md) goes through what it does and what is not ported.

![The mixer, a strip to each track](screenshots/mixer.png)
*The mixer, with the return set off from the tracks, and the master at the right.*

![Synth V2's modulation matrix](screenshots/synth.png)
*Synth V2 playing one of its hundred sounds, at the page that lists what moves what.*

![A clip of sound with its beats pinned](screenshots/warping.png)
*A drum loop made at 100 to the minute in a song at 112. The pins hold two of its hits to
the beat, one of them early.*

![A clip's notes, with a curve drawn over them](screenshots/shape.png)
*Chords from the library, played in place of the clip's own, with the curve of their loudness
being drawn.*

![An equaliser's large window, with its meters](screenshots/window.png)
*An effect's large window, with all its controls and its meters.*

![The assistant's panel, with the third of its first steps ringed](screenshots/assistant.png)
*The assistant, before it has a key, showing somebody new around.*

![The settings, at the keys](screenshots/settings.png)
*The settings, asking for a key.*

![The mixer in light colours](screenshots/light.png)
*The light theme, from the gear menu.*

## A slice of the interface

The switch that turns an effect on and off. The original, in Slint, from
[`widgets.slint`](https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/crates/dstudio-app/ui/widgets.slint):

<!-- from https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/crates/dstudio-app/ui/widgets.slint -->
```slint
export component Switch inherits Rectangle {
    in property <bool> on;
    callback toggled;
    // Right press: the control menu (absolute window position; callers subtract the menu bar).
    callback context(length, length);
    width: 20px; height: 11px;
    border-radius: self.height / 2;
    background: on ? Tokens.value-blue : Tokens.ink(#3a3b40);
    Rectangle {
        x: root.on ? root.width - self.width - 1px : 1px;
        width: 9px; height: 9px; border-radius: 4.5px;
        background: Tokens.ink(#ffffff);
    }
    TouchArea {
        clicked => { root.toggled(); }
        pointer-event(e) => { if (e.kind == PointerEventKind.down && e.button == PointerEventButton.right) { root.context(self.absolute-position.x + self.mouse-x, self.absolute-position.y + self.mouse-y); } }
    }
}
```

The port, from [`ui/widgets.ae`](ui/widgets.ae). A function takes the place of a component,
and the blocks after its elements say what is in them, down to the closure that a click
calls:

<!-- from daw-app/ui/widgets.ae -->
```
switch_(_ctx: ptr, x: float, y: float, on: bool, lit: int, label: string, press: @keep fn) -> ptr {
    ptr hit = null
    element(_ctx, x, y, 20.0, 11.0) {
        fill = 0x3a3b40
        at = 5.5
        if on { fill = lit  at = 14.5 }
        wash(0.0, 0.0, 20.0, 11.0, 5.5, fill, 1.0)
        circle(at, 5.5, 4.5, tokens.WHITE)
        hit = touch_area(label) { clicked() callback { call(press) } }
    }
    return hit
}
```

Slint works out again whatever depends on `on` when it changes. Here the surface is built
again from the song, and draws what it finds. The original's right-click menu is put on by
whoever uses the switch, which is what `hit` is given back for.

`element`, `wash`, `circle` and `touch_area` are [`scene-kit`](../scene-kit)'s, drawn on a
canvas of aether-ui's. The window around them is laid out with aether-ui's own `window`,
`vstack` and `hstack`, in the same style of blocks, in [`main.ae`](main.ae).

## A slice of the engine

One slice of a drum loop at a moment in the song, going quiet as it runs out. The original,
in C++, from [`warp.cpp`](https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/engine/src/warp.cpp):

<!-- from https://github.com/devicedaw/device/blob/2988be7fbffcc00a51604752149894da3efd2ad3/engine/src/warp.cpp -->
```cpp
bool read(const WarpSlice& s, int64_t t, float& a, float& b) const noexcept {
    const double pos = s.source + static_cast<double>(t - s.start) * rate;
    if (pos >= s.end) return false;
    sampler::read_frame(tables, cutoff, clip.src_l, clip.src_r, clip.source_frames, pos, a, b);
    const double left = s.end - pos;
    if (left < fade) {
        const auto w = static_cast<float>(left / fade);
        a *= w;
        b *= w;
    }
    return true;
}
```

The port, from [`engine/warping.ae`](engine/warping.ae). It also plays backwards, which the
original does from a reversed copy of the file:

<!-- from daw-app/engine/warping.ae -->
```
_read_cut(sinc: float[], s: Sound, c: Cut, f: long, step: float, cut: int, level: float, one: float[], y: float[]) {
    way = 1.0
    if c.end < c.source { way = -1.0 }
    pos = c.source + (f - c.start) * step * way
    left = (c.end - pos) * way
    if left <= 0.0 { return }
    voices.read_frame(sinc, cut, s, pos, one)
    v = level
    if left < FADE * s.rate { v = v * left / (FADE * s.rate) }
    y[0] = y[0] + one[0] * v
    y[1] = y[1] + one[1] * v
}
```

## Running it

    ../build.sh daw-app && ../build/daw-app.sh [Song.dsproj]

With no song it opens the demo.

## How it is checked

    ../run-tests.sh daw-app

builds it and runs all of its tests. For one of them alone, which is faster:

    . ../env.sh && ae build tests/test_warp.ae --quick --lib . --lib ../scene-kit \
        --lib ../vendor/aether-ui --lib ../vendor/aether -o /tmp/test_warp && /tmp/test_warp

Not covered: how it sounds to a person; a real sound card, microphone or keyboard, for
which there are stand-ins; a song saved by the original; macOS and Windows. The
stretcher is not the original's, and will not sound quite the same. More in
[`CHECK.md`](../CHECK.md).

The pictures are made by

    ../screenshots.sh daw-app

which runs [`tests/shots.ae`](tests/shots.ae) over the demo song and
[a song made up for it](tests/fixtures/README.md).

## Licence

Copyright 2026 Chris Laupama and the Device DAW contributors. AGPL-3.0-or-later, see
[LICENSE](LICENSE). The Inter typeface is under the
[SIL Open Font Licence](assets/fonts). This is not the official Device DAW, and its authors
do not endorse it.
