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

#let exbox = exbox.with(breakable: false)
#show raw.where(block: true): set block(breakable: false)

#let add-num = d => (
  d
    .enumerate()
    .map(((i, e)) => block(breakable: false)[#align(center + top, text(
        size: 1.5em,
        [#{
          i + 1
        }],
      )) #e])
)

= Vorwort

Empfehlung: An die Prüfung auch noch
#link(
  "https://www.github.com/omega-800/summaries-se-ost/tree/main/OOP1/cs.pdf",
)[OOP1]
und
#link(
  "https://www.github.com/omega-800/summaries-se-ost/tree/main/OOP2/cs.pdf",
)[OOP2]
Zusamenfassugen mitnehmen.

= Suchbäume

/ Multimaps: Ungeordnet, ```java find(k), findAll(k), insert(k,o), remove(e)```
/ Geordnete Multimaps: Geordnet,
  ```java first(), last(), successors(k), predecessors(k)```
/ Binäre Suche: Bei einer Multimap, realisiert als array-basierte Sequenz,
  sortiert nach Key, bei ```java find(k)```: bei jedem Schritt wird die Anzahl
  der Kandidaten halbiert, terminiert nach $O(log n)$ Schritten
/ Suchtabelle: Multimap, welche mithilfe einer sortierten Sequenz implementiert
  wird.
  - `find`: $O(log n)$
  - `insert`: $O(n)$
  - `remove`: $O(n)$
  Nur dann effektiv, wenn die Multimap klein ist und vor allem Such-Operationen ausgeführt werden

== Binärer Suchbaum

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
  nbn,
  A,
  B,
  C,
  D,
  E,
  ibnode,
) = bn-abbrevs

#grid(
  columns: 2,
  [
    Ein binärer Baum, welcher Keys (oder Key- Value-Entries) in seinen internen
    Knoten speichert und folgende Bedingungen erfüllt: \
    Gegeben sind die drei Knoten $u$, $v$, und $w$. $u$ ist im linken Teilbaum
    von $v$ und $w$ ist im rechten Teilbaum von $v$. So gilt:
    $"key"(u) <= "key"(v) <= "key"(w)$
  ],
  diagram(
    node-shape: fletcher.shapes.circle,
    bnode((1, 0), $v$),
    edge((1, 0), (0, 1)),
    edge((1, 0), (2, 1)),
    bnode((0, 1), $u$),
    bnode((2, 1), $w$),
  ),
)

=== Traversierung

#shared.bsttraversal

=== Suche

#grid(
  columns: (1fr, 1.25fr),
  ```java
  V search(int k, Node<V> n) {
    if (n.isExternal)
      return null;
    else if (k < n.key)
      return search(k, n.left);
    else if (k > n.key)
      return search(k, n.right);
    else
      return n.value;
  }
  ```,
  exbox(
    title: ```java search(4)```,

    align(center, diagram(
      spacing: (0pt, 1em),
      bbn((0, 3), [ ]),
      edge(),
      bnode((1, 2), [1]),
      edge(),
      bbn((2, 3), [ ]),
      bnode((3, 1), [2]),
      bbn((4, 3), [ ]),
      edge(),
      pbn((5, 2), [4]),
      edge(),
      bbn((6, 3), [ ]),
      bnode((7, 0), [6]),
      bbn((8, 3), [ ]),
      edge(),
      bnode((9, 2), [8]),
      edge(),
      bbn((10, 3), [ ]),
      bnode((11, 1), [9]),
      bnode((12, 2), [ ], stroke: none),
      bbn((13, 2), [ ]),
      edge((3, 1), (1, 2)),
      edge((3, 1), (5, 2), stroke: colors.purple, $tp(>)$),
      edge((7, 0), (3, 1), stroke: colors.purple, $tp(<)$),
      edge((7, 0), (11, 1)),
      edge((11, 1), (9, 2)),
      edge((11, 1), (13, 2)),
    )),
  ),
)

#block(breakable: false)[
  === Einfügen

  #grid(
    columns: (1fr, 1.25fr),
    [
      Annahme: der Baum ist eine Multimap und $k$ ist schon im Baum vorhanden:
      Im jeweils linken Teilbaum von $k$ wird weitergesucht bis man auf ein
      Blattknoten $w$ stösst.
      ```java
      void insert(int k) {
        this.root = insert(root, k);
      }
      Node<V> insert(Node<V> n,int k){
        if (n == null)
          return new Node(k);
        else if (k < n.key)
          n.left = insert(n.left, k);
        else if (k > n.key)
          n.right = insert(n.right,k);
        return n;
      }
      ```
    ],
    exbox(
      title: ```java insert(2)```,

      align(center, diagram(
        spacing: (0pt, 1em),
        bbn((0, 3), [ ]),
        edge(),
        bnode((1, 2), [1]),
        edge((2, 3), stroke: colors.purple, $tp(>)$),
        bbn((1.25, 4), [ ]),
        edge(),
        pbn((2, 3), [2]),
        edge(),
        bbn((2.75, 4), [ ]),
        bnode((3, 1), [2]),
        bbn((4, 3), [ ]),
        edge(),
        bnode((5, 2), [4]),
        edge(),
        bbn((6, 3), [ ]),
        bnode((7, 0), [6]),
        bbn((8, 3), [ ]),
        edge(),
        bnode((9, 2), [8]),
        edge(),
        bbn((10, 3), [ ]),
        bnode((11, 1), [9]),
        bnode((12, 2), [ ], stroke: none),
        bbn((13, 2), [ ]),
        edge((3, 1), (1, 2), stroke: colors.purple, $tp(=)$),
        edge((3, 1), (5, 2)),
        edge((7, 0), (3, 1), stroke: colors.purple, $tp(<)$),
        edge((7, 0), (11, 1)),
        edge((11, 1), (9, 2)),
        edge((11, 1), (13, 2)),
      )),
    ),
  )
]

=== Löschen

/ Fall 1: Der zu löschende Knoten $v$ (4) hat zwei Blatt-Kinder.
+ Finde den Knoten $v$
+ Lösche sein linkes Kind mit der Operation ```java removeExternal(w)```, welche
  $w$ und seinen Eltern-Knoten löscht und den Eltern-Knoten durch $w'$
  (seinen Geschwister-Knoten) ersetzt.

#let rms = (paint: colors.red, dash: "dashed")
#exbox(
  title: ```java delete(4)```,

  grid(
    columns: (1fr, auto, 1fr),
    align: center + horizon,
    diagram(
      spacing: (0pt, 1em),
      bbn((0, 3), [ ]),
      edge(),
      bnode((1, 2), [1]),
      edge(),
      bbn((2, 3), [ ]),
      bnode((3, 1), [2]),
      edge(),
      bnode((5, 2), tr[4], stroke: rms),
      nbn((4, 3), [ ]),
      bnode((7, 0), [6]),
      bbn((8, 3), [ ]),
      edge(),
      bnode((9, 2), [8]),
      edge(),
      bbn((10, 3), [ ]),
      bnode((11, 1), [9]),
      nbn((12, 2), [ ]),
      bbn((13, 2), [ ]),

      bnode((4, 3), [$tr(w)$], stroke: rms),
      edge((5, 2), stroke: rms),
      bbn((6, 3), [$w'$]),
      edge((5, 2)),

      edge((3, 1), (1, 2)),
      edge((7, 0), (3, 1)),
      edge((7, 0), (11, 1)),
      edge((11, 1), (9, 2)),
      edge((11, 1), (13, 2)),
    ),
    $->$,
    diagram(
      spacing: (0pt, 1em),
      bbn((0, 3), [ ]),
      edge(),
      bnode((1, 2), [1]),
      edge(),
      bbn((2, 3), [ ]),
      bnode((3, 1), [2]),
      edge(),
      bbn((5, 2), [$w'$]),
      nbn((4, 3), [ ]),
      bnode((7, 0), [6]),
      bbn((8, 3), [ ]),
      edge(),
      bnode((9, 2), [8]),
      edge(),
      bbn((10, 3), [ ]),
      bnode((11, 1), [9]),
      nbn((12, 2), [ ]),
      bbn((13, 2), [ ]),

      bnode((6, 3), [$w'$], stroke: (dash: "dashed")),
      edge((5, 2), "-|>", stroke: (dash: "dashed")),

      edge((3, 1), (1, 2)),
      edge((7, 0), (3, 1)),
      edge((7, 0), (11, 1)),
      edge((11, 1), (9, 2)),
      edge((11, 1), (13, 2)),
    ),
  ),
)

/ Fall 2: Der zu löschende Knoten $v$ (9) hat ein Blatt-Kind.
+ Finde den Knoten $v$
+ Lösche sein Blatt-Kind mit der Operation ```java removeExternal(w)```, welche
  $w$ und seinen Eltern-Knoten löscht und den Eltern-Knoten durch $w' = 8$
  (seinen Geschwister-Knoten) ersetzt.
#exbox(
  title: ```java delete(9)```,

  grid(
    columns: (1fr, auto, 1fr),
    align: center + horizon,
    diagram(
      spacing: (0pt, 1em),
      bbn((0, 3), [ ]),
      edge(),
      bnode((1, 2), [1]),
      edge((2, 3)),
      bbn((2, 3), [ ]),
      bnode((3, 1), [2]),
      bbn((4, 3), [ ]),
      edge(),
      bnode((5, 2), [4]),
      edge(),
      bbn((6, 3), [ ]),
      bnode((7, 0), [6]),
      bbn((8, 3), [$y$]),
      edge(),
      bnode((9, 2), [8]),
      edge(),
      bbn((10, 3), [$z$]),
      bnode((11, 1), tr[9], stroke: rms),
      nbn((10, 2), box(width: 6em)[$quad = w'$]),
      nbn((12, 2), [ ]),
      bnode((13, 2), tr[$w$], stroke: rms),

      edge((3, 1), (1, 2)),
      edge((3, 1), (5, 2)),
      edge((7, 0), (3, 1)),
      edge((7, 0), (11, 1)),
      edge((11, 1), (9, 2)),
      edge((11, 1), (13, 2), stroke: rms),
    ),
    $->$,
    diagram(
      spacing: (0pt, 1em),
      bbn((0, 3), [ ]),
      edge(),
      bnode((1, 2), [1]),
      edge((2, 3)),
      bbn((2, 3), [ ]),
      bnode((3, 1), [2]),
      bbn((4, 3), [ ]),
      edge(),
      bnode((5, 2), [4]),
      edge(),
      bbn((6, 3), [ ]),
      bnode((7, 0), [6]),
      bnode((8, 3), [$y$], stroke: (dash: "dashed")),
      edge("-|>", stroke: (dash: "dashed")),
      bbn((9, 2), [$y$]),
      bnode((10, 3), [$z$], stroke: (dash: "dashed")),
      edge((13, 2), "-|>", stroke: (dash: "dashed")),
      bnode((11, 1), [8]),
      nbn((12, 1), box(width: 4em)[$quad = w'$]),
      bnode((12, 2), [ ], stroke: none),
      bbn((13, 2), [$z$]),

      edge((3, 1), (1, 2)),
      edge((3, 1), (5, 2)),
      edge((7, 0), (3, 1)),
      edge((7, 0), (11, 1)),
      edge((11, 1), (9, 2)),
      edge((11, 1), (13, 2)),
    ),
  ),
)

/ Fall 3: Der zu löschende Knoten $v$ (6) hat keine Blatt-Kinder.

+ Finde den internen Knoten $w$ (4), welchem $v$ (6) in der
  Inorder-Traversierung folgt
+ Kopiere $w$ in den Knoten $v$
+ Lösche den Knoten $w$ und sein linkes Kind $y$ (welches ein Blatt sein
  muss) mit der Operation ```java removeExternal(y)```
#exbox(
  title: ```java delete(6)```,

  grid(
    columns: (1fr, auto, 1fr),
    align: center + horizon,
    diagram(
      spacing: (0pt, 1em),
      bbn((0, 3), [ ]),
      edge(),
      bnode((1, 2), [1]),
      edge(),
      bbn((2, 3), [ ]),
      bnode((3, 1), [2]),
      edge((5, 2)),

      bbn((4, 3), [ ]),
      edge(),
      bnode((5, 2), [4]),
      edge(),
      bbn((6, 3), [ ]),

      bnode((7, 0), tr[6]),
      bnode((8, 3), tr[$y$], stroke: rms),
      edge(stroke: rms),
      bnode((9, 2), tr[8], stroke: rms),
      edge((7, 0), "-|>", stroke: (dash: "dashed"), bend: 20deg),
      edge(),
      bbn((10, 3), [$z$]),
      bnode((11, 1), [9]),
      nbn((12, 2), [ ]),
      bbn((13, 2), [ ]),
      nbn((10, 2), box(width: 4em)[$quad = w$]),

      edge((3, 1), (1, 2)),
      edge((7, 0), (3, 1)),
      edge((7, 0), (11, 1)),
      edge((11, 1), (9, 2)),
      edge((11, 1), (13, 2)),
    ),
    $->$,
    diagram(
      spacing: (0pt, 1em),
      bbn((0, 3), [ ]),
      edge(),
      bnode((1, 2), [1]),
      edge(),
      bbn((2, 3), [ ]),
      bnode((3, 1), [2]),
      edge((5, 2)),

      bbn((4, 3), [ ]),
      edge(),
      bnode((5, 2), [4]),
      edge(),
      bbn((6, 3), [ ]),

      bnode((7, 0), [8]),
      nbn((8, 0), box(width: 4em)[$quad = w$]),
      nbn((8, 3), [ ]),
      bbn((9, 2), [$z$]),
      nbn((10, 3), [ ]),
      bnode((11, 1), [9]),
      bnode((10, 3), [$z$], stroke: (dash: "dashed")),
      edge((9, 2), "-|>", stroke: (dash: "dashed")),
      bnode((12, 2), [ ], stroke: none),
      bbn((13, 2), [ ]),

      edge((3, 1), (1, 2)),
      edge((7, 0), (3, 1)),
      edge((7, 0), (11, 1)),
      edge((11, 1), (9, 2)),
      edge((11, 1), (13, 2)),
    ),
  ),
)

```java
void remove(int k) {
  this.root = remove(root, k);
}
Node<V> remove(Node<V> p, int k) {
  if (p == null)         return p;
  if (k < p.key)         p.left  = remove(p.left, k);
  else if (k > p.key)    p.right = remove(p.right, k);
  else {
    if (p.left == null)  return p.right;
    if (p.right == null) return p.left;
    Node<V> q = parentSymAfter(p);
    if (q == p) {
      p.key   = p.right.key;
      q.right = q.right.right;
    } else {
      p.key   = q.left.key;
      q.left  = q.left.right;
    }
  }
  return p;
}
Node<V> parentSymAfter(Node<V> n) {
  if (p.right.left == null)   return p;
  p = p.right;
  while (p.left.left != null) p = p.left;
  return p;
}
```

=== Performance

Betrachte eine Map mit $n$ Entries, welcher mit einem binären Suchbaum
implementiert ist mit der Höhe $h$
- Benötigter Speicher ist $O(n)$
- Methoden `find`, `insert` und `remove` benötigen $O(h)$
- Die Höhe $h$ ist $O(n)$ im schlechtesten Fall und $O(log n)$ im besten Fall

=== Arithmetische Progression

Der Worst-Case tritt z.B. ein, wenn man aufsteigend sortierte Werte in einen
binäreren Such-Baum einfügt. Laut der _Gaussschen Summenformel_ $(n(n+1))/2$ ist
die Worst-Case Laufzeit somit $O(n^2)$.

$ 1 + 2 + 3 + ... + n = sum_(i=1)^n i = n^2/2 + n/2 = (n^2+n)/2 = (n(n+1))/2 $

== AVL Baum

Ein AVL Baum ist ein binärer Such-Baum, bei dem für jeden internen Knoten $v$
von $T$ gilt: die Höhe der Kinder von $v$ unterscheiden sich höchstens um $1$.
AVL Bäume sind balanciert.

Die Höhe eines AVL Baumes $T$, der $n$ Keys speichert, ist $O(log(n))$. Die
*minimale* Anzahl Knoten können wir als Funktion der Höhe $h$ definieren:
$
  n(1) = & 1 \
  n(2) = & 2 \
  n(h) = & 1 + n(h-1) + n(h-2) \
$
Dabei gilt:
$
  n(h-1) > & n(h-2) \
    n(h) > & 2n(h-2) \
    n(h) > & 2^(h/2 - 1) \
       h < & 2 log(n(h)) + 2 \
    => h ~ & O(log(n))
$

Balance:

$
  b(k)& = "Höhe"("links") - "Höhe"("rechts") \
  b(k)& in {-1, 0, 1} \
  -2 <= b(k)& <= 2 & & "Nach dem Einfügen eines neuen Knotens"
$

=== Einfügen

Wie beim binären Such-Baum. Verletzungen des AVL-Merkmals können beispielsweise
auftreten beim:
#grid(
  columns: (1fr, 1fr),
  [
    1. Einfügen eines Knotens in den linken Teilbaum des linken Sohnes \
    #diagram(
      spacing: (0pt, 1em),
      bnode((2, 0), [ ]),
      edge(),
      bnode((1, 1), [ ]),
      edge(),
      pbn((0, 2), [ ]),
      bnode((3, 1), [ ], stroke: none),
      edge((3, 0), (3, 2), "<->", [Höhenunterschied 2], label-side: left),
    )
  ],
  [
    2. Einfügen eines Knotens in den rechten Teilbaum des linken Sohnes \
      #diagram(
        spacing: (0pt, 1em),
        bnode((2, 0), [ ]),
        edge(),
        bnode((1, 1), [ ]),
        edge(),
        pbn((2, 2), [ ]),
        bnode((3, 1), [ ], stroke: none),
        edge((3, 0), (3, 2), "<->", [Höhenunterschied 2], label-side: left),
      )
  ],

  [
    3. Einfügen eines Knotens in den rechten Teilbaum des rechten Sohnes \
    #diagram(
      spacing: (0pt, 1em),
      bnode((0, 0), [ ]),
      edge(),
      bnode((1, 1), [ ]),
      edge(),
      pbn((2, 2), [ ]),
      bnode((3, 1), [ ], stroke: none),
      edge((3, 0), (3, 2), "<->", [Höhenunterschied 2], label-side: left),
    )
  ],
  [
    4. Einfügen eines Knotens in den linken Teilbaum des rechten Sohnes \
      #diagram(
        spacing: (0pt, 1em),
        bnode((1, 0), [ ]),
        edge(),
        bnode((2, 1), [ ]),
        edge(),
        pbn((1, 2), [ ]),
        bnode((3, 1), [ ], stroke: none),
        edge((3, 0), (3, 2), "<->", [Höhenunterschied 2], label-side: left),
      )
  ],
)

Nach dem Einfügen wandern wir vom neuen Knoten aus aufwärts, bis wir den ersten
Knoten $x$ finden, dessen Grosseltern $z$ ein unbalancierter Knoten ist und
balancieren den Baum aus.

=== Rotieren

```java
BinaryNode rotateWithLeftChild(BinaryNode k2) {
  BinaryNode k1 = k2.left;
  k2.left = k1.right;
  k1.right = k2;
  return k1;
}

BinaryNode doubleRotateWithLeftChild(BinaryNode k3) {
  k3.left = rotateWithRightChild(k3.left);
  return rotateWithLeftChild(k3);
}
```

Im Beispiel unten wird diese Rotation mit `k3` = $z$, `k2` = $y$ und `k1` = $x$
durchgeführt.

#exbox(title: ```java doubleRotateWithLeftChild(z);```, grid(
  columns: (1fr, auto, 1fr, auto, 1fr),
  align: center + horizon,
  diagram(
    spacing: (0pt, 1em),
    bnode((1, 0), $z$),
    edge(),
    edge((0, 1)),
    obn((2, 1), $T_3$),
    bnode((0, 1), $x$),
    edge(),
    edge((1, 2)),
    rbn((-1, 2), $T_0$),
    bnode((1, 2), $y$),
    edge(),
    edge((2, 3)),
    pbn((0, 3), $T_1$),
    bbn((2, 3), $T_2$),
  ),
  text(size: 2em, $arrow.ccw_x$),
  diagram(
    spacing: (0pt, 1em),
    bnode((1, 0), $z$),
    edge(),
    edge((0, 1)),
    obn((2, 1), $T_3$),
    bnode((0, 1), $y$),
    edge(),
    edge((-1, 2)),
    bbn((1, 2), $T_2$),
    bnode((-1, 2), $x$),
    edge(),
    edge((0, 3)),
    rbn((-2, 3), $T_0$),
    pbn((0, 3), $T_1$),
  ),
  text(size: 2em, $arrow.cw_z$),
  diagram(
    spacing: (0pt, 1em),
    bnode((2, 0), $y$),
    edge(),
    edge((4, 1)),
    bnode((0, 1), $x$),
    edge(),
    edge((1, 2)),
    rbn((-1, 2), $T_0$),
    pbn((1, 2), $T_1$),
    bnode((4, 1), $z$),
    edge(),
    edge((5, 2)),
    bbn((3, 2), $T_2$),
    obn((5, 2), $T_3$),
  ),
))

=== Trinode Umstrukturierungs-Algorithmus

Sei $x, y, z$ die (Inorder) geordnete Liste der Knoten. Man führe die nötigen
Rotationen durch, damit $b$ zum obersten Knoten des Baumes wird.

#exbox(
  title: ```java doubleRotateWithRightChild(x); ```,

  grid(
    columns: (1fr, auto, 1fr),
    align: center + horizon,
    diagram(
      spacing: (0pt, 1em),
      bnode((1, 0), $x$),
      edge(),
      edge((2, 1)),
      rbn((0, 1), $T_0$),
      bnode((2, 1), $z$),
      edge(),
      edge((1, 2)),
      obn((3, 2), $T_3$),
      bnode((1, 2), $y$),
      edge(),
      edge((2, 3)),
      pbn((0, 3), $T_1$),
      bbn((2, 3), $T_2$),
    ),
    [Doppel-Rotation\ #text(size: 2em, $arrow.cw_z quad arrow.ccw_x$)],
    diagram(
      spacing: (0pt, 1em),
      bnode((2, 0), $y$),
      edge(),
      edge((4, 1)),
      bnode((0, 1), $x$),
      edge(),
      edge((1, 2)),
      rbn((-1, 2), $T_0$),
      pbn((1, 2), $T_1$),
      bnode((4, 1), $y$),
      edge(),
      edge((5, 2)),
      bbn((3, 2), $T_2$),
      obn((5, 2), $T_3$),
    ),
  ),
)

#exbox(
  title: ```java rotateWithRightChild(x); ```,

  grid(
    columns: (1fr, auto, 1fr),
    align: center + horizon,

    diagram(
      spacing: (0pt, 1em),
      bnode((1, 0), $x$),
      edge(),
      edge((2, 1)),
      rbn((0, 1), $T_0$),
      bnode((2, 1), $y$),
      edge(),
      edge((3, 2)),
      pbn((1, 2), $T_1$),
      bnode((3, 2), $z$),
      edge(),
      edge((4, 3)),
      bbn((2, 3), $T_2$),
      obn((4, 3), $T_3$),
    ),
    [Einzel-Rotation\ #text(size: 2em, $arrow.ccw_x$)],
    diagram(
      spacing: (0pt, 1em),
      bnode((2, 0), $y$),
      edge(),
      edge((4, 1)),
      bnode((0, 1), $x$),
      edge(),
      edge((1, 2)),
      rbn((-1, 2), $T_0$),
      pbn((1, 2), $T_1$),
      bnode((4, 1), $z$),
      edge(),
      edge((5, 2)),
      bbn((3, 2), $T_2$),
      obn((5, 2), $T_3$),
    ),
  ),
)

Weitere Fälle sind symmetrisch.

=== Cut/Link Restrukturierungs-Algorithmus

Sei $x, y, z$ die (Inorder) geordnete Liste der Knoten, und sei
$(tr(T_0), tp(T_1), td(T_2), to(T_3))$ die Liste der vier Unterbäume von $x, y, z$.

+ Ersetze den Unterbaum mit Root $x$ durch den Unterbaum mit Root $y$.
+ Setze $x$ als linkes Kind von $y$ und $tr(T_0), tp(T_1)$ als den linken resp. rechten
  Unterbaum von $x$.
+ Setze $z$ als rechtes Kind von $y$ und $td(T_2), to(T_3)$ als den linken resp. rechten
  Unterbaum von $z$.

#grid(
  columns: (1fr, auto, 1fr),
  align: center + horizon,
  diagram(
    spacing: (0pt, 1em),
    bnode((1, 0), $x$),
    edge(),
    edge((2, 1)),
    rbn((0, 1), $T_0$),
    bnode((2, 1), $y$),
    edge(),
    edge((3, 2)),
    pbn((1, 2), $T_1$),
    bnode((3, 2), $z$),
    edge(),
    edge((2, 3)),
    obn((4, 3), $T_3$),
    bbn((2, 3), $T_2$),
  ),
  text(size: 2em, $arrow$),
  diagram(
    spacing: (0pt, 1em),
    bnode((2, 0), $y$),
    edge(),
    edge((4, 1)),
    bnode((0, 1), $x$),
    edge(),
    edge((1, 2)),
    rbn((-1, 2), $T_0$),
    pbn((1, 2), $T_1$),
    bnode((4, 1), $z$),
    edge(),
    edge((5, 2)),
    bbn((3, 2), $T_2$),
    obn((5, 2), $T_3$),
  ),
)

Alternativ:

+ Kreiere ein Array mit 7 Elementen und befülle es In-Order mit den Knoten und
  den Unterbäumen: #stack(dir: ltr, rb[$T_0$], bx[$x$], pb[$T_1$], bx[$y$], bb[$T_2$], bx[$z$], ob[$T_3$])
+ Baue den Baum schrittweise wieder auf (beginnend bei $y$)

```java
void rebalance(Position zPos) {
  while (!tree.isRoot(zPos)) {
    zPos = tree.parent(zPos);
    setHeight(zPos);
    if (isBalanced(zPos)) continue;
    Position xPos = tallerChild(tallerChild(zPos));
    zPos = tree.rebalance(xPos);
    setHeight(tree.leftChild(zPos));
    setHeight(tree.rightChild(zPos));
    setHeight(zPos);
  }
}
Position tallerChild(Position p)  {
  if(height(tree.leftChild(p)) >= height(tree.rightChild(p)))
    return tree.leftChild(p);
  else return tree.rightChild(p);
}
void setHeight(Position p)  {
  p.element().setHeight(1 + Math.max(height(tree.leftChild(p)),
                                     height(tree.rightChild(p))));
}
boolean isBalanced(Position p)  {
  int bf = height(T.leftChild(p)) - height(T.rightChild(p));
  return -1 <= bf && bf <= 1;
}
```

#todo[code]

=== Löschen

#todo[W2 S28..36]

Das Löschen eines Knotens $w$ beginnt wie im binären Suchbaum. Sein
Eltern-Knoten kann jetzt die Balance aus dem Gleichgewicht bringen, somit muss
eine Umstrukturierung stattfinden. Die Umstrukturierung kann eine neue Unbalance
hervorrufen bei Knoten höher im Baum. Somit muss die Balance weiter geprüft
werden bis die Wurzel von $T$ erreicht ist.

=== Performance

- Umstrukturierung ist $O(1)$
- `find` ist $O(log n)$ (= Höhe des Baumes)
- `insert` ist $O(log n)$ (`find` zu Beginn ist $O(log n)$, eventuelle
  Restrukturierungen $O(1)$)
- `delete` ist $O(log n)$ (`find` zu Beginn sowie eventuelle Restrukturierungen
  sind $O(log n)$)

== Splay Baum

Ein Splay Baum ist ein binärer Such-Baum, bei welchem nach einem Zugriff auf
einen Knoten dieser zur Root bewegt wird (jede Operation, auch Suche). Diese
neue Operation heisst `splay`. Bewegt einen Knoten zum Root unter Benutzung von
Rotationen.

Welcher Knoten wird "splayed" nach jeder Operation?

#table(
  columns: (auto, 1fr),
  table-header([Methode], [Splay Knoten]), ```java find(k)```,
  [
    Wenn Key gefunden, benutze diesen Knoten \
    Wenn Key nicht gefunden, benutze den Eltern-Knoten des externen Knoten am
    Ende
  ],
  ```java insert(k, v)```,

  [
    Benutze den neuen Knoten bei welchem der Entry eingefügt/ersetzt wurde
  ],
  ```java remove(k)```,

  [
    Benutze den Eltern-Knoten des internen Knotens welcher gelöscht wurde
  ],
)

"$x$ ist das links-rechts Grosskind": $x$ ist das linke Kind von seinem
Eltern-Knoten, welcher selber ein rechtes Kind ist von seinem Eltern-Knoten. $y$
ist $x$'s Eltern-Knoten; $z$ ist $y$'s Eltern-Knoten


#let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
  height: 3em,
  width: 8em,
)

#align(center, diagram(
  spacing: (6em, 4em),
  start((0, -1), [Starte mit\ Node $x$]),
  next(),
  decide((0, 0), [Ist $x$ Root?], name: <ixr>),
  yes(),
  no(<kvr>, bend: -20deg),
  end((1, -1), [Stop]),
  decide((1, 0), [Ist $x$ Kind\ von Root?], name: <kvr>),
  yes(bend: -20deg),
  no(<llg>),
  decide((2, 0), [Ist $x$ linkes\ Kind von Root?]),
  yes(label: tg[JA (zig)]),
  no(<lur>, label: tr[NEIN (zag)]),
  end((2, 1), [Rechtsrotation um Root]),
  end((2, -1), [Linksrotation um Root], name: <lur>),

  decide((1, 1), [$x$ links-links\ Grosskind?], name: <llg>),
  yes(label: tg[JA (zig-zig)]),
  no(<rrg>),
  desc((-.5, 1), [Rechts um $z$,\ Rechts um $y$]),
  next((-1, 1), marks: ()),

  decide((1, 2), [$x$ rechts-rechts\ Grosskind?], name: <rrg>),
  yes(label: tg[JA (zag-zag)]),
  no(<rlg>),
  desc((-.5, 2), [Links um $z$,\ Links um $y$]),
  next((-1, 2), marks: ()),

  decide((1, 3), [$x$ rechts-links\ Grosskind?], name: <rlg>),
  yes(label: tg[JA (zag-zig)]),
  no(<lrg>),
  desc((-.5, 3), [Rechts um $z$,\ Links um $y$]),
  next((-1, 3), marks: ()),

  decide((1, 4), [$x$ links-rechts\ Grosskind?], name: <lrg>),
  yes(label: tg[JA (zig-zag)]),
  desc((-.5, 4), [Links um $z$,\ Rechts um $y$]),
  next((-.5, 4), (-1, 4), (-1, 0), <ixr>),
))

=== Performance

- `splay` ist $O(h)$
  - Durchschnittlich: $O(log n)$, Für oft besuchte Knoten wesentlich schneller
  - Worst-Case: $O(h)$ Rotationen, jede mit $O(1)$


= Sorting

== Merge Sort

Merge-sort ist ein Sortier-Algorithmus basierend auf dem Divide-and-Conquer
Paradigma.

/ Divide: Input-Daten $S$ in zwei getrennte Teilmengen $S_1$ und $S_2$ von je
  $n/2$ Elementen aufteilen
/ Recur: Die Teilprobleme mit $S_1$ and $S_2$ rekursiv lösen
/ Conquer: Mischen der Lösungen von $S_1$ und $S_2$ in die Lösung von $S$

=== Conquer

Mischen zweier sortierter Sequenzen von je $n/2$ Elemente mit double-linked
Listen: $O(n)$ Laufzeit

```java
void merge(int[] s1, int[] s2, int[] result) {
  int i = 0, j = 0, k = 0;
  while (i < s1.length && j < s2.length) {
    if (s1[i] <= s2[j]) result[k++] = s1[i++];
    else                result[k++] = s2[j++];
  }
  while (i < s1.length) result[k++] = s1[i++];
  while (j < s2.length) result[k++] = s2[j++];
}
```

=== Merge-Sort Baum

Die Ausführung eines Merge-Sort kann als binärer Baum dargestellt werden:
- Jeder Knoten representiert einen rekursiven Aufruf des Merge-Sort und enthält
  - unsortierte Sequenz vor der Ausführung und der Aufteilung
  - sortierte Sequenz nach dem Ende der Ausführung
- die Wurzel entspricht dem initialen Aufruf
- die Blätter sind Aufrufe auf Teilsequenzen der Grösse 0 oder 1

#align(center, diagram(
  node((1.5, 0), [7294 $->$ 2479]),
  edge(),
  edge((2.5, 1)),
  node((0.5, 1), [72 $->$ 27]),
  edge(),
  edge((1, 2)),
  node((0, 2), [7 $->$ 7]),
  node((1, 2), [2 $->$ 2]),
  node((2.5, 1), [94 $->$ 49]),
  edge(),
  edge((3, 2)),
  node((2, 2), [9 $->$ 9]),
  node((3, 2), [4 $->$ 4]),
))

=== Nicht-Rekursive implementierung

```java
void mergeSort(Object[] orig, Comparator c) {
  Object[] in = new Object[orig.length];
  System.arraycopy(orig,0,in,0,in.length);    // copied temporary array
  Object[] out = new Object[in.length];       // output array
  Object[] temp;                              // temp array for swapping
  int n = in.length;
  for (int i=1; i < n; i*=2) {                // sorts all length-2*i runs
    for (int j=0; j < n; j+=2*i)              // merges two length-i pair
      merge(in,out,c,j,i); // merge from in to out two length-i runs at j
    temp = in; in = out; out = temp;          // swap arrays for next iter
  }
  System.arraycopy(in,0,orig,0,in.length);    // re-copy sorted "in" array
}
void merge(Object[] in, Object[] out, Comparator c, int start, int inc) {
  // merge in[start..start+inc-1] and in[start+inc..start+2*inc-1]
  int x = start;                              // index into run #1
  int end1 = Math.min(start+inc, in.length);  // boundary for run #1
  int end2 = Math.min(start+2*inc, in.length);// boundary for run #2
  int y = start+inc;                          // index into run #2
  int z = start;                              // index into the out array
  while (x < end1 && y < end2)
    if (c.compare(in[x],in[y]) <= 0) out[z++] = in[x++];
    else                             out[z++] = in[y++];
  if (x < end1)                               // first run didn't finish
    System.arraycopy(in, x, out, z, end1 - x);
  else if (y < end2)                          // second run didn't finish
    System.arraycopy(in, y, out, z, end2 - y);
}
```

=== Performance

- Die Höhe $h$ des Merge-Sort Baumes ist $O(log n)$
  - bei jedem rekursiven Aufruf: Aufteilung in zwei Hälften
- Der Gesamt-Aufwand aller Knoten einer Tiefe $i$ ist $O(n)$:
  - Aufteilung und Mischen von $2^i$ Sequenzen der Grösse $n/2^i$
  - $2^i+1$ rekursive Aufrufe
- Somit: totale Laufzeit des Merge-Sort ist $O(n log n)$

== Quicksort

Quick-sort ist ein Sortier-Algorithmus basierend auf dem Divide-and-Conquer
Paradigma:
/ Divide: Auswahl eines zufälligen Elementes $x$ (Pivot) und Aufteilung von $S$
  in
  - $L$ Elemente kleiner als $x$
  - $E$ Elemente gleich $x$
  - $G$ Elemente grösser als $x$
/ Recur: sortiere $L$ und $G$
/ Conquer: vereine $L$, $E$ and $G$

=== Partitionierung

Entferne jeweils ein Element $y$ von $S$ und füge es ein in $L$, $E$ oder $G$,
abhängig vom Resultat des Vergleichens mit dem Pivot $x$.

=== Tree

Die Ausführung eines Quick-Sort kann als binärer Baum dargestellt werden. Jeder
Knoten repräsentiert einen rekursiven Aufruf des Quick-Sort und enthält:
- unsortierte Sequenz vor der Ausführung und sein Pivot
- sortierte Sequenz und sein Pivot nach dem Ende der Ausführung
Die Wurzel entspricht dem initialen Aufruf und die Blätter sind Aufrufe auf
Teilsequenzen der Grösse 0 or 1.

#align(center, diagram(
  node((1.5, 0), [749#emph[6]2 $->$ 24#emph[6]79]),
  edge(),
  edge((2.5, 1)),
  node((0.5, 1), [#emph[4]2 $->$ 2#emph[4]]),
  edge(),
  edge((1, 2)),
  node((0, 2), [2 $->$ 2]),
  node((1, 2), "         "),
  node((2.5, 1), [#emph[7]9 $->$ #emph[7]9]),
  edge(),
  edge((3, 2)),
  node((2, 2), "         "),
  node((3, 2), [9 $->$ 9]),
))

=== In-Place

#[
  #let h = $tr(h)$
  #let k = $tp(k)$
  #let x = $td(x)$

  Quick-Sort kann "In-Place" implementiert werden. Im Partitionierungs-Schritt
  werden die Elemente der Input-Sequenz derart umgeordnet, dass:
  - die Elemente $<=$ Pivot einen Index kleiner als #h haben
  - die Elemente $>=$ Pivot einen Index grösser als #k haben
  Die rekursiven Calls betrachten:
  - Elemente mit Index kleiner als #h
  - Elemente mit Index grösser als #k

  / Ablauf der Partitionierung:
    #stack(
      dir: ttb,
      stack(
        dir: ltr,
        nb[#h],
        ..range(15).map(_ => nb[]),
        nb[#k],
      ),
      stack(
        dir: ltr,
        rb[3],
        bx[2],
        bx[5],
        bx[1],
        bx[0],
        bx[7],
        bx[3],
        bx[5],
        bx[9],
        bx[2],
        bx[7],
        bx[9],
        bx[8],
        bx[9],
        bx[7],
        bb[6],
        pb[9],
        nb(width: 8em)[#td[pivot $= x = 6$]],
      ),
      [
        #v(1em)
        Wiederholung bis #h und #k sich kreuzen:
        - #h nach rechts bis zu einem Element $> #x$ oder gekreuzt
        - #k nach links bis zu einem Element $< #x$ oder gekreuzt
        - Wenn #h und #k noch nicht gekreuzt: Elemente mit Indizes #h und #k
          vertauschen
      ],
      stack(
        dir: ltr,
        ..range(5).map(_ => nb[$tr(->)$]),
        nb[#h],
        ..range(3).map(_ => nb[]),
        nb[#k],
        ..range(7).map(_ => nb[$tp(<-)$]),
      ),
      stack(
        dir: ltr,
        bx[3],
        bx[2],
        bx[5],
        bx[1],
        bx[0],
        rb[7],
        bx[3],
        bx[5],
        bx[9],
        pb[2],
        bx[7],
        bx[9],
        bx[8],
        bx[9],
        bx[7],
        bb[6],
        bx[9],
      ),
      stack(
        dir: ltr,
        bx[3],
        bx[2],
        bx[5],
        bx[1],
        bx[0],
        pb[2],
        bx[3],
        bx[5],
        bx[9],
        rb[7],
        bx[7],
        bx[9],
        bx[8],
        bx[9],
        bx[7],
        bb[6],
        bx[9],
      ),
      [
        #v(1em)
        Pivot vertauschen mit Element bei Index:
        - Wenn Pivot in L-Sequenz (links): #k
        - Wenn Pivot in G-Sequenz (rechts): #h
        #v(1em)
      ],
      stack(
        dir: ltr,
        bx[3],
        bx[2],
        bx[5],
        bx[1],
        bx[0],
        pb[2],
        bx[3],
        bx[5],
        bx[9],
        bb[6],
        bx[7],
        bx[9],
        bx[8],
        bx[9],
        bx[7],
        rb[7],
        bx[9],
      ),
    )

  ```java
  void quickSort(Object[] S, Comparator c) {
    if (S.length < 2) return;           // array is already sorted
    quickSortStep(S, c, 0, S.length-1); // recursive sort method
  }
  void quickSortStep(Object[] S, Comparator c, int l, int r) {
    if (l >= r) return;                 // the indices have crossed
    Object temp;                        // temp object used for swapping
    Object pivot = S[r];
    int h = l;                          // will scan rightward
    int k = r - 1;                      // will scan leftward
    while (h <= k) {
      while (h <= k && c.compare(S[h], pivot) <= 0) h++;
      while (k >= h && c.compare(S[k], pivot) >= 0) k--;
      if (h < k) {                      // both elements were found
        // swap these elements
        temp = S[k]; S[k] = S[h]; S[h] = temp;
      }
    }
    // swap pivot with the element at h
    temp = S[r]; S[r] = S[h]; S[h] = temp;
    // the pivot is now at h, so recurse
    quickSortStep(S, c, l, h - 1);
    quickSortStep(S, c, k + 1, r);
  }
  ```
]

=== Performance

/ Aufteilung:
  Jedes Einfügen und Entfernen jeweils am Anfang oder am Ende der Sequenz:
  $O(1)$. Die Aufteilung des Quick-Sort benötigt somit: $O(n)$
/ Worst-Case:
  Worst-Case tritt auf, wenn das Pivot das Minimum- oder Maximum-Element ist.
  Eines von $L$ oder $G$ hat dann die Länge $n - 1$, das andere $0$. Die
  Laufzeit ist proportional zu der Summe
  $
    n + (n + 1) + ... + 2 + 1 =
    sum_(i=0)^n i = (n^2+n)/2 tilde O(n^2)
  $
/ Erwartet:
  Ein rekursiver Aufruf von Quick-Sort auf einer Sequenz der Länge $s$ ist ein
  Good call, wenn die Länge von $L$ und $G$ beide kleiner als $3/4
  s$ sind, oder ein Bad call, wenn entweder $L$ oder $G$ länger als $3/4 s$ ist.
  Ein Aufruf ist "good" mit einer Wahrscheinlichkeit von $1/2$. \
  Mit der erwarteten Höhe des Quick-Sort Baumes von $O(log n)$ und dem
  Gesamtaufwand für alle Knoten von $O(n)$ ergibt sich die totale Laufzeit von
  $O(n log n)$

== Vergleichsbasierte Sortierung

Viele Sortier-Algoritmen sind vergleichsbasiert, wzB. Bubble-Sort,
Selection-Sort, etc.

Eine untere Grenze (Lower Bound) der Laufzeit kann für alle Algorithmen
hergeleitet werden, welche Vergleiche benutzen um $n$ Elemente
$x_1, x_2, ..., x_n$ zu sortieren, in dem man die Anzahl der Vergleiche zählt.
Jeder mögliche Durchgang des Algorithmus korrespondiert mit einem
Wurzel-zu-Blatt Pfad in einem Entscheidungs-Baum.

Die Höhe des Entscheidungs-Baumes entspricht der unteren Grenze der Laufzeit. Da
$n!$ Blätter vorhanden sind, beträgt die Höhe mindestens $log (n!)$.

#align(center, diagram(
  spacing: (0em, 2em),
  node((3, 0), $x_i < x_j$),
  edge("-|>", $top$),
  edge((5, 1), "-|>", $bot$),
  node((1, 1), $x_a < x_b$),
  edge("-|>", $top$),
  edge((2, 2), "-|>", $bot$),
  node((0, 2), $x_e < x_f$),
  node((2, 2), $x_k < x_l$),
  node((5, 1), $x_c < x_d$),
  edge("-|>", $top$),
  edge((6, 2), "-|>", $bot$),
  node((4, 2), $x_m < x_o$),
  node((6, 2), $x_p < x_q$),
  edge((-1, 3), (7, 3), "<|-|>", $n!$),
  node((-1, 2), stroke: none, " "),
  edge((-1, 3), (-1, 0), "<|-|>", $log(n!)$),
))


Jeder Vergleichs-basierte Sortier-Algorithmus hat also eine minimale Laufzeit
von $log(n!)$. Gemäss Stirling-Annäherung
$
  n! ~ sqrt(2 pi n) (n/e)^n, quad n -> oo \
$
ist somit
$
      log(n!) ~ & log(sqrt(2 pi n)) + n log(n/e) = 1/2 log(2 pi n) + n log(n) - n \
  <=> log(n!) ~ & O(n log(n)) \
$
oder alternativ, da
$
  n! >= & (n/2)^(n/2) \
$
kann man herleiten, dass
$
     log(n!) >= & log((n/2)^(n/2)) = n/2 log(n/2) \
  <=> log(n!) ~ & O(n log (n))
$
$=>$ Vergleichs-basierte Sortierung hat eine untere Grenze der Laufzeit von
$Omega (n log(n))$. ($O$ = grösser gleich, $Omega$ = kleiner gleich).

== Bucket-Sort

Sei $S$ eine Sequenz von $n$ $(k,v)$ Entries mit Key im Bereich von $[0, N -
  1]$. Bucket-Sort benutzt die Keys als Index in einem Hilfs-Array $B$ von
Sequenzen.
/ Phase 1: $S$ leeren durch Verschieben jedes Eintrags $(k,v)$ in sein Bucket
  $B_k$
/ Phase 2: Für $i in {0, ..., N - 1}$, verschiebe Entries von $B_i$ an das Ende
  von $S$
#exbox(
  grid(
    columns: (2fr, 1fr),
    align: center,
    {
      let bx = bx.with(width: 3em)
      stack(
        dir: ltr,
        bx[$(3, 3)$],
        bx[$(1, 7)$],
        bx[$(3, 9)$],
        bx[$(1, 1)$],
        bx[$(5, 5)$],
        bx[$(3, 15)$],
      )
      [ $=>$ ]
      stack(
        dir: ltr,
        bx[$(1, 7)$],
        bx[$(1, 1)$],
        bx[$(3, 3)$],
        bx[$(3, 9)$],
        bx[$(3, 15)$],
        bx[$(5, 5)$],
      )
    },
    diagram(
      spacing: (0pt, 0pt),
      ibnode((0, 0), `[0]`),
      ibnode((1, 0), `[1]`, name: <i1>),
      ibnode((2, 0), `[2]`),
      ibnode((3, 0), `[3]`, name: <i3>),
      ibnode((4, 0), `[4]`),
      ibnode((5, 0), `[5]`, name: <i5>),

      bnode((0, 1), stroke: none),

      bnode((1, 2), `7`, name: <o1>),
      bnode((1, 3), `1`),

      bnode((3, 2), `3`, name: <o3>),
      bnode((3, 3), `9`),
      bnode((3, 4), `15`),

      bnode((5, 2), `5`, name: <o5>),

      edge(<i1>, <o1>, "-|>"),
      edge(<i3>, <o3>, "-|>"),
      edge(<i5>, <o5>, "-|>"),
    ),
  ),
)

```java
void bucketSort(String[] data, int index) {
  var bs = (LinkedList<String>[]) new LinkedList<?>[1 + ('z' - 'a' + 1)];
  for (int i = 0; i < bs.length; i++)
    bs[i] = new LinkedList<String>();
  for (int i = 0; i < data.length; i++) {
    String s = data[i];
    int k = 0;
    if (s.length() > index) {
      char c = s.charAt(index);
      k = c - 'a' + 1;
    }
    bs[k].addLast(s);
  }
  int i = 0;
  for (LinkedList<String> bucket : bs)
    for (String s : bucket) {
      data[i] = s;
      i++;
    }
}
```

=== Eigenschaften

- Keys werden als Indices in einem Array benutzt und können somit nicht
  beliebige Objekte sein.
- Es ist kein externer Comparator nötig.
- _Stabile_ Sort Eigenschaft: Die relative Ordnung von zwei Entries mit dem selben
  Key werden durch den Algorithmus nicht verändert.

=== Erweiterungen

/ Integer Keys im Bereich $[a, b]$: Stecke Entry $(k, v)$ in Bucket $B_(k − a)$.
/ String-Keys: Sei $D$ ein Set von möglichen Strings, wobei $D$ eine konstante
  Grösse hat (z.B. die Namen der 50 U.S. Staaten)
  - Sortiere $D$ und berechne den Index $r(k)$ jedes Strings $k$ von $D$ in der
    sortierten Sequenz
  - Füge Entry $(k, v)$ in Bucket $B_r(k)$ ein

=== Performance

- Phase 1 benötigt $O(n)$
- Phase 2 benötigt $O(N + n)$
Insgesamt braucht es also $O(N + n)$

== Lexikographisch

=== Ordnung

Die lexikographische Ordnung von zwei $d$-Tupels ist rekursiv definiert als:
$
                         (x_1, x_2, ..., x_d) < & (y_1, y_2, ..., y_d) \
  x_1 < y_1 or (x_1 = y_1 and (x_2, ..., x_d) < & (y_2, ..., y_d))
$

=== Sortierung

- Sei $C_i$ der Comparator welcher zwei Tupel nach ihrer $i$-ten Dimension
  vergleicht.
- Sei $"stableSort"(S, C)$ ein stabiler Sortier-Algorithmus welcher den
  Comparator $C$ benutzt.
- Lexikographische-Sortierung sortiert eine Sequenz von $d$-Tupeln in
  lexikographischer Ordnung, indem $d$-mal stableSort, je einmal pro Dimension,
  durchgeführt wird.
- Lexikographische-Sortierung läuft in $O(d*T(n))$ Zeit, wobei $T(n)$ die
  Laufzeit von $"stableSort"$ ist.

#exbox(title: $(7,4,6), (5,1,5), (2,4,6), (2,1,4), (3,2,4)$, align(center, grid(
  columns: 6,

  $i=3$,
  $(2,1,tr(4))$,
  $(3,2,tr(4))$,
  $(5,1,tr(5))$,
  $(7,4,tr(6))$,
  $(2,4,tr(6))$,

  $i=2$,
  $(2,tr(1),4)$,
  $(5,tr(1),5)$,
  $(3,tr(2),4)$,
  $(7,tr(4),6)$,
  $(2,tr(4),6)$,

  $i=1$,
  $(tr(2),1,4)$,
  $(tr(2),4,6)$,
  $(tr(3),2,4)$,
  $(tr(5),1,5)$,
  $(tr(7),4,6)$,
)))

== Radix-Sort

Radix-Sort ist eine Spezialisierung des lexikographischen-Sort, welcher
Bucket-Sort als stabilen Sortier-Algorithmus für jede Dimension benutzt.

Radix-Sort ist anwendbar für Tupel mit Integer-Keys im Bereich $[0, N − 1]$ in
jeder Dimension $i$ und läuft in $O(d( n + N))$ Zeit.

```java
void radixSort(String[] data) {
  int maxlen = -1;
  for (String s : data)
    if (s.length() > maxlen)
      maxlen = s.length();
  for (int i = maxlen - 1; i >= 0; i--)
    bucketSort(data, i);
}
```

=== Binäre Zahlen

Gebeben sei eine Sequenz von $n$ $b$-Bit Integers
$x = x_(b - 1) ... x_1 x_0$.
Jedes Element wird als $b$-Tupel von Integern im Bereich ${0, 1}$ dargestellt.
Darauf wendet man den Radix-Sort mit $N = 2$ an.
Diese Anwendung des Radix-Sort-Algorithmus läuft in $O(b dot n)$ Zeit.
Eine Sequenz von 32-Bit Integers kann somit in linearer Zeit sortiert werden.


== Zusammenfassung

#table(
  columns: 3,
  table-header([Algorithmus], [Zeitverhalten], [Bemerkungen]),
  [selection-sort],
  $O(n^2)$,

  [
    - langsam
    - in-place
    - für kleine Data Sets ($< 1K$)
  ],
  [insertion-sort],
  $O(n^2)$,

  [
    - langsam
    - in-place
    - für kleine Data Sets ($< 1K$)
  ],
  [quick-sort],
  $O(n log n)$,

  [
    - schnellster
    - in-place
    - für grosse Data Sets ($1K - 1M$)
  ],
  [heap-sort],
  $O(n log n)$,

  [
    - schnell
    - in-place
    - für grosse Data Sets ($1K - 1M$)
  ],
  [merge-sort],
  $O(n log n)$,

  [
    - schnell
    - sequentieller Datenzugriff
    - für riesige Data Sets ($> 1M$)
  ],

  [bucket-sort],
  $O(n+N)$,
  [
    - Benötigt Integer als Keys
    - Stabil
  ],

  [lexikographic-sort],
  [$O(d dot T(n))$, wobei $T(n)$ der einzelnen
    Sortierung des anderen Algorithmus ist],
  [
    - Benötigt Integer als Keys
    - In-place
    - Stabil
  ],

  [radix-sort],
  $O(d dot (n + N))$,
  [
    - Benötigt Integer oder Bits als Keys
    - In-place
    - Stabil
  ],
)

= Pattern matching

== Strings

Ein _Alphabet_ $Sigma$ ist ein Set von möglichen Zeichen für eine Familie von
Strings, z.B. ASCII.

Sei $T$ ein String der Länge $m$.
/ Substring: Ein Substring ${T_i, ..., T_j}$ von $T$ ist die Subsequenz von $T$,
  bestehend aus den Zeichen mit Index zwischen und inklusiv $i$ und $j$.
/ Präfix: Ein Präfix von $T$ ist ein Substring vom Typ ${T_0, ..., T_j}$
/ Suffix: Ein Suffix von $T$ ist ein Substring vom Typ ${T_i, ..., T_(m-1)}$

Gegeben: Strings $T$ (Text) und $P$ (Pattern, Muster).

Das Pattern-Matching Problem besteht darin, einen Substring in $T$ zu finden,
der mit $P$ übereinstimmt.

== Brute-Force Pattern Matching

Der Brute-Force Pattern Matching Algorithmus vergleicht das Pattern $P$ mit dem
Text $T$ für jede mögliche Position von $P$ relativ zu $T$, bis entweder
- eine Übereinstimmung gefunden wurde, oder
- alle möglichen Platzierungen des Patterns ausprobiert wurden.

```java
int bruteForceMatch(String text, String pattern) {
  int i = 0, n = text.length(), m = pattern.length();
  for (int i = 0; i < n - m; i++) {
    int j = 0;
    while (j < m && text.charAt(i + j) == pattern.at(j)) j++;
    if (j == m) return i;           // match
  }
  return -1;                        // no match
}
```

=== Performance

Brute-Force Pattern Matching benötigt $O(n m)$ Zeit.

== Boyer-Moore

=== Heuristiken

Der Boyer-Moore Pattern Matching Algorithmus basiert auf zwei Heuristiken:
/ Looking-Glass: Vergleiche $P$ der Länge $n$ mit einer Subsequenz von $T$ der
  Länge $m >= n$. Starte dabei am Ende des Patterns
  ($P_(n - 1), space T_(n - 1)$).
/ Character-Jump: Falls bei $T_i = c$ keine Übereinstimmung:
  - falls $P$ das Zeichen $c$ enthält, verschiebe $P$ bis das letzte Auftreten
    von $c$ in $P$ mit $T_i$ übereinstimmt.
  - sonst, verschiebe $P$ bis $P_0$ mit $T_(i + 1)$ übereinstimmt.

=== Algorithmus

+ Ist bereits das erste verglichene Textsymbol ein Symbol, das im Muster
  überhaupt nicht vorkommt, so kann das Muster um $m$ Positionen hinter dieses
  Symbol weitergeschoben werden. (Beispiel: #tr[2, 3, 4, 5])
+ Falls eine Ungleichheit auftritt, das fehlerhafte Zeichen aber an anderer
  Stelle im Muster vorkommt, dann kann das Muster nur so weit geschoben werden,
  bis dieses Vorkommen ("die andere Stelle") auf das Textsymbol ausgerichtet
  ist. (Beispiel: #tp[1#{ sym.arrow }2, 6#{ sym.arrow }7])

#let nbs = n => range(n).map(_ => nb[])
#exbox(
  title: [```re /rithm/``` (Anzahl Vergleiche: 11)],

  align(center, grid(
    gutter: 0pt,
    columns: 29,
    ..nbs(5),
    nb[#tp[1#{ sym.arrow }2]],
    ..nbs(18),
    nb[#tp[6#{ sym.arrow }7]],
    ..nbs(4),
    ..nbs(5), nb[#tr[1]], nb[],
    nb[#tr[2]], ..nbs(4), nb[#tr[3]],
    ..nbs(4),
    nb[#tr[4]],
    ..nbs(4),
    nb[#tr[5]],
    nb[],
    nb[#tg[11]],
    nb[#tg[10]],
    nb[#tg[9]],
    nb[#tr[6],#tg[8]],
    nb[#tg[7]],
    nb[],
    bx[a],
    bx[ ],
    bx[p],
    bx[a],
    bx[t],
    bx[t],
    bx[e],
    bx[r],
    bx[n],
    bx[ ],
    bx[m],
    bx[a],
    bx[t],
    bx[c],
    bx[h],
    bx[i],
    bx[n],
    bx[g],
    bx[ ],
    bx[a],
    bx[l],
    bx[g],
    bx[o],
    gb[r],
    gb[i],
    gb[t],
    gb[h],
    gb[m],
    nb[1], bx[r], bx[i], bx[t], bx[h], rb[m], ..nbs(23),
    nb[2], ..nbs(2), bx[r], bx[i], pb[t], bx[h], rb[m], ..nbs(21),
    nb[3], ..nbs(7), bx[r], bx[i], bx[t], bx[h], rb[m], ..nbs(16),
    nb[4], ..nbs(12), bx[r], bx[i], bx[t], bx[h], rb[m], ..nbs(11),
    nb[5], ..nbs(17), bx[r], bx[i], bx[t], bx[h], rb[m], ..nbs(6),
    nb[6], ..nbs(22), bx[r], bx[i], bx[t], bx[h], rb[m], ..nbs(1),
    nb[7], ..nbs(23), pb[r], bx[i], bx[t], bx[h], gb[m],
    nb[8], ..nbs(23), bx[r], bx[i], bx[t], gb[h], gb[m],
    nb[9], ..nbs(23), bx[r], bx[i], gb[t], gb[h], gb[m],
    nb[10], ..nbs(23), bx[r], gb[i], gb[t], gb[h], gb[m],
    nb[11], ..nbs(23), gb[r], gb[i], gb[t], gb[h], gb[m],
  )),
)
#grid(
  columns: 2,
  [
    Nicht immer liefert diese Strategie ein gutes Ergebnis. In folgender
    Situation hat der Vergleich $a-b$ einen Mismatch ergeben. Eine Ausrichtung
    des letzten Vorkommens des $a$ im Muster auf das $a$ im Text würde eine
    negative Verschiebung ergeben. Man behilft sich indem man stattdessen um $1$
    schiebt.
  ],
  grid(
    gutter: 0pt,
    columns: 10,
    ..nbs(4),
    nb[#tr[3]],
    nb[#tg[2]],
    nb[#tg[1]],
    ..nbs(5),
    bx[a],
    bx[b],
    bx[a],
    bx[a],
    bx[b],
    bx[a],
    bx[b],
    bx[a],
    nb[1,2,3],
    nb[],
    bx[c],
    bx[a],
    rb[b],
    gb[a],
    gb[b],
    ..nbs(3),
    nb[#tr[#math.cancel[4]]],
    bx(stroke: colors.red)[#tr[c]],
    bx(stroke: colors.red)[#tr[a]],
    bx(stroke: colors.red)[#tr[b]],
    pb(stroke: colors.red)[#tr[a]],
    bx(stroke: colors.red)[#tr[b]],
    ..nbs(4),
    nb[4],
    nb[],
    nb[$->$],
    bx[c],
    bx[a],
    bx[b],
    pb[a],
    bx[b],
    ..nbs(2),
  ),
)

=== Die Last-Occurrence Funktion

Boyer-Moore's Algorithmus analysiert zuerst das Pattern $P$ und das Alphabet
$Sigma$, um die "last-occurrence" Funktion $L$ aufzubauen. Diese bildet $Sigma$
auf Integers ab, wobei $L(c)$ wie folgt definiert ist:
$
  L : & Sigma -> NN_0 union {-1} \
  L(c) = & cases(max_i { i | P_i = c } space &"falls" c "in" P "vorkommt", -1 & "sonst")
$

#exbox(grid(
  columns: (1fr, 1fr),
  align: center + horizon,
  $
    Sigma = & {a, b, c, d} \
        P = & a b a c a b \
  $,
  grid(
    columns: 5,
    gutter: 0pt,
    nb(width: 3em)[$c$], bx[$a$], bx[$b$], bx[$c$], bx[$d$],
    nb(width: 3em)[$L(c)$], bx[$4$], bx[$5$], bx[$3$], bx[$-1$],
  ),
))
Die Funktion $L(c)$ lässt sich darstellen als ein Array, dessen Indices durch
numerische Werte des Alphabets gegeben sind. Sie lässt sich in $O(m + s)$
berechnen, wobei $m = abs(P)$ und $s = abs(Sigma)$.

```java
int lastOccurrenceFunction(String pattern) {
  int[] res = new int[128];                  // nr of ASCII chars
  for (int i = 0; i < res.length; i++)       res[i] = -1;
  for (int i = 0; i < pattern.length(); i++) last[pattern.charAt(i)] = i;
  return res;
}
```

=== Berechnung der Verschiebung

Falls $T_i in P$, also $L(T_i) > -1$: \
#h(2em) Berechne das neue, verschobene #h(5em) $i_"new" = i+m - (L(T_i)+1)$ \
Falls $T_i in P$, also $L(T_i) > -1$, aber bereits vorbei: \
#h(2em) Schiebe Pattern um eine Stelle nach vorne #h(1em) $i_"new" = i + m - j$

```java
int boyerMooreMatch(String text, String pattern) {
  int[] last = lastOccurrenceFunction(pattern);
  int m = pattern.length(), n = text.length(), i = m - 1, j = i;
  do {
    if (text.charAt(i) == pattern.charAt(j)) {
      if (j == 0) return i;                 // match at i
      i--; j--;
    } else {                                // character jump
      int l = last[text.charAt(i)];
      i = i + m - Math.min(j, l + 1);
      j = m - 1;
    }
  } while (i < n);
  return -1;                                // no match
}
```

#exbox(
  table(
    columns: (1fr, 1fr),
    align: center + horizon,
    [Case 1: $j <= 1 + l$], [Case 2: $1 + l <= j$],
    grid(
      columns: 10,
      gutter: 0pt,
      ..nbs(4), nb[$i, j$], nb[$l$], ..nbs(4),
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$a$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      nb[], bx[$...$], bx[$...$], bx[$...$], rb[$b$], bx[$a$], ..nbs(5),
      nb[$->$], bx[$...$], bx[$...$], bx[$...$], bx[$b$], bx[$a$],
      ..nbs(5), grid.cell(colspan: 3, $stretch(<->, size: #4.5em)_j$),
      grid.cell(colspan: 2, $stretch(<->, size: #3em)_(m - j)$),
    ),
    grid(
      columns: 10,
      gutter: 0pt,
      nb[], nb[$l$], ..nbs(2), nb[$i,j$], ..nbs(5),
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$a$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      bx[$...$],
      nb[], bx[$a$], bx[$...$], bx[$...$], rb[$b$], bx[$...$], ..nbs(8),
      pb[$a$], bx[$...$], bx[$...$], bx[$b$], bx[$...$],
      ..nbs(5), grid.cell(colspan: 1, $stretch(<->, size: #1.5em)_(1 + l)$),
      grid.cell(colspan: 4, $stretch(<->, size: #6em)_(m - (1 + l))$),
    ),
  ),
)

=== Performance

- Boyer-Moore's Algorithmus benötigt $O(n dot m + s)$
  - Beispiel (Worst Case): $T = "aaa…a", space P = "baaa"$

Meistens signifikant schneller als der Brute-Force Algorithmus (angewandt auf Textanalysen)
Der Worst-Case kommt vor allem bei Bild- und DNA-Sequenzen vor und ist bei Text unwahrscheinlich.

== Knuth-Morris-Pratt (KMP)

Der Algorithmus vergleicht das Muster gegen den Text von links-nach-rechts, aber
schiebt das Muster intelligenter als der Brute-Force Algorithmus.

=== Fehl-Funktion

In einer Vorlaufsphase (Preprocessing) sucht der Algorithmus Übereinstimmungen
von Präfixes des Musters im Muster selbst.

Die Fehl-Funktion (failure function) $F(j)$ ist definiert als die
Grösse des längsten Präfixes von ${P_0,...,P_j}$ , so dass dieser auch Suffix
von ${P_1,...,P_j}$ ist. (Beantwortet bei Nichtübereinstimmung die Frage:
Was ist das Maximum um das Muster zu verschieben um redundante Vergleiche zu
vermeiden?)

KMP modifiziert den Brute-Force Algorithmus so, dass bei einer
Differenz $P_j != T_i$ der Index $j$ gesetzt wird mit: $j <- F(j − 1)$

#exbox(title: [```re /abaaba/```], grid(
  align: center,
  columns: (1fr, 1fr),
  grid(
    columns: 7,
    gutter: 0pt,
    nb(width: 3em)[$j$], bx[$0$], bx[$1$], bx[$2$], bx[$3$], bx[$4$], bx[$5$],
    nb(width: 3em)[$P_j$], bx[$a$], bx[$b$], bx[$a$], bx[$a$], bx[$b$], bx[$a$],

    nb(width: 3em)[$F(j)$],
    bx[$0$],
    bx[$0$],
    bx[$1$],
    bx[$1$],
    bx[$2$],
    bx[$3$],
  ),
  grid(
    columns: 11,
    gutter: 0pt,
    bx[$...$],
    bx[$a$],
    bx[$b$],
    bx[$a$],
    bx[$a$],
    bx[$b$],
    bx[$x$],
    bx[$...$],
    bx[$...$],
    bx[$...$],
    bx[$...$],
    nb[$$], gb[$a$], gb[$b$], gb[$a$], gb[$a$], gb[$b$], rb[$a$], ..nbs(4),
    ..nbs(4), gb[$a$], gb[$b$], bx[$a$], bx[$a$], bx[$b$], bx[$a$],
    ..nbs(5),
    grid.cell(colspan: 2, $stretch(<->)_(F(j - 1))$),
    nb[$scripts(arrow.t)_j$],
  ),
  grid.cell(colspan: 2, align(left)[
    Nach dem Verschieben werden Vergleiche des Präfixes ( #gb[$a$]#gb[$b$] ) nicht
    wiederholt und werden stattdessen bei $j$ weitergeführt.
  ]),
))

=== Algorithmus

Bei jeder Iteration der while-Schleife wird entweder:
- $i$ um eines erhöht oder
- die Verschiebung $i − j$ nimmt um mindestens $1$ zu ($F(j − 1) < j$)
Somit ergeben sich maximal
$2n$ Iterationen in der
while-Schleife.

```java
int KMPmatch(String text, String pattern) {
  int i = 0, j = 0, n = text.length(), m = pattern.length();
  int[] fail = computeFailFunction(pattern);
  while (i < n) {
    if (pattern.charAt(j) == text.charAt(i)) {
      if (j == m - 1) return i - m + 1;   // match
      i++; j++;
    } else if (j > 0) j = fail[j - 1];
    else              i++;
  }
  return -1;                              // no match
}
```

Die "failure function" kann als Array dargestellt werden, in $O(m)$ Zeit. Die
Konstruktion ist ähnlich wie beim KMP-Algorithmus selber. Es ergeben sich
maximal $2m$ Iterationen in der while-Schleife.

```java
int[] computeFailFunction(String pattern) {
  int[] fail = new int[pattern.length()];
  fail[0] = 0;
  int i = 1, j = 0, m = pattern.length();
  while (i < m) {
    if (pattern.charAt(j) == pattern.charAt(i)) {
      fail[i] = j + 1;                    // j + 1 characters match
      i++; j++;
    } else if (j > 0) {
      j = fail[j - 1];                    // j follows a matching prefix
    } else {
      fail[i] = 0;                        // no match
      i++;
    }
  }
  return fail;
}
```

=== Performance

Der KMP Algorithmus benötigt $O(m + n)$
- Algorithmus $2 n tilde O(n)$
- Fehlfunktion $2 m tilde O(m)$

== Tries

Durch Vorverarbeitung (Preprocessing) des Musters wird
eine Geschwindigkeitsverbesserung beim Suchen erzielt.
Z.B. erzielt dann der KMP Algorithmus
eine Geschwindigkeit, die proportional zur Text-Grösse ist.

Ist der Text gross, unveränderlich und wird oft durchsucht
(z.B. das Werk von Shakespeare), könnte man anstelle des Musters den Text vorverarbeiten.

Ein _Trie_ ist eine kompakte Datenstruktur für die
Repräsentation einer Menge von Strings, wie z.B. alle
Wörter eines Textes.

Tries erlauben Pattern Matching mit einer Geschwindigkeit
welche proportional zur Grösse des Patterns ist.

=== Standard Tries

Der Standard-Trie für eine Menge von Strings $S$ ist einem geordneten
Baum, so dass:
- jeder ausser dem Wurzel-Knoten ein Zeichen hat
- die Pfade von den externen Knoten zur Wurzel die Strings von $S$ beinhalten

#let trienodes = (
  bnode((6, 0), []),
  edge(),
  edge((8, 1)),
  bnode((3, 1), [b]),
  edge((1, 2)),
  edge((3, 2)),
  edge((5, 2)),
  bnode((8, 1), [s]),
  edge((7, 2)),
  edge((9, 2)),
  bnode((1, 2), [e]),
  edge((0, 3)),
  edge((2, 3)),
  bnode((3, 2), [i]),
  edge((3, 3)),
  bnode((5, 2), [u]),
  edge((4, 3)),
  edge((6, 3)),
  bnode((7, 2), [e]),
  edge((7, 3)),
  bnode((9, 2), [t]),
  edge((9, 3)),
  bnode((0, 3), [a]),
  edge((0, 4)),
  bnode((2, 3), [l]),
  edge((2, 4)),
  bnode((3, 3), [d]),
  bnode((4, 3), [l]),
  edge((4, 4)),
  bnode((6, 3), [y]),
  bnode((7, 3), [l]),
  edge((7, 4)),
  bnode((9, 3), [o]),
  edge((8, 4)),
  edge((10, 4)),
  bnode((0, 4), [r]),
  bnode((2, 4), [l]),
  bnode((4, 4), [l]),
  bnode((7, 4), [l]),
  bnode((8, 4), [c]),
  edge((8, 5)),
  bnode((10, 4), [p]),
  bnode((8, 5), [k]),
)
#exbox(
  title: $S = { "bear", "bell", "bid", "bull", "buy", "sell", "stock", "stop" }$,
  align(
    center,
    diagram(
      ..trienodes,
    ),
  ),
)
Ein Standard-Trie benötigt $O(n)$ Speicher und
unterstützt Suchen, Einfügen und Löschen in $O(d m)$
Zeit, wobei:
- $n$ totale Länge der Strings in $S$
- $m$ Länge des String-Parameters der Operation
- $d$ Grösse des Alphabets

=== Suche

Beim einfügen der Wörter des Textes in einen Trie speichert jeder Knoten die
Positionen des assozierten Wortes im Text.

#exbox(breakable: true)[
  #let n = 30
  #let s = "see a bear? sell stock! see a bull? buy stock! bid stock! hear the bell? stop!"
  #grid(
    columns: n,
    gutter: 0pt,
    ..s
      .clusters()
      .enumerate()
      .chunks(n)
      .map(cs => cs
        .fold(((), ()), (acc, (i, c)) => (
          (..acc.at(0), bx[#c]),
          (..acc.at(1), nb[#i]),
        ))
        .map(xs => (..xs, ..range(n - xs.len()).map(_ => nb[])))
        .join())
      .join()
  )
  #align(
    center,
    diagram(
      ..trienodes,
      nbn((0, 4.5), [6]),
      nbn((2, 4.5), [78]),
      nbn((3, 3.5), [47,58]),
      nbn((4, 4.5), [30]),
      nbn((6, 3.5), [36]),
      nbn((7, 4.5), [12]),
      nbn((8, 5.8), [17,40,\ 51,62]),
      nbn((10, 4.5), [84]),
    ),
  )
]

=== Komprimierte Tries

Ein komprimierter Trie (Compessed Trie) wird von einem Standard-Trie
hergeleitet durch Komprimierung von Pfaden von redundanten Knoten.

#exbox(
  align(
    center,
    diagram(
      bnode((6, 0), []),
      edge(),
      edge((8, 1)),
      bnode((3, 1), [b]),
      edge((1, 2)),
      edge((3, 2)),
      edge((5, 2)),
      bnode((8, 1), [s]),
      edge((7, 2)),
      edge((9, 2)),
      bnode((1, 2), [e]),
      edge((0, 3)),
      edge((2, 3)),
      bnode((3, 2), [id]),
      bnode((5, 2), [u]),
      edge((4, 3)),
      edge((6, 3)),
      bnode((7, 2), [ell]),
      bnode((9, 2), [to]),
      edge((8, 3)),
      edge((10, 3)),
      bnode((0, 3), [ar]),
      bnode((2, 3), [ll]),
      bnode((4, 3), [ll]),
      bnode((6, 3), [y]),
      bnode((8, 3), [ck]),
      bnode((10, 3), [p]),
    ),
  ),
)

=== Kompakte Repräsentation

In der kompakten Repräsentation eines komprimierten Tries für einen Array
von Strings speichern die Knoten Indizes anstelle von Substrings.
Er dient als eine Hilfs-Index-Struktur und benötigt $O(s)$ Speicher,
wobei $s$ die Anzahl Strings im Array ist.

#exbox[
  #let ss = (
    "bear",
    "sell",
    "stock",
    "bull",
    "buy",
    "bid",
    "bell",
    "stop",
  )
  #let bnode = bnode.with(width: 3em)
  #align(center, grid(
    columns: 4,
    row-gutter: 0pt,
    align: left,
    ..(4, 4, 5, 4).map(i => (
      grid(
        align: horizon,
        columns: i + 2,
        gutter: 0pt,
        raw("     "), ..range(i).map(x => nb[#x])
      )
    )),
    ..ss
      .enumerate()
      .map(((i, s)) => (
        grid(
          align: horizon,
          columns: s.len() + 1,
          gutter: 0pt,
          raw("S[" + str(i) + "]="), ..s.clusters().map(bx)
        )
      ))
  ))
  #align(
    center,
    diagram(
      bnode((6, 0), []),
      edge(),
      edge((8, 1)),
      bnode((3, 1), [0,0,0]),
      edge((1, 2)),
      edge((3, 2)),
      edge((5, 2)),
      bnode((8, 1), [1,0,0]),
      edge((7, 2)),
      edge((9, 2)),
      bnode((1, 2), [0,1,1]),
      edge((0, 3)),
      edge((2, 3)),
      bnode((3, 2), [5,1,2]),
      bnode((5, 2), [3,1,1]),
      edge((4, 3)),
      edge((6, 3)),
      bnode((7, 2), [1,1,3]),
      bnode((9, 2), [2,1,2]),
      edge((8, 3)),
      edge((10, 3)),
      bnode((0, 3), [0,2,3]),
      bnode((2, 3), [6,2,3]),
      bnode((4, 3), [3,2,3]),
      bnode((6, 3), [4,2,2]),
      bnode((8, 3), [2,3,4]),
      bnode((10, 3), [7,3,3]),
    ),
  )
]

=== Suffix Trie

Der Suffix-Trie eines Strings $S$ ist der komprimierte Trie von
allen Suffixen von $S$.

#exbox[
  #let s = "minimize"
  #align(center, grid(
    gutter: 0pt, columns: s.len(), ..s.clusters().map(c => bx[#c]),
    ..range(s.len()).map(i => nb[#i])
  ))

  #align(
    center,
    diagram(
      bnode((3, 0), []),
      edge(shift: -.1),
      edge((1, 1)),
      edge((4, 1)),
      edge((6, 1)),
      edge((7, 1), shift: .2),
      bnode((0, 1), [e]),
      bnode((1, 1), [i]),
      edge((0, 2)),
      edge((1, 2)),
      edge((2, 2)),
      bnode((4, 1), [mi]),
      edge((3, 2)),
      edge((5, 2)),
      bnode((6, 1), [nimize], width: 4em),
      bnode((7, 1), [ze]),
      bnode((0, 2), [mize], width: 3em),
      bnode((1, 2), [nimize], width: 4em),
      bnode((2, 2), [ze]),
      bnode((3, 2), [nimize], width: 4em),
      bnode((5, 2), [ze]),
    ),
  )
]

Ein Suffix-Trie eines Strings $S$ der Länge $n$ über
einem Alphabet der Grösse $d$:
- benötigt $O(n)$ Speicher
- erlaubt Pattern Matching in $S$ in $O(d m)$ Zeit, wobei $m$ die Länge des Patterns ist
- kann in $O(n)$ Zeit erstellt werden

#exbox[
  #let s = "minimize"
  #align(center, grid(
    gutter: 0pt, columns: s.len(), ..s.clusters().map(c => bx[#c]),
    ..range(s.len()).map(i => nb[#i])
  ))

  #let bnode = bnode.with(width: 2em)
  #align(
    center,
    diagram(
      bnode((3, 0), []),
      edge(shift: -.1),
      edge((1, 1)),
      edge((4, 1)),
      edge((6, 1)),
      edge((7, 1), shift: .2),
      bnode((0, 1), [7,7]),
      bnode((1, 1), [1,1]),
      edge((0, 2)),
      edge((1, 2)),
      edge((2, 2)),
      bnode((4, 1), [0,1]),
      edge((3, 2)),
      edge((5, 2)),
      bnode((6, 1), [2,7]),
      bnode((7, 1), [6,7]),
      bnode((0, 2), [4,7]),
      bnode((1, 2), [2,7]),
      bnode((2, 2), [6,7]),
      bnode((3, 2), [2,7]),
      bnode((5, 2), [6,7]),
    ),
  )
]

== Zusammenfassung

#table(
  columns: 3,
  table-header([Algorithmus], [Zeitverhalten], [Bemerkungen]),
  [Brute-Force],
  $O(n dot m)$,

  [
    - Langsamste, aber simpelste Methode
  ],
  [Boyer-Moore],
  $O(n dot (m + s))$,

  [
    - Bei Textanalysen signifikant schneller als Brute-Force
  ],
  [KMP],
  $O(m + n)$,

  [
    - Geeignet für Strings mit vielen gleichen Buchstaben-Patterns
  ],
  [Trie],
  [
    $O(d dot m)$,
    $d$ = Grösse des
    Alphabets
  ],

  [
    - Gut, um Wörter zu finden, die mit dem gleichen Buchstaben beginnen
    - Suchzeit ist unabhängig von Anzahl Wörter
  ],
)

= Dynamische Programmierung

Anwendbar auf Probleme welche anfänglich eine sehr grosse Laufzeit zu benötigen scheinen
(möglicherweise sogar exponentiell). Voraussetzung:
/ Einfache Subprobleme: die Subprobleme können durch wenigen Variablen ausgedrückt werden, z.B
  mit $j, k, l, m,$ etc.
/ Subproblem-Optimierung: das globale Optimum kann durch optimale Subprobleme ausgedrückt werden
/ Subprobleme überlappen: die Subprobleme sind nicht unabhängig, sie überlappen
  (sollte somit bottom-up konstruiert werden).

== Rucksack-Problem

Gegeben $n$ Gegenstände mit einem
bestimmten Gewicht und Wert und einem Rucksack mit einer bestimmten
Gewichts-Kapazität $m$, finde eine Füllung des Rucksacks, so dass der
Wert der Gegenstände maximal ist.

=== Lösung durch Brute-Force

+ Versuche alle möglichen Varianten
+ Betrachte nur jene Varianten, welche das maximale Gewicht nicht überschreiten
+ Nimm die beste Variante

Die Anzahl der möglichen Varianten ist exponentiell: $2^n$

Die Laufzeit ist somit $O(2^n)$

=== Lösung durch greedy Algorithmus

+ Nimm wiederholend den Gegenstand mit grössten Verhältnis von Wert/Gewicht
#exbox(title: [4 Gegenstände, Rucksack-Kapazität 5kg], grid(
  columns: (1fr, auto),
  [
    Resultat: 4 (3kg) + 1 (1kg) = 5\  $=>$ 4 kg mit einem totalen Wert von 5

    Nicht optimal, Besser wäre: 1 (1kg) + 5 (4kg) = 6
  ],
  table(
    columns: (6em, 6em, 6em),
    [Wert], [Gewicht], [W/G],
    $1$, $1$, $1.00$,
    $4$, $3$, $1.33$,
    $5$, $4$, $1.25$,
    $1$, $2$, $0.50$,
  ),
))

=== Lösung durch dynamische Programmierung

+ Konstruieren optimaler Subprobleme "bottom-up"
+ Beginnen mit Problemen der Länge 1
+ Iterieren durch Längen 2, 3, ...

Laufzeit: $O(n dot m)$

#todo[code]

#exbox(
  title: [4 Gegenstände, Rucksack-Kapazität 5kg],
  grid(
    columns: (1fr, auto),
    [
      Subprobleme beim Rucksack:
      - $1..4$ Gegenstände
      - $1..5$ kg maximales Gewicht

      Resultat: 6
    ],
    table(
      columns: 7,
      align: center + horizon,
      table.cell(colspan: 2, rowspan: 2, []), table.cell(colspan: 5, [kg]),
      ..range(5).map(i => emph[#{ i + 1 }]),
      table.cell(rowspan: 4, rotate(-90deg, reflow: true, emph[Wert / kg])),
      emph[1/1],
      table.cell(fill: colors-l.purple.lighten(50%), $1$),
      $1$,
      $1$,
      $1$,
      $1$,
      emph[4/3],
      table.cell(fill: colors-l.purple, $1$),
      $1$,
      table.cell(fill: colors-l.darkblue, $4$),
      table.cell(fill: colors-l.green, $5$),
      $5$,
      emph[5/4],
      $1$,
      $1$,
      $4$,
      $5$,
      table.cell(fill: colors-l.purple.lighten(50%), $6$),
      emph[1/2], $1$, $1$, $4$, $5$, table.cell(fill: colors-l.purple, $6$),
    ),
    grid.cell(colspan: 2)[
      #highlight(fill: colors-l.darkblue)[Subproblem 2,3]:
      Was ist der grösstmögliche Wert für Gegenstände _1/1_ und _4/3_ bei
      Gewichtslimite von _3_ kg? $=>$ 4 (mit Gegenstand _4/3_)

      #highlight(fill: colors-l.green)[Subproblem 2,4]:
      Der grösstmögliche Wert ist 5 (mit Gegenstand _4/3_ und _1/1_)

      #highlight(fill: colors-l.purple)[Auslesen des Resultats]:
      Beginne beim grösstmöglichen Wert #highlight(fill: colors-l.purple)[6]
      und gehe mit Gegenständen zurück bis Wert sich ändert
      #highlight(fill: colors-l.purple.lighten(50%))[6], dieser Wert _5/4_
      gehört in Rucksack. Fahre mit nächstem Subproblem weiter (#highlight(fill: colors-l.purple)[1] $->$ #highlight(fill: colors-l.purple.lighten(50%))[1]) durch Abzug des
      Gewichtes _4_ und eines Gegenstandes. $=>$ _5/4_ und _1/1_
    ],
  ),
)

== Subsequenzen

/ Subsequenz: Eine Subsequenz des Strings $x_0 x_1 x_2 ... x_(n-1)$ ist ein
  String der Form $x_i_1, x_i_2, ..., x_i_k$, wobei $i_j < i_(j+1)$. Nicht
  dasselbe wie ein Substring. Beispiel: $A B C D E F G$, Subsequenz: $A C E G$,
  Keine Subsequenz: $G A C B$
/ Longest Common Subsequence (LCS): Längste gemeinsame Subsequenz: Gegeben die
  beiden Strings $X = A B C D E F G, space Y = X Z A C K D F => "LCS"(X, Y) = A
  C D F$. Anwendung bei z.B. Vergleichen von DNA's oder Sourcefile diffs.

=== Lösung durch Brute-Force

Aufzählung aller Subsequenzen von $X$,
testen welche ebenfalls Subsequenzen von
$Y$ sind: Die längste Subsequenz als Resultat wählen.

Wenn $X$ die Länge $n$ hat, dann ergeben sich $2^n$ Subsequenzen $=>$
exponentieller Algorithmus.

=== Lösung durch dynamische Programmierung

Definiere $L_(i,j)$ als Länge der längsten gemeinsamen Subsequenz
von ${x_0, x_1,..., x_i}$ und ${y_0, y_1,..., y_j}$

Erlaube $-1$ als Index, so dass $L_(-1,k) = 0$ und $L_(k,-1)=0$ zum
Signalisieren, dass der null Teil von $X$ oder $Y$ keine Übereinstimmung hat
mit dem Anderen.

Definiere $L_(i,j)$ folgendermassen:
- wenn $x_i=y_j$, dann  $L_(i,j) = L_(i-1,j-1) + 1$ (Übereinstimmung)
- wenn $x_i!=y_j$, dann $L_(i,j) = max{L_(i-1,j), L_(i,j-1)}$ (keine Übereinstimmung)

```java
int lcs(char[] x, char[] y, int m, int n) {
  if (m == 0 || n == 0) return 0;
  if (x[m - 1] == y[n - 1]) return 1 + lcs(x, y, m - 1, n - 1);
  else return max(lcs(x, y, m, n - 1), lcs(x, y, m - 1, n));
}
int lcs(char[] x, char[] y) {
  return lcs(x, y, x.size, y.size);
}
```

Die Lösung ist in $L_(n,m)$ enthalten.
Die gesuchte Subsequenz kann von der $L$-Tabelle
ausgelesen werden:
- beginne am Ende:  $i=m-1, j=n-1$
- wenn Zeichen für $i$ und $j$ gleich:
  - füge $L_(i,j)$ in LCS ein
  - wechsle auf Position $L_(i-1, j-1)$
- sonst: folge der Kolonne oder Reihe mit dem selben Wert

#exbox(title: "LCS Visualisierung")[
  #let s1 = "CGATAATTGAGA"
  #let s2 = "GTTCCTAATA"
  #let lcs(x, y, m: none, n: none) = {
    if m == none { m = x.len() }
    if n == none { n = y.len() }
    if m == 0 or n == 0 {
      0
    } else if x.at(m - 1) == y.at(n - 1) {
      1 + lcs(x, y, m: m - 1, n: n - 1)
    } else {
      calc.max(
        lcs(x, y, m: m, n: n - 1),
        lcs(x, y, m: m - 1, n: n),
      )
    }
  }
  #align(center, grid(
    fill: (x, y) => {
      if (
        (x == 14 and y == 12)
          or (x > 9 and x < 14 and y == 11)
          or (x > 7 and x < 10 and y == 10)
          or (x == 7 and y == 9)
          or (x == 6 and y == 8)
          or (x > 2 and x < 6 and y == 7)
          or (x == 2 and y == 6)
      ) {
        colors-l.darkblue
      }
    },
    gutter: 0pt,
    columns: range(s1.len() + 3).map(_ => 1.5em),
    rows: 1.5em,
    align: center + horizon,
    stroke: (x, y) => if x > 0 and y > 0 {
      if (
        (x == 14 and y == 12)
          or (x == 10 and y == 11)
          or (x == 8 and y == 10)
          or (x == 7 and y == 9)
          or (x == 6 and y == 8)
          or (x == 3 and y == 7)
          or (x == 2 and y == 6)
      ) {
        colors.purple + 2pt
      } else if x == 1 and y == 1 {
        (right: 1pt, bottom: 1pt)
      } else if x == 1 { (right: 1pt) } else if y == 1 {
        (bottom: 1pt)
      }
    },
    [], [], [], ..s1.clusters(),
    [], $L$, ..range(s1.len() + 1).map(i => $#{ i - 1 }$),
    [], $-1$, ..range(s1.len() + 1).map(i => $0$),
    ..range(s2.len())
      .map(n => {
        (
          [#s2.at(n)],
          $#n$,
          $0$,
          ..range(s1.len()).map(m => $#(lcs(s1, s2, m: m + 1, n: n + 1))$),
        )
      })
      .join(),
  ))
  #align(center, diagram(
    spacing: (0pt, 2em),
    edge((0, 0), (0, 0.4), (4, 0.6), (4, 1)),
    edge((3, 0), (3, 0.4), (5, 0.6), (5, 1)),
    edge((4, 0), (4, 0.4), (6, 0.6), (6, 1)),
    edge((5, 0), (5, 0.4), (7, 0.6), (7, 1)),
    edge((7, 0), (7, 0.4), (8, 0.6), (8, 1)),
    edge((11, 0), (11, 0.4), (9, 0.6), (9, 1)),

    ..range(12).map(i => node(
      (i, -.5),
      $#i$,
      stroke: none,
      width: 1em,
      height: 1em,
    )),
    ..range(10).map(i => node(
      (i, 1.5),
      $#i$,
      stroke: none,
      width: 1em,
      height: 1em,
    )),

    node((0, 0), [C]),
    node((1, 0), [G]),
    node((2, 0), [A]),
    node((3, 0), [T]),
    node((4, 0), [A]),
    node((5, 0), [A]),
    node((6, 0), [T]),
    node((7, 0), [T]),
    node((8, 0), [G]),
    node((9, 0), [A]),
    node((10, 0), [G]),
    node((11, 0), [A]),

    node((0, 1), [G]),
    node((1, 1), [T]),
    node((2, 1), [T]),
    node((3, 1), [C]),
    node((4, 1), [C]),
    node((5, 1), [T]),
    node((6, 1), [A]),
    node((7, 1), [A]),
    node((8, 1), [T]),
    node((9, 1), [A]),
  ))
]

=== Performance

Äusserer Loop iteriert $n$ mal, innerer Loop iteriert $m$ mal,
konstanter Aufwand innerhalb jeder
Iteration des inneren Loops.
Somit ist die totale Laufzeit: $O(n m)$

= Graphen

Ein Graph ist ein Paar $(V, E)$
- $V$ ein Set von Vertizes (Knoten)
- $E$ eine Collection von Vertizes-Paaren, Kanten (engl. Edge) genannt
- Vertizes und Kanten sind Positionen und speichern Elemente

== Kanten-Typen

/ Gerichtete Kanten: geordnetes Paar von Vertizes $(u,v)$\ #box(grid(
    columns: (1fr, auto),
    align: horizon,
    [
      - erster Vertex $u$ entspricht dem Ursprung
      - zweiter Vertex $v$ entspricht dem Ziel],
    diagram(bnode((0, 0)), edge("-|>"), bnode((2, 0))),
  ))
/ Ungerichtete Kanten: ungeordnetes Paar von Vertizes $(u,v)$ #h(1fr) #box(diagram(bnode((0, 0)), edge("-"), bnode((2, 0))))
/ Gerichteter Graph: alle Kanten sind gerichtet
/ Ungerichter Graph: alle Kanten sind ungerichtet
/ Einfacher Graph: ungerichteter Graph ohne Mehrfachkanten und ohne Schleifen
/ Vollständiger Graph: einfacher Graph, wobei alle möglichen Kanten vorhanden
  sind: $abs(E) = binom(n, 2)=(n(n-1))/2$

== Terminologie

#grid(
  columns: (1fr, auto),
  [
    / Inzident: Endet an. $a$, $d$ und $b$ sind inzident in $V$
    / Adjazent: Benachbart. $U$ und $V$ sind adjazent
    / Grad (Degree): Anzahl inzidenter Kanten eines Vertex. $X$ besitzt Grad $5$
    / Parallele Kanten: $h$ und $i$ sind parallele Kanten
    / Schleife: $j$ ist eine Schleife
    / Pfad: Sequenz von alternierenden Vertizes und Kanten. Beginnt und
      endet mit einem Vertex
    / Einfacher Pfad: ein Pfad, so dass alle seine Vertizes und Kanten
      unterschiedlich sind.\ $td(P_1=(V,b,X,h,Z))$ ist ein einfacher Pfad,\
      $tp(P_2=(U,c,W,e,X,g,Y,f,W,d,V))$ nicht
    / Zyklus: Zirkuläre Sequenz von alternierenden Vertizes und Kanten.
      Beginnt mit einem Vertex und endet mit einer Kante
    / Einfacher Zyklus: Ein Zyklus, so dass alle seine Vertizes und Kanten
      unterschiedlich sind \
      $td(C_1=(V,b,X,g,Y,f,W,c,U,a))$ ist ein einfacher Zyklus,\ $tp(C_2=(U,c,W,e,X,g,Y,f,W,d,V,a))$
      nicht
  ],
  {
    let edge = edge.with(label-side: left, label-sep: 0pt)
    let pedge = edge.with(stroke: colors.purple + 1.5pt)
    let dedge = edge.with(stroke: colors.darkblue + 1.5pt)
    diagram(
      spacing: 3em,
      bnode((1, 0), $V$, name: <v>),
      bnode((0, 1), $U$, name: <u>),
      bnode((2, 1), $X$, name: <x>),
      bnode((3, 1), $Z$, name: <z>),
      bnode((1, 2), $W$, name: <w>),
      bnode((2, 3), $Y$, name: <y>),

      edge(<v>, <u>, label: $a$, label-side: right),
      edge(<v>, <w>, label: $d$),
      edge(<v>, <x>, label: $b$),

      edge(<u>, <w>, label: $c$, label-side: right),
      edge(<x>, <w>, label: $e$),

      edge(<x>, <z>, label: $h$, bend: 40deg),
      edge(<z>, <x>, label: $i$, bend: 40deg),

      edge(<z>, <z>, label: $j$, bend: 140deg, loop-angle: 0deg),

      edge(<x>, <y>, label: $g$),
      edge(<w>, <y>, label: $f$, label-side: right),

      dedge(<v>, <x>, shift: .05),
      dedge(
        <x>,
        <z>,
        "-|>",
        label: $td(P_1)$,
        shift: .2,
        bend: 60deg,
        label-pos: .2,
      ),

      pedge(
        <u>,
        <w>,
        label: $tp(P_2)$,
        shift: .15,
        label-sep: 2pt,
        label-pos: .4,
      ),
      pedge(<w>, <x>, shift: (.1, -.05)),
      pedge(<x>, <y>, shift: -.1),
      pedge(<y>, <w>, shift: -.05),
      pedge(<w>, <v>, "-|>", shift: (-.2, 0), bend: -20deg),
    )
    [\ ]
    diagram(
      spacing: 3em,
      bnode((1, 0), $V$, name: <v>),
      bnode((0, 1), $U$, name: <u>),
      bnode((2, 1), $X$, name: <x>),
      bnode((3, 1), $Z$, name: <z>),
      bnode((1, 2), $W$, name: <w>),
      bnode((2, 3), $Y$, name: <y>),

      edge(<v>, <u>, label: $a$, label-side: right),
      edge(<v>, <w>, label: $d$),
      edge(<v>, <x>, label: $b$),

      edge(<u>, <w>, label: $c$, label-side: right),
      edge(<x>, <w>, label: $e$),

      edge(<x>, <z>, label: $h$, bend: 40deg),
      edge(<z>, <x>, label: $i$, bend: 40deg),

      edge(<z>, <z>, label: $j$, bend: 140deg, loop-angle: 0deg),

      edge(<x>, <y>, label: $g$),
      edge(<w>, <y>, label: $f$, label-side: right),

      dedge(<v>, <x>, bend: 20deg, shift: .15, label: $td(C_1)$),
      dedge(<x>, <y>, bend: 20deg, shift: .15),
      dedge(<y>, <w>, bend: 20deg, shift: .15),
      dedge(<w>, <u>, bend: 20deg, shift: .15),
      dedge(<u>, <v>, bend: 20deg, shift: .15, "-|>"),

      pedge(
        <u>,
        <w>,
        label: $tp(C_2)$,
        shift: .15,
        label-sep: 2pt,
        label-pos: .4,
      ),
      pedge(<w>, <x>, shift: (.1, -.05)),
      pedge(<x>, <y>, shift: -.1),
      pedge(<y>, <w>, shift: -.05),
      pedge(<w>, <v>, shift: (-.2, 0), bend: -20deg),
      pedge(<v>, <u>, "-|>", shift: (.18, .1)),
    )
  },
)

== Eigenschaften

Seien $n$ die Anzahl Vertizes, $m$ die Anzahl Kanten und $deg(v)$ der
Grad von Vertex $v$, dann gilt
$ sum_(i=1)^n deg(v_i) = 2 m $
In einem ungerichteten, einfachen Graphen ohne Schleifen und ohne mehrfachen
(parallelen) Kanten gilt
$ m <= (n^2-n)/2 $
denn jeder Vertex besitzt einen Grad von höchstens $n - 1$

#exbox(grid(
  columns: (1fr, 1fr),
  align: center + horizon,
  $
         n = & 4 \
         m = & l \
    deg(v) = & 3 \
  $,
  diagram(
    bnode((1, 0)),
    edge(),
    edge((2, 1)),
    edge((1, 2)),
    bnode((0, 1)),
    edge((1, 2)),
    edge(),
    bnode((2, 1)),
    edge(),
    bnode((1, 2)),
  ),
))

== Methoden

Vertizes und Kanten sind Positionen und speichern Elemente.

Zugriffs-Methoden:
#table(
  columns: (1fr, 2fr),
  [Methode], [Beschreibung],
  ```java endVertices(e)```, [Ein Array der beiden Endpunkte von ```java e```],
  ```java opposite(v, e)```,
  [Der gegenüberliegende Knoten zu ```java v``` auf ```java e```],

  ```java areAdjacent(v, w)```,
  [Wahr genau dann, wenn ```java v``` und ```java w``` benachbart sind],

  ```java replace(v, x)```,
  [Element am Knoten ```java v``` durch ```java x``` ersetzen],

  ```java replace(e, x)```,
  [Element an der Kante ```java e``` durch ```java x``` ersetzen],
)

Update-Methoden:
#table(
  columns: (1fr, 2fr),
  [Methode], [Beschreibung],
  ```java insertVertex(o)```,
  [Einen Knoten mit dem Element ```java o``` einfügen; den neuen Knoten zurückgeben],

  ```java insertEdge(v, w, o)```,
  [Eine Kante ```java v, w``` mit dem Element ```java o``` einfügen; die neue Kante zurückgeben],

  ```java removeVertex(v)```,
  [Knoten ```java v``` entfernen (und seine inzidenten Kanten)],

  ```java removeEdge(e)```, [Kante ```java e``` entfernen],
)

Iterator-Methoden:
#table(
  columns: (1fr, 2fr),
  [Methode], [Beschreibung],
  ```java incidentEdges(v)```, [Alle an ```java v``` inzidenten Kanten],
  ```java vertices()```, [Alle Knoten im Graphen],
  ```java edges()```, [Alle Kanten im Graphen],
)

== Strukturen

#let snbx = (..args, i: none) => text(baseline: .25em, box(
  width: 1.5em,
  height: 1.5em,
  stroke: .75pt + colors.fg,
  ..args,
  if i == none { align(center + horizon, circle(height: 2pt)) } else {
    align(center, i)
  },
))
#let vbx = snbx.with(fill: colors-l.darkblue.transparentize(50%))
#let kbx = snbx.with(fill: colors-l.purple.transparentize(50%))
#let pbbx = kbx.with(width: .75em)
#let ccbx = snbx.with(radius: 1em)
#let vccbx = ccbx.with(fill: colors-l.darkblue.transparentize(50%))
#let kccbx = ccbx.with(fill: colors-l.purple.transparentize(50%))
#let accbx = ccbx.with(fill: colors-l.orange.transparentize(50%))

=== Kanten-Listen Struktur

#grid(
  columns: (1fr, 1fr),
  [
    #vbx() Vertex / Knoten Objekt
    - Element
    - Referenz auf Position in der Vertex-Sequenz $->$
  ],
  [
    #kbx() Kanten Objekt
    - Element
    - Erstes Vertex-Objekt $tr(->)$
    - Zweites Vertex-Objekt $tg(->)$
    - Referenz auf Position in der Kanten-Sequenz $->$
  ],

  [
    #vccbx() Vertex-Sequenz
    - Sequenz der Vertex-Objekte
  ],
  [
    #kccbx() Kanten-Sequenz
    - Sequenz von Kanten-Objekten
  ],
)

#{
  let edge = edge.with(label-side: right, label-sep: 0pt)
  let ccn = bnode.with(corner-radius: 1em)
  let vccn = ccn.with(fill: colors-l.darkblue.transparentize(50%))
  let kccn = ccn.with(fill: colors-l.purple.transparentize(50%))
  let vbnode = bnode.with(fill: colors-l.darkblue.transparentize(50%))
  let kbnode = bnode.with(fill: colors-l.purple.transparentize(50%))
  let pbnode = kbnode.with(width: .75em)

  exbox(grid(
    columns: (1fr, 2fr),
    align: center + horizon,
    diagram(
      spacing: 2em,
      bnode((1, 0), $v$),
      edge(label: $a$),
      edge((2, 1), label: $b$, label-side: left),
      bnode((0, 1), $u$),
      bnode((2, 1), $w$),
    ),
    {
      let cnode = node.with(
        shape: fletcher.shapes.circle,
        height: 2pt,
        width: 2pt,
        fill: colors.fg,
      )
      let edge = edge.with(marks: "-|>")
      diagram(
        spacing: 0pt,

        nbn((0, -1)),

        vccn((-1, -2), name: <du_>),
        cnode((-1, -2), name: <du>),

        vccn((2, -2), name: <dv_>),
        cnode((2, -2), name: <dv>),

        vccn((5, -2), name: <dw_>),
        cnode((5, -2), name: <dw>),

        vbnode((-1, 0)),
        vbnode((0, 0), $u$, name: <u>),
        cnode((-1, 0), name: <pu>),

        nbn((1, 0)),

        vbnode((2, 0)),
        vbnode((3, 0), $v$, name: <v>),
        cnode((2, 0), name: <pv>),

        nbn((4, 0)),

        vbnode((5, 0)),
        vbnode((6, 0), $w$, name: <w>),
        cnode((5, 0), name: <pw>),

        nbn((0, 1)),

        pbnode((-.75, 2)),
        cnode((-.75, 2), name: <pa1>),
        pbnode((-.25, 2), stroke: colors.red + 1.5pt),
        cnode((-.25, 2), name: <pa2>),
        pbnode((.25, 2), stroke: colors.green + 1.5pt, name: <pa3_>),
        cnode((.25, 2), name: <pa3>),
        kbnode((1, 2), $a$, name: <a>),

        nbn((2, 2)),

        pbnode((3.25, 2)),
        cnode((3.25, 2), name: <pb1>),
        pbnode((3.75, 2), stroke: colors.red + 1.5pt),
        cnode((3.75, 2), name: <pb2>),
        pbnode((4.25, 2), stroke: colors.green + 1.5pt, name: <pb3_>),
        cnode((4.25, 2), name: <pb3>),
        kbnode((5, 2), $b$, name: <b>),

        nbn((0, 3)),

        kccn((0, 4), name: <da_>),
        cnode((0, 4), name: <da>),

        kccn((4, 4), name: <db_>),
        cnode((4, 4), name: <db>),

        edge(<pa2>, <u>, stroke: colors.red),
        edge(<pa3>, <v>, stroke: colors.green),

        edge(<pb2>, <v>, stroke: colors.red),
        edge(<pb3>, <w>, stroke: colors.green),

        edge(<du>, <u>),
        edge(<pu>, <du_>),

        edge(<dv>, <v>),
        edge(<pv>, <dv_>),

        edge(<dw>, <w>),
        edge(<pw>, <dw_>),

        edge(<da>, <pa3_>),
        edge(<pa1>, <da_>),

        edge(<db>, <pb3_>),
        edge(<pb1>, <db_>),

        edge(<du_>, <dv_>, marks: "-"),
        edge(<dv_>, <dw_>, marks: "-"),
        edge(<da_>, <db_>, marks: "-"),
      )
    },
  ))
}

=== Adjazenz-Listen Struktur

Erweitert die Kantenlisten Struktur mit:

#accbx() Inzidenz-Sequenz für jeden Vertex
- Sequenz der Positionen auf Kantenobjekte der inzidenten Kanten $to(->)$
#pbbx(stroke: colors.yellow + 1.5pt)#pbbx(stroke: colors.orange + 1.5pt) Erweiterte Kanten-Objekte
- Referenziert auf die assoziierten Positionen in der Inzidenzsequenz der
  Endvertizes $ty(->)$ $to(->)$

Vorteil: Beim Löschen eines Vertex muss man nicht die ganze Kanten-Liste
iterieren, um die Inzidenten zu finden.

#{
  let edge = edge.with(label-side: right, label-sep: 0pt)
  let pbnode = bnode.with(width: .75em)
  let ccn = bnode.with(corner-radius: 1em)
  let vccn = ccn.with(fill: colors-l.darkblue.transparentize(50%))
  let kccn = ccn.with(fill: colors-l.purple.transparentize(50%))
  let accn = ccn.with(fill: colors-l.orange.transparentize(50%))
  let vbnode = bnode.with(fill: colors-l.darkblue.transparentize(50%))
  let kbnode = bnode.with(fill: colors-l.purple.transparentize(50%))
  let pbnode = kbnode.with(width: .75em)

  exbox(grid(
    columns: (1fr, 2fr),
    align: center + horizon,
    diagram(
      spacing: 2em,
      bnode((1, 0), $v$),
      edge(label: $a$),
      edge((2, 1), label: $b$, label-side: left),
      bnode((0, 1), $u$),
      bnode((2, 1), $w$),
    ),
    {
      let cnode = node.with(
        shape: fletcher.shapes.circle,
        height: 2pt,
        width: 2pt,
        fill: colors.fg,
      )
      let edge = edge.with(marks: "-|>")
      diagram(
        spacing: 0pt,

        nbn((0, -1)),

        vccn((-3, -2), name: <du_>),
        cnode((-3, -2), name: <du>),

        vccn((1, -2), name: <dv_>),
        cnode((1, -2), name: <dv>),

        vccn((5, -2), name: <dw_>),
        cnode((5, -2), name: <dw>),

        vbnode((-4, 0), stroke: colors.orange + 1.5pt),
        cnode((-4, 0), name: <pu1>),
        vbnode((-3, 0)),
        cnode((-3, 0), name: <pu>),
        vbnode((-2, 0), $u$, name: <u>),

        nbn((-1, 0)),

        vbnode((0, 0), stroke: colors.orange + 1.5pt, name: <pv1_>),
        cnode((0, 0), name: <pv1>),
        vbnode((1, 0)),
        cnode((1, 0), name: <pv>),
        vbnode((2, 0), $v$, name: <v>),

        nbn((3, 0)),

        vbnode((4, 0), stroke: colors.orange + 1.5pt, name: <pw1_>),
        cnode((4, 0), name: <pw1>),
        vbnode((5, 0)),
        cnode((5, 0), name: <pw>),
        vbnode((6, 0), $w$, name: <w>),

        nbn((0, 1)),
        nbn((0, 2)),

        accn((-3, 2), name: <x1_>),
        cnode((-3, 2), name: <x1>),
        accn((0, 2), name: <x2_>),
        cnode((0, 2), name: <x2>),
        accn((2, 2), name: <x3_>),
        cnode((2, 2), name: <x3>),
        accn((5, 2), name: <x4_>),
        cnode((5, 2), name: <x4>),

        nbn((0, 3)),

        pbnode((-2.75, 4), name: <pa00_>),
        cnode((-2.75, 4), name: <pa00>),
        pbnode((-2.25, 4), stroke: colors.yellow + 1.5pt),
        cnode((-2.25, 4), name: <pa0>),
        pbnode((-.75, 4), stroke: colors.orange + 1.5pt),
        cnode((-.75, 4), name: <pa1>),
        pbnode((-1.75, 4), stroke: colors.red + 1.5pt),
        cnode((-1.75, 4), name: <pa2>),
        pbnode((-1.25, 4), name: <pa3_>, stroke: colors.green + 1.5pt),
        cnode((-1.25, 4), name: <pa3>),
        kbnode((0, 4), $a$, name: <a>),

        nbn((2, 4)),

        pbnode((2.25, 4), name: <pb00_>),
        cnode((2.25, 4), name: <pb00>),
        pbnode((2.75, 4), stroke: colors.yellow + 1.5pt),
        cnode((2.75, 4), name: <pb0>),
        pbnode((4.25, 4), stroke: colors.orange + 1.5pt),
        cnode((4.25, 4), name: <pb1>),
        pbnode((3.25, 4), stroke: colors.red + 1.5pt),
        cnode((3.25, 4), name: <pb2>),
        pbnode((3.75, 4), name: <pb3_>, stroke: colors.green + 1.5pt),
        cnode((3.75, 4), name: <pb3>),
        kbnode((5, 4), $b$, name: <b>),

        nbn((0, 5)),

        kccn((-2, 6), name: <da_>),
        cnode((-2, 6), name: <da>),

        kccn((3, 6), name: <db_>),
        cnode((3, 6), name: <db>),

        edge(<pa2>, <u>, stroke: colors.red),
        edge(<pa3>, <pv1_>, stroke: colors.green),

        edge(<pb2>, <v>, stroke: colors.red),
        edge(<pb3>, <pw1_>, stroke: colors.green),

        edge(<du>, <u>),
        edge(<pu>, <du_>),

        edge(<dv>, <v>),
        edge(<pv>, <dv_>),

        edge(<dw>, <w>),
        edge(<pw>, <dw_>),

        edge(<da>, <pa3_>),
        edge(<pa00>, <da_>),

        edge(<db>, <pb3_>),
        edge(<pb00>, <db_>),

        edge(<du_>, <dv_>, marks: "-"),
        edge(<dv_>, <dw_>, marks: "-"),
        edge(<da_>, <db_>, marks: "-"),

        edge(<x2_>, <x3_>, marks: "-"),

        edge(<pu1>, <x1_>, stroke: colors.orange),
        edge(<x1>, <pa00_>),
        edge(<pa0>, <x1_>, stroke: colors.yellow),
        edge(<pa1>, <x2_>, stroke: colors.orange),

        edge(<pv1>, <x2_>, stroke: colors.orange),
        edge(<x2>, <a>),

        edge(<x3>, <pb00_>),
        edge(<pb0>, <x3_>, stroke: colors.yellow),
        edge(<pb1>, <x4_>, stroke: colors.orange),

        edge(<pw1>, <x4_>, stroke: colors.orange),
        edge(<x4>, <b>),
      )
    },
  ))
}

=== Adjazenz-Matrix Struktur

Erweitert die Kantenlisten Struktur mit:

#vbx(i: $0$) Erweiterte Vertex-Objekte
- Integer Key (Index) assoziiert mit Vertex
#snbx() 2D-Array Adjazenz-Array
- Referenziert auf die Kantenobjekte für adjazente (benachbarte) Vertizes $->$
- ```java null``` für nichtadjazente (nichtbenachbarte) Vertizes $emptyset$

#{
  let edge = edge.with(label-side: right, label-sep: 0pt)
  let ccn = bnode.with(corner-radius: 1em)
  let vccn = ccn.with(fill: colors-l.darkblue.transparentize(50%))
  let kccn = ccn.with(fill: colors-l.purple.transparentize(50%))
  let vbnode = bnode.with(fill: colors-l.darkblue.transparentize(50%))
  let kbnode = bnode.with(fill: colors-l.purple.transparentize(50%))
  let pbnode = kbnode.with(width: .75em)

  exbox(grid(
    columns: (1fr, 2fr),
    align: center + horizon,
    diagram(
      spacing: 2em,
      bnode((1, 0), $v$),
      edge(label: $a$),
      edge((2, 1), label: $b$, label-side: left),
      bnode((0, 1), $u$),
      bnode((2, 1), $w$),
    ),
    {
      let cnode = node.with(
        shape: fletcher.shapes.circle,
        height: 2pt,
        width: 2pt,
        fill: colors.fg,
      )
      let edge = edge.with(marks: "-|>")
      diagram(
        spacing: 0pt,

        nbn((0, -1)),

        vccn((-2, -2), name: <du_>),
        cnode((-2, -2), name: <du>),

        vccn((2, -2), name: <dv_>),
        cnode((2, -2), name: <dv>),

        vccn((6, -2), name: <dw_>),
        cnode((6, -2), name: <dw>),

        vbnode((-3, 0), $0$),
        vbnode((-2, 0)),
        cnode((-2, 0), name: <pu>),
        vbnode((-1, 0), $u$, name: <u>),

        nbn((1, 0)),

        vbnode((1, 0), $1$),
        vbnode((2, 0)),
        cnode((2, 0), name: <pv>),
        vbnode((3, 0), $v$, name: <v>),

        nbn((4, 0)),

        vbnode((5, 0), $2$),
        vbnode((6, 0)),
        cnode((6, 0), name: <pw>),
        vbnode((7, 0), $w$, name: <w>),

        nbn((0, 1)),

        nbn((1, 2), $0$),
        nbn((2, 2), $1$),
        nbn((3, 2), $2$),
        nbn((0, 3), $0$),
        nbn((0, 4), $1$),
        nbn((0, 5), $2$),
        bnode((1, 3), $emptyset$),
        bnode((1, 4)),
        cnode((1, 4), name: <ma1>),
        bnode((1, 5), $emptyset$),
        bnode((2, 3)),
        cnode((2, 3), name: <ma2>),
        bnode((2, 4), $emptyset$),
        bnode((2, 5)),
        cnode((2, 5), name: <mb1>),
        bnode((3, 3), $emptyset$),
        bnode((3, 4)),
        cnode((3, 4), name: <mb2>),
        bnode((3, 5), $emptyset$),

        pbnode((-2.75, 4)),
        cnode((-2.75, 4), name: <pa1>),
        pbnode((-2.25, 4), stroke: colors.red + 1.5pt),
        cnode((-2.25, 4), name: <pa2>),
        pbnode((-1.75, 4), stroke: colors.green + 1.5pt, name: <pa3_>),
        cnode((-1.75, 4), name: <pa3>),
        kbnode((-1, 4), $a$, name: <a>),

        nbn((2, 4)),

        pbnode((4.25, 4), name: <pb1_>),
        cnode((4.25, 4), name: <pb1>),
        pbnode((4.75, 4), stroke: colors.red + 1.5pt),
        cnode((4.75, 4), name: <pb2>),
        pbnode((5.25, 4), stroke: colors.green + 1.5pt, name: <pb3_>),
        cnode((5.25, 4), name: <pb3>),
        kbnode((6, 4), $b$, name: <b>),

        nbn((0, 5)),

        kccn((-2, 6), name: <da_>),
        cnode((-2, 6), name: <da>),

        kccn((5, 6), name: <db_>),
        cnode((5, 6), name: <db>),

        edge(<pa2>, <u>, stroke: colors.red),
        edge(<pa3>, <v>, stroke: colors.green),

        edge(<pb2>, <v>, stroke: colors.red),
        edge(<pb3>, <w>, stroke: colors.green),

        edge(<du>, <u>),
        edge(<pu>, <du_>),

        edge(<dv>, <v>),
        edge(<pv>, <dv_>),

        edge(<dw>, <w>),
        edge(<pw>, <dw_>),

        edge(<da>, <pa3_>),
        edge(<pa1>, <da_>),

        edge(<db>, <pb3_>),
        edge(<pb1>, <db_>),

        edge(<ma1>, <a>),
        edge(<ma2>, <a>),
        edge(<mb1>, <pb1_>),
        edge(<mb2>, <pb1_>),

        edge(<du_>, <dv_>, marks: "-"),
        edge(<dv_>, <dw_>, marks: "-"),
        edge(<da_>, <db_>, marks: "-"),

        nbn((0, 6), $arrow.b$),
        nbn((0, 7), [von]),
        nbn((4, 2), $arrow.r$),
        nbn((5, 2), [nach]),
      )
    },
  ))
}

=== Performance

Gegeben $n$ Vertizes, $m$ Kanten und keine parallelen Kanten oder Schleifen:
#table(
  columns: (auto, 1fr, 1fr, 1fr),
  [ ], [Kanten-Listen], [Adjazenz-Listen], [Adjazenz-Matrix],

  emph[Space], $O(n+m)$, $O(n+m)$, $O(n^2)$,
  ```java incidentEdges(v)```, $O(m)$, $O(deg(v))$, $O(n)$,
  ```java areAdjacent(v, w)```, $O(m)$, $O(min(deg(v), deg(w)))$, $O(1)$,
  ```java insertVertex(v)```, $O(1)$, $O(1)$, $O(n^2)$,
  ```java insertEdge(v, w, o)```, $O(1)$, $O(1)$, $O(1)$,
  ```java removeVertex(v)```, $O(m)$, $O(deg(v))$, $O(n^2)$,
  ```java removeEdge(e)```, $O(1)$, $O(1)$, $O(1)$,
)

== Subgraphen

Ein _Subgraph_ $S$ eines Graphen $G$ ist ein Graph, so dass die Kanten von $S$ eine
Teilmenge der Kanten von $G$ und die Vertizes von $S$ eine Teilmenge der
Vertizes von $G$ sind.

Ein _spanning_ (aufspannender) _Subgraph_ $A$ des Graphen $G$ ist
ein Subgraph, welcher alle Vertizes von $G$ enthält.

#exbox(table(
  columns: (1fr, 1fr),
  align: center,
  [Subgraph], [Spanning Subgraph],
  diagram(
    bnode((0, 1), stroke: (dash: "dashed")),
    edge((1, 0), stroke: (dash: "dashed")),
    edge((1, 2), stroke: (dash: "dashed")),
    bnode((1, 0)),
    edge((4, 1), shift: .1, stroke: (dash: "dashed")),
    edge((1, 2)),
    edge((2, 1)),
    bnode((1, 2)),
    edge((4, 1), shift: -.1, stroke: (dash: "dashed")),
    edge((2, 1)),
    bnode((2, 1)),
    edge((4, 1), stroke: (dash: "dashed")),
    bnode((4, 1), stroke: (dash: "dashed")),
  ),
  diagram(
    bnode((0, 1)),
    edge((1, 0)),
    edge((1, 2), stroke: (dash: "dashed")),
    bnode((1, 0)),
    edge((4, 1), shift: .1),
    edge((1, 2)),
    edge((2, 1)),
    bnode((1, 2)),
    edge((4, 1), shift: -.1, stroke: (dash: "dashed")),
    edge((2, 1)),
    bnode((2, 1)),
    edge((4, 1), stroke: (dash: "dashed")),
    bnode((4, 1)),
  ),
))

== Connectivity

Ein Graph heisst _verbunden_ (connected), falls zwischen jedem
Paar von Vertizes ein Pfad existiert.

Eine _verbundene Komponente_ eines Graphen $G$ ist ein
verbundener Subgraph von $G$.

#exbox(table(
  columns: (1fr, 1fr),
  align: center,
  [Verbundener Graph],
  [Nicht verbundener Graph mit zwei verbundenen Komponenten],

  diagram(
    bnode((0, 1)),
    edge((1, 0)),
    edge((1, 2)),
    bnode((1, 0)),
    edge((1, 2)),
    edge((2, 1)),
    bnode((1, 2)),
    edge((2, 1)),
    bnode((2, 1)),
    edge((4, 1)),
    bnode((4, 1)),
  ),
  diagram(
    bnode((0, 1)),
    edge((1, 0)),
    edge((1, 2)),
    bnode((1, 0)),
    edge((1, 2)),
    bnode((1, 2)),
    bnode((2, 1)),
    edge((4, 1)),
    bnode((4, 1)),
  ),
))

== Wälder

=== Bäume und Wälder

Ein (freier) Baum ist ein ungerichteter Graph $T$, so dass
$T$ verbunden ist und keine Zyklen aufweist.

#todo[Die Definition eines (freien) Baumes unterscheidet sich von
  jener eines Wurzelbaumes.]

Ein Wald ist ein ungerichteter Graph ohne Zyklen,
die verbundenen Komponenten eines Waldes sind Bäume.

#exbox(table(
  columns: (1fr, 1fr),
  align: center,
  [Baum], [Wald],
  diagram(
    bnode((0, 0)),
    edge(),
    bnode((1, 0)),
    edge(),
    edge((1, 1)),
    bnode((2, 0)),
    bnode((1, 1)),
    edge(),
    bnode((2, 1)),
  ),

  diagram(
    bnode((0, .5)),

    bnode((1, 0)),
    edge(),
    edge((1, 1)),
    bnode((2, 0)),
    bnode((1, 1)),
    edge(),
    bnode((2, 1)),

    bnode((3, 0)),
    edge(),
    bnode((4, 0)),
    edge(),
    bnode((4, 1)),
  ),
))

=== Spanning Trees und Wälder

Ein aufspannender Baum (Spanning Tree) eines verbundenen Graphen ist
ein aufspannender Subgraph, welcher auch ein Baum ist.
Er ist nicht eindeutig, ausser wenn der Graph, von
dem ausgegangen wird, ein Baum ist.

Ein aufspannender Wald eines Graphen ist ein aufspannender
Subgraph, welcher auch ein Wald ist.

#exbox(table(
  columns: (1fr, 1fr),
  align: center,
  [Graph], [Spanning Tree],
  diagram(
    bnode((0, 1)),
    edge((1, 0)),
    edge((1, 2)),
    bnode((1, 0)),
    edge((4, 1), shift: .1),
    edge((1, 2)),
    edge((2, 1)),
    bnode((1, 2)),
    edge((4, 1), shift: -.1),
    edge((2, 1)),
    bnode((2, 1)),
    edge((4, 1)),
    bnode((4, 1)),
  ),
  diagram(
    bnode((0, 1)),
    edge((1, 0)),
    edge((1, 2), stroke: (dash: "dashed")),
    bnode((1, 0)),
    edge((4, 1), shift: .1, stroke: (dash: "dashed")),
    edge((1, 2), stroke: (dash: "dashed")),
    edge((2, 1)),
    bnode((1, 2)),
    edge((4, 1), shift: -.1, stroke: (dash: "dashed")),
    edge((2, 1)),
    bnode((2, 1)),
    edge((4, 1)),
    bnode((4, 1)),
  ),
))

= Suchalgorithmen

== Depth-First Search (DFS)

Depth-First Search (DFS) ist eine allgemeine Technik für die Traversierung eines
Graphen.

Eine DFS Traversierung eines Graphen $G$
- besucht alle Vertizes und Kanten von $G$
- bestimmt, ob $G$ verbunden ist
- berechnet / bestimmt die verbundenen Komponenten von $G$
- berechnet einen aufspannenden Wald von $G$

DFS kann man auch
erweitern, um andere
Graphenprobleme zu lösen:
- Finden und Ausgeben eines Pfades zwischen zwei gegebenen Vertizes
- Finden von Zyklen in Graphen

Depth-First Search entspricht in etwa der Euler-Tour bei binären Bäumen.

=== Algorithmus

Der Algorithmus benutzt einen Mechanismus, um "Labels" auf Kanten und Vertizes zu setzen.

```java
void dfs(Graph<V> graph) {
  for (Vertex<V> u : graph.vertices())
    vertexMap.put(u, VertexLabelDFS.UNEXPLORED);
  for (Edge e : graph.edges())
    edgeMap.put(e, EdgeLabelDFS.UNEXPLORED);
  for (Vertex<V> v : graph.vertices())
    if (vertexMap.get(v) == VertexLabelDFS.UNEXPLORED)
      dfs(graph, v);
}
```
```java
void dfs(Graph<V> graph, Vertex<V> v) {
  vertexMap.put(v, VertexLabelDFS.VISITED);
  for (Edge e : graph.incidentEdges(v)) {
    if (edgeMap.get(e) != EdgeLabelDFS.UNEXPLORED) continue;
    Vertex<V> o = graph.opposite(v, e);
    if (vertexMap.get(o) == VertexLabelDFS.VISITED) {
      edgeMap.put(e, EdgeLabelDFS.BACK);
      continue;
    }
    edgeMap.put(e, EdgeLabelDFS.DISCOVERY);
    dfs(graph, o);
  }
}
```

#exbox(breakable: true, grid(
  columns: 4,
  grid(
    columns: 2,
    align: horizon,
    grid.cell(stroke: 1pt, [A], inset: .5em), [unexplored vertex],
    grid.cell(stroke: 1pt, fill: colors-l.darkblue, [A], inset: .5em),
    [visited vertex],
    [*$-$*], [unexplored edge],
    [*$td(->)$*], [discovery edge],
    [*$tg(->)$*], [back edge],
  ),

  ..add-num((
    diagram(
      bnode((0, 1), [B]),
      edge((1, 0), stroke: colors.darkblue, "<|-"),
      edge((1, 2)),
      bbn((1, 0), [A]),
      edge((4, 1), shift: .1),
      edge((1, 2)),
      edge((2, 1)),
      bnode((1, 2), [C]),
      edge((4, 1), shift: -.1),
      edge((2, 1)),
      bnode((2, 1), [D]),
      bnode((4, 1), [E]),
    ),
    diagram(
      bbn((0, 1), [B]),
      edge((1, 0), stroke: colors.darkblue, "<|-"),
      edge((1, 2), stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A]),
      edge((4, 1), shift: .1),
      edge((1, 2)),
      edge((2, 1)),
      bnode((1, 2), [C]),
      edge((4, 1), shift: -.1),
      edge((2, 1)),
      bnode((2, 1), [D]),
      bnode((4, 1), [E]),
    ),
    diagram(
      bbn((0, 1), [B]),
      edge((1, 0), stroke: colors.darkblue, "<|-"),
      edge((1, 2), stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A]),
      edge((4, 1), shift: .1),
      edge((1, 2), stroke: colors.green, "<|--"),
      edge((2, 1)),
      bbn((1, 2), [C]),
      edge((4, 1), shift: -.1),
      edge((2, 1)),
      bnode((2, 1), [D]),
      bnode((4, 1), [E]),
    ),
    diagram(
      bbn((0, 1), [B]),
      edge((1, 0), stroke: colors.darkblue, "<|-"),
      edge((1, 2), stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A]),
      edge((4, 1), shift: .1),
      edge((1, 2), stroke: colors.green, "<|--"),
      edge((2, 1)),
      bbn((1, 2), [C]),
      edge((4, 1), shift: -.1),
      edge((2, 1), stroke: colors.darkblue, "-|>"),
      bnode((2, 1), [D]),
      bnode((4, 1), [E]),
    ),
    diagram(
      bbn((0, 1), [B]),
      edge((1, 0), stroke: colors.darkblue, "<|-"),
      edge((1, 2), stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A]),
      edge((4, 1), shift: .1),
      edge((1, 2), stroke: colors.green, "<|--"),
      edge((2, 1), stroke: colors.green, "<|--"),
      bbn((1, 2), [C]),
      edge((4, 1), shift: -.1),
      edge((2, 1), stroke: colors.darkblue, "-|>"),
      bbn((2, 1), [D]),
      bnode((4, 1), [E]),
    ),
    diagram(
      bbn((0, 1), [B]),
      edge((1, 0), stroke: colors.darkblue, "<|-"),
      edge((1, 2), stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A]),
      edge((4, 1), shift: .1),
      edge((1, 2), stroke: colors.green, "<|--"),
      edge((2, 1), stroke: colors.green, "<|--"),
      bbn((1, 2), [C]),
      edge((4, 1), stroke: colors.darkblue, "-|>", shift: -.1),
      edge((2, 1), stroke: colors.darkblue, "-|>"),
      bbn((2, 1), [D]),
      bnode((4, 1), [E]),
    ),
    diagram(
      bbn((0, 1), [B]),
      edge((1, 0), stroke: colors.darkblue, "<|-"),
      edge((1, 2), stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A]),
      edge((4, 1), stroke: colors.green, "<|--", shift: .1),
      edge((1, 2), stroke: colors.green, "<|--"),
      edge((2, 1), stroke: colors.green, "<|--"),
      bbn((1, 2), [C]),
      edge((4, 1), stroke: colors.darkblue, "-|>", shift: -.1),
      edge((2, 1), stroke: colors.darkblue, "-|>"),
      bbn((2, 1), [D]),
      bbn((4, 1), [E]),
    ),
  )),
))

=== Labyrinth

Der DFS Algorithmus ähnelt der klassischen Strategie zur Erkundung eines
Labyrinths.
- wir markieren jede besuchte Kreuzung, Ecke und Sackgasse (Vertex)
- wir markieren jeden besuchten Korridor (Kante)
- wir notieren den Rückweg zum Eingang (Start Vertex) ($->$ Rekursion auf dem Stack)

=== Eigenschaften

$"DFS"(G, v)$ besucht alle Vertizes und Kanten in der verbundenen Komponente
von $G$ beginnend bei $v$.

Die von $"DFS"(G, v)$ markierten, besuchten Kanten bilden einen aufspannenden Baum für die
verbundene Komponente von $G$ beginnend bei $v$.

=== Analyse

Setzen/Lesen eines Vertex-/Kanten-Labels benötigt $O(1)$ Zeit.

Jeder Vertex wird zweimal markiert:
- zuerst als UNEXPLORED
- dann als #td[VISITED]

Jede Kante wird zweimal markiert:
- zuerst als UNEXPLORED
- dann als #td[DISCOVERY] oder #tg[BACK]

Die Methode ```java incidentEdges()``` wird pro Vertex einmal aufgerufen.

DFS benötigt $O(n + m)$ Zeit, sofern der Graph mithilfe seiner
Adjazenzlisten-Struktur dargestellt wird.
Es gilt: $sum_v deg(v) = 2 m$.

=== Pfade finden

Wir können den DFS Algorithmus spezialisieren, um einen Pfad zwischen zwei
gegebenen Vertizes $u$ und $z$ zu finden:
- Zuerst rufen wir $"DFS"(G, u)$ mit $u$ als Startvertex auf.
- Mithilfe eines Stacks $S$ merken wir uns den Pfad zwischen
  dem Startvertex und dem aktuellen Vertex.
- Sobald wir den Zielvertex $z$ gefunden haben, geben wir
  den Pfad mithilfe des Stacks aus.

```java
void path(Graph<V> g, Vertex<V> v, Vertex<V> z) {
  vertexMap.put(v, VertexLabelDFS.VISITED);
  vertexStack.push(v);
  if (v.equals(z)) return; // result is vertexStack
  for (Edge e : graph.incidentEdges(v)) {
    if (edgeMap.get(e) != EdgeLabelDFS.UNEXPLORED) continue;
    Vertex<V> o = graph.opposite(v, e);
    if (vertexMap.get(o) == VertexLabelDFS.VISITED) {
      edgeMap.put(e, EdgeLabelBFS.BACK);
      continue;
    }
    edgeMap.put(e, EdgeLabelBFS.DISCOVERY);
    vertexStack.push(e);
    path(g, o, z);
    vertexStack.pop();
  }
  vertexStack.pop();
}
```

=== Zyklen finden

Wir können den DFS Algorithmus spezialisieren, um einfache Zyklen zu finden:
- Mithilfe eines Stacks $S$ merken wir uns den Pfad zwischen dem Startvertex und dem aktuellen Vertex.
- Sobald wir auf eine $"Back-Edge"(v, w)$ treffen, geben wir den Zyklus als Teil des Stacks aus:
  vom obersten Stackelement bis zum Vertex $w$.

```java
Stack<V> cycle(Graph<V> g, Vertex<V> v) {
  vertexMap.put(v, VertexLabelDFS.VISITED);
  vertexStack.push(v);
  for (Edge e : graph.incidentEdges(v)) {
    if (edgeMap.get(e) != EdgeLabelDFS.UNEXPLORED) continue;
    Vertex<V> o = graph.opposite(v, e);
    vertexStack.push(e);
    if (vertexMap.get(o) == VertexLabelDFS.UNEXPLORED) {
      edgeMap.put(e, EdgeLabelBFS.DISCOVERY);
      cycle(g, o);
      vertexStack.pop();
      continue;
    }
    Stack<V> t = new Stack<>();
    Vertex<V> w;
    do {
      w = vertexStack.pop();
      t.push(w);
    } while (!o.equals(w));
    return t; // result is t
  }
  vertexStack.pop();
  return null;
}
```

// === Performance
//
// DFS auf einem Graphen mit $n$ Vertizes und $m$ Kanten benötigt $O(n + m)$ Zeit

== Breadth-First Search (BFS)

Breadth-First Search (BFS) ist eine generelle Technik für die Traversierung
eines Graphen.

Eine BFS Traversierung eines
Graphen $G$
- besucht alle Vertizes und alle Kanten von $G$
- bestimmt, ob $G$ verbunden ist
- berechnet / bestimmt die verbundene Komponenten von $G$
- berechnet einen aufspannenden Wald von $G$

BFS kann man auch erweitern, um andere Graphenprobleme zu lösen:
- Finden und Ausgeben eines Pfades mit einer minimalen Anzahl Kanten zwischen zwei gegebenen Vertizes.
- Finden von einfachen Zyklen, falls es solche gibt

=== Algorithmus

Der Algorithmus benutzt auch einen Mechanismus, um "Labels" auf Kanten und Vertizes zu setzen.

```java
void bfs(Graph<V> graph) {
  for (Vertex<V> u : graph.vertices())
    vertexMap.put(u, VertexLabelBFS.UNEXPLORED);
  for (Edge e : graph.edges())
    edgeMap.put(e, EdgeLabelBFS.UNEXPLORED);
  for (Vertex<V> v : graph.vertices())
    if (vertexMap.get(v) == VertexLabelBFS.UNEXPLORED)
      dfs(graph, v);
}
void dfs(Graph<V> graph, Vertex<V> s) {
  ArrayList<LinkedList<Vertex<V>>> lists = new ArrayList<>();
  LinkedList<Vertex<V>> cur = new LinkedList<>();
  vertexMap.put(s, VertexLabelBFS.VISITED);
  cur.add(s);
  lists.add(cur);
  while (true) {
    LinkedList<Vertex<V>> l = new LinkedList<>();
    for (Vertex<V> v : cur)
      for (Edge e : graph.incidentEdges(v)) {
        if (edgeMap.get(e) != EdgeLabelBFS.UNEXPLORED) continue;
        Vertex<V> o = graph.opposite(v, e);
        if (vertexMap.get(o) == VertexLabelBFS.VISITED) {
          edgeMap.put(e, EdgeLabelBFS.CROSS);
          continue;
        }
        edgeMap.put(e, EdgeLabelBFS.DISCOVERY);
        l.add(o);
      }
    if (l.size() > 0) lists.add(l);
    else break;
    cur = l;
  }
}
```

#exbox(breakable: true, grid(
  columns: 3,
  grid(
    columns: 2,
    align: horizon,
    grid.cell(stroke: 1pt, [A], inset: .5em), [unexplored vertex],
    grid.cell(stroke: 1pt, fill: colors-l.darkblue, [A], inset: .5em),
    [visited vertex],
    [*$-$*], [unexplored edge],
    [*$td(->)$*], [discovery edge],
    [*$tg(->)$*], [back edge],
  ),

  ..add-num((
    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, shift: .1),
      edge(<a>, <c>),
      bnode((1, 2), [E], name: <e>),
      edge(<e>, <c>),
      bnode((3, 2), [F], name: <f>),
      edge(<f>, <c>),
      edge(<f>, <d>),
      bnode((2, 1), [C], name: <c>),
      edge(<c>, <d>),
      bnode((4, 1), [D], name: <d>),
    ),

    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bnode((1, 2), [E], name: <e>),
      edge(<e>, <c>),
      bnode((3, 2), [F], name: <f>),
      edge(<f>, <c>),
      edge(<f>, <d>),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>),
      bnode((4, 1), [D], name: <d>),
    ),

    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>, <d>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bnode((1, 2), [E], name: <e>),
      edge(<e>, <c>),
      bnode((3, 2), [F], name: <f>),
      edge(<f>, <c>),
      edge(<f>, <d>),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>),
      bbn((4, 1), [D], name: <d>),
    ),
    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>, <d>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>, stroke: colors.green, "--|>"),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bnode((1, 2), [E], name: <e>),
      edge(<e>, <c>),
      bnode((3, 2), [F], name: <f>),
      edge(<f>, <c>),
      edge(<f>, <d>),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>),
      bbn((4, 1), [D], name: <d>),
    ),
    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>, <d>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((0, 2), $L_2$),
      node(
        enclose: ((0, 2), <e>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>, stroke: colors.green, "--|>"),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>, stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bbn((1, 2), [E], name: <e>),
      edge(<e>, <c>),
      bnode((3, 2), [F], name: <f>),
      edge(<f>, <c>),
      edge(<f>, <d>),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>),
      bbn((4, 1), [D], name: <d>),
    ),
    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>, <d>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((0, 2), $L_2$),
      node(
        enclose: ((0, 2), <e>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>, stroke: colors.green, "--|>"),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>, stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bbn((1, 2), [E], name: <e>),
      edge(<e>, <c>),
      bnode((3, 2), [F], name: <f>),
      edge(<f>, <c>),
      edge(<f>, <d>),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>, stroke: colors.green, "--|>"),
      bbn((4, 1), [D], name: <d>),
    ),
    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>, <d>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((0, 2), $L_2$),
      node(
        enclose: ((0, 2), <e>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>, stroke: colors.green, "--|>"),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>, stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bbn((1, 2), [E], name: <e>),
      edge(<e>, <c>, stroke: colors.green, "<|--"),
      bnode((3, 2), [F], name: <f>),
      edge(<f>, <c>),
      edge(<f>, <d>),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>, stroke: colors.green, "--|>"),
      bbn((4, 1), [D], name: <d>),
    ),
    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>, <d>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((0, 2), $L_2$),
      node(
        enclose: ((0, 2), <e>, <f>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>, stroke: colors.green, "--|>"),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>, stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bbn((1, 2), [E], name: <e>),
      edge(<e>, <c>, stroke: colors.green, "<|--"),
      bbn((3, 2), [F], name: <f>),
      edge(<f>, <c>, stroke: colors.darkblue, "<|-"),
      edge(<f>, <d>),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>, stroke: colors.green, "--|>"),
      bbn((4, 1), [D], name: <d>),
    ),

    diagram(
      nbn((0, 0), $L_0$),
      node(
        enclose: ((0, 0), <a>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((-1, 1), $L_1$),
      node(
        enclose: ((-1, 1), <b>, <c>, <d>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),
      nbn((0, 2), $L_2$),
      node(
        enclose: ((0, 2), <e>, <f>),
        inset: 3pt,
        fill: colors-l.comment,
        stroke: .5pt,
      ),

      bbn((0, 1), [B], name: <b>),
      edge(<b>, <c>, stroke: colors.green, "--|>"),
      edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
      edge(<b>, <e>, stroke: colors.darkblue, "-|>"),
      bbn((1, 0), [A], name: <a>),
      edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
      edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
      bbn((1, 2), [E], name: <e>),
      edge(<e>, <c>, stroke: colors.green, "<|--"),
      bbn((3, 2), [F], name: <f>),
      edge(<f>, <c>, stroke: colors.darkblue, "<|-"),
      edge(<f>, <d>, stroke: colors.green, "<|--"),
      bbn((2, 1), [C], name: <c>),
      edge(<c>, <d>, stroke: colors.green, "--|>"),
      bbn((4, 1), [D], name: <d>),
    ),
  )),
))

=== Eigenschaften

/ $G_s$: verbundene Komponente von $s$ ($s$: Start-Vertex)

$"BFS"(G, s)$ besucht alle Vertizes und Kanten in $G_s$.

Die Discovery-Kanten von $"BFS"(G, s)$ bilden einen aufspannenden Baum $T_s$ von $G_s$.

Für jeden Vertex $v$ in $L_i$ gilt:
- der Pfad in $T_s$ von $s$ nach $v$ besitzt $i$ Kanten.
- jeder Pfad von $s$ nach $v$ in $G_s$ besitzt mindestens $i$ Kanten.

=== Analyse

Setzen/Lesen eines Vertex-/Kanten-Labels benötigt $O(1)$ Zeit.

Jeder Vertex wird zweifach markiert:
- als UNEXPLORED
- oder als #td[VISITED]

Jede Kante wird zweifach markiert:
- als UNEXPLORED
- oder als #td[DISCOVERY] oder #tg[BACK]

Jeder Vertex wird einmal in die Sequenz $L_i$ eingetragen.

Die Methode ```java incidentEdges()``` wird pro Vertex einmal aufgerufen.

BFS benötigt $O(n + m)$ Zeit, sofern der Graph mithilfe seiner
Adjazenzlisten-Struktur dargestellt wird.
Es gilt: $sum_v deg(v) = 2 m$.

=== Applikationen

Wir können die BFS Traversierung eines Graphen $G$ benutzen, um folgende Probleme
in $O(n + m)$ Zeit zu lösen:

- bestimmen der verbundenen Komponenten von $G$
- bestimmen eines aufspannenden Waldes von $G$
- bestimmen eines einfachen Zyklus in $G$, oder bestimmen, ob $G$ ein Wald ist.
- bei zwei gegebenen Vertizes von $G$: finden eines Pfades in $G$ zwischen den
  beiden Vertizes mit minimaler Anzahl Kanten oder bestimmen, ob ein solcher Pfad existiert.

// === Performance
//
// BFS auf einem Graphen mit $n$ Vertizes und $m$ Kanten benötigt $O(n + m)$ Zeit.

== DFS vs BFS

#table(
  columns: (auto, 1fr, 1fr),
  [Anwendung], [DFS], [BFS],
  [Aufspannender Wald, Verbundene Komponenten, Pfade, Zyklen], cg, cg,

  [Kürzester Pfad], cr, cg,
)

/ Rückwärtskante (DFS): Back Edge $(v, w)$ -- $w$ ist ein Vorfahre von $v$ im
  Baum der der Suchkanten \
  #diagram(
    bbn((0, 1), [B]),
    edge((1, 0), stroke: colors.darkblue, "<|-"),
    edge((1, 2), stroke: colors.darkblue, "-|>"),
    bbn((1, 0), [A]),
    edge((4, 1), stroke: colors.green, "<|--", shift: .1),
    edge((1, 2), stroke: colors.green, "<|--"),
    edge((2, 1), stroke: colors.green, "<|--"),
    bbn((1, 2), [C]),
    edge((4, 1), stroke: colors.darkblue, "-|>", shift: -.1),
    edge((2, 1), stroke: colors.darkblue, "-|>"),
    bbn((2, 1), [D]),
    bbn((4, 1), [E]),
  )
/ Kreuzungskante (BFS): Cross Edge $(v, w)$ -- $w$ ist auf der selben Stufe wie
  $v$ oder auf dem nächsten Level im Discovery-Kantenbaum \
  #diagram(
    nbn((0, 0), $L_0$),
    node(
      enclose: ((0, 0), <a>),
      inset: 3pt,
      fill: colors-l.comment,
      stroke: .5pt,
    ),
    nbn((-1, 1), $L_1$),
    node(
      enclose: ((-1, 1), <b>, <c>, <d>),
      inset: 3pt,
      fill: colors-l.comment,
      stroke: .5pt,
    ),
    nbn((0, 2), $L_2$),
    node(
      enclose: ((0, 2), <e>, <f>),
      inset: 3pt,
      fill: colors-l.comment,
      stroke: .5pt,
    ),

    bbn((0, 1), [B], name: <b>),
    edge(<b>, <c>, stroke: colors.green, "--|>"),
    edge(<b>, <a>, stroke: colors.darkblue, "<|-"),
    edge(<b>, <e>, stroke: colors.darkblue, "-|>"),
    bbn((1, 0), [A], name: <a>),
    edge(<a>, <d>, stroke: colors.darkblue, "-|>", shift: .1),
    edge(<a>, <c>, stroke: colors.darkblue, "-|>"),
    bbn((1, 2), [E], name: <e>),
    edge(<e>, <c>, stroke: colors.green, "<|--"),
    bbn((3, 2), [F], name: <f>),
    edge(<f>, <c>, stroke: colors.darkblue, "<|-"),
    edge(<f>, <d>, stroke: colors.green, "<|--"),
    bbn((2, 1), [C], name: <c>),
    edge(<c>, <d>, stroke: colors.green, "--|>"),
    bbn((4, 1), [D], name: <d>),
  )

= Gerichtete Graphen

Ein gerichteter Graph (Directed Graph / Digraph) ist ein Graph, dessen Kanten
alle gerichtet sind.

Ein Digraph $G = (V,E)$ hat die Eigenschaft, dass
jede Kante nur in eine Richtung geht:
Kante $(a,b)$ geht von $a$ nach $b$, aber nicht $b$ nach $a$.

Wenn $G$ einfach ist: $m <= n(n-1)$

Wenn In- und Out-Kanten in separaten Adjazenz-Listen sind:
Laufzeit für Zugriff auf In- und Out-Kanten
proportional zur Grösse der Listen

/ Scheduling: Kante $(a,b)$ bedeutet, dass Task $a$ terminieren muss bevor Task $b$ gestartet wird
/ Erreichbarkeit: Gegeben DFS Baum mit Wurzel $v$: Vertizes _erreichbar_ von $v$ durch gerichtete Pfade
  #grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    diagram(
      bnode((0, 0), [E], name: <e>),
      edge(<d>, "-|>"),
      edge(<a>, "-|>"),
      bnode((2, 0), [D], name: <d>),
      edge(<c>, "-|>"),
      bnode((1, 1), [C], name: <c>),
      edge(<e>, "-|>"),
      bnode((3, 1), [F], name: <f>),
      edge(<d>, "-|>"),
      bnode((0, 2), [A], name: <a>),
      edge(<c>, "-|>"),
      bnode((2, 2), [B], name: <b>),
      edge(<a>, "-|>"),
      edge(<c>, "-|>"),
      edge(<d>, "-|>"),
      edge(<f>, "-|>"),
    ),
    diagram(
      bnode((0, 0), [E], name: <e>),
      edge(<d>, "-|>"),
      bnode((2, 0), [D], name: <d>),
      bnode((1, 1), [C], name: <c>),
      edge(<e>, "-|>"),
      bnode((3, 1), [F], name: <f>),
      bnode((0, 2), [A], name: <a>),
      edge(<c>, "-|>"),
      bbn((2, 2), [B], name: <b>),
      edge(<a>, "-|>"),
      edge(<f>, "-|>"),
      nbn((2.5, 2), $v$),
    ),
    diagram(
      bnode((0, 0), [E], name: <e>),
      edge(<d>, "-|>"),
      edge(<a>, "-|>"),
      bnode((2, 0), [D], name: <d>),
      bbn((1, 1), [C], name: <c>),
      edge(<e>, "-|>"),
      bnode((0, 2), [A], name: <a>),
      nbn((1.5, 1), $v$),
    ),
  )
/ Strong connectivity: Jeder Vertex kann alle anderen Vertizes erreichen \
  #diagram(
    bnode((0, 0), [A], name: <a>),
    edge(<c>, "-|>"),
    edge(<d>, "-|>"),
    edge(<f>, "-|>"),
    bnode((4, 0), [G], name: <g>),
    edge(<a>, "-|>"),
    edge(<b>, "-|>"),
    bnode((2, 1), [C], name: <c>),
    edge(<g>, "-|>"),
    bnode((2, 2), [D], name: <d>),
    edge(<e>, "-|>"),
    edge(<g>, "-|>"),
    bnode((3, 3), [E], name: <e>),
    edge(<b>, "-|>"),
    bnode((0, 4), [F], name: <f>),
    edge(<d>, "-|>"),
    edge(<e>, "-|>"),
    bnode((4, 4), [B], name: <b>),
    edge(<f>, "-|>"),
  )
/ Streng verbundene Komponenten:
  Maximaler Subgraph, sodass jeder Vertex alle anderen Vertizes im Subgraph erreichen kann

  Laufzeit: $O(n+m)$ mit Tiefensuche, ist aber komplizierter (ähnlich zu
  Biconnectivity) \
  #diagram(
    bnode((0, 0), [A], name: <a>),
    edge(<c>, "-|>"),
    edge(<f>, "-|>"),
    bnode((4, 0), [G], name: <g>),
    edge(<a>, "-|>"),
    edge(<b>, "-|>"),
    bnode((2, 1), [C], name: <c>),
    edge(<g>, "-|>"),
    bnode((2, 2), [D], name: <d>),
    edge(<e>, "-|>"),
    bnode((3, 3), [E], name: <e>),
    edge(<b>, "-|>"),
    bnode((0, 4), [F], name: <f>),
    edge(<d>, "-|>"),
    edge(<e>, "-|>"),
    bnode((4, 4), [B], name: <b>),
    edge(<f>, "-|>"),
    node((5, 0), stroke: none, ${A,C,G}$),
    node((5, 4), stroke: none, ${F, D, E, B}$),
  )

== Gerichtete Tiefensuche

Wir können die Traversierungs-Algorithmen (DFS und BFS) für Digraphen
spezialisieren, indem Kanten nur entlang ihrer Richtung traversiert werden.
Im gerichteten DFS-Algorithmus haben wir vier Typen von Kanten:
#grid(
  columns: (1fr, auto),
  [
    / Baumkanten (discovery): Kante des Waldes *$td(->)$*
    / Rückkanten (back): Verbindung zu einem Vorgänger *$tg(->)$*
    / Vorwärtskanten (forward): Verbindung zu einem Nachfolger im Baum *$to(->)$*
    / Kreuzungskanten (cross): Alle übrigen Kanten *$->$*
  ],
  diagram(
    bnode((1, 0), [A], name: <a>),
    edge(<e>, "-|>", stroke: colors.darkblue),
    edge(<b>, "-|>", stroke: colors.darkblue),
    edge(<d>, "--|>", stroke: colors.orange),
    bnode((0, 1), [E], name: <e>),
    edge(<d>, "-|>"),
    bnode((2, 1), [B], name: <b>),
    edge(<d>, "-|>", stroke: colors.darkblue),
    edge(<c>, "-|>", stroke: colors.darkblue),
    bnode((1, 2), [D], name: <d>),
    edge(<c>, "-|>"),
    bnode((3, 2), [C], name: <c>),
    edge(<a>, "--|>", stroke: colors.green, bend: -45deg),
  ),
)
Eine gerichtete Tiefensuche beginnt bei einem Vertex $s$ und bestimmt
die Vertizes, welche von $s$ aus erreichbar sind.



== Strong Connectivity Algorithmus

#grid(
  columns: (1fr, auto),
  [
    Wähle einen Vertex $v$ in $G$.

    Führe eine Tiefensuche von $v$ in $G$ durch
    - wenn es einen nicht besuchten Vertex $w$ gibt:\ ```java return false; // NOK```

    $G'$ sei $G$ mit umgekehrten Kanten (Richtungen)

    Führe eine Tiefensuche durch von $v$ in $G'$
    - wenn es einen nicht besuchten Vertex $w$ gibt:\ ```java return false; // NOK```
    - sonst: ```java return true; // OK```

    Laufzeit: $O(n+m)$
  ],
  grid(
    columns: 2,
    diagram(
      nbn((2, -1), $ G $),
      nbn((0, -.75), $v$, height: 1pt),
      bbn((0, 0), [A], name: <a>),
      edge(<c>, "-|>", stroke: 2pt),
      edge(<d>, "-|>"),
      edge(<f>, "-|>"),
      bnode((4, 0), [G], name: <g>),
      edge(<a>, "-|>"),
      edge(<b>, "-|>", stroke: 2pt),
      bnode((2, 1), [C], name: <c>),
      edge(<g>, "-|>", stroke: 2pt),
      bnode((2, 2), [D], name: <d>),
      edge(<e>, "-|>", stroke: 2pt),
      edge(<g>, "-|>"),
      bnode((3, 3), [E], name: <e>),
      edge(<b>, "-|>"),
      bnode((0, 4), [F], name: <f>),
      edge(<d>, "-|>", stroke: 2pt),
      edge(<e>, "-|>"),
      bnode((4, 4), [B], name: <b>),
      edge(<f>, "-|>", stroke: 2pt),
    ),
    diagram(
      nbn((2, -1), $ G' $),
      nbn((0, -.75), $v$, height: 1pt),
      bbn((0, 0), [A], name: <a>),
      edge(<c>, "<|-"),
      edge(<d>, "<|-"),
      edge(<f>, "<|-"),
      bnode((4, 0), [G], name: <g>),
      edge(<a>, "<|-", stroke: 2pt),
      edge(<b>, "<|-"),
      bnode((2, 1), [C], name: <c>),
      edge(<g>, "<|-", stroke: 2pt),
      bnode((2, 2), [D], name: <d>),
      edge(<e>, "<|-"),
      edge(<g>, "<|-", stroke: 2pt),
      bnode((3, 3), [E], name: <e>),
      edge(<b>, "<|-", stroke: 2pt),
      bnode((0, 4), [F], name: <f>),
      edge(<d>, "<|-", stroke: 2pt),
      edge(<e>, "<|-"),
      bnode((4, 4), [B], name: <b>),
      edge(<f>, "<|-", stroke: 2pt),
    ),
  ),
)


== Transitiver Abschluss

#grid(
  columns: 2,
  grid.cell(rowspan: 2)[

    Gegeben ist ein Digraph $G$: der transitive Abschluss von $G$ ist
    der Digraph $G^*$, sodass $G^*$ die gleichen Vertizes wie $G$ hat und wenn $G$ einen gerichteten Pfad
    von $u$ nach $v$ hat ($u != v$), dass $G^*$ eine gerichtete Kante von $u$ nach
    $v$ hat.

    Der transitive Abschluss stellt die gesamte Erreichbarkeitsinformation über
    einen Digraph zur Verfügung.

  ],
  diagram(
    spacing: (2em, 1em),
    bnode((0, 0), [B], name: <b>),
    edge(<c>, "-|>"),
    edge(<d>, "-|>"),
    bnode((1, 0), [D], name: <d>),
    edge(<e>, "-|>"),
    bnode((2, 0), [E], name: <e>),
    bnode((0, 2), [A], name: <a>),
    edge(<c>, "-|>"),
    bnode((1, 2), [C], name: <c>),
    edge(<d>, "-|>"),
    nbn((2, 2), $G$),
  ),
  diagram(
    spacing: (2em, 1em),
    bnode((0, 0), [B], name: <b>),
    edge(<c>, "-|>"),
    edge(<d>, "-|>"),
    edge(<e>, "-|>", bend: 45deg, stroke: colors.darkblue),
    bnode((1, 0), [D], name: <d>),
    edge(<e>, "-|>"),
    bnode((2, 0), [E], name: <e>),
    bnode((0, 2), [A], name: <a>),
    edge(<d>, "-|>", stroke: colors.darkblue),
    edge(<e>, "-|>", stroke: colors.darkblue),
    edge(<c>, "-|>"),
    bnode((1, 2), [C], name: <c>),
    edge(<e>, "-|>", stroke: colors.darkblue),
    edge(<d>, "-|>"),
    nbn((2, 2), $G^*$),
  ),
)

/ Berechnung: Tiefensuche, beginnend bei jedem Vertex $O(n(n+m))$ oder
  Floyd-Warshall Algorithmus (Dynamische Programmierung)

=== Floyd-Warshall Algorithmus

Floyd-Warshall's Algorithmus nummeriert die Vertizes von $G$ als
$v_1 , ..., v_n$ und berechnet eine Serie von Digraphen $G_0 = G, ..., G_n$.
Der Digraph $G_k$ hat eine gerichtete Kante $(v_i, v_j)$, falls $G$ einen gerichteten
Pfad von $v_i$ nach $v_j$ mit Zwischenvertex aus der Menge ${v_1 , ..., v_k}$
hat. In jeder Phase $k$ wird der Digraph $G_k$ aus $G_(k −1)$ berechnet.
Es gilt: $G_n = G^*$

Laufzeit: $O(n^3)$

Annahme: ```java areAdjacent(from, to)```
mit $O(1)$ (d.h. Adjazenz-Matrix)

+ Nummerierung der Vertizes: $1, 2, ..., n$
+ beachte nur Pfade mit Vertizes $1, 2, ..., k$ als Zwischenvertex \
  #diagram(
    spacing: 2em,
    bnode((0, 0), [i], name: <i>),
    edge(
      <j>,
      "--|>",
      label: [
        Enthält nur Vertizes $1,...,k$ (füge diese Kante hinzu)
      ],
      label-side: left,
    ),
    edge(
      <k>,
      "-|>",
      label: [
        Enthält nur Vertizes $1,...,k-1$
      ],
      label-side: right,
    ),
    bnode((2, 1), [j], name: <j>),
    bnode((1, 2), [k], name: <k>),
    edge(
      <j>,
      "-|>",
      label: [
        Enthält nur Vertizes $1,...,k-1$
      ],
      label-side: right,
    ),
  )

```java
Graph<V> floydWarshall(Graph<V> graph) {
  List<Vertex<V>> vertices = graph.vertices();
  int n = vertices.size();
  Graph<V> prev = graph.clone();
  for (int k = 0; k < n; k++) {
    Graph<V> cur = prev.clone();
    Vertex<V> inter = vertices.get(k);
    for (int i = 0; i < n; i++) {
      if (i == k) continue;
      Vertex<V> from = vertices.get(i);
      for (int j = 0; j < n; j++) {
        if (j == i || j == k) continue;
        Vertex<V> to = vertices.get(j);
        if (prev.areAdjacent(from, inter) && prev.areAdjacent(inter, to)
                                          && !cur.areAdjacent(from, to))
            cur.insertEdge(from, to, k);
      }
    }
    prev = cur;
  }
  return prev;
}
```

#exbox(grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  align: center,
  ..add-num((
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),
      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>),
      bnode((0, 2), [O], name: <o>),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>),
      edge(<o>, "-|>"),
      bnode((0, 1), [D], name: <d>),
      edge(<s>, "-|>"),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
    ),
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),
      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>),
      bnode((0, 2), [O], name: <o>),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>, stroke: colors.red),
      edge(<o>, "-|>"),
      bnode((0, 1), [D], name: <d>),
      edge(<s>, "-|>"),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", stroke: colors.red, bend: -20deg),
    ),
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),
      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>, stroke: colors.red),
      bnode((0, 2), [O], name: <o>),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>),
      edge(<o>, "-|>"),
      bnode((0, 1), [D], name: <d>),
      edge(<s>, "-|>"),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: -20deg),
    ),
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),
      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>),
      bnode((0, 2), [O], name: <o>),
      edge(<s>, "-|>", stroke: colors.red, bend: 45deg),
      edge(<l>, "-|>", stroke: colors.red, bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>),
      edge(<o>, "-|>", stroke: colors.red, bend: 20deg),
      edge(<l>, "-|>", stroke: colors.red),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>),
      edge(<o>, "-|>", bend: -20deg),
      bnode((0, 1), [D], name: <d>, stroke: colors.red),
      edge(<s>, "-|>"),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>),
      edge(<s>, "-|>", stroke: colors.red),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: -20deg),
    ),
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),

      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>),
      bnode((0, 2), [O], name: <o>, stroke: colors.red),
      edge(<s>, "-|>", bend: 45deg),
      edge(<l>, "-|>", bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>),
      edge(<o>, "-|>", bend: 20deg),
      edge(<l>, "-|>"),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>),
      edge(<o>, "-|>", bend: -20deg),
      edge(<s>, "-|>", stroke: colors.red, bend: -20deg),
      edge(<d>, "-|>", stroke: colors.red, bend: 20deg),
      bnode((0, 1), [D], name: <d>),
      edge(<s>, "-|>"),
      edge(<l>, "-|>", bend: 20deg),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>),
      edge(<s>, "-|>"),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: -20deg),
    ),
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),

      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>),
      bnode((0, 2), [O], name: <o>),
      edge(<s>, "-|>", bend: 45deg),
      edge(<l>, "-|>", bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>),
      edge(<o>, "-|>", bend: 20deg),
      edge(<l>, "-|>"),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>),
      edge(<s>, "-|>", stroke: colors.red, bend: -45deg),
      edge(<o>, "-|>", stroke: colors.red),
      edge(<d>, "-|>", stroke: colors.red),
      edge(<m>, "-|>", stroke: colors.red),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>),
      edge(<o>, "-|>", bend: -20deg),
      edge(<s>, "-|>", bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((0, 1), [D], name: <d>),
      edge(<s>, "-|>"),
      edge(<l>, "-|>", bend: 20deg),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>, stroke: colors.red),
      edge(<s>, "-|>"),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: -20deg),
    ),
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),

      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>),
      bnode((0, 2), [O], name: <o>),
      edge(<s>, "-|>", bend: 45deg),
      edge(<l>, "-|>", bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>, stroke: colors.red),
      edge(<o>, "-|>", bend: 20deg),
      edge(<l>, "-|>"),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>),
      edge(<s>, "-|>", bend: -45deg),
      edge(<o>, "-|>"),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>),
      edge(<o>, "-|>", bend: -20deg),
      edge(<s>, "-|>", bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((0, 1), [D], name: <d>),
      edge(<s>, "-|>"),
      edge(<l>, "-|>", bend: 20deg),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>),
      edge(<s>, "-|>"),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: -20deg),
    ),
    diagram(
      spacing: 2em,
      nbn(height: 1pt, (0, -.5), $v_2$),
      nbn(height: 1pt, (1, -.5), $v_6$),
      nbn(height: 1pt, (2, -.5), $v_7$),
      nbn(height: 1pt, (2, 1.4), $v_5$),

      nbn(height: 1pt, (0, 2.4), $v_4$),
      nbn(height: 1pt, (1, 2.4), $v_1$),
      nbn(height: 1pt, (0.5, 1), $v_3$),

      bnode((0, 0), [S], name: <s>),
      bnode((0, 2), [O], name: <o>),
      edge(<s>, "-|>", bend: 45deg),
      edge(<l>, "-|>", bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((1, 0), [J], name: <j>),
      edge(<o>, "-|>", bend: 20deg),
      edge(<l>, "-|>"),
      edge(<s>, "-|>"),
      edge(<b>, "-|>", bend: 20deg),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      bnode((2, 0), [B], name: <b>, stroke: colors.red),
      edge(<s>, "-|>", bend: -45deg),
      edge(<o>, "-|>"),
      edge(<d>, "-|>"),
      edge(<m>, "-|>"),
      edge(<j>, "-|>", bend: 20deg),
      edge(<m>, "-|>"),
      bnode((1, 2), [L], name: <l>),
      edge(<o>, "-|>", bend: -20deg),
      edge(<s>, "-|>", bend: -20deg),
      edge(<d>, "-|>", bend: 20deg),
      bnode((0, 1), [D], name: <d>),
      edge(<s>, "-|>"),
      edge(<l>, "-|>", bend: 20deg),
      edge(<o>, "-|>", bend: 20deg),
      bnode((2, 1), [M], name: <m>),
      edge(<s>, "-|>"),
      edge(<d>, "-|>", bend: -25deg),
      edge(<l>, "-|>"),
      edge(<o>, "-|>", bend: -20deg),
    ),
  ))
))

== DAG's und topologische Ordnung

#grid(
  columns: (3.25fr, 1fr),
  grid.cell(rowspan: 2)[
    Ein gerichteter azyklischer Graph (Directed Acyclic Graph (DAG)) ist ein Digraph, der keine gerichtete
    Zyklen enthält.

    Eine topologische Ordnung eines Digraphs ist definiert durch die
    Nummerierung: $v_1 , ..., v_n$ der Vertizes, sodass für jede Kante
    $(v_i , v_j)$ gilt: $i < j$

    Beispiel: in einem Task-Scheduling Digraphen bestimmt die
    topologische Ordnung die Task-Sequenz mit Präzedenzbedingung

    / Theorem: Ein Digraph erlaubt nur dann eine topologische Ordnung, wenn es sich um einen DAG handelt.
  ],
  diagram(
    spacing: (2em, 1em),
    bnode((0, 0), [B], name: <b>),
    edge(<c>, "-|>"),
    edge(<d>, "-|>"),
    bnode((1, 0), [D], name: <d>),
    edge(<e>, "-|>"),
    bnode((2, 0), [E], name: <e>),
    bnode((0, 2), [A], name: <a>),
    edge(<c>, "-|>"),
    bnode((1, 2), [C], name: <c>),
    edge(<d>, "-|>"),
    nbn((2, 2), [DAG\ $G$]),
  ),
  diagram(
    spacing: (2em, 1em),
    bnode((0, 0), [B], name: <b>),
    edge(<c>, "-|>"),
    edge(<d>, "-|>"),
    bnode((1, 0), [D], name: <d>),
    edge(<e>, "-|>"),
    bnode((2, 0), [E], name: <e>),
    bnode((0, 2), [A], name: <a>),
    edge(<c>, "-|>"),
    bnode((1, 2), [C], name: <c>),
    edge(<d>, "-|>"),
    nbn((2, 2), box(width: 6em)[Topological\ ordering\ of $G$]),
    nbn((0, -.75), $v_1$),
    nbn((1, -.75), $v_4$),
    nbn((2, -.75), $v_5$),
    nbn((0, 2.75), $v_2$),
    nbn((1, 2.75), $v_3$),
  ),
)

=== Topologische Sortierung

Nummeriere Vertizes, sodass für $(u,v)$ in $E$ gilt: $u < v$

Laufzeit: $O(n + m)$

```java
Map<Vertex<V>, Integer> topologicalSort(Graph<V> graph) {
  List<Vertex<V>> vertices = graph.vertices();
  int n = vertices.size();
  Graph<V> h = graph.clone();
  while (!h.isEmpty()) {
    Vertex<V> sink = null;
    for (Vertex<V> v : h.vertices())
      if (h.outgoingEdges(v).size() == 0) { sink = v; break; }
    labels.put(sink, n);
    n--;
    h.removeVertex(sink);
  }
  return labels;
}
```

=== Topologische Sortierung mit Tiefensuche

Laufzeit: $O(n + m)$

```java
// ...
int n;
HashMap<Vertex<V>, VertexLabel> vertexMap = new HashMap<>();
HashMap<Edge<Integer>, EdgeLabel> edgeMap = new HashMap<>();
HashMap<Vertex<V>, Integer> result = new HashMap<>();
// ...
```

```java
void topologicalDFS(Graph<V> graph) {
  n = graph.numVertices();
  for (Vertex<V> v : graph.vertices())
    vertexMap.put(v, VertexLabel.UNEXPLORED);
  for (Edge<Integer> e : graph.edges())
    edgeMap.put(e, EdgeLabel.UNEXPLORED);
  for (Vertex<V> v : graph.vertices())
    if (vertexMap.get(v) == VertexLabel.UNEXPLORED)
      topologicalDFS(graph, v);
}
void topologicalDFS(Graph<V> graph, Vertex<V> v) {
  vertexMap.put(v, VertexLabel.VISITED);
  for (Edge<Integer> e : graph.outgoingEdges(v)) {
    if (edgeMap.get(e) != EdgeLabel.UNEXPLORED) continue;
    Vertex<V> w = graph.opposite(v, e);
    if (vertexMap.get(w) != VertexLabel.UNEXPLORED) continue;
    edgeMap.put(e, EdgeLabel.DISCOVERY);
    topologicalDFS(graph, w);
  }
  result.put(v, n);
  n--;
}
```

#let topodiag = s => {
  let nr = (p, n) => if s > n {
    nbn(p, box(
      inset: 2pt,
      fill: if s == n + 1 {
        colors-l.purple
      },
      $#(9 - n)$,
    ))
  }
  let strokk = p => if p { colors.purple + 2pt } else { 1pt }
  diagram(
    spacing: 1.5em,
    bnode((1, 0), [A], name: <a>),
    edge(<g>, "-|>"),
    edge(<b>, "-|>", stroke: strokk(s > 0 and s < 8)),
    bnode((2, 0), [I], name: <i>),
    edge(<g>, "-|>"),
    edge(<h>, "-|>"),
    bnode((0, 1), [B], name: <b>),
    edge(<g>, "-|>", stroke: strokk(s > 4 and s < 7)),
    edge(<e>, "-|>", stroke: strokk(s > 2 and s < 5)),
    edge(<c>, "-|>", stroke: strokk(s > 0 and s < 3)),
    bnode((1.5, 1), [G], name: <g>),
    edge(<h>, "-|>", stroke: strokk(s == 5)),
    bnode((3, 1), [H], name: <h>),
    edge(<f>, "-|>"),
    edge(<d>, "-|>"),
    bnode((1, 2), [E], name: <e>),
    edge(<f>, "-|>", stroke: strokk(s == 3)),
    bnode((2, 2), [F], name: <f>),
    edge(<d>, "-|>"),
    bnode((0, 3), [C], name: <c>),
    edge(<d>, "-|>", stroke: strokk(s == 1)),
    bnode((3, 3), [D], name: <d>),
    if s == 0 {
      nbn((0.5, 0), box(
        inset: 2pt,
        fill: colors-l.purple,
        $v$,
      ))
    },
    nr((3, 3.5), 0),
    nr((0, 3.5), 1),
    nr((2, 2.5), 2),
    nr((1, 2.5), 3),
    nr((3, 0.5), 4),
    nr((1.5, 1.5), 5),
    nr((0, 0.5), 6),
    nr((1, -.5), 7),
    nr((2, -.5), 8),
  )
}

#exbox(breakable: true, grid(
  columns: (1fr, 1fr, 1fr, 1fr), align: center, ..add-num(
    range(10).map(
      topodiag,
    ),
  )
))

= Shortest Path Trees

#let _sptdiag = diagram(
  spacing: (1em, 2em),

  bnode((2, 0), [A], name: <a>),
  bnode((0, 1), [B], name: <b>),
  bnode((2, 1), [C], name: <c>),
  bnode((4, 1), [D], name: <d>),
  bnode((1, 2), [E], name: <e>),
  bnode((3, 2), [F], name: <f>),

  edge(<a>, <b>, label: $8$),
  edge(<a>, <c>, label: $2$),
  edge(<a>, <d>, label: $4$),
  edge(<c>, <b>, label: $7$),
  edge(<c>, <d>, label: $1$),
  edge(<c>, <e>, label: $3$),
  edge(<c>, <f>, label: $9$),
  edge(<b>, <e>, label: $2$),
  edge(<d>, <f>, label: $5$),
)

#let sptdiag = (es, ws, cs, hack: false) => {
  let nbn = nbn.with(height: 1em)
  let ns = (
    ((2, 0), [A], <a>),
    ((0, 1), [B], <b>),
    ((2, 1), [C], <c>),
    ((4, 1), [D], <d>),
    ((1, 2), [E], <e>),
    ((3, 2), [F], <f>),
  )
  diagram(
    spacing: (1em, 2em),
    ..cs.map(xs => node(
      enclose: (ns.at(xs).at(0),),
      stroke: none,
      fill: colors-l.purple.lighten(50%),
      corner-radius: .25em,
      inset: .5em,
    )),
    ..ns
      .zip(ws)
      .enumerate()
      .map(((i, ((p, l, n), w))) => {
        let (x, y) = p
        (
          bnode(
            p,
            l,
            fill: if i == cs.last() { colors-l.red } else if i in cs {
              colors-l.purple
            },
            name: n,
          ),
          nbn((x, y + if y == 0 { -.5 } else { .5 }), $#w$),
        )
      })
      .join(),

    ..(
      (<a>, <b>, $8$),
      (<a>, <c>, if hack { $6$ } else { $2$ }),
      (<a>, <d>, $4$),
      (<c>, <b>, $7$),
      (<c>, <d>, $1$),
      (<c>, <e>, if hack { $0$ } else { $3$ }),
      (<c>, <f>, if hack { $-8$ } else { $9$ }),
      (<b>, <e>, $2$),
      (<d>, <f>, $5$),
    )
      .zip(es)
      .map((((f, t, l), e)) => edge(
        f,
        t,
        label: if e == 1 { tr[#l] } else { l },
        stroke: if e == 0 { colors.fg } else if e == 1 { colors.red } else {
          (paint: colors.fg, dash: "dashed")
        },
      )),
    ..(
      if hack {
        (
          nbn((7.5, -.5), box(width: 14em, height: 4em, fill: colors.bg, [
            C's reale Distanz ist $9 - 8 = 1$ (da $d(F) = 9$),
            aber es ist schon in der
            Wolke mit $d(C)=5$
          ])),
          edge((6, -.5), "-|>", <c>, bend: 10deg),
        )
      }
    ),
  )
}

== Gewichtete Graphen

In einem Gewichteten Graphen hat jede Kante einen
assoziierten nummerischen Wert, das sog. Gewicht der Kante.

Kanten-Gewichte können z.B. Distanzen, Kosten, etc.
repräsentieren.

== Kürzester Pfad

#grid(
  columns: 2,
  [
    Gegeben sei ein gewichteter Graph mit zwei Vertizes $u$ und $v$.
    Wir möchten den Weg mit dem kleinsten totalen Gewicht
    zwischen $u$ und $v$ finden.
    Die Länge des Pfades ist die Summe der Gewichte seiner Kanten.

    Eigenschaften:
    - Ein Teilweg eines kürzesten Weges ist selbst auch ein kürzester Weg
    - Es existiert ein Baum von kürzesten Wegen von einem Start-Vertex zu allen anderen Vertizes
  ],
  diagram(
    spacing: (1em, 2em),

    bbn((2, 0), [A], name: <a>),
    bnode((0, 1), [B], name: <b>),
    bnode((2, 1), [C], name: <c>),
    bnode((4, 1), [D], name: <d>),
    bnode((1, 2), [E], name: <e>),
    bnode((3, 2), [F], name: <f>),

    edge(<a>, <b>, label: $8$),
    edge(<a>, <c>, label: $tr(2)$, stroke: colors.red),
    edge(<a>, <d>, label: $4$),
    edge(<c>, <b>, label: $7$),
    edge(<c>, <d>, label: $tr(1)$, stroke: colors.red),
    edge(<c>, <e>, label: $tr(3)$, stroke: colors.red),
    edge(<c>, <f>, label: $9$),
    edge(<b>, <e>, label: $tr(2)$, stroke: colors.red),
    edge(<d>, <f>, label: $tr(5)$, stroke: colors.red),
  ),
)

== Dijkstra's Algorithmus

Die Distanz eines Vertex $v$ zu einem Vertex $s$ ist
die Länge des kürzesten Pfades zwischen $s$ und $v$.

Dijkstra's Algorithmus berechnet die Distanzen zu allen Vertizes von
einem Start-Vertex $s$ aus.

Annahmen:
- Der Graph ist verbunden
- Die Kanten sind ungerichtet
- Die Kantengewichte sind nicht negativ

Wir bilden eine #highlight(fill: colors-l.purple)[Wolke] (Cloud) von Vertizes, beginnend mit $s$ und
#highlight(fill: colors-l.red)[fügen] nach und nach alle Vertizes ein.

Mit jedem Vertex $v$ speichern wir eine Eigenschaft $d(v)$ welche die
Distanz von $v$ zu $s$ im Untergraph (bestehend aus der Wolke und
den Nachbar-Vertizes) angibt.

Bei jedem Schritt:
- Wir fügen der Wolke den Vertex $u$ hinzu, welcher ausserhalb der
  Wolke ist und die kleinste Distanz $d(u)$ aufweist
- Wir aktualisieren die Distanzen von allen Nachbar-Vertizes von $u$

=== Kanten Relaxation

Schauen wir eine Kante $e = (u,z)$ an, so dass
$u$ der soeben der Wolke hinzugefügte Vertex ist und
$z$ nicht in der Wolke ist.

Die Relaxation einer Kante $e$ aktualisiert die Distanz $d(z)$ wie folgt:
$d(z) <- min(d(z), d(u) + "weight"(e))$

#align(center, grid(
  columns: (1fr, auto, 1fr),
  align: horizon,
  diagram(
    spacing: (3em, 2em),

    (<s>, <u>, <x>).map(x => node(
      enclose: (x,),
      stroke: none,
      fill: colors-l.purple.lighten(50%),
      corner-radius: .25em,
      inset: 1.6em,
    )),

    nbn((1.5, -1.5), box(width: 5em, $tr(d(U) = 50)$)),
    nbn((2.5, -.78), box(width: 5em, $tr(d(Z) = 75)$)),
    pbn((0, 0), [S], name: <s>),
    edge(<s>, <x>, stroke: colors.red),
    edge(<s>, <u>, stroke: colors.red),
    pbn((1, -.5), [U], name: <u>),
    edge(<u>, <z>, label: $ e\ 10 $, label-fill: white.transparentize(100%)),
    pbn((1, .5), [ ], name: <x>),
    edge(<x>, <z>, stroke: colors.red),
    bnode((2, 0), [Z], name: <z>),
  ),
  text(1.5em, $->$),
  diagram(
    spacing: (3em, 2em),

    (<s>, <u>, <x>).map(x => node(
      enclose: (x,),
      stroke: none,
      fill: colors-l.purple.lighten(50%),
      corner-radius: .25em,
      inset: 1.6em,
    )),

    nbn((1.5, -1.5), box(width: 5em, $tr(d(U) = 50)$)),
    nbn((2.5, -.78), box(width: 5em, $tr(d(Z) = 60)$)),
    pbn((0, 0), [S], name: <s>),
    edge(<s>, <x>, stroke: colors.red),
    edge(<s>, <u>, stroke: colors.red),
    pbn((1, -.5), [U], name: <u>),
    edge(
      <u>,
      <z>,
      label: $ tr(e\ 10) $,
      stroke: colors.red,
      label-fill: white.transparentize(100%),
    ),
    pbn((1, .5), [ ], name: <x>),
    edge(<x>, <z>, stroke: (dash: "dashed")),
    bnode((2, 0), [Z], name: <z>),
  ),
))

#let edges = (
  (1, 1, 1, 0, 0, 0, 0, 0, 0),
  (1, 1, 2, 2, 1, 1, 1, 0, 0),
  (1, 1, 2, 2, 1, 1, 2, 0, 1),
  (2, 1, 2, 2, 1, 1, 2, 1, 1),
  (2, 1, 2, 2, 1, 1, 2, 1, 1),
  (2, 1, 2, 2, 1, 1, 2, 1, 1),
)
#let weights = (
  (0, 8, 2, 4, $oo$, $oo$),
  (0, 8, 2, $cancel(4)tr(3)$, $cancel(oo)tr(5)$, $cancel(oo)tr(11)$),
  (0, 8, 2, 3, 5, $cancel(11)tr(8)$),
  (0, $cancel(8)tr(7)$, 2, 3, 5, 8),
  (0, 7, 2, 3, 5, 8),
  (0, 7, 2, 3, 5, 8),
)
#let clouds = (
  (0,),
  (0, 2),
  (0, 2, 3),
  (0, 2, 3, 4),
  (0, 2, 3, 4, 1),
  (0, 2, 3, 4, 1, 5),
)
#exbox(breakable: true, grid(columns: (1fr, 1fr, 1fr), align: center
    + horizon, ..add-num(
    edges.zip(weights, clouds).map(x => sptdiag(..x)),
  )))

=== Algorithmus

#todo[Adaptable Priority Queue, Location-aware Entry]

Eine _Adaptierbare Priority Queue_ speichert die Vertizes ausserhalb der Wolke:
/ Key: Distanz
/ Element: Vertex

Locator-basierte Methoden:
- ```java insert(k, e)``` gibt einen Locator zurück
- ```java replaceKey(l, k)``` ändert den Schlüssel eines Eintrags

Wir speichern zwei Eigenschaften mit jedem Vertex:
- Distanz $d(v)$
- Locator der Priority Queue

#todo[W14A S9 adapt code to reflect pseudocode]
```java
// ...
Map<Vertex<V>, Integer> distances;
Map<Vertex<V>, Entry<Integer, Vertex<V>>> locators;
Map<Vertex<V>, Edge<Integer>> parents;
AdaptablePriorityQueue<Integer, Vertex<V>> apq;
// ...
```
```java
void distances(Graph<V> graph, Vertex<V> s) {
  apq = getAdaptablePriorityQueue(graph);
  for (Vertex<V> v : graph.vertices()) {
    if (v == s) distances.put(v, 0);
    else distances.put(v, Integer.MAX_VALUE);
    Entry<Integer, Vertex<V>> l = apq.insert(distances.get(v), v);
    locators.put(v, l);
    parents.put(v, null);
  }
  while (!apq.isEmpty()) {
    Vertex<V> u = apq.removeMin().getValue();
    for (Edge<Integer> e : graph.incidentEdges(u)) {
      Vertex<V> z = graph.opposite(u, e);
      int r = distances.get(u) + e.getElement();
      if (r >= distances.get(z)) continue;
      distances.put(z, r);
      parents.put(z, e);
      apq.replaceKey(locators.get(z), r);
    }
  }
}
```

=== Analyse

/ Graph Operationen: Methode ```java incidentEdges``` wird für jeden Vertex einmal aufgerufen
/ Label Operationen: Wir setzen/lesen das Distanz- und das Locator-Label eines
  Vertex $z$ insgesamt $O(deg(z))$ mal. Setzen/Lesen eines Labels benötigt
  $O(1)$ Zeit
/ Priority Queue Operationen: Jeder Vertex wird einmal in die Priority Queue eingefügt und einmal
  gelöscht, wobei jedes Einfügen oder Löschen $O(log n)$ Zeit benötigt.
  Der Schlüssel eines Vertex $w$ in der Priority Queue wird maximal
  $deg(w)$ mal geändert, wobei jede Änderung $O(log n)$ Zeit benötigt.

Dijkstra's Algorithmus läuft in $O((n + m) log n)$ Zeit, vorausgesetzt
dass der Graph mit einer Adjazenz-Listen-Struktur implementiert
ist.
Wir erinnern uns, dass $sum_v deg(v) = 2m$

=== Bäume

Wir können Dijkstra's Algorithmus erweitern, damit er einen Baum
von kürzesten Wegen vom Start-Vertex aus zu allen anderen Vertizes zurückgibt.

Mit jedem Vertex speichern wir ein drittes Label:
Die Eltern-Kante im kürzesten Weg.
Im Relaxations-Schritt aktualisieren wir dieses Label.


```java
// ...
void shortestPathTree(Graph<V> graph, Vertex<V> s) {
  // ...
  for (Vertex<V> v : graph.vertices()) {
    // ...
    parents.put(v, null);
    // ...
    for (Edge<Integer> e : graph.incidentEdges(u)) {
      Vertex<V> z = graph.opposite(u, e);
      int r = distances.get(u) + e.getElement();
      if (r >= distances.get(z)) continue;
      distances.put(z, r);
      parents.put(z, e);
      apq.replaceKey(locators.get(z), r);
    }
  }
}
```

=== Wieso es für Gewichte kleiner $0$ nicht funktioniert

#grid(
  columns: (4fr, 5fr),
  [
    Dijkstra's Algorithmus basiert auf der Greedy Methode.
    Wenn ein Vertex mit einer Kante mit einem Gewicht $< 0$ später
    der Wolke hinzugefügt wird, bringt dies die Distanzen für die
    Vertizes durcheinander.
  ],
  align(left, pad(top: .5em, sptdiag(
    (2, 2, 1, 2, 1, 1, 2, 1, 1),
    (0, 7, 5, 4, 5, 9),
    (0, 2, 3, 4, 1),
    hack: true,
  ))),
)

== Bellman-Ford Algorithmus

Funktioniert auch mit negativ-gewichteten Kanten.

Voraussetzung: gerichtete Kanten und keine negativ-gewichtete Schlaufen

Iteration $i$ findet alle kürzesten Pfade welche $i$ Kanten benutzen

Laufzeit: $O(n dot m)$

```java
void distances(Graph<V> graph, Vertex<V> s) {
  for (Vertex<V> v : graph.vertices()) {
    if (v == s) distances.put(v, 0);
    else distances.put(v, Integer.MAX_VALUE);
  }
  for (int i = 1; i < graph.vertices().size(); i++) {
    for (Edge<Integer> e : graph.edges()) {
      Vertex<V> u = graph.origin(e);
      Vertex<V> z = graph.opposite(u, e);
      int r = distances.get(u) + e.getElement();
      if (r < distances.get(z)) distances.put(z, r);
    }
  }
}
```

#todo[W14A S13 code is kinda wrong (no $oo$ checks, no second pass, no changed
  check)]

#let sptdiag2 = (f, t, e, ns, hack: false) => diagram(
  spacing: (1em, 2em),

  ..(
    ((2, 0), <a>),
    ((0, 1), <b>),
    ((2, 1), <c>),
    ((4, 1), <d>),
    ((1, 2), <e>),
    ((3, 2), <f>),
  )
    .zip(ns)
    .enumerate()
    .map(((i, ((p, n), l))) => (
      if f == i { pbn } else if t == i { rbn } else { bnode }
    )(
      p,
      l,
      name: n,
    )),

  ..(
    (<a>, <b>, $8$),
    (<a>, <c>, $-2$),
    (<a>, <d>, $4$),
    (<c>, <b>, $7$),
    (<c>, <d>, $1$),
    (<c>, <e>, $3$),
    (<f>, <c>, $9$),
    (<b>, <e>, if hack { $-5$ } else { $-2$ }),
    (<d>, <f>, $5$),
  )
    .enumerate()
    .map(((i, (f, t, l))) => edge(
      f,
      t,
      if hack and i == 6 { "<|-" } else { "-|>" },
      label: if i == e { tr[#l] } else [#l],
      stroke: if i == e { colors.red } else { colors.fg },
    )),
)

#let ns1 = (
  (0, 1, 0, ($0$, $8$, $oo$, $oo$, $oo$, $oo$)),
  (0, 2, 1, ($0$, $8$, $-2$, $oo$, $oo$, $oo$)),
  (0, 3, 2, ($0$, $8$, $-2$, $4$, $oo$, $oo$)),
  (1, 4, 7, ($0$, $8$, $-2$, $4$, $6$, $oo$)),
  (2, 1, 3, ($0$, $5$, $-2$, $4$, $6$, $oo$)),
  (2, 4, 5, ($0$, $5$, $-2$, $4$, $1$, $oo$)),

  (5, -1, 6, ($0$, $5$, $-2$, $4$, $1$, $oo$)),
  (3, 5, 8, ($0$, $5$, $-2$, $4$, $1$, $9$)),
  (2, 3, 4, ($0$, $5$, $-2$, $-1$, $1$, $9$)),
)
#let ns2 = (
  (3, 5, 8, ($0$, $5$, $-2$, $-1$, $1$, $4$)),
)
#exbox(breakable: true, grid(
  columns: (1fr, 1fr, 1fr),
  align: center + horizon,
  grid.cell(colspan: 3, sptdiag2(-1, -1, -1, (
    $0$,
    $oo$,
    $oo$,
    $oo$,
    $oo$,
    $oo$,
  ))),
  grid.hline(),
  grid.cell(colspan: 3, text(1.5em, $ ""\ i = 1 $)),
  ..add-num(ns1.map(x => sptdiag2(..x))),
  grid.hline(),
  grid.cell(colspan: 3, text(1.5em, $ ""\ i = 2 $)),
  ..add-num(ns2.map(x => sptdiag2(..x))),
))

== DAG-basierter Algorithmus

Funktioniert auch mit negativ-gewichteten Kanten, benutzt eine topologische Reihenfolge.
Benutzt keine ausgefallenen Datenstrukturen und ist viel schneller als Dijkstra's Algorithmus.

Laufzeit: $O(n+m)$

```java
void distances(Graph<V> graph, Vertex<V> s) {
  for (Vertex<V> v : graph.vertices()) {
    if (v == s) distances.put(v, 0);
    else distances.put(v, Integer.MAX_VALUE);
  }
  for (Vertex<V> u : topologicalSort(graph.vertices())) {
    for (Edge<Integer> e : graph.outEdges(u)) {
      Vertex<V> z = graph.opposite(u, e);
      int r = distances.get(u) + e.getElement();
      if (r < distances.get(z)) distances.put(z, r);
    }
  }
}
```

#let nsd = (
  (0, 1, 0, ($0$, $8$, $oo$, $oo$, $oo$, $oo$)),
  (0, 2, 1, ($0$, $8$, $-2$, $oo$, $oo$, $oo$)),
  (0, 3, 2, ($0$, $8$, $-2$, $4$, $oo$, $oo$)),

  (2, 1, 3, ($0$, $5$, $-2$, $4$, $oo$, $oo$)),
  (2, 4, 5, ($0$, $5$, $-2$, $4$, $1$, $oo$)),
  (2, 5, 6, ($0$, $5$, $-2$, $4$, $1$, $7$)),
  (2, 3, 4, ($0$, $5$, $-2$, $-1$, $1$, $7$)),

  (1, 4, 7, ($0$, $5$, $-2$, $-1$, $0$, $7$)),

  (3, 5, 8, ($0$, $5$, $-2$, $-1$, $0$, $4$)),
)

#exbox(grid(
  columns: (1fr, 1fr, 1fr),
  align: center + horizon,
  grid.cell(colspan: 3, sptdiag2(none, -1, -1, (
    $0$,
    $oo$,
    $oo$,
    $oo$,
    $oo$,
    $oo$,
  ))),
  ..add-num(nsd.map(x => sptdiag2(..x, hack: true))),
))

#todo[ab hier nicht prüfungsrelevant]

= Minimum Spanning Trees

/ Aufspannender Subgraph: Subgraph eines Graphen $G$ beinhaltend alle Vertizes von $G$
/ Aufspannender Baum: Aufspannender Subgraph, der selbst ein (freier) Baum ist
/ Minimal Aufspannender Baum (MST): Aufspannender Baum eines gewichteten Graphen
  mit minimalem totalen Kantengewicht \
  #{
    let redge = (f, t, l) => edge(f, t, label: tr[#l], stroke: colors.red)
    let bedge = (f, t, l) => edge(f, t, label: [#l], stroke: (dash: "dashed"))
    diagram(
      spacing: 3em,
      bnode((1, 0), [A], name: <a>),
      bnode((2, 0), [B], name: <b>),
      bnode((0, 1), [C], name: <c>),
      bnode((1, 1), [D], name: <d>),
      bnode((2, 1), [E], name: <e>),
      bnode((0, 2), [F], name: <f>),
      bnode((2, 2), [G], name: <g>),

      bedge(<a>, <b>, [10]),
      redge(<a>, <c>, [1]),
      redge(<a>, <d>, [6]),
      redge(<b>, <e>, [7]),
      bedge(<c>, <d>, [9]),
      redge(<c>, <f>, [4]),
      redge(<d>, <e>, [3]),
      bedge(<d>, <f>, [8]),
      bedge(<d>, <g>, [5]),
      redge(<e>, <g>, [2]),
    )
  }

== Eigenschaften

=== Schlaufen-Eigenschaft

$T$ sei ein minimal aufspannender Baum eines gewichteten Graphen $G$.

$e$ sei eine Kante von $G$, welche nicht in $T$ ist und $C$ sei die Schlaufe, die
durch $e$ mit $T$ entsteht.

/ Behauptung: Für jede Kante $f$ von $C$: $"weight"(f) <= "weight"(e)$
/ Beweis: Wenn $"weight"(f) > "weight"(e)$ können wir einen besseren aufspannenden
  Baum erreichen indem wir $e$ mit $f$ ersetzen.

#todo[W14B S3 diagram]

=== Aufteilungs-Eigenschaft

Sei $G$ aufgeteilt in zwei Vertex Teilmengen $U$ und $V$.

Sei $e$ eine Kante mit dem kleinsten Gewicht zwischen den Partitionen.

/ Behauptung: Es existiert ein minimal aufspannender Baum von $G$ der die Kante $e$ beinhaltet.
/ Beweis: Sei $T$ ein MST von $G$

  Wenn $T$ $e$ nicht beinhaltet: nehmen wir an, es existiert eine Schleife $C$
  durch $e$ mit $T$ und sei $f$ eine Kante von $C$ zwischen den Partitionen.

  Durch die Schlaufen-Eigenschaft:
  $"weight"(f) <= "weight"(e)$.

  Hier aber: $"weight"(f) > "weight"(e)$.

  Wir erhalten einen besseren MST,
  wenn wir $f$ mit $e$ ersetzen.

#todo[W14B S4 diagram]

== Kruskal's Algorithmus

Eine Priority Queue speichert die Kanten ausserhalb der Wolke.
/ Key: Gewicht
/ Element: Kante

Zum Schluss des Algorithmus haben wir eine Wolke welche den MST umfasst und
einen Baum $T$ welcher unser MST ist.

#todo[W14B S5 code]

=== Datenstruktur

Der Algorithmus behält einen Wald von Bäumen.

Eine Kante ist akzeptiert, wenn sie verschiedene Bäume verbindet.

Wir brauchen eine Datenstruktur welche eine Partition verwaltet.
Z.B. eine Sammlung von disjunkten Sets mit folgenden Operationen:
- $"find"(u)$: Gibt den Set $U$ zurück enthaltend $u$
- $"union"(u, v)$: ersetzt die Sets, welche $u$ und $v$ speichern mit deren Vereinigung

#todo[W14B S6 diagram]

=== Repräsentation einer Partition

Jedes Set ist in einer Sequenz gespeichert.

Jedes Element hat eine Referenz zurück auf das Set.
- Operation $"find"(u)$ benötigt $O(1)$ Zeit und gibt das Set zurück, in
  dem $u$ ist
- In der Operation $"union"(u, v)$ verschieben wir die Elemente
  des kleineren Sets in die Sequenz des grösseren Sets und
  aktualisieren deren Referenzen
- Die Zeit für die Operation $"union"(u, v)$ ist $min(n_u, n_v)$, wobei
  $n_u$ und $n_v$ die Grössen der Sets sind, die $u$ und $v$ beinhalten

Wenn ein Element verarbeitet wird, wird es in einen
Set mit mindestens doppelter Grösse verschoben.
Jedes Element wird also höchstens $log n$ mal
verarbeitet.

#todo[W14B S7 diagram]

=== Partition-Basierte Implementation

Eine partition-basierte Version von Kruskal's Algorithmus führt
Wolken-Vereinigungen mit $"union"$'s und Tests mit $"find"$'s aus.

#todo[W14B S8 code]

#todo[W14B S9..22]

== Prim-Jarnik's Algorithmus

Gleich wie Dijkstra's Algorithmus (für einen verbundenen Graphen).

Wir nehmen einen beliebigen Vertex $s$ und generieren den MST als
eine Wolke von Vertizes von $s$.

Wir speichern zu jedem Vertex ein Label $d(v) =$ die kleinste
Gewichtung einer Kante, welche $v$ mit einem Vertex der Wolke
verbindet.

Bei jedem Schritt:
- Fügen wir der Wolke den Vertex $u$ von ausserhalb der Wolke mit dem kleinsten Distanz-Label hinzu
- Wir aktualisieren die Labels der Nachbar-Vertizes von $u$

#todo[W14B S23 diagram]

=== Algorithmus

Eine Adaptierbare Priority Queue speichert die Vertizes ausserhalb der Wolke:
/ Key: Distanz
/ Element: Vertex

Locator-basierte Methoden:
- ```java insert(k, e)``` gibt einen Locator zurück
- ```java replaceKey(l, k)``` ändert den Schlüssel eines Eintrags

Wir speichern drei Eigenschaften zu jedem Vertex:
- Distanz $d(v)$
- Elternkante MST
- Locator der Priority Queue

Ein Hash-Set bildet die Wolke ab.

#todo[W14B S24 code]

#todo[W14B S25..26]

=== Analyse

Graph Operationen:
- Methode ```java incidentEdges``` wird für jeden Vertex einmal aufgerufen

Label Operationen:
- Wir setzen/lesen das Distanz-, Parent- und Locator-Label eines Vertex $z$
  insgesamt $O(deg(z))$ mal
- Setzen/Lesen eines Labels benötigt $O(1)$ Zeit

Priority Queue Operationen:
- Jeder Vertex wird einmal in die Priority Queue eingefügt und einmal
  gelöscht, wobei jedes Einfügen oder Löschen $O(log n)$ Zeit benötigt
- Der Schlüssel eines Vertex $w$ in der Priority Queue wird maximal
  $deg(w)$ mal geändert, wobei jede Änderung $O(log n)$ Zeit benötigt

Prim-Jarnik's Algorithmus läuft in $O((n + m) log n)$ Zeit,
vorausgesetzt dass der Graph ist mit einer Adjazenz-Listen Struktur
implementiert ist.
Wir erinnern uns, dass $sum_v deg(v) = 2 m$

== Boruvka's Algorithmus

Wie Kruskal's Algorithmus, bildet Boruvka's Algorithmus viele
"Wolken" aufs Mal.

Jede Iteration der while-Schlaufe halbiert die Anzahl der
verbundenen Komponenten in $T$.

Die Laufzeit ist $O(m log n)$.

#todo[W14B S28 code]

#todo[W14B S29..]

#pagebreak()

= Anhang

#show raw: set text(.6em)
#show raw.where(block: true): set block(breakable: true)

== BinarySearchTree

```java
public class BinarySearchTree<K extends Comparable<? super K>, V> {
  protected Node root;
  public static class Entry<K, V> {
    private K key; private V value;
    public Entry(K key, V value) { this.key = key; this.value = value; }
    protected K setKey(K key) { K oldKey = this.key; this.key = key; return oldKey; }
    public K getKey() { return key; }
    public V setValue(V value) { V oldValue = this.value; this.value = value; return oldValue; }
    public V getValue() { return value; }
  }
  public class Node {
    private Entry<K, V> entry; private Node leftChild; private Node rightChild;
    public Node(Entry<K, V> entry) { this.entry = entry; }
    public Node(Entry<K, V> entry, Node leftChild, Node rightChild) {
      this.entry = entry;
      this.leftChild = leftChild;
      this.rightChild = rightChild;
    }
    public Entry<K, V> getEntry() { return entry; }
    public Entry<K, V> setEntry(Entry<K, V> entry) { Entry<K, V> oldEntry = entry; this.entry = entry; return oldEntry; }
    public Node getLeftChild() { return leftChild; }
    public void setLeftChild(Node leftChild) { this.leftChild = leftChild; }
    public Node getRightChild() { return rightChild; }
    public void setRightChild(Node rightChild) { this.rightChild = rightChild; }
  }
  public Entry<K, V> insert(K key, V value) {
    Entry<K, V> newEntry = new Entry<>(key, value);
    root = insert(root, newEntry);
    return newEntry;
  }
  protected Node insert(Node node, Entry<K, V> entry) {
    if (node == null) return newNode(entry);
    else if (entry.getKey().compareTo(node.getEntry().getKey()) <= 0) node.setLeftChild(insert(node.getLeftChild(), entry));
    else node.setRightChild(insert(node.getRightChild(), entry));
    return node;
  }
  protected Node newNode(Entry<K, V> entry) { return new Node(entry); }
  public void clear() { root = null; }
  public Entry<K, V> find(K key) { Node result = find(root, key); return result == null ? null : result.getEntry(); }
  protected Node find(Node node, K key) {
    if (node == null) return null;
    if (key.compareTo(node.getEntry().getKey()) < 0) return find(node.getLeftChild(), key);
    if (key.compareTo(node.getEntry().getKey()) > 0) return find(node.getRightChild(), key);
    return node;
  }
  public Collection<Entry<K, V>> findAll(K key) {
    Collection<Entry<K, V>> entries = new LinkedList<>();
    findAll(root, key, entries);
    return entries;
  }
  protected void findAll(Node node, K key, Collection<Entry<K, V>> entries) {
    if (node == null) return;
    if (key.compareTo(node.getEntry().getKey()) == 0) entries.add(node.getEntry());
    if (key.compareTo(node.getEntry().getKey()) <= 0) findAll(node.getLeftChild(), key, entries);
    if (key.compareTo(node.getEntry().getKey()) >= 0) findAll(node.getRightChild(), key, entries);
  }
  public Collection<Entry<K, V>> inorder() {
    Collection<Node> inorderNodeList = new LinkedList<>();
    inorder(root, inorderNodeList);
    Collection<Entry<K, V>> inorderEntryList = inorderNodeList.stream()
        .map(node -> node.getEntry()).collect(Collectors.toList());
    return inorderEntryList;
  }
  protected void inorder(Node node, Collection<Node> inorderList) {
    if (node == null) return;
    inorder(node.getLeftChild(), inorderList);
    inorderList.add(node);
    inorder(node.getRightChild(), inorderList);
  }
  public void printInorder() {
    inorder().stream().forEach(e -> { System.out.print(e + " "); });
    System.out.println();
  }
  public Entry<K, V> remove(Entry<K, V> entry) {
    if (entry == null) return null;
    RemoveResult result = remove(root, entry);
    root = result.getNode();
    return result.getEntry();
  }
  protected class RemoveResult {
    private Node node;
    private Entry<K, V> entry;
    public RemoveResult(Node node, Entry<K, V> entry) { this.node = node; this.entry = entry; }
    RemoveResult set(Node node) { this.node = node; return this; }
    public Node getNode() { return node; }
    public Entry<K, V> getEntry() { return entry; }
  }
  protected RemoveResult remove(final Node node, final Entry<K, V> entry) {
    RemoveResult result = null;
    if (node == null) return new RemoveResult(null, null);
    if (entry.getKey().compareTo(node.getEntry().getKey()) < 0) {
      result = remove(node.getLeftChild(), entry);
      node.setLeftChild(result.getNode());
      return result.set(node);
    } else if (entry.getKey().compareTo(node.getEntry().getKey()) > 0) {
      result = remove(node.getRightChild(), entry);
      node.setRightChild(result.getNode());
      return result.set(node);
    } else {
      if (node.getEntry() != entry) {
        result = remove(node.getLeftChild(), entry);
        node.setLeftChild(result.getNode());
        if (result.getEntry() == null) {
          result = remove(node.getRightChild(), entry);
          node.setRightChild(result.getNode());
        }
        return result.set(node);
      }
      if (node.getLeftChild() == null) return new RemoveResult(node.getRightChild(), node.getEntry());
      if (node.getRightChild() == null) return new RemoveResult(node.getLeftChild(), node.getEntry());
      Entry<K, V> entryRemoved = node.getEntry();
      Node q = getParentInorderNext(node);
      if (q == node) {
        node.setEntry(node.getRightChild().getEntry());
        q.setRightChild(q.getRightChild().getRightChild());
      } else {
        node.setEntry(q.getLeftChild().getEntry());
        q.setLeftChild(q.getLeftChild().getRightChild());
      }
      return new RemoveResult(node, entryRemoved);
    }
  }
  protected Node getParentInorderNext(Node p) {
    if (p.getRightChild().getLeftChild() != null) {
      p = p.getRightChild();
      while (p.getLeftChild().getLeftChild() != null) p = p.getLeftChild();
    }
    return p;
  }
  public int getHeight() { return getHeight(root); }
  protected int getHeight(Node p) {
    if (p == null) return -1;
    int rHeight = getHeight(p.getRightChild());
    int lHeight = getHeight(p.getLeftChild());
    return (lHeight < rHeight ? rHeight : lHeight) + 1;
  }
  public int size() { return size(root); }
  protected int size(Node n) {
    if (n == null) return 0;
    return size(n.getLeftChild()) + size(n.getRightChild()) + 1;
  }
  public boolean isEmpty() { return size() == 0; }
}
```

== AVLTree

```java
class AVLTreeImpl<K extends Comparable<? super K>, V> extends BinarySearchTree<K, V> {
  protected AVLNode actionNode;
  protected class AVLNode extends BinarySearchTree<K, V>.Node {
    private int height; private Node parent;
    AVLNode(Entry<K, V> entry) { super(entry); }
    protected AVLNode setParent(AVLNode parent) { AVLNode old = avlNode(this.parent); this.parent = parent; return old; }
    protected AVLNode getParent() { return avlNode(parent); }
    protected int setHeight(int height) { int old = this.height; this.height = height; return old; }
    protected int getHeight() { return height; }
    @Override
    public void setLeftChild(BinarySearchTree<K, V>.Node leftChild) {
      super.setLeftChild(leftChild);
      if (leftChild != null) ((AVLNode)leftChild).setParent(this);
    }
    @Override
    public AVLNode getLeftChild() { return avlNode(super.getLeftChild()); }
    @Override
    public void setRightChild(BinarySearchTree<K, V>.Node rightChild) {
      super.setRightChild(rightChild);
      if (rightChild != null) ((AVLNode)rightChild).setParent(this);
    }
    @Override
    public AVLNode getRightChild() { return avlNode(super.getRightChild()); }
  }
  protected AVLNode getRoot() { return avlNode(root); }
  public V put(K key, V value) {
    super.insert(key, value);
    rebalance(actionNode);
    actionNode = null;
    return null;
  }
  public V get(K key) { Entry<K, V> entry = super.find(key); return entry == null ? null : entry.getValue(); }
  @Override
  protected Node insert(Node node, Entry<K, V> entry) {
    if (node != null) {
      if (node.getEntry().getKey().compareTo(entry.getKey()) == 0) {
        node.getEntry().setValue(entry.getValue());
        return node;
      }
      actionNode = avlNode(node);
    }
    AVLNode result = avlNode(super.insert(node, entry));
    if (node == null) result.setParent(actionNode);
    return result;
  }
  @Override
  public int getHeight() { return height(avlNode(root)); }
  protected int height(AVLNode node) { return (node != null) ? node.getHeight() : -1; }
  protected AVLNode restructure(AVLNode xPos) {
    AVLNode yPos = xPos.getParent();
    AVLNode zPos = yPos.getParent();
    AVLNode newSubTreeRoot = null;
    if (yPos == zPos.getLeftChild()) {
      if (xPos == yPos.getLeftChild()) newSubTreeRoot = rotateWithLeftChild(zPos);
      else newSubTreeRoot = doubleRotateWithLeftChild(zPos);
    } else {
      if (xPos == yPos.getRightChild()) newSubTreeRoot = rotateWithRightChild(zPos);
      else newSubTreeRoot = doubleRotateWithRightChild(zPos);
    }
    return newSubTreeRoot;
  }
  protected AVLNode tallerChild(AVLNode node) {
    AVLNode result;
    if (height(node.getLeftChild()) >= height(node.getRightChild())) result = node.getLeftChild();
    else result = node.getRightChild();
    return result;
  }
  protected AVLNode rotateWithLeftChild(AVLNode k2) {
    AVLNode parentSubtree = k2.getParent();
    AVLNode k1 = k2.getLeftChild();
    k2.setLeftChild(k1.getRightChild());
    k1.setRightChild(k2);
    adjustSubtreeParent(k2,  k1, parentSubtree);
    return k1;
  }
  protected AVLNode doubleRotateWithLeftChild(AVLNode k3) {
    rotateWithRightChild(k3.getLeftChild());
    return rotateWithLeftChild(k3);
  }
  protected AVLNode rotateWithRightChild(AVLNode k1) {
    AVLNode parentSubtree = k1.getParent();
    AVLNode k2 = k1.getRightChild();
    k1.setRightChild(k2.getLeftChild());
    k2.setLeftChild(k1);
    adjustSubtreeParent(k1, k2, parentSubtree);
    return k2;
  }
  protected AVLNode doubleRotateWithRightChild(AVLNode k3) {
    rotateWithLeftChild(k3.getRightChild());
    return rotateWithRightChild(k3);
  }
  protected void adjustSubtreeParent(AVLNode oldSubtreeRoot, AVLNode newSubtreeRoot, AVLNode parentSubtree) {
    if (parentSubtree != null) {
      if (parentSubtree.getLeftChild() == oldSubtreeRoot) parentSubtree.setLeftChild(newSubtreeRoot);
      else parentSubtree.setRightChild(newSubtreeRoot);
    } else {
      root = newSubtreeRoot;
      newSubtreeRoot.setParent(null);
    }
  }
  protected boolean isBalanced(AVLNode node) {
    int bf = height(node.getLeftChild()) - height(node.getRightChild());
    return (-1 <= bf) && (bf <= 1);
  }
  protected void rebalance(AVLNode node) {
    while (node != null) {
      setHeight(node);
      if (!isBalanced(node)) {
        AVLNode xPos = tallerChild(tallerChild(node));
        node = restructure(xPos);
        setHeight(node.getLeftChild());
        setHeight(node.getRightChild());
        setHeight(node);
      }
      node = node.getParent();
    }
  }
  protected void setHeight(AVLNode node) {
    if (node == null) return;
    int heightLeftChild = height(node.getLeftChild());
    int heightRightChild = height(node.getRightChild());
    node.setHeight(1 + Math.max(heightLeftChild, heightRightChild));
  }
  @Override
  protected Node newNode(Entry<K, V> entry) { return new AVLNode(entry); }
  public V remove(K key) {
    Entry<K, V> entry = find(key);
    if (entry == null) return null;
    super.remove(entry);
    if (actionNode != null) {
      assureParentForChilds(actionNode);
      rebalance(actionNode);
      actionNode = null;
    }
    return entry.getValue();
  }
  @Override
  protected RemoveResult remove(Node node, Entry<K, V> entry) {
    if (node.getEntry() == entry) actionNode = avlNode(node).getParent();
    return super.remove(node, entry);
  }
  @Override
  protected Node getParentInorderNext(Node p) {
    actionNode = avlNode(super.getParentInorderNext(p));
    return actionNode;
  }
  protected void assureParentForChilds(AVLNode parent) {
    AVLNode[] childs = (AVLNode[])Array.newInstance(parent.getClass(), 2);
    childs[0] = parent.getLeftChild();
    childs[1] = parent.getRightChild();
    for (AVLNode child : childs) if (child != null) child.setParent(parent);
  }
  @Override
  protected void inorder(Node node, Collection<Node> inorderList) { super.inorder(node, inorderList); }
  protected AVLNode avlNode(Node node) { return (AVLNode)node; }
}
```

== BubbleSort

```java
public class BubbleSort {
  public static <T extends Comparable<? super T>> void bubbleSort1(T[] sequence) {
    boolean bubbled; T temp;
    do {
      bubbled = false;
      for (int i = 1; i < sequence.length; i++) {
        if (sequence[i].compareTo(sequence[i - 1]) >= 0) continue;
        temp = sequence[i]; sequence[i] = sequence[i - 1]; sequence[i - 1] = temp;
        bubbled = true;
      }
    } while (bubbled);
  }
  public static <T extends Comparable<? super T>> void bubbleSort2(T[] sequence) {
    boolean bubbled; T temp; int unsortedSize = sequence.length;
    do {
      bubbled = false;
      for (int i = 1; i < unsortedSize; i++) {
        if (sequence[i].compareTo(sequence[i - 1]) >= 0) continue;
        temp = sequence[i]; sequence[i] = sequence[i - 1]; sequence[i - 1] = temp;
        bubbled = true;
      }
      unsortedSize--;
    } while (bubbled);
  }
}
```

== MergeSort

```java
public class MergeSort {
  public static <T extends Comparable<? super T>> T[] mergeSort(T[] s) {
    int n = s.length;
    if (n > 1) {
      Partitions<T> s12 = partition(s, n/2);
      T[] s1 = mergeSort(s12.s1);
      T[] s2 = mergeSort(s12.s2);
      s = merge(s1, s2);
    }
    return s;
  }
  record Partitions<T>(T[] s1, T[] s2) {}
  static <T> Partitions<T> partition(T[] s, int length) {
    T[] s1 = newInstance(s, length);
    T[] s2 = newInstance(s, length);
    System.arraycopy(s, 0, s1, 0, length);
    System.arraycopy(s, length, s2, 0, length);
    return new Partitions<T>(s1, s2);
  }
  static <T extends Comparable<? super T>> T[] merge(T[] a, T[] b) {
    T[] s = newInstance(a, a.length * 2); int ai = 0; int bi = 0; int si = 0;
    while (!(ai == a.length) && !(bi == b.length)) {
      if (a[ai].compareTo(b[bi]) < 0) s[si++] = a[ai++];
      else s[si++] = b[bi++];
    }
    while (!(ai == a.length)) s[si++] = a[ai++];
    while (!(bi == b.length)) s[si++] = b[bi++];
    return s;
  }
  static <T> T[] newInstance(T[] array, int length) { return (T[]) Array.newInstance(array[0].getClass(), length); }
}
```

== QuickSort

```java
public class QuickSort {
  public <T> void inPlaceQuickSort(T[] sequence, Comparator<T> comp, int a, int b) {
    T temp;
    if (a >= b) return;
    T pivot = sequence[b];
    int l = a;
    int r = b - 1;
    while (l <= r) {
      while (l <= r && comp.compare(sequence[l], pivot) <= 0) l++;
      while (r >= l && comp.compare(sequence[r], pivot) >= 0) r--;
      if (l >= r) continue;
      temp = sequence[l]; sequence[l] = sequence[r]; sequence[r] = temp;
    }
    temp = sequence[l]; sequence[l] = sequence[b]; sequence[b] = temp;
    while ((l > a) && (comp.compare(sequence[l], sequence[l-1]) == 0)) l--;
    while ((r < b) && (r > a) && (comp.compare(sequence[r], sequence[r+1]) == 0)) r++;
    inPlaceQuickSort(sequence, comp, a, l - 1);
    inPlaceQuickSort(sequence, comp, r + 1, b);
  }
}
```

== RadixSort

```java
public class RadixSort {
  private final LinkedList<String>[] buckets;
  RadixSort() {
    buckets = (LinkedList<String>[]) new LinkedList<?>[1 + ('z' - 'a' + 1)];
    IntStream.range(0, buckets.length).parallel().forEach(i -> buckets[i] = new LinkedList<>());
  }
  public void radixSort(String[] data) {
    int maxLength = -1;
    OptionalInt max = Arrays.stream(data).mapToInt(str -> str.length()).max();
    if (max.isPresent()) maxLength = max.getAsInt();
    else return;
    for (int i = maxLength - 1; i >= 0; i--) bucketSort(data, i);
  }
  protected void bucketSort(String[] data, int index) {
    Arrays.stream(data).forEachOrdered(str -> {
      if (str.length() <= index) buckets[0].addLast(str);
      else buckets[str.charAt(index) - 'a' + 1].addLast(str);
    });
    String[] phase2Array = Arrays.asList(buckets).stream().flatMap(List::stream).toArray(String[]::new);
    System.arraycopy(phase2Array, 0, data, 0, phase2Array.length);
    Arrays.stream(buckets).parallel().forEach(list -> list.clear());
  }
}
```

== Bayer Moore

```java
public class BoyerMoore {
  static final int LENGTH_ASCII = 128;
  private static int totCount = 0;
  private static int task = 0;
  public static int bmMatch(String t, int startIndex, int[] last, String p) {
    int count = 0; int n = t.length(); int m = p.length(); int i = startIndex + m - 1; int j = m - 1;
    if (i > n - 1) return -1;
    do {
      count++;
      if (t.charAt(i) == p.charAt(j)) {
        if (j == 0) { totCount += count; return i; } else { i--; j--; }
      } else {
        i = i + m - Math.min(j, 1 + last[t.charAt(i)]);
        j = m - 1;
      }
    } while (i < n);
    totCount += count;
    return -1;
  }
  static int[] buildLastFunction(String p) {
    int[] last = new int[LENGTH_ASCII];
    for (int i = 0; i < last.length; i++) last[i] = -1;
    for (int i = 0; i < p.length(); i++) last[p.charAt(i)] = i;
    return last;
  }
}
```

== Knuth Morris Pratt

```java
public class KnuthMorrisPratt {
  private static int totCount = 0;
  private static int task = 0;
  public static int kmpMatch(String t, int startIndex, int[] fail, String p) {
    int count = 0; int n = t.length(); int m = p.length(); int i = startIndex; int j = 0;
    while (i < n) {
      count++;
      if (t.charAt(i) == p.charAt(j)) {
        if (j == m - 1) { totCount += count; return i - m + 1; } else { i++; j++; }
      } else {
        if (j > 0) j = fail[j - 1];
        else i++;
      }
    }
    totCount += count;
    return -1;
  }
  static int[] buildFailureFunction(String p) {
    int[] fail = new int[p.length()]; fail[0] = 0; int i = 1; int j = 0;
    while (i < p.length()) {
      if (p.charAt(i) == p.charAt(j)) {
        fail[i] = j + 1; i++; j++;
      } else if (j > 0) {
        j = fail[j - 1];
      } else {
        fail[i] = 0; i++;
      }
    }
    return fail;
  }
}
```

== Trie Multimap

```java
public interface Multimap<K, V> {
  void insert(K key, V value);
  V find(K key);
  Iterator<V> findAll(K key);
  void remove(K key);
  int size();
}
class TrieNode<V> {
  private String keySubstr; private LinkedList<V> values; private LinkedList<TrieNode<V>> childs;
  public TrieNode() { this.keySubstr = ""; this.values = new LinkedList<>(); this.childs = new LinkedList<>(); }
  public String getKeySubstr() { return keySubstr; }
  public void setKeySubstr(String keySubstr) { this.keySubstr = keySubstr; }
  public List<TrieNode<V>> getChilds() { return childs; }
  public List<V> getValues() { return values; }
}
public class TrieMultimap<V> implements Multimap<String, V> {
  private TrieNode<V> root; private int size;
  private enum Modification { INSERT, REMOVE }
  public TrieMultimap() { this.root = new TrieNode<>(); }
  @Override
  public void insert(String key, V value) {
    TrieNode<V> result = find(root, key);
    if (result != null) result.getValues().add(value);
    else modify(Modification.INSERT, root, key, 0, value);
    size++;
  }
  @Override
  public V find(String key) {
    TrieNode<V> result = find(root, key);
    return (result != null) ? result.getValues().get(0) : null;
  }
  @Override
  public Iterator<V> findAll(String key) {
    TrieNode<V> result = find(root, key);
    return result != null ? return result.getValues().iterator() : return new LinkedList<V>().iterator();
  }
  private TrieNode<V> find(TrieNode<V> node, String keySuffix) {
    if (keySuffix.length() == 0) return node;
    for (TrieNode<V> child : node.getChilds())
      if (keySuffix.startsWith(child.getKeySubstr())) {
        keySuffix = keySuffix.substring(child.getKeySubstr().length());
        return find(child, keySuffix);
      }
    return null;
  }
  private boolean modify(Modification operation, TrieNode<V> node, String key, int keyIndex, V value) {
    if (key.length() == keyIndex) {
      if (operation == Modification.INSERT) {
        node.getValues().add(value);
      } else {
        size -= node.getValues().size();
        node.getValues().clear();
      }
      return true;
    }
    for (TrieNode<V> child : node.getChilds()) {
      if (child.getKeySubstr().charAt(0) == key.charAt(keyIndex)) {
        child = decompress(node, child);
        boolean result = modify(operation, child, key, ++keyIndex, value);
        compress(node, child);
        return result;
      }
    }
    if (operation == Modification.INSERT) {
      TrieNode<V> newNode = new TrieNode<>();
      newNode.setKeySubstr(key.substring(keyIndex, keyIndex + 1));
      node.getChilds().add(newNode);
      modify(Modification.INSERT, newNode, key, ++keyIndex, value);
      compress(node, newNode);
    }
    return false;
  }
  private TrieNode<V> decompress(TrieNode<V> node, TrieNode<V> child) {
    if (child.getKeySubstr().length() == 1) return child;
    TrieNode<V> newChild = new TrieNode<>();
    newChild.setKeySubstr(child.getKeySubstr().substring(0, 1));
    child.setKeySubstr(child.getKeySubstr().substring(1));
    newChild.getChilds().add(child);
    node.getChilds().add(newChild);
    node.getChilds().remove(child);
    return newChild;
  }
  private void compress(TrieNode<V> node, TrieNode<V> child) {
    if (child.getValues().isEmpty() && (child.getChilds().size() == 1)) {
      TrieNode<V> childOfChild = child.getChilds().get(0);
      child.setKeySubstr(child.getKeySubstr().concat(childOfChild.getKeySubstr()));
      child.getValues().addAll(childOfChild.getValues());
      child.getChilds().addAll(childOfChild.getChilds());
      child.getChilds().remove(childOfChild);
      return;
    }
    if (child.getChilds().isEmpty() && (child.getValues().isEmpty())) {
      node.getChilds().remove(child);
      return;
    }
  }
  @Override
  public void remove(String key) {
    TrieNode<V> result = find(root, key);
    if (result != null) modify(Modification.REMOVE, root, key, 0, null);
  }
  @Override
  public int size() {
    assert size(root) == size : "size()=" + size(root) + "  size="+size;
    return size;
  }
  private int size(TrieNode<V> element) {
    int countedSize = 0;
    for (TrieNode<V> child : element.getChilds()) countedSize += size(child);
    countedSize += element.getValues().size();
    return countedSize;
  }
  public void print() { print(0, root); }
  private void print(int depth, TrieNode<V> node) {
    for (int i = 0; i < depth; i++) System.out.print("\t");
    System.out.print(node.getKeySubstr() + ": ");
    String values = node.getValues().stream().map(o -> o.toString()).collect(Collectors.joining(", "));
    System.out.println(values);
    node.getChilds().forEach(trieNode -> print(depth + 1, trieNode));
  }
}
```

== LCS

```java
public class LCS {
  private int tableL[][]; private String xStr; private String yStr;
  public int[][] calculateTable(final String xStr, final String yStr) {
    this.xStr = xStr; this.yStr = yStr; int n = xStr.length(); int m = yStr.length(); tableL = new int[n + 1][m + 1];
    for (int i = 1; i <= n; i++)
      for (int j = 1; j <= m; j++)
        if (xStr.charAt(i - 1) == yStr.charAt(j - 1)) tableL[i][j] = tableL[i - 1][j - 1] + 1;
        else tableL[i][j] = Math.max(tableL[i - 1][j], tableL[i][j - 1]);
    return tableL;
  }
  public void printTable() {
    final int CELL_LEN = 4; final int X_LEN = tableL.length; final int Y_LEN = tableL[0].length;
    System.out.println("LCS-Table:");
    for (int y = 0; y < 2 * CELL_LEN; y++) System.out.print(' ');
    for (int y = 0; y < Y_LEN - 1; y++) System.out.format("%4s", yStr.charAt(y));
    System.out.println("");
    for (int x = 0; x < X_LEN; x++) {
      if (x == 0) {
        for (int y = 0; y < CELL_LEN; y++) System.out.print(' ');
      } else {
        System.out.format("%4s", xStr.charAt(x - 1));
      }
      for (int y = 0; y < Y_LEN; y++) System.out.format("%4d", tableL[x][y]);
      System.out.println("");
    }
  }
  enum Direction { XY, X, Y, END }
  class CurrentPosition {
    int x; int y; Direction currentDirection;
    CurrentPosition(int x, int y) { this.x = x; this.y = y; currentDirection = Direction.XY; }
    void nextDirection() {
      for (Direction dir : Direction.values())
        if (dir.ordinal() == currentDirection.ordinal() + 1) {
          currentDirection = dir;
          break;
        }
    }
    Direction lastDirection() {
      for (Direction dir : Direction.values()) if (dir.ordinal() == currentDirection.ordinal() - 1) return dir;
      return null;
    }
    int nextX() { return x - (currentDirection == Direction.Y ? 0 : 1); }
    int nextY() { return y - (currentDirection == Direction.X ? 0 : 1); }
  }
  public List<String> findAll() {
    Stack<Character> charStack = new Stack<>(); Set<String> lcsSet = new TreeSet<>();
    findAllIteration(xStr.length(), yStr.length(), charStack, lcsSet);
    List<String> result = lcsSet.stream().collect(Collectors.toList());
    return result;
  }
  void findAllRecursion(int x, int y, Stack<Character> charStack, Set<String> lcsSet) {
    if ((x == 0) || (y == 0)) {
      lcsSet.add(charStack.stream().collect(StringBuilder::new,
          StringBuilder::append, StringBuilder::append).reverse().toString());
      return;
    }
    if (xStr.charAt(x - 1) == yStr.charAt(y - 1)) {
      charStack.push(xStr.charAt(x - 1));
      findAllRecursion(x - 1, y - 1, charStack, lcsSet);
      charStack.pop();
    }
    if (tableL[x][y] == tableL[x - 1][y]) findAllRecursion(x - 1, y, charStack, lcsSet);
    if (tableL[x][y] == tableL[x][y - 1]) findAllRecursion(x, y - 1, charStack, lcsSet);
  }
  void findAllIteration(int x, int y, Stack<Character> charStack, Set<String> lcsSet) {
    Stack<CurrentPosition> runtimeStack = new Stack<>();
    runtimeStack.push(new CurrentPosition(x, y));
    while (!runtimeStack.isEmpty()) {
      CurrentPosition pos = runtimeStack.peek();
      if ((pos.x == 0) || (pos.y == 0)) {
        lcsSet.add(charStack.stream().collect(StringBuilder::new,
            StringBuilder::append, StringBuilder::append).reverse().toString());
        runtimeStack.pop();
        continue;
      }
      if ((pos.lastDirection() == Direction.XY) && (xStr.charAt(pos.x - 1) == yStr.charAt(pos.y - 1))) charStack.pop();
      switch (pos.currentDirection) {
        case XY:
          if (xStr.charAt(pos.x - 1) == yStr.charAt(pos.y - 1)) {
            charStack.push(xStr.charAt(pos.x - 1));
            runtimeStack.push(new CurrentPosition(pos.x - 1, pos.y - 1));
          }
          break;
        case X:
          if (tableL[pos.x][pos.y] == tableL[pos.x - 1][pos.y]) runtimeStack.push(new CurrentPosition(pos.x - 1, pos.y));
          break;
        case Y:
          if (tableL[pos.x][pos.y] == tableL[pos.x][pos.y - 1]) runtimeStack.push(new CurrentPosition(pos.x, pos.y - 1));
          break;
        case END:
          runtimeStack.pop();
          break;
        default:
          throw new AssertionError("Unexpected Direction: " + pos.currentDirection);
      }
      pos.nextDirection();
    }
  }
}
```

== Graph

```java
interface Item<T extends Comparable<T>> { T getElement(); }
interface Vertex<V extends Comparable<V>> extends Item<V> { }
interface Edge<E extends Comparable<E>> extends Item<E> { }
interface Graph<V extends Comparable<V>, E extends Comparable<E>> {
  int numVertices();
  int numEdges();
  Iterable<Vertex<V>> vertices();
  Iterable<Edge<E>> edges();
  V replace(Vertex<V> v, V element) throws IllegalArgumentException;
  E replace(Edge<E> e, E element) throws IllegalArgumentException;
  Iterable<Edge<E>> incidentEdges(Vertex<V> v) throws IllegalArgumentException;
  Vertex<V>[] endVertices(Edge<E> e) throws IllegalArgumentException;
  Vertex<V> opposite(Vertex<V> v, Edge<E> e) throws IllegalArgumentException;
  boolean areAdjacent(Vertex<V> v, Vertex<V> w) throws IllegalArgumentException;
  Vertex<V> insertVertex(V element);
  Edge<E> insertEdge(Vertex<V> v, Vertex<V> w, E element) throws IllegalArgumentException;
  V removeVertex(Vertex<V> v) throws IllegalArgumentException;
  E removeEdge(Edge<E> e) throws IllegalArgumentException;
}
```

== Adjacency List Graph

```java
abstract class BackRefNodeItem<T extends Comparable<T>> implements Item<T> {
  private T element;
  private Node<?> backReference;
  protected void setBackReference(Node<?> node) { backReference = node; }
  protected Node<?> getBackReference() { return backReference; }
  protected T setElement(T element) { T old = this.element; this.element = element; return old; }
  @Override
  public T getElement() { return element; }
  @Override
  public String toString() { return element.toString(); }
}
class Node<T extends BackRefNodeItem<?>> {
  private T item; private Node<T> prev, next;
  protected Node(T item, Node<T> prev, Node<T> next) { this.item = item; this.prev = prev; this.next = next; }
  protected void setItem(T item) { this.item = item; }
  protected T getItem() { return item; }
  protected void setNext(Node<T> next) { this.next = next; }
  protected Node<T> getNext() { return next; }
  protected void setPrev(Node<T> prev) { this.prev = prev; }
  protected Node<T> getPrev() { return prev; }
}
public class BackRefList<T extends BackRefNodeItem<?>> {
  private Node<T> head; private Node<T> tail; private int size;
  protected BackRefList() { head = new Node<>(null, null, null); tail = new Node<>(null, head, null); head.setNext(tail); }
  protected Node<T> getHead() { return head; }
  protected Node<T> getTail() { return tail; }
  protected int size() { return size; }
  protected Node<T> insert(T item) {
    Node<T> cursor = head.getNext();
    while ((cursor != tail) && (((Comparable) item.getElement()).compareTo(cursor.getItem().getElement())) > 0)
      cursor = cursor.getNext();
    return insertBefore(cursor, item);
  }
  protected Node<T> insertBefore(Node<T> node, T item) {
    Node<T> prev = node.getPrev(); Node<T> newNode = new Node<>(item, prev, node);
    node.setPrev(newNode); prev.setNext(newNode);
    size++;
    return newNode;
  }
  protected T remove(Node<T> incNode) {
    incNode.getPrev().setNext(incNode.getNext());
    incNode.getNext().setPrev(incNode.getPrev());
    incNode.setNext(null);
    incNode.setPrev(null);
    size--;
    return incNode.getItem();
  }
  protected List<T> getItems() {
    List<T> list = new LinkedList<>();
    Node<T> cursor = head.getNext();
    while (cursor != tail) {
      list.add(cursor.getItem());
      cursor = cursor.getNext();
    }
    return list;
  }
  protected void printDiagnostic(String prefix, Map<Integer, String> objIdMap) {
    head.printDiagnostic(prefix, objIdMap);
    Node<T> cursor = head.getNext();
    while (cursor != tail) {
      cursor.printDiagnostic(prefix, objIdMap);
      cursor = cursor.getNext();
    }
    tail.printDiagnostic(prefix, objIdMap);
  }
}
public class AdjacencyListGraph<V extends Comparable<V>, E extends Comparable<E>> implements Graph<V, E> {
  private BackRefList<VertexImpl<V>> vertices; private BackRefList<EdgeImpl<E>> edges;
  AdjacencyListGraph() { vertices = new BackRefList<>(); edges = new BackRefList<>(); }
  @Override
  public int numVertices() { return vertices.size(); }
  @Override
  public int numEdges() { return edges.size(); }
  @Override
  public Iterable<Vertex<V>> vertices() { return (List) vertices.getItems(); }
  @Override
  public Iterable<Edge<E>> edges() { return (List) edges.getItems(); }
  @Override
  public V replace(Vertex<V> v, V element) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v);
    return vi.setElement(element);
  }
  @Override
  public E replace(Edge<E> e, E element) throws IllegalArgumentException {
    EdgeImpl<E> ei = validate(e);
    return ei.setElement(element);
  }
  @Override
  public Iterable<Edge<E>> incidentEdges(Vertex<V> v) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v);
    return (List) vi.getIncidentEdges();
  }
  @Override
  public Vertex<V>[] endVertices(Edge<E> e) throws IllegalArgumentException {
    EdgeImpl<E> ei = validate(e);
    return ei.getEndpoints();
  }
  @Override
  public Vertex<V> opposite(Vertex<V> v, Edge<E> e) throws IllegalArgumentException {
    validate(v); validate(e); Vertex<V>[] vertices = endVertices(e);
    if (v == vertices[0]) return vertices[1];
    else if (v == vertices[1]) return vertices[0];
    else throw new IllegalArgumentException("Edge is not incident to vertex");
  }
  @Override
  public boolean areAdjacent(Vertex<V> v, Vertex<V> w) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v); VertexImpl<V> wi = validate(w);
    List<EdgeImpl<E>> incV = vi.getIncidentEdges(); List<EdgeImpl<E>> incW = wi.getIncidentEdges();
    List<EdgeImpl<E>> inc = incV.size() < incW.size() ? incV : incW;
    for (EdgeImpl<E> e: inc) {
      Vertex<V>[] endVertices = endVertices(e);
      if (((endVertices[0] == v) && (endVertices[1] == w)) || ((endVertices[0] == w) && (endVertices[1] == v))) return true;
    }
    return false;
  }
  @Override
  public Vertex<V> insertVertex(V element) {
    VertexImpl<V> v = new VertexImpl<>(element);
    Node<VertexImpl<V>> node;
    node = vertices.insert(v);
    v.setBackReference(node);
    return v;
  }
  @Override
  public Edge<E> insertEdge(Vertex<V> v, Vertex<V> w, E element) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v); VertexImpl<V> wi = validate(w);
    EdgeImpl<E> e = new EdgeImpl<>(v, w, element);
    Node<EdgeImpl<E>> node;
    node = edges.insert(e);
    e.setBackReference(node);
    node = vi.incidentList.insert(e);
    e.backReferences[0] = node;
    node = wi.incidentList.insert(e);
    e.backReferences[1] = node;
    return e;
  }
  @Override
  public V removeVertex(Vertex<V> v) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v);
    List<EdgeImpl<E>> edges = vi.getIncidentEdges();
    for (EdgeImpl<E> e : edges) removeEdge(e);
    vertices.remove((Node<VertexImpl<V>>) vi.getBackReference());
    vi.setBackReference(null);
    return v.getElement();
  }
  @Override
  public E removeEdge(Edge<E> e) throws IllegalArgumentException {
    EdgeImpl<E> ei = validate(e);
    Vertex<V>[] vertices = ei.getEndpoints();
    Node<?>[] backRefs = ei.getBackReferences();
    VertexImpl<V> v0 = (VertexImpl<V>) vertices[0];
    v0.removeIncident(backRefs[0]);
    VertexImpl<V> v1 = (VertexImpl<V>) vertices[1];
    v1.removeIncident(backRefs[1]);
    edges.remove((Node<EdgeImpl<E>>) ei.getBackReference());
    ei.setBackReference(null);
    return e.getElement();
  }
  protected VertexImpl<V> validate(Vertex<V> v) throws IllegalArgumentException {
    VertexImpl<V> vi = (VertexImpl<V>) v;
    if (!vi.validate(this)) throw new IllegalArgumentException("Invalid vertex");
    return vi;
  }
  protected EdgeImpl<E> validate(Edge<E> e) throws IllegalArgumentException {
    EdgeImpl<E> ei = (EdgeImpl<E>) e;
    if (!ei.validate(this)) throw new IllegalArgumentException("Invalid edge");
    return ei;
  }
  @Override
  public String toString() {
    StringBuilder sb = new StringBuilder();
    for (VertexImpl<V> v : vertices.getItems()) {
      sb.append(v.getElement() + " -> ");
      for (EdgeImpl<E> e : v.getIncidentEdges()) {
        Vertex<V> w = opposite(v, e);
        sb.append("(" + w + "," + e + ") ");
      }
      sb.append("\n");
    }
    return sb.toString();
  }
  protected void fillUp(Map<Integer, String> objIdMap) throws IllegalStateException {
    String listID = "v-seq";
    Node head = vertices.getHead();
    Node tail = vertices.getTail();
    putInMap(head, listID + ":head", objIdMap);
    int i = 0;
    Node cursor = head.getNext();
    while (cursor != tail) {
      putInMap(cursor, listID + ":" + i, objIdMap);
      putInMap(cursor.getItem(), cursor.getItem().getElement().toString(), objIdMap);
      String incListID = "inc-seq";
      VertexImpl v = (VertexImpl) cursor.getItem();
      Node incHead = v.incidentList.getHead();
      Node incTail = v.incidentList.getTail();
      putInMap(incHead, incListID + ":" + i + "-head", objIdMap);
      int j = 0;
      Node incCursor = incHead.getNext();
      while (incCursor != incTail) {
        putInMap(incCursor, incListID + ":" + i + "-" + j, objIdMap);
        incCursor = incCursor.getNext();
        j++;
      }
      putInMap(incTail, incListID + ":" + i + "-tail", objIdMap);
      cursor = cursor.getNext();
      i++;
    }
    putInMap(tail, listID + ":tail", objIdMap);
    listID = "e-seq";
    head = edges.getHead();
    tail = edges.getTail();
    putInMap(head, listID + ":head", objIdMap);
    i = 0;
    cursor = head.getNext();
    while (cursor != tail) {
      putInMap(cursor, listID + ":" + i, objIdMap);
      cursor = cursor.getNext();
      i++;
    }
    putInMap(tail, listID + ":tail", objIdMap);
  }
  private static void putInMap(Object obj, String objId, Map<Integer, String> objIdMap) throws IllegalStateException {
    if (objIdMap.get(obj.hashCode()) == null) objIdMap.put(obj.hashCode(), objId);
    else throw new IllegalStateException(objId + ": exists already!");
  }
  class VertexImpl<V extends Comparable<V>> extends BackRefNodeItem<V> implements Vertex<V> {
    private BackRefList<EdgeImpl<E>> incidentList;
    protected VertexImpl(V element) { setElement(element); incidentList = new BackRefList<>(); }
    @Override
    public V getElement() { return super.getElement(); }
    protected List<EdgeImpl<E>> getIncidentEdges() { return incidentList.getItems(); }
    protected void removeIncident(Node<?> backRef) { incidentList.remove((Node) backRef); }
    protected BackRefList<EdgeImpl<E>> getIncidentList() { return incidentList; }
    protected boolean validate(Graph<V, E> graph) {
      return (AdjacencyListGraph.this == graph) && (getBackReference() != null);
    }
  }
  class EdgeImpl<E extends Comparable<E>> extends BackRefNodeItem<E> implements Edge<E> {
    private Vertex<V>[] endpoints; private Node<?>[] backReferences;
    protected EdgeImpl(Vertex<V> v, Vertex<V> w, E element) {
      setElement(element);
      endpoints = new Vertex[] { v, w };
      backReferences = new Node[2];
    }
    @Override
    public E getElement() { return super.getElement(); }
    protected Vertex<V>[] getEndpoints() { return endpoints; }
    protected Node<?>[] getBackReferences() { return backReferences; }
    protected boolean validate(Graph<V, E> graph) {
      return (AdjacencyListGraph.this == graph) && (getBackReference() != null);
    }
  }
}
```

== Breadth First Search

```java
public class BreadthFirstSearch<V extends Comparable<V>> {
  public enum VertexLabelBFS { UNEXPLORED, VISITED }
  public enum EdgeLabelBFS { UNEXPLORED, DISCOVERY, CROSS }
  protected Map<Vertex<V>, VertexLabelBFS> vertexMap;
  protected Map<Edge, EdgeLabelBFS> edgeMap;
  public void search(GraphEnE<V> graph) {
    vertexMap = ((AdjacencyListGraphEnE<V>)graph).getBFSVertexMap();
    edgeMap = ((AdjacencyListGraphEnE<V>)graph).getBFSEdgeMap();
    for (Vertex<V> u : graph.vertices()) vertexMap.put(u, VertexLabelBFS.UNEXPLORED);
    for (Edge e : graph.edges()) edgeMap.put(e, EdgeLabelBFS.UNEXPLORED);
    for (Vertex<V> v : graph.vertices()) if (vertexMap.get(v) == VertexLabelBFS.UNEXPLORED) search(graph, v);
  }
  protected void search(GraphEnE<V> graph, Vertex<V> s) {
    ArrayList<LinkedList<Vertex<V>>> lists = new ArrayList<>();
    LinkedList<Vertex<V>> listI = new LinkedList<>();
    lists.add(listI);
    listI.add(s);
    vertexMap.put(s, VertexLabelBFS.VISITED);
    int i = 0;
    while (!listI.isEmpty()) {
      LinkedList<Vertex<V>> listIplus1 = new LinkedList<>();
      lists.add(listIplus1);
      for (Vertex<V> v : listI) {
        for (Edge e : graph.incidentEdges(v)) {
          if (edgeMap.get(e) == EdgeLabelBFS.UNEXPLORED) {
            Vertex<V> w = graph.opposite(v, e);
            if (vertexMap.get(w) == VertexLabelBFS.UNEXPLORED) {
              edgeMap.put(e, EdgeLabelBFS.DISCOVERY);
              vertexMap.put(w, VertexLabelBFS.VISITED);
              listIplus1.add(w);
            } else {
              edgeMap.put(e, EdgeLabelBFS.CROSS);
            }
          }
        }
      }
      i++;
      listI = lists.get(i);
    }
  }
}
```

== Depth First Search

```java
public class DepthFirstSearch<V extends Comparable<V>> {
  public enum VertexLabelDFS { UNEXPLORED, VISITED }
  public enum EdgeLabelDFS { UNEXPLORED, DISCOVERY, BACK }
  protected Map<Vertex<V>, VertexLabelDFS> vertexMap;
  protected Map<Edge, EdgeLabelDFS> edgeMap;
  public void search(GraphEnE<V> graph) {
    vertexMap = ((AdjacencyListGraphEnE<V>)graph).getDFSVertexMap();
    edgeMap = ((AdjacencyListGraphEnE<V>)graph).getDFSEdgeMap();
    for (Vertex<V> u : graph.vertices()) vertexMap.put(u, VertexLabelDFS.UNEXPLORED);
    for (Edge e : graph.edges()) edgeMap.put(e, EdgeLabelDFS.UNEXPLORED);
    for (Vertex<V> v : graph.vertices()) if (vertexMap.get(v) == VertexLabelDFS.UNEXPLORED) search(graph, v);
  }
  protected void search(GraphEnE<V> graph, Vertex<V> v) {
    vertexMap.put(v, VertexLabelDFS.VISITED);
    for (Edge e : graph.incidentEdges(v)) {
      if (edgeMap.get(e) == EdgeLabelDFS.UNEXPLORED) {
        Vertex<V> w = graph.opposite(v, e);
        if (vertexMap.get(w) == VertexLabelDFS.UNEXPLORED) {
          edgeMap.put(e, EdgeLabelDFS.DISCOVERY);
          search(graph, w);
        } else {
          edgeMap.put(e, EdgeLabelDFS.BACK);
        }
      }
    }
  }
}
```

== Directed Graph

```java
public class BackRefList<T extends BackRefNodeItem<?>> {
  protected Node<T> header; protected Node<T> trailer; protected int size;
  public BackRefList() {
    header = new Node<>(null, null, null);
    trailer = new Node<>(null, header, null);
    header.setNext(trailer);
  }
  public int size() { return size; }
  public Node<T> insert(T item) {
    Node<T> node = null;
    if (item instanceof EdgeImpl) node = insertBefore(trailer, item);
    else {
      Node<T> cursor = header.next;
      while ((cursor != trailer) && (((Comparable) item.getElement()).compareTo(cursor.item.getElement())) > 0)
        cursor = cursor.next;
      node = insertBefore(cursor, item);
    }
    return node;
  }
  public Node<T> insert(EdgeImpl ei, VertexImpl vi) {
    Comparable oppositeElement;
    if (ei.getEndpoints()[0] == vi) oppositeElement = ei.getEndpoints()[1].getElement();
    else oppositeElement = ei.getEndpoints()[0].getElement();
    Node<T> cursor = header.next;
    while (cursor != trailer) {
      EdgeImpl cursorEdge = (EdgeImpl)cursor.item;
      Comparable cursorElement;
      if (cursorEdge.getEndpoints()[0] == vi) cursorElement = cursorEdge.getEndpoints()[1].getElement();
      else cursorElement = cursorEdge.getEndpoints()[0].getElement();
      if (oppositeElement.compareTo(cursorElement) > 0) cursor = cursor.next;
      else break;
    }
    return insertBefore(cursor, (T)ei);
  }
  protected Node<T> insertBefore(Node<T> node, T item) {
    Node<T> prev = node.prev;
    Node<T> newNode = new Node<>(item, prev, node);
    node.prev = newNode;
    prev.next = newNode;
    size++;
    return newNode;
  }
  public T remove(Node<T> incNode) {
    incNode.prev.next = incNode.next;
    incNode.next.prev = incNode.prev;
    incNode.setNext(null);
    incNode.setPrev(null);
    size--;
    return incNode.getItem();
  }
  protected List<T> getItems() {
    List<T> list = new LinkedList<>();
    Node<T> cursor = header.next;
    while (cursor != trailer) {
      list.add(cursor.item);
      cursor = cursor.next;
    }
    return list;
  }
  protected void printDiagnostic(String prefix, Map<Integer, String> objIdMap) {
    header.printDiagnostic(prefix, objIdMap);
    Node<T> cursor = header.next;
    while (cursor != trailer) {
      cursor.printDiagnostic(prefix, objIdMap);
      cursor = cursor.next;
    }
    trailer.printDiagnostic(prefix, objIdMap);
  }
}
abstract class BackRefNodeItem<T extends Comparable<T>> implements Item<T> {
  protected T element;
  protected Node<?> backReference;
  protected void setBackReference(Node<?> node) { backReference = node; }
  @Override
  public T getElement() { return element; }
  @Override
  public String toString() { return element.toString(); }
}
class Node<T extends BackRefNodeItem<?>> {
  protected T item; protected Node<T> prev, next;
  protected Node(T item, Node<T> prev, Node<T> next) { this.item = item; this.prev = prev; this.next = next; }
  protected void setItem(T item) { this.item = item; }
  protected T getItem() { return item; }
  protected void setNext(Node<T> next) { this.next = next; }
  protected Node<T> getNext() { return next; }
  protected void setPrev(Node<T> prev) { this.prev = prev; }
  protected Node<T> getPrev() { return prev; }
}
public interface Digraph<V extends Comparable<V>> {
  int numVertices();
  int numEdges();
  Iterable<Vertex<V>> vertices();
  Iterable<Edge> edges();
  V replace(Vertex<V> v, V element) throws IllegalArgumentException;
  Iterable<Edge> outgoingEdges(Vertex<V> v) throws IllegalArgumentException;
  Iterable<Edge> incomingEdges(Vertex<V> v) throws IllegalArgumentException;
  Vertex<V>[] endVertices(Edge e) throws IllegalArgumentException;
  Vertex<V> opposite(Vertex<V> v, Edge e) throws IllegalArgumentException;
  boolean areAdjacent(Vertex<V> origin, Vertex<V> destination) throws IllegalArgumentException;
  Vertex<V> insertVertex(V element);
  Edge insertEdge(Vertex<V> origin, Vertex<V> destination) throws IllegalArgumentException;
  V removeVertex(Vertex<V> v) throws IllegalArgumentException;
  void removeEdge(Edge e) throws IllegalArgumentException;
}
public class AdjacencyListDigraph<V extends Comparable<V>> implements Digraph<V> {
  private BackRefList<VertexImpl<V>> vertices; private BackRefList<EdgeImpl<String>> edges;
  public AdjacencyListDigraph() { vertices = new BackRefList<>(); edges = new BackRefList<>(); }
  @Override
  public int numVertices() { return vertices.size(); }
  @Override
  public int numEdges() { return edges.size(); }
  @Override
  public Iterable<Vertex<V>> vertices() { return (List) vertices.getItems(); }
  @Override
  public Iterable<Edge> edges() { return (List) edges.getItems(); }
  @Override
  public V replace(Vertex<V> v, V element) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v);
    return vi.setElement(element);
  }
  @Override
  public Iterable<Edge> outgoingEdges(Vertex<V> v) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v);
    return (List) vi.getOutgoingEdges();
  }
  @Override
  public Iterable<Edge> incomingEdges(Vertex<V> v) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v);
    return (List) vi.getIncomingEdges();
  }
  @Override
  public Vertex<V>[] endVertices(Edge e) throws IllegalArgumentException {
    EdgeImpl<String> ei = validate(e);
    return ei.getEndpoints();
  }
  @Override
  public Vertex<V> opposite(Vertex<V> v, Edge e) throws IllegalArgumentException {
    validate(v); validate(e); Vertex<V>[] vertices = endVertices(e);
    if (v == vertices[0]) return vertices[1];
    else if (v == vertices[1]) return vertices[0];
    else throw new IllegalArgumentException("Edge e is not incident to vertex v");
  }
  @Override
  public boolean areAdjacent(Vertex<V> origin, Vertex<V> destination) throws IllegalArgumentException {
    VertexImpl<V> org = validate(origin);
    validate(destination);
    for (EdgeImpl<String> e : org.getOutgoingEdges()) {
      Vertex<V>[] endVertices = endVertices(e);
      if ((endVertices[0] == origin) && (endVertices[1] == destination)) return true;
    }
    return false;
  }
  @Override
  public Vertex<V> insertVertex(V element) {
    VertexImpl<V> v = new VertexImpl<>(element);
    Node<VertexImpl<V>> node;
    node = vertices.insert(v);
    v.backReference = node;
    return v;
  }
  @Override
  public Edge insertEdge(Vertex<V> origin, Vertex<V> destination) throws IllegalArgumentException {
    VertexImpl<V> org = validate(origin);
    VertexImpl<V> dst = validate(destination);
    EdgeImpl<String> e = new EdgeImpl<>(origin, destination, null);
    Node<EdgeImpl<String>> node;
    node = edges.insert(e);
    e.backReference = node;
    node = org.outgoingList.insert(e, org);
    e.backReferences[0] = node;
    node = dst.incomingList.insert(e, dst);
    e.backReferences[1] = node;
    return e;
  }
  @Override
  public V removeVertex(Vertex<V> v) throws IllegalArgumentException {
    VertexImpl<V> vi = validate(v);
    List<EdgeImpl<String>> edges = vi.getOutgoingEdges();
    for (EdgeImpl<String> e : edges) removeEdge(e);
    vertices.remove(vi.getBackReference());
    vi.backReference = null;
    vi.setBackReference(null);
    return v.getElement();
  }
  @Override
  public void removeEdge(Edge e) throws IllegalArgumentException {
    EdgeImpl<String> ei = validate(e);
    Vertex<V>[] vertices = ei.getEndpoints();
    Node<?>[] backRefs = ei.getBackReferences();
    VertexImpl<V> source = (VertexImpl<V>) vertices[0];
    source.removeOutgoing(backRefs[0]);
    VertexImpl<V> destination = (VertexImpl<V>) vertices[1];
    destination.removeIncoming(backRefs[1]);
    edges.remove((Node<EdgeImpl<String>>) ei.backReference);
    ei.setBackReference(null); // mark edge as <defunct>
  }
  protected VertexImpl<V> validate(Vertex<V> v) throws IllegalArgumentException {
    VertexImpl<V> vi = (VertexImpl<V>) v;
    if (!vi.validate(this)) throw new IllegalArgumentException("Invalid vertex");
    return vi;
  }
  protected EdgeImpl<String> validate(Edge e) throws IllegalArgumentException {
    EdgeImpl<String> ei = (EdgeImpl<String>) e;
    if (!ei.validate(this)) throw new IllegalArgumentException("Invalid edge");
    return ei;
  }
  public Map<Vertex<V>, DirectedDFS.VertexLabel> getVertexMap() { return new LinkedHashMap<>(); }
  public Map<Edge, DirectedDFS.EdgeLabel> getEdgeMap() { return new LinkedHashMap<>(); }
  protected void fillUp(Map<Integer, String> objIdMap) throws IllegalStateException {
    String listID = "v-seq";
    Node header = vertices.header;
    Node trailer = vertices.trailer;
    putInMap(header, listID + ":head", objIdMap);
    int i = 0;
    Node cursor = header.next;
    while (cursor != trailer) {
      putInMap(cursor, listID + ":" + i, objIdMap);
      putInMap(cursor.item, cursor.item.getElement().toString(), objIdMap);
      String incListID = "inc-seq";
      VertexImpl v = (VertexImpl) cursor.item;
      Node incHeader = v.outgoingList.header;
      Node incTrailer = v.outgoingList.trailer;
      putInMap(incHeader, incListID + ":" + i + "-head", objIdMap);
      int j = 0;
      Node incCursor = incHeader.next;
      while (incCursor != incTrailer) {
        putInMap(incCursor, incListID + ":" + i + "-" + j, objIdMap);
        incCursor = incCursor.next;
        j++;
      }
      putInMap(incTrailer, incListID + ":" + i + "-tail", objIdMap);
      cursor = cursor.next;
      i++;
    }
    putInMap(trailer, listID + ":tail", objIdMap);

    listID = "q-seq";
    header = edges.header;
    trailer = edges.trailer;
    putInMap(header, listID + ":head", objIdMap);
    i = 0;
    cursor = header.next;
    while (cursor != trailer) {
      putInMap(cursor, listID + ":" + i, objIdMap);
      cursor = cursor.next;
      i++;
    }
    putInMap(trailer, listID + ":tail", objIdMap);
  }
  private static void putInMap(Object obj, String objId, Map<Integer, String> objIdMap) throws IllegalStateException {
    if (objIdMap.get(obj.hashCode()) == null) objIdMap.put(obj.hashCode(), objId);
    else throw new IllegalStateException(objId + ": exists already!");
  }
  class VertexImpl<V extends Comparable<V>> extends BackRefNodeItem<V> implements Vertex<V> {
    private BackRefList<EdgeImpl<String>> outgoingList;
    private BackRefList<EdgeImpl<String>> incomingList;
    protected VertexImpl(V element) {
      this.element = element;
      outgoingList = new BackRefList<>();
      incomingList = new BackRefList<>();
    }
    @Override
    public V getElement() { return element; }
    protected V setElement(V element) { V old = this.element; this.element = element; return old; }
    protected Node<VertexImpl<V>> getBackReference() { return (Node<VertexImpl<V>>) backReference; }
    protected List<EdgeImpl<String>> getOutgoingEdges() { return outgoingList.getItems(); }
    protected List<EdgeImpl<String>> getIncomingEdges() { return incomingList.getItems(); }
    protected void removeOutgoing(Node<?> backRef) { outgoingList.remove((Node) backRef); }
    protected void removeIncoming(Node<?> backRef) { incomingList.remove((Node) backRef); }
    public BackRefList<EdgeImpl<String>> getOutgoingList() { return outgoingList; }
    public BackRefList<EdgeImpl<String>> getIncomingList() { return incomingList; }
    protected boolean validate(Digraph<V> graph) {
      return (AdjacencyListDigraph.this == graph) && (backReference != null);
    }
  }
  class EdgeImpl<E extends String> extends BackRefNodeItem<String> implements Edge {
    private Vertex<V>[] endpoints; private Node<?>[] backReferences;
    protected EdgeImpl(Vertex<V> v, Vertex<V> w, E element) {
      this.element = element;
      endpoints = new Vertex[] { v, w };
      backReferences = new Node[2];
    }
    @Override
    public E getElement() { return null; }
    Vertex<V>[] getEndpoints() { return endpoints; }
    Node<?>[] getBackReferences() { return backReferences; }
    protected boolean validate(Digraph<V> graph) {
      return (AdjacencyListDigraph.this == graph) && (backReference != null);
    }
    @Override
    public String toString() {
      if (element == null) return endpoints[0].getElement() + "-" + endpoints[1].getElement();
      return element.toString();
    }
  }
}
```

== Directed DFS

```java
public class DirectedDFS<V extends Comparable<V>> {
  public enum VertexLabel { UNEXPLORED, VISITED }
  public enum EdgeLabel { UNEXPLORED, DISCOVERY, BACK, FORWARD, CROSS }
  protected Map<Vertex<V>, VertexLabel> vertexMap;
  protected Map<Edge, EdgeLabel> edgeMap;
  protected Map<Vertex<V>, Vertex<V>> parentMap = new LinkedHashMap<>();
  protected final static int INDENT = 21;
  public void search(Digraph<V> graph) {
    vertexMap = ((AdjacencyListDigraph<V>)graph).getVertexMap();
    edgeMap = ((AdjacencyListDigraph<V>)graph).getEdgeMap();
    for (Vertex<V> u : graph.vertices()) vertexMap.put(u, VertexLabel.UNEXPLORED);
    for (Edge e : graph.edges()) edgeMap.put(e, EdgeLabel.UNEXPLORED);
    for (Vertex<V> v : graph.vertices()) if (vertexMap.get(v) == VertexLabel.UNEXPLORED) search(graph, v);
  }
  protected void search(Digraph<V> graph, Vertex<V> v) {
    vertexMap.put(v, VertexLabel.VISITED);
    for (Edge e : graph.outgoingEdges(v)) {
      if (edgeMap.get(e) == EdgeLabel.UNEXPLORED) {
        Vertex<V> w = graph.opposite(v, e);
        if (vertexMap.get(w) == VertexLabel.UNEXPLORED) {
          edgeMap.put(e, EdgeLabel.DISCOVERY);
          parentMap.put(w, v);
          search(graph, w);
        } else {
          EdgeLabel edgeLabel = identifyKindOfEdge(v, w);
          edgeMap.put(e, edgeLabel);
        }
      }
    }
  }
  protected EdgeLabel identifyKindOfEdge(Vertex<V> current, Vertex<V> opposite) {
    if (isAncestor(opposite, current)) return EdgeLabel.BACK;
    else if (isAncestor(current, opposite)) return EdgeLabel.FORWARD;
    else return EdgeLabel.CROSS;
  }
  protected boolean isAncestor(Vertex<V> upperVertex, Vertex<V> lowerVertex) {
    for (Vertex<V> v = lowerVertex; v != null; v = parentMap.get(v)) if (v == upperVertex) return true;
    return false;
  }
}
```

== Adaptable Priority Queue

```java
public class PriorityQueue<K extends Comparable<? super K>, V> {
  protected PQEntry<K, V>[] heapArray;
  protected int last = 0;
  public static class PQEntry<K extends Comparable<? super K>, V> implements Entry<K, V>, Comparable<PQEntry<K, V>> {
    protected K key; protected V value;
    protected PQEntry(K key, V value) { this.key = key; this.value = value; }
    @Override
    public K getKey() { return key; }
    @Override
    public V getValue() { return value; }
    @Override
    public int compareTo(PQEntry<K, V> other) { return this.key.compareTo(other.key); }
    @Override
    public String toString() { return "("+key+","+value+")"; }
  }
  public PriorityQueue(int maxSize) { heapArray = new PQEntry[maxSize + 1]; }
  public Entry<K, V> insert(K key, V value) throws FullPriorityQueueException {
    if (last == heapArray.length-1) throw new FullPriorityQueueException();
    last++;
    PQEntry<K, V> e = newEntry(key, value);
    heapArray[last] = e;
    upheap(last);
    return e;
  }
  public Entry<K, V> min() {
    if (last == 0) return null;
    return heapArray[1];
  }
  public Entry<K, V> removeMin() {
    if (last == 0) return null;
    PQEntry<K, V> result = heapArray[1];
    heapArray[1] = heapArray[last];
    heapArray[last] = null;
    last--;
    downheap(1);
    return result;
  }
  protected void upheap(int currentIndex) {
    if (currentIndex == 1) return;
    int parent = currentIndex / 2;
    if (heapArray[parent].compareTo(heapArray[currentIndex]) > 0) {
      swap(parent, currentIndex);
      upheap(parent);
    }
  }
  protected void downheap(int currentIndex) {
    int leftChildIndex = currentIndex * 2;
    int rightChildIndex = leftChildIndex + 1;
    boolean leftChildIsSmaller  = checkForPotentialSwap(currentIndex, leftChildIndex);
    boolean rightChildIsSmaller = checkForPotentialSwap(currentIndex, rightChildIndex);
    if (leftChildIsSmaller && rightChildIsSmaller) {
      if (heapArray[leftChildIndex].compareTo(heapArray[rightChildIndex]) <= 0) swapAndDownheap(currentIndex, leftChildIndex);
      else swapAndDownheap(currentIndex, rightChildIndex);

    } else if (leftChildIsSmaller) swapAndDownheap(currentIndex, leftChildIndex);
    else if (rightChildIsSmaller) swapAndDownheap(currentIndex, rightChildIndex);
  }
  protected boolean checkForPotentialSwap(int parent, int child) {
    return (child <= last) && (heapArray[child] != null) && (heapArray[parent].compareTo(heapArray[child]) > 0);
  }
  protected void swapAndDownheap(int parent, int child) { swap(parent, child); downheap(child); }
  protected void swap(int parentIndex, int childIndex) {
      PQEntry<K, V> tmp = heapArray[parentIndex];
      heapArray[parentIndex] = heapArray[childIndex];
      heapArray[childIndex] = tmp;
  }
  protected PQEntry<K, V> newEntry(K key, V value) { return new PQEntry<>(key, value); }
  public boolean isEmpty() { return size() == 0; }
  public int size() { return last; }
}
public class AdaptablePriorityQueue<K extends Comparable<? super K>, V> extends PriorityQueue<K, V> {
  public static class APQEntry<K extends Comparable<? super K>, V> extends PriorityQueue.PQEntry<K, V> {
    protected int index;
    protected APQEntry(K key, V value, int index) { super(key, value); this.index = index; }
    void setKey(K key) { super.key = key; }
    void setValue(V value) { super.value = value; }
  }
  public AdaptablePriorityQueue(int maxSize) { super(maxSize); }
  @Override
  public Entry<K, V> insert(K key, V value) throws FullPriorityQueueException { return super.insert(key, value); }
  public K replaceKey(Entry<K, V> entry, K newKey) throws InvalidEntryException {
    APQEntry<K, V> apqEntry = verifyEntry(entry);
    K oldKey = apqEntry.getKey();
    apqEntry.setKey(newKey);
    adjustHeapOrder(apqEntry);
    return oldKey;
  }
  public V replaceValue(Entry<K, V> entry, V newValue) throws InvalidEntryException {
    APQEntry<K, V> apqEntry = verifyEntry(entry);
    V oldValue = apqEntry.getValue();
    apqEntry.setValue(newValue);
    return oldValue;
  }
  @Override
  public Entry<K, V> removeMin() {
    APQEntry<K, V> resultApqEntry = (APQEntry<K, V>) super.removeMin();
    if (resultApqEntry != null) {
      resultApqEntry.index = -1;
      if (heapArray[1] != null) ((APQEntry<K, V>) heapArray[1]).index = 1;
    }
    return resultApqEntry;
  }
  public Entry<K, V> remove(Entry<K, V> entry) throws InvalidEntryException {
    APQEntry<K, V> apqEntry = verifyEntry(entry);
    int index = apqEntry.index;
    heapArray[index] = heapArray[last];
    ((APQEntry<K, V>) heapArray[index]).index = index;
    heapArray[last] = null;
    last--;
    adjustHeapOrder(apqEntry);
    apqEntry.index = -1;
    return apqEntry;
  }
  private APQEntry<K, V> verifyEntry(Entry<K, V> entry) throws InvalidEntryException {
    if (!(entry instanceof APQEntry)) throw new InvalidEntryException("This is not AdaptablePriorityQueue-Entry!");
    APQEntry<K, V> apqEntry = (APQEntry<K, V>) entry;
    if (apqEntry.index == -1) throw new InvalidEntryException("This Entry is not part of the Priority-Queue!");
    return apqEntry;
  }
  private void adjustHeapOrder(APQEntry<K, V> apqEntry) {
    int index = apqEntry.index;
    int parentIndex = index / 2;
    if ((parentIndex > 0) && (heapArray[parentIndex].compareTo(apqEntry) > 0)) upheap(index);
    else downheap(index);
  }
  @Override
  protected void swap(int parentIndex, int childIndex) {
    super.swap(parentIndex, childIndex);
    ((APQEntry<K, V>) heapArray[parentIndex]).index = parentIndex;
    ((APQEntry<K, V>) heapArray[childIndex]).index = childIndex;
  }
  @Override
  protected PQEntry<K, V> newEntry(K key, V value) { return new APQEntry<>(key, value, last); }
}
```

== Dijkstra

```java
public class Dijkstra<V extends Comparable<V>> {
  public Map<Vertex<V>, Integer> distances = getDistanceMap();
  private Map<Vertex<V>, Entry<Integer, Vertex<V>>> locators = getLocatorMap();
  private Map<Vertex<V>, Edge<Integer>> parents = getParentMap();
  private AdaptablePriorityQueue<Integer, Vertex<V>> apq;
  private Graph<V, Integer> theGraph;
  public void distances(Graph<V, Integer> graph, Vertex<V> s) throws FullPriorityQueueException, InvalidEntryException {
    theGraph = graph;
    apq = getAdaptablePriorityQueue(graph);
    for (Vertex<V> v : graph.vertices()) {
      if (v == s) distances.put(v, 0);
      else distances.put(v, Integer.MAX_VALUE);
      Entry<Integer, Vertex<V>> l = apq.insert(distances.get(v), v);
      locators.put(v, l);
      parents.put(v, null);
    }
    while (!apq.isEmpty()) {
      Vertex<V> u = apq.removeMin().getValue();
      for (Edge<Integer> e : graph.incidentEdges(u)) {
        Vertex<V> z = graph.opposite(u, e);
        int r = distances.get(u) + e.getElement();
        if (r < distances.get(z)) {
          distances.put(z, r);
          parents.put(z, e);
          apq.replaceKey(locators.get(z), r);
        }
      }
    }
  }
  public Graph<V, Integer> getGraph() { return new AdjacencyListGraph<>(); }
  protected AdaptablePriorityQueue<Integer, Vertex<V>> getAdaptablePriorityQueue( Graph<V, Integer> graph) {
    return new AdaptablePriorityQueue<>(graph.numVertices());
  }
  protected Map<Vertex<V>, Integer> getDistanceMap() { return new LinkedHashMap<>(); }
  protected Map<Vertex<V>, Entry<Integer, Vertex<V>>> getLocatorMap() { return new LinkedHashMap<>(); }
  protected Map<Vertex<V>, Edge<Integer>> getParentMap() { return new LinkedHashMap<>(); }
}
```
