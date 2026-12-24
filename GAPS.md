# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. In aether-ui at
`6ab7fbe`, which needs no change here, none is known. In Aether at 0.1027.0, with [the
changes made to it here](vendor/README.md), there are two:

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

## A string field of another module's constants is compared by its address

In the file that has `main`, in a function above it, `==` on such a field compares where the
two strings are and not what is in them. A literal is found and the same words made at run
time are not, with nothing said:

```
// tab.ae
exports ( Row, ROWS )
struct Row { id: string }
const ROWS[] = [ Row { id: "one" }, Row { id: "two" } ]

// main.ae
import tab
import std.string
place(id: string) -> int { for (i = 0; i < tab.ROWS.len; i++) { if tab.ROWS[i].id == id { return i } } return -1 }
main() { println("${place("two")} ${place(string.substring("xtwox", 1, 4))}") }
```

> 1 -1

It is right when `place` comes after `main`, when it is in a module, and for a constant list of
plain strings. Until it is fixed, look things up in the module that has them.
