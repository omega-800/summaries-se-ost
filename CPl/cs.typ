#import "../lib.typ": *
#import "./info.typ": info

#show: cheatsheet.with(..info, fsize: 5pt)

#let errwave = wave(stroke: colors.red + .5pt)
#let nr = box.with(fill: colors.comment, radius: 1em, inset: (x: .25em))
#let (
  bnode,
  ibnode,
) = bn-abbrevs
// #let bnode = bnode.with(width: 3em, height: 3em)
// #let ibnode = ibnode.with(
//   width: 3em,
//   height: 3em,
// stroke: (
//   paint: colors.fg,
//   dash: "dashed",
// )
// )
#let edge = edge.with(stroke: .6pt)
#let node = node.with(stroke: .6pt)
#let bnode = bnode.with(stroke: .6pt)
#let enode = bnode.with(stroke: none, height: 3em)

// #let todo = it => []
// #let comment = it => []

= Misc

/ One Definition Rule: There can only be one definition of the same fn
/ `#include` guards: Ensure that header is only included once
  ```cpp
  #ifndef GUARD_HPP_
  #define GUARD_HPP_
  // ...
  #endif /* GUARD_HPP_ */
  ```
/ Alias Declarations: Abbreviating type names
  `using <alias> = <type>;`

== Compilation (3 Phases)

/ Preprocessor: Textual replacement of preprocessor directives (```cpp #include```)
/ Compiler: Translates C++ code to machine code (source file to object
  file)
/ Linker: Combination of object files and libs into libs and
  executables

== Types

- Integer to boolean conversion `0 -> false`, else `-> true`
- Automatic type conversion if values of different types are combined in an
  expression, *unless in braced initialization*
- Legal double values that are not numbers:
  `NaN, +Inf, -Inf`.

= Streams

#let gcfalse = grid.cell(fill: colors-l.red, `false`)
#let gctrue = grid.cell(fill: colors-l.green, `true`)
#{
  align(center, block(breakable: false, grid(
    stroke: colors.fg + .5pt,
    columns: 9,
    gutter: 0pt,
    inset: .25em,
    align: left,
    grid.cell(colspan: 3, `ios_base::iostate flags`),

    grid.cell(colspan: 6, `basic_ios accessors`),
    ```cpp eofbit```,
    ```cpp failbit```,
    ```cpp badbit```,
    ```cpp good()```,
    ```cpp fail()```,
    ```cpp bad()```,
    ```cpp eof()```,
    ```cpp op bool```,

    ```cpp op !```,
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
  )))
}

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

- Input on stream `is` must be checked for ```cpp is.fail()``` and
  ```cpp is.bad()```
- If failed, ```cpp is.clear()``` and consume invalid input
  chars before continuing

/ `std::string`: Reading can't go wrong, unless stream is already
  ```cpp !good()```.
  The content of the ```cpp std::string``` is replaced, may be empty
/ `int`: No error recovery, 1 wrong input puts stream in fail,
  chars remain in `is`

= Functions

== Overloading

- Overloading possible if param number or types differ
- Functions cannot be overloaded just by their return type
- Ambiguities if param type is only different in ref/value
- Ambiguities if param is only different in type
  e.g. ```cpp long``` in ```cpp int``` vs. ```cpp double```
- Resolution of overloads happens at compile-time (Ad hoc polymorphism) $=>$
  internal name of fn also contains param types as
  significant info

== Default Arguments

```cpp
auto incr(int & var, unsigned delta = 1) -> void;
```

A function declaration can provide default arguments for its params from the
right. Definition doesn't need to/shouldn't repeat:
```cpp
auto incr(int & var, unsigned delta) -> void { var += delta; }
```
If $n$ default args are provided, it's as if $n+1$ versions of
the fn were declared

== Functions as Parameters

```cpp
auto applyAndPrint(double x, auto f(double) -> double) -> void {
  std::cout << "f(" << x << ") = " << f(x) << '\n';
}
```
#grid(
  columns: 2,
  [
    Drawback: A function param declared in this way does not accept a lambda
    with a capture. Use ```cpp std::function```.

    ```cpp
    #include <functional>
    std::function<auto(double) -> int>
    std::function<int(double)>
    ```
  ],
  ```cpp
  auto f(double) -> int
  int f(double)
  auto (&ref)(double) -> int
  int (&ref)(double)
  ```,
)

=== Lambdas

Capture names vars taken from the surrounding scope, or define new ones (=
copy, \& reference, rename possible, type deduced).
Captured local copies are immutable, unless lambda is declared mutable and lives
as long as the lambda lives.
```cpp
int x = 5;
auto l = [x]() mutable { std::cout << ++x; };
```
Capturing a local var by reference requires the referenced var to live
at least as long as the lambda.
Capturing all (referenced) local vars by value:
```cpp
int x = 5;
auto l = [=]() mutable { std::cout << ++x; };
```
Capturing all (referenced) local vars by reference:
```cpp
int x = 5;
auto const l = [&]() { std::cout << ++x; };
```
Referenced vars allow modification, unless it is originally declared
```cpp const```.

Capturing ```cpp this``` pointer allows accessing/modifying members of the
class
```cpp
struct S {
  auto foo() -> void { auto square = [this] { member *= 2; }; }
private:
  int member{};
};
```
Specifying new local var has type ```cpp auto```, modifiable if lambda is mutable
```cpp
auto squares = [x = 1]() mutable { std::cout << (x *= 2); };
```

Within a single expression, such as a function call, sequence of evaluation is
undefined. (except for the  comma operator `,`)

== Failing

A function can fail if the _precondition_ is violated (e.g. negative index,
divisor is zero, ...) or if the _postcondition_ could not be satisfied (e.g.
resources not available, cannot open file, ...).
A function without preconditions has a so-called _wide contract_ as opposed to
_narrow contract_.

=== Exceptions

```cpp throw value;```
Any (copyable) type can be thrown. Exception
thrown while exception is propagated results in program abort.
Catching using a ```cpp try``` ```cpp catch``` block, first match wins. Throw
by value, catch by const reference avoids unnecessary copying and allows dynamic
polymorphism for class types.
Caught exceptions can be rethrown with ```cpp throw;```

```cpp
try { throwingCall(); } catch (type const & e) { /* ... */ }
catch (type2 const & e) { /* ... */ } catch (...) { /* ... */ }
```

```cpp #include <stdexcept>``` The stdlib has some pre-defined exception types

#{
  let node = node.with(inset: .25em)
  align(center, diagram(
    spacing: (.25em, 1em),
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
  ))
}

```cpp std::exception``` provides ```cpp what()```
member function to obtain the "reason", which is passed as a construction
parameter.
Testing with Catch2:

/ REQUIRE_THROWS(code) when an exception is expected:
  ```cpp
  TEST_CASE("square_root of negative value throws") {
    REQUIRE_THROWS(square_root(-1.0));
  }
  ```
/ REQUIRE_THROWS_AS(code, type) when specific type is expected:
  ```cpp
  TEST("at on empty vector throws std::out_of_range") {
    std::vector<int> empty_vector{};
    REQUIRE_THROWS_AS(empty_vector.at(0), std::out_of_range);
  }
  ```
/ REQUIRE_THROWS_WITH(code, string/matcher) for content:
  ```cpp
  TEST("parseInt of "one" throws with message") {
    REQUIRE_THROWS_WITH(parseInt("one"), "parse error");
  }
  ```

Program terminate if exception is thrown by a
```cpp noexcept``` function.

```cpp
auto add(int lhs, int rhs) noexcept -> int { return lhs + rhs; }
```

= Classes and Operators

== Constructors

=== Default constructor

```cpp Date d{}; ```
Has no params, implicitly available if no other
ctors are declared, has to initialize member vars with default values.

=== Copy constructor

#grid(
  columns: 2,
  ```cpp
  Date d2{d};
  Date d3 = d;
  ```,
  [
    Has one ```cpp Type const &``` param, implicitly available unless
    there is a move ctor or ```cpp =``` operator. Copies all members.
  ],
)

=== Move constructor

```cpp Date d2{std::move(d)}; ```
Has one ```cpp Type &&``` param, implicitly available unless there
is a copy ctor or ```cpp =``` operator. Moves all members.

=== Type conversion constructor

```cpp Date d{2001}; ```
Callable with a single argument of a different type
(multiple params possible, must all have default
arguments after first).
Should be declared ```cpp explicit``` (compiler is allowed to make one implicit
conversion to resolve the params to a function).

=== Initializer list constructor

```cpp Container box{item1, item2, item3}; ```
Has one ```cpp std::initializer_list``` param, no need to be
explicit, implicit conversion is usually desired.

```cpp
struct Container {
  Container() = default;
  Container(std::initializer_list<Elem> elems);
private:
  std::vector<Elem> elems{};
};
```

=== Destructor

Named like the default ctor but with a leading `~`. It must release all
resources and must not throw an exception. It is implicitly available and called
automatically at the end of the block for local instances.

== Inheritance

public/protected/private specifiable, which limits
maximum visibility of the inherited members. Otherwise
default of the inheriting class is used (class $->$ private, struct $->$
public)

=== Order of initialization / destruction

- Ctors called in inititalization order: `Base -> Mixin -> Multiple`
- #code(
    ```cpp
    struct Multiple : Base, MixIn {
      Multiple() : MixIn{}, Base{} { }; // compiler warn
    }; // list's order differs from declaration order
    ```,
    highlights: ((line: 2, start: 16, end: 30),),
  )
- Destruction happens in reverse: `Multiple -> MixIn -> Base`
- Base ctors calls can be explicit, otherwise default ctor is called
- Put base ctor calls before initialization of members
- #code(
    ```cpp
    struct Multiple : Base, MixIn {
      int mvar;
      Multiple(int i) : mvar{i}, Base{}, MixIn{} { };
    }; // compiler warns mvar{i} should be last
    ```,
    highlights: ((line: 3, start: 21, end: 27),),
  )

== Implementation

One must initialize all members and enforce an invariant (properties for a value
of the type that are always true).

=== Default Initialization

Member vars can have a default value, initializer list still overrides those.
/*
#exbox(```cpp
class Date {
  int year{9999}, month{12}, day{31};
  Date();
  Date(int year, int month, int day);
};
Date::Date() { } // Date = 31.12.9999
Date::Date(int year, int month, int day)
  : year{year}, month{month}, day{day} { }
                 // Date = day.month.year
```)
*/

=== Default constructors

Default ctor is implicitly available if no other explicit ctor is
declared.
(Re-)implementing default behavior can be avoided
by defaulting: ```cpp Ctor() = default;```.
Removing can be done by explicitly marking as
private or deleting: ```cpp Ctor() = delete;```
Possible for:
Default ctor and destructor, Copy/move ctor, Copy/move assignment operator

=== Delegating constructors

Ctors can call other ctors, ctor call has to
be in the member initializer list.
```cpp
class Date { Date(Year y, Month m, Day d);
             Date(int y, int m, int d); };
Date::Date(int y,int m,int d) : Date{Year(y), Month(m), Day(d)} { }
```

=== Member functions

- Implicit ```cpp this``` *pointer* is available in the scope of a member
  fn. If the fn is ```cpp const``` then it must not modify members & can
  only call ```cpp const``` member fns
- ```cpp static``` member fns cannot be ```cpp const``` & have no ```cpp this```.
  ```cpp static``` keyword is only needed in declaration, no impl. Call with `<classname>::<member>()`
```cpp
class Date { static auto isLeapYear(int year) -> bool; };
Date::isLeapYear(2022);
```

=== Static member variables

Similar to static fns.
```cpp static const``` member var can be initialized directly.

#comment[
  ```cpp
  class Date {
    static const Date myBirthday;
    static Date favoriteStudentsBirthday;
    static const Date today{2018, 10, 16};
  };
  Date const Date::myBirthday{1964, 12, 24};
  Date Date::favoriteStudentsBirthday{1995, 5, 10};
  std::cout << Date::myBirthday;
  ```
]
== Operator overloading

- Custom operators can be overloaded for user-defined types
- ```
  auto operator op(<params>) -> <returntype>
  <returntype> operator op(<params>)
  ```
- Overloadable operators: #grid(
    columns: 12,
    `+`, `-`, `*`, `/`, `%`, `^`, `&`, `|`, `~`, `!`, `,`, `=`,
    `<`, `>`, `<=`, `>=`,

    `++`, `--`, `<<`, `>>`, `==`, `!=`, `&&`, `||`, `+=`, `-=`, `/=`, `%=`,
    `^=`, `&=`, `|=`, `*=`,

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
- Non-Overloadable operators: #box(stack(dir: ltr, spacing: .5em, `::`, `.*`, `.`, `?:`))
- Three-way-comparison op `<=>`
  provides relational (`<,>,<=,>=`) comps

```cpp
#include <compare>
class Date {
  int y, m, d;
public:
  auto operator<=>(Date const& r) const -> std::strong_ordering {
    return (y != r.y) ? y<=>r.y : (m != r.m) ? m<=>r.m : d<=>r.d;
  }
  auto operator==(Date const& r) const -> bool {
    return (*this <=> r) == std::strong_ordering::equal;
  } // Also allows != comparison
};
```

- Pre-/postfix operators that use the same unary symbols: ```cpp
  auto operator++(T&) -> T;       // prefix
  auto operator++(T&, int) -> T;  // postfix
  ```
- ```cpp int``` signifies postfix and doesn't change for other types

=== Defaulting comparison Operators

Compiler can generate `<=>` by defaulting it.
Compares members in declaration order, implicitly generates ```cpp ==```.
Works for ```cpp ==``` and ```cpp !=``` as well.
```cpp
auto operator<=>(Date const& r) const = default;
```

=== Ordering

/ Strong order: Values that are equivalent/equal are indistinguishable. Either
  ```cpp a < b```, ```cpp a == b``` or ```cpp a > b``` must be ```cpp true``` \
  ```cpp strong_ordering::less``` #h(1fr) for ```cpp a < b``` \
  ```cpp strong_ordering::equivalent``` , #h(.5em)
  ```cpp strong_ordering::equal``` #h(1fr) for ```cpp a == b``` \
  ```cpp strong_ordering::greater``` #h(1fr) for ```cpp a > b``` \
/ Weak order: Values that are equivalent/equal _may be_ distinguishable. Either
  ```cpp a < b```, ```cpp a == b``` or ```cpp a > b``` must be ```cpp true```.
  E.g. ignoring string case. \
  ```cpp weak_ordering::less``` #h(1fr) for ```cpp a < b``` \
  ```cpp weak_ordering::equivalent``` #h(1fr) for ```cpp a == b``` \
  ```cpp weak_ordering::greater``` #h(1fr) for ```cpp a > b``` \
/ Partial order: Values that are equivalent/equal _may be_ distinguishable.
  Either ```cpp a < b```, ```cpp a == b``` or ```cpp a > b``` _can all be_
  ```cpp false```. E.g. ```cpp double``` as ```cpp NaN``` always compares
  ```cpp false``` even with itself! ```cpp isnan``` is required. \
  ```cpp partial_ordering::less``` #h(1fr) for ```cpp a < b``` \
  ```cpp partial_ordering::equivalent``` #h(1fr) for ```cpp a == b``` \
  ```cpp partial_ordering::greater``` #h(1fr) for ```cpp a > b``` \
  ```cpp partial_ordering::unordered``` #h(1fr) for none of the above \

=== ```cpp std::ostream``` ```cpp std::istream```

Output operator must be a free function (as for ```cpp std::istream```)
- Parameters: ```cpp std::ostream&``` and ```cpp Type const&```
- Returns ```cpp std::ostream&``` for chaining output

#exbox[```cpp
#include <ostream>
class Date {
  int y, m, d;
public:
  auto print(std::ostream& os) const -> void {
    os << y << "/" << m << "/" << d;
  }
};
inline auto operator<<(std::ostream& os, Date const& d)
    -> std::ostream& {
  d.print(os); return os;
}
```]

= Namespaces


- (Named) scopes, can only be outside classes and fns. Global `::` prefix.
- Omitting a name after ```cpp namespace``` hides module internals $=>$
  only use in src files (`*.cpp`). Compiler chooses unique internal
  ID for anon namespace.

#exbox[
  #grid(
    columns: (1fr, auto),
    ```cpp
    namespace demo {
      auto foo() -> void;        // 1
      namespace subdemo {
        auto foo() -> void { }   // 2
      }
    }
    ```,
    ```cpp
    namespace demo {
      auto bar() -> void {
        foo();          // 1
        subdemo::foo(); // 2
      }
    }
    ```,

    ```cpp
    auto demo::foo() -> void { } // 1
    auto main() -> int {
      using demo::subdemo::foo;
      foo();                     // 2
      demo::foo();               // 1
      demo::bar();
    }
    ```,
  )
]

== Name resolution

- Import name into current scope: ```cpp using std::string;```
- Alias: ```cpp using str = std::string;```
- Importing *all* namespaces (pollution): ```cpp using namespace std;```

=== Argument Dependent Lookup (ADL)

- Compiler resolves argument of a user-defined type in unqualified
  fn or op call by searching the namespace in which that type is defined.
- Unqualified operator calls don't allow explicit namespace qualification
#exbox(
  title: "Cursed example of C++ implicitly doing shit",
  grid(
    columns: 2,
    code(file: "Adl.hpp", ```cpp
    namespace one {
      struct type_one{};
      bool f(type_one) {}
    }
    namespace two {
      struct type_two{};
      void f(type_two) {}
      void g(one::type_one) {}
      void h(one::type_one) {}
    }
    void g(two::type_two) {}
    ```),

    code(file: "Adl.cpp", ```cpp
    #include "Adl.hpp"
    int main() {
      one::type_one t1{};
      f(t1);      // one::f
      two::type_two t2{};
      f(t2);      // two::f
      h(t1);// (err) not found
      two::g(t1); // two::g
      g(t1);// (err) ::g
      g(t2);      // ::g
    }
    ```),
  ),
)

#comment[
  === More ADL Issues

  Generic code (Templates) might not pick up a global ```cpp operator<<``` in an
  algorithm call using ```cpp ostream_iterator``` if the value output is from
  namespace ```cpp std``` too, e.g. ```cpp using vec = std::vector<int>;```. A workaround is
  creating a new type by inheriting from the subtype, e.g. ```cpp std::vector```.

  This is very cursed but at least cpp provides functionality for inheriting
  ctors.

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
]

= Enums

Unless set explicitly, values start with 0 and increase by 1
```cpp
enum FileType { rs = 1,    cpp,         c, js,
                rust = rs, c_plus_plus,    bloat = js };
```

== Scoped (```cpp enum class```) vs unscoped (```cpp enum```)

- Unscoped enums convert implicitly
  to ```cpp int```. Scoped requires ```cpp static_cast```: \
  ```cpp int day = static_cast<int>(DayOfWeek::Sun);```
- Conversion from ```cpp int``` to ```cpp enum``` always requires a
  ```cpp static_cast```: \
  ```cpp
  DayOfWeek tuesday = static_cast<DayOfWeek>(1);
  ```
- Unscoped enums leak into surrounding scope, scoped don't

// #exbox(grid(
//   emph[Unscoped],
//   ```cpp
//   namespace calendar {
//   enum DayOfWeek {
//     Mon, Tue, Wed, Thu, Fri, Sat, Sun
//   };
//   //Enumerators are visible here
//   }
//   auto isWeekend(calendar::DayOfWeek day) -> bool {
//     return day == calendar::Sat ||
//     day == calendar::Sun;
//   }
//   ```,
//   emph[Scoped],
//   ```cpp
//   namespace calendar {
//   enum class DayOfWeek {
//     Mon, Tue, Wed, Thu, Fri, Sat, Sun
//   };
//   }
//   auto isWeekend(calendar::DayOfWeek day) -> bool {
//     return day == calendar::DayOfWeek::Sat ||
//     day == calendar::DayOfWeek::Sun;
//   }
//   ```,
// ))

== Implementing

Operators can be overloaded for enums just like with classes.

=== Specifying the underlying type

- Underlying type specified by inheritance, can be any integral type
- For forward-declaring enums/hiding impl details as class member

```cpp
enum class LaunchPolicy : unsigned char { sync=1, async=2, gpu=4 }
```

#comment[
  = User-Defined Literals

  - ```
    constexpr auto operator""<suffix>(<param>) -> <type>;
    ```

  - Must be in a (separate) namespace, requires using namespace directive
  - ```cpp
    namespace R5 {
    constexpr auto operator""_r5(unsigned long long v) -> Ring5 {
      return Ring5{static_cast<unsigned>(v % 5)};
    }
    }
    ```
  - ```cpp
    using namespace R5;
    static_assert(Ring5{2} == 7_r5, "UDL operator");
    ```
]

= STL Containers and Iterators

#{
  let node = node.with(width: 2em, height: 2em)
  table(
    columns: (1fr, 1fr, 1fr),
    [Sequence Containers], [Associative Containers], [Hashed Containers],

    [
      - Elems in insertion order
      - Find in linear time through the algorithm `std::find`
    ],
    [
      - Elems in sorted order
      - Find as member function in log time
    ],
    [
      - Elems in unspecified order
      - Find as member function in constant time
    ],

    align(center, diagram(
      bnode(enclose: (<a>, (3, 0), <c>, <d>)),
      bnode((0, 0), [A], name: <a>),
      bnode((1, 0), [C], name: <c>),
      bnode((2, 0), [D], name: <d>),
      bnode((2.5, 1), [B], name: <b>),
      edge(<n>, "-|>", bend: -30deg),
      bnode((3, 0), " ", name: <n>, stroke: colors.black),
    )),

    align(center, diagram(
      bnode(enclose: (<a>, <b>, <c>, <d>)),
      bnode((0, 0), [A], name: <a>),
      bnode((1.5, 1), [B], name: <n>),
      edge(<b>, "-|>", bend: 30deg),
      bnode((1, 0), [ ], name: <b>, stroke: colors.black),
      bnode((2, 0), [C], name: <c>),
      bnode((3, 0), [D], name: <d>),
    )),

    align(center, diagram(
      bnode(enclose: (<a>, <b>, <c>, <d>)),
      bnode((0, 0), [D#sub[\#1]], name: <a>),
      bnode((1, 0), sub[\#2], name: <b>, stroke: colors.black),
      bnode((1.5, 1), [Z#sub[\#3]], name: <n>),
      edge(<c>, "-|>", bend: -30deg),
      bnode((2, 0), sub[\#3], name: <c>, stroke: colors.black),
      bnode((3, 0), [A#sub[\#4]], name: <d>),
    )),
  )
}

#table(
  columns: (auto, 1fr),
  [Member Function], [Purpose],
  ```cpp begin(), end()
  ```,
  [Get iterators for algorithms/iteration],

  ```cpp erase(iter)
  ```,
  [Removes elem at position `iter` points to],

  ```cpp insert(iter, value)
  ```,
  [Inserts `value` at position `iter` points to],

  ```cpp size(), empty()
  ```,
  [Check the size of the container],
)

#todo[smaller, add APIs for all containers]

#grid(
  columns: (1fr, 1fr),
  align(center, diagram(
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
  )),
  [
    Containers can be:
    - equality compared if of same type and their elements are comparable
    - emptied with ```cpp v.clear();```
    They can be constructed with:
    - default-construction ```cpp std::vector<int> v{};```
    - an initializer list ```cpp std::list<int> l{1, 2, 3, 5, 7, 11}```
    - a number of elements ```cpp std::list<int> ll(5, 42)```
  ],
)
- copy-construction from container of same type
  ```cpp std::vector<int> vv{v};```
- a range between two iterators ```cpp std::deque<int> q{cbegin(l), cend(l)}```
  - might need parenthesis instead of ```cpp {}``` if omitting the type

== Containers

=== Sequence Containers

```cpp
#include <array>
std::array values{1, 1, 3, 6, 9};
```

Fixed-size, no insert/append, initializeable at compile-time

```cpp
#include <vector>
std::vector<int> numbers{1, 2, 3, 4, 5};
```

Works similar to an ```java java.util.ArrayList<T>``` in java, although it
doesn't store the Elements as references but as copies (use
```cpp std::vector<&T>``` for that purpose).

```cpp
#include <deque>
std::deque<int> q{begin(v), end(v)};
```

Like ```cpp std::vector``` but with additional,
efficient front insertion/removal ```cpp push_front()``` and
```cpp pop_front()```.
```cpp std::vector<bool>``` and ```cpp std::deque<bool>``` have a special
implementation.

```cpp
#include <list>
std::list<int> l(5, 1);
```

Doubly-linked list. Efficient insertion in any position
```cpp insert(next(begin(), 3), x)```, lower efficiency in bulk operations.
Requires member-function call for ```cpp sort()``` etc and only bi-directional
iterators because of performance reasons.

```cpp
#include <forward_list>
std::forward_list<int> l{1, 2, 3, 4, 5, 6};
```

Singly-linked list, efficient insertion *after* any
position ```cpp insert_after(next(before_begin(), 3), x)```. Has
forward-iterators only, it's clumsy to search and remove. Use member-functions not
algorithms, or avoid completely.

=== Adapters

No longer a container, due to the deliberate limitation

```cpp
#include <stack>
std::stack<int> s{};
s.push(42);
std::cout << s.top();
s.pop(); // does not return popped element!
```

LIFO adapter that uses ```cpp std::deque``` (or ```cpp std::vector```,
```cpp std::list```) and limits its functionality to stack operations
(```cpp push_back()```, ```cpp back()``` and ```cpp pop_back()```). Iteration
not possible.

```cpp
#include <queue>
std::queue<int> q{};
q.push(42);
std::cout << q.front();
q.pop(); // does not return popped element!
```

FIFO adapter that uses ```cpp std::deque``` (or ```cpp std::list```) and limits
its functionality to queue operations (```cpp push_back()``` and
```cpp pop_front()```). Iteration not possible.

```cpp
#include <stack>
std::priority_queue<int> q{};
```

Uses ```cpp std::deque``` (or ```cpp std::vector```) and limits its
functionality to stack operations but keeps elements partially sorted as
(binary) heap. ```cpp top()``` element is always the smallest.

=== Associative Containers

Can search by key, access key or key-value pair

#table(
  columns: (auto, 1fr, 1fr),
  [], [Key Only], [Key-Value Pair],
  emph[Key Unique], ```cpp std::set<T>```, ```cpp std::map<K, V>```,
  emph[Multiple Equiv-\ alent Keys],
  ```cpp std::multiset<T>```,
  ```cpp std::multimap<K, V>```,
)

```cpp
#include <set>
std::set<char> vowels{'a', 'e', 'o', 'u', 'i', 'y'};
```

Sorted order (def=ascending).
Keys cannot be modified through
iterators.
Use member fns for ```cpp .find()```/```cpp .count()``` (Tree-search
instead of sequential)

```cpp
#include <map>
std::map<char, size_t> vowels{ {'a', 3}, {'e', 8}, {'i', 5} };
```

- ```cpp std::pair<key, value>``` in sorted order by key.
- Use ```cpp .first``` for key and ```cpp .second``` for value.
- Indexing operator ```cpp []``` inserts a new entry automatically if key is
  not present! It returns the value by reference, which allows
  modification.

```cpp
#include <set>
#include <map>
std::multiset<char> letters{'a', 'a', 'c', 'c', 'f'};
std::multimap<int, char> cletters{ {1, 'a'}, {1, 'c'}, {2, 'a'} };
```

Multiple equivalent keys allowed, use ```cpp equal_range()``` or
```cpp lower_bound()``` / ```cpp upper_bound()``` member fns/algos for
boundaries of equivalent keys.

=== Hashed Containers

```cpp
#include <unordered_set>
std::unordered_set<char> vowels{'a', 'e', 'i', 'o'};
```

Have more efficient lookup and no sorting.
```cpp
#include <unordered_map>
std::unordered_map<std::string, int> words{ {"a", 1}, {"b", 2} };
```
Almost equivalent to ```cpp std::map``` except for the lack of
ordering.

== Iterators

#grid(
  columns: 2,
  [
    Different containers support iterators of different capabilities. Categories
    are formed around increasing "power".
    - ```cpp std::input_iterator``` corresponds to\ ```cpp istream_iterator```'s
      capabilities
    - ```cpp std::ostream_iterator``` is an\ ```cpp output_iterator```
    - ```cpp std::vector<T>``` provides ```cpp random_access```
  ],
  {
    let node = node.with(inset: 1pt)
    diagram(
      spacing: (.5em, .5em),
      node((0, -.1), " ", stroke: none),
      node((0, -5), [Output Iterator]),
      node((0, 0), [Input Iterator]),
      node((0, 1), stroke: none, [Forward Iterator]),
      node((0, 2), stroke: none, [Bidirectional Iterator]),
      node((0, 3), stroke: none, [Random Access Iterator]),
      node(enclose: ((0, -1), (0, 1))),
      node(enclose: ((0, -2), (0, 0), (0, 2))),
      node(enclose: ((0, -3), (0, 0), (0, 3))),
    )
  },
)

=== Categories
#comment[
  Some algorithms only work with powerful iterators, e.g. ```cpp std::sort()```
  requires a pair of random access iterators. Some algorithms can be implemented better with more powerful
  iterators E.g. ```cpp std::advance()``` or ```cpp std::distance()```.
]

#grid(
  columns: (1fr, auto),
  [
    _Input Iterator_
    - ```cpp std::istream_iterator``` and ```cpp std::istream```
    - Cannot step backwards
    - Comparison possible to iters of same type
    - Can be copied, but after increment (calling ```cpp ++```) #tr[*all other copies are invalid!*]
    - ```cpp *it++``` is allowed explicitly (by the standard)
  ],
  ```cpp
  * () -> Element;
  ++() -> It&;
  ++(int) -> It;
  ==(It const&) -> bool;
  !=(It const&) -> bool;
  = (It const&) -> It&;
  It(It const&); // copy
  ```,
)
#grid(
  columns: (1fr, auto),
  [
    _Forward Iterator_
    - ```cpp std::forward_list```
    - Cannot step backwards but can keep iterator copy for later reference.
    - Can also change "current" element, unless ```cpp const```
  ],
  ```cpp
  // all from
  // input iter,
  // only
  // difference
  // is this ref
  * () -> Element&;
  ```,
)
#grid(
  columns: (1fr, auto),
  [
    _Bidirectional Iterator_
    - ```cpp std::set```
    - Can also go backwards
    - allows forward-backward-pass algorithms
  ],
  ```cpp
  // all from
  // forward iter
  // plus
  --() -> It&;
  --(int) -> It;
  ```,
)
#grid(
  columns: (1fr, auto),
  [
    _Random Access Iterator_
    - ```cpp std::vector```
    - Access at idx (+ or - offset to cur pos)
    - Go $n$ steps forward or backward
    - "Subtract" two iters to get distance
    - Compare with relational operators
    - Allows random access algorithms
  ],
  ```cpp
  // all from bidir iter and
  [](distance) -> Element&;
  + (distance) -> It;
  +=(distance) -> It&;
  - (distance) -> It;
  -=(distance) -> It&;
  - (It const &) -> distance;
  // relational ops, like <
  ```,
)
#grid(
  columns: (1fr, auto),
  [
    _Output Iterator_
    - ```cpp std::ostream_iterator```
    - Can write to cur elem, but only once, then increment
    - #comment[Most other iterators can also act as
        output iterators, unless the underlying container is const, except for
        associative containers, they allow only read-only iteration. ]
    - No comparison, end to range is not queryable
  ],
  ```cpp
  * () -> Element&;
  ++() -> It&;
  ++(int) -> It;
  ```,
)

=== Functions
```cpp
#include <iterator>;
```

/ ```cpp std::distance(start, goal);```:
  Counts the number of "hops" iterator start must make until it reaches goal.
  Efficient for random access iterators.
/ ```cpp std::advance(iter, n);```:
  It lets ```cpp iter``` "hop" ```cpp n``` times. Efficient for random access
  iterators. It also allows
  negative ```cpp n``` for bidirectional iterators.
/ ```cpp std::next(iter);```:
  Default step 1, makes copy of
  arg, can be temporary.
  ```cpp std::advance``` requires step, modifies argument
  iterator, returns void.

= STL Algorithms

- ```cpp #include <algorithm>``` provides filling, finding, transformation
- ```cpp #include <numeric>``` provides generic numeric functions
- Algorithms work with ranges specified by iters.
  Input: 1 or 2 Ranges, (start, optionally end, at least for first range).
  Output: start, but no end.

== Iterators as Output of Ranges

- Streams need a wrapper to be used with algorithms:
  - ```cpp std::ostream``` `->` ```cpp std::ostream_iterator<T>```
  - ```cpp std::istream``` `->` ```cpp std::istream_iterator<T>```
- Default-constructed ```cpp std::istream_iterator<T>``` marks `EOF`
```cpp
auto redirect(std::istream & in, std::ostream & out) -> void {
  using in_iter = std::istream_iterator<char>;
  using out_iter = std::ostream_iterator<char>;
  std::copy(in_iter{in}, in_iter{}, out_iter{out});
}
```

/ C++ Functor: A functor is a class that provides a call operator: ```cpp operator()```
/ Predicates: A function/lambda returning bool/type convertible to bool
  / Unary: ```cpp auto is_odd = [](auto i) -> bool {return i % 2;};```
  / Binary: ```cpp auto d = [](auto i, auto j) -> bool {return !(i % j);};```

== Standard Functor Template Classes

```cpp #include <functional>```

#grid(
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

  ```cpp negate<>```, ```cpp -```, ```cpp logical_not<>```, ```cpp !```, [], [],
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

Comparison op for associative containers:
binary, irreflexive, transitive.
```cpp
std::set<int, std::greater<>> reverse_int_set{};
```

== Algorithms

/ ```cpp transform```: For mapping one range (or two of same size) to new values
// #exbox(```cpp
// auto counts = std::vector{3, 0, 1, 4, 0, 2};
// auto letters = std::vector{'g', 'a', 'u', 'y', 'f', 'o'};
// auto combined = std::vector<std::string>{};
// auto times = [](auto i, auto c) { return std::string(i, c); };
// std::transform(begin(counts), end(counts), begin(letters),
//                std::back_inserter(combined), times);
// // { "ggg", "", "u", "yyyy", "", "oo" }
// ```)
/ ```cpp merge```: For merging two ranges #tr[must be pre-*sorted*].
// #exbox(```cpp
// std::vector r1{9, 12, 17, 23, 54, 57, 85, 95};
// std::vector r2{2, 30, 32, 41, 49, 63, 72, 88};
// std::vector d(r1.size() + r2.size(), 0);
// std::merge(begin(r1), end(r1), begin(r2), end(r2), begin(d));
// // {2, 9, 12, 17, 23, 30, 32, 41, 49, 54, 57, 63, 72, 85, 88, 95}
// ```)
/ ```cpp remove```:
  Does *not* actually remove the elements,
  moves "not-removed" elements to front, returns iter to the
  end of "new" range.
  Use "erase" member function to remove:
  ```cpp values.erase(removed, values.end());```
// #exbox(```cpp
// auto values = std::vector{54, 13, 17, 95, 2, 57, 12, 9};
// auto is_prime = [](unsigned u) {/*...*/};
// auto removed = std::remove_if(begin(values), end(values), is_prime);
// // {54, 95, 57, 12, 9, ?, ?, ?}
// //  ^                  ^       ^
// //  begin(values)      removed end(values)
// ```)
/ ```cpp accumulate```: Fold algorithm (```cpp #include <numeric>```)
// #exbox(```cpp
// std::vector<std::string> names{"Joe", "Doe", "Shmoe"};
// auto accumulatedString = std::accumulate(
//   next(begin(names)), // First elem
//   end(names),         // End
//   names.at(0),        // Neutral elem
//   [](std::string const & acc, std::string const & element) {
//     return acc + ", " + element;
//   });
// // Joe, Doe, Shmoe
// ```)
/ ```cpp _if``` versions:
  Take a predicate (instead of a value) to provide a condition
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
/ ```cpp _n``` versions: usually instead of "last" iterator
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr, 1fr),
    ```cpp search_n```,
    ```cpp copy_n```,
    ```cpp fill_n```,
    ```cpp generate_n```,
    ```cpp for_each_n```,
  )

== Heap Algorithms

#grid(
  columns: 2,
  [
    Heap Algorithms implement a binary heap on a sequenced
    container, require random access iterator.
    They guarantee that the top element is the largest (max).
  ],
  [
    - ```cpp make_heap``` $O(3 dot n)$
    - ```cpp pop_heap```  $O(2 dot log(n))$
    - ```cpp push_heap``` $O(log(n))$
    - ```cpp sort_heap``` $O(n dot log(n)$
  ],
)

== Pitfalls

/ Iterators specifying a range: need to belong to the same range
/ Not reserving enough space:
  Output iterator must have enough space is allocated.
  Without pre-allocating: use inserter functions
  / `back_inserter`: ```cpp std::back_insert_iterator``` (```cpp push_back```
    member fn)
  / `front_inserter`: ```cpp std::front_insert_iterator``` (```cpp push_front```
    member fn)
  / `inserter`: ```cpp std::insert_iterator``` (```cpp insert``` member fn)
/ Input invalidation: Some operations on containers invalidate its iterators.
#exbox(title: ```cpp std::vector<T>::push_back```)[
  If new ```cpp size() > capacity()``` then all iters
  and refs (including the past-the-end iter) are
  invalidated. Otherwise only past-the-end iter is
  invalidated

  #code(
    ```cpp
    std::vector<unsigned> values{3, 0, 1, 4, 0, 2};
    auto f = [&values](unsigned v) { values.push_back(v); };
    std::for_each(begin(values), end(values), f);
    ```,
    highlights: (
      (line: 2, start: 34, end: 53),
      (line: 3, start: 15, end: 27),
      (line: 3, start: 30, end: 40),
    ),
  )
]

= Templates

== Function Templates

Compile-time polymorphism. On template instantiation the compiler:
#grid(
  columns: 2,
  [#nr[1] resolves function template], [#nr[2] figures out template args ],
  [#nr[3] instantiates template for the args],
  [#nr[4] checks types for correct usage],
)

=== Definition

Defined in a header file. Implicitly ```cpp inline``` (linking problems).
Source file possible, but can only be used there. Type checking happens twice:
/ On definition: Basic checks: syntax,
  resolution of names that are independent of the template params
/ On instantiation/use: Checks whether
  template args match requirements

=== Concepts

Requirements type must fulfill to be used as template
param (Duck-typing)
// #exbox[
//   ```cpp
//   template<class InputIt1, class InputIt2, class T>
//   auto inner_product(InputIt1 first1, InputIt1 last1, InputIt2 first2, T init) -> T {
//       while (first1 != last1) {
//            init = init + *first1 * *first2;
//            ++first1;
//            ++first2;
//       }
//       return init;
//   }
//   ```
//   #table(
//     columns: (1fr, 1fr, 1fr),
//     ```cpp InputIt1/InputIt2```,
//     ```cpp init + *first1 * *first2```,
//     ```cpp T```,
//
//     [```cpp *``` (Dereferenceable)],
//     [```cpp *``` on ```cpp *first1``` and ```cpp *first2```],
//     [Assignable from result of\ ```cpp init + *first1 * *first2```],
//
//     [```cpp ++``` (Prefix increment)],
//     [```cpp +``` on ```cpp T``` and result of above],
//     [Copy/Move Constructible],
//
//     [Only InputIt1:
//       ```cpp !=``` with itself\
//       Result convertible to ```cpp bool```
//     ],
//   )
// ]

=== Argument deduction

Compiler tries to figure out args from the call (pattern matching).
Ambiguities can arise in deduction (error).
```cpp
template <typename T>
auto min(T l, T r) -> T { return l < r ? l : r; }
min(2, 1.0); // error
```
$=>$ Explicit type ```cpp min<double>(2, 1.0)```
or boths as same type ```cpp min(2.0, 1.0)```

=== Variadics

Pattern must contain at least one pack param.
Expansion is coma-separated list of instances of the pattern.
In an instance of the pattern (for each argument) the pack name is
replaced by an argument of the pack.
```cpp
template<typename Fst, typename...Types>
auto printAll(Fst const & fst, Types const &...rest) -> void {
  std::cout << fst;
  if (sizeof...(Types)) std::cout << ", ";
  printAll(rest...);
}
```
/ Template Parameter Pack: ```cpp ...``` in template param list
/ Function Parameter Pack: ```cpp ...``` in function param list
/ sizeof: ```cpp ...``` to access number of elements in template param pack
/ Pack Expansion: ```cpp ...``` in variadic template implementation after a pattern

=== Overloading

Overloading templates possible
as long as distinguishable by param list.
Function templates and "normal" functions with same name can coexist.

=== Defaults

Defaults to template params can be provided using an equal ```cpp =``` sign.
```cpp
template <typename T, typename Compare = std::less<T>>
struct IndexableSet : std::set<T, Compare> { /* ... */ }
```

#todo[summary gotchas]

== Class Templates

Function members are function templates with the class' template params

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

Aliases, vars, etc. can be templated as well.

=== Dependent names

- ```cpp using size_type = typename SackType::size_type;```
  ```cpp SackType``` is a dependent name. ```cpp typename```
  tells compiler: Treat ```cpp SackType::size_type``` as a type
- If ```cpp typename```  is required, you should extract the type
  into a type alias.
- Accessing a member of a template param is done via ```cpp ::```

```cpp
struct Argument { struct MemberType{}; };
template <typename T>
void accessTsMembers() { typename T::MemberType m{}; }
```

=== Class template rules

- Define class templates completely in header files
- Implement member functions of class templates
  - Either in class template directly
  - Or as inline function templates in the same header file
- When using language elements depending directly or indirectly on a template
  param, you must specify ```cpp typename``` when it is naming a type
- ```cpp static``` member vars of a template class can be defined in header without
  violating ODR, even if included in several compilation units
  - Since C++17 they can even be declared inside the class template, this
    *requires* the ```cpp inline``` keyword. #todo[```cpp inline``` makes the
      var be in the same memory location for each instantiation of
      ```cpp StaticMember<ConcreteType>```]
    ```cpp
    template <typename T>
    struct StaticMember { inline static int member{sizeof(T)}; };
    ```

=== Inheriting

- Always use ```cpp this->``` or the class ```cpp name::```. If the name is a dependent name the compiler
  will not look for it when compiling the template definition.
- Checks might only be made for dependent names at template usage
- This problem arises if a class inherits from a template.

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

- When the compiler resolves names that don't depend on ```cpp T``` it already tries to
  resolve it, which e.g. resolves to global ```cpp bar```  because ```cpp Parent<T>```
  isn't instantiated yet. Specializations of ```cpp Parent<T>``` might not have the
  ```cpp bar ``` member var unless explicitly added.
  (unqualified, independent)
- Resolution gets deferred to template instantiation time if var
  (```cpp this->bar```) depends directly on template type param ```cpp T```
  (qualified, dependent)

=== Specialization

- Same is possible for function template overloads
- Partial: still using a template param, but provide (some) arguments
- Complete: explicit specializations, providing all args with concrete types
- One must declare the non-specialized template first
- The most specialized version that fits is used
- Class-template specialization is a distinct class definition: does not
  inherit primary template's members. Same interface only if your code requires it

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

- Keeping pointers in a sack requires them to outlive the
  sack
- Prevent the creation of all pointer specializations
  except for string literals:
```cpp
template <typename T>
struct Sack<T *> {
  // static_assert(false); is another hack we could use
  ~Sack() = delete;
};
template <>
class Sack<char const *> {
  using SackType = std::vector<std::string>;
  using size_type = SackType::size_type; // no typename needed
  // no explicit ctor / dtor required
  void putInto(char const *item) { theSack.push_back(item); }
};
```
#comment[
  === Extending

  // Extending standard containers can be done by inheriting (no safe conversion to
  // base class, no polymorphism) or by
  // #todo[W10 S27]

  As always, if you implement you own ctor, the default ctor gets
  lost. To explicitly retain it, use
  ```cpp
  Sack() = default;
  ```
]

==== Iterators

```cpp
std::vector values{3, 1, 4, 1, 5, 9, 2, 6};
Sack aSack{begin(values), end(values)};   // result
```
Cannot be directly implemented through
```cpp
template <typename Iter>
Sack(Iter begin, Iter end) : theSack(begin, end) { }
```
No direct relation from ```cpp Iter``` to ```cpp T```
(ctor to template param).
Use _deduction guides_ (also applies to initializer lists).
Alternatively, explicitly provide ```cpp <T>```,
remember to use parentheses to avoid calling the ```cpp initializer_list```:
```cpp
Sack<int> aSack(begin(values), end(values));
```

==== Multiple default values

```cpp
Sack(size_type n, T const & value) : theSack(n, value) { }
Sack<unsigned> aSack(10, 3);              // result
```
(Or by adding the iterator ctor without deduction guides, nasty hack)

==== Initializer list

```cpp
#include <initializer_list>
Sack(std::initializer_list<T> values) : theSack(values) { }
Sack<char> charSack{'a', 'b', 'c'};       // result
```
Remember to use parentheses instead of curly braces.

==== Casting to ```cpp std::vector```

```cpp
template <typename Elt>
explicit operator std::vector<Elt>() const {
  return std::vector<Elt>(begin(theSack), end(theSack));
}
Sack<unsigned> aSack{1, 2, 3};            // result
auto values = static_cast<std::vector<unsigned>>(aSack);
```

==== Variable underlying container

We have to make sure that all methods are generic enough to
be type-checked for different containers and not only ```cpp std::vector<T>```.
// #exbox(grid(
//   columns: (1fr, auto, .75fr),
//   align: horizon,
//   ```cpp
//   auto getOut() -> T {
//     throwIfEmpty();
//     auto i = rand() % size();
//
//
//     T retval{theSack.at(i)};
//     theSack.erase(theSack.begin() + i);
//     return retval;
//   }
//   ```,
//   $->$,
//   ```cpp
//   auto getOut() -> T {
//     throwIfEmpty();
//     auto i = rand() % size();
//     auto it = begin(theSack);
//     advance(it, i);
//     T retval{*it};
//     theSack.erase(it);
//     return retval;
//   }
//   ```,
// ))
```cpp
template<typename T, template<typename> typename C = std::vector>
```
Won't work, containers take more than elem type $=>$ use variadic templates
```cpp
template<typename T, template<typename...> typename C=std::vector>
class Sack;
Sack<unsigned, std::set> aSack{1, 2, 3};  // result
```

=== Deduction guides

```
TemplateName(ConstructorParameters) -> TemplateID;
```
```cpp
template <typename I>
Sack(I begin, I end) -> Sack<typename std::iterator_traits<I>::value_type>;
```

Here ```cpp std::iterator_traits<I>::value_type``` returns ```cpp value_type``` for
iterators and ```cpp T``` for pointers ```cpp T*```.
Now the default n values ctor has to be explicitly created as well,
because there is no ```cpp std::iterator_traits<size_type>``` and
the ```cpp Iter``` hack doesn't let ```cpp size_type``` fall through
anymore.

=== Non-Type template params

Templates can have non-type params. ```cpp auto``` can also be used.
```cpp
template <typename T, std::size_t n>
auto average(std::array<T, n> const & values) {
  auto sumOfValues = accumulate(begin(values), end(values), 0);
  return sumOfValues / n;
}
```

#comment[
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
    var. Now less code is required for the same effect
]

= Dynamic Heap Memory Management

/ Resource Acquisition Is Initialization (RAII) Idiom:
  - Allocation in the constructor
  - Deallocation in the destructor
  - Use RAII wrapper as value in local scope
  - Destructor called when the scoped is exited (```cpp }```,
    ```cpp return```, exception)

== Smart pointers

```cpp
#include <memory>
```
With smart pointers you don't have to call ```cpp delete ptr;``` yourself.

- ```cpp std::unique_ptr<T>``` obtained with ```cpp std::make_unique<T>()```
- ```cpp std::shared_ptr<T>``` obtained with ```cpp std::make_shared<T>()```

=== ```cpp std::unique_ptr<T>```

- Unshared heap memory, Only a single owner exists, cannot be copied
- You have to return by value + explicitly transfer ownership (```cpp std::move```)
- #comment[Not suited for class hierarchies, use ```cpp std::shared_ptr<Base>``` instead
    (```cpp unique_ptr``` base classes need virtual destructor).]
- Can wrap to-be-freed pointers from C functions
#todo[
  - A ```cpp std::unique_ptr``` storing the address of the deleter function/lambda
    has an extra pointer and thus is twice the size. Better provide a deleter type
    as template argument, which implies no space overhead.
]
/ As member var: To keep a polymorphic reference instantiated by the class
  or passed in as ```cpp std::unique_ptr``` and transferring ownership
/ As local var: To implement RAII

```cpp
std::unique_ptr<T> const p{new T{}}; // local
```
Cannot transfer ownership,
cannot leak,
better use ```cpp std::make_unique<T>```

=== ```cpp std::shared_ptr<T>```

- Can be copied, passed around, last one ceasing to exist deletes object
- Copying or destroying ```cpp std::shared_ptr``` is slow due to the atomic counter
- ```cpp std::make_shared<T>``` allows all ```cpp T```'s public ctor's params to be used.
Use if you need run-time polymorphic container
contents or class members that cannot be passed as reference.
But first check alternatives:
- (```cpp const```) references as param types/class members (to surviving objects)
- Plain member objects or containers with plain class instances

/ Freeing: Last ```cpp std::shared_ptr``` handle destroyed/reset will delete the obj

#exbox(grid(
  columns: (2.25fr, 3fr),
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
    let node = node.with(width: 3.5em, inset: .25em)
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
  grid.cell(colspan: 2)[#tr[*Note:*] Obj destroyed in
    reverse order when out of scope ```cpp last,same,light```],
))

If instances of a class hierarchy are always represented by a ```cpp std::shared_ptr<base>``` but created
through ```cpp std::make_shared<concrete>()``` the destructor no longer needs to
be virtual. ```cpp std::shared_ptr``` memorizes concrete destructor for deletion
on construction time in
```cpp std::make_shared<concrete>```.

=== ```cpp std::weak_ptr<T>```

- ```cpp std::shared_ptr``` can lead to object cycles no longer cleared, because
  of circular dependency. ```cpp std::weak_ptr``` breaks such cycles.
- ```cpp weak_ptr``` does not allow direct access, use
  ```cpp lock()``` to acquire ```cpp shared_ptr```
- It returns a ```cpp shared_ptr``` that either
  points to the alive pointee or is empty

#exbox(grid(
  columns: (1fr, auto),
  ```cpp
  struct Person {
    std::shared_ptr<Person> c;
    std::weak_ptr<Person> p;
    void acquireMoney() const {
      auto locked = p.lock();
      if (locked)
        begForMoney(*locked);
      else
        goToTheBank();
    }
  };
  ```,
  {
    let node = node.with(width: 4.25em, height: 3em, inset: .25em)
    diagram(
      node((0, 1), table[Person][ref: ?]),
      edge("<|--"),
      node((0, 2), table[Person][ref: 2]),

      node(
        (1, 1.5),
        width: 5em,
        ```cpp p.lock() ```,
        shape: (..) => cntopo.arrow(
          (0, 0),
          (1, .5),
          fill: colors-l.darkblue.lighten(90%),
          stroke: colors.fg + .5pt,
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
        box(width: 10em)[p acquired],
        stroke: none,
      ),
      node(
        (1, 2.2),
        height: 2em,
        box(width: 10em)[p is gone],
        stroke: none,
      ),
    )
  },
))

Deriving from ```cpp enable_shared_from_this<T>``` provides
```cpp weak_from_this()```, ```cpp shared_from_this()```.
It stores ```cpp std::weak_ptr``` to ```cpp this```,
allowing creating shared/weak ptr from ```cpp this``` ref
without copying obj w/ ```cpp make_shared<T>(this)```

#code(
  ```cpp
  struct Person : std::enable_shared_from_this<Person> {
    std::shared_ptr<Person> child; std::weak_ptr<Person> parent;
    auto spawn() -> std::shared_ptr<Person> {
      child = std::make_shared<Person>();
      child->parent = make_shared<Person>(this);
      child->parent = weak_from_this(); return child;
    }
  };
  ```,
  highlights: (
    (line: 6, start: 5, end: 37, fill: colors-l.green),
    (line: 5, start: 5, end: 99),
  ),
)

/ Curiously Recurring Template Pattern (CRTP): When a class derives from a class
  template instantiated with itself

= Dynamic Polymorphism

/*
== Reasons for using inheritance

Mix-in of functionality from empty base class
- Often with own class as template argument (CRTP) e.g., ```cpp boost::equality_comparable<T>```
- No inherited data members, only added functionality
```cpp
struct Date : boost::equality_comparable<Date> { /* ... */ };
```
Adapting concrete classes
- No additional own data members
- Convenient for inheriting member functions and ctors
```cpp
template<typename T, typename Compare>
struct IndexableSet : std::set<T, Compare> { /* ... */ };
```
*/

- Inheritance $=>$ shared interface, virtual fns $=>$
  dynamic binding/dispatch
- With interface inheritance base class must be public.
  Private possible, but only useful for mix-ins with
  friend function, e.g. `boost/operators.hpp`
- Reminder: Sequence is important!
- #todo[W12 S13 test]
- Dynamic polymorphism needs object refs or (smart) pointers to work

=== ```cpp virtual``` Member functions

- If a fn is reimplemented in derived class, it shadows the fn in
  base class. If accessed through a declared base obj, the
  shadowing fn is ignored
- ```cpp virtual``` is only required in base class (derived ones inherit). ```cpp final``` specifier
  ensures that the fn is ```cpp virtual``` and not overridden by derived classes
- Using ```cpp override``` compiler will produce
  an error like java's ```java @Override```
- To override a ```cpp virtual``` function in the base class the signature must be the same.
  Constness of the member function belongs to the signature
- Calling a ```cpp virtual``` member function can be done in multiple ways:
```cpp
struct B {           virtual auto sayHello() const -> void; };
struct Derived : B {         auto sayHello() const -> void; };
```
#table(
  columns: (1fr, 1fr),
  [Value Object], [Reference],
  [Class type determines function, regardless of virtual],
  [Virtual member of derived class called through b class reference],

  ```cpp
  auto f(B b) -> void {
    // always calls B::sayHello
    b.sayHello();
  }
  ```,
  ```cpp
  auto f(B const & b) -> void {
    // sayHello of actual type
    b.sayHello();
  }
  ```,
)
#table(
  columns: (1fr, 1fr),
  [Smart pointer], [Dumb pointer],
  [Virtual member of derived class called through smart pointer to b class],
  [Virtual member of derived class called through b class pointer],

  ```cpp
  auto f(unique_ptr<B> b) ->void{
    // sayHello of actual type
    b->sayHello();
  }
  ```,
  ```cpp
  auto f(B const * b) -> void {
    // sayHello of actual type
    b->sayHello();
  }
  ```,
)
#exbox(title: "fuckery", [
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

  ```cpp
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
    /* ~bird */                    // bird crashed
                                   // animal died
    /* ~hummingbird */             // hummingbird died
                                   // bird crashed
                                   // animal died
  }
  ```])

== Abstract base classes

Pure virtual member function makes class
abstract, cannot be instantiated
```cpp
struct AbstractBase { virtual void doitnow() = 0; };
```

== Destructors

Classes with virtual members require virtual Destructor.
Otherwise when allocated with ```cpp std::make_unique<Derived>```
and assigned to ```cpp std::unique_ptr<Base>``` only ```cpp Base``` destructor
is called.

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

Assigning/passing by value a derived to a base class incurs
object slicing

/*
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
*/

=== Problems with Member Hiding

Member fns in derived classes hide base class member with same name, even if different
params are used. Problematic, esp. with const/non-const.

// Example: ```cpp Deriv::modify(int)``` hides ```cpp Base::modify()```

#code(
  ```cpp
  struct Base { virtual void modify(); };
  struct Deriv : Base { using Base::Base;
                        void modify(int v) { member += v; } };
  auto main() -> int { Deriv deriv{25};
                       deriv.modify(); }
  ```,
  highlights: (
    (line: 5, start: 22, end: 36),
  ),
)

By "using" the base class' member the hidden name(s) become visible:
```cpp
struct Deriv : Base { using Base::modify; };
```

=== Assignment through references

Assignment cannot be implemented properly for virtual inheritance

```cpp
struct Book { /* ... */ };    struct EBook : Book { /* ... */ };
```

Assignment to ref of base #tr[overwrites *only* the
  Base part of derived object].

#{
  let box = box.with(stroke: colors.fg + .5pt)
  let node = node.with(inset: 0pt)
  grid(
    columns: (1fr, auto),
    ```cpp
    EBook a{395};
    EBook b{430};
    b.openPage(400);




    Book & some = b;
    some = a;
    // now book b
    // has a pageNr
    // that exceeds
    // its content
    ```,
    diagram(
      node(
        (0, 0),
        table[a: EBook][```cpp pageNr = 395```][#box(
          table[Book][```cpp content = 395```],
        )],
      ),
      node(
        (1, 0),
        table[b: EBook][```cpp pageNr = 400```][#box(
          table[Book][```cpp content = 430```],
        )],
      ),
      node((2, 0), [```cpp some```], inset: .25em),
      edge(<b>, "-|>"),
      node((1.55, .15), name: <b>, " ", stroke: none),

      node(
        (0, 1),
        table[a: EBook][```cpp pageNr = 395```][#box(
          table[Book][```cpp content = 395```],
        )],
      ),
      node(
        (1, 1),
        table[b: EBook][```cpp pageNr = 400```][#box(
          table[Book][```cpp content = 395```],
        )],
      ),
      node((2, 1), [```cpp some```], inset: .25em),
      edge(<a>, "-|>"),
      node((1.55, 1.25), name: <a>, " ", stroke: none),
    ),
  )
}

=== Preventing object slicing

#table(
  columns: 2,
  [
    Declare the copy-operations as deleted
  ],
  [
    Which would disallow the following
  ],

  ```cpp
  struct Book {
    auto operator=(Book const &o)
        -> Book & = delete;
    Book(Book const &o) = delete;
  };
  struct EBook : Book {
    EBook(EBook const &o)
      : Book{content},
        pageNr{o.pageNr} { }
    auto operator=(EBook const&o)
        -> EBook & {
      content = o.content;
      pageNr = o.pageNr;
      return *this;
    }
  };
  ```,
  code(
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
  ),
)
== Guidelines: Liskov Substitution Principle
- Base class states must be valid for subclasses
- Do not break invariants of the base class
- Member fns in subclasses must accept same arg types as base class
- Return values must be inside the base class member function's range
- Don't change semantics unexpectedly

= Initialization and aggregates

{ } is preferrable, since it works in more cases than ( )

== Aggregate types

- Can have other types as public base classes
- Can have member vars and functions
- *Must not* have virtual member functions
- *Must not* have user-declared or inherited ctors
- *Must not* have protected or private direct non-static data members
- No invariant that must be established

=== Default initialization

```cpp
int default_initialized;
```

- Static vars are zero initialized first, then their type's default ctor is called.
- Errors if the type cannot be default constructed.
- Non static integral/floating point vars are uninitialized
- Class type vars are constructed using default ctor
- Member vars not in a ctor-init-list follow the same rules
- Arrays initialize all their elements accordingly
- Does not work for references, they must refer to valid value
- Does not necessarily work with ```cpp const```, for the same reason

=== Value initialization

```cpp int value_initialized{};```
With empty ( ) or { }, invokes default ctor for class types

=== Direct initialization

```cpp int directly_initialized{42};``` Non-empty ( ) or { }.
For a class type, { } use the separate rules of list-initialization.
#todo[shorten, generalize these cursed parsing rules

  "Most vexing parse" lurks with ( ), { } is preferrable.

  ```cpp
  word vexing(std::string());
  ```
  C++ parses this as a function declaration, not an object declaration:
  ```cpp vexing``` is a function returning word and taking an unnamed function
  pointer param which returns ```cpp std::string```.
  Braces avoid that parse:

  ```cpp
  word vexing{std::string{}};
  ```
]

=== Copy initialization

```cpp int copy_initialized = 42;``` Initialization using ```cpp =```.
Also applies to return statements and throw/catch.
- If the object has class type and RHS has the same type
  - If RHS is a temporary, the object is constructed "in-place"
  - Otherwise, the copy ctor is invoked
- Otherwise, a suitable conversion sequence is searched for

=== List initialization

Uses non-empty { }
/ Direct List Initialization: ```cpp std::string direct{"CPl"}; ```
/ Copy List Initialization: ```cpp std::string copy = {"CPl"}; ```

+ Select suitable ctor taking ```cpp initializer_list``` if exists
+ Otherwise, a suitable ctor is searched

=== Aggregate initialization

Special case of List Initialization:
If type is aggregate, members/base classes are initialized from
the initializers in the list.
- More elements than members (or bases) $=>$ error.
- Less elements than members (or bases) $=>$
  - Use member initializer if the skipped members have one
  - Otherwise, they are initialized from empty lists

#todo[
  - ostream/istream operator implementation example (+header)
    - when to use inline
  - hex+setfill stream converter thingie + if sticky
  - which member-types to add when inheriting from containers
  - concepts
  - HS22 constness
]
