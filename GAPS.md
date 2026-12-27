# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There is none in Aether
at 0.1039.0, and one in aether-ui at `5575413`. The one change made here is a warning that Aether
does not give: [vendored sources](vendor/README.md).

## vg measures text in one face only

`vg.text_width`, `text_extent` and `ellipsize` go by the serif face that `text` has when none is
named, and take no other. Text drawn with `canvas_fill_text` in the interface's own face, or in
bold, is placed by the wrong width: a centred label is off its centre, and nothing is said.

Until they take a family and a weight, `scene-kit/scenekit/paint.ae` calls the backend's
`aether_ui_canvas_text_width_impl`, which takes both.
