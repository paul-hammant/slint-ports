# Making an effect

An effect is a folder with two files, as in the original: `effect.toml` says what it is and what may
be set, and a shader in WGSL gives each pixel its colour. [`examples/sweep`](examples/sweep) is a
whole one to start from, and all of the app's own are in [`assets/effects`](assets/effects).

**To use one**, press *Import an effect* on the Effects, Filters or Transitions page and choose its
`effect.toml`. The folder is copied to `~/.config/concaet/effects`, for every project. To work
on it, change the files there and press *Reload*. What is wrong is said with its line.

| `kind` | Its shader has | It goes |
|---|---|---|
| `effect` | `fn effect(uv: vec2<f32>) -> vec4<f32>` | on a clip |
| `filter` | the same, and there is an Intensity as well | on a layer |
| `transition` | `fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32>`, named in `[transition]` and not `[wgsl]` | where two clips meet |
| `audio` | no shader, but a `chain` of FFmpeg's filters under `[ffmpeg]`, with `{sums}` in it on the settings: [`concat.radio`](assets/effects/concat.radio) is one | on the sound of a clip |

Colours are in light, 1.0 being white, unless `[wgsl]` has `space = "display"` or `"log"`. A shader
has the picture by `sample(uv)`, or `from_at(uv)` and `to_at(uv)` in a transition; its settings in
`params`; and `frame.size`, `frame.time` and `frame.clip_time`, in pixels and seconds. The functions
of the original's library are there too, such as `luma`, `exposure`, `hash` and `soften`: they are all
in [`shader_library.ae`](engine/shader_library.ae). It may draw first into smaller pictures of its
own, by `[[wgsl.pass]]`: [`concat.halation`](assets/effects/concat.halation) does.

## What differs from the original

- A shader is read and checked here, and then run by the graphics card, through OpenGL, or by all the
  processor's cores where there is no card that will do. The two are held to the same picture. By
  the processor, in a preview half the size of the film on four cores, nearly all take 5 to 50 ms a
  frame, and a long blur up to 250, which plays with frames dropped. It exports as it should.
- A title's reveal and `[[replaces]]` are not read, and a choice's values are 0, 1, 2 and on.
- A project that is saved keeps a copy of the effects it uses in a folder beside it, and has them from
  there on a computer that has not got them. Send the two together.
