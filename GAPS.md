# Gaps met in Aether and aether-ui

Only what is left. What has been fixed in the vendored copies is in
[vendor/README.md](vendor/README.md), a commit each, ready to be sent back. Nothing is
known to be left in Aether itself, at 0.1025.0.

- **aether-ui: its driver cuts an accessible description at 512 bytes**, so a canvas
  cannot describe itself through one. The canvases use `/canvas/{id}/nodes`.
- **aether-ui: an SVG path is read by regular expressions each time it is drawn.**
  `scene-kit` keeps what it has read.
