#import "../lib.typ": *
#import "./info.typ": info

#show: cheatsheet.with(..info)

= Misc

== Compilation (3 Phases)

/ Preprocessor: Textual replacement of preprocessor directives (```cpp #include```)
/ Compiler: Translation of C++ code into machine code (source file to object
  file)
/ Linker: Combination of object files and libraries into libraries and
  executables

#todo[summary S6..10]

== Types

Integer to boolean conversion `0 -> false`, else `-> true` \
Automatic type conversion if values of different types are combined in an
expression, *unless in braced initialization*

= Streams

Pre-defined globals: ```cpp std::cin``` ```cpp std::cout```, should only be used
in ```cpp main()```

#todo[I/O manipulators]

#table(
  columns: (1fr, 1fr, 3fr),
  [State Bit Set], [Query], [Entered],
  ```cpp <none>```,
  ```cpp is.good()```,
  ```cpp initial
  is.clear()```,

  ```cpp failbit```, ```cpp is.fail()```, ``` formatted input failed```,
  ```cpp eofbit```, ```cpp is.eof()```, ``` trying to read at end of input```,
  ```cpp badbit```, ```cpp is.bad()```, ``` unrecoverable I/O error```,
)

#todo[summary S11,12]

#let gcfalse = grid.cell(fill: colors-l.red, `false`)
#let gctrue = grid.cell(fill: colors-l.green, `true`)
#{
  set text(5pt)
  block(breakable: false, grid(
    stroke: colors.fg,
    columns: 9,
    gutter: 0pt,
    inset: 1pt,
    grid.cell(colspan: 3, `ios_base::iostate flags`),

    grid.cell(colspan: 6, `basic_ios accessors`),
    ```cpp eof
    bit ```,
    ```cpp fail
    bit ```,
    ```cpp bad
    bit ```,
    ```cpp good() ```,
    ```cpp fail() ```,
    ```cpp bad() ```,
    ```cpp eof() ```,
    ```cpp op
    bool ```,

    ```cpp op
    !```,
    gcfalse,
    gcfalse,
    gcfalse,
    gctrue,
    gcfalse,
    gcfalse,

    gcfalse, gctrue, gcfalse, gcfalse, gcfalse, gctrue, gcfalse, gctrue, gctrue,
    gcfalse,
    gcfalse,
    gctrue,
    gcfalse,
    gctrue,
    gcfalse,
    gcfalse,
    gctrue,
    gcfalse,
    gcfalse, gcfalse, gctrue, gcfalse, gctrue, gctrue, gcfalse, gctrue, gctrue,
    gcfalse,
    gcfalse,
    gctrue,
    gctrue,
    gcfalse,
    gcfalse,
    gcfalse,
    gcfalse,
    gcfalse,
    gctrue, gctrue, gcfalse, gctrue, gcfalse, gctrue, gcfalse, gctrue, gctrue,
    gctrue, gcfalse, gctrue, gctrue, gctrue, gcfalse, gcfalse, gctrue, gcfalse,
    gctrue, gcfalse, gctrue, gctrue, gctrue, gctrue, gcfalse, gctrue, gctrue,
    gctrue, gcfalse, gctrue,
  ))
}
