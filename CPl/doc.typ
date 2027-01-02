#import "../lib.typ": *
#import "./info.typ": info

#show: project.with(..info)
#let (
  add-note,
  add-answer-note,
  deftbl,
  defbox,
  exbox,
) = tanki-utils(gen-id(info.module))

#let errwave = wave(stroke: colors.red + 1pt)
#let exbox = exbox.with(breakable: false)

= Why C++?

#todo[highlight recap questions ]

#{
  set grid(gutter: 0pt)
  wrap-content(
    columns: (2fr, 1.5fr),
    figure(image("./img/mascot.jpg")),
    [
      - Multi-paradigm language, now you have a thousand and one way to shoot
        yourself in your foot and obliterate your PC
      - Being called stupid when you think that the `move` function actually
        moves things or if you confuse a const pointer with a pointer of const
      - ISO standard: C++23. The higher the number the hotter the mess of poorly
        designed choices that have accumulated over decades into a chaotic pile
        of obsoleteness
      - Good excuse for alcoholism
      - Zero-cost abstractions (if you like learning the whole stdlib by heart
        and don't mind the cost of debugging template errors for hours on end)
      - Headaches (if you're a masochist)
      - It's a never ending journey. Even if you dedicate your whole life to
        learning C++, you'll never reach the day where you'll know all of the
        stdlib.
      - "Undefined behavior" is defined (in the standard)
      - Ever wanted to have 100 different ways to do the same thing? Now you can
      - Has a pretty mascot @cpp-mascot
    ],
    align: bottom + right,
  )
}

= Intro

- ```cpp main()``` implicitly returns 0
- Return types are written in front of the function name or as trailing
  return-types in declarations (because who needs consistency, amirite)
  #grid(
    columns: 4,
    align: center + horizon,
    [Nice and clean: ],
    ```cpp
    int main() { }
    ```,
    [Insanity: ],
    ```cpp
    auto main() -> int { }
    ```,
  )
- Header files can be either `*.hpp` or `*.h`
- Regarding include order: It is good practice to include own-headers (`""`)
  before system-headers (`<>`). The first is usually used for the header files
  belonging to the project itself, while the latter is used for includes of the
  standard library and external libraries. However, _this difference is only
  conventional, as any toolchain could just specify their own lookup rules for
  the two distinct kinds of includes_.

#table(
  columns: (auto, 1fr),
  table-header([Do's], [Don'ts]), [],

  [Using global variables], [ ],
  [Redundant returns in ```cpp main()``` that would be implicit], [ ],
  [```cpp using namespace```], [ ],
  [Not initializing a variable upon definition using `{}`], [ ],
  [Not using ```cpp const``` enough], [],
  [Using ```cpp sdt::cin``` and ```cpp sdt::cout```], [ ],
  [Not checking ```cpp stream.good()```], [ ],
  [Not removing stream fail flag with ```cpp stream.clear()```], [ ],
  [Not using ```cpp #include``` guards], [],
  [Using plain C-Arrays], [],
  [Using plain `for(int i; ...)` loops], [],
  [Returning from a function by const value (unnecessary and stupid)], [],
  [Returning reference to a local variable], [],
  [Throwing primitives. Don't ask why exactly should you be able to do this in
    the first place.],
  [],

  [Making class member variables ```cpp const```], [],
  [Adding member variables to communicate between member function calls], [],
  [Throwing an exception in a destructor], [],
  [Type-conversion constructors not being declared explicit], [],
  [Using mismatched iterator pairs], [],
  [Expecting ```cpp pop()``` to return the last value], [],
  [Having a dangling reference to an iterator when using operations that invalidate its iterators],
  [],

  [
    Not using ```cpp this->``` or ```cpp ClassName::``` to refer to inherited
    members in a template class
  ],
  [],

  [
    Defining class templates outside of header files
  ],
  [],

  [Manual memory management], [],
  [Not knowing the intricacies of the implementations of each and every std
    algorithm and/or structure you use],

  [ ], [#todo[make this column real big for the lulz]],
)

== Compilation

3 Phases of compilation:

/ Preprocessor: Textual replacement of preprocessor directives (```cpp #include```)
/ Compiler: Translation of C++ code into machine code (source file to object
  file)
/ Linker: Combination of object files and libraries into libraries and
  executables

== Declarations and definitions

All things with a name that you use in a C++ program must be declared before you
can do so
- E.g. a function that you call (major difference from C)
- A type that you use for a variable (except some built-ins)
- A variable that you use

There can only be one definition of the same function (_One Definition
Rule_/ODR), in contrast to declaration, which can be done several times.

=== `#include` guards

```cpp #include``` guards ensure that a header file is only included once.
Necessary for functions and class type definitions, good practice either way.

```cpp
#ifndef GUARD_HPP_
#define GUARD_HPP_
// ...
#endif /* GUARD_HPP_ */
```

=== Functions

Declarations
```
auto          <function-name>(<parameters>) -> <return-type>;
<return-type> <function-name>(<parameters>);
```

Definitions
```
auto          <function-name>(<parameters>) -> <return-type> { /* body */ }
<return-type> <function-name>(<parameters>)                  { /* body */ }
```

If a function has a non-void return type it must return a value on every path
(or throw an exception).

=== Values and references

```cpp
struct Point {
  int x;
  int y;
};
```

Copying vs. Sharing:

```cpp
Point point{1, 20};

Point copiedPoint{point};
Point & sharedPoint{point};

auto copydPointParam(Point point) -> Point { }
auto referencePointParam(Point & point) -> Point { }
```

```cpp const &``` extends lifetime of temporary referenced objects, e.g.
```cpp
auto createPoint(int x, int y) -> Point;
auto main() -> int {
  Point const & p = createPoint(5, 4);
}
```

If the lifetime of the temporary returned by ```cpp createPoint()``` were not extended, then any
usage of ```cpp p``` would lead to undefined behavior.

=== Alias Declarations

A type alias can help to abbreviate type names.

`using <alias-name> = <type>;`
#exbox(
  ```cpp
  using input = std::istream_iterator<std::string>;
  input eof{};
  input in{std::cin};
  ```,
)

= Values and Streams

== Variables

```
<type> <variable-name>{<initial-value>};
```

Using `=` or `{}` for initialization with a value supplied we can have the
compiler determine its type.

```cpp
auto const i = 5;
```

Initialization might be omitted but that is bad practice and potentially
dangerous.

```cpp
double x;
```

Adding the const keyword in front of the name makes the variable a
single-assignment variable, aka a constant which is immutable and must be
initialized. Some constants are required to be fixed at compile time
(```cpp constexpr```). The keyword ```cpp const``` also appears in other
contexts.

```cpp
int const theAnswer{42};
double constexpr pi{3.14};
```

You should use ```cpp const``` whenever possible for non-member variables.

== Literal Values

#table(
  columns: (2fr, 1fr, 1.5fr),
  [Literal Example], [Type], [Value],
  ```cpp 'a'```, [char], [Letter a, value: 97],
  ```cpp '\n'```, [char], [\<NL\> character, value: 10],
  ```cpp '\x0a'```, [char], [\<NL\> character, value: 10],
  ```cpp 1```, [int], [1],
  ```cpp 42L```, [long], [42],
  ```cpp 5LL```, [long long], [5],
  ```cpp int{} // (not really a literal)```, [int], [0 (default value)],
  ```cpp 1u```, [unsigned int], [1],
  ```cpp 42ul```, [unsigned long], [42],
  ```cpp 5ull```, [unsigned long long], [5],
  ```cpp 020```, [int], [16 (octal 20)],
  ```cpp 0x1f```, [int], [31 (hex 1F)],
  ```cpp 0XFULL```, [unsigned long long], [15 (hex F)],
  ```cpp 0.f```, [float], [0],
  ```cpp .33```, [double], [0.33],
  ```cpp 1e9```, [double], [1000000000 (109)],
  ```cpp 42.E-12L```, [long double], [0.00000000042 (42*10-12)],
  ```cpp .3l```, [long double], [0.3],
  ```cpp "hello"```, [char const [6]], [Array of 6 chars: h e l l o \<NUL\>],
  ```cpp "\012\n\\"```,
  [char const [4]],
  [Array of 4 chars: \<NL\> \<NL\> \ \<NUL\>],
)

== Expressions

#table(
  columns: (auto, 1fr, 1fr, 1fr),
  table-header([], [Arithmetic], [Bit-operators], [Logic]),
  emph[Unary],
  ```cpp + - ++ --```,
  ```cpp ~```,

  ```cpp !```, emph[Binary], ```cpp + - * / %```, ```cpp & | ^ << >>```,
  ```cpp && || < > <= >= == !=```, emph[Tertiary], ```cpp ```, ```cpp ```,
  ```cpp ? :```,
)

- Fraction results of integer operations are always rounded down
- #link(
    "https://en.cppreference.com/cpp/language/operator_precedence",
    "Operator precedence",
  )

=== Type Conversion

- Integer to boolean conversion `0 -> false` / every other value `-> true`
- Automatic type conversion if values of different types are combined in an
  expression, *unless in braced initialization*
- Dividing integers by zero is *undefined behavior*

=== Assignment Operation

```cpp
// vvvvv lvalue
   myVar = 6 * 7;
//         ^^^^^ rvalue
```

=== Logic Operations

Logical operators and conditional statements are generous to accept numeric
values as statement of truth

```cpp
//    v returns boolean
if (a < b < c);
//        ^ coalesces to 0 if false, 1 if true
```

=== Floating Point Numbers (IEEE754)

- Use `double` -- usually most efficient on current hardware and default for
  floating point literals.
- Use float only if memory consumption is utmost priority and precision and
  range can be traded (on 64bit often not beneficial).
- Remember there are legal double values that are not numbers:
  `NaN, +Inf, -Inf`.
- Comparing floating points for equality (`==`) is usually wrong
  - In Catch2 you have the option to specify a matcher that checks in a relative
    range to the expected value \
    ```cpp REQUIRE_THAT(actual, Catch::Matchers::WithinRel(expected, delta));```

=== Strings

```cpp std::string``` is C++'s type for representing sequences of char (which is
often only 8 bit). For working with non-ASCII characters an external library is
advised. It is mutable and iterable with iterators.

```cpp
#include <string>
std::string statement{"Rust ftw"};
```

String literals like ```cpp "ab"``` are not of type ```cpp std::string```,
they're a null-terminated array of const characters (```cpp char const[3]```).
But ```cpp "ab"s``` is an ```cpp std::string``` but requires
```cpp using namespace std::literals```.

== Basic Streams

Streams aren't values, because they cannot be copied. So functions taking a
stream object must take it as a reference.

Pre-defined globals: ```cpp std::cin``` ```cpp std::cout```, should only be used
in ```cpp main()```. "shift" operators read into variables or write values and
can be chained:
```cpp
std::cin >> x;
std::cout << "the value is " << x << '\n';
```

Output can be formatted using #link("https://en.cppreference.com/cpp/io/manip", [I/O manipulators]).

#exbox(```cpp
#include <iostream>
#include <iomanip>
#include <ios>

auto main() -> int {
  std::cout << 42 << '\t'
    << std::oct << 42 << '\t'
    << std::hex << 42 << '\n';
  std::cout << 42 << '\t' // std::hex is sticky
    << std::dec << 42 << '\n';
  std::cout << std::setw(10) << 42
    << std::left << std::setw(5) << 43 << "*\n";
  std::cout << std::setw(10) << "hallo" << "*\n";
  double const pi{std::acos(0.5) * 3};
  std::cout << std::setprecision(4) << pi << '\n';
  std::cout << std::scientific << pi <<  '\n';
  std::cout << std::fixed << pi * 1e6 <<  '\n';
}
```)

=== Errors

Streams have a state that denotes if I/O was successful or not. If a previous
read already failed, subsequent reads fail as well.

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

- Formatted input on stream `is` must be checked for ```cpp is.fail()``` and
  ```cpp is.bad()```
- If failed, ```cpp is.clear()``` the stream and consume invalid input
  characters before continuing

=== `std::string`

Reading a ```cpp std::string``` can not go wrong, unless the stream is already
```cpp !good()```
- The content of the ```cpp std::string``` is replaced
- Maybe the ```cpp std::string``` is empty after reading

=== `int`

Reading an ```cpp int``` results in:
- No error recovery
- One wrong input puts the stream into status fail
- Characters remain in input

#exbox(
  title: [Robust way of reading an ```cpp int```],

  ```cpp
  auto readInt(std::istream & in) -> int {
    std::string line{};
    while (getline(in, line)) {
      std::istringstream is{line};
      int res{-1};
      if (is >> res)
        return res;
    }
    return -1;
  }
  ```,
)

#exbox(
  title: [Reading an ```cpp int``` and skipping invalid characters],

  ```cpp
  auto readInt(std::istream & in) -> int {
    while (in.good()) {
      int res{-1};
      if (in >> res)
        return res;
      in.clear();
      in.ignore();
      // alt: in.ignore(std::numeric_limits<std::streamsize>::max(), '\n');
      // ignores whole line
    }
    return -1;
  }
  ```,
)

=== Boolean Conversion

Result of ```cpp is >> res``` is the ```cpp std::istream``` object itself. The
stream object converts to ```cpp bool``` (in if and loop conditions):
- ```cpp true``` if the last reading operation has been successful
- ```cpp false``` if the last reading operation failed somehow (formatting,
  stream end or another problem)

```cpp good()``` for pre-checking "can I still read?" and ```cpp bool```
conversion for post-checking "did I read correctly?".

#let gcfalse = grid.cell(fill: colors-l.red, `false`)
#let gctrue = grid.cell(fill: colors-l.green, `true`)
#block(breakable: false, grid(
  stroke: colors.fg,
  columns: 9,
  gutter: 0pt,
  inset: .5em,
  grid.cell(colspan: 3, `ios_base::iostate flags`),

  grid.cell(colspan: 6, `basic_ios accessors`),
  ```cpp eofbit ```,
  ```cpp failbit ```,
  ```cpp badbit ```,
  ```cpp good() ```,
  ```cpp fail() ```,
  ```cpp bad() ```,
  ```cpp eof() ```,
  ```cpp operator bool ```,

  ```cpp operator
  !```,
  gcfalse,
  gcfalse,
  gcfalse,
  gctrue,
  gcfalse,
  gcfalse,

  gcfalse, gctrue, gcfalse, gcfalse, gcfalse, gctrue, gcfalse, gctrue, gctrue,
  gcfalse, gcfalse, gctrue, gcfalse, gctrue, gcfalse, gcfalse, gctrue, gcfalse,
  gcfalse, gcfalse, gctrue, gcfalse, gctrue, gctrue, gcfalse, gctrue, gctrue,
  gcfalse, gcfalse, gctrue, gctrue, gcfalse, gcfalse, gcfalse, gcfalse, gcfalse,
  gctrue, gctrue, gcfalse, gctrue, gcfalse, gctrue, gcfalse, gctrue, gctrue,
  gctrue, gcfalse, gctrue, gctrue, gctrue, gcfalse, gcfalse, gctrue, gcfalse,
  gctrue, gcfalse, gctrue, gctrue, gctrue, gctrue, gcfalse, gctrue, gctrue,
  gctrue, gcfalse, gctrue,
))

=== IO Headers

/ `iosfwd`: contains only the declarations for `std::ostream` and
  `std::istream`. \
  In header files (`.hpp`) this is usually sufficient when the streams are only
  used in function declarations
/ `istream` and `ostream`: contain the implementation of the corresponding
  stream and operators. \
  Usually, these are required in source files (`.cpp`) when the streams are
  actually used in functions
/ `iostream`: contains all of the above and additionally `std::cout`,
  `std::cin`, `std::cerr`. \
  This is only required in the source file containing the `main()` function,
  because only there the global standard IO variables shall be used

= Sequences and Iterators

#let (
  bnode,
  ibnode,
) = bn-abbrevs
#let bnode = bnode.with(width: 3em, height: 3em)
#let ibnode = ibnode.with(
  width: 3em,
  height: 3em,
  // stroke: (
  //   paint: colors.fg,
  //   dash: "dashed",
  // )
)
#let enode = bnode.with(stroke: none, height: 3em)

== ```cpp std::array<T, N>```

```cpp
#include <array>

std::array<int, 6> emptyArray{};
```
Is a fixed-size Container
- `T` is a template type parameter (= placeholder for type)
- `N` is a positive integer, template non-type parameter (= placeholder for a
  value)

  It can be initialized with a list of elements
- The size of an array must be known at compile-time and cannot be changed
- Otherwise, it contains `N` default-constructed elements

The size is bound to the array object and can be queried using
```cpp .size()```

Element access using subscript operator ```cpp []``` or ```cpp .at()```
- ```cpp .at()``` throws ```cpp std::out_of_range exception``` on invalid index
  access
- ```cpp []``` has undefined behavior on invalid index access
#align(center, diagram(
  spacing: (0pt, 0pt),
  ibnode((1, 2), `[0]`),
  ibnode((2, 2), `[1]`),
  ibnode((3, 2), `[2]`),
  ibnode((4, 2), `[3]`),
  ibnode((5, 2), `[4]`),
  ibnode((6, 2), `[5]`),
  bnode((1, 3), $x_0$),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  enode((0, 4)),
  enode((2, 1)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 4.5), height: 2em, box(width: 4em, ```cpp front()```)),
  edge((1, 3), "-O"),
  enode((6, 4.5), height: 2em, box(width: 4em, ```cpp back()```)),
  edge((6, 3), "-O"),
  enode((6, .5), height: 2em, box(
    fill: colors.bg,
    width: 5em,
    ```cpp rbegin()```,
  )),
  edge("-|>", label: ```cpp ++```),
  edge((6, 2), "-|>"),
  enode((0, .5), height: 2em, width: 4em, ```cpp rend()```),
  edge((0, 2), "-|>"),
  enode((1, -1), box(fill: colors.bg, width: 4em, ```cpp begin()```)),
  edge("-|>", label: ```cpp ++```),
  edge((1, 2), "-|>"),
  enode((7, -1), ```cpp end()```),
  edge((7, 2), "-|>"),
))

== ```cpp std::vector<T>```

```cpp
#include <vector>

std::vector<int> numbers{1, 2, 3, 4, 5};
```

Is a Container = contains its elements of type `T` (no need to allocate them).
Works similar to an ```java java.util.ArrayList<T>``` in java, although it
doesn't store the Elements as references but as copies (use
```cpp std::vector<&T>``` for that purpose).

```cpp std::vector``` can be initialized with a list of elements
- The list can be empty: ```cpp std::vector<double> vd{}```;
- Other construction means might need parentheses (legacy)

When an initializer is given, the element type can be deduced!
```cpp std::vector{1, 2, 3, 4, 5};```

Parenthesis at definition allow providing initial size, when type of elements is
not numeric
```cpp std::vector<std::string> words{6}```

Index variable type is "unsigned" ```cpp std::size_t``` or
```cpp std::vector<T>::size_type```
#align(center, diagram(
  spacing: (0pt, 0pt),
  ibnode((1, 2), `[0]`),
  ibnode((2, 2), `[1]`),
  ibnode((3, 2), `[2]`),
  ibnode((4, 2), `[3]`),
  ibnode((5, 2), `[4]`),
  ibnode((6, 2), `[5]`),
  bnode((1, 3), $x_0$),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  edge("..|>"),
  enode((8, 3), [Growth]),
  enode((0, 4)),
  enode((2, 1)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 4.5), height: 2em, box(width: 6em, ```cpp front()```)),
  edge((1, 3), "-O"),
  enode((6, 4.5), height: 2em, box(width: 4em, [```cpp back()```#h(1.5em)])),
  edge((6, 3), "-O"),
  enode((6, .5), height: 2em, box(
    fill: colors.bg,
    width: 5em,
    ```cpp rbegin()```,
  )),
  edge("-|>", label: ```cpp ++```),
  edge((6, 2), "-|>"),
  enode((0, .5), height: 2em, width: 4em, ```cpp rend()```),
  edge((0, 2), "-|>"),
  enode((1, -1), box(fill: colors.bg, width: 4em, ```cpp begin()```)),
  edge("-|>", label: ```cpp ++```),
  edge((1, 2), "-|>"),
  enode((7, -1), ```cpp end()```),
  edge((7, 2), "-|>"),
  enode((6.5, 6), box(width: 8em, ```cpp push_back(x)```)),
  edge((6.5, 3.5), "--|>"),
  enode((2.5, 6), box(width: 14em, ```cpp insert(begin() + 3, x)```)),
  edge((2.5, 3.5), "--|>"),
))

== Iteration

#table(
  columns: (auto, 1fr, 1fr),
  table-header([], [const], [non-const]),
  emph[reference],
  ```cpp
  for (auto const & cref : v) { }
  ```,

  ```cpp
  for (auto & ref : v) { }
  ```,
  emph[copy],
  ```cpp
  for (auto const ccopy : v) { }
  ```,

  ```cpp
  for (auto copy : v) { }
  ```,
)

Only use this if the iterator is required in the loop:
```cpp
for (auto it = std::begin(v); it != std::end(v); ++it) {
  std::cout << (*it)++ << ", ";
}
```
Guarantee to just have read-only access: ```cpp std::cbegin()``` and
```cpp std::cend()```

=== Algorithms

```cpp
#include <algorithm>
```

Each algorithm takes iterator arguments: The range(s) of elements to apply an
algorithm to is specified by iterators.

```cpp
auto count_blanks(std::string s) -> size_t {
  return std::count(s.cbegin(), s.cend(), ' ');
}
```

#exbox(title: "Sum", ```cpp
#include <numeric>
std::vector<int> v{5, 4, 3, 2, 1};
std::cout << std::accumulate(std::cbegin(v), std::cend(v), 0)<< "=sum\n";
```)

#exbox(title: "Nr. of elements", ```cpp
#include <iterator>
void printDistanceAndLength(std::string s) {
  std::cout << "distance: "<< std::distance(s.begin(), s.end()) <<'\n';
  std::cout << "in a string of length: "<< s.size()<<'\n';
}
```)

#exbox(title: "Foreach", ```cpp
auto print(int x) -> void {
  std::cout << "print: "<< x << '\n';
}
auto printAll(std::vector<int> v) -> void {
  std::for_each(std::crbegin(v), std::crend(v), print);
}
```)

#exbox(title: "Foreach with lambdas", ```cpp
auto printAll(std::vector<int> v, std::ostream & out) -> void {
  std::for_each(std::cbegin(v), std::cend(v), [&out](auto x) {
    out << "print: "<< x << '\n';
  });
}
```)

=== Ranges

```cpp
auto printAll(std::vector<int> v, std::ostream & out) -> void {
  std::ranges::for_each(v, [&out](auto x) {
    out << "print: "<< x << '\n';
  });
}
```

=== Putting it all together

Iterators connect containers and algorithms.

#table(
  columns: (1fr, 1fr, 2fr),
  table-header([Containers], [Iterators], [Algorithms]),
  ```cpp
  std::vector<T>
  std::string
  std::set<T>
  std::map<K, V>
  ...
  ```,
  ```cpp
  std::begin()
  std::end()
  std::rbegin()
  std::rend()
  ...
  ```,

  ```cpp
  std::count(b, e, val)
  std::ranges::count(r, val)
  std::find(b, e, val)
  std::accumulate(b, e, start)
  std::copy(b, e, b_target)
  ...
  ```,
)

== Mutating

/ Append: ```cpp v.push_back(<value>);```
/ Insert anywhere: ```cpp v.insert(<iterator-position>, <value>);```

When using the ```cpp std::copy``` algorithm the target has to be an iterator
too
```
std::copy(<in-begin-iterator>, <in-end-iterator>, <out-begin-iterator>);
std::ranges::copy(<in-range>, <out-begin-iterator>);
```
To append elements to another list, use ```cpp std::back_inserter()```:
```cpp
std::vector<int> source{1, 2, 3}, target{};
std::copy(source.cbegin(), source.cend(), std::back_inserter(target));
std::ranges::copy(source, std::back_inserter(target));
```
=== Filling
Filling a vector with the same values can be done in multiple ways:
```cpp
// std::fill requires a vector with existing elements to be overwritten
std::vector<int> v{};
v.resize(10);
std::fill(std::begin(v), std::end(v), 2);
std::ranges::fill(v, 2)
// or
std::vector<int> v(10);
std::fill(std::begin(v), std::end(v), 2);
std::ranges::fill(v, 2)
// or
std::vector<int> v(10, 2);
```
Filling a vector with different values can also be done in multiple ways
(wowzers):

The algorithms ```cpp std::generate()``` and ```cpp std::generate_n()``` fill a
range with computed values. Either use ```cpp std::back_inserter``` or a
non-empty container respectively. The ```cpp std::iota()``` algorithm fills a
range with subsequent values.

== Finding and counting elements

```cpp std::(ranges::)find()``` and ```cpp std::(ranges::)find_if()``` return an
iterator to the first element that matches the value or condition. If no match
exists the end of the range is returned.

Similarly ```cpp std::(ranges::)count()``` and
```cpp std::(ranges::)count_if()``` return the number of matching elements in a
range.

== I/O

Streams cannot be used with algorithms directly.

#table(
  columns: (1fr, 2fr, 2fr),
  table-header([Containers], [Iterators], [Algorithms]),
  ```cpp
  std::ostream
  std::istream
  ```,
  ```cpp
  std::ostream_iterator()
  std::istream_iterator()
  ```,

  ```cpp
  std::count(b, e, val)
  std::ranges::count(r, val)
  std::copy(b, e, b_target)
  ...
  ```,
)

```cpp std::istream_iterator<T>``` reads values of type `T` from the given
```cpp std::istream```. End iterator is the default constructed
```cpp std::istream_iterator<T>{}```, it ends when the stream is no longer
```cpp good()```.

```cpp std::ranges::istream_view<T>``` combines `in` and `eof`.

```cpp std::istream_iterator<T>``` uses operator ```cpp >>``` for input, which
skips white space. For an exact copy, use
```cpp std::istreambuf_iterator<char>```, which uses
```cpp std::istream::get()``` to get every character. This only works with
char-like types. ```cpp std::noskipws``` stream manipulator can also be used for
this purpose.

#exbox(```cpp
using input = std::istreambuf_iterator<char>;
input eof{};
input in{std::cin};
std::ostream_iterator<char> out{std::cout, " "};
std::copy(in, eof, out);
```)

To fill a vector from a stream you can either use copy with
```cpp std::back_inserter(v)``` (It uses ```cpp v.push_back()``` internally)

```cpp
using input = std::ranges::istream_view<int>;
std::vector<int> v{};
std::ranges::copy(input{std::cin}, std::back_inserter(v));
```

or construct the ```cpp std::vector<T>``` directly from two iterators

```cpp
using input = std::istream_iterator<int>;
input eof{};
std::vector<int> const v{input{std::cin}, eof};
```

= Functions

== Basics

=== Arguments

#table(
  columns: (auto, 1.2fr, 1fr),
  table-header([], [const], [non-const]),
  emph[reference],
  ```cpp
  auto f(char const & c) -> void { }
  ```,

  ```cpp
  auto f(char & c) -> void { }
  ```,
  emph[copy],
  ```cpp
  auto f(char const c) -> void { }
  ```,

  ```cpp
  auto f(char c) -> void { }
  ```,
)

=== Return types

In function definitions the trailing return-type could be omitted. The actual
return type will be deduced from the return statements in the function's body.

#table(
  columns: (auto, 1.2fr, 1fr),
  table-header([], [const], [non-const]),
  emph[reference],
  ```cpp
  auto f() -> type const & { }
  ```,

  ```cpp
  auto f() -> type & { }
  ```,
  emph[value],
  ```cpp
  auto f() -> type const { }
  ```,

  ```cpp
  auto f() -> type { }
  ```,
)

#exbox(title: "Incorrect", ```cpp
#include <iostream>

// here the compiler can't deduce the return type!
auto maxValue(int f, int s, int t);

// this won't compile
int main() {
  std::cout << maxValue(1, 2, 3);
}
```)

==== Const reference

```cpp const &``` extends the life-time of the temporary object, until the end
of the block.

#exbox(
  title: [The POI will be copied into the returned ```cpp std::vector```
    object],
)[
  ```cpp
  auto createPOI(Coordinate) -> POI;
  auto allPOIs(Coordinate const location) -> std::vector<POI> {
    POI const & migros = createPOI(location);
    return std::vector{migros};
  }
  ```
]

=== Overloading

```cpp
auto incr(int & var) -> void;
auto incr(int & var, unsigned delta) -> void;
```

The same function name can be used for different functions if parameter number
or types differ
- Functions cannot be overloaded just by their return type
- If the parameter type is only different in reference/object there will be
  ambiguities
- If the parameter is only different in type, there might be ambiguities (e.g.
  passing a ```cpp long``` into ```cpp int``` vs. ```cpp double```)

Resolution of overloads happens at compile-time (Ad hoc polymorphism). That also
means that the internal name of a function also contains its parameter types as
significant information.

=== Default Arguments

```cpp
auto incr(int & var, unsigned delta = 1) -> void;
```

A function declaration can provide default arguments for its parameters from the
right. Definition doesn't need to/shouldn't repeat:
```cpp
auto incr(int & var, unsigned delta) -> void {
  var += delta;
}
```
If $n$ default arguments are provided, the behavior is, as if $n+1$ versions of
the function were declared.

=== Functions as Parameters

```cpp
auto applyAndPrint(double x, auto f(double) -> double) -> void {
  std::cout << "f(" << x << ") = " << f(x) << '\n';
}
```

Type signatures (legacy):
```cpp
auto f(double) -> int
int f(double)
auto (&ref)(double) -> int
int (&ref)(double)
```
Drawback: A function parameter declared in this way does not accept a lambda
with a capture. Use ```cpp std::function```.

==== `std::function`

```cpp
#include <functional>
```

Modern C++ approach: ```cpp std::function``` template, which also allows passing
lambdas (with capture)

```cpp
std::function<auto(double) -> int>
std::function<int(double)>
```

#exbox(```cpp
auto applyAndPrint(double x, std::function<auto(double) -> double> f) -> void {
  std::cout << "f(" << x << ") = " << f(x) << '\n';
}
auto main() -> int {
  double factor{3.0};
  auto const multiply = [factor](double value) {
    return factor * value;
  };
  applyAndPrint(1.5, multiply);
}
```)

=== Lambdas

```
[<capture>](<parameters>) -> <return-type> {
  <statements>
}
```
Capture names variables taken from the surrounding scope, or define new ones (=
copy, \& reference, rename possible, type deduced). The return type can be
omitted if ```cpp void``` or if inferrable for the compiler. Parameters can be
```cpp auto``` if inferrable from context.

```cpp
auto g = [](char c) -> char {
  return std::toupper(c);
};
g('a');
```
Captured local copies are immutable, unless lambda is declared mutable and lives
as long as the lambda lives.
```cpp
int x = 5;
auto l = [x]() mutable {
  std::cout << ++x;
};
```
Capturing a local variable by reference requires the referenced variable to live
at least as long as the lambda.

Capturing all (referenced) local variables by value:
```cpp
int x = 5;
auto l = [=]() mutable {
  std::cout << ++x;
};
```

Capturing all (referenced) local variables by reference:
```cpp
int x = 5;
auto const l = [&]() {
  std::cout << ++x;
};
```
Referenced variables will allow modification, unless it is originally declared
const

Capturing ```cpp this``` pointer allows accessing and modifying members of the
class
```cpp
struct S {
  auto foo() -> void {
    auto square = [this] {
      member *= 2;
    };
  }
private:
  int member{};
};
```

New local variable can be specified in capture
- New variable in capture has type ```cpp auto```
- Can be modified if lambda is mutable
```cpp
auto squares = [x = 1]() mutable {
  std::cout << (x *= 2);
};
```
In captures multiple variables can be combined and separated with commas (`,`)

Within a single expression, such as a function call, sequence of evaluation is
undefined! (except for the #link("https://en.cppreference.com/cpp/language/operator_other", "comma operator") `,`)

== Failing

A function can fail if the _precondition_ is violated (e.g. negative index,
divisor is zero, ...) or if the _postcondition_ could not be satisfied (e.g.
resources not available, cannot open file, ...)

A function without preconditions has a so-called _wide contract_ as opposed to
_narrow contract_.

What should you do, if a function cannot fulfill its purpose?
+ Ignore the error and provide potentially *undefined behavior*
  - Relies on the caller to satisfy all preconditions
  - Viable only if not dependent on other resources
  - Most efficient implementation (no unnecessary checks)
  - Simpler for the implementer but harder for the caller
+ Return a *standard result* to cover the error
  - Reliefs the caller from the need to care if it can continue with the default
    value
  - Can hide underlying problems
  - Often better if caller can specify its own default value
+ Return an *error code* or error value
  - Only feasible if result domain is smaller than return type
  - Burden on the caller to check the result
  - `std::string::npos, std::expected`
  - ```cpp std::optional``` can be checked using ```cpp has_value()``` or
    boolean conversion
+ Provide an *error status* as a side-effect
  - Requires reference parameter or global variable (bad)
  - Example: ```cpp std::istream```'s state (```cpp good(), fail()```)
+ Throw an *exception*

=== Exceptions

```cpp
throw value;
```

Any (copyable) type can be thrown and there are no means to specify what could
be thrown. No meta-information is available as part of the exception. Exception
thrown while exception is propagated results in program abort.

#exbox[```cpp
throw std::invalid_argument{"reason"};
throw 15;
```]

Catching can be done using a try catch block, where the first match wins. Throw
by value, catch by const reference avoids unnecessary copying and allows dynamic
polymorphism for class types.

Caught exceptions can be rethrown with ```cpp throw;```

#exbox[```cpp
try {
  throwingCall();
} catch (type const & e) {
  //Handle type exception
} catch (type2 const & e) {
  //Handle type2 exception
} catch (...) {
  //Handle other exception types
}
```]

The Standard Library has some pre-defined exception types that you can also use
in ```cpp <stdexcept>```.

#diagram(
  node((1.5, 0), ```cpp std::exception```),
  edge("<|-"),
  edge((1, 1), "<|-"),
  node((2, 1), ```cpp std::runtime_error```),
  node((3, 1), `...`, stroke: none),
  node((1, 1), ```cpp std::logic_error```),
  edge("<|-"),
  edge((1, 2), "<|-"),
  edge((2, 2), "<|-"),
  node((0, 2), ```cpp std::out_of_range```),
  node((1, 2), ```cpp std::invalid_argument```),
  node((2, 2), ```cpp std::length_error```),
  node((3, 2), `...`, stroke: none),
)

```cpp std::exception``` is the base class and provides the ```cpp what()```
member function to obtain the "reason", which is passed as a construction
parameter.

Testing with Catch2 can be done as follows:

#exbox(
  title: [
    REQUIRE_THROWS(code) when an exception is expected
  ],
  ```cpp
  TEST_CASE("square_root of negative value throws") {
    REQUIRE_THROWS(square_root(-1.0));
  }
  ```,
)

#exbox(
  title: [
    REQUIRE_THROWS_AS(code, exception_type) when a specific type is expected to
    be thrown
  ],
  ```cpp
  TEST("at on empty vector throws std::out_of_range") {
    std::vector<int> empty_vector{};
    REQUIRE_THROWS_AS(empty_vector.at(0), std::out_of_range);
  }
  ```,
)

#exbox(
  title: [
    REQUIRE_THROWS_WITH(code, string or string-matcher) for exception content
  ],
  ```cpp
  TEST("parseInt of "one" throws with message") {
    REQUIRE_THROWS_WITH(parseInt("one"), "parse error – invalid digits in 'one'");
  }
  ```,
)

You can make your program terminate when an exception is thrown by using the
```cpp noexcept``` keyword after a function param definition.

```cpp
auto add(int lhs, int rhs) noexcept -> int {
  return lhs + rhs;
}
```


Exceptions come with runtime overhead due to compiler generated scaffolding
and runtime type information.

= Classes and Operators

#todo[friend classes and functions]

A class defines a new type and is usually defined in a header file

```
class <GoodClassName> {
  <member variables>
  <constructors>
  <member functions>
};
```

A good class:

- Does one thing well and is named after that
- Consists of member functions with only a few lines and no deep nesting
- Has a class invariant (Provides a guarantee about its state). Constructors
  establish that invariant
- Is easy to use without complicated protocol sequence requirements

== Declaration

#exbox(title: `Date.hpp`, ```cpp
#ifndef DATE_HPP_
#define DATE_HPP_
class Date {                                // class keyword
  int year, month, day;                     // member variables
public:                                     // access specifier
  Date();                                   // default constructor
  Date(Date const &);                       // copy constructor
  Date(Date &&);                            // move constructor
  explicit Date(int year,                   // type conversion
                int month = 1,              // constructor
                int day = 1);
  ~Date();                                  // destructor
  static auto isLeapYear(int year) -> bool; // public member function
private:                                    // access specifier
  auto isValidDate() const -> bool;         // private member function
};                                          // ends with semicolon ;
#endif
```)

Keywords for defining a class are ```cpp class``` and ```cpp struct```. Default
visibility for members of the class are
- `private` for ```cpp class```
- `public` for ```cpp struct```

=== Access specifiers

Access specifiers (followed by a colon `:`)
/ private: visible only inside the class (and friends); for hidden data members
/ protected: also visible in subclasses
/ public: visible from everywhere; for the interface of the class

All subsequent members have this visibility. Each visibility can reoccur
multiple times.

=== Member variables

Member variables have a type and a name `<type> <name>;` Don't make member
variables ```cpp const``` as it prevents copy assignment.

=== Constructor

A special member function with the name of the class and no return type. Can
have an initializer list for member initialization.
```
<class-name>(<parameters>)
  : <initializer-list>
{}
```

==== Default constructor

```cpp
Date d{};
```

It has no parameters, is implicitly available if there are no other declared
constructors and has to initialize member variables with default values. E.g.
```cpp Date();```

==== Copy constructor

```cpp
Date d2{d};
Date d3 = d;
```

It has one ```cpp Type const &``` parameter and is implicitly available unless
there is a move constructor or assignment operator. It copies all member
variables and is usually not needed to be implemented explicitly.

==== Move constructor

```cpp
Date d2{std::move(d)};
```
It has one ```cpp Type &&``` parameter and is implicitly available unless there
is a copy constructor or assignment operator. It moves all members and is
usually not needed to be implemented explicitly.

==== Type conversion constructor

#todo[huh, this example is misleading]

```cpp
Date d{2001, 11, 9};
```

Constructors that are callable with a single argument of a different type are
called type-conversion constructors.

They have either a single parameter or multiple parameter, which have default
arguments for all parameters after the first.

Type-conversion constructors should be declared ```cpp explicit```, which avoids
unexpected implicit conversion (the compiler is allowed to make one implicit
conversion to resolve the parameters to a function).

==== Initializer list constructor

```cpp
Container box{item1, item2, item3};
```

Has one ```cpp std::initializer_list``` parameter and does not need to be
explicit, as implicit conversion is usually desired.

#exbox[```cpp
struct Container {
  Container() = default;
  Container(std::initializer_list<Element> elements);
private:
  std::vector<Element> elements{};
};
```]

=== Destructor

Named like the default constructor but with a leading `~`. It must release all
resources and must not throw an exception. It is implicitly available and called
automatically at the end of the block for local instances.

== Inheritance

Base classes are specified after the name (multiple inheritance is possible)
```
class <name> : <base1>, ..., <baseN>
```

Inheritance can specify a visibility (public, protected, private), which limits
the maximum visibility of the inherited members. If no visibility is specified,
the default of the inheriting class is used (class $->$ private and struct $->$
public)

#exbox(grid(
  columns: 2,
  ```cpp
  class Base {
  private:
    int onlyInBase;
  protected:
    int baseAndInSubclasses;
  public:
    int everyoneCanFiddleWithMe
  };
  ```,
  ```cpp
  class Sub : public Base {
    // Can see baseAndInSubclasses
    // and everyoneCanFiddleWithMe
  };
  ```,
))

=== Order of initialization / destruction <class-init-sequence>

Base constructors are called in the order of initialization:
#code(
  ```cpp
  struct Multiple : Base, MixIn {
    Multiple() : MixIn{}, Base{} { }; // The compiler may warn that
  }; // the list's order differs from the declaration order.
  ```,
  highlights: ((line: 2, start: 16, end: 30),),
)
First ```cpp Base``` gets constructed, then ```cpp Mixin```, and only then
```cpp Multiple```, regardless of how
the constructor of ```cpp Multiple``` is defined.
Destruction happens in reverse order, so `Multiple -> MixIn -> Base`.

Base constructors can be explicitly called in the member initializer list, but
if a constructor of a base is omitted its default constructor is called.

You should put base class constructor calls before the initialization of
members. The compiler enforces this rule, even though you can put the list of
initializers in wrong order.

#code(
  ```cpp
  struct Multiple : Base, MixIn {
    int mvar;
    Multiple(int i) : mvar{i}, Base{}, MixIn{} { }; // Compiler warning,
  }; // mvar{i} should be last
  ```,
  highlights: ((line: 3, start: 21, end: 27),),
)

== Implementation

=== Constructors

#exbox[```cpp
#include "Date.hpp"

Date::Date(int year, int month, int day)
  : year{year}, month{month}, day{day} {
  if (!isValidDate())                           // only create valid
    throw std::out_of_range{"invalid date"};    // instances, throw if
}                                               // invalid
Date::Date() : Date{1980, 1, 1} { }             // default values
Date::Date(Date const & other)
  : Date{other.year, other.month, other.day} { }
```]

One must initialize all members and enforce an invariant (properties for a value
of the type that are always true).

==== Default Initialization

```
class <classname> {
  <type> <membername>{<default-value>};
};
```

Member variables can have a default value assigned (NSDMI - Non-Static Data
Member Initializers). Such values are used if the member is not present in the
initializer list of the constructor. The initializer list still overrides those
values.

#exbox(title: "Default initialization for members")[
  #code(file: "Date.hpp", ```cpp
  class Date {
    int year{9999}, month{12}, day{31};
    Date();
    Date(int year, int month, int day);
  };
  ```)
  #code(file: "Date.cpp", ```cpp
  Date::Date() { }                           // Date = 31.12.9999
  Date::Date(int year, int month, int day)
    : year{year}, month{month}, day{day} { } // Date = day.month.year
  ```)
]

==== Default constructors

Some special member functions are implicitly available in certain cases (e.g.
default constructor is implicitly available if no other explicit constructor is
declared).

(Re-)implementing the default behavior of the default constructor can be avoided
by defaulting it ```cpp <constructor>() = default;```

The implicit constructor are not always wanted. One can make them explicitly
private or delete them using ```cpp <constructor>() = delete;```

Possible for:
- Default constructor and destructor
- Copy/move constructor
- Copy/move assignment operator

==== Delegating constructors

Constructors can call other constructors. For that the constructor call has to
be in the member initializer list.

#exbox[
  #code(file: "Date.hpp", ```cpp
  class Date {
    Date(Year year, Month month, Day day);
    Date(int year, int month, int day);
  };
  ```)
  #code(file: "Date.cpp", ```cpp
  Date::Date(int year, int month, int day)
    : Date{Year(year), Month(month), Day(day)} { }
  ```)
]

Similar are calls to constructors of base classes

```
Constructor(Parameters)
  : Base{Arguments} {
}
```

=== Member functions

An implicit ```cpp this``` object is available in the scope of a member
function. It's a pointer, so member variables can be accessed with an arrow:
`->`.

If a member function is ```cpp const``` then it must not modify members and can
only call ```cpp const``` member functions.

#exbox(
  ```cpp
  auto Date::isValidDate() const –> bool {
    if (day <= 0) // day is equivalent to this->day
      return false;
    switch (this->month) {
      case 1: case 3: case 5: case 7: case 8: case 10: case 12:
        return this->day <= 31;
      case 4: case 6: case 9: case 11:
        return this->day <= 30;
      case 2:
        return this->day <= (isLeapYear(this->year) ? 29 : 28);
      default:
        return false;
    }
  }
  ```,
)

==== Static member functions

Static member functions cannot be ```cpp const``` and have no ```cpp this```
object. No ```cpp static``` keyword is needed in implementation, only in
declaration. Call with `<classname>::<member>()`

#exbox[
  ```cpp
  class Date {
    static auto isLeapYear(int year) -> bool;
  };
  ```
]

=== Static member variables

No ```cpp static``` keyword is needed in implementation, only in declaration.
```cpp static const``` member can be initialized directly Access outside class
with name qualifier: `<classname>::<member>`

#exbox[
  #code(file: "Date.hpp", ```cpp
  class Date {
    static const Date myBirthday;
    static Date favoriteStudentsBirthday;
    static const Date today{2018, 10, 16};
  };
  ```)

  #code(file: "Date.cpp", ```cpp
  Date const Date::myBirthday{1964, 12, 24};
  Date Date::favoriteStudentsBirthday{1995, 5, 10};
  std::cout << Date::myBirthday;
  ```)
]

== Operator overloading

Custom operators can be overloaded for user-defined types. They're declared like
a function, with a special name. Unary operators have one parameter, binary
operators have two (duh).

```
auto operator op(<parameters>) -> <returntype>

<returntype> operator op(<parameters>)
```

Overloadable operators:
#grid(
  columns: 16,
  `+`,
  `-`,
  `*`,
  `/`,
  `%`,
  `^`,
  `&`,
  `|`,
  `~`,
  `!`,
  `,`,
  `=`,
  `<`,
  `>`,
  `<=`,
  `>=`,

  `++`,
  `--`,
  `<<`,
  `>>`,
  `==`,
  `!=`,
  `&&`,
  `||`,
  `+=`,
  `-=`,
  `/=`,
  `%=`,
  `^=`,
  `&=`,
  `|=`,
  `*=`,

  `<<=`,
  `>>=`,
  `[]`,
  `()`,
  `->`,
  `->*`,
  `new`,
  `new[]`,
  `delete`,
  `delete[]`,
  `<=>`,
)
Non-Overloadable operators:
#grid(
  columns: 16,
  `::`, `.*`, `.`, `?:`,
)
The three-way-comparison operator (also called spaceship operator, `<=>`) can be
implemented to provide all relational (`<, >, <=, >=`) comparisons at once.

#exbox[
  #todo[fix typst cpp starship parsing]

  ```cpp
  #include <compare>

  class Date {
    int year, month, day;
  public:
    auto operator<=>(Date const& right) const -> std::strong_ordering {
      if (year != right.year) {
        return year <=> right.year;
      }
      if (month != right.month) {
        return month <=> right.month;
      }
      return day <=> right.day;
    }
    auto operator==(Date const& right) const -> bool {
      return (*this <=> right) == std::strong_ordering::equal;
    } // Also allows != comparison
  };
  ```
]

Pre- and postfix operators that use the same unary symbols can be overloaded as
follows:
```cpp
auto operator++(DayOfWeek&) -> DayOfWeek;       // prefix
auto operator++(DayOfWeek&, int) -> DayOfWeek;  // postfix
```
```cpp int``` signifies postfix and doesn't change, even if the type the
operator is being overloaded for is something else.

=== Defaulting comparison Operators

The compiler can generate the three-way-comparison operator by defaulting it.
Three-way compares the members in declaration order and implicitly generates the
equality operator as well.
```cpp
class Date {
  int year, month, day;
public:
  auto operator<=>(Date const& right) const = default;
};
```
If you only want equality/inequality, that is possible as well.
```cpp
class Point {
  int x, y;
public:
  auto operator==(Point const& right) const = default;
};
```

=== Ordering

/ Strong order: Values that are equivalent/equal are indistinguishable. Either
  ```cpp a < b```, ```cpp a == b``` or ```cpp a > b``` must be ```cpp true``` \
  ```cpp std::strong_ordering::less``` #h(1fr) for ```cpp a < b``` \
  ```cpp std::strong_ordering::equivalent``` , #h(.5em)
  ```cpp std::strong_ordering::equal``` #h(1fr) for ```cpp a == b``` \
  ```cpp std::strong_ordering::greater``` #h(1fr) for ```cpp a > b``` \
/ Weak order: Values that are equivalent/equal _may be_ distinguishable. Either
  ```cpp a < b```, ```cpp a == b``` or ```cpp a > b``` must be ```cpp true```.
  E.g. ignoring letter case on strings. \
  ```cpp std::weak_ordering::less``` #h(1fr) for ```cpp a < b``` \
  ```cpp std::weak_ordering::equivalent``` #h(1fr) for ```cpp a == b``` \
  ```cpp std::weak_ordering::greater``` #h(1fr) for ```cpp a > b``` \
/ Partial order: Values that are equivalent/equal _may be_ distinguishable.
  Either ```cpp a < b```, ```cpp a == b``` or ```cpp a > b``` _can all be_
  ```cpp false```. E.g. ```cpp double``` as ```cpp NaN``` always compares
  ```cpp false``` even with itself! ```cpp std::isnan``` is required. \
  ```cpp std::partial_ordering::less``` #h(1fr) for ```cpp a < b``` \
  ```cpp std::partial_ordering::equivalent``` #h(1fr) for ```cpp a == b``` \
  ```cpp std::partial_ordering::greater``` #h(1fr) for ```cpp a > b``` \
  ```cpp std::partial_ordering::unordered``` #h(1fr) for none of the above \

=== ```cpp std::ostream``` ```cpp std::istream```

Output operator must be a free function.
- Parameters: ```cpp std::ostream&``` and ```cpp Type const&```
- Returns ```cpp std::ostream&``` for chaining output

#exbox[```cpp
#include <ostream>

class Date {
  int year, month, day;
public:
  auto print(std::ostream& os) const -> void {
    os << year << "/" << month << "/" << day;
  }
};

inline auto operator<<(std::ostream& os, Date const& date) -> std::ostream& {
  date.print(os);
  return os;
}
```]

Similar for ```cpp std::istream```: Input operator must be a free function.
- Parameters: ```cpp std::istream&``` and ```cpp Type &```
- Returns ```cpp std::istream&``` for chaining output

= Namespaces

Namespaces are scopes for grouping and preventing name clashes. The global
namespace has the `::` prefix, it can be omitted if unique. E.g. `::std::cout`
is usually equal to `std::cout`. Namespaces can only be defined outside of
classes and functions.

#exbox[
  ```cpp
  namespace demo {
    auto foo() -> void;             // 1
    namespace subdemo {
      auto foo() -> void { }        // 2
    }
  }
  namespace demo {
    auto bar() -> void {
      foo();                        // 1
      subdemo::foo();               // 2
    }
  }
  auto demo::foo() -> void { }      // 1
  auto main() -> int {
    using demo::subdemo::foo;
    foo();                          // 2
    demo::foo();                    // 1
    demo::bar();
  }
  ```
]

Omitting a name after ```cpp namespace``` hides module internals, it should be
only used in source files (`*.cpp`). The compiler chooses a unique internal
identifier for the anonymous namespace.

== Name resolution

=== Using

- Import a name from a namespace into the current scope:
  ```cpp using std::string;```
- Alias: ```cpp using str = std::string;```
- Importing *all* namespaces: ```cpp using namespace std;```
  - use only in local scope to avoid pollution

=== Argument Dependent Lookup (ADL)

Argument Dependent Lookup is when the compiler encounters an unqualified
function or operator call with an argument of a user-defined type and looks into
the namespace in which that type is defined to resolve the function/operator.

E.g. it is not necessary to write ```cpp std::``` in front of ```cpp for_each```
when ```cpp std::vector::begin()``` is an argument of the function.

==== Operators

Unqualified operator calls don't allow explicit namespace qualification. E.g.
#{
  show "calendar::<<": underline.with(stroke: errwave) // "
  ```
  std::cout calendar::<< birthday;
  ```
}

Functions and operators are looked up in the namespace of the type of their
arguments first. E.g. namespaces `std` and `calendar` for
`std::cout << birthday;`

#exbox(
  title: "Cursed example of C++ implicitly doing shit nobody asked for",
  grid(
    columns: 2,
    code(file: "Adl.hpp", ```cpp
    namespace one {
      struct type_one{};
      auto f(type_one) -> bool {}
    }
    namespace two {
      struct type_two{};
      auto f(type_two) -> void {}
      auto g(one::type_one) -> void {}
      auto h(one::type_one) -> void {}
    }
    auto g(two::type_two) -> void {}
    ```),

    code(file: "Adl.cpp", ```cpp
    #include "Adl.hpp"
    int main() {
      one::type_one t1{};
      f(t1);              // one::f
      two::type_two t2{};
      f(t2);              // two::f
      h(t1);      // (error) not found
      two::g(t1);         // two::g
      g(t1);      // (error) ::g
      g(t2);              // ::g
    }
    ```),
  ),
)

==== More ADL Issues

Generic code (Templates) might not pick up a global ```cpp operator<<``` in an
algorithm call using ```cpp ostream_iterator``` if the value output is from
namespace ```cpp std``` too, e.g. ```cpp using vec = std::vector<int>;```. A workaround is
creating a new type by inheriting from the subtype, e.g. ```cpp std::vector```.

This is very cursed but at least cpp provides functionality for inheriting
constructors.

#exbox[```cpp
using std::ostream;
using std::vector;
using out = std::ostream_iterator<int>;

namespace X {
struct vec : vector<int> {    // vec is a new type
  using vector<int>::vector;  // inherit ctors
};
auto operator<<(ostream& os, vec const& v) -> ostream& {
  copy(begin(v), end(v), out{os, ","});
  return os;
}
}
auto worksWithInheritingCtors(ostream& os) -> void {
  using outv = std::ostream_iterator<X::vec>;
  vector<X::vec> vv{{1, 2, 3}, {4, 5, 6}};
  copy(begin(vv), end(vv), outv{os, "\n"});
}
```]

= Enums

#grid(
  columns: (1fr, 1fr),
  ```
  enum <name> {
    <enumerators>
  };
  ```,
  ```
  enum class <name> {
    <enumerators>
  };
  ```,
)

== Defining

An enumeration creates a new type that can easily be converted to an integral
type (unscoped enumeration only). Conversion from an integral type to an
enumeration is not possible implicitly.

#exbox[```cpp
enum DayOfWeek {
  Mon, Tue, Wed, Thu, Fri, Sat, Sun
};
```]

The individual values (enumerators) are specified in the type. Unless specified
explicitly, the values start with 0 and increase by 1. With `=` values can be
specified for enumerators. Subsequent enumerators get the value incremented
`+1`. Different enumerators can have the same value (because why shouldn't
they).

#exbox[```cpp
enum Month {
  jan = 1, feb, mar, apr, may, jun, jul, aug, sep, oct, nov, dec,
  january = jan, february, march, april, june = jun, july, august,
  september, october, november, december, bestmonthoftheyear = 6
};
```]

== Scoped vs unscoped

Unscoped enumeration (without the ```cpp class``` keyword) converts implicitly
to ```cpp int```. Scoped enumeration on the other hand requires a
```cpp static_cast``` like so:
```cpp
int day = static_cast<int>(DayOfWeek::Sun);
```
Conversion from ```cpp int``` to ```cpp enum``` always requires a
```cpp static_cast```:
```cpp
DayOfWeek tuesday = static_cast<DayOfWeek>(1);
```

Unscoped enumerators leak into surrounding scope, scoped enumerators don't:

#exbox(grid(
  emph[Unscoped],
  ```cpp
  namespace calendar {
  enum DayOfWeek {
    Mon, Tue, Wed, Thu, Fri, Sat, Sun
  };
  //Enumerators are visible here
  }
  auto isWeekend(calendar::DayOfWeek day) -> bool {
    return day == calendar::Sat ||
    day == calendar::Sun;
  }
  ```,
  emph[Scoped],
  ```cpp
  namespace calendar {
  enum class DayOfWeek {
    Mon, Tue, Wed, Thu, Fri, Sat, Sun
  };
  }
  auto isWeekend(calendar::DayOfWeek day) -> bool {
    return day == calendar::DayOfWeek::Sat ||
    day == calendar::DayOfWeek::Sun;
  }
  ```,
))

== Implementing

Operators can be overloaded for enums just like with classes.

=== Specifying the underlying type

Enumerations can specify the underlying type by inheritance. The underlying type
can be any integral type. This allows forward-declaring enumerations or it can
be used to hide implementation details if defined as a class member.

#exbox[```cpp
enum class LaunchPolicy
  : unsigned char
{
  sync = 1,
  async = 2,
  gpu = 4,
  process = 8,
  none = 0,
}
```]

#todo[W6 S28,34(addable),35,36]

= Compile-Time evaluation

C++ allows to mark functions and constructors as ```cpp constexpr```. This
guarantees that the compiler will evaluate the function, which usually leads to
faster program execution. It also provides support for literals type that
can be initialized at compile-time.
Functions must be "pure" for it to work:
- no external side-effects
- no memory
- no exceptions

= User-Defined Literals

ngl, even though this makes C++ even more cursed, it is kinda cool:
User-defined literals allow to defined suffixes to constants to change their
type or value.

```
constexpr auto operator""<suffix>(<parameter>) -> <type>;
```

Caveats:

Must be put in a (separate) namespace
```cpp
namespace R5 {
constexpr auto operator""_r5(unsigned long long v) -> Ring5 {
  return Ring5{static_cast<unsigned>(v % 5)};
}
}
```
Requires using namespace directive

```cpp
using namespace R5;
static_assert(Ring5{2} == 7_r5, "UDL operator");
```

= STL Containers and Iterators

#{
  let node = node.with(width: 2em, height: 2em)
  table(
    columns: (1fr, 1fr, 1fr),
    [Sequence Containers],
    [Associative Containers],
    [Hashed Containers\ (Unordered Associative)],

    [
      Elements are accessible in order as they were inserted/created

      Find in linear time through the algorithm `std::find`
    ],
    [
      Elements are accessible in sorted order

      Find as member function in logarithmic time
    ],
    [
      Elements are accessible in unspecified order

      Find as member function in constant time
    ],

    align(center, diagram(
      node(enclose: (<a>, (3, 0), <c>, <d>)),
      node((0, 0), [A], name: <a>),
      node((1, 0), [C], name: <c>),
      node((2, 0), [D], name: <d>),
      node((2.5, 1), [B], name: <b>),
      edge(<n>, "-|>", bend: -30deg),
      node((3, 0), " ", name: <n>, stroke: colors.black),
    )),

    align(center, diagram(
      node(enclose: (<a>, <b>, <c>, <d>)),
      node((0, 0), [A], name: <a>),
      node((1.5, 1), [B], name: <n>),
      edge(<b>, "-|>", bend: 30deg),
      node((1, 0), [ ], name: <b>, stroke: colors.black),
      node((2, 0), [C], name: <c>),
      node((3, 0), [D], name: <d>),
    )),

    align(center, diagram(
      node(enclose: (<a>, <b>, <c>, <d>)),
      node((0, 0), [D#sub[\#1]], name: <a>),
      node((1, 0), sub[\#2], name: <b>, stroke: colors.black),
      node((1.5, 1), [Z#sub[\#3]], name: <n>),
      edge(<c>, "-|>", bend: -30deg),
      node((2, 0), sub[\#3], name: <c>, stroke: colors.black),
      node((3, 0), [A#sub[\#4]], name: <d>),
    )),
  )
}

All containers have the same/a similar basic interface

#table(
  columns: (1fr, 2fr),
  [Member Function], [Purpose],
  ```cpp begin()
  end()```,
  [Get iterators for algorithms and iteration in general],

  ```cpp erase(iter)
  ```,
  [Removes the element at position the iterator `iter` points to],

  ```cpp insert(iter, value)
  ```,
  [Inserts `value` at the position the iterator `iter` points to],

  ```cpp size()
  empty()```,
  [Check the size of the container],
)

#align(center, diagram(
  spacing: (0pt, 0pt),
  node(enclose: ((1, .5), (6.5, .5)), shape: fletcher.shapes.brace.with(
    dir: top,
    label: ```cpp size()```,
  )),
  ibnode((1, 2), `[0]`),
  ibnode((2, 2), `[1]`),
  ibnode((3, 2), `[2]`),
  ibnode((4, 2), `[3]`),
  ibnode((5, 2), `[4]`),
  ibnode((6, 2), `[5]`),
  bnode((1, 3), $x_0$),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  enode((0, 4)),
  enode((2, 1)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 4.5), height: 2em, box(
    fill: colors.bg,
    width: 9em,
    ```cpp erase(begin())```,
  )),
  edge((1, 3), "<|--<|"),
  enode((6.5, 4.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp insert(end(), x)```,
  )),
  edge((6.5, 3), "--|>"),
  enode((1, .5), box(fill: colors.bg, width: 5.5em, ```cpp begin()
  cbegin()```)),
  edge((1, 2), "-|>"),
  enode((7, .5), box(fill: colors.bg, width: 4.5em, ```cpp end()
  cend()```)),
  edge((7, 2), "-|>"),
))

Containers can be:
- equality compared if they are of the same type (or even lexicographically
  compared with relational operators) as long as their elements can be compared
  accordingly ```cpp v == vv```
- emptied with ```cpp v.clear();```

They can be constructed with:
- default-construction ```cpp std::vector<int> v{};```
- copy-construction from another container of the same type
  ```cpp std::vector<int> vv{v};```
- an initializer list ```cpp std::list<int> l{1, 2, 3, 5, 7, 11}```
- a number of elements ```cpp std::list<int> ll(5, 42)```
- a range between two iterators ```cpp std::deque<int> q{cbegin(l), cend(l)}```
  - might need parenthesis instead of ```cpp {}``` if omitting the type

== Containers

=== Sequence Containers

#h(1fr)
```cpp std::vector<T>``` #h(1em) ```cpp std::deque<T>``` #h(1em)
```cpp std::list<T>``` #h(1em) ```cpp std::array<T>``` #h(1fr)

Define order of elements as inserted/appended.
Lists are good for splicing and in the middle insertions,
```cpp std::vector/std::deque``` are efficient unless bad usage.

==== `std::array`

```cpp
#include <array>

std::array values{1, 1, 3, 6, 9};
```

#align(center, diagram(
  spacing: (0pt, 0pt),
  ibnode((1, 2), `[0]`),
  ibnode((2, 2), `[1]`),
  ibnode((3, 2), `[2]`),
  ibnode((4, 2), `[3]`),
  ibnode((5, 2), `[4]`),
  ibnode((6, 2), `[5]`),
  bnode((1, 3), $x_0$),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  enode((0, 4)),
  enode((2, 1)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 4.5), height: 2em, box(
    fill: colors.bg,
    width: 9em,
    ```cpp front()```,
  )),
  edge((1, 3), "-O"),
  enode((6, 4.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp back()```,
  )),
  edge((6, 3), "-O"),
  enode((0, -.5), box(fill: colors.bg, width: 10em, ```cpp rend()```)),
  edge((0, 2), "-|>"),
  enode((1, .5), box(
    width: 10em,
    ```cpp begin()```,
  )),
  edge((1, 2), "-|>"),
  enode((6, -.5), box(fill: colors.bg, width: 10em, ```cpp rbegin()```)),
  edge((6, 2), "-|>"),
  enode((7, .5), box(
    width: 10em,
    ```cpp end()```,
  )),
  edge((7, 2), "-|>"),
))
An array is a fixed-size "container" to which one cannot insert/append. It can
be initialized at compile-time. One should use std::array instead of C-style
arrays when defining arrays.

==== `std::deque<T>`

```cpp
#include <deque>

std::deque<int> q{begin(v), end(v)};
```

#align(center, diagram(
  spacing: (0pt, 0pt),
  ibnode((1, 2), `at(0)`),
  ibnode((2, 2), `at(1)`),
  ibnode((3, 2), `at(2)`),
  ibnode((4, 2), `at(3)`),
  ibnode((5, 2), `at(4)`),
  ibnode((6, 2), `at(5)`),
  bnode((1, 3), $x_0$),
  edge("..|>"),
  enode((-1, 3), [Growth]),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  edge("..|>"),
  enode((8, 3), [Growth]),
  enode((0, 4)),
  enode((2, 1)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 4.5), height: 2em, box(
    width: 9em,
    [#h(2em)```cpp front()```],
  )),
  edge((1, 3), "-O"),
  enode((6, 4.5), height: 2em, box(
    width: 10em,
    [```cpp back()``` #h(1.5em)],
  )),
  edge((6, 3), "-O"),
  enode((6.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push_back(x)```,
  )),
  edge((6.5, 3), "--|>"),
  enode((.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push_front(x)```,
  )),
  edge((.5, 3), "--|>"),
  enode((3.5, 7), height: 2em, box(
    fill: colors.bg,
    width: 14em,
    ```cpp insert(begin() + 3, x)```,
  )),
  edge((3.5, 3), "--|>"),
  enode((0, -.5), box(fill: colors.bg, width: 10em, ```cpp rend()```)),
  edge((0, 2), "-|>"),
  enode((1, .5), box(width: 10em, ```cpp begin()```)),
  edge((1, 2), "-|>"),
  enode((6, -.5), box(fill: colors.bg, width: 10em, ```cpp rbegin()```)),
  edge((6, 2), "-|>"),
  enode((7, .5), box(width: 10em, ```cpp end()```)),
  edge((7, 2), "-|>"),
))
```cpp std::deque``` is like ```cpp std::vector``` but with additional,
efficient front insertion/removal ```cpp push_front()``` and
```cpp pop_front()```.

```cpp std::vector<bool>``` and ```cpp std::deque<bool>``` have a special
implementation which saves disk space through storing a bool as a bit instead of
a byte but it's oftentimes slower due to masking single bits.

==== `std::list<T>`

```cpp
#include <list>

std::list<int> l(5, 1);
```

#align(center, diagram(
  spacing: (2em, 0pt),

  bnode((0.25, 3), [], width: 1em, fill: colors.comment),
  edge("<->"),
  bnode((1, 3), $x_0$),
  edge("<->"),
  bnode((2, 3), $x_1$),
  edge("<->"),
  bnode((3, 3), $x_2$),
  edge("<->"),
  bnode((4, 3), $x_3$),
  edge("<->"),
  bnode((5, 3), $x_4$),
  edge("<->"),
  bnode((6, 3), $x_5$),
  edge("<->"),
  bnode((6.75, 3), [], width: 1em, fill: colors.comment),

  enode((0, 4)),
  enode((2, 1)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 4.5), height: 2em, box(
    width: 9em,
    [#h(2em)```cpp front()```],
  )),
  edge((1, 3), "-O"),
  enode((6, 4.5), height: 2em, box(
    width: 10em,
    [```cpp back()``` #h(1.5em)],
  )),
  edge((6, 3), "-O"),
  enode((6.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push_back(x)```,
  )),
  edge((6.5, 3), "--|>"),
  enode((.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push_front(x)```,
  )),
  edge((.5, 3), "--|>"),
  enode((3.5, 7), height: 2em, box(
    fill: colors.bg,
    width: 18em,
    ```cpp insert(next(begin(), 3), x)```,
  )),
  edge((3.5, 3), "--|>"),
  enode((.25, .5), box(fill: colors.bg, width: 10em, ```cpp rend()```)),
  edge((.25, 3), "-|>"),
  enode((1, 1.5), box(width: 10em, ```cpp begin()```)),
  edge((1, 3), "-|>"),
  enode((6, .5), box(fill: colors.bg, width: 10em, ```cpp rbegin()```)),
  edge((6, 3), "-|>"),
  enode((6.75, 1.5), box(width: 10em, ```cpp end()```), name: <bruh>),
  edge(<bruh>, (6.75, 3), "-|>"),
))

It's basically a doubly-linked list. Efficient insertion in any position
```cpp insert(next(begin(), 3), x)```, but lower efficiency in bulk operations.
Requires member-function call for ```cpp sort()``` etc because of performance
reasons. Only bi-directional iterators -- no index access! (also performance).

==== `std::forward_list<T>`

```cpp
#include <forward_list>

std::forward_list<int> l{1, 2, 3, 4, 5, 6};
```

#align(center, diagram(
  spacing: (2em, 0pt),

  bnode((0.25, 3), [], width: 1em, fill: colors.comment),
  edge("->"),
  bnode((1, 3), $x_0$),
  edge("->"),
  bnode((2, 3), $x_1$),
  edge("->"),
  bnode((3, 3), $x_2$),
  edge("->"),
  bnode((4, 3), $x_3$),
  edge("->"),
  bnode((5, 3), $x_4$),
  edge("->"),
  bnode((6, 3), $x_5$),
  edge("->"),
  bnode((6.75, 3), [], width: 1em, fill: colors.comment),

  enode((0, 4)),
  enode((2, 1)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 4.5), height: 2em, box(
    width: 9em,
    [#h(2em)```cpp front()```],
  )),
  edge((1, 3), "-O"),
  enode((3.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 32em,
    [#h(6em)```cpp insert_after(next(before_begin(), 3), x)```],
  )),
  edge((3.5, 3), "--|>"),
  enode((.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push_front(x)```,
  )),
  edge((.5, 3), "--|>"),
  enode((.25, 1), box(
    fill: colors.bg,
    width: 10em,
    [```cpp before_begin()```#h(4.5em)],
  )),
  edge((.25, 3), "-|>"),
  enode((1, 1), box(width: 10em, [#h(2.5em)```cpp begin()```])),
  edge((1, 3), "-|>"),
  enode((6.75, 1), box(width: 10em, ```cpp end()```)),
  edge((6.75, 3), "-|>"),
))

It's basically a singly-linked list, meaning efficient insertion *after* any
position, but clumsy with iterator to get "before" position. It only has
forward-iterators and it's clumsy to search and remove. Use member-functions not
algorithms, or avoid completely, except when there is a specific need. Better
use ```cpp std::list``` or even better ```cpp std::vector```

=== Adapters

Adapters are no longer a container, due to the deliberate limitation.

==== `std::stack`

```cpp
#include <stack>

std::stack<int> s{};
s.push(42);
std::cout << s.top();
s.pop();                // does not return the popped element! (performance)
```

#align(center, diagram(
  spacing: (0pt, 0pt),
  bnode((1, 3), $x_0$),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  edge("<|..|>"),
  enode((8, 3), width: 6em, [Grow/shrink]),
  enode((0, 4)),
  enode((0, 2)),
  enode((7, 2)),
  enode((6, 1.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp pop()```,
  )),
  edge((6, 3), "<|--<|"),

  enode((6.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push(x)```,
  )),
  edge((6.5, 3), "--|>"),
  enode((6, 4.5), height: 2em, box(
    width: 10em,
    [```cpp top()```#h(1em)],
  )),
  edge((6, 3), "-O"),
))

This LIFO adapter uses ```cpp std::deque``` (or ```cpp std::vector```,
```cpp std::list```) but limits its functionality to stack operations
(```cpp push_back()```, ```cpp back()``` and ```cpp pop_back()```). Iteration is
thus not possible.

==== `std::queue`

```cpp
#include <queue>

std::queue<int> q{};
q.push(42);
std::cout << q.front();
q.pop();                // does not return the popped element! (performance)
```

#align(center, diagram(
  spacing: (0pt, 0pt),
  enode((-1, 3), width: 4em, [Shrink]),
  edge("..|>"),
  bnode((1, 3), $x_0$),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  edge("..|>"),
  enode((8, 3), [Grow]),
  enode((0, 4)),
  enode((0, 2)),
  enode((7, 2)),
  enode((1, 1.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp pop()```,
  )),
  edge((1, 3), "<|--<|"),

  enode((6.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push(x)```,
  )),
  edge((6.5, 3), "--|>"),
  enode((6, 4.5), height: 2em, box(
    width: 10em,
    [```cpp back()```#h(1.5em)],
  )),
  edge((6, 3), "-O"),
  enode((1, 4.5), height: 2em, box(
    width: 10em,
    ```cpp front()```,
  )),
  edge((1, 3), "-O"),
))

This FIFO adapter uses ```cpp std::deque``` (or ```cpp std::list```) and limits
its functionality to queue operations (```cpp push_back()``` and
```cpp pop_front()```). Iteration is thus not possible.

==== `std::priority_queue`

```cpp
#include <stack>

std::priority_queue<int> q{};
```

#align(center, diagram(
  spacing: (0pt, 0pt),
  bnode((1, 3), $x_0$),
  bnode((2, 3), $x_1$),
  bnode((3, 3), $x_2$),
  bnode((4, 3), $x_3$),
  bnode((5, 3), $x_4$),
  bnode((6, 3), $x_5$),
  edge("<|..|>"),
  enode((8, 3), width: 6em, [Grow/shrink]),
  enode((0, 4)),
  enode((0, 2)),
  enode((7, 2)),
  enode((6, 1.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp pop()```,
  )),
  edge((6, 3), "<|--<|"),

  enode((6.5, 5.5), height: 2em, box(
    fill: colors.bg,
    width: 10em,
    ```cpp push(x)```,
  )),
  edge((6.5, 3), "--|>"),
  enode((6, 4.5), height: 2em, box(
    width: 10em,
    [```cpp top()```#h(1em)],
  )),
  edge((6, 3), "-O"),
))

This adapter uses ```cpp std::deque``` (or ```cpp std::vector```) and limits its
functionality to stack operations but keeps elements partially sorted as
(binary) heap. ```cpp top()``` element is always the smallest (requires element
type to be comparable).

=== Associative Containers

Associative Containers, also called Sorted Tree Containers, allow searching by
content, not by sequence. So you can search by key, access key or key-value
pair.

#table(
  columns: (1fr, 1fr, 1fr),
  [], [Key Only], [Key-Value Pair],
  emph[Key Unique], ```cpp std::set<T>```, ```cpp std::map<K, V>```,
  emph[Multiple Equivalent Keys],
  ```cpp std::multiset<T>```,
  ```cpp std::multimap<K, V>```,
)

==== `std::set<T>`

```cpp
#include <set>

std::set<char> vowels{'a', 'e', 'o', 'u', 'i', 'y'};
```

The set stores elements in sorted order (ascending by default, but order can be
overwritten by the 2nd template parameter).
Iteration walks over the elements in order, keys cannot be modified through
them.

Use member functions for ```cpp .find()``` and ```cpp .count()``` for
performance reasons;
they use Tree-search instead of sequential search.
- Result of ```cpp .count(element)``` is either 0 or 1
- Since C++20 there is a ```cpp .contains(element)``` member

==== `std::map<K, V>`

```cpp
#include <map>

std::map<char, size_t> vowels{
  {'a', 3}, {'e', 8}, {'i', 5}, {'o', 4}, {'u', 2}, {'y', 1}
};
```

#align(center, diagram(
  spacing: (0pt, 0pt),
  ibnode((1, 2), `['a']`),
  ibnode((2, 2), `['e']`),
  ibnode((3, 2), `['i']`),
  ibnode((4, 2), `['o']`),
  ibnode((5, 2), `['u']`),
  ibnode((6, 2), `['y']`),
  bnode((1, 3), `3`),
  bnode((2, 3), `8`),
  bnode((3, 3), `5`),
  bnode((4, 3), `4`),
  bnode((5, 3), `2`),
  bnode((6, 3), `1`),
  enode((2, 1), height: 3em),
  enode((0, 2)),
  enode((7, 2)),
  enode((0, -.5), box(fill: colors.bg, width: 10em, ```cpp rend()```)),
  edge((0, 2), "-|>"),
  enode((1, .5), box(width: 10em, ```cpp begin()```)),
  edge((1, 2), "-|>"),
  enode((6, -.5), box(fill: colors.bg, width: 10em, ```cpp rbegin()```)),
  edge((6, 2), "-|>"),
  enode((7, .5), box(width: 10em, ```cpp end()```)),
  edge((7, 2), "-|>"),
))

Map stores key-value pairs in sorted order (Sorted by key in ascending order,
order can be overwritten by the 3rd template parameter). Iterators access
```cpp std::pair<key, value>```. Use ```cpp .first``` for key and
```cpp .second``` for value.

The indexing operator ```cpp []``` inserts a new entry automatically if key is
not present! The key is the argument of the index operator, values is the
default value of the value type. It returns the value by reference, which allows
modification.

==== `std::multiset<T>` and `std::multimap<K, V>`

```cpp
#include <set>
#include <map>

std::multiset<char> letters{'a', 'a', 'c', 'c', 'c', 'f'};
std::multimap<int, char> cletters{
  {1, 'a'}, {1, 'c'}, {2, 'a'}, {2, 'c'}, {2, 'f'}
};
```

#align(center, diagram(
  spacing: (0pt, 0pt),
  bnode((1, 3), `'a'`),
  bnode((2, 3), `'a'`),
  bnode((3, 3), `'c'`),
  bnode((4, 3), `'c'`),
  bnode((5, 3), `'c'`),
  bnode((6, 3), `'e'`),
  bnode((7, 3), `'e'`),
  bnode((8, 3), `'f'`),
  enode((0, 4)),
  enode((0, 3)),
  enode((2, 1)),
  enode((9, 3)),

  enode((8, 4.5), height: 2em, box(
    width: 12em,
    [#h(2em)```cpp upper_bound('e')```],
  )),
  edge((8, 3), "-|>"),
  enode((3, 4.5), height: 2em, box(
    width: 10em,
    [```cpp lower_bound('b')```#h(4em)],
  )),
  edge((3, 3), "-|>"),
  enode((5, 5.5), height: 2em, box(
    width: 10em,
    ```cpp equal_range('c')```,
  )),
  edge((2.5, 3), "-|>"),
  edge((6, 3), "-|>"),
  enode((0, -.5), box(fill: colors.bg, width: 10em, ```cpp rend()```)),
  edge((0, 3), "-|>"),
  enode((1, .5), box(width: 10em, ```cpp begin()```)),
  edge((1, 3), "-|>"),
  enode((8, -.5), box(fill: colors.bg, width: 10em, ```cpp rbegin()```)),
  edge((8, 3), "-|>"),
  enode((9, .5), box(width: 10em, ```cpp end()```)),
  edge((9, 3), "-|>"),
))

Multiple equivalent keys allowed, use ```cpp equal_range()``` or
```cpp lower_bound()``` / ```cpp upper_bound()``` member functions/algorithms to
find boundaries of equivalent keys.

=== Hashed Containers

==== `std::unordered_set<T>`

```cpp
#include <unordered_set>

std::unordered_set<char> vowels{'a', 'e', 'i', 'o', 'u'};
```

C++11 introduced associative containers using hashing which have more efficient
lookup and no sorting. The standard lackss feature for creating your own hash
functions, but there are the ```cpp std::hash<T>``` functor for library types and
built-in types provided, esp. ```cpp std::string```. DIY programming of hash
functions is hard and prone to failure, i.e. it might produce too many
collisions $->$ stick to standard types, like ```cpp std::string``` for keys.

==== `std::unordered_map<K, V>`

```cpp
#include <unordered_map>

std::unordered_map<std::string, int> words{
  {"theanswer", 42}, {"h4x0r", 1337}, {"nice", 69}
};
```

Usage is almost equivalent to ```cpp std::map``` except for the lack of
ordering.

== Iterators

#grid(
  columns: 2,
  [
    Different containers support iterators of different capabilities. Categories
    are formed around increasing "power".
    - ```cpp std::input_iterator``` corresponds to ```cpp istream_iterator```'s
      capabilities
    - ```cpp std::ostream_iterator``` is an ```cpp output_iterator```
    - ```cpp std::vector<T>``` provides ```cpp random_access``` iterators

    === Categories

    Some algorithms only work with powerful iterators, e.g. ```cpp std::sort()```
    requires a pair of random access iterators (it needs to jump forward and
    backward). Some algorithms can be implemented better with more powerful
    iterators E.g. ```cpp std::advance()``` or ```cpp std::distance()```.
  ],
  diagram(
    spacing: (.5em, .5em),
    node((0, -.1), " ", stroke: none),
    node((0, -5), [Output Iterator]),
    node((0, -4), " ", stroke: none),
    node((0, 0), [Input Iterator]),
    node((0, 1), stroke: none, [Forward Iterator]),
    node((0, 2), stroke: none, [Bidirectional Iterator]),
    node((0, 3), stroke: none, [Random Access Iterator]),
    node(inset: 0pt, enclose: ((0, -1), (0, 1))),
    node(inset: 0pt, enclose: ((0, -2), (0, 0), (0, 2))),
    node(inset: 0pt, enclose: ((0, -3), (0, 0), (0, 3))),
  ),
)

#exbox(```cpp
template<class InputIt, class OutputIt>
auto copy(InputIt first, InputIt last, OutputIt result) -> OutputIt;

template<class RandomAccessIterator>
void sort(RandomAccessIterator first, RandomAccessIterator last);
```)

==== Input Iterator

#grid(
  columns: 2,
  [
    Supports reading the "current" element of type ```cpp Element```.
    It allows for one-pass input algorithms, so it cannot step backwards.
    Models: ```cpp std::istream_iterator``` and ```cpp std::istream```.
    Comparison is possible with ```cpp ==``` and ```cpp !=``` to other iterator
    objects of the same type: ```cpp It```.
    It can be copied, but after increment (calling ```cpp ++```) #tr[*all other copies
    are invalid!*] ```cpp *it++``` is allowed explicitly (by the standard)
  ],
  ```cpp
  struct input_iterator_tag{};

  auto operator* () -> Element;
  auto operator++() -> It&;
  auto operator++(int) -> It;
  auto operator==(It const&) -> bool;
  auto operator!=(It const&) -> bool;
  auto operator= (It const&) -> It&;
  It(It const&); //copy ctor
  ```,
)

==== Forward Iterator

#grid(
  columns: 2,
  [
    It can do whatever an input iterator can, plus changing the "current"
    element (of type ```cpp Element```), unless the container or its elements
    are ```cpp const```.
    It still allows only for one-pass input algorithms, so it cannot step backwards,
    but can keep iterator copy around for later reference.
    It models the ```cpp std::forward_list``` iterators.
  ],
  ```cpp
  struct forward_iterator_tag{};

  // all from input iterator
  // only difference is this ref
  auto operator* () -> Element&;
  ```,
)

==== Bidirectional Iterator

#grid(
  columns: 2,
  [
    It can do whatever a forward iterator can, plus going backwards. It allows
    for forward-backward-pass algorithms and models the ```cpp std::set```
    iterators.
  ],
  ```cpp
  struct bidirectional_iterator_tag{};

  // all from forward iterator plus
  auto operator--() -> It&;
  auto operator--(int) -> It;
  ```,
)

==== Random Access Iterator

#grid(
  columns: 2,
  [
    It can do whatever a bidrectional iterator can, plus:
    - Directly access element at index (offset to current position): distance
      can be positive or negative
    - Go $n$ steps forward or backward
    - "Subtract" two iterators to get the distance
    - Compare with relational operators (```cpp <, <=, >, >=```)
    It allows random access in algorithms and models the ```cpp std::vector```
    iterators.
  ],
  ```cpp
  struct random_access_iterator_tag{};

  // all from bidir iterator plus
  auto operator[](distance) -> Element&;
  auto operator+(distance) -> It;
  auto operator+=(distance) -> It&;
  auto operator-(distance) -> It;
  auto operator-=(distance) -> It&;
  auto operator-(It const &) -> distance;
  //relational operators, like <
  ```,
)

==== Output Iterator

#grid(
  columns: 2,
  [
    It can write value to current element, but only once
    (```cpp *it = value```), then increment is required. Itys modeled after
    ```cpp std::ostream_iterator```. Most other iterators can also act as
    output iterators, unless the underlying container is const, except for
    associative containers, they allow only read-only iteration. No comparison
    and end to an out range is not queryable.
  ],
  ```cpp
  struct output_iterator_tag{};

  auto operator*() -> Element&;
  auto operator++() -> It&;
  auto operator++(int) -> It;
  ```,
)

=== Functions

==== `std::distance`

```cpp
#include <iterator>;

std::distance(start, goal);
```

It counts the number of "hops" iterator start must make until it reaches goal.
Efficient for random access iterators, for other iterators the algorithm has to
hop to the element one-by-one. This implies that goal has to be "after" start.
I.e. reachable by an arbitrary number of ```cpp ++``` calls.

==== `std::advance`

```cpp
#include <iterator>;

std::advance(iter, n);
```

It lets ```cpp iter``` "hop" ```cpp n``` times. Efficient for random access
iterators, for other iterators, the algorithm has to loop. It also allows
negative ```cpp n``` for bidirectional iterators.

==== `std::next`

```cpp
#include <iterator>;

std::next(iter);
```

It has a default step of size 1, but can be specified. It makes a copy of the
argument, the argument can also be a temporary.

```cpp std::advance``` on the other hand requires a step, modifies the argument
iterator and returns void.

#exbox(```cpp
auto main() -> int {
  std::vector primes{2, 3, 5, 7, 11, 13};

  auto current = std::begin(primes);
  auto afterNext = std::next(current);
  std::cout << "cur: " << *current << " after: " << *afterNext << '\n';

  std::advance(current, 1);
  std::cout << "cur: " << *current << " after: " << *afterNext << '\n';
}
```)

=== A word on mutability

Declaring an iterator ```cpp const``` would not allow modifying the iterator object
(E.g. you cannot call ```cpp ++```).
```cpp cbegin()``` and ```cpp cend()``` return ```cpp const_iterators```:
This does not imply the iterator to be ```cpp const```,
the elements the iterator walks over are ```cpp const```.

= STL Algorithms

```cpp #include <algorithm>``` provides filling, finding, transformation etc.

```cpp #include <numeric>``` provides generic numeric functions.

Algorithms work with ranges specified by iterators.
Input: 1 or 2 Ranges, a start and optionally an end (At least for first range).
Output: start, but no end.

== Iterators as Output of Ranges

Streams need a wrapper to be used with algorithms:
- ```cpp std::ostream``` `->` ```cpp std::ostream_iterator<T>```
- ```cpp std::istream``` `->` ```cpp std::istream_iterator<T>```
Default-constructed ```cpp std::istream_iterator<T>``` marks `EOF`
#exbox(```cpp
auto redirect(std::istream & in, std::ostream & out) -> void {
  using in_iter = std::istream_iterator<char>;
  using out_iter = std::ostream_iterator<char>;
  std::copy(in_iter{in}, in_iter{}, out_iter{out});
}
```)

== Reading signatures

Each algorithm has a name, parameters and a return type (or is void).

```cpp
//             Template header
// vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv
template<class InputIt, class UnaryFunction>
UnaryFunction for_each(InputIt first, InputIt last, UnaryFunction f);
// ^^^^^^^^^^ ^^^^^^^^ ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// Returntype   Name                  Parameters
```

The description specifies the requirements. Parameter and return types are usually template
parameters (next week).

== Terminology

=== C++ Functor

A functor is a type (class) that provides a call operator: ```cpp operator()```.
An object/instance of that type can be called like a function.
It can provide multiple overloads of the call operator (usually not necessary) and
can take any number of parameters and have an arbitrary return type.
Lambdas are realized with functors internally.

#exbox(```cpp
struct Accumulator {
  int count{0};
  int accumulatedValue{0};
  auto operator()(int value) -> void {
    count++;
    accumulatedValue += value;
  }
  int average() const;
  int sum() const;
};
auto average(std::vector<int> values) -> int {
  Accumulator acc{};
  for(auto v : values) { acc(v); }
  return acc.average();
}
```)

=== Predicates

A function or a lambda returning bool (or a type convertible to bool).

Unary: ```cpp auto is_odd = [](auto i) -> bool {return i % 2;};```

Binary: ```cpp auto divides = [](auto i, auto j) -> bool {return !(i % j);};```

== Standard Functor Template Classes

```cpp #include <functional>```

If there is only a simple expression used, there is a chance that the std
contains a functor for it.
For almost all operators, also relational operators, e.g., sorting in descending
order, there is an std functor.
```cpp
transform(v.begin(), v.end(), v.begin(), [](auto x){return -x;});
// ==
transform(v.begin(), v.end(), v.begin(), std::negate<>{});
```

/ Binary arithmetic and logical: #grid(
    columns: (auto, 1fr, auto, 1fr, auto, 1fr),
    ```cpp plus<>```,
    ```cpp +```,
    ```cpp minus<>```,
    ```cpp -```,
    ```cpp divides<>```,
    ```cpp /```,

    ```cpp modulus<>```,
    ```cpp %```,
    ```cpp logical_and<>```,
    ```cpp &&```,
    ```cpp logical_or<>```,
    ```cpp ||```,
  )
/ Unary: #grid(
    columns: (auto, 1fr, auto, 1fr, auto, 1fr),
    ```cpp negate<>```, ```cpp -```, ```cpp logical_not<>```, ```cpp !```,
  )
/ Binary comparison: #grid(
    columns: (auto, 1fr, auto, 1fr, auto, 1fr),
    ```cpp less_equal<>```,
    ```cpp <=```,
    ```cpp less<>```,
    ```cpp <```,
    ```cpp equal_to<>```,
    ```cpp ==```,

    ```cpp greater_equal<>```,
    ```cpp >=```,
    ```cpp greater<>```,
    ```cpp >```,
    ```cpp not_equal_to<>```,
    ```cpp !=```,
  )

Associative containers allow an additional template argument for the comparison
operation. It must be a functor class giving a binary predicate,
which must be irreflexive and transitive.
```cpp
std::set<int, std::greater<>> reverse_int_set{};
```
Own functors can provide special sort order, e.g., case-less comparison of
strings. Requirements for sorting must still be fulfilled,
e.g. ```cpp >=``` (```cpp std::greater_equal```) is not allowed (is reflexive!)

== Algorithms

=== ```cpp for_each```

Executes an operation for each element in a range. It returns the
function/object passed as operation.
Operation is a function, lambda or functor.

#exbox(```cpp
auto values = std::vector{3, 0, 1, 4, 0, 2};
auto f = [](auto v) {}; // complex operation
std::for_each(begin(values), end(values), f);
```)

=== ```cpp transform```

For mapping one range (or two ranges of same size) to new values.

#exbox(```cpp
auto counts = std::vector{3, 0, 1, 4, 0, 2};
auto letters = std::vector{'g', 'a', 'u', 'y', 'f', 'o'};
auto combined = std::vector<std::string>{};
auto times = [](auto i, auto c) { return std::string(i, c); };
std::transform(begin(counts), end(counts), begin(letters),
               std::back_inserter(combined), times);
// { "ggg", "", "u", "yyyy", "", "oo" }
```)

=== ```cpp merge```

For merging two ranges. #tr[The ranges must be pre-*sorted*.]

#exbox(```cpp
std::vector r1{9, 12, 17, 23, 54, 57, 85, 95};
std::vector r2{2, 30, 32, 41, 49, 63, 72, 88};
std::vector d(r1.size() + r2.size(), 0);
std::merge(begin(r1), end(r1), begin(r2), end(r2), begin(d));
// {2, 9, 12, 17, 23, 30, 32, 41, 49, 54, 57, 63, 72, 85, 88, 95}
```)

=== ```cpp remove```

Does *not* actually remove the elements. #comment[> but $(g^+)^+$]

It moves the "not-removed" elements to the front and returns an iterator to the
end of the "new" range.

#exbox(```cpp
auto values = std::vector{54, 13, 17, 95, 2, 57, 12, 9};
auto is_prime = [](unsigned u) {/*...*/};
auto removed = std::remove_if(begin(values), end(values), is_prime);
// {54, 95, 57, 12, 9, ?, ?, ?}
//  ^                  ^       ^
//  begin(values)      removed end(values)
```)
To get rid of the "removed" elements usually the "erase" member function is
called: \
```cpp values.erase(removed, values.end());```

=== ```cpp accumulate```

An ```cpp #include <numeric>``` algorithm that
can be used in non-numeric contexts (basically a fold/reduce).
#exbox(```cpp
std::vector<std::string> names{"Joe", "Doe", "Shmoe"};
auto accumulatedString = std::accumulate(
  next(begin(names)), // First elem
  end(names),         // End
  names.at(0),        // Neutral elem
  [](std::string const & acc, std::string const & element) {
    return acc + ", " + element;
  });
// Joe, Doe, Shmoe
```)

=== ```cpp _if``` versions

Take a predicate (instead of a value) to provide a condition.
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  ```cpp count_if```,
  ```cpp find_if```,
  ```cpp find_if_not```,
  ```cpp copy_if```,

  ```cpp remove_if```,
  ```cpp remove_copy_if```,
  ```cpp replace_if```,
  ```cpp replace_copy_if```,
)

=== ```cpp _n``` versions

Related to a number provided (usually instead of the "last" iterator).
#grid(
  columns: (1fr, 1fr, 1fr, 1fr, 1fr),
  ```cpp search_n```,
  ```cpp copy_n```,
  ```cpp fill_n```,
  ```cpp generate_n```,
  ```cpp for_each_n```,
)

== Heap Algorithms

Heap Algorithms implement a binary heap on a sequenced
container, so they require random access iterator.
They guarantee that the top element is the largest (max).

Adding and removing elements have
performance guarantees:
- ```cpp make_heap``` $O(3 dot n)$
- ```cpp pop_heap```  $O(2 dot log(n))$
- ```cpp push_heap``` $O(log(n))$
- ```cpp sort_heap``` $O(n dot log(n)$

#let (
  bx,
  nb,
  bnode,
  rb,
  gb,
  ob,
  pb,
  bb,
  rbn,
  gbn,
  obn,
  pbn,
  bbn,
  A,
  B,
  C,
  D,
  E,
  ibnode,
) = bn-abbrevs

#exbox(
  grid(
    columns: 2,
    ```cpp
    std::vector<int> v{3,1,4,1,5,9,2,6};
    ```,
    stack(dir: ltr, bx[3], bx[1], bx[4], bx[1], bx[5], bx[9], bx[2], bx[6]),
    ```cpp
    make_heap(v.begin(), v.end());
    ```,
    stack(dir: ltr, bx[9], bx[6], bx[4], bx[1], bx[5], bx[3], bx[2], bx[1]),
    grid.cell(colspan: 2, align: center, diagram(
      spacing: (0pt, .5em),
      bnode((4, 0), [9]),
      edge("-|>"),
      edge((6, 1), "-|>"),
      bnode((2, 1), [6]),
      edge((1, 2), "-|>"),
      edge((3, 2), "-|>"),
      bnode((6, 1), [4]),
      edge((5, 2), "-|>"),
      edge((7, 2), "-|>"),
      bnode((1, 2), [1]),
      edge((0, 3), "-|>"),
      bnode((3, 2), [5]),
      bnode((5, 2), [3]),
      bnode((7, 2), [2]),
      bnode((0, 3), [1]),
    )),

    ```cpp
    pop_heap(v.begin(), v.end());
    ```,
    stack(dir: ltr, bx[6], bx[4], bx[1], bx[5], bx[3], bx[2], bx[1], rb[9]),

    grid.cell(colspan: 2, align: center, diagram(
      spacing: (0pt, .5em),
      bnode((4, 0), [6]),
      edge("-|>"),
      edge((6, 1), "-|>"),
      bnode((2, 1), [5]),
      edge((1, 2), "-|>"),
      edge((3, 2), "-|>"),
      bnode((6, 1), [4]),
      edge((5, 2), "-|>"),
      edge((7, 2), "-|>"),
      bnode((1, 2), [1]),
      edge((0, 3), "-|>"),
      bnode((3, 2), [1]),
      bnode((5, 2), [3]),
      bnode((7, 2), [2]),
      rbn((0, 3), [9]),
    )),
    ```cpp
    v.pop_back();
    ```,
    stack(dir: ltr, bx[6], bx[4], bx[1], bx[5], bx[3], bx[2], bx[1]),

    grid.cell(colspan: 2, align: center, diagram(
      spacing: (0pt, .5em),
      bnode((4, 0), [6]),
      edge("-|>"),
      edge((6, 1), "-|>"),
      bnode((2, 1), [5]),
      edge((1, 2), "-|>"),
      edge((3, 2), "-|>"),
      bnode((6, 1), [4]),
      edge((5, 2), "-|>"),
      edge((7, 2), "-|>"),
      bnode((1, 2), [1]),
      bnode((3, 2), [1]),
      bnode((5, 2), [3]),
      bnode((7, 2), [2]),
    )),

    ```cpp
    v.push_back(8);
    ```,
    stack(dir: ltr, bx[6], bx[4], bx[1], bx[5], bx[3], bx[2], bx[1], pb[8]),

    ```cpp
    push_heap(v.begin(), v.end());
    ```,
    stack(dir: ltr, bx[8], bx[6], bx[4], bx[1], bx[5], bx[3], bx[2], bx[1]),
    grid.cell(colspan: 2, align: center, diagram(
      spacing: (0pt, .5em),
      pbn((4, 0), [8]),
      edge("-|>"),
      edge((6, 1), "-|>"),
      bnode((2, 1), [6]),
      edge((1, 2), "-|>"),
      edge((3, 2), "-|>"),
      bnode((6, 1), [4]),
      edge((5, 2), "-|>"),
      edge((7, 2), "-|>"),
      bnode((1, 2), [1]),
      edge((0, 3), "-|>"),
      bnode((3, 2), [5]),
      bnode((5, 2), [3]),
      bnode((7, 2), [2]),
      bnode((0, 3), [1]),
    )),

    ```cpp
    sort_heap(v.begin(), v.end());
    ```,
    stack(dir: ltr, bx[1], bx[1], bx[2], bx[3], bx[4], bx[5], bx[6], bx[8]),
  ),
)

== Pitfalls

=== Mismatching Iterator Pairs

It is mandatory that the iterators specifying a range need to belong to the same
range. Advancing the "first" iterator has to reach the "last" iterator eventually
(without leaving the range). Otherwise, access of the value might result in undefined behavior.

=== Not reserving enough space

If you use an iterator for specifying the output of an algorithm, you need to make sure that enough
space is allocated. Otherwise the output is copied into (possibly) unallocated
memory.

If we want to insert elements into a container without pre-allocating the
required memory, we can use inserter functions that take care of it:

/ `back_inserter`: Creates an ```cpp std::back_insert_iterator```, which uses
  the ```cpp push_back``` member function of the container
/ `front_inserter`: Creates an ```cpp std::front_insert_iterator```, which
  uses the ```cpp push_front``` member function of the container
/ `inserter`: Creates an ```cpp std::insert_iterator```, which uses the
  ```cpp insert``` member function of the container

=== Input invalidation

Some operations on containers invalidate its iterators.
#exbox(title: ```cpp std::vector<T>::push_back```)[
  If the new ```cpp size()```  is greater than ```cpp capacity()``` then all iterators
  and references (including the past-the-end iterator) are
  invalidated. Otherwise only the past-the-end iterator is
  invalidated.

  #show raw.where(lang: "cpp"): it => {
    show "values.push_back(v);": underline.with(stroke: errwave) // "
    it
  }
  #code(
    ```cpp
    std::vector<unsigned> values{3, 0, 1, 4, 0, 2};
    auto f = [&values](unsigned v) {
      values.push_back(v);
    };
    std::for_each(begin(values), end(values), f);
    ```,
    highlights: (
      (line: 3, start: 3),
      (line: 5, start: 15, end: 27),
      (line: 5, start: 30, end: 40),
    ),
  )
]

== STL

=== Numeric algorithms

#notbox[
  ```cpp accumulate``` deduces the accumulator's type
  from initial value
  ```cpp
  std::vector<double> values{1.5, 2.5, 3.5};
  auto sum = std::accumulate(begin(values), end(values), 0); // 6
  ```
]
```cpp
#include <numeric>

iota(ForwardIt first, ForwardIt last, T value);
adjacent_difference(InputIt first, InputIt last, OutputIt result);// Op op
accumulate(InputIt first, InputIt last, T init);                  // Op op
partial_sum(InputIt first, InputIt last, OutputIt result);        // Op op
inner_product(InputIt1 first1, InputIt1 last1,
              InputIt2 first2, T init);                // Op1 op1, Op2 op2
```
=== Property checking algorithms
```cpp
#include <algorithm>
any_of(InputIt first, InputIt last, Pred pred);
is_permutation(ForwardIt1 first1, ForwardIt1 last1,
               ForwardIt2 first2);                          // BinaryPred p
is_permutation(ForwardIt1 first1, ForwardIt1 last1,
               ForwardIt2 first2, ForwardIt2 last2);        // BinaryPred p
mismatch(InputIt1 first1, InputIt1 last1, InputIt2 first2); // BinaryPred p
mismatch(InputIt1 first1, InputIt1 last1,
         InputIt2 first2, InputIt2 last2);                  // BinaryPred p
all_of(InputIt first, InputIt last, Pred pred);
equal(InputIt1 first1, InputIt1 last1, InputIt2 first2);    // BinaryPred p
equal(InputIt1 first1, InputIt1 last1,
      InputIt2 first2, InputIt2 last2);                     // BinaryPred p
none_of(InputIt first, InputIt last, Pred pred);
```
=== Find algorithms
```cpp
#include <algorithm>

search(ForwardIt1 first1, ForwardIt1 last1,
       ForwardIt2 first2, ForwardIt2 last2);                // BinaryPred p
count(InputIt first, InputIt last, const T& value);
find(InputIt first, InputIt last, const T& value);
find_first_of(ForwardIt1 first1, ForwardIt1 last1,
              ForwardIt2 first2, ForwardIt2 last2);         // BinaryPred p
search_n(ForwardIt first, ForwardIt last,
         Size count, const T& value);                       // BinaryPred p
find_if(InputIt first, InputIt last, Pred pred);
adjacent_find(ForwardIt first, ForwardIt last);             // BinaryPred p
find_if_not(InputIt first, InputIt last, Pred pred);
count_if(InputIt first, InputIt last, Pred pred);
find_end(ForwardIt1 first1, ForwardIt1 last1,
         ForwardIt2 first2, ForwardIt2 last2);              // BinaryPred p
```
=== Copy and replace algorithms
```cpp
#include <algorithm>

transform(InputIt first, InputIt last, OutputIt result, UnaryOp op);
transform(InputIt1 first1, InputIt1 last1,
          InputIt2 first2, OutputIt result, BinaryOp op);
replace(ForwardIt first, ForwardIt last,
        const T& old_value, const T& new_value);
replace_copy(InputIt first, InputIt last, OutputIt result,
             const T& old_value, const T& new_value);
swap_ranges(ForwardIt1 first1, ForwardIt1 last1, ForwardIt2 first2);
replace_if(ForwardIt first, ForwardIt last,
           Pred pred, const T& new_value);
copy_backward(BidirectionalIt first, BidirectionalIt last,
              BidirectionalIt result_end);
copy(InputIt first, InputIt last, OutputIt result);
copy_if(InputIt first, InputIt last, OutputIt result, Pred pred);
copy_n(InputIt first, Size count, OutputIt result);
replace_copy_if(InputIt first, InputIt last, OutputIt result,
                Pred pred, const T& new_value);
```
=== Remove, unique, and rotate algorithms
```cpp
#include <algorithm>

reverse_copy(BidirectionalIt first, BidirectionalIt last, OutputIt result);
prev_permutation(BidirectionalIt first, BidirectionalIt last); // Comp comp
unique(ForwardIt first, ForwardIt last);                    // BinaryPred p
remove(ForwardIt first, ForwardIt last, const T& value);
rotate_copy(ForwardIt first, ForwardIt middle,
            ForwardIt last, OutputIt result);
reverse(BidirectionalIt first, BidirectionalIt last);
next_permutation(BidirectionalIt first, BidirectionalIt last); // Comp comp
rotate(ForwardIt first, ForwardIt middle, ForwardIt last);
remove_if(ForwardIt first, ForwardIt last, Pred pred);
remove_copy_if(InputIt first, InputIt last, OutputIt result, Pred pred);
remove_copy(InputIt first, InputIt last, OutputIt result, const T& value);
unique_copy(InputIt first, InputIt last, OutputIt result);  // BinaryPred p
```
=== Fill and generate algorithms
```cpp
#include <algorithm>

fill_n(OutputIt first, Size count, const T& value);
generate_n(OutputIt first, Size count, Gen generator);
generate(ForwardIt first, ForwardIt last, Gen generator);
fill(ForwardIt first, ForwardIt last, const T& value);
```
=== Partition algorithms
```cpp
#include <algorithm>

partition_point(ForwardIt first, ForwardIt last, Pred pred);
stable_partition(BidirectionalIt first, BidirectionalIt last, Pred pred);
is_partitioned(InputIt first, InputIt last, Pred pred);
partition_copy(InputIt first, InputIt last,
               OutputIt true_result, OutputIt false_result, Pred pred);
partition(BidirectionalIt first, BidirectionalIt last, Pred pred);
```
=== Sorting algorithms
```cpp
#include <algorithm>

sort(RandomIt first, RandomIt last);                          // Comp comp
partial_sort(RandomIt first, RandomIt middle, RandomIt last); // Comp comp
partial_sort_copy(InputIt first, InputIt last, RandomIt result_first,
                  RandomIt result_last);                      // Comp comp
is_sorted(ForwardIt first, ForwardIt last);                   // Comp comp
stable_sort(RandomIt first, RandomIt last);                   // Comp comp
nth_element(RandomIt first, RandomIt nth, RandomIt last);     // Comp comp
```
=== Sorted sequence algorithms
```cpp
#include <algorithm>

inplace_merge(BidirectionalIt first, BidirectionalIt middle,
              BidirectionalIt last);                          // Comp comp
binary_search(ForwardIt first, ForwardIt last, const T& val); // Comp comp
merge(InputIt1 first1, InputIt1 last1,
      InputIt2 first2, InputIt2 last2, OutputIt result);      // Comp comp
equal_range(ForwardIt first, ForwardIt last, const T& value); // Comp comp
lower_bound(ForwardIt first, ForwardIt last, const T& value); // Comp comp
upper_bound(ForwardIt first, ForwardIt last, const T& value); // Comp comp
```
=== Set algorithms
```cpp
#include <algorithm>
set_intersection(InputIt1 first1, InputIt1 last1, InputIt2 first2,
                 InputIt2 last2, OutputIt result);            // Comp comp
set_difference(InputIt1 first1, InputIt1 last1, InputIt2 first2,
               InputIt2 last2, OutputIt result);              // Comp comp
set_union(InputIt1 first1, InputIt1 last1,
          InputIt2 first2, InputIt2 last2, OutputIt result);  // Comp comp
set_symmetric_difference(InputIt1 first1, InputIt1 last1, InputIt2 first2,
                         InputIt2 last2, OutputIt result);    // Comp comp
includes(InputIt1 first1, InputIt1 last1,
         InputIt2 first2, InputIt2 last2);                    // Comp comp
```
=== Heap algorithms
```cpp
#include <algorithm>

sort_heap(RandomIt first, RandomIt last); 										// Comp comp
push_heap(RandomIt first, RandomIt last); 										// Comp comp
is_heap(RandomIt first, RandomIt last); 										  // Comp comp
pop_heap(RandomIt first, RandomIt last); 										  // Comp comp
is_heap_until(RandomIt first, RandomIt last); 								// Comp comp
make_heap(RandomIt first, RandomIt last); 										// Comp comp
```
=== Min-max algorithms
```cpp
#include <algorithm>

min(const T& a, const T& b);                                  // Comp comp
min(std::initializer_list<T> values);                         // Comp comp
min_element(ForwardIt first, ForwardIt last);                 // Comp comp
minmax_element(ForwardIt first, ForwardIt last);              // Comp comp
max(const T& a, const T& b);                                  // Comp comp
max(std::initializer_list<T> values);                         // Comp comp
minmax(const T& a, const T& b);                               // Comp comp
minmax(std::initializer_list<T> values);                      // Comp comp
max_element(ForwardIt first, ForwardIt last);                 // Comp comp
```

= Templates

== Function Templates

```
template <Template-Parameter-List>
FunctionDefinition
```

Templates provide compile-time polymorphism. They can be defined using the
```cpp template``` keyword and contain one or more template parameters in the
template parameter list, introduced with the ```cpp typename``` (or old-style
```cpp class```) keyword. Template parameters can be thought of like generics.

```cpp
//        Template parameter
//        vvvvvvvv
template <typename T>
auto min(T left, T right) -> T {
  return left < right ? left : right;
}
```

On template instantiation the compiler
- resolves the function template
- figures out the template argument(s)
- instantiates the template for the arguments (creates code with template parameters replaced)
- checks the types for correct usage

```cpp
auto main() -> int {
  int first{1}, second{2};
  auto const smaller = min(first, second);
}
// => template instance with template id min<int> generated by the compiler
auto min(int left, int right) -> int {
  return left < right ? left : right;
}
```

C++ Templates use "duck-typing". Instead of interface bounds or class
hierarchies, every type can be used as a template arg in C++ as long as it
supports the used operations. The actual type can also be used within a template,
e.g. create an instance directly.

=== Definition

A compiler needs to see the whole template definition to create an instance, so
templates are usually defined in a header file. Function template definitions
are implicitly ```cpp inline``` because linking problems would arise otherwise.
The definition in a source file is possible, but then it can only be used in
that translation unit.

Type checking happens twice:
- When the template is defined: Only basic checks are performed: syntax and
  resolution of names that are independent of the template parameters
- When the template is instantiated (used): The compiler checks whether the
  template arguments can be used as required by the template

=== Concepts

The requirements a type must fulfill to be useable as an argument for a specific template
parameter. In C++20 it is possible to explicitly specify concepts.

#exbox[
  ```cpp
  template<class InputIt1, class InputIt2, class T>
  auto inner_product(InputIt1 first1, InputIt1 last1, InputIt2 first2, T init) -> T {
      while (first1 != last1) {
           init = init + *first1 * *first2;
           ++first1;
           ++first2;
      }
      return init;
  }
  ```
  #table(
    columns: (1fr, 1fr, 1fr),
    ```cpp InputIt1/InputIt2```,
    ```cpp init + *first1 * *first2```,
    ```cpp T```,

    [```cpp *``` (Dereferenceable)],
    [```cpp *``` on ```cpp *first1``` and ```cpp *first2```],
    [Assignable from result of\ ```cpp init + *first1 * *first2```],

    [```cpp ++``` (Prefix increment)],
    [```cpp +``` on ```cpp T``` and result of above],
    [Copy/Move Constructible],

    [Only InputIt1:
      ```cpp !=``` with itself\
      Result convertible to ```cpp bool```
    ],
  )
]

=== Argument deduction

The compiler will try to figure out the function template's arguments from the
call. Pattern matching on the function parameter list is used for deducing the
correct argument.

#exbox(grid(
  columns: (3fr, 2fr),
  ```cpp
  template <typename T>
  auto min(T left, T right) -> T {
    // ...
  }
  min(1,2);
  ```,
  [
    - Argument 1 has type ```cpp int```
    - Argument 2 has type ```cpp int```
    - Parameter 1 is ```cpp T```
    - Parameter 2 is ```cpp T```
    - ```cpp T``` becomes ```cpp int```
  ],

  ```cpp
  template <typename T>
  T min(std::vector<T> const & values) {
   // ...
  }
  std::vector<double> values{1.0, 2.0};
  min(values);
  ```,
  [
    - Argument has type\ ```cpp std::vector<double>```
    - Parameter is\ ```cpp std::vector<T> const &```
    - ```cpp T``` becomes double
  ],
))

Ambiguities can arise in deduction.
The compiler then throws an error:
```cpp
template <typename T>
auto min(T left, T right) -> T {
  return left < right ? left : right;
}
```

#{
  let node = node.with(stroke: none)
  diagram(
    node((0, 1), width: 10em, align(left, ```cpp
    min(2, 1.0)
    ```)),
    edge((1, 0), "-|>"),
    edge((1, 2), "-|>"),
    node((1, 1), text(2em)[?]),
    node((1, 0), width: 35em, align(left, ```cpp
    auto min(int left, int right) -> int {
      return left < right ? left : right;
    }
    ```)),
    node((1, 2), width: 35em, align(left, ```cpp
    auto min(double left, double right) -> double {
      return left < right ? left : right;
    }
    ```)),
  )
}
The solution would be to specify the type explicitly ```cpp min<double>(2, 1.0)```
or pass boths arguments as the same type ```cpp min(2.0, 1.0)```.

=== Variadics

The pattern (example: ```cpp rest```) must contain at least one pack parameter.
An expansion is a coma-separated list of instances of the pattern.
For each argument in that pack an instance of the pattern is created.
In an instance of the pattern the parameter pack name is replaced by an argument
of the pack.

#exbox[```cpp
  template<typename First, typename...Types>
  auto printAll(First const & first, Types const &...rest) -> void {
    std::cout << first;
    if (sizeof...(Types))
      std::cout << ", ";
    printAll(rest...);
  }
  ```

  ```cpp ...``` in template parameter list for an arbitrary number of template parameters (Template Parameter Pack) \
  ```cpp ...``` in function parameter list for an arbitrary number of function arguments (Function Parameter Pack) \
  ```cpp ...``` after sizeof to access the number of elements in template parameter pack \
  ```cpp ...``` in the variadic template implementation after a pattern (Pack Expansion)
]

#exbox(
  title: [Pack expansion of ```cpp printAll(42, 6.9, std::string{"nice"});```],
  [
    ```cpp
    auto printAll(int const & first, double const & __rest0,
                  std::string const & __rest1) -> void {
      //...
      printAll(__rest0, __rest1); // rest...
    }
    // next
    auto printAll(int const & first, double const & __rest0) -> void {
      //...
      printAll(__rest0);          // rest...
    }
    // next
    auto printAll(int const & first) -> void {
      //...
    }
    ```
  ],
)

#link("https://en.cppreference.com/cpp/language/fold", "Folds") can be used as well:
#exbox[
  ```cpp
  template<typename... Ts>
  void printer(Ts&&... args) {
    (std::cout << ... << args) << '\n';
  }

  template <typename... Ts>
  void printArgs(Ts&&... inputs) {
    int i = 0;
    ([&] {
      std::cout << "input " << ++i << " = " << inputs << std::endl;
    }(), ...);
  }
  ```
]

=== Overloading

Multiple function templates with the same name can exist,
as long as they can be distinguished by their parameter list.
Function templates and "normal" functions with the same name can coexist.
#exbox(```cpp
template <typename T>
auto min(T left, T right) -> T {
  return left < right ? left : right;
}

template <typename T>
auto min(T *left, T *right) -> T * {
  return *left < *right ? left : right;
}

auto min(char const *left, char const *right) -> char const * {
  return std::string{left} < std::string{right} ? left : right;
}
```)

// === Lambdas, Operators, Member functions
//
// #todo[
//   W9 S29
//
//   ```cpp auto``` is basically just syntactic sugar for a template.
//   #exbox(```cpp
//   auto const printer = [&out](auto const & e) {
//     out << "Element: " << e;
//   };
//
//   struct __PrinterLambda {
//     template <typename T>
//     auto operator()(T const & e) const -> void {
//       __out << "Element: " << e;
//     }
//     std::ostream & __out;
//   };
//   ```)]

=== Defaults

Defaults to template parameters can be provided using an equal ```cpp =``` sign.
#exbox(```cpp
template <typename T, typename Compare = std::less<T>>
struct IndexableSet : std::set<T, Compare> {
  using std::set<T, Compare>::set;
}
```)

=== Gotchas

#exbox(title: "Literals and references", [```cpp
  template <typename T>
  auto min(T const & left, T const & right) -> T const & {
    return left < right ? left : right;
  }
  auto main() -> int {
    std::cout << min("C++", "Java");
    // error: no matching function for call to
    // 'min(const char [4], const char [5])'
    // solution:
    using namespace std::string_literals;
    std::cout << min("C++"s, "Java"s);
  }
  ```
  ```cpp
  template <typename T>
  auto min(T left, T right) -> T const & {
    return left < right ? left : right;
  }
  auto main() -> int {
    std::cout << min("Rust", "Java"); // compares pointers
  }
  ```
  ```cpp
  auto min(T *left, T *right) -> T const & {
    return left < right ? left : right;
  }
  auto main() -> int {
    std::cout << min("Rust", "Java"); // compares first char
  }
  ```])

#todo[W9 S30,31..]

#exbox(title: "Invalidation of temporaries", [
  Lifetime of temporaries ends at ```cpp ;```
  #code(
    ```cpp
    std::string const & smaller = min("a"s, "b"s);
    std::cout << "smaller is: " << smaller;
    ```,
    highlights: ((line: 2, start: 32, end: 38),),
  )
  ```cpp const &``` can extend the lifetime of a temporary,
  but only if it is a temporary value as a result of the outermost expression.
  The same problem happens in "normal" functions.
])

== Class Templates

```
template <TemplateParameters>
class TemplateName {/*...*/};
```

In addition to functions also class types can have template parameters
(compile-time polymorphism). Since C++17, similar to function templates, the
compiler might infer the template arguments.

Data members can depend on the template parameters.
Function members are function templates with the class' template parameters.

#exbox[
  #code(file: "Sack.hpp", ```cpp
  template <typename T>
  class Sack {
    using SackType = std::vector<T>;
    using size_type = typename SackType::size_type;
    SackType theSack{};
  public:
    auto size() const -> size_type { return theSack.size(); }
    auto putInto(T const & item) -> void { theSack.push_back(item); }
    auto empty() const -> bool;
  };
  ```)
  #code(file: "Sack.cpp", ```cpp
  template <typename T>
  auto Sack<T>::empty() -> bool {
    return theSack.empty();
  }
  ```)
]

Aliases can be templated as well:
```cpp
template <typename T>
using Alias = std::vector<T>;
```

=== Dependent names

```cpp SackType``` is a dependent name. Its actual type depends on a template parameter.
C++ can't tell from the declaration alone whether
```cpp SackType::size_type``` refers to a type or to a value. The keyword ```cpp typename```
tells the compiler: "Treat ```cpp SackType::size_type``` as a type."

```cpp
using size_type = typename SackType::size_type;
```
When the ```cpp typename```  keyword is required, you should extract the type
into a type alias.

Accessing a member of a template parameter is done via ```cpp ::```

```cpp
struct Argument {
  struct MemberType{};
  static auto StaticMemberFunction() -> void;
  static int StaticMemberVariable;
};

template <typename T>
void accessTsMembers() {
  typename T::MemberType m{};
  T::StaticMemberFunction();
  T::StaticMemberVariable;
}
```

=== Class template rules

- Define class templates completely in header files
- Implement member functions of class templates
  - Either in class template directly
  - Or as inline function templates in the same header file
- When using language elements depending directly or indirectly on a template
  parameter, you must specify ```cpp typename``` when it is naming a type
- ```cpp static``` member variables of a template class can be defined in header without
  violating ODR, even if included in several compilation units
  - Since C++17 they can even be declared inside the class template, this
    *requires* the ```cpp inline``` keyword. #todo[```cpp inline``` makes the
      variable be in the same memory location for each instantiation of
      ```cpp StaticMember<ConcreteType>```]
    ```cpp
    template <typename T>
    struct StaticMember {
      inline static int member{sizeof(T)};
    };
    ```

=== Inheriting

Always use ```cpp this->``` or the class ```cpp name::``` to refer to inherited
members in a template class. If the name could be a dependent name the compiler
will not look for it when compiling the template definition.

Checks might only be made for dependent names at template usage (=template
instantiation). That is sometimes the reason for lengthy error messages from
template usages.

==== Gotchas

This problem arises if a class inherits from a template.

```cpp
template <typename T>
struct Parent {
  auto foo() const -> int { return 42; }
  static int const bar{43};
};
auto foo() -> int { return 1; }
double const bar{3.14};

template <typename T>
struct Gotchas : Parent<T> {
  auto demo() const -> std::string {
    std::cout << bar;             // 3.14
    std::cout << this->bar;       // 43
    std::cout << Gotchas::bar;    // 43
    std::cout << foo();           // 1
    std::cout << this->foo();     // 42
    std::cout << Gotchas::foo();  // 42
  }
};
```

When the compiler resolves names that don't depend on ```cpp T``` it already tries to
resolve it, which e.g. resolves to global ```cpp bar```  because ```cpp Parent<T>```
isn't instantiated yet. Specializations of ```cpp Parent<T>``` might not have the
```cpp bar ``` member variable unless explicitly added.
(unqualified, independent)

Resolution gets deferred to template instantiation time if variable
(```cpp this->bar```) depends directly on template type param ```cpp T```
(qualified, dependent)

=== Specialization

Like function template overloads, we can provide "template specializations" for
class templates.
These can be partial still using a template parameter, but provide (some) arguments
or complete explicit specializations, providing all arguments with concrete
types. One must declare the non-specialized template first.
The most specialized version that fits is used.

A class-template specialization is a distinct class definition: it does not
automatically inherit the primary template's members. It only needs to provide
the same interface if your code or an API contract requires that interface.

#table(
  columns: 2,
  [Partial Specialization], [Explicit Specialization],
  ```cpp
  template <typename T>
  struct Sack<T *>;
  ```,
  ```cpp
  template <>
  struct Sack<char const *>;
  ```,
)

Keeping pointers in a sack would require all pointed to variables or objects (pointees) to outlive the
sack. This is often hard to achieve and someone must clean up the objects nevertheless.

We can now for example prevent the creation of all pointer specializations
except for string literals:
```cpp
template <typename T>
struct Sack<T *> {
  // static_assert(false); is another hack we could use for this purpose
  ~Sack() = delete;
};

template <>
class Sack<char const *> {
  using SackType = std::vector<std::string>;
  using size_type = SackType::size_type; // no typename needed
  // ...
  // no explicit ctor / dtor required
  // implementation of specialization can behave completely different
  void putInto(char const *item) {
    theSack.push_back(item);
  }
};
```

=== Extending

// Extending standard containers can be done by inheriting (no safe conversion to
// base class, no polymorphism) or by
// #todo[W10 S27]

As always, if you implement you own constructor, the default constructor gets
lost. To explicitly retain it, use
```cpp
Sack() = default;
```

==== Iterators

```cpp
std::vector values{3, 1, 4, 1, 5, 9, 2, 6};
Sack aSack{begin(values), end(values)};
```
Cannot be directly implemented through
```cpp
template <typename Iter>
Sack(Iter begin, Iter end) : theSack(begin, end) { }
```
Because there is no direct relation from ```cpp Iter``` to ```cpp T```
(constructor parameters to template parameter).
One has to use user provided deduction guides (also applies to initializer lists):
```cpp
template <typename I>
Sack(I begin, I end) -> Sack<typename std::iterator_traits<I>::value_type>;
```
Alternatively, you can to explicitly provide the ```cpp <T>``` type parameter.
```cpp
Sack<int> aSack{begin(values), end(values)};
```
Remember to use parentheses to avoid calling the ```cpp initializer_list```
constructor if you do have one implemented.
```cpp
Sack<int> aSack(begin(values), end(values));
```

==== Multiple default values <muldefv>

```cpp
Sack<unsigned> aSack(10, 3);
```
Can be explicitly implemented through
```cpp
Sack(size_type n, T const & value) : theSack(n, value) { }
```
(Or by adding the iterator constructor without deduction guides, which is a
hacky nasty hacky hack)

==== Initializer list

```cpp
Sack<char> charSack{'a', 'b', 'c'};
```
Can be implemented through
```cpp
#include <initializer_list>
// ...
Sack(std::initializer_list<T> values) : theSack(values) { }
```
Remember to use parentheses instead of curly braces.

==== Casting to ```cpp std::vector```

```cpp
Sack<unsigned> aSack{1, 2, 3};
auto values = static_cast<std::vector<unsigned>>(aSack);
```
Can be implemented through
```cpp
template <typename Elt>
explicit operator std::vector<Elt>() const {
  return std::vector<Elt>(begin(theSack), end(theSack));
}
```

==== Variable underlying container

```cpp
Sack<unsigned, std::set> aSack{1, 2, 3};
```

First of all, we have to make sure that all methods are generic enough to
be type-checked for different containers and not only ```cpp std::vector<T>```:
#exbox(grid(
  columns: (1fr, auto, .75fr),
  align: horizon,
  ```cpp
  auto getOut() -> T {
    throwIfEmpty();
    auto i = rand() % size();


    T retval{theSack.at(i)};
    theSack.erase(theSack.begin() + i);
    return retval;
  }
  ```,
  $->$,
  ```cpp
  auto getOut() -> T {
    throwIfEmpty();
    auto i = rand() % size();
    auto it = begin(theSack);
    advance(it, i);
    T retval{*it};
    theSack.erase(it);
    return retval;
  }
  ```,
))

Afterwards, we'll have to add the extra template (template) parameter:
```cpp
template<typename T, template<typename> typename Container = std::vector>
class Sack;
```
Which won't work, because Standard containers usually take more than just the
element type (e.g. an allocator). We can use variadic templates to overcome that
issue.
```cpp
template<typename T, template<typename...> typename Container=std::vector>
class Sack;
```

=== Deduction guides

```
TemplateName(ConstructorParameters) -> TemplateID;
```

Class template arguments can usually be determined by the compiler but as seen
in our iterator constructor example it is not always possible and requires
deduction guides:

```cpp
template <typename I>
Sack(I begin, I end) -> Sack<typename std::iterator_traits<I>::value_type>;
```

Here ```cpp std::iterator_traits<I>::value_type``` returns ```cpp value_type``` for
iterators and ```cpp T``` for pointers ```cpp T*```.

Now the default n values constructor has to be explicitly created as well,
because there is no ```cpp std::iterator_traits<size_type>``` and
the ```cpp Iter``` hack doesn't let ```cpp size_type``` fall through
anymore, as shown in @muldefv.

=== Non-Type template parameters

Templates can have non-type parameters.
They can be useful for specifying compile-time values, e.g. the size of a
standard array. ```cpp auto``` can also be used for flexible non-type template parameters.

#exbox(```cpp
template <typename T, std::size_t n>
auto average(std::array<T, n> const & values) {
  auto sumOfValues = accumulate(begin(values), end(values), 0);
  return sumOfValues / n;
}
```)

== Variable Templates

```
template <TemplateParameters>
Type TemplateName [= Initializer];
```

Since C++14 variable templates are a thing. They can be specialized and are
usually ```cpp constexpr```.

Purpose:
- Compile-time predicates and properties of types
- Usually applied in template meta programming
- Before C++14 it was necessary to create a class template with a static member
  variable. Now less code is required for the same effect

#exbox(```cpp
template<typename T>
constexpr T pi = T(3.1415926535897932385);

template<typename T>
constexpr bool is_integer = false;

template<>
constexpr bool is_integer<int> = true;
```)

= Dynamic Heap Memory Management

== Heap Memory Management

Always rely on library classes for managing memory (if possible).
/ Resource Acquisition Is Initialization (RAII) Idiom:
  - Allocation in the constructor
  - Deallocation in the destructor
  - Use RAII wrapper as value in local scope
  - Destructor will be called when the scoped is exited (```cpp }```,
    ```cpp return``` or exception)

C++ allows allocating objects on the heap directly:
```cpp
auto ptr = new int{};
std::cout << *ptr << '\n';
delete ptr;
```
However, if done manually you are responsible for deallocation and risk
undefined behavior, like Memory leaks, Dangling pointers or Double deletes.

== Smart pointers

```cpp
#include <memory>
```
With these smart pointers you don't have to call ```cpp delete ptr;``` yourself.
Still: Always prefer storing a value locally as value-type variable (stack-based
or member).

- ```cpp std::unique_ptr<T>``` obtained with factory function ```cpp std::make_unique<T>()```
- ```cpp std::shared_ptr<T>``` obtained with factory function ```cpp std::make_shared<T>()```

=== ```cpp std::unique_ptr<T>```

Used for unshared heap memory or for local stuff that must be on the heap
(rarely needed, e.g. for large instances and limited stack space).
Can be returned from a factory function.

Only a single owner exists. ```cpp std::unique_ptr<T>``` cannot be copied. You
have to return by value and explicitly transfer ownership from lvalue using
```cpp std::move```.

Not suited for class hierarchies, use ```cpp std::shared_ptr<Base>``` instead
(```cpp unique_ptr``` base classes need virtual destructor).

It can wrap to-be-freed pointers from C functions when interfacing "legacy" code.
Some C functions return pointers that must be deallocated with ```c free(ptr)```.
Using a ```cpp unique_ptr``` we can make sure that ```c free``` will be called
as soon as it needs to be destructed $=>$ no memory leak.

#exbox(title: ```c __cxa_demangle()```)[```cpp
auto demangle(std::string const & name) -> std::string {
  auto cleanup = [] (char * ptr){ free(ptr); };
  std::unique_ptr<char, decltype(cleanup)> toBeFreed {
    __cxxabiv1::__cxa_demangle(name.c_str(), 0, 0, 0), cleanup
  };
  std::string result(toBeFreed.get());
  return result;
}
```]

A ```cpp std::unique_ptr``` storing the address of the deleter function/lambda
has an extra pointer and thus is twice the size. Better provide a deleter type
as template argument, which implies no space overhead.
```cpp
struct free_deleter {
  template<typename T>
  auto operator()(T * p) const -> void {
    free(const_cast<std::remove_const_t<T> *>(p));
  }
};
template<typename T>
using unique_C_ptr = std::unique_ptr<T, free_deleter>;
auto plain_demangle(char const * name) -> std::string {
  unique_C_ptr<char> toBeFreed{__cxxabiv1::__cxa_demangle(name, 0, 0, 0)};
  std::string result(toBeFreed.get());
  return result;
}
```

==== Guidelines

/ As member variable: To keep a polymorphic reference instantiated by the class
  or passed in as ```cpp std::unique_ptr``` and transferring ownership
/ As local variable: To implement RAII. Can provide custom deleter function as
  second template argument to type that is called on destruction

```cpp
std::unique_ptr<T> const p{new T{}}; // local
```
- Cannot transfer ownership
- Cannot leak!
- But better use ```cpp std::make_unique<T>```!

=== ```cpp std::shared_ptr<T>```

```cpp std::shared_ptr``` works more like Java's references:
It can be copied and passed around and
the last one ceasing to exist deletes the object.

```cpp std::make_shared<T>``` allows all ```cpp T```'s public constructor's
parameters to be used.

Use it if you really need heap-allocated objects, because you create your own
object networks or if you need to support run-time polymorphic container
contents or class members that cannot be passed as reference, e.g., because of
lifetime issues.
But first check if alternatives are viable:
- (```cpp const```) references as parameter types or class members (to surviving objects!)
- Plain member objects or containers with plain class instances

Be aware that copying or destroying ```cpp std::shared_ptr``` is slow due to the
atomic counter.

#exbox[```cpp
  struct A {
    A(int a, std::string b, char c);
  };
  auto createA() -> std::shared_ptr<A> {
    return std::make_shared<A>(5, "hi", 'a');
  }
  auto main() -> int {
    auto anA = createA();
    auto sameA = anA;                          // 2nd pointer to same obj
    A copyA{*sameA};                           // copy ctor
    auto another = std::make_shared<A>(copyA); // copy ctor on heap
  }
  ```
  #align(center, diagram(
    node((0, .5), [```cpp anA```]),
    edge((1, 1), "-|>"),
    node((0, 1.5), [```cpp sameA```]),
    edge("-|>"),
    node((1, 1), table[A][ref: 2][```cpp 5, "hi", 'a'```]),
    node((3, 1), table[copyA: A][```cpp 5, "hi", 'a'```]),
    node((4, 1), [```cpp another```]),
    edge("-|>"),
    node((5, 1), table[A][ref: 1][```cpp 5, "hi", 'a'```]),
  ))
]

==== Freeing

Last ```cpp std::shared_ptr``` handle destroyed/reset will delete the allocated
object.

#exbox(grid(
  columns: (2.5fr, 3fr),
  ```cpp
  struct Light { };
  auto main() -> int {
    auto light =
      std::make_shared<Light>();
    auto same = light;
    auto last = same;
    light.reset();
    same.reset();
    last.reset();
  }
  ```,
  {
    let node = node.with(width: 5em)
    diagram(
      spacing: (1em, 0pt),
      node((0, 0.25), ```cpp light```),
      edge((1, 1), "-|>"),
      node((0, 1), ```cpp same```),
      edge((1, 1), "-|>"),
      node((0, 1.75), ```cpp last```),
      edge((1, 1), "-|>"),
      node((1, 1), table[Light][ref: 3]),
      node((0, 3), stroke: none, height: 1em),
      node((0, 4.25), ```cpp light```),
      node((0, 5), ```cpp same```),
      node((0, 5.75), ```cpp last```),
      edge((1, 5), "-|>"),
      node((1, 5), table[Light][ref: 1]),

      node((2, 0.25), ```cpp light```),
      node((2, 1), ```cpp same```),
      edge((3, 1), "-|>"),
      node((2, 1.75), ```cpp last```),
      edge((3, 1), "-|>"),
      node((3, 1), table[Light][ref: 2]),
      node((2, 3), stroke: none, height: 1em),
      node((2, 4.25), ```cpp light```),
      node((2, 5), ```cpp same```),
      node((2, 5.75), ```cpp last```),
      node((3, 5), fill: colors.comment, strike(
        stroke: colors.red,
        table[Light][ref: 0],
      )),
    )
  },
  grid.cell(colspan: 2)[#tr[*Note:*] normally, the objects would be destroyed in
    reverse order if going out of scope (```cpp last, same, light ```)],
))

If instances of a class hierarchy are always represented by a ```cpp std::shared_ptr<base>``` but created
through ```cpp std::make_shared<concrete>()``` the destructor no longer needs to
be virtual. ```cpp std::shared_ptr``` memorizes concrete destructor for deletion
on construction time in
```cpp std::make_shared<concrete>```.

#grid(
  columns: 3,
  [
    ```cpp std::shared_ptr``` can lead to object cycles no longer cleared, because
    of circular dependency. ```cpp std::weak_ptr``` breaks such cycles.
  ],
  ```cpp
  struct Node {
    std::shared_ptr<Node> n;
  };
  ```,

  diagram(
    node((0, 0), table[Node][ref: 1]),
    edge("-|>", shift: 1),
    edge("<|-", shift: -1),
    node((1, 0), table[Node][ref: 1]),
  ),
)

=== ```cpp std::weak_ptr<T>```

Cyclic direct members aren't possible: The struct would be recursive and thus
infinite. Shared pointers provide the needed indirection, but lead to problems
described above. Weak pointers are a way to break the shared pointer cycles.

```cpp std::weak_ptr``` does not allow direct access to the object.
With ```cpp lock()``` a ```cpp std::shared_ptr``` to the object can be acquired.

#exbox(grid(
  columns: 2,
  ```cpp
    struct Person {
      std::shared_ptr<Person> child;
      std::weak_ptr<Person> parent;
    };

    auto main() -> int {
      auto daddy = std::make_shared<Person>();
      auto uwu = std::make_shared<Person>();
      daddy->child = uwu;
      uwu->parent = daddy;
      // ...
      daddy.reset();
    }
  ```,
  diagram(
    spacing: 2em,
    node((0, 0), ```cpp daddy```, width: 4em),
    edge((1, 0), "-|>"),
    node((0, 1), ```cpp uwu```, width: 4em),
    edge((1, 1), "-|>"),
    node((1, 0), table[Person][ref: 1], width: 6em),
    edge("-|>", shift: .5),
    edge("<|--", shift: -.5),
    node((1, 1), table[Person][ref: 2], width: 6em),

    node((0, 2), ```cpp daddy```, width: 4em),
    node((0, 3), ```cpp uwu```, width: 4em),
    edge((1, 3), "-|>"),
    node(
      (1, 2),
      fill: colors.comment,
      strike(stroke: colors.red, table[Person][ref: 0]),
      width: 6em,
    ),
    edge("-|>", shift: .5),
    edge("<|--", shift: -.5),
    node((1, 3), table[Person][ref: 1], width: 6em),
  ),
))

A ```cpp std::weak_ptr``` does not know whether the pointee is still alive.
```cpp std::weak_ptr::lock()``` returns a ```cpp std::shared_ptr``` that either
points to the alive pointee or is empty.

#exbox(grid(
  columns: 2,
  ```cpp
  struct Person {
    std::shared_ptr<Person> child;
    std::weak_ptr<Person> parent;
    void acquireMoney() const {
      auto locked = parent.lock();
      if (locked)
        begForMoney(*locked);
      else
        goToTheBank();
    }
  };
  ```,
  {
    let node = node.with(width: 5.5em, height: 4.5em)
    diagram(
      node((0, 1), table[Person][ref: ?]),
      edge("<|--"),
      node((0, 2), table[Person][ref: 2]),

      node(
        (1, 1.5),
        width: 8em,
        ```cpp parent.lock() ```,
        shape: (..) => cntopo.arrow(
          (0, 0),
          (3.5, 2),
          fill: colors-l.darkblue.lighten(90%),
          stroke: colors.fg + 1pt,
          dir: ltr,
          ratio-width: 1 / 2,
        ),
      ),

      node((2, 0), table[Person][ref: ?+1]),
      edge("<|--"),
      node((2, 1), [locked]),
      edge((1, 1.5), (3, 1.5), "--"),
      node((2, 2), table[\<empty\>][locked]),
      node(
        (1, .8),
        height: 2em,
        box(width: 10em)[parent is acquired],
        stroke: none,
      ),
      node(
        (1, 2.2),
        height: 2em,
        box(width: 10em)[parent is gone],
        stroke: none,
      ),
    )
  },
))

Publicly deriving from ```cpp std::enable_shared_from_this<T>``` provides the member functions
```cpp weak_from_this()``` and ```cpp shared_from_this()```.
It internally stores a ```cpp std::weak_ptr``` to the ```cpp this``` object.
Now one can create a shared or weak pointer from the ```cpp this``` reference
and not copying the object if done with ```cpp make_shared<T>(this)```.

#code(
  ```cpp
  struct Person : std::enable_shared_from_this<Person> {
    std::shared_ptr<Person> child;
    std::weak_ptr<Person> parent;
    auto spawn() -> std::shared_ptr<Person> {
      child = std::make_shared<Person>();
      child->parent = make_shared<Person>(this);
      child->parent = weak_from_this();
      return child;
    }
  };
  ```,
  highlights: (
    (line: 7, start: 5, end: 99, fill: colors-l.green),
    (line: 6, start: 5, end: 99),
  ),
)

/ Curiously Recurring Template Pattern (CRTP): When a class derives from a class
  template instantiated with itself

= Dynamic Polymorphism

== Reasons for using inheritance

Mix-in of functionality from empty base class
- Often with own class as template argument (CRTP) e.g., ```cpp boost::equality_comparable<T>```
- No inherited data members, only added functionality
```cpp
struct Date : boost::equality_comparable<Date> { /* ... */ };
```
Adapting concrete classes
- No additional own data members
- Convenient for inheriting member functions and constructors
```cpp
template<typename T, typename Compare>
struct IndexableSet : std::set<T, Compare> { /* ... */ };
```

== Dynamic polymorphism

So that code can use one common interface while the actual behavior comes from
whichever derived-class object it's given.
In C++, inheritance provides the shared interface, and virtual functions enable
dynamic binding / dynamic dispatch. At runtime, C++ chooses the function
implementation based on the object's actual type and not just the type of
the pointer or reference used to access it.

Implementing a design pattern with dynamic dispatch provides you with the ability to:
- Exchange functionality at run-time
- Provide common interface for a variety of dynamically changing or different implementations
- Implement patterns e.g., Strategy, Template Method, Composite, Decorator


With interface inheritance, base class must be public.
Private inheritance is possible, but only useful for mix-in classes that provide
friend function.

Private inheritance can be used for some mix-in base classes that only add
friend functions, like boost/operators.hpp helper classes.
Most often, private base classes (with members) are wrong design!

Reminder: Sequence is important! @class-init-sequence
#todo[W12 S13 test]

C++' default mechanisms support value classes with copying/moving and
deterministic lifetimes. Operator and function overloading and templates allow
polymorphic behavior at compile time: This is often more efficient and avoids
indirection at run-time.

Dynamic polymorphism needs object references or (smart) pointers to work, which
brings some syntax overhead. It also means that the base interface must be a good
abstraction. Copying carries the danger of slicing (an object is only copied partially).

If run-time flexibility is not required, templates can implement many patterns with
compiletime flexibility as well.

=== ```cpp virtual``` Member functions

If a function is reimplemented in a derived class, it shadows its counterpart in
the base class. However, if accessed through a declared base object, the
shadowing function is ignored.

The ```cpp virtual``` keyword in the derived class isn't necessary, it's only
required in the base class. The ```cpp final``` specifier exists as well, which
ensures that the function is ```cpp virtual``` and specifies that it may not be
overridden by derived classes.

#exbox(grid(
  columns: 2,
  grid.cell(colspan: 2, ```cpp
  auto greet(Base const & base) -> void {
    base.sayHello();
  }
  auto main() -> int {
    Derived derived{};
    greet(derived);
  }
  ```),
  ```cpp
  struct Base {
    auto sayHello() const -> void {
      std::cout << "Hi, I'm Base\n";
    }
  };
  struct Derived : Base {
    auto sayHello() const -> void {
      std::cout << "Hi, I'm Derived\n";
    }
  };
  ```,
  ```
  Hi, I'm Base
  ```,
  ```cpp
  struct Base {
    virtual auto sayHello() const -> void {
      std::cout << "Hi, I'm Base\n";
    }
  };
  struct Derived : Base {
    virtual auto sayHello() const -> void {
      std::cout << "Hi, I'm Derived\n";
    }
  };
  ```,
  ```
  Hi, I'm Derived
  ```,
  ```cpp
  struct Base {
    virtual auto sayHello() const -> void {
      std::cout << "Hi, I'm Base\n";
    }
  };
  struct Derived : Base {
    auto sayHello() const -> void override {
      std::cout << "Hi, I'm Derived\n";
    }
  };
  ```,
  ```
  Hi, I'm Derived
  ```,
))

Dynamic polymorphism requires base classes with ```cpp virtual``` member
functions which are bound dynamically.
```cpp virtual``` is inherited and can be omitted in the derived class.

It is possible to mark an overriding function with ```cpp override```
Similar to the Java annotation ```java @Override``` the compiler will produce
an error if the annotated function does not override a member function in a base
class.

To override a ```cpp virtual``` function in the base class the signature must be the same.
Constness of the member function belongs to the signature.

Calling a ```cpp virtual``` member function can be done in multiple ways:
```cpp
struct Base {           virtual auto sayHello() const -> void; };
struct Derived : Base {         auto sayHello() const -> void; };
```
#table(
  columns: (1fr, 1fr),
  [Value Object], [Reference],
  [Class type determines function, regardless of virtual],
  [Virtual member of derived class called through base class reference],

  ```cpp
  auto f(Base base) -> void {
    // always calls Base::sayHello
    base.sayHello();
  }
  ```,
  ```cpp
  auto f(Base const & base) -> void {
    // calls sayHello of actual type
    base.sayHello();
  }
  ```,
)
#table(
  columns: (1fr, 1fr),
  [Smart pointer], [Dumb pointer],
  [Virtual member of derived class called through smart pointer to base class],
  [Virtual member of derived class called through base class pointer],

  ```cpp
  auto f(std::unique_ptr<Base> base)
                           -> void {
    // calls sayHello of actual type
    base->sayHello();
  }
  ```,
  ```cpp
  auto f(Base const * base) -> void {
    // calls sayHello of actual type
    base->sayHello();
  }
  ```,
)

```cpp virtual``` from base class "propagates" up even if derived class
functions in between aren't marked ```cpp virtual```. Of course, if there's an
```cpp override```, then the derived class' function is called.

From the example below:
#align(center, diagram(
  spacing: (3em, 1em),
  node((1, 0), inset: 0pt, table[hummingbird\ : Hummingbird][#box(
    stroke: colors.fg,
    table[Bird][#box(stroke: colors.fg, table[Animal])],
  )]),
  node((2, 0), inset: 0pt, table[bird : Bird][#box(
    stroke: colors.fg,
    table[Animal],
  )]),
  node((0, 0), ```cpp animal```),
  edge(<b>, "-|>"),
  node((.85, .5), " ", name: <b>, stroke: none),
))

#exbox(title: "fuckery", ```cpp
struct Animal {
  auto makeSound() -> void {cout << "---\n";}
  virtual auto move() -> void {cout << "---\n";}
  Animal() {cout << "animal born\n";}
  ~Animal() {cout << "animal died\n";}
};
struct Bird : Animal {
  virtual auto makeSound() -> void {cout << "chirp\n";}
  auto move() -> void {cout << "fly\n";}
  Bird() {cout << "bird hatched\n";}
  ~Bird() {cout << "bird crashed\n";}
};
struct Hummingbird : Bird {
  auto makeSound() -> void {cout << "peep\n";}
  virtual auto move() -> void {cout << "hum\n";}
  Hummingbird() {cout << "hummingbird hatched\n";}
  ~Hummingbird() {cout << "hummingbird died\n";}
};

auto main() -> int {
  cout << "(a)--------------\n"; // (a)--------------
  Hummingbird hummingbird;       // animal born
                                 // bird hatched
                                 // hummingbird hatched
  Bird bird = hummingbird;
  Animal & animal = hummingbird;
  cout << "(b)--------------\n"; // (b)--------------
  hummingbird.makeSound();       // peep
  bird.makeSound();              // chirp
  animal.makeSound();            // ---
  cout << "(c)--------------\n"; // (c)--------------
  hummingbird.move();            // hum
  bird.move();                   // fly
  animal.move();                 // hum
  cout << "(d)--------------\n"; // (d)--------------
  /* bird */                     // bird crashed
                                 // animal died
  /* hummingbird */              // hummingbird died
                                 // bird crashed
                                 // animal died
}
```)

== Abstract base classes

There are no interfaces in C++ but a pure virtual member function makes a class
abstract. To mark a virtual member function as pure virtual it has to be zero
assigned after its signature. No implementation needs to be provided for that
function. Abstract classes cannot be instantiated.
```cpp
struct AbstractBase {
  virtual void doitnow() = 0;
};
```

== Destructors

Classes with virtual members require a virtual Destructor.
Otherwise when allocated on the heap with ```cpp std::make_unique<Derived>```
and assigned to a  ```cpp std::unique_ptr<Base>``` only the destructor of
```cpp Base``` is called.

#exbox(breakable: true)[
  Non-virtual Destructor:
  ```cpp
  struct Fuel {
    virtual auto burn() -> void = 0;
    ~Fuel() { std::cout << "put into trash\n"; }
  };
  struct Plutonium : Fuel {
    auto burn() -> void { std::cout << "split core\n"; }
    ~Plutonium() { std::cout << "store many years\n"; }
  };
  ```
  Unique pointer (non-virtual destructor):
  ```cpp
  auto main() -> int {
    std::unique_ptr<Fuel> surprise = std::make_unique<Plutonium>();
    // Output: put into trash
  }
  ```
  Shared pointer:
  ```cpp
  auto main() -> int {
    std::shared_ptr<Fuel> surprise = std::make_shared<Plutonium>();
    // Output: store many years
    //         put into trash
  }
  ```
  Virtual Destructor:
  ```cpp
  struct Fuel {
    virtual ~Fuel() { std::cout << "put into trash\n"; }
    // ...
  };
  ```
  Unique pointer (virtual destructor):
  ```cpp
  auto main() -> int {
    std::unique_ptr<Fuel> surprise = std::make_unique<Plutonium>();
    // Output: store many years
    //         put into trash
  }
  ```
]

== Why inheritance can be bad

Inheritance introduces a very strong coupling between subclasses
and their base class, meaning you can hardly change the base class.

The API of base class must fit for all subclasses, which is very hard to get
right.

Besides exceptions, only one standard library part (the oldest)
uses inheritance with dynamic polymorphism: iostreams.

=== Problem with Inheritance and Pass-by-Value

Assigning or passing by value a derived class value to a base class variable/parameter incurs
object slicing $=>$ only base class member variables are transferred.

```cpp
struct Base {
  int member{};
  explicit Base(int initial) : member{initial} { }
  virtual ~Base() = default;
  virtual auto modify() -> void { member++; }
  auto print(std::ostream & out) -> void const;
};
struct Derived : Base {
  using Base::Base;
  auto modify() -> void { member += 2; }
};
auto modifyAndPrint(Base base) -> void {
  base.modify();
  base.print(std::cout);
}
auto main() -> int {
  Derived derived{25};
  modifyAndPrint(derived); // 26
}
```

=== Problems with Member Hiding

Member functions in derived classes hide base class member with the same name, even if different
parameters are used. This can be problematic, esp. with const/non-const.

Example: ```cpp Derived::modify(int)``` hides ```cpp Base::modify()```

#code(
  ```cpp
  struct Base {
    // ...
    virtual void modify();
  };
  struct Derived : Base {
    using Base::Base;
    void modify(int value) { member += value; }
  };
  auto main() -> int {
    Derived derived{25};
    derived.modify();
  }
  ```,
  highlights: (
    (line: 11, start: 3, end: 40),
  ),
)

By "using" the base class' member the hidden name(s) become visible
```cpp using Base::modify;```. This enables a call to ```cpp derived.modify()```.
```cpp
struct Derived : Base {
  // ...
  using Base::modify;
};
```

=== Assignment through references

Assignment cannot be implemented properly for virtual inheritance structures.
Let's say we have this inheritance structure:

```cpp
struct Book { /* ... */ };
struct EBook : Book { /* ... */ };
```

The assignment to the reference of the base class #tr[overwrites *only* the
  Base part of the derived object].

#grid(
  columns: (1fr, auto),
  ```cpp
  EBook a{395};
  EBook b{430};
  b.openPage(400);




  Book & some = b;
  some = a;
  // now book b has a pageNr
  // that exceeds its content



  ```,
  diagram(
    node(
      (0, 0),
      table[a: EBook][```cpp pageNr = 395```][#box(
        stroke: colors.fg,
        table[Book][```cpp content = 395```],
      )],
    ),
    node(
      (1, 0),
      table[b: EBook][```cpp pageNr = 400```][#box(
        stroke: colors.fg,
        table[Book][```cpp content = 430```],
      )],
    ),
    node((2, 0), [```cpp some```]),
    edge(<b>, "-|>"),
    node((1.45, .25), name: <b>, " ", stroke: none),

    node(
      (0, 1),
      table[a: EBook][```cpp pageNr = 395```][#box(
        stroke: colors.fg,
        table[Book][```cpp content = 395```],
      )],
    ),
    node(
      (1, 1),
      table[b: EBook][```cpp pageNr = 400```][#box(
        stroke: colors.fg,
        table[Book][```cpp content = 395```],
      )],
    ),
    node((2, 1), [```cpp some```]),
    edge(<a>, "-|>"),
    node((1.45, 1.25), name: <a>, " ", stroke: none),
  ),
)

=== Preventing object slicing

You can declare the copy-operations as deleted to prevent object slicing
entirely.

```cpp
struct Book {
  //...
  auto operator=(Book const & other) -> Book & = delete;
  Book(Book const & other) = delete;
};
struct EBook : Book {
  //...
  EBook(EBook const & other) : Book{content}, pageNr{other.pageNr} { }
  auto operator=(EBook const & other) -> EBook & {
    content = other.content;
    pageNr = other.pageNr;
    return *this;
  }
};
```
Which would disallow the following:
#code(
  ```cpp
  void readBook(Book book);
  auto main() -> int {
    EBook designPatterns{"..."};
    readBook(designPatterns);
    EBook refactoring{"..."};
    Book & some = designPatterns;
    some = refactoring;
    EBook copy = designPatterns;
    copy = refactoring;
  }
  ```,
  highlights: (
    (line: 1, start: 0, end: 99),
    (line: 4, start: 3, end: 99),
    (line: 7, start: 3, end: 99),
  ),
)

== Guidelines

- You should only apply inheritance and virtual member functions if you know what you do
- Do not create classes with virtual members by default
- If you design base classes with polymorphic behavior, understand the common abstraction that they represent
  - Do not provide too many members or too few
  - Extract from existing class(es) the base after you see the commonality arise
- Follow the Liskov Substitution Principle
  - Base class states must be valid for subclasses
  - Do not break invariants of the base class
  - Invariant signature: Member functions in subclasses must accept the same argument types as the base class (C++)
  - Covariant return type: Return values must be inside the base class member function's range
  - Don't change semantics unexpectedly

= Initialization and Aggregates

== Initialization

=== Default initialization

```cpp
int default_initialized;
```

#todo[examples]

- Static variables are
  - zero initialized first
  - then their type's default constructor is called
- If the type cannot be default constructed, the program is ill-formed!
- Non static integral and floating point variables are uninitialized
- Objects of class types are constructed using their default constructor
- Member variables not in a ctor-init-list follow the same default
  initialization rules
- Arrays initialize all their elements accordingly
- Reading an uninitialized value incurs undefined behavior
- Does not work for references, as they must refer to a valid value
- Does not necessarily work with ```cpp const```, for the same reason

=== Value initialization

```cpp
int value_initialized{};
```

Initialization performed with empty ( ) or { },
whereas { } is preferrable, since it works in more cases.
Invokes the default constructor for class types.

=== Direct initialization

```cpp
int directly_initialized{42};
```
Similar to Value Initialization, uses non-empty ( ) or { }.
For a class type, { } use the separate rules of list-initialization.
"Most vexing parse" lurks with ( ), { } is preferrable.

```cpp
word vexing(std::string());
```
C++ parses this as a function declaration, not an object declaration:
```cpp vexing``` is a function returning word and taking an unnamed function
pointer parameter which returns ```cpp std::string```.
Braces avoid that parse:

```cpp
word vexing{std::string{}};
```

=== Copy initialization

```cpp
int copy_initialized = 42;
```
Initialization using ```cpp =```

- If the object has class type and the right-hand side has the same type
  - If the right-hand side is a temporary, the object is constructed “in-place”
  - Otherwise, the copy constructor is invoked
- Otherwise, a suitable conversion sequence is searched for

Copy initialization also applies to return statements and throw/catch.

=== List initialization

Uses non-empty { }
/ Direct List Initialization: ```cpp std::string direct{"CPl"}; ```
/ Copy List Initialization: ```cpp std::string copy = {"CPl"}; ```

Constructors are selected in two phases
- If there is a suitable constructor taking ```cpp std::initializer_list```, it is selected
- Otherwise, a suitable constructor is searched

Since the ```cpp std::initializer_list``` constructor is preferred, you might
run into trouble:
```cpp
std::vector<int> data{10, 42}; // [10, 42]
// and not [42, 42, 42, 42, 42, 42, 42, 42, 42, 42]
```

=== Aggregate initialization

Special case of List Initialization:
If the type is an aggregate, the members and base classes are initialized from
the initializers in the list.
If more elements than members (or bases) are given the program is ill-formed.
Can also provide less initializers than there are bases and members:
- If the "uninitialized" members have a member initializer, it is used
- Otherwise, they are initialized from empty lists

```cpp
person rudolf1{"Rudolf"};         // age will be set to 42
person rudolf2{"Rudolf", 21};     // age will be set to 21
person rudolf3{"Rudolf", 21, ""}; // error
```

== Aggregate types

Simple class types
- Can have other types as public base classes
- Can have member variables and functions
- *Must not* have virtual member functions
- *Must not* have user-declared or inherited constructors
- *Must not* have protected or private direct non-static data members
Mostly used for "simple" types
- No invariant that must be established
- Example: DTOs
Arrays are also Aggregates

#exbox(title: [Aggregate type], code(```cpp
struct person {
  std::string name;
  int age{42};
  auto operator<(person const & other) const -> bool {
    return age < other.age;
  }
  auto write(std::ostream & out) const -> void {
    out << name << ": " << age << '\n’;
  }
};
```))
#exbox(title: [Not an aggregate type], code(
  ```cpp
  struct db_entry {};
  struct person : private db_entry {
    std::string name;
    int age{42};
    person() = default;
    auto operator<(person const & other) const -> bool {
      return age < other.age;
    }
    virtual auto write(std::ostream & out) const -> void {
      out << name << ": " << age << '\n’;
    }
  };
  ```,
  highlights: (
    (line: 2, start: 17, end: 23),
    (line: 5, start: 3, end: 23),
    (line: 9, start: 3, end: 9),
  ),
))

#pagebreak()
#bibliography("./cit.bib")
