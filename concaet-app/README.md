# Concaet

A video editor: films, stills, titles and shapes on lanes, with effects, masks and
keyframes, and a film at the end of it. It is a port of
**Jareer Abdullah**'s [Concat](https://github.com/jub0t/Concat/blob/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/README.md), which is written in
Rust with the Slint UI framework. This is neither now: it is Aether, with aether-ui,
and so Concat with an *ae* in it.

![The demo film in the preview, over its eight clips on five lanes](screenshots/editor.png)
*The demo film, which is all shapes and titles, where the sun has come up.*

| | |
|---|---|
| Upstream | **[github.com/jub0t/Concat](https://github.com/jub0t/Concat)**, © 2026 Jareer Abdullah and Concat contributors |
| Licence | **GNU Affero GPL**, [AGPL-3.0-or-later](LICENSE), as upstream; [one file](engine/bungee.ae) [MPL-2.0](engine/LICENSE-Bungee.txt), as its own upstream |
| Ported from | [jub0t/Concat](https://github.com/jub0t/Concat/tree/06ae7e561e48d07a0c448d37b9db7037ec70e9dd), commit `06ae7e5`: [window](https://github.com/jub0t/Concat/tree/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat/ui), [core](https://github.com/jub0t/Concat/tree/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat-core/src) |
| Port | [`main.ae`](main.ae); `core/` the document and its edits, `engine/` decodes, composes, mixes and exports, `ui/` the panes, with [`editor.ae`](ui/editor.ae) the state behind them and [`host.ae`](ui/host.ae) all that is outside the window |
| Uses | [`scene-kit`](../scene-kit), `contrib.avcodec`; the `ffmpeg` program, to export |
| Checked | by [`tests/`](tests); effects also against the original's own reference values |

[`FEATURES.md`](FEATURES.md) goes through what it does and what is not ported, and
[`EFFECTS.md`](EFFECTS.md) how to make an effect of your own.

![The same demo in the light theme](screenshots/light.png)
*The light theme, with the accent sky.*

![What is said in a speech, as text](screenshots/transcript.png)
*Kennedy's words as Whisper hears them, one chosen to be cut. The recording is in the public domain.*

![Captions over a film, the word that is being said in yellow](screenshots/captions.png)
*Captions in the style Highlight, made of the same speech.*

![The window in Japanese, its Edit menu open](screenshots/languages.png)
*In Japanese, one of 27 languages.*

![The Filters page, each filter on a small view](screenshots/filters.png)
*The filters on the Retro shelf, and Vintage laid over the demo film.*

![The Effects page, and an effect's settings](screenshots/effects.png)
*A light leak over that, its settings at the right.*

![Color wheels and curves in the inspector](screenshots/grading.png)
*Dawn by its wheels, its shadows bluer and its lights warmer, and a curve over that.*

![The Adjust page in the inspector](screenshots/adjust.png)
*Adjust, a page that every clip with a picture has: here a warmer light on Dawn.*

![The Transitions page, and a page curl in the preview](screenshots/transitions.png)
*Night turned over like a page, to dawn.*

![A look from a .cube file on a film](screenshots/lut.png)
*A LUT brought in from a file: its card on the Adjust page, and how much of it at the right.*

![An effect made outside the app, on a film](screenshots/own-effect.png)
*An effect brought in from a folder, [`examples/sweep`](examples/sweep): its shader is run here.*

![A speed curve in the inspector](screenshots/speed.png)
*A film slowed to a quarter in its middle, and its speed on a graph of doublings.*

![A film seen through a round mask](screenshots/mask.png)
*A film with a circle for a mask, and the grips that move, size, turn and soften it. It can be
made to follow what it is on, which the original has not got.*

![Effects on a clip's sound](screenshots/sound.png)
*A clip with effects on its sound, and a layer that puts all that is heard in a hall.*

![The pauses in a talk, marked to go](screenshots/pauses.png)
*Where nobody speaks in a talk, in red: what is said stays, and so does the burst of noise before its last words.*

![A song's beats, and clips laid to them](screenshots/beats.png)
*A song's beats marked along it, its bars taller, and a film in pieces that change on them.*

![A timeline as a clip in another](screenshots/nested.png)
*The whole of the demo, eight clips, as one clip in another timeline: made smaller and turned.*

![A voiceover being recorded](screenshots/voiceover.png)
*Words being recorded over the film, with what is to be read going by.*

![A film held steady](screenshots/stabilize.png)
*A film shot by an unsteady hand, held steady, and how much larger that had to make it.*

![Adjust held to a heart](screenshots/effect-mask.png)
*An effect held to a mask: most of the colour is gone, inside the heart alone.*

![The keyframes pane](screenshots/keyframes.png)
*The same film's keys: scale, rotation and opacity, each on a line of its own.*

## A slice of the interface

The small button beside a number that steps to its key before, or the one after. It lights
under the pointer, and is dimmed where there is no key to go to. The original, in Slint, from
[`controls.slint`](https://github.com/jub0t/Concat/blob/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat/ui/inspector/controls.slint):

<!-- from https://github.com/jub0t/Concat/blob/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat/ui/inspector/controls.slint -->
```slint
component KeyButton inherits Rectangle {
    in property <Glyph> glyph;
    in property <bool> filled;
    in property <bool> enabled: true;
    in property <color> tint: Theme.fg-dim;

    callback clicked();

    width: 17px;
    height: 17px;
    border-radius: Theme.r-xs;
    background: touch.has-hover && root.enabled ? Theme.field : Colors.transparent;
    opacity: root.enabled ? 1.0 : 0.35;

    Icon {
        glyph: root.glyph;
        size: 11px;
        filled: root.filled;
        tint: touch.has-hover && root.enabled ? Theme.fg : root.tint;
    }

    touch := TouchArea {
        enabled: root.enabled;
        mouse-cursor: pointer;
        clicked => { root.clicked(); }
    }
}
```

The port, from [`ui/widgets.ae`](ui/widgets.ae). What the component takes as properties and
gives back by a callback are a function's parameters, and what is nested in it are blocks:

<!-- from concaet-app/ui/widgets.ae -->
```
_key_button(_ctx: ptr, x: float, y: float, d: string, ink: int, live: bool, label: string, press: @keep fn) {
    element(_ctx, x, y, 17.0, 17.0) {
        strong = 1.0
        if !live { strong = 0.35 }
        if live && hovering(label) { wash(0.0, 0.0, 17.0, 17.0, tokens.R_XS, tokens.FIELD, 1.0) }
        faded(strong) { icon(d, 3.0, 3.0, 11.0, ink) }
        if live { touch_area(label) { clicked() callback { call(press) } } }
    }
}
```

Slint works out again whatever depends on `enabled` or the pointer when they change. Here the
surface is built again, and draws what it finds, so a button that is not to be pressed simply
has no `touch_area`.

`element`, `wash`, `faded` and `touch_area` are [`scene-kit`](../scene-kit)'s, drawn on a
canvas of aether-ui's. The window around them is laid out with aether-ui's own `window`,
`vstack` and `hstack`, in the same style of blocks, in [`main.ae`](main.ae).

## An ease, solved

How far along an eased move is at a moment: Newton's steps, on the way to a CSS timing
curve. These are the loops of both and not the whole functions. The original, in Rust, from
[`animate.rs`](https://github.com/jub0t/Concat/blob/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat-core/src/animate.rs):

<!-- from https://github.com/jub0t/Concat/blob/06ae7e561e48d07a0c448d37b9db7037ec70e9dd/src/crates/concat-core/src/animate.rs -->
```rust
for _ in 0..8 {
    let error = bezier_axis(x1, x2, t) - x;
    if error.abs() < 1e-7 {
        return bezier_axis(y1, y2, t);
    }
    let slope = bezier_axis_slope(x1, x2, t);
    if slope.abs() < 1e-9 {
        break;
    }
    t -= error / slope;
}
```

The port, from [`core/animate.ae`](core/animate.ae):

<!-- from concaet-app/core/animate.ae -->
```
for (i = 0; i < 8; i++) {
    off = _axis(k.x1, k.x2, t) - x
    if math.abs_float(off) < 0.0000001 { return _axis(k.y1, k.y2, t) }
    s = _slope(k.x1, k.x2, t)
    if math.abs_float(s) < 0.000000001 { break }
    t = t - off / s
}
```

## Running it

    ../build.sh concaet-app && ../build/concaet-app.sh [Film.concat]

It opens on a start screen, which has the demo.

## How it is checked

    ../run-tests.sh concaet-app

builds it and runs all of its tests. For one of them alone, which is faster:

    . ../env.sh && ae build tests/test_animate.ae --quick --lib . --lib ../scene-kit \
        --lib ../vendor/aether-ui --lib ../vendor/aether -o /tmp/test_animate && /tmp/test_animate

Not covered: a project saved by the original; pictures set beside the original's, but for
the effects; long films and 4K; macOS and Windows. More in [`CHECK.md`](../CHECK.md).

The pictures are made by

    ../screenshots.sh concaet-app

which runs [`tests/shots.ae`](tests/shots.ae) over the demo and a film of slow colours that
it makes.

## Licence

Copyright 2026 Jareer Abdullah and Concat contributors. AGPL-3.0-or-later, see
[LICENSE](LICENSE). The Hanken Grotesk typeface is under the
[SIL Open Font Licence](assets/fonts/LICENSE-HankenGrotesk.txt), the icons are
[Lucide's](assets/LICENSE-Lucide.txt), and the time stretcher is ported from
[Bungee](https://github.com/bungee-audio-stretch/bungee), © Parabola Research Limited, whose file
[`engine/bungee.ae`](engine/bungee.ae) stays under the [MPL-2.0](engine/LICENSE-Bungee.txt):
being among files under the AGPL does not make it one of them. The translations in
[`assets/locales`](assets/locales) are Concat's own files, under its licence. The weights of the network that
hears beats, [`assets/beat-this`](assets/beat-this), are © the Institute of Computational
Perception, JKU Linz, and [MIT](assets/beat-this/LICENSE). Those of the one that tells speech,
[`assets/silero`](assets/silero), are © the Silero Team and [MIT](assets/silero/LICENSE); how it is
run follows [whisper.cpp](https://github.com/ggml-org/whisper.cpp), © The ggml authors and
[MIT](assets/silero/LICENSE-whisper.cpp) as well. So does how OpenAI's Whisper, which hears what is
said, is run, in `engine/whisper.ae` and `engine/saying.ae`; its weights are not here.

This is not Concat, and its author does not endorse it. Concat's name and logo are not licensed
with its source: this port has a name of its own, Concaet, and no logo. It still opens and
writes Concat's projects, so what is in those is called as Concat has it: `.concat` files, and
effects such as `concat.glow`.
