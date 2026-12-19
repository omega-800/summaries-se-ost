#import "../lib.typ": *
#import "./info.typ": info

#show: cheatsheet.with(..info, fsize: 5pt)

#let errwave = wave(stroke: colors.red + .5pt)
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
#let edge = edge.with(stroke: .75pt)
#let enode = bnode.with(stroke: none, height: 3em)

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
    stroke: colors.fg + .5pt,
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

= Functions

== Overloading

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

== Default Arguments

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

== Functions as Parameters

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

=== `std::function`

Modern C++ approach: ```cpp std::function``` template, which also allows passing
lambdas (with capture)

```cpp
#include <functional>
std::function<auto(double) -> int>
std::function<int(double)>
```

=== Lambdas

Capture names variables taken from the surrounding scope, or define new ones (=
copy, \& reference, rename possible, type deduced).
Captured local copies are immutable, unless lambda is declared mutable and lives
as long as the lambda lives.
```cpp
int x = 5;
auto l = [x]() mutable { std::cout << ++x; };
```
Capturing a local variable by reference requires the referenced variable to live
at least as long as the lambda.
Capturing all (referenced) local variables by value:
```cpp
int x = 5;
auto l = [=]() mutable { std::cout << ++x; };
```
Capturing all (referenced) local variables by reference:
```cpp
int x = 5;
auto const l = [&]() { std::cout << ++x; };
```
Referenced variables will allow modification, unless it is originally declared
```cpp const```.

Capturing ```cpp this``` pointer allows accessing and modifying members of the
class
```cpp
struct S {
  auto foo() -> void {
    auto square = [this] { member *= 2; };
  }
private:
  int member{};
};
```

New local variable can be specified in capture, it has type ```cpp auto```
and can be modified if lambda is mutable.
```cpp
auto squares = [x = 1]() mutable {
  std::cout << (x *= 2);
};
```

Within a single expression, such as a function call, sequence of evaluation is
undefined. (except for the  comma operator `,`)

#todo[summary S21..23 failing]

= Classes and Operators

== Constructors

=== Default constructor

```cpp
Date d{};
```

Has no parameters, implicitly available if no other
ctors are declared, has to initialize member vars with default values.

=== Copy constructor

```cpp
Date d2{d};
Date d3 = d;
```

Has one ```cpp Type const &``` parameter, implicitly available unless
there is a move ctor or ```cpp =``` operator. Copies all members.

=== Move constructor

```cpp
Date d2{std::move(d)};
```
Has one ```cpp Type &&``` parameter, implicitly available unless there
is a copy ctor or ```cpp =``` operator. Moves all members.

=== Type conversion constructor

```cpp
Date d{2001};
```

Callable with a single argument of a different type
(multiple parameters possible, must all have default
arguments after the first).
Should be declared ```cpp explicit```, which avoids
unexpected implicit conversion (compiler is allowed to make one implicit
conversion to resolve the parameters to a function).

=== Initializer list constructor

```cpp
Container box{item1, item2, item3};
```

Has one ```cpp std::initializer_list``` parameter and does not need to be
explicit, as implicit conversion is usually desired.

#exbox[```cpp
struct Container {
  Container() = default;
  Container(std::initializer_list<Elem> elems);
private:
  std::vector<Elem> elems{};
};
```]

=== Destructor

Named like the default constructor but with a leading `~`. It must release all
resources and must not throw an exception. It is implicitly available and called
automatically at the end of the block for local instances.

#todo[calling order]

== Inheritance

public/protected/private specifiable, which limits
maximum visibility of the inherited members. Otherwise
default of the inheriting class is used (class $->$ private, struct $->$
public)

=== Order of initialization / destruction

ctors called in inititalization order: `Base -> Mixin -> Multiple`
#code(
  ```cpp
  struct Multiple : Base, MixIn {
    Multiple() : MixIn{}, Base{} { }; // compiler warn
  }; // list's order differs from declaration order
  ```,
  highlights: ((line: 2, start: 16, end: 30),),
)
Destruction happens in reverse: `Multiple -> MixIn -> Base`

Base ctors calls can be explicit, otherwise default ctor is called

Put base ctor calls before initialization of members
#code(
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

Member variables can have a default value assigned, initializer list still overrides those
values.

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

=== Default constructors

Default ctor is implicitly available if no other explicit ctor is
declared.
(Re-)implementing default behavior can be avoided
by defaulting: ```cpp Ctor() = default;```.
Removing can be done by explicitly marking as
private or deleting: ```cpp Ctor() = delete;```

Possible for:
Default constructor and destructor, Copy/move constructor, Copy/move assignment operator

=== Delegating constructors

Constructors can call other constructors. For that the constructor call has to
be in the member initializer list.

#exbox(
  ```cpp
  class Date {
    Date(Year year, Month month, Day day);
    Date(int year, int month, int day);
  };
  Date::Date(int year, int month, int day)
    : Date{Year(year), Month(month), Day(day)} { }
  ```,
)

=== Member functions

Implicit ```cpp this``` *pointer* is available in the scope of a member
function. If a member function is ```cpp const``` then it must not modify members and can
only call ```cpp const``` member functions.

Static member functions cannot be ```cpp const``` and have no ```cpp this```
object. No ```cpp static``` keyword is needed in implementation, only in
declaration. Call with `<classname>::<member>()`

#exbox[
  ```cpp
  class Date {
    static auto isLeapYear(int year) -> bool;
  };
  Date::isLeapYear(2022);
  ```
]

=== Static member variables

Similar to static member functions.
```cpp static const``` member can be initialized directly.

#exbox[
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

Custom operators can be overloaded for user-defined types
```
auto operator op(<parameters>) -> <returntype>
<returntype> operator op(<parameters>)
```

Overloadable operators:
#grid(
  columns: 10,
  `+`, `-`, `*`, `/`, `%`, `^`, `&`, `|`, `~`, `!`,
  `,`, `=`, `<`, `>`, `<=`, `>=`,

  `++`, `--`, `<<`, `>>`, `==`, `!=`, `&&`, `||`, `+=`, `-=`,
  `/=`, `%=`, `^=`, `&=`, `|=`, `*=`,

  `<<=`, `>>=`, `[]`, `()`, `->`, `->*`, `new`, `new[]`, `delete`, `delete[]`,
  `<=>`,
)
Non-Overloadable operators: #box(stack(dir: ltr, spacing: .5em, `::`, `.*`, `.`, `?:`))

The three-way-comparison operator `<=>` can be
implemented to provide all relational (`<, >, <=, >=`) comparisons at once.

#exbox[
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
auto operator++(T&) -> T;       // prefix
auto operator++(T&, int) -> T;  // postfix
```
```cpp int``` signifies postfix and doesn't change, even if the type the
operator is being overloaded for is something else.

=== Defaulting comparison Operators

Compiler can generate the three-way-comparison operator by defaulting it.
It compares the members in declaration order and implicitly generates the
equality operator as well.
```cpp
class Date {
  int year, month, day;
public:
  auto operator<=>(Date const& r) const = default;
};
```
Works for equality ```cpp ==``` and inequality ```cpp !=``` as well.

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

Output operator must be a free function (as for ```cpp std::istream```)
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

inline auto operator<<(std::ostream& os,
      Date const& date) -> std::ostream& {
  date.print(os);
  return os;
}
```]

= Namespaces

#todo[shorten from here on
]

Scopes for grouping and preventing name clashes, can only be defined outside of
classes and functions. Global `::` prefix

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
only used in source files (`*.cpp`). Compiler chooses a unique internal
identifier for the anonymous namespace.

== Name resolution

Import name into current scope: ```cpp using std::string;``` \
Alias: ```cpp using str = std::string;``` \
Importing *all* namespaces (pollution): ```cpp using namespace std;```

=== Argument Dependent Lookup (ADL)

When compiler encounters an unqualified
function or operator call with an argument of a user-defined type it looks into
the namespace in which that type is defined to resolve the call.

Unqualified operator calls don't allow explicit namespace qualification. E.g.
#{
  show "calendar::<<": underline.with(stroke: errwave) // "
  ``` std::cout calendar::<< birthday; ```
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

=== More ADL Issues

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

Unless set explicitly, values start with 0 and increase by 1.

#exbox[```cpp
enum FileType {
  rs = 1,    cpp,         c, js,
  rust = rs, c_plus_plus,    bloat = js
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
enum class LaunchPolicy : unsigned char {
  sync=1, async=2, gpu=4, process=8, none=0
}
```]

= User-Defined Literals

#todo[is this even relevant]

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

All containers have the same/a similar basic interface

#table(
  columns: 2,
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
- equality compared if of same type and their elements are comparable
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
  columns: 3,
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

Stores elements in sorted order (ascending by default).
Iteration walks over the elements in order, keys cannot be modified through
them.
Use member functions for ```cpp .find()``` and ```cpp .count()``` for
performance reasons; they use Tree-search instead of sequential search.

```cpp
#include <map>
std::map<char, size_t> vowels{
  {'a', 3}, {'e', 8}, {'i', 5}, {'o', 4}, {'u', 2}, {'y', 1}
};
```

Stores key-value pairs in sorted order (Sorted by key in ascending order).
Iterators access ```cpp std::pair<key, value>```. Use ```cpp .first``` for key
and ```cpp .second``` for value.

The indexing operator ```cpp []``` inserts a new entry automatically if key is
not present! It returns the value by reference, which allows
modification.

```cpp
#include <set>
#include <map>
std::multiset<char> letters{'a', 'a', 'c', 'c', 'f'};
std::multimap<int, char> cletters{
  {1, 'a'}, {1, 'c'}, {2, 'a'}, {2, 'c'}, {2, 'f'}
};
```

Multiple equivalent keys allowed, use ```cpp equal_range()``` or
```cpp lower_bound()``` / ```cpp upper_bound()``` member functions/algorithms to
find boundaries of equivalent keys.

=== Hashed Containers

```cpp
#include <unordered_set>
std::unordered_set<char> vowels{'a', 'e', 'i', 'o'};
```

Have more efficient lookup and no sorting.
```cpp
#include <unordered_map>
std::unordered_set<std::string, int> words{
  {"theanswer", 42}, {"h4x0r", 1337}, {"nice", 69}
};
```
Almost equivalent to ```cpp std::map``` except for the lack of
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

Some algorithms only work with powerful iterators, e.g. ```cpp std::sort()```
requires a pair of random access iterators. Some algorithms can be implemented better with more powerful
iterators E.g. ```cpp std::advance()``` or ```cpp std::distance()```.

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

```cpp
#include <iterator>;
std::distance(start, goal);
```

Counts the number of "hops" iterator start must make until it reaches goal.
Efficient for random access iterators.


```cpp
#include <iterator>;
std::advance(iter, n);
```

It lets ```cpp iter``` "hop" ```cpp n``` times. Efficient for random access
iterators. It also allows
negative ```cpp n``` for bidirectional iterators.

```cpp
#include <iterator>;
std::next(iter);
```

Default step of size 1, makes a copy of the
argument, which can also be a temporary.
```cpp std::advance``` requires a step, modifies the argument
iterator and returns void.

= STL Algorithms

```cpp #include <algorithm>``` provides filling, finding, transformation

```cpp #include <numeric>``` provides generic numeric functions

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

== C++ Functor

A functor is a class that provides a call operator: ```cpp operator()```

== Predicates

A function or a lambda returning bool (or a type convertible to bool).

Unary: ```cpp auto is_odd = [](auto i) -> bool {return i % 2;};```

Binary: ```cpp auto divides = [](auto i, auto j) -> bool {return !(i % j);};```

== Standard Functor Template Classes

```cpp #include <functional>```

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
    columns: (auto, 1fr, auto, 1fr, auto, 3fr),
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

= Templates

== Function Templates

Templates provide compile-time polymorphism.
On template instantiation the compiler
- resolves the function template
- figures out the template argument(s)
- instantiates the template for the arguments
- checks the types for correct usage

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
parameter (Duck-typing).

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
The compiler then throws an error.
```cpp
template <typename T>
auto min(T left, T right) -> T {
  return left < right ? left : right;
}
min(2, 1.0); // error
```

The solution would be to specify the type explicitly ```cpp min<double>(2, 1.0)```
or pass boths arguments as the same type ```cpp min(2.0, 1.0)```.

=== Variadics

The pattern (example: ```cpp rest```) must contain at least one pack parameter.
An expansion is a coma-separated list of instances of the pattern.
In an instance of the pattern (for each argument) the parameter pack name is
replaced by an argument of the pack.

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

=== Defaults

Defaults to template parameters can be provided using an equal ```cpp =``` sign.
#exbox(```cpp
template <typename T, typename Compare = std::less<T>>
struct IndexableSet : std::set<T, Compare> {
  using std::set<T, Compare>::set;
}
```)

#todo[summary gotchas]

== Class Templates

Compile-time polymorphism.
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

Aliases, variables, etc. can be templated as well.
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
Which won't work, because SStandard containers usually take more than just the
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

= Dynamic Heap Memory Management

== Heap Memory Management

/ Resource Acquisition Is Initialization (RAII) Idiom:
  - Allocation in the constructor
  - Deallocation in the destructor
  - Use RAII wrapper as value in local scope
  - Destructor will be called when the scoped is exited (```cpp }```,
    ```cpp return``` or exception)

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

A ```cpp std::unique_ptr``` storing the address of the deleter function/lambda
has an extra pointer and thus is twice the size. Better provide a deleter type
as template argument, which implies no space overhead.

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
  highlights: ((line: 6, start: 5, end: 99),),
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

Reminder: Sequence is important!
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

= Initialization and aggregates

{ } is preferrable, since it works in more cases than ( )

== Aggregate types

- Can have other types as public base classes
- Can have member variables and functions
- *Must not* have virtual member functions
- *Must not* have user-declared or inherited constructors
- *Must not* have protected or private direct non-static data members
- No invariant that must be established

=== Default initialization

```cpp
int default_initialized;
```

- Static variables are zero initialized first, then their type's default constructor is called.
- Errors if the type cannot be default constructed.
- Non static integral/floating point variables are uninitialized
- Class type vars are constructed using default constructor
- Member variables not in a ctor-init-list follow the same rules
- Arrays initialize all their elements accordingly
- Reading an uninitialized value incurs undefined behavior
- Does not work for references, they must refer to valid value
- Does not necessarily work with ```cpp const```, for the same reason

=== Value initialization

```cpp
int value_initialized{};
```

With empty ( ) or { }, invokes default constructor for class types

=== Direct initialization

```cpp
int directly_initialized{42};
```
Non-empty ( ) or { }.
For a class type, { } use the separate rules of list-initialization.
#todo[shorten, generalize these cursed parsing rules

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
]

=== Copy initialization

```cpp
int copy_initialized = 42;
```
Initialization using ```cpp =```

- If the object has class type and RHS has the same type
  - If RHS is a temporary, the object is constructed "in-place"
  - Otherwise, the copy constructor is invoked
- Otherwise, a suitable conversion sequence is searched for

Also applies to return statements and throw/catch.

=== List initialization

Uses non-empty { }
/ Direct List Initialization: ```cpp std::string direct{"CPl"}; ```
/ Copy List Initialization: ```cpp std::string copy = {"CPl"}; ```

+ Select suitable ctor taking ```cpp initializer_list``` if exists
+ Otherwise, a suitable constructor is searched

=== Aggregate initialization

Special case of List Initialization:
If type is aggregate, members/base classes are initialized from
the initializers in the list.
- More elements than members (or bases) $=>$ error.
- Less elements than members (or bases) $=>$
  - Use member initializer if the skipped members have one
  - Otherwise, they are initialized from empty lists
