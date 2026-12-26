# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There are four in
Aether at 0.1034.0 and one in aether-ui at `eb17c47`, which is mended here: [the changes made
to each](vendor/README.md):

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

## Two modules' enums of one name are taken for each other

An enum is a module's own until it is exported, and another module may have one of the same
name. A program that uses both does not build: the constants of the one are looked for in the
other, and the line it names is in neither.

```
// table.ae
exports ( Kind, Row, ROWS )
enum Kind { A, B }
struct Row { k: Kind }
const ROWS[] = [ Row { k: Kind.B } ]

// uses.ae
import table
exports ( many )
enum Kind { C, D }
many() -> int { k = Kind.D  if k == Kind.D { return table.ROWS.len }  return 0 }
```

> error[E0200]: 'B' is not a member of enum 'Kind'

Until it is fixed, give each a name no other has.

## A string field of another module's constants is compared by its address

A module that reads another's table of structs does not know what type a field of it has, and
`==` on a string then compares where the two are and not what is in them. Nothing is said:

```
// table.ae
exports ( Row, ROWS )
struct Row { id: string }
const ROWS[] = [ Row { id: "one" }, Row { id: "two" } ]

// uses.ae
import table
exports ( is_second )
is_second(s: string) -> bool { return table.ROWS[1].id == s }

// main.ae
import uses
import std.string
main() { println("${uses.is_second(string.substring("xtwox", 1, 4))}") }
```

> false

It is right when `main.ae` imports `table` before `uses`, and so a test of the same module can
pass where the program fails. In a function above `main` it is wrong even then. A list of plain
strings is not affected.

Until it is fixed, let the module that has the table do the looking up. `run-tests.sh` looks for
such a comparison in the C made of each app.

## An array literal handed to a closure that a struct holds is no slice

`call` of a closure that is in sight takes one. Of one that is a field's, a `fn` with nothing
said of what it takes, an array that was written out goes as its address alone, and the closure
reads its length from whatever is next. Nothing is said:

```
struct Host { find: fn }
main() {
    h = Host { find: |names: string[]| { println("${names.len}") } }
    g = h.find
    w = ["a", "b"]
    call(g, w)
}
```

> panic: slice: a length past 2^31 elements does not fit .len's int

With the array in the call itself, `call(g, ["a", "b"])`, the C compiler refuses it. One that
was pushed to, or that a function gave, is handed over whole.

Until it is fixed, push to one.

## A textarea cannot be lower than 80 on GTK

`set_height(area, 55)` leaves it 80 high, over what is under it: the scroll view around it is
made with a least height that nothing takes back. Mended here.
