#import "../lib.typ": *
#import "./info.typ": info

#let (
  add-note,
  add-answer-note,
  deftbl,
  defbox,
  exbox,
) = tanki-utils(gen-id(info.module))

= HyperText Markup Language (HTML)

Structures the contents of a document, defines *what* is content and not *how*
it looks.

`<head>` contains metadata, `<body>` contains the content.

#exbox(```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <link rel="icon" href="ost-favicon-32x32.png">
  <title>Hello World</title>
</head>
<body>
  <h1>Hello World</h1>
  <p>9/11 was an inside job</p>
</body>
</html>
```)

The required elements for a valid HTML Document are:
- ```html <!DOCTYPE html>```
- ```html <html>```
- ```html <head>```
- ```html <title>```
- ```html <body>```

== Content categories

Most HTML elements are a member of one or more content categories. The content
categories are used to define the content model of elements, in other words,
what each element can take as descendants.

#{
  let node = node.with(inset: 1em)
  align(center, diagram(
    node(
      enclose: ((-1, 0), <h>, <s>, <p>, <e>, <i>),
      shape: fletcher.shapes.pill,
      name: <f>,
      inset: 2em,
    ),
    node((1, 1), stroke: none, box(fill: colors.bg)[Flow]),
    node((2, 2), shape: fletcher.shapes.pill, name: <h>, box(
      fill: colors.bg,
    )[Heading]),
    node((2, 3.5), shape: fletcher.shapes.pill, name: <s>, box(
      fill: colors.bg,
    )[Sectioning]),
    node(
      (0.5, 2),
      shape: fletcher.shapes.pill,
      name: <e>,
      box(fill: colors.bg)[Embedded],
      inset: 1.5em,
    ),
    node(
      enclose: (<e>, (-.5, 5), (1.25, 5)),
      shape: fletcher.shapes.pill,
      name: <p>,
      box(fill: colors.bg)[Phrasing],
    ),
    node((-.75, 4), width: 10em, shape: fletcher.shapes.pill, name: <m>, box(
      fill: colors.bg,
    )[Metadata]),
    node((-.25, 1.5), shape: fletcher.shapes.pill, name: <i>, inset: 1.5em, box(
      fill: colors.bg,
    )[Interactive]),
  ))
}

/ Metadata: Elements belonging to the metadata content category modify the
  presentation or the behavior of the rest of the document, set up links to
  other documents, or convey other out-of-band information. \
  E.g. ```html <base>``` ```html <meta>``` ```html <title>``` ```html <link>``` ```html <script>``` ```html <style>```
/ Flow: Flow content is a broad category that encompasses most elements that can
  go inside the ```html <body>``` element, including heading elements, sectioning
  elements, phrasing elements, embedding elements, interactive elements, and
  form-related elements. \
  E.g. ```html <a>``` ```html <article>``` ```html <aside>``` ```html <br>``` ```html <button>``` ```html <div>``` ```html <p>```
/ Sectioning: Creates a section in the current outline defining the scope of
  ```html <header>``` and ```html <footer>``` elements. \
  E.g. ```html <article>``` ```html <aside>``` ```html <nav>``` ```html <section>```
/ Heading: Defines the title of a section. \
  E.g. ```html <h1>``` ```html <h2>``` ```html <h6>``` ```html <hgroup>```
/ Phrasing: Refers to the text and the markup within a document. Sequences of
  phrasing content make up paragraphs. \
  E.g. ```html <b>``` ```html <br>``` ```html <button>``` ```html <sub>```
/ Embedded: Imports another resource or inserts content from another markup
  language or namespace into the document. \
  E.g. ```html <a>``` ```html <area>``` ```html <del>``` ```html <ins>```
/ Interactive: Includes elements that are specifically designed for user
  interaction. \
  E.g. ```html <button>``` ```html <iframe>``` ```html <label>``` ```html <select>``` ```html <textarea>```

#todo[palpable content]

== Semantic elements

#context {
  let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
    height: 3em,
    width: if is-cs.get() { 5em } else { 8em },
  )
  set par(justify: false)
  let decide = if is-cs.get() {
    (p, t) => decide(p, box(width: 7em, t), width: 7em, height: 4em)
  } else { decide.with(height: 4em) }
  align(center, diagram(
    spacing: if is-cs.get() { (3.5em, 3em) } else { (5em, 4em) },
    start((1, 0), [Start]),
    next(),
    decide((1, 1), [Is it a major navigation block?]),
    yes((0, 1)),
    no(),
    decide((1, 2), [Does it make sense alone?]),
    yes((0, 2)),
    no(),
    decide((1, 3), box(
      width: 10em,
    )[#cs-doc[Required][Is it required] to understand the curr. content?]),
    yes((0, 3)),
    no(bend: -20deg),
    decide((2, 3), [Could you move it to an appendix?]),
    yes((3, 3)),
    no(),
    decide((2, 2), [Is it logical to add a heading?]),
    yes((3, 2)),
    no(),
    decide((2, 1), [Does it have semantics?]),
    yes((3, 1)),
    no((2, 0)),

    end((0, 1), [`<nav>`]),
    end((0, 2), [`<article>`]),
    end((0, 3), [`<aside>`]),
    end((3, 3), [`<figure>`]),
    end((3, 2), [`<section>`]),
    end((3, 1), [#cs-doc[Appropr.][Appropriate] element]),
    end((2, 0), [`<div>`]),
  ))
}

=== Webpage structure

#context block(breakable: false, grid(
  columns: (3fr, 1fr),
  rows: if is-cs.get() { { (2em, 1.5em, 3em, 1.5em) } } else {
    (4em, 3em, 8em, 3em)
  },
  align: center + horizon,
  gutter: 0pt,
  inset: 1em,
  grid.cell(colspan: 2, fill: colors-l.darkblue)[`<header>`],
  grid.cell(colspan: 2, fill: colors-l.purple)[`<nav>`],
  grid.cell(fill: colors-l.red)[`<main>`],
  grid.cell(fill: colors-l.green)[`<aside>`],
  grid.cell(colspan: 2, fill: colors-l.orange)[`<footer>`],
))

=== h\*

`<h1>` should only appear once on the website.

=== article

A self-contained part of the document which is independently placed or should be
reused.

#exbox(```html
<article>
  <section id="introduction">
    <p>JS was a mistake</p>
  </section>
  <section id="content">
    <!-- very long rant -->
  </section>
  <section id="summary">
    <p>JS was a mistake</p>
  </section>
</article>
```)

=== section

General separation and grouping of content.

=== img

`alt` attribute's value should provide a clear and concise text replacement for
the image's content. It should not describe the presence of the image itself or
the file name of the image. The `alt` attribute *must be specified*.

If the image is of decorative nature only, one must still set `alt`, although
empty: `alt=""`

== Void elements

A void element is an element in HTML that cannot have any child nodes (i.e.,
nested elements or text nodes). Void elements only have a start tag; end tags
must not be specified for void elements.

```html <area> <base> <br> <col> <embed> <hr> <img> <input> <link> <meta> <param> <source> <track> <wbr>```

= Cascading Style Sheets (CSS)

A simple mechanism for adding style (e.g., fonts, colors, spacing) to Web
documents.

/ Inline: ```html <p style="color: red;">Text</p>``` #h(1fr) (Discouraged)
/ Inside of HTML: ```html <head><style> p { color: red; } </style></head>```
  #h(1fr) (For small documents)
/ External file: ```html <link rel="stylesheet" href="styles.css">``` #h(1fr)
  (Standard)

== Selectors

/ Class: ```css .classname``` reusable for multiple elements
/ ID: ```css #idname``` for unique, single element
/ Pseudo-class: Prefixed with a colon (`:`), allow the selection of elements
  based on state information that is not contained in the document tree.
/ Pseudo-element: Prefixed with two colons (`::`), represent entities that are
  not included in HTML. For example, the simple ```css ::marker``` selector
  selects list item bullets, and the compound selector ```css p::first-line```
  matches the first line of all ```html <p>``` elements.
/ Universal: The CSS universal selector (`*`) matches elements of any type.
/ Nesting: The CSS `&` nesting selector explicitly states the relationship
  between parent and child rules when using CSS nesting.
  ```css
  parentRule {
    & childRule { }
  }
  ```
/ Attribute: The CSS #link(
    "https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Selectors/Attribute_selectors#syntax",
    "attribute selector",
  ) matches elements based on the element having a given attribute explicitly
  set, with options for defining an attribute value or substring value match.
  ```css
  a[href*="example"] {
    font-size: 2em;
  }
  ```

=== Combinators

/ Descendant combinator: The descendant combinator, denoted with one or more
  spaces, selects nodes that are descendants of the first element.
/ Child combinator: The child combinator is more specific than the descendant
  combinator. Denoted with the greater than character (`>`), the child
  combinator selects nodes that are direct children of the first element.
/ Subsequent-sibling combinator: The subsequent-sibling combinator, denoted with
  a tilde (`~`), selects siblings. Given `A ~ B`, all elements matching `B` will
  be selected if they are preceded by `A`, provided both `A` and `B` share the
  same parent.
/ Next-sibling combinator: The next-sibling combinator, denoted by the plus
  symbol (`+`), is similar to the subsequent-sibling. However, given `A + B`, it
  only matches `B` if `B` is *immediately* preceded by `A`, with both sharing
  the same parent.
/ Column combinator: There is also a column combinator, denoted by two pipe
  characters (`||`), which, when supported, selects nodes that belong to a
  column.
/ Namespace separator: The namespace separator is another combinator that is
  generally used in conjunction with the `@namespace` at-rule. This combinator
  is denoted by a single pipe character (`|`). It enables limiting type
  selectors and the universal selector to a specific namespace.

=== Specificity

+ ```css !important```
+ ```html style=""``` Attribute
+ (1) ID-Selectors
+ (2) Class-Selectors, Pseudoclasses (eg. ```css :hover```) and Attributes
  (```css [...=...]```)
+ (3) Type-Selectors and Pseudoelements (eg. ```css ::first-line```)

#exbox([```css
  div.help > div#nested a:hover::before { }
  ```
  Specificity: 124 \
  1 id, 2 (pseudo-)classes, 4 (pseudo-)elements)
])

#exbox[
  ```html <div id="div-1" class="recent significant good-to-go">1</div>```
  ```css
  .recent // overrides others
  ```
]

== Box-Model

#context [
  #let sp = if is-cs.get() { .5em } else { 1em }
  #let outpad(name, color, body) = {
    block(fill: color, inset: sp, align(center + horizon, {
      raw(lang: "css", name + "-top")
      if is-cs.get() { v(-1em) }
      stack(
        dir: ltr,
        spacing: sp,
        rotate(-90deg, reflow: true, raw(lang: "css", name + "-left")),
        body,
        rotate(-90deg, reflow: true, raw(lang: "css", name + "-right")),
      )
      if is-cs.get() { v(-1em) }
      raw(lang: "css", name + "-bottom")
    }))
  }

  #align(center, block(breakable: false, outpad(
    "margin",
    colors-l.orange,
    outpad(
      "border",
      colors-l.black,
      outpad(
        "padding",
        colors-l.purple,
        {
          show math.equation: set text(font: "new computer modern math")
          block(fill: colors-l.darkblue, inset: sp, grid(
            columns: (sp * 4, sp * 4),
            rows: (sp * 4, sp * 4),
            grid.cell(
              colspan: 2,
              $ stretch(size: #(sp * 11), <->)^#{ ```css width``` } $,
            ),
            place(dx: sp * 1.5, dy: -sp * 2.5, rotate(
              -90deg,
              reflow: true,
              $ stretch(size: #(sp * 11), <->)^#{ ```css height``` } $,
            )),

            [Content],
          ))
        },
      ),
    ),
  )))
]

== Display

#deftbl(
  [Block (```css p, h1, ul```)],
  [Vertical alignment, width fills parent, height from content],
  [Inline (```css a, strong```)],
  [Horizontal alignment, width and height from content,
    ```css left/right margin/padding``` allowed, not ```css top/bottom```],
  [Inline-Block],
  [Flows like inline, but ```css width/height margin/padding``` all allowed],
)

```css display: none; ``` Element isn't visible and doesn't take any space
```css visibility: hidden; ``` Element isn't visible but does use space

=== Flexbox
#todo[]

#link("flexbox.help")

= JavaScript (JS)

#context no-cs[#link(
  "https://www.destroyallsoftware.com/talks/the-birth-and-death-of-javascript",
  "why did you do this to us, brendan eich",
)]

== Atomic language constructs

=== Values and types

JS is dynamically typed (help) and doesn't have constant values. It only has
non-reassigneable namespaces when using ```js const```. Using ```js let``` you
declare a reassigneable variable and using ```js var``` is a crime against
humanity.

String interpolation:
```js
let answer = 42;
console.log(`The answer is ${answer}`);
```

=== Functions

Functions are hoisted to the top. A function wihout an explicit return returns
```js undefined```.

```js
function printName(name) {
  console.log(name);
}
```

Lambda functions
```js
((a, b) => console.log(a + b == 5))(2, 3)
```

Default parameters
```JavaScript
function formatAmount(amount, currency = "CHF") {
  return `${currency} ${(amount / 100).toFixed(2)}`;
}
```

=== Objects

```js
let obj = {
  key1: 69,
  key2: "nice",
};

let arr = [ obj, 1, "cursed" ];
```

=== this

The ```js this``` keyword refers to the context where a piece of code, such as a function's body,
is supposed to run. Most typically it refers to the object that the method is attached to.

The value of ```js this``` in JavaScript depends on how a function is invoked (runtime binding), not how it is defined.
which is why the same function can have different ```js this```
references in different objects. Arrow functions have no ```js this```.

#context no-cs[See @context.]

=== The worst concept ever invented in cs history

```js undefined```
- Variable not declared (e.g., ```js typeof x```)
- Variable declared but not initialized (e.g., ```js let a```)
- Missing arguments and nonexistent properties (e.g., ```js obj.missing```)
- Functions without a ```js return``` statement return ```js undefined``` (e.g., ```js console.log()```)

```js null```
- An intentional placeholder for "no object/value" (e.g., ```js let amount = null```)
- A return value meaning "not found" (e.g., ```js getUserById()``` → ```js null```)

Practical tips
- Use ```js null``` for "intentionally absent" (e.g., an explicitly missing value; ignore the default).
- Use ```js undefined``` for "not set" (e.g., uninitialized, optional, no return value; use the default).
- ```js null == undefined``` $->$ ```js true```
- ```js typeof undefined``` $->$ ```js "undefined"```
- ```js typeof null``` $->$ ```js "object"```


```js
let u = [{ name: "Michael", birthday: "19.05.1985" }];
console.log(u.update(0, {birthday: "19.05.1986"}));
// { name: 'Michael', birthday: '19.05.1986' }
console.log(u.update(0, {name : undefined, birthday: "19.05.1986"}));
// { name: 'Michael', birthday: '19.05.1986' }
console.log(u.update(0, {name : null, birthday: "19.05.1986"}));
// { name: null, birthday: '19.05.1986' }
```

=== ES Modules

A module is a file with its own scope. You can export functions and values to
other modules using ```js export``` and import them using ```js import```.

```js
// validation.js
export function validateInput(input) {
  // ...
}

// main.js
import { validateInput } from "./validation.js";
```

A module can be used in the browser using ```html type="module"```. The modules
referenced in that module will be recursively loaded as well. Modules behave the
same way as ```html defer```, being executed after the HTML.

```html
<head>
  <meta charset="UTF-8">
  <title>Modules</title>
  <script type="module" src="main.js"></script>
</head>
```

== The benefits of weak typing /s

#context no-cs[js devs be seething rn]

=== Equality

#link(
  "https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Equality_comparisons_and_sameness",
  "Equality in js",
) is weird. Double equals (```js ==```) will perform a type conversion when comparing
two things, and will handle ```js NaN```, ```js -0```, and ```js +0``` specially
to conform to IEEE 754 (so ```js NaN != NaN```, and ```js -0 == +0```). It isn't
even transitive. Triple
equals (```js ===```) will do the same comparison as double equals (including the
special handling for ```js NaN```, ```js -0```, and ```js +0```) but without
type conversion; if the types differ, ```js false``` is returned.

=== Operators

If one operand of `+` is ```js typeof x === "string"``` then it will convert the other
operand into a string as well. Otherwise both operands will coalesce into
```js Number```.

Other operators  (`-, *, /, %`) will convert both operands into ```js Number```.

Evaluation happens in the order of PEMDAS and from left to right.

=== Numbers

#table(
  columns: (auto, auto, 1fr),
  [Expression], [Value], [Description],
  ```js Number("1.2ab")```, ```js NaN```, [The whole string must be a number],
  ```js Number("")```, ```js 0```, [Empty string is converted to `0`],
  ```js Number("1,5")```, ```js NaN```, [A comma is not a decimal point],
  ```js parseFloat("1.2ab")```,
  ```js 1.2```,
  [Float is read up until invalid input],

  ```js parseInt("1.2ab")```, ```js 1```, [Int is read up until invalid input],
)

==== Not a Number (NaN)

```js
const div0 = 0 / 0;
div0;                 // NaN
typeof div0;          // number
div0 === NaN;         // false
Number.isNaN(div0);   // true
const inf = 3 / 0;    // Infinity
typeof inf;           // number
```

==== Floating point

```js number``` is a 64-Bit IEEE 754 floating point number and thus has the
usual floating point shenanigans.

Comparing floats can be done in the following ways
```js
0.1 + 0.2;                                  // 0.30000000000000004
0.1 + 0.2 === 0.3;                          // false
0.3;                                        // 0.3
const sum = Math.round(0.1 * 100) + Math.round(0.2 * 100);
sum;                                        // 30
sum === Math.round(0.3 * 100)               // true
Math.abs(0.1 + 0.2 - 0.3) < Number.EPSILON  // true
```

=== Booleans

```js ""```, ```js NaN```, ```js null```, ```js undefined``` and ```js 0``` are all falsy. You shouldn't compare using implicit
boolean conversion or using weak equality (```js ==```). Truthy values are e.g. ```js "0"```, ```js "false"```, ```js []```, and ```js {}``` which might all lead to bugs. Use strict equality ```js ===```.

== Scopes

A scope is created by a:
- Function
- Block (ignored by ```js var```)
- Modules / Classes

```html <script>``` tags do *not* create a scope.

Multiple declarations of ```js var``` or ```js function``` mean the later declaration overrides the earlier one.
Multiple declarations of ```js let```, ```js const```, or ```js class``` result in a syntax error.

=== Global namespace pollution

skill issue (just use modules)

== Classes

```js
class Clock {                         // define class
  #timer                              // private field
  currentTime                         // field (optional)
  constructor(currenTime = new Date()) {
    this.currentTime = currenTime;    // create or set property
  }
  start() {                           // method
    this.#timer = setTimeout(() => {
      this.currentTime = new Date();
    }, 1000);
  }
  // ...
  get time() {                        // getter
    return this.currentTime;
  }
  set time(newTime) {                 // setter
    return this.currentTime = newTime;
  }
}
const clock = new Clock();            // create instance

class AlarmClock extends Clock {      //  inheritance
  #timer
  constructor() {
    super();                          // super call
  }
  registerAlarm(time, callback) {     // method
    // ...
  }
  set time(value) {
    this.#clearTimer();
    super.time = value;               // super call
  }
  #clearTimer() {
    if (!this.#timer) return;
    clearTimeout(this.#timer);
    this.#timer = null;
  }
}
console.log(new AlarmClock() instanceof AlarmClock); // true
console.log(new AlarmClock() instanceof Clock); // true
```

- ```js instanceof```: Checks whether an object is an instance of a class.
- ```js super```: Accesses the parent class.

== Context <context>

```js this``` refers to the current context. Depending on how a function is called, ```js this``` refers to a different value:

- If a function is called as an object’s method, ```js this``` refers to that object.
  Example: ```js object.foo();```
- If an unbound function is called, ```js this``` refers to the global object, or to ```js undefined``` in strict mode.
  Example: ```js foo();```
- If a function is called with ```js new```, ```js this``` refers to the newly created object.
  Example: ```js new Foo();``` \
  Note: Since the introduction of the ```js class``` keyword, this is no longer necessary!
- The context can be explicitly set with ```js apply()``` or ```js call()```.
  ```js
  sayHi.call(user);   // Mia
  sayHi.apply(user);  // Mia
  ```
- The context can be explicitly bound with ```js bind()```.
  ```js
  const boundFoo = foo.bind({counter: 11});
  boundFoo();
  ```

=== Arrow Functions

- Arrow functions capture ```js this``` from the current execution context when they are created.
- ```js apply()``` and ```js call()``` no longer work to set ```js this```.
- They can be used in classes to "bind" methods.
  Drawbacks: Object-oriented concepts such as method overriding may not work properly, and there may be performance costs.

```js
this.name = "Bob";
console.log(this)               // this from current execution context
const test = () => {
  console.log("2", this.name);  // this is fixed
}
const dummy1 = {
  name: "Lea",
  test: test
};
dummy1.test();                  // Bob
```

=== Event Handlers

In an event handler, ```js this``` is automatically set to ```js event.currentTarget```.

=== Gotchas

```js
class Person {
  constructor(name) { this.name = name; }
  wakeUp() { console.log(`${this.name} is awake!`); }
}
class Alarm  {
  registerAlarm(callback) {
    setTimeout(() => { callback(); }, 1000);
  }
}
const person = new Person("Michael");
const alarm = new Alarm();
alarm.registerAlarm(person.wakeUp);
// Cannot read property 'name' of undefined

// Solution:
// 1: Keep context:
alarm.registerAlarm(() => person.wakeUp());
alarm.registerAlarm(person.wakeUp.bind(person));
// 2: Use arrow functions
class Person2 {
  constructor(name) { this.name = name; }
  wakeUp = () => { console.log(`${this.name} is awake!`); }
}
```

== Other language features

The only good thing about js is the syntactic sugar.

=== Spread

Shallow on object ops

```js
const listA = [1, 2, 3], listB = [4, 5, 6];
const listAB = [...listA, ...listB]; // [ 1, 2, 3, 4, 5, 6 ]
const objA = {first: "Michael"}, objB = {last: "Gfeller"};
const objAB = {...objA, ...objB};    // {first: 'Michael', last: 'Gfeller'}
const sum = (a, b, c) => a + b + c;
console.log(sum(...listA));          // 6
```

=== Destructuring

```js
const [a, b] = [10, 20];        // array destructuring
const {c, d} = {c: 10, d: 20};  // object destructuring
function print({message}) {     // object destructuring
  console.log(message);
}
function printWithDefaults({message = "message"} = {}) {
  console.log(message);
}
```

=== Nullish coalescing operator

```js ??``` returns its right-hand side operand when its left-hand side operand is
```js null``` or ```js undefined```, and otherwise returns its left-hand side operand.
```js
console.log(null ?? 'default'); // default
console.log(0 ?? 42);           // 0
```
The nullish coalescing operator can be seen as a special case of the logical OR
(```js ||```) operator. The latter returns the right-hand side operand if the
left operand is any falsy value.
```js
console.log(0 || 42);           // 42
```

=== Optional chaining

Accesses an object's property or calls a function. If the object accessed or
function called using this operator is ```js null``` or ```js undefined```,
the expression short circuits and evaluates to ```js undefined``` instead of throwing an error.

```js
const adventurer = {
  name: 'Alice',
  cat: { name: 'Dinah' }
};
const dogName = adventurer.dog?.name; // undefined
```

== Shim / Polyfill

Because js wasn't messy enough on its own: A polyfill is a shim for a browser
API.

= Document Object Model (DOM)

The DOM (Document Object Model) is an API that represents an HTML document as a
tree structure, where each part (like elements and text) is a node.

== Lifecycle

DOMContentLoaded $->$ load $->$ beforeunload $->$ unload

The `DOMContentLoaded` event is fired when the HTML document has been fully
loaded and parsed, without waiting for stylesheets, images, and subframes to
finish loading.

The `load` event is fired when the whole page, including all dependent resources
such as stylesheets and images, has loaded.

The `beforeunload` event is fired when the window, the document, and its
resources are about to be unloaded.

The `unload` event on `window` triggers when the user is finally leaving, in the
handler we can only do simple things that do not involve delays or asking a
user. Because of that limitation, it’s rarely used.


== DOM-Tree

The HTML Document is represented as a tree in the DOM. It offers an API for HTML
Documents which provide functions to query the structure and its nodes, CRUD'ing
them, registering event-handlers etc.

=== Nodes

The DOM Node interface is an abstract base class upon which many other DOM API
objects are based, thus letting those object types be used similarly and often
interchangeably. All objects that implement Node functionality are based on one
of its subclasses. Most notable are `Document`, `Element`, and
`DocumentFragment`.

In addition, every kind of DOM node is represented by an interface based on
Node. These include Attr, CharacterData (which `Text`, `Comment`, `CDATASection`
and `ProcessingInstruction` are all based on), and `DocumentType`.

== Actions

=== Selection

```js
document.querySelector("h2");     // returns first matching element
document.querySelectorAll("h2");  // returns all matching elements
```

=== Navigation

```js
node.parentElement
node.childNodes
node.children
node.firstChild
node.firstElementChild
node.nextSibling
node.nextElementSibling
```

=== Manipulation

==== CSS classList

#exbox(```js
element.classList     // a DOMTokenList

// use the classList API to remove and add classes
element.classList.remove("foo");
element.classList.add("another-class");

// if visible is set remove it, otherwise add it
element.classList.toggle("visible");

// add/remove visible, depending on test conditional, i less than 10
element.classList.toggle("visible", i < 10);

// add or remove multiple classes
element.classList.add("foo", "bar", "baz");
element.classList.remove("foo", "bar", "baz");

// replace class "foo" with class "bar"
element.classList.replace("foo", "bar");
```)

==== Contents

`innerHTML`, `innerText`, and `textContent` are properties of the DOM Nodes.
They allow you to read and update the content of HTML elements.

/ innerHTML: reads both the HTML markup and the text content of the element.
  This means when you use it to set the content of elements, you can include
  HTML tags, and the browser will render them correctly.
/ innerText: returns the text as it appears on screen. It ignores HTML tags
/ textContent: also ignores all HTML tags and returns only the text. While
  `innerText` reads text as it is rendered on screen, textContent reads text as
  it is in the markup. It also returns all text, whether it's rendered on screen
  or not

=== Creation

/ createElement(): This method of the Document interface creates a new
  `HTMLElement` that has the specified `localName` (type of node). If
  `localName` isn't recognized, the method creates an `HTMLUnknownElement`.
/ createTextNode(): Creates a new Text node. This method can be used to escape
  HTML characters.
/ createDocumentFragment(): Creates a new empty `DocumentFragment` into which
  DOM nodes can be added to build an offscreen DOM tree.

#exbox(```js
const element = document.getElementById("elem");
const fragment = document.createDocumentFragment();
const browsers = ["Firefox", "Chrome", "Opera", "Safari"];

browsers.forEach((browser) => {
  const li = document.createElement("li");
  li.textContent = browser;
  fragment.appendChild(li);
});

element.appendChild(fragment);
```)

==== insertAdjacentHTML

Use this method if you want to provide XSS attack surface.

#exbox(```js
let container = document.querySelector("#container");
let newHTMLCode = "<p>igrok</p>";
container.insertAdjacentHTML("beforeend", newHTMLCode);
```)

`position` can be one of the following:
/ beforebegin: Before the element. Only valid if the element is in the DOM tree
  and has a parent element.
/ afterbegin: Just inside the element, before its first child.
/ beforeend: Just inside the element, after its last child.
/ afterend: After the element. Only valid if the element is in the DOM tree and
  has a parent element.

== Events

Objects that can fire events have an `addEventListener()` method.

#exbox(```js
let handleClick = e => console.log(`Clicked on ${e.target}`)
element.addEventListener("click", handleClick);
element.removeEventListener("click", handleClick);
```)

/ e.preventDefault(): prevents the browser from executing the default behavior of
  the selected element
/ e.stopPropagation(): prevent the parent element from accessing the event (stop
  bubbling)

=== Event-Bubbling

What happens when you add an event listener to a parent element, and the user
clicks the child element.

/ e.target: refers to the element on which the event was initially fired
/ e.currentTarget: refers to the element to which this event handler has been
  attached
#grid(
  columns: 2,
  [
    Events have 3 stages

    + Capture-Phase
      - Event walks DOM-tree from root to leaf
      - Each element can respond (but doesn't have to)
    + Target-Phase
      - Event reaches target element
      - All event listeners attached to the target element fire here
    + Bubbling-Phase
      - Event walks DOM-tree from leaf to root
      - Each element can respond (but doesn't have to)
      - Not all events do the bubbling phase
  ],
  context {
    let sz = if is-cs.get() { 1.5pt } else { 2pt }
    let node = node.with(..(if is-cs.get() { (inset: .5em) }))
    let l = if is-cs.get() { 1.75 } else { 2 }
    let f = if is-cs.get() { .25 } else { 0 }
    let s = if is-cs.get() { .2 } else { .5 }
    diagram(
      // node-stroke: none,
      node((1, 0), ```html document```),
      edge("-|>"),
      edge("-|>", shift: -.2, stroke: sz + colors.red),
      edge("<|-", shift: .2, stroke: sz + colors.green),
      node((1, 1), ```html <html>```),
      edge("-|>"),
      edge("-|>", shift: -.2, stroke: sz + colors.red),
      edge("<|-", shift: .2, stroke: sz + colors.green),
      node((1, 2), ```html <body>```),
      edge("-|>"),
      edge("-|>", shift: -.2, stroke: sz + colors.red),
      edge("<|-", shift: .2, stroke: sz + colors.green),
      edge((f, 3), "-|>"),
      node((l, 3), ```html <div>```),
      edge("-|>"),
      edge("-|>", shift: -s, stroke: sz + colors.red),
      edge("<|-", shift: s, stroke: sz + colors.green),
      node((l, 4), ```html <p>```, fill: colors-l.darkblue),
      node((f, 3), ```html <div>```),
      edge("-|>"),
      node((f, 4), ```html <p>```),
      node((1, 4), td[target\ phase (2)], stroke: none),
      node((f - .05, 1), tr[capture\ phase (1)], stroke: none),
      node((l, 1.8), tg[bubbling\ phase (3)], stroke: none),
    )
  },
)

== `data-*` attributes

`data-*` attributes allow us to store extra information on standard, semantic HTML
elements without other hacks such as non-standard attributes, or extra properties on DOM.

#exbox[
  ```html
  <article id="electric-cars" data-columns="3" data-index-number="12314" data-parent="cars">
    <!-- Electric car content -->
  </article>
  ```

  ```js
  const article = document.getElementById("electric-cars")
  article.dataset.columns;      // "3"
  article.dataset.indexNumber;  // "12314"
  article.dataset.parent;       // "cars"
  ```

  ```css
  article::before {
    content: attr(data-parent);
  }
  article[data-columns="3"] {
    width: 400px;
  }
  ```
]

= Clean Code

Intuitively understandable: Can be correctly understood with little effort and in a short time.

== Naming

Basic rule: What is my motivation to create this?

+ Names should be short, intuitive, and meaningful
+ Names should be pronounceable

- camelCase
- Constants: ALL_CAPS
- Boolean values: is...
- Arrays: Plural
- Familiar and specific words (```js erase -> delete```)
- Consistency
- Do not repeat context (```js todoService.addTodo -> todoService.add```)

#tp[`verb`]#tg[`Attribute`]#td[`Object`]: #tp[`remove`]#tg[`Every2nd`]#td[`ChildElement`]`(...)`

== Code Quality

Building blocks of software quality
#table(
  columns: (1fr, 1fr),
  [Customer-oriented], [Manufacturer-oriented],
  [Functionality], [Portability],
  [Reliability], [Modifiability],
  [Efficiency], [Testability],
  [Usability], [Transparency],
)

/ DRY: Don't Repeat Yourself
/ DIY: Do It Yourself
/ DIE: Release me from my misery

== js Styleguide (AirBnB)

/ no-var: do not use ```js var```
/ prefer-const: use ```js let``` only for variables with dynamic assignment
/ quotes: always use single quotes for strings
/ no-param-reassign: do not modify parameters inside a function
/ operator-linebreak: No line break directly before or after an assignment (```js =```)
/ eqeqeq: use ```js ===``` and ```js !==``` (not ```js ==, !=```)
/ space-infix-ops: spaces around infix operators (e.g. not ```js const x=y+5```)
/ eol-last: A return at the end of the file
/ no-multiple-empty-lines: only one blank line
/ semi: end lines with a semicolon

Variable interpolation in strings should be done with ```js `${}` ```,
variables should preferably be written as individual statements on new lines
instead of being comma-separated.

== MVC

#context {
  let node = node.with(width: 10em, ..(if is-cs.get() { (inset: .25em) }))
  align(center, diagram(
    node((2, 0), stroke: colors.darkblue, [*Controller*\ connection code]),
    edge(),
    edge((1, 1)),
    node((0, 0), stroke: colors.green, [*View*\ presentation]),
    edge(),
    node((1, 1), stroke: colors.purple, [*Model*\ logic]),
  ))
}

/ Model: Manages and changes state
  - Data model
  - App state
  - Logic
  - *No view refs*
/ View: Displays elements in the DOM
/ Controller: Connects View & Model
  - User input
  - View changes (routing)

= HyperText Transfer Protocol (HTTP)

#grid(
  columns: 2,
  [
    HTTP is stateless - client and server "forget" each other after every
    transaction. Each request and response contains all data.

    Any kind of data can be transmitted over HTTP.
  ],

  {
    let node = node.with(height: 4em, width: 4em)
    align(center, diagram(
      node((0, 0), shape: monitor.with(label: "Client")),
      edge((2, 0), "-|>", label: "Request", shift: .7),
      edge((2, 0), "<|-", label: "Response", shift: -.7),
      node((1, 0), shape: cloud, width: 8em),
      node((2, 0), shape: server.with(label: "Server")),
    ))
  },
)

== URL Scheme

#{
  show "https": td
  show "unterricht.ost.ch": tp
  show "443": tr
  show "stundenplan": to
  show "org=I&sem=HS30": ty
  show "08:00": tg
  `https://unterricht.ost.ch:443/stundenplan?org=I&sem=HS30#08:00`
  [\ ]
  show "protocol": td
  show "host": tp
  show "port": tr
  show "path": to
  show "query": ty
  show "anchor": tg
  `protocol://host:port/path?query#anchor`
  // "
}

URL encoding turns any other character into a safe code the URL can carry. Each
such character becomes a `%` sign followed by two hexadecimal digits. A space,
for example, becomes `%20`. Special Characters must be encoded:

```js
encodeURI("what's up? #gfeller ")         // "what's%20up?%20#gfeller%20"
encodeURIComponent("what's up? #gfeller") // "what's%20up%3F%20%23gfeller"
```

== Request

#highlight(fill: colors-l.red.lighten(50%))[Method]
#highlight(fill: colors-l.darkblue.lighten(50%))[Address]
#highlight(fill: colors-l.yellow.lighten(50%))[Version]
#highlight(fill: colors-l.purple.lighten(50%))[Headers]
#highlight(fill: colors-l.orange.lighten(50%))[Header/body separator]
#highlight(fill: colors-l.green.lighten(50%))[Request body]
#code(
  ```http
  GET /index.php HTTP/3<crlf>
  Host: www.html-world.de<crlf>
  User-Agent: Mozilla/4.0<crlf>
  Accept: image/gif, image/jpeg, */*<crlf>
  Connection: close
  <crlf>
  <crlf>
  ...
  ```,
  highlights: (
    (line: 1, start: 0, end: 3, fill: colors-l.red),
    (line: 1, start: 5, end: 14, fill: colors-l.darkblue),
    (line: 1, start: 16, end: 30, fill: colors-l.yellow),
    (line: 2, start: 0, end: 50, fill: colors-l.purple),
    (line: 3, start: 0, end: 50, fill: colors-l.purple),
    (line: 4, start: 0, end: 50, fill: colors-l.purple),
    (line: 5, start: 0, end: 50, fill: colors-l.purple),
    (line: 6, start: 0, end: 50, fill: colors-l.orange),
    (line: 7, start: 0, end: 50, fill: colors-l.orange),
    (line: 8, start: 0, end: 50, fill: colors-l.green),
  ),
)

#table(
  columns: 2,
  [Method], [Description],
  [GET],
  [The GET method is used to retrieve information from the given server using a given URI. Requests using GET should only retrieve data and should have no other effect on the data.],

  [HEAD], [Same as GET, but transfers the status line and header section only.],
  [POST],
  [A POST request is used to send data to the server, for example, new customer information, file upload, etc. using HTML forms.],

  [PUT],
  [Replaces all current representations of the target resource with the uploaded content.],

  [DELETE],
  [Removes all current representations of the target resource given by a URI.],

  [CONNECT], [Establishes a tunnel to the server identified by a given URI.],
  [OPTION], [Describes the communication options for the target resource.],
  [TRACE],
  [Performs a message loop-back test along the path to the target resource.],
)

GET data is placed into the URL (as query string), whereas POST data is placed
into the request body.

== Response

#highlight(fill: colors-l.yellow.lighten(50%))[Version]
#highlight(fill: colors-l.red.lighten(50%))[Status code]
#highlight(fill: colors-l.purple.lighten(50%))[Headers]
#highlight(fill: colors-l.orange.lighten(50%))[Header/body separator]
#highlight(fill: colors-l.green.lighten(50%))[Request body]
#code(
  ```http
  HTTP/2 200 OK <crlf>
  Transfer-Encoding: chunked<crlf>
  Date: Sat, 28 Nov 2030 04:36:25 GMT<crlf>
  Pragma: public<crlf>
  Etag: "pub1259380237;gz"<crlf>
  Cache-Control: max-age=3600, public<crlf>
  Content-Type: text/html; charset=UTF-8<crlf>
  Last-Modified: Sat, 28 Nov 2030 03:50:37 GMT
  <crlf>
  <crlf>
  <title>Title of page</title>
  <!-- ... rest of the html ... -->
  ```,
  highlights: (
    (line: 1, start: 0, end: 6, fill: colors-l.yellow),
    (line: 1, start: 8, end: 13, fill: colors-l.red),
    (line: 2, start: 0, end: 50, fill: colors-l.purple),
    (line: 3, start: 0, end: 50, fill: colors-l.purple),
    (line: 4, start: 0, end: 50, fill: colors-l.purple),
    (line: 5, start: 0, end: 50, fill: colors-l.purple),
    (line: 6, start: 0, end: 50, fill: colors-l.purple),
    (line: 7, start: 0, end: 50, fill: colors-l.purple),
    (line: 8, start: 0, end: 50, fill: colors-l.purple),
    (line: 9, start: 0, end: 50, fill: colors-l.orange),
    (line: 10, start: 0, end: 50, fill: colors-l.orange),
    (line: 11, start: 0, end: 50, fill: colors-l.green),
    (line: 12, start: 0, end: 50, fill: colors-l.green),
  ),
)

=== Status codes

#table(
  columns: (auto, 1fr, 2fr),
  [Code], [Description], [Examples],
  [1xx], [Informational], [100 Continue],
  [2xx], [Successful], [200 OK\ 201 Created\ 204 No Content],
  [3xx], [Redirection], [301 Moved Permanently\ 304 Not Modified],
  [4xx],
  [Client Error],
  [400 Bad Request\ 401 Unauthorized\ 403 Forbidden#no-cs[\ 404 Not Found\ 418
      I'm a teapot]],

  [5xx],
  [Server Error],
  [500 Internal Server Error\ 505 HTTP Version Not Supported],

  [9xx], [Non-Standard Codes],
)

=== Content-Type

Declares the parsing / interpreting format for the
Client/Server. The Content-Type is declared in MIME-Type format

#table(
  columns: 3,
  [Type], [Description], [Examples],
  [text],
  [Represents any document that contains text and is theoretically human readable],
  [text/plain\ text/html#no-cs[\ text/css\ text/typst]],

  [image],
  [Represents any kind of images. Videos are not included, though animated images (like animated gif) are described with an image type.],
  [image/gif\ image/png#no-cs[\ image/jpeg\ image/bmp]\ image/webp],

  [audio],
  [Represents any kind of audio files],
  [audio/midi\ audio/webm#no-cs[\ audio/ogg\ audio/wav]],

  [video], [Represents any kind of video files], [video/webm\ video/ogg],
  [application],
  [Represents any kind of binary data.],
  [application/javascript\ #no-cs[application/octet-stream\ application/pkcs12\
      application/json\ ]application/xml\ application/pdf],
)

=== Host

```http
Host: <host>:<port>
```

The HTTP Host request header specifies the host and port number of the server to which the request is being sent.
If no port is included, the default port for the service requested is implied (e.g., 443 for an HTTPS URL, and 80 for an HTTP URL).

A Host header field must be sent in all HTTP/1.1 request messages. A 400 Bad Request status code may be sent to any HTTP/1.1 request message that lacks or contains more than one Host header field.

= Asynchronous JavaScript And XML (AJAX)

With AJAX, web applications can send data to and retrieve from a server asynchronously
without interfering with the display and behavior of the existing page.

== Async js

/ Callback: A function passed into another function as an argument, which is then invoked
  inside the outer function to complete some kind of routine or action. (HOF)
/ Promise: A js object that represents the eventual completion (or failure) of an
  asynchronous operation. It can be in one of three states: pending, fulfilled
  (```js resolve```), or rejected (```js reject```).
/ Synchronous: Main thread is blocked while waiting for response
/ Asynchronous: Main thread isn't blocked, no "waiting" happens per se.
  Callbacks in promises or async/await can be used to write async js.

#exbox(title: "Promises", ```js
function createTimer(time) {
  const startTime = performance.now()
  return new Promise((resolve, reject) => {
    setTimeout(() => {
      const timePassed = performance.now() - startTime;
      const inTime = Math.abs(time - timePassed) < 100;
      if (inTime) resolve();
      else reject("call to late");
    }, time)
  });
}

createTimer(1000)
  .then(snooze)
  .then(snooze)
  .then(snooze)
  .catch(console.error)
  .then(wakeUpCall)
  .finally(() => console.log("finished"))
```)

Using ```js await``` the function is paused, until the promise completes. The
function must be marked ```js async```.
#exbox(grid(
  columns: (1fr, auto, 1fr),
  ```js
  try {
    await createTimer(1000)
    wakeUpCall();
  } catch(e) {
    console.error(e);
  }
  ```,
  align(horizon, $ <=> $),
  ```js
  createTimer(1000)
    .then(wakeUpCall)
    .catch(console.error)
  ```,
))

```js .catch()``` handles a rejection and returns a new promise; if its handler
completes normally, the promise is fulfilled, so a following ```js .then()``` runs.
If the catch handler throws or returns a rejected promise, the next ```js .then()```
is skipped and the rejection continues down the chain.

#exbox(
  ```js
  Promise.reject( '1')
    .catch(err => console.log(err))
    .then(() => {
      console.log('2');
      return Promise.reject('3');
    })
    .then(() => console.log('4'))
    .catch(err => console.log(err));
  // 1 2 3
  ```,
)

== Fetch

The Fetch API provides a JavaScript interface for making HTTP requests and processing the responses.

#exbox(```js
try {
  const res = await fetch('/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'admin@admin.ch’, pwd: '123456' })
  });
  console.log(res);   // { ..., ok: true, status: 200 }
  const data = await res.json();
  console.log(data);  // { ... }
} catch (err) {
  console.error(err); // { ..., ok: false, status: 400 }
}
```)

The Response interface provides a number of methods to retrieve the entire body contents in a variety of different formats:

```js
Response.json()
Response.arrayBuffer()
Response.blob()
Response.formData()
Response.text()
```

Cookies aren't sent automatically:
```js
fetch('https://example.com', { credentials: 'include' })
```

== Suspend State

A slow API Service might let the user wonder if the app freezed or if the
request was triggered at all. Consequences might include:
- Responses appear at unexpected times
- Responses go unnoticed
- Loss of concentration
- The request is submitted multiple times.

One should provide visual feedback in forms of e.g. progress bars if an action
might need more than a second to load/execute.

#exbox(```js
async function disableButton(Btn, fn) {
  if (dBtn.disabled) return;
  dBtn.disabled = true;
  await fn();
  dBtn.disabled = false;
}
sendBtn.addEventListener('click', e =>
  disableButton(e.target, () => sendRequest(messageInput.value))
);
```)

== Best practices

#let vs = (a, b) => grid(
  columns: 3,
  a, align(horizon, $->$), b,
)

- Prefer async/await over promises #vs(
    ```js
    fetchUser().then(user => {
      return user;
    });
    ```,
    ```js
    async function getUser() {
     const user = await fetchUser();
     return user;
    }
    ```,
  )
- Do not put async/await where not necessary #vs(
    ```js
    async function getUser() {
     return await fetchUser();
    }
    ```,
    ```js
    function getUser() {
     return fetchUser();
    }
    ```,
  )
- Do not forget to return inside Promise chains #vs(
    ```js
    doSomething()
      .then((url) => {
        fetch(url);
      }).then((result) => {
        // result ist undefined
      });
    ```,
    ```js
    doSomething()
      .then((url) => fetch(url))
      .then((result) => {
        // result is available
      });
    ```,
  )
- Do not nest Promise chains #vs(
    ```js
    fetch("...")
      .then(data =>
        data.json().then(/* ... */)
      )
    );
    ```,
    ```js
    fetch("...")
      .then(data => data.json())
      .then(res => /* ... */);
    ```,
  )
- Paralellise using ```js Promise.all```/```js Promise.allSettled``` #vs(
    ```js
    const user = await getUser();
    const orders = await getOrders();
    ```,
    ```js
    const [user, orders] = await Promise.all([
      getUser(),
      getOrders(),
    ]);
    ```,
  )
- Use caching ```js
  async function getUserByEmail(email) {
    if (inMemoryCache[email])
      return inMemoryCache[email]; // returns from cache
    const user = await loadUserByEmail(email);
    inMemoryCache[email] = user;
    return user;
  }
  ```

= REpresentational State Transfer (REST)

A common "language" that Client and Server can use to communicate.
It's a software architecture style consisting of
guidelines and best practices for creating scalable web services

== Properties

- Separation of client/server
- Communication is stateless $->$ scalability
- Cacheable
- Layered (enables usage of load-balancers, proxies, etc.)
- Uniform Interface
  - self-descriptive (HATEOAS, MIME-Types, consistent access of resources)

== Resource Oriented Architecture (ROA)

REST puts Resources at the center of HTTP-Methods. #code(```
GET /orders/1
GET /customers/12
```, highlights: ((line: 1, start: 6, end: 11), (line: 2, start: 6, end: 14)))

/ Resource: An object with enough significance to be referenced individually,
  e.g. User, List of orders
/ Resource name: ID in the URL, e.g. `orders`, `customer`
/ Sub-resource: If resource can't exist without parent, e.g. `topics/1/comments`

=== Naming resources

- Names are always plural and a noun: `/getAllCars` $->$ `GET /cars`
- Actions (like filtering/sorting) should be query-params and not part of the
  resource: `/orders?state=delayed&head=10`

== HTTP-Verbs

/ `GET`: For acquiring resources. Oftentimes cached. The `accept` header
  controls output format
/ `POST`: Creates new resource
/ `PUT`: Overrides a resource (or creates it if it doesn't exist). Only for
  complete resource objects. Idempotent.
/ `DELETE`: Deletes a resource.
/ `PATCH`: Partial update of a resource.
/ `HEAD`: Like `GET` but without actually retrieving the resource. Is often used
  for caching
/ `OPTIONS`: Provides information on which methods are allowed

== Hypermedia as the Engine of Application State (HAETOAS)

With HATEOAS, a client interacts with a network application whose application
servers provide information dynamically through hypermedia. A REST client needs
little to no prior knowledge about how to interact with an application or server
beyond a generic understanding of hypermedia.
$->$ "Self-describing" and "explorable" API

#exbox[
  A user-agent makes an HTTP request to a REST API through an entry point URL.
  All subsequent requests the user-agent may make are discovered inside the
  response to each request. The media types used for these representations, and
  the link relations they may contain, are part of the API.

  _Request:_
  ```http
  GET /accounts/12345 HTTP/1.1
  Host: bank.example.com
  ```
  _Response:_
  ```http
  HTTP/1.1 200 OK
  ```
  ```json
  {
    "account": {
      "account_number": 12345,
      "balance": {
        "currency": "usd",
        "value": 100.00
      },
      "links": {
        "deposits": "/accounts/12345/deposits",
        "withdrawals": "/accounts/12345/withdrawals",
        "transfers": "/accounts/12345/transfers",
        "close-requests": "/accounts/12345/close-requests"
      }
    }
  }
  ```
]

== Best practices

- Use nouns but no verbs
  - Use plural nouns
- Use HTTP status codes
- Respect the meaning of the HTTP methods
  - GET method and query parameters should not alter the state
  - PUT is Idempotent, POST is not Idempotent
  - ...

= Forms

The ```html <form>``` HTML element represents a document section containing interactive controls for
submitting information.

#exbox[```html
<form action="/subscribe" method="get" class="form-example">
  <label for="name">Name:</label>
  <input type="text" name="name" id="name" required />
  <label for="email">Email:</label>
  <input type="email" name="email" id="email" required />
  <input type="submit" value="Submit" />
</form>
```]

What makes a good form?
/ Clarify the purpose: What data do we really need?
/ Label fields: visible labels, appropriate names.
/ Make input easier: correct types, good order.
/ Prevent errors: use hints and HTML validation.

== Structure

- form: Groups multiple input fields as one form
- label + input: Links a label to an input
- for/id: Connection for mouse, touch, and screen readers.
- submit: Name the action clearly, e.g. “Send message”.
- Processing: Local or submission
- Goodies: Submit, validation, accessibility

=== Elements

- Input element: input (e.g. button, submit, checkbox, phone, email, …)
- Additional inputs: select, textarea
- Structure and additions: fieldset, datalist, label, button

/ Choose type by content: not by desired appearance.
/ Use required sparingly: enforce only truly necessary fields.
/ Explain rules: min, max, or pattern need visible hints.
/ Name the action: Button text says what happens.

=== Groups

/ Start with the question: legend describes the shared context.
/ Radio: one choice from a few options.
/ Checkbox: multiple options are possible.
/ Order: common or recommended options first, e.g. language
/ Benefit: Groups reduce cognitive load.

== Actions

=== Submit

On submit, the form data is sent to the specified method/action.
- GET: As a query; POST: As a body
- The input field’s name attribute is used as the "key".
- Hidden input fields are also sent.
- The page is automatically rendered again with the response.

=== Submit with js

```js
document.querySelector('form').addEventListener('submit', async e => {
  e.preventDefault();                   // prevent default network call

  const form = e.target;
  const formData = new FormData(form);  // get data, convert to json
  const json = Object.fromEntries(formData.entries());

  const response = await fetch(form.action, {
    method: form.method,
    body: formData
  });
  const result = await response.text();
  document.getElementById('res-out').textContent = `Response: ${result}`;
});
```

== Validation

/ Before entering data: make required fields and formats visible.
/ While filling it out: HTML attributes provide early feedback.
/ After errors: give a concrete solution directly next to the field.
/ Not just color: always show the error message as text.
/ Error tolerance: do not delete valid input.

Input fields can be given validation attributes: required, min, max, pattern, ...

#exbox(```html
<form>
  <label>
    E-Mail:
    <input type="email" id="email" name="email" />
  </label>
  <label>
    Name:
    <input type="text" pattern="[A-Z][a-z]+" required >
  </label>
  <label>
    Teilnahmeart:
    <select id="participation" name="participation" required>
      <option value="">-- bitte wählen --</option>
      <option value="onsite">Vor Ort</option>
      <option value="online">Online</option>
    </select>
  </label>
</form>
```)

=== Customization

The basic validation is not perfect
/ Styling: Adapt it to the website’s "look and feel".
/ Level of detail: Tailor the error message more precisely to the error
/ Variety: Additional validations are needed

==== Level of detail

The default text cannot be customized without JavaScript.

#exbox(```js
const form = document.querySelector('form');
const elem = document.getElementById('name');
elem.addEventListener('input', e => {
  if (elem.validity.tooShort) elem.setCustomValidity('Too short!');
  else elem.setCustomValidity('');
});
```)

#exbox(```js
function checkFileSize(event) {
  const files = event.target.files;
  if (files.length > 0 && files[0].size > 75000)
    event.target.setCustomValidity("...< 75 kB...");
  else
    event.target.setCustomValidity("");
}
document.getElementById("FS").onchange = checkFileSize;
```)

==== Custom validation

Disable default validation: ```html <form novalidate>```

Add custom validation via js:
```js
form.addEventListener('submit', event => {
  let isValid = true;
  formGroups.forEach(formGroup => {
    const input = formGroup.querySelector('input, select, textarea');
    const errorDiv = formGroup.querySelector('.error');
    if (input.validity.valid) return
    showError(input, errorDiv);
    isValid = false;
  });
  if (!isValid) event.preventDefault();
});
```

== Autocomplete

Without a safeguard a new request is sent after every keystroke, which as an
Effect has:
- Many requests can strain the backend
- Results are displayed that don’t match the current content Debounce
Solution: Debaunce reduces how frequently a function can be called.
- Wait briefly after each keystroke
- If another key is pressed during this time: Don’t send a request
- If no other key is pressed during this time: Send the request Canceling a request
- Cancel the existing request when a new request needs to be sent while one is already in progress

```js
const fetchAutocompleteDebounce = createDebounce(2000, fetchAutocomplete);
fetchAutocompleteDebounce("Rapperswil");

function createDebounce(timeout, fn) {
  let timerId;
  return (...args) => {
    clearTimeout(timerId);
    timerId = setTimeout(() => fn(args), timeout);
  };
}
```

Canceling
- Timeout: Request takes longer than expected
- User is no longer interested in the response
  - Has navigated away
  - No longer in the visible area
  - Started a new request
  - Canceled the request, e.g. an upload

```js
async function sendRequest(message,
                           abortController = new AbortController()) {
  const response = await fetch(`/...`, {signal: abortController?.signal});
}

function createAbort(fn, timeout) {
  let controller = null;
  let timerId = null;
  return async (...args) => {
    clearTimeout(timerId);
    controller?.abort(new DOMException('Request canceled', 'AbortError'));
    controller = new AbortController();
    timerId = setTimeout(() => {
      controller.abort(new DOMException('Request timeout', 'AbortError'));
      controller = null;
    }, timeout);
    await fn(...args, controller);
  };
}
```

= Node.js

Node.js was an even greater mistake than JavaScript itself. Keep yourself away
from it as far as possible. If you use JS on the server and are proud of it
then nobody can help you anymore, you're already a lost cause.

== What is Node.js

Runtime environment for JS. JavaScript outside the browser
- V8 JavaScript engine (e.g. Chrome)
- Asynchronous, single-threaded
- Non-blocking, event-based IO functions
- C++ library for access to hardware (e.g. writing files)

#exbox(
  ```js
  const app = (request, response) => {
    console.log(request.method, request.url, request.headers);
    response.statusCode = 200;
    response.setHeader('Content-Type', 'text/html');
    response.write('<html>');
    response.end('</html>');
  };
  const server = http.createServer();
  server.on("request", app)
  server.listen(3333 , "127.0.0.1, () => {
    console.log(`Server running at http:/127.0.0.1:3333`);
  });
  ```,
)

/ Event-driven, non-blocking: Enables single-threaded systems to handle multiple
  requests. Useful for many small requests that can be delegated.

== API

=== Basic Server

```js
const server = http.createServer((req, res) => {
    res.writeHead(200, {'Content-Type': 'text/plain'});
    res.end('You requested ' + req.url);
});
server.listen(6969, "127.0.0.1", () => console.log(`Server running`));
```

=== Sending files

```js
const fs = require('fs/promises');
const handler = async function (request, response) {
  const result = await fs.readFile("./response.js", "utf8")
  response.setHeader("Content-Type", "text/plain");
  response.statusCode = 200;
  response.end(result);
};
const server = http.createServer(handler);
```

=== Receiving files

```js
const response = await fetch('http://localhost:3333/');
const answer = await response.text();
console.log(answer);
```

=== Sending streams

Streams can be used to chunk a file and stream its contents.

```js
const handler = function (req, res) {
  res.writeHead(200, {'Content-Type': 'video'});
  let stream = fs.createReadStream("./Wildlife.wmv");
  stream.pipe(res);
};
```

=== Receiving streams

```js
const response = await fetch('http://localhost:1337/');
const reader = response.body.getReader();
while (true) {
  const { done, value } = await reader.read();
  if (done) break;
  console.log('BODY:', value.byteLength);
  // stream it to the user
}
```

== Modules

#link("https://nodejs.org/api/modules.html", "CommonJS"):
Included from the beginning -- very widespread
#grid(
  columns: (3fr, 3fr, 4fr),
  gutter: 2pt,
  code(file: "package.json", ```json
  {
    "type": "commonjs"
  }
  ```),
  code(file: "l.js", ```js
  module.exports = {
    add1 = x => x + 1
  };
  ```),
  code(file: "main.js", ```js
  const lib = require("l.js");
  const two = lib.add1(1);
  ```),
)

#link("https://nodejs.org/api/esm.html", "ESM"):
ECMAScript solution -- same syntax as in the frontend
(As of Node.js 14)

#grid(
  columns: (3fr, 3fr, 4fr),
  gutter: 2pt,
  code(file: "package.json", ```json
  {
    "type": "module"
  }
  ```),
  code(file: "l.js", ```js
  let add1 = x => x+1;
  export { add1 };
  ```),
  code(file: "main.js", ```js
  import { add1 } from "l.js";
  const two = add1(1);
  ```),
)

=== Resolution order

1. Core Module e.g. ```js import fs from 'fs';```
2. Path e.g. ```js from './counter.mjs’;```
  - File relative to current dir gets loaded
3. Name ```js from 'counter';```
  - `node_modules` are searched up until the "File-System-Root"

=== package.json

- Contains the project information
- Is required to publish it
- Is required to install modules
- Defines scripts
- Run ```sh npm run <script-name>```
- https://docs.npmjs.com/files/package.json

=== package-lock.json

- Describes the project’s exact dependency graph.
- Guarantees that the same dependencies are always installed.
- Is automatically updated when npm modifies package.json or node_modules.
- Belongs in the Git repo.
- https://docs.npmjs.com/configuring-npm/package-lock-json.html

#no-cs[
  === Native modules

  The thing that makes Node.js almost usable: https://nodejs.org/api/addons.html

  === nvm

  Webdev insanity.
]

== NPM
#no-cs[
  The best and largest free virus or crypto miner registry. Supply chain? Never heard of
  her.
]

= Usability

#table(
  columns: 3,
  [Problem], [Improvement], [Principle],
  [Similar labels],
  [Distinct, clearly distinguishable labels],
  [Error prevention],

  [No visual distinction between test and live mode],
  [Separate test and live modes],
  [Visibility of system status],

  [No grouping by risk],
  [Group real alarms, require approval by a second person],
  [Law of proximity, error prevention],

  [No easy undo], [Dismiss with one click], [Freedom & control],
)

== User-Centered Design

#context {
  if not is-cs.get() { set par(justify: false) }
  let node = node.with(
    width: if is-cs.get() { 9em } else { 12em },
    height: if is-cs.get() { 5em } else { 4em },
  )
  align(center, diagram(
    node((0, 0), [Planung des menschzentrierten Prozesses]),
    edge("-|>"),
    node((2, 0), [Verstehen und Festlegen des Nutzungskontexts]),
    edge("-|>"),
    node((2.75, 1), [Festlegen der Nutzungsanforderungen]),
    edge("-|>"),
    node((2, 2), [Erarbeiten von Lösungen zur Erfüllung der Anforderungen]),
    edge("-|>"),
    node((1.25, 1), [Evaluation der Lösungen anhand der Anforderungen]),
    edge("-|>"),
    edge((2, 0), "--|>", bend: 20deg),
    edge((3, 1), "--|>", bend: 10deg),
    edge((2, 2), "--|>", bend: 20deg),
    node((0, 1), [Lösung erfüllt die Nutzungsanforderungen]),
  ))
}

Key questions:
- Who are the users?
- Where will the product be used?
- How do potential users currently solve the problem?
- What are the problems with the current solution?
- What features does the product need?
- What requirements arise from the environment?
- How do I test my solution?

=== Usability tests reveal problems early

/ What: Mockup, prototype, or finished website
/ How: Users perform typical tasks
/ Observe: What do they click? Where do they run into problems? What’s missing?
/ Follow up: Notes and interviews uncover the causes
/ Goal: Learn and iterate
/ Afterward: Fix problems and test again

Key questions:
- Can users use the website?
- Do they achieve their goals effectively, efficiently, and satisfactorily?

== Design Principles

/ Change blindness:
  We perceive movement in the periphery, but barely notice static changes.
  Changes without a visual cue are therefore overlooked: change blindness
/ Reading patterns: Users scan headings and the beginnings of text in an F-pattern.
  Important information belongs at the top and along the left edge.

=== Design Laws

#let gdots = (n, c) => range(n).map(_ => box(
  fill: c,
  stroke: 1pt,
  radius: .5em,
  height: .5em,
  width: .5em,
))
/ Law of similarity: Elements that look similar are interpreted as a group.
  #block(breakable: false, grid(
    columns: 6,
    gutter: .25em,
    ..gdots(6, colors.white),
    ..gdots(6, colors.black),
    ..gdots(6, colors.white),
    ..gdots(6, colors.black),
    ..gdots(6, colors.white),
    ..gdots(6, colors.black),
  ))
/ Law of proximity: Elements that are spatially close together are interpreted by
  our perception as a group. Elements that are close should represent the same
  group, use spacing deliberately.
  #block(breakable: false, grid(
    columns: 4,
    gutter: (.25em, 1em, .25em),
    ..gdots(4 * 4, colors.white)
  ))
/ Law of closure: Elements are perceived as complete, even when they are incomplete

=== Affordances

Naturally perceived possible uses:
- Touchscreen $->$ Tap, swipe, $...$
- Mouse $->$ Click, drag, $...$
- Depend on the person
- Communicate limitations
- Can change

=== Nielsen's Heuristics

+ Visibility of system status
  - Users should always be informed about the current state of things through feedback within a reasonable time.
  - The system always shows what is happening and what comes next.
+ Match between the system and the real world
  - The design should speak the users’ language.
  - Use words, expressions, and concepts that are familiar.
  - Follow real-world conventions.
+ User control and freedom
  - Users often perform actions by mistake or experiment.
  - They need a clearly marked “emergency exit” to leave the unwanted action.
+ Consistency and standards
  - Users should not have to wonder whether different words, situations, or actions mean the same thing.
  - Follow platform and industry conventions.
  - Things that look the same should look and be named the same
+ Error prevention
  - Good error messages are important, but the best designs prevent problems from occurring in the first place.
  - Either eliminate error-prone conditions or check for them and provide a confirmation option.
+ Recognition rather than recall
+ Flexibility and efficiency of use
+ Aesthetic and minimalist design
+ Help users recognize and recover from errors
+ Help and documentation

== Accessibility

Websites are designed and developed so that people with disabilities can use them too.

The WCAG describes 4 principles:
/ Perceivable: All content can be perceived (e.g., contrast, alt text)
/ Operable: All functions can be operated (e.g., using a keyboard)
/ Understandable: Content and operation are understandable (e.g., clear error messages)
/ Robust: Assistive technologies can interpret the content (e.g., semantic HTML)

_Colors_ should not be the only way to distinguish information.
Not everyone sees colors the same way (e.g., red-green color blindness).
Therefore: Use multiple methods to distinguish information (shapes, icons, text).

Text should have sufficient _contrast_ against the background.
Not everyone can see subtle color differences.
Therefore: Use a contrast ratio of at least 4.5:1 (3:1 for large text).

All functions must be operable using the _keyboard_.
Good HTML is often already keyboard-accessible.
Use existing HTML elements for interactivity (e.g., Input, Button).
Use both ```css :hover``` (mouse) and ```css :focus``` (keyboard) for styling.

The _default language_ of the website can be determined programmatically.
Not everyone speaks the same language (e.g., French-speaking Swiss people).
Therefore: Use the lang attribute for the website and the text within it.

The website provides explanations for _specialized words_ or phrases.
Not everyone has the same language skills (e.g., migrants).
Therefore: Use attributes/mechanisms to explain specialized words.

All names, roles, and values of components can be determined programmatically.
Some people rely on _outputs from assistive technologies_.
Therefore: Use semantic HTML or, if necessary, ARIA attributes.

/ Aria: Accessible Rich Internet Applications (ARIA) is a collection of roles and attributes that
  make web applications more accessible to people with disabilities.

_Semantic HTML_:
With CSS, a ```html <div>``` can be made to look like a progress bar,
but to assistive technologies it is just an empty container. Therefore, use semantic HTML:
```html <progress max="100" value="40"></progress>```
