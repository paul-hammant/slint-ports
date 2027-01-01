# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There is one in Aether
0.1059.0, and none in aether-ui at `4dc8144`. The one change made here is a warning that Aether
does not give: [vendored sources](vendor/README.md).

## A function that a closure is given to keep cannot be kept in what the closure has

When a struct that is returned has a closure in it, and that closure puts a function it is given
by `@keep` in a field of something that it captured, the whole is refused as a slice of storage
that ends. There is no slice in it.

```aether
struct W { tell: fn }
struct H { ask: fn }
made(w: @keep *W) -> H { return H { ask: |done: @keep fn| { w.tell = done } } }
main() { w = heap.new(W)  h = made(w)  f = h.ask  call(f, |k: int| { println("told ${k}") })  call(w.tell, 7) }
```

`ae run` says `error[E0900]: 'made' returns a slice of its own storage (a value holding a slice of
it)`, and not `told 7`. It is taken when the closure calls a function that does the same, as
`keep_tell` in `concaet-app/tests/test_ui.ae` does.
