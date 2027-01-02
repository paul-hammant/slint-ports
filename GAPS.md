# Gaps met in Aether and aether-ui

One in Aether 0.1061.0, none in aether-ui at `4dc8144`.

**A closure cannot keep a function it is given**, in something that it captured, when it is in a
struct that is returned:

```aether
struct W { tell: fn }
struct H { ask: fn }
made(w: @keep *W) -> H { return H { ask: |done: @keep fn| { w.tell = done } } }
main() { w = heap.new(W)  h = made(w)  f = h.ask  call(f, |k: int| { println("told ${k}") })  call(w.tell, 7) }
```

`error[E0900]: 'made' returns a slice of its own storage`, where there is no slice, and not
`told 7`. `keep_tell` in `concaet-app/tests/test_ui.ae` goes round it.
