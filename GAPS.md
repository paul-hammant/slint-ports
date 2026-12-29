# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There are two in Aether
0.1040.0, and none in aether-ui at `89cc3e3`. The one change made here is a warning that Aether
does not give: [vendored sources](vendor/README.md).

## A program's `var` is taken for a module's own local of that name

A name that a module's function gives a value to, for the first time and in a block, is its own.
When the program that imports the module has a module-level `var` of the same name, the two are
taken for one, and the module does not compile. It should not matter to a module what the program
calls its variables.

```aether
// m/module.ae
exports ( f )
f(n: int) -> int { if n > 0 { own = n * 2  return own } return 0 }

// main.ae
import m
struct K { v: int }
var own: K[] = []
main() { own.push(K { v: 1 })  println("${m.f(3)} ${own.len}") }
```

`ae run main.ae --lib .` says `Type mismatch in assignment to 'own': expected array, got int`, at
the module's line. Here the variable is called something else, in `concaet-app/tests/test_picture.ae`.

## A closure does not capture a variable that has a built-in's name

A parameter or a local called `sleep`, `free`, `exit` or `atoi` is C's function of that name to a
closure that uses it, and its value is wrong. One called `map`, `filter`, `each`, `append`,
`clock_ns` or `println` does not compile. Without a closure they are variables like any other.

```aether
f(sleep: int) -> int { g = |k: int| { return k + sleep }  int v = call(g, 2)  return v }
main() { println("${f(3)}") }
```

`ae run` prints a number such as 1141959058, and not 5, after a warning from the C compiler. With
`map` in the place of `sleep` that says `'map' undeclared (first use in this function)`. Here what
was to be `map` is called `place`, in `concaet-app/engine/stretch.ae`.
