# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. In aether-ui at
`6ab7fbe`, which needs no change here, none is known. In Aether at 0.1027.0, with [the
changes made to it here](vendor/README.md), there is one:

## A loop's variable takes the type of another of that name

Two loops of one function over different things cannot share a name, and it is the C compiler
that says so, about lines that are not in the source:

```
struct R { file: string }
main() {
    R[] rs = []
    rs.push(R { file: "a" })
    for one in ["x", "y"] { println(one) }
    for one in rs { println(one.file) }
}
```

> error: request for member 'file' in something not a structure or union

Worse, a loop inside a closure takes the type of a variable outside it that it has nothing to
do with. That can build, and then stop when it runs: `for q in names` in a closure did, in a
function that has a `q` of another type.

Until it is fixed, give each its own name.
