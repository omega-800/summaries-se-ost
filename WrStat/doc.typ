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

#let varstroke = (thickness: 1.5pt, paint: colors.green, dash: "dashed")
#let barstyle = (
  stroke: colors.darkblue,
  fill: colors-l.darkblue.transparentize(50%),
)

= Kombinatorik

Mathematische Disziplin, die sich mit der Frage befasst, wie viele (und welche)
Möglichkeiten es gibt, eine bestimmte Anzahl von Dingen auszuwählen und
miteinander zu kombinieren.

== Zählregeln

#todo[merge with DigCod and MathFML]

/ Disjunkte Vereinigung: $abs(A union B) = abs(A) + abs(B)$
/ Schnittmenge: $abs(A union B) = abs(A) + abs(B) - abs(A inter B)$
/ Paare/Produkt: $abs(A times B) = abs(A) dot abs(B)$
/ Permutation: Auf wieviele Arten kann man $n$ Objekte anordnen?
  $ P_n = n! $
/ Kombination: Auf wieviele Arten kann man $k$ Objekte aus $n$ auswählen?
  $ C_k^n = binom(n, k) $
/ Variation: Auf wieviele Arten kann man $k$ mal unter $n$ verschiedenen
  Objekten auswählen?
  $ V_k^n = n^k $
/ Binomische Formel:
$
  (a+b)^n = sum_(k=0)^n binom(n, k) a^k b^(n-k)
$

== Erzeugende Funktion

Oftmals lassen sich schwierige kombinatorische Fragestellungen in algebraische
oder analytische Probleme umformulieren. Damit steht dann der Apparat der
Analysis zur Verfügung.

Die Zahlen $a_0, a_1, a_2, ..., a_n$ kann man wie folgt in ein _erzeugende
Funktion_ codieren:
$ f(z) = a_0 + a_1 z + a_2 z^2 + a_3 z^3 + ... $

Für den Platzhalter $z$ soll gar kein Zahlenwert substituiert werden. Vielmehr
dienen die Potenzen $z_k$ nur dazu, die einzelnen Zahlen $a_k$ auseinander zu
halten. Man spricht von einer _formalen Potenzreihe_.

#exbox(title: "Kombination", [
  Die Koeffizienten dieses Polynoms geben an, #tp[auf wie viele Arten] man $k$
  Elemente aus einer $n$-elementigen Menge auswählen kann.
  $
    p_n (z) = (1 + z)^n = sum_(k=1)^n tp(binom(n, k)) z^k
    quad => quad tp(C_k^n = binom(n, k))
  $
])

#todo[]

= Wahrscheinlichkeit

== Experimente und Ereignisse

/ Elementarereignis: Der Ausgang eines Experiments heisst _Elementarereignis_
  $omega$.
/ Experiment: Menge der möglichen Versuchsausgänge/Elementarereignisse: $Omega,
  omega in Omega$.
/ Ereignis: Teilmengen von $Omega$ heissen _Ereignisse_. $A$ eingetreten $<=>
  omega in A$, $B$ nicht eingetreten $<=> omega in.not B$
/ Versuch: Einzelne Durchführung eines Zufallsexperiments
/ Das Sichere Ereignis: $A = Omega subset Omega$, $A$ tritt immer ein
/ Das Unmögliche Ereignis: $B = emptyset = {} subset Omega$, $B$ tritt nie ein

=== Ereignis-Algebra

Eine Ereignis-Algebra ist eine Menge $cal(A)$ von Ereignissen derart, dass gilt:

+ Mit zwei Ereignissen $A, B in cal(A)$ ist auch die Vereinigung ein Ereignis:
  $
    A, B in cal(A) => A union B in cal(A)
  $
+ Mit zwei Ereignissen $A, B in cal(A)$ ist auch die Differenz ein Ereignis:
  $
    A, B in cal(A) => A without B in cal(A)
  $
+ Es gibt das sichere Ereignis:
  $ Omega in cal(A) $

#deftbl(
  definition: "Modell",
  [Ereignis ist eingetreten],
  $omega in A$,
  [$A$ und $B$ treten ein],
  $A inter B$,
  [$A$ oder $B$ treten ein],
  $A union B$,
  [$A$ aber nicht $B$],
  $A without B$,
  [$A$ hat $B$ zur Folge, wenn $A$ dann auch $B$],
  $A subset B$,
  [nicht $A$],
  $overline(A) = Omega without A$,
)

Daraus folgt:

+ Es gibt das unmögliche Ereignis
  $ emptyset = Omega without Omega in cal(A) $
+ Das Komplement eines Ereignisses ist ebenfalls ein Ereignis
  $ A in cal(A) => overline(A) = Omega without A in cal(A) $
+ Die Schnittmenge zweier Ereignisse ist ebenfalls ein Ereignis:
  $
    A, B in cal(A) => A inter B = (A union B) without ((A without B) union (B without A)) in cal(A)
  $

_Rechenregeln_

$
  A inter (B union C) = & (A inter B) union (A inter C) \
  A union (B inter C) = & (A union B) inter (A union C) \
  overline(A inter B) = & overline(A) union overline(B) \
  overline(A union B) = & overline(A) inter overline(B) \
$

=== Wahrscheinlichkeit

Die Wahrscheinlichkeit eines Ereignisses $A subset Omega$ ist ist eine Zahl
$
  P(A) = lim_(n -> oo) ("Anzahl Eintreten von" A)/("Anzahl" n "Versuche") =
  lim_(n->oo) "rel. Häufigkeit von" A
$
mit den folgenden Eigenschaften:
+ Wertebereich:
  $ 0 <= P(A) <= 1 $
+ Wahrscheinlichkeit des sicheren Ereignisses:
  $ P(Omega) = 1 $
+ Disjunkte Vereinigung: Sind die Ereignisse $A_i$ disjunkt, also $A_j inter A_i
  = emptyset$ für $i!=j$, dann gilt
  $
    P(A_1 union A_2 union ... union A_n union ...) = P(A_1) + P(A_2) + ... + P(A_n) + ...
  $

Daraus folgt:
+ Wahrscheinlichkeit des unmöglichen Ereignisses:
  $ P(emptyset) = 0 $
  Aber: auch nichtleere Ereignisse können Wahrscheinlichkeit $0$ haben!
+ Wahrscheinlichkeit des komplementären Ereignisses
  $ P(overline(A)) = P(Omega without A) = 1 - P(A) $
+ Wahrscheinlichkeit der Differenz zweier Ereignisse $A$ und $B$
  $ P(A without B) = P(A) - P(A inter B) $
+ Wahrscheinlichkeit der Vereinigung zweier beliebiger Ereignisse
  $ P(A union B) = P(A) + P(B) - P(A inter B) $

/ Laplace-Experiment: Alle Versuchsausgänge haben die gleiche Wahrscheinlichkeit
  $
    P(A) = "Anzahl günstige Ausgänge"/"Anzahl mögliche Ausgänge" =
    abs(A)/abs(Omega)
  $
/ Bernoulli-Experiment: Genau zwei Versuchsausgänge mit Wahrscheinlichkeiten $p$
  und $1 - p$.
  $ p = P(A), 1 - p = 1 - P(A) = P(overline(A)) $

=== Bedingte Wahrscheinlichkeit

/ Bedingte Wahrscheinlichkeit: Wahrscheinlichkeit für $A$, wenn $B$ bereits
  eingetreten ist:
  $ P(A|B) = (P(A inter B))/(P(B)) $
/ Unabhängigkeit: $A$ und $B$ heissen _unabhängig_, wenn:
  $
        && P(A inter B) = & P(A) dot P(B) \
    <=> &&       P(A|B) = & P(A|overline(B)) \
    <=> &&       P(A|B) = & P(A)
  $
/ Abhängigkeit: $A$ und $B$ heissen _abhängig_, wenn:
  $ P(A|B) < P(A|overline(B)) $
/ Bayes-Theorem: #comment[Im Allgemeinen ist $P(A|B)!=P(B|A)$]
  $ P(A|B) = (P(B|A) dot P(A))/(P(B)) $
/ Totale Wahrscheinlichkeit: $ P(A) = P(A|B_1)P(B_1) + ... + P(A|B_n)P(B_n) $
  wenn $B_i$ disjunkt und $union.big_(B_i) = Omega$ (die $B_i$ müssen alles
  abdecken)

=== Monty-Hall-Problem

Es gibt drei Türen. Hinter einer ist ein Auto, hinter den anderen beiden eine
Ziege.

+ Spieler wählt eine Tür (erste Wahl).
+ Spielleiter öffnet eine Tür, hinter der sich eine Ziege verbirgt.
+ Spieler kann bei der Wahl bleiben oder die Tür wechseln.

Ereignisse:
#grid(
  columns: (1fr, 1fr),
  $
    Omega = & {"Alle Spielverläufe"} \
        Z = & {"Erste Wahl ist eine Ziege"} \
        A = & {"Erste Wahl ist ein Auto"} \
        G = & {"Gewinnt ein Auto"} \
  $,
  $
    P(Z) = & 2/3 \
    P(A) = & 1/3 \
  $,
)

Spielstrategien:
+ Wechselstrategie: Auf die verbleibende, nicht geöffnete Tür wechseln.
  $
    P(G|A) = 0 quad & P(G|Z) = 1 \
             P(G) = & P(G|A) dot P(A) + P(G|Z) dot P(Z) \
                  = & 0 dot P(A) + 1 dot P(Z) \
                  = & P(Z) = 2/3 \
  $
+ Bleibestrategie: Bei der Tür der ersten Wahl bleiben.
  $
    P(G|A) = 1 quad & P(G|Z) = 0 \
             P(G) = & P(G|A) dot P(A) + P(G|Z) dot P(Z) \
                  = & 1 dot P(A) + 0 dot P(Z) \
                  = & P(A) = 1/3 \
  $

== Übergangsmatrix / Markov-Kette

Eine _homogene_ Markov-Kette ist eine *zeitunabhängige* Übergangsmatrix $T$

/ Zustände: $
    S = {0,1,2,3,...}
  $
/ Ereignisse: $
     S_j = & { "Zustand" j "vor Übergang"} \
    S'_i = & { "Zustand" i "nach Übergang"}
  $
/ Übergänge: Wahrscheinlichkeit für den Übergang $j -> i$
  $
    t_(i j) = P(S'_i|S_j)
  $
/ Übergangsmatrix: $
    T = & (t_(i j)) \
      = & mat(
            P(S'_1|S_1), ..., P(S'_1|S_N);
            dots.v, dots.down, dots.v;
            P(S'_N|S_1), ..., P(S'_N|S_N);
          )
  $
/ Verteilung vorher/nachher: $
    p = vec(
      P(S_0),
      P(S_1),
      dots.v,
      P(S_N),
    ), quad
    p' = vec(
      P(S'_0),
      P(S'_1),
      dots.v,
      P(S'_N),
    )
  $
/ Totale Wahrscheinlichkeit: $
    P(S'_i) = & sum_(k in S) P(S'_i|S_k)P(S_k) \
       p'_i = & sum_(k in S) T_(i k) p_k \
    vec(
      P(S'_1),
      dots.v,
      P(S'_N),
    ) =       & mat(
                  P(S'_1|S_1), ..., P(S'_1|S_N);
                  dots.v, dots.down, dots.v;
                  P(S'_N|S_1), ..., P(S'_N|S_N);
                )
                vec(
                  P(S_1),
                  dots.v,
                  P(S_N),
                )
  $
/ Stationäre Verteilung:
  Der Eigenvektor zum Eigenwert $1$ einer Übergangsmatrix ist die stationäre
  Verteilung der Markov‑Kette. Er wird berechnet, weil er die langfristige,
  unveränderliche Wahrscheinlichkeit über die Zustände liefert
  $
    p' = & T p \
  $
/ Nach $n$ Zeitschritten: $p(t)$ Verteilung zur Zeit $t$: $p(t + n) = T^n p(t)$

#exbox(title: "Weblinks", grid(
  columns: (1fr, auto),
  grid.cell(colspan: 2, [
    Angenommen alle Übergänge und Initialzustände sind gleich wahrscheinlich:
  ]),
  [
    $
          S_i = & {"Besucher auf Seite" i} \
         S'_j = & {"Besucher nach Navigation auf Seite" i} \
            T = & mat(
                    0, 0, 0, 0, 0, 1;
                    1/2, 0, 1/2, 1/3, 0, 0;
                    1/2, 0, 0, 1/3, 0, 0;
                    0, 1, 0, 0, 1/2, 0;
                    0, 0, 1/2, 0, 0, 0;
                    0, 0, 0, 1/3, 1/2, 0;
                  ) \
      P(S'_j) = & P(S'_j|S_1)P(S_1) + P(S'_j|S_2)P(S_2) \
                & + ... + P(S'_j|S_N)P(S_N) \
      P(S'_1) = & 0 + 0 + 0 + 0 + 0 + 1 dot 1/6 = 1/6 \
    $
  ],
  [
    _Markov-Kette_
    #automaton(
      (
        "1": ("2": "", "3": ""),
        "2": ("4": ""),
        "3": ("2": "", "5": ""),
        "4": ("2": "", "6": "", "3": ""),
        "5": ("6": "", "4": ""),
        "6": ("1": ""),
      ),
      layout: (
        "1": (0, 6),
        "2": (3, 6),
        "3": (0, 3),
        "4": (3, 3),
        "5": (0, 0),
        "6": (3, 0),
      ),
      final: (),
      initial: (),
    )],
))

=== Google page rank

$
  G = alpha H + (1 - alpha)/N A
$
heisst _Google-Matrix_, wobei
$
  H = & mat(
          P(S'_1|S_1), ..., P(S'_1|S_N);
          dots.v, dots.down, dots.v;
          P(S'_N|S_1), ..., P(S'_N|S_N);
        ) \
  A = & mat(
          1, ..., 1;
          dots.v, dots.down, dots.v;
          1, ..., 1;
        )
$
und $alpha$ der "Freie Wille" ist, also wie oft der Surfer einem link folgt.
$alpha
= 1 =>$ Surfer klickt immer einen link, $alpha = 0 =>$ der Surfer "Teleportiert"
immer zur Seite durch "Freien Willen".

Der Pagerank Vektor $p$ ist der Eigenvektor von $G$ zum Eigenwert $1$:
$
  G p = p = lim_(n -> oo) G^n p_0
$
wobei $p_0$ ein geeigneter Startvektor.

#todo[
  Potenzmethode
]

=== Stationäre Verteilung

/ Stationär: Die Verteilung $p$ heisst _stationär_, wenn sie sich mit der Zeit
  nicht ändert: $T p = p$.
/ Grenzverteilung: $p$ heisst _Grenzverteilung_, wenn $lim_(n->oo) T p_0 = p$
  für eine Startverteilung $p_0$ => Grenzverteilungen sind stationär

Daraus folgt, dass eine Stationäre Verteilung als Eigenvektor von $T$ existiert.

/ Perron-Frobenius-Theorie: Die Übergangsmatrix $T$ ist _nichtnegativ_, d. h.
  $
    T >= 0 <=> t_(i j) >= 0 space forall i, j
  $
  und die Totalen Wahrscheinlichkeiten summieren immer zu $1$:
  $
    sum_j P(S'_i|S_j) = sum_i t_(i j) = 1 space forall j
  $
/ Satz von Perron-Frobenius: Eine irreduzible Wahrscheinlichkeitsmatrix hat
  einen einzigen positiven EV zum EW $1$: $T p = p$

== Zufallsvariablen

Eine Zufallsvariable $X$ ist eine Funktion $X : Omega -> RR$, die einem
Versuchsausgang $omega$ einen Wert $X(omega)$ zuordnet.

Man beachte: die Zufälligkeit liegt in dem Versuch, der das $omega$ ermittelt.
Die Zuweisung des Wertes $X(omega)$ ist deterministisch.

Kürzere Schreibweise:
$
  P(X=a) = & P({omega in Omega mid(|) X(omega)=a}) \
         = & P({X=a})
$

/ Diskrete Zufallsvariable: Eine Zufallsvariable heisst _diskret_, wenn sie nur
  einzelne genau bestimmte Zahlenwerte $x_1, x_2, x_3, ...$ annehmen kann
/ Stetige Zufallsvariable: Eine Zufallsvariable heisst _stetig_, wenn sie
  beliebige Werte in einem Intervall annehmen kann (Wertemenge ist nicht
  diskret). $P(X=x) = 0$

== Erwartungswert

Ist $X$ eine Zufallsvariable, dann ist der _Erwartungswert_:
$
  E(X) = & sum "Wert" dot "Wahrscheinlichkeit" \
       = & sum_(omega in Omega) X(omega) dot P({omega}) \
       = & sum_(i=1)^k X(A_i) dot P(A_i)
$
wobei $X$ konstant auf $A_i$ und $union.big A_i = omega$ sein muss.

Der Erwartungswert ist _linear_: Sind $X, Y$ Zufallsvariablen, dann gilt
$
      E(X + Y) = & E(X) + E(Y) \
   E(lambda X) = & lambda E(X) \
  E(f(X) g(Y)) = & E(f(X)) E(g(y)), quad f, g : RR -> RR \
$

Sei $A subset Omega$ ein Ereignis, dann ist die charakteristische Funktion von
$A$ eine Zufallsvariable:
$
  chi_A : Omega -> RR, quad chi_A (omega) = cases(
    1 quad & omega in A, 0 & omega
    in.not A
  )
$
Ihr Erwartungswert ist
$
  E(chi_A) = & chi_A (A) dot P(A) + chi_A
               (overline(A)) dot P(overline(A)) \
           = & 1 dot P(A) + 0 dot (1 - P(A)) \
           = & P(A)
$

/ Satz: Der Erwartungswert $E(X)$ einer reellen Zufallsvariable $X$ ist
  diejenige reelle Zahl $mu$, für die $E((X - mu)^2)$ minimal wird.

=== Unabhängigkeit

$X$ und $Y$ sind unabhängig, wenn die Ereignisse ${X <= x}$ und ${Y <= y}$
unabhängig sind, also
$
  fora(
    x\,y in RR,
    P((X <= x) and (Y <= y)) = P(X<=x) P(Y<=y)
  )
$

Seien $A_i, B_j$ Ereignisse, auf denen $X$ bzw. $Y$ konstant ist $=>$
unabhängig.

$
     E(X Y) = & sum_i sum_j X(A_i inter B_j) Y(A_i inter B_j) P(A_i inter B_j) \
            = & sum_i sum_j X(A_i) Y(B_j) P(A_i) P(B_j) \
            = & sum_i (X(A_i) P(A_i)) sum_j (X(B_j) P(B_j)) \
            = & E(X) E(Y) \
  cov(X, Y) = & E(X Y) - E(X) E(Y)
$

Unabhängig $=>$ unkorreliert, unkorreliert $arrow.r.double.not$ unabhängig

== Varianz

#let rng = suiji.gen-rng-f(42)

#let xs = range(10)
#let (rng, ysd) = suiji.normal(rng, loc: 5, size: 50, scale: 2)
#let ysd = ysd.map(int)
#let ys = xs.map(x => ysd.filter(y => y + 1 == x).len())

#let ex = ys.zip(xs).map(((y, x)) => y * x / 50).sum()
#let vx = ys.map(y => calc.pow(y - ex, 2)).sum() / 50
#let vxrt = calc.sqrt(vx)

#grid(
  columns: 2,
  [
    Mittlere quadratische Abweichung vom Erwartungswert.

    $
      var(X) = & E(X - E(X))^2 \
             = & E(X^2) - E(X)^2
    $

    Für unabhängige Zufallsvariablen $X$ und $Y$ gilt:
    $
      var(lambda X) = & lambda^2 var(X) \
           var(X Y) = & var(X) var(Y) + var(Y) E(X)^2 \
                      & + var(X) E(Y)^2
    $
    Für unkorrelierte Zufallsvariablen $X$ und $Y$ gilt:
    $ var(X + Y) = var(X) + var(Y) $
  ],
  align(center, diagram2d(
    width: 8cm,
    height: 6cm,
    xaxis: (ticks: none),
    yaxis: (ticks: none),
    lq.bar(xs, ys, ..barstyle),
    lq.line((ex, -2), (ex, 15), stroke: colors.purple + 1.5pt),
    lq.place(ex, 16, tp[$E(X)$]),
    lq.line((ex - vxrt, -2), (ex - vxrt, 15), stroke: varstroke),
    lq.line((ex + vxrt, -2), (ex + vxrt, 15), stroke: varstroke),
    lq.line(
      (ex - vxrt, -1),
      (ex + vxrt, -1),
      toe: tiptoe.stealth,
      tip: tiptoe.stealth,
      stroke: colors.green,
    ),
    lq.place(ex - vxrt / 1.5, -3, $tg(sqrt(var(X)))$),
    lq.place(ex + vxrt / 1.5, -3, $tg(sqrt(var(X)))$),
  )),
)

#exbox(title: "Würfel", align(center, table(
  columns: 6,
  $omega$, $P(omega)$, $X$, $X^2$, $X-E(X)$, $(X-E(X))^2$,
  $1$, $1/6$, $1$, $1$, $-2.5$, $6.25$,
  $2$, $1/6$, $2$, $4$, $-1.5$, $2.25$,
  $3$, $1/6$, $3$, $9$, $-0.5$, $0.25$,
  $4$, $1/6$, $4$, $16$, $0.5$, $0.25$,
  $5$, $1/6$, $5$, $25$, $1.5$, $2.25$,
  $6$, $1/6$, $6$, $36$, $2.5$, $6.25$,
  $$,
  $$,
  $E(X) = 21/6$,
  $E(X^2) = 91/6$,
  $$,
  $var(X) = E(X^2) - E(X)^2 = 35/12$,
)))

=== Empirische Varianz

Messwerte $x_1,x_2, ..., x_n$ einer Zufallsvariable $X$

$
  var(X) approx & 1/n sum_i (x_i - mu)^2 \
              = & E(X^2) - E(X)^2
$

// #todo[book p67 "Der Mittelwert der Messwert"]

=== Ungleichung von Tschebyscheff

#grid(
  columns: (auto, 9cm),
  [
    Selbst wenn man gar nichts über die Zufallsvariable weiss, ausser dass sie
    eine Varianz besitzt, kann man eine Aussage über die Wahrscheinlichkeit
    einer grossen Abweichung machen.

    Ist eine Zufallsvariable $X$, dann lässt sich die Wahrscheinlichkeit, dass
    $X$ um mehr als $epsilon$ vom Erwartungswert abweicht, wie folgt abschätzen:

    $
      P(|X - mu| > epsilon) <= var(X)/epsilon^2
    $
    Beweis
    $
      A = {epsilon < & abs(X - mu)} = {epsilon^2 < (X - mu)^2} \
             chi_A < & (X - mu)^2/epsilon^2 \
             P(A) <= & E((X - mu)^2/epsilon^2) = var(X)/epsilon^2 \
    $
  ],
  [

    #let xs = lq.linspace(0, 10, num: 50)
    #let (rng, ys1) = deviate-x(rng, range(20).map(_ => 1), m: 1 / 50)
    #let (rng, ys2) = deviate-x(rng, range(10).map(_ => 4), m: 1 / 50)
    #let (rng, ys3) = deviate-x(rng, range(20).map(_ => 1), m: 1 / 50)
    #let ysall = (..ys1, ..ys2, ..ys3)

    #let m = 2
    #let e = 1

    #align(center, grid(
      columns: 1,
      align: right,
      diagram2d(
        ylabel: $X$,
        xlabel: $omega$,
        width: 8cm,
        height: 4cm,
        xaxis: (ticks: none),
        yaxis: (ticks: none),
        lq.plot(xs, ysall, mark: none),
        lq.line(stroke: purple, (0, m), (10, m)),
        lq.place(-.75, m, tp[$mu$]),
        lq.place(5, -1, tp[$A = {abs(X - mu)>epsilon}$]),
        lq.line(stroke: green, (0, m + e), (10, m + e)),
        lq.place(-1.25, m + e, tg[$mu + epsilon$]),
        lq.line(stroke: green, (0, m - e), (10, m - e)),
        lq.place(-1.25, m - e, tg[$mu - epsilon$]),
        lq.fill-between(
          fill: green.transparentize(80%),
          (0, 10),
          (m + e, m + e),
          y2: (m - e, m - e),
        ),
        lq.fill-between(
          fill: purple.transparentize(80%),
          (4, 6),
          (6, 6),
          y2: (0, 0),
        ),
      ),
      diagram2d(
        ylabel: $(X - mu)^2$,
        xlabel: $omega$,
        width: 8cm,
        height: 4cm,
        xaxis: (ticks: none),
        yaxis: (ticks: none),
        lq.plot(xs, ysall.map(y => calc.pow(y - m, 2)), mark: none),
        lq.line(stroke: green, (0, e), (10, e)),
        lq.place(-.75, e, tg[$epsilon^2$]),
        lq.fill-between(
          fill: green.transparentize(80%),
          (0, 10),
          (0, 0),
          y2: (e, e),
        ),
        lq.fill-between(
          fill: purple.transparentize(80%),
          (4, 6),
          (15.5, 15.5),
          y2: (0, 0),
        ),
      ),
    ))
  ],
)

=== Satz von Bernoulli (Gesetz der grossen Zahlen)

/ Gegeben: Zufallsvariable $X$
/ Stichprobe: $X_1, ... , X_n$ Zufallsvariablen mit gleichem Erwartungswert
  $mu =
  E(X)$ und gleicher Varianz wie $X$
/ Mittelwert: $M_n = (X_1 + ... + X_n)/n, quad E(M_n) = E(X), quad var(M_n) =
  var(X)/n$

$
  P(abs(M_n - mu) > epsilon) <= var(X)/(n epsilon^2)
$

$=>$ Je mehr Messungen $n$, desto unwahrscheinlicher eine grosse Abweichung des
Mittelwertes vom Erwartungswert.

#exbox(title: "Relative Wahrscheinlichkeit")[
  #todo[]
  / Ereignis: $A subset Omega$
  / Experiment: $X = chi_A, quad P(A) = E(X), quad var(X) = P(A) - P(A)^2 =
    P(A)(1 - P(A))$
  / Wiederholtes Experiment: $X_1,...,X_n$
  / Relative Häufigkeit: $h_n = (X_1,...,X_n)/n, quad E(h_n) = P(A), quad var(h_n)
    = var(X)/n = (P(A)(1 - P(A)))/n$

  $
    P(abs(h_n - P(A))> epsilon) <= (P(A)(1 - P(A)))/(n epsilon^2) <= 1/(4 n
    epsilon^2)
  $
  #let xs = lq.linspace(0, 1)
  #align(center, diagram2d(
    height: 3cm,
    legend: (position: horizon + right),
    lq.plot(
      xs,
      xs.map(x => x * (1 - x)),
      mark: none,
      label: $f(x) = x (1 - x)$,
    ),
    lq.line((0.5, 0), (0.5, 0.25), stroke: (dash: "dashed")),
    lq.line((-.05, 0.25), (0.5, 0.25), stroke: (dash: "dashed")),
    lq.place(-.1, 0.25, $1/4$),
    lq.place(0.4, 0.05, $P(A)$),
    lq.line((0.4, -.02), (0.4, 0.02)),
  ))
]

= Lineare Regression

#let xs = range(0, 10)
#let ys = range(0, 10)
#let (rng, ys) = deviate-x(rng, ys, m: 1 / 10)
#let (m, b) = linear-regression(xs, ys)
#let ysl = xs.map(x => m * x + b)

#grid(
  columns: 2,
  [

    / Abweichung eines Punktes: $ tg(Delta) = tr(Y) - (a tr(X) + b) $
    / Quadratische Abweichung: $ abs(tg(Delta))^2 = (tr(Y) - a tr(X) - b)^2 $
    / Mitlere quadratische Abweichung: $
        tg("Fehler") = E((tr(Y) - a tr(X) - b)^2) = var(tr(Y) - a tr(X) - b)
      $
    / Minimalproblem: Finde $a$ und $b$ so, dass Fehler, bzw\
      $var(tr(Y) - a tr(X) - b)$ minimal wird (z.B. ableiten)

  ],
  diagram2d(
    width: 8cm,
    height: 6cm,
    xaxis: (ticks: none),
    yaxis: (ticks: none),
    lq.plot(xs, ysl),
    lq.scatter(xs, ys, stroke: colors.red),
    ..xs
      .zip(ys, ysl)
      .map(((x, y, y2)) => lq.line((x, y), (x, y2), stroke: colors.green)),
    lq.place(xs.at(3), ys.at(3) + 1.2, $tr((X\,Y))$),
    lq.place(xs.at(3) - .4, ys.at(3) - 2, $tg(Delta)$),
  ),
)

== Lineares Modell

Linearer Zusammenhang zwischen zwei Zufallsvariablen $X$ und $Y$:

$ Y = a X + b + "Fehler" $

Optimieren:
+ Fehler:
  $
    Q(a,b) = & E((Y - a X - b)^2) \
           = & E(Y^2) + a^2 E(X^2) + b^2 - 2 a E(X Y) - 2 b E(Y) + 2 a b E(X) \
  $
+ Ableiten:
  $
    (partial Q)/(partial a) = & 2 a E(X^2) - 2 E(X Y) + 2 b E(X) & =^! 0 \
    (partial Q)/(partial b) = & 2 b - 2 E(Y) + 2 a E(X)          & =^! 0 \
  $
+ Gleichungssysteme Aufstellen:
  $
    E(X^2) a + && E(X) b = && E(X Y) & => quad a = (E(X Y) - E(X) E(Y))/(E(X^2) -
                                       E(X)^2) = cov(X, Y)/var(X) \
      E(X) a + &&      b = &&   E(Y) & => quad b = E(Y) - a E(X) \
  $
+ Fehlerberechnung:
  $
    var(Y - a X - b)/var(Y) = & 1 - (cov(X, Y)^2)/(var(X) var(Y)) = 1 - r^2 \
                          r = & (cov(X, Y))/sqrt(var(X) var(Y)) \
                            = & (E(X Y) - E(X) E(Y))/sqrt(var(X) var(Y)) \
                            = & "Regressionskoeffizient"
  $
Modell passt gut, falls $r^2 approx 1$

#context shared.corrdiags

=== An empirischen Daten

/ Prinzip: Erwartungswerte durch Mittelwerte ersetzen (Gesetz der grossen
  Zahlen)

$
  a = & (1/n sum_(i=1)^n x_i y_i - (1/n sum_(i=1)^n x_i)(1/n sum_(i=1)^n y_i))/(
  1/n sum_(i=1)^n x_i^2 - (1/n sum_(i=1)^n x_i)^2)
  && = (overline(x y) - overline(x) dot overline(y))/(overline(x^2) - overline(x)^2) \
  b = & 1/n sum_(i=1)^n y_i - a 1/n sum_(i=1)^n x_i
  && = overline(y) - a overline(x) \
  r^2 = & (1/n sum_(i=1)^n x_i y_i - (1/n sum_(i=1)^n x_i)(1/n sum_(i=1)^n
      y_i))^2/((1/n sum_(i=1)^n x_i^2 - (1/n sum_(i=1)^n x_i)^2) (1/n sum_(i=1)^n y_i^2
    - (1/n sum_(i=1)^n y_i)^2))
  && = (overline(x y) - overline(x) dot overline(y))^2/((overline(x^2) -
    overline(x)^2)(overline(y^2) - overline(y)^2)) \
$

#exbox(title: [Treibstoff], [
  #grid(
    columns: (1fr, 1fr),
    [Messresultate:
      #table(
        columns: 2,
        [Zeit [s]], [Länge [mm]],
        $6$, $10.98$,
        $10$, $13.89$,
        $14$, $16.23$,
        $18$, $18.57$,
      )],
    [Berechnungstabelle:
      #table(
        columns: 6,
        stroke: (x, y) => (
          if x == 1 or x == 3 or x == 5 { (left: colors.fg) } else { (:) }
            + if y == 1 or y == 5 { (top: colors.fg) }
        ),
        $i$, $t_i$, $t_i^2$, $x_i$, $x_i^2$, $t_i x_i$,
        $1$, $6$, $36$, $10.98$, $120.56$, $65.88$,
        $2$, $10$, $100$, $13.89$, $192.93$, $138.90$,
        $3$, $14$, $196$, $16.23$, $263.41$, $227.22$,
        $4$, $18$, $324$, $18.57$, $344.84$, $334.26$,
        $$, $48$, $656$, $59.67$, $921.75$, $766.26$,
      )],
  )
  $
    E(T) & = 12 & E(T^2) & = 164 & E(T X) & = 1/4 sum_i
    t_i x_i = 191.57 \
    E(X) & = 14.92 & E(X^2) & = 230.44 & \
    & & var(T) & = 20 & cov(T, X) & = E(T X)
    - E(T) E(X) = 12.55 \
    & & var(X) & = 7.91 \
    a & = cov(T, X)/var(T) & b & = E(X) - a E(T) & r^2 & = cov(T, X)^2/(var(T)
    var(X)) \
    & = 0.628 "[mm/s]" & & = 7.385 "[mm]" & & = 0.997
  $
])

=== Nichtlineae Regressionsverfahren

Lineare Regression funktioniert auch für einige nichtlineare Funktionen:

$
  y = & a x + b & && & && => X = x && Y = y \
  y = & a x^b & -> && log y & = b log x + log a && => X = log x quad && Y = log y \
  y = & a b^x & -> && log y & = (log a)x + log a quad && => X = x && Y = log y \
  y = & log(a x + b) quad & -> && e^y & = a x + b && => X = x && Y = e^y
$

#{
  let xs = lq.linspace(.1, 10, num: 50)
  let diagram2d = diagram2d.with(
    width: 90%,
    yaxis: (subticks: none, format-ticks: none),
    xaxis: (subticks: none, format-ticks: none),
    margin: (x: 0%, y: 0%),
    legend: (position: top + left),
  )
  table(
    align: right,
    columns: (1fr, 1fr, 1fr),
    inset: 1em,
    align(center)[Potenzfunktion],
    align(center)[Exponentialfunktion],
    align(center)[Logarithmusfunktion],

    diagram2d(
      xlabel: $x$,
      ylabel: $y$,
      lq.plot(
        label: $y= a x^b$,
        xs,
        xs.map(x => calc.pow(x, 2)),
        mark: none,
        stroke: colors.purple,
      ),
    ),
    diagram2d(
      xlabel: $x$,
      ylabel: $y$,
      lq.plot(
        label: $y= a b^x$,
        xs,
        xs.map(x => calc.pow(2, x)),
        mark: none,
        stroke: colors.purple,
      ),
    ),
    diagram2d(
      xlabel: $x$,
      ylabel: $y$,
      lq.plot(
        label: $y= log(a x + b)$,
        xs,
        xs.map(x => calc.ln(x)),
        mark: none,
        stroke: colors.purple,
      ),
    ),

    diagram2d(
      xlabel: $x$,
      ylabel: $log y$,
      yscale: lq.scale.scale(
        x => if x <= 0 { x } else { calc.sqrt(x) },
        x => calc.pow(x, 2),
      ),
      lq.plot(
        xs,
        xs.map(x => calc.pow(x, 2)),
        mark: none,
        label: $log y = b log x + a$,
      ),
    ),
    diagram2d(
      xlabel: $x$,
      ylabel: $log y$,
      yscale: lq.scale.scale(
        x => if x <= 0 { x } else { calc.log(x, base: 2) },
        x => calc.pow(2, x),
      ),
      lq.plot(
        xs,
        xs.map(x => calc.pow(2, x)),
        mark: none,
        label: $log y = b x + a$,
      ),
    ),
    diagram2d(
      xlabel: $x$,
      ylabel: $e^y$,
      yscale: lq.scale.scale(
        x => calc.exp(x),
        x => if x <= 0 { x } else { calc.ln(x) },
      ),
      lq.plot(xs, xs.map(x => calc.ln(x)), mark: none, label: $e^y = a x + b$),
    ),
  )
}

=== $X$ und $Y$ vertauschen

#todo[]
// #{
//   let xs = lq.linspace(-5, 5, num: 50)
//   let ys = lq.linspace(-5, 5, num: 50)
//   let (rng, xsr) = deviate-x-pn(rng, xs, m: 1 / 20)
//   let (rng, ysr) = deviate-x-pn(rng, ys, m: 1 / 20)
//   let (my, by) = linear-regression(xs, ysr)
//   let ysl = xs.map(x => my * x + by)
//   let (mx, bx) = linear-regression(ys, xsr)
//   let xsl = xs.map(x => mx * x + bx)
//   grid(
//     columns: (1fr, 1fr),
//     diagram2d(
//       ylim: (-5, 5),
//       xlim: (-5, 5),
//       lq.scatter(xs, ysr),
//       lq.plot(xs, ysl, mark: none),
//       lq.plot(xsl, ys, mark: none),
//     ..ysr.zip(ysl, xs).map(((y,yl, x))=> lq.line((x,y),(x,yl)))
//     ),
//     diagram2d(
//       ylim: (-5, 5),
//       xlim: (-5, 5),
//       lq.scatter(ys, xsr),
//       lq.plot(ys, xsl, mark: none),
//       lq.plot(ysl, xs, mark: none),
//     ..xsr.zip(xsl, ys).map(((x,xl, y))=> lq.line((x,y),(xl,y)))
//     ),
//   )
// }

#todo[W5 S21..]

= Merkmale

#let discrete-xs = range(10)
#let (rng, discrete-ys) = suiji.uniform(rng, size: 9)
#let discrete-ys = (0, ..discrete-ys)

#grid(
  columns: 2,
  [#emph[Quantitativ-diskret]

    #diagram2d(lq.stem(discrete-xs, discrete-ys, mark: none))
  ],
  [#emph[Quantitativ-stetig]

    #let xs = lq.linspace(0, 10, num: 50)
    #let ys = xs.map(x => calc.sin((x - 2) / 4))
    #diagram2d(lq.plot(xs, ys, mark: none))
  ],

  [#emph[Qualitativ-nominal]

    #text(size: 2em, [#tr[rot], #td[blau], #tp[violett]])],
  [#emph[Qualitativ-ordinal]

    #text(size: 2em, [#td[kalt] < #to[warm] < #tr[heiss]])],
)

= Wahrscheinlichkeitsverteilung

#{
  let node = node.with(inset: 1.5em)
  align(center, diagram(
    node-shape: fletcher.shapes.ellipse,
    spacing: (2em, 0pt),
    node((0, 0), [_Zufallsprozess_ wählt $omega in Omega$]),
    edge("-|>", label: [erzeugt Wert]),
    edge((0, 2), "-|>", label: [modelliert durch]),
    node((1, 1), [_Zufallsvariable_ $X(omega)$]),
    edge("-|>", label: [hat]),
    node((0, 2), [_Verteilung_ $F_X (x), phi_X (x)$]),
  ))
}

== Kumulative Häufigkeitsverteilung

$
   H_j = & sum_(k=1)^j h_k = abs({x_i mid(|) x_i <= a_j}) \
       = & "Anzahl Mermalsausprägungen links von" a_j \
  H(x) = & abs({i mid(|) x_i <= x}) \
$

#grid(
  columns: (1fr, 1fr),
  align: center + horizon,
  diagram2d(
    xlabel: $x$,
    ylabel: $h$,
    lq.stem(discrete-xs, discrete-ys, mark: none),
  ),
  diagram2d(
    xlabel: $x$,
    ylabel: $H$,
    ..discrete-xs
      .zip(cumulative(discrete-ys).slice(1, 10))
      .map(((x, y)) => lq.line(
        (x, y),
        (x + 1, y),
        stroke: colors.darkblue + 1.5pt,
      )),
  ),
)

Relative häufigkeit:
$
  f_j = 1/n h_j, quad F_j = 1/n H_j, quad F(x) = 1/n H(x)
$

== Verteilungsfunktion

Die Verteilungsfunktion einer Zufallsvariable $X$ beschreibt die
Wahrscheinlichkeiten der Werte von $X$:
$ F(x) = F_X (x) = P(X <= x) $

#grid(
  columns: (1fr, 1fr),
  diagram2d(
    title: "diskret",
    lq.plot(
      range(8),
      (0, 0.2, 0.4, 0.5, 0.8, 0.9, 1, 1),
      step: end,
      mark: none,
    ),
    lq.line((0, 1), (7, 1), stroke: colors.comment),
  ),
  diagram2d(
    title: "stetig",
    lq.plot(
      lq.linspace(0, 7, num: 50),
      lq.linspace(0, 7, num: 50).map(x => (calc.tanh(x - 3.5) + 1) / 2),
      mark: none,
    ),
    lq.line((0, 1), (7, 1), stroke: colors.comment),
  ),
)

Eigenschaften:
- $F_X (x)$ ist monoton wachsend
- $F_X (X) subset [0;1]$
- $limits(lim)_(x -> -oo) F(x) = 0, quad limits(lim)_(x->oo) F(x) = 1$
Wahrscheinlichkeit für das Intervall $[a,b] subset RR$:
$P(a < X <= b) = F_X (b) - F_X (a)$

Die Verteilungsfunkton $F(x)$ ist eine Wahrscheinlichkeit, durch die man
Wahrscheinlichkeiten von Ereignissen mit $X$ berechnen kann.

=== Maximum zweier Zufallsvariablen

/ Gegeben: Zwei unabhängige Zufallsvariablen $X$ und $Y$ mit
  Verteilungsfunktionen $F_X (x)$ und $F_Y (y)$
/ Gesucht: Verteilungsfunktion $F_(max(X, Y))(x)$
/ Lösung: $
    F_(max(X, Y))(x) = & P(max(X, Y) <= z) \
                     = & P(X <= z and Y <= z) \
                     = & P(X <= z) P(Y <= z) \
                     = & F_X (z) F_Y (z) \
  $

=== Verteilungsfunktion umkehren

// / Gegeben: $F_Z, Z = f(X)$
// / Vorgehen: $
//     F_Z (z) = & P(Z <= z) = P(f(X) <= z) = P(X <= f^(-1) (z)) = F_X (f^(-1) (z)) \
//     => phi_Z (z) = & F'_X (f^(-1) (z)) = phi_X (f^(-1) (z)) f'^(-1) (z) \
//   $

Ist $f : RR -> RR$ eine invertierbare differenzierbare Funktion, deren Ableitung
nirgends verschwindet, und $X$ eine Zufallsvariable mit Verteilungsfunkion
$F_X$. Dann ist $f compose X$ eine Zufallsvariable mit Verteilungsfunktion
$F_Y = F_X
compose f^(−1)$. Hat $F_X$ die Dichtefunktion $phi_X$, dann hat $F_Y$ die
Dichtefunktion $phi_Y = phi_X/f' compose f^(-1)$

#exbox(
  $
        a, b in & RR, quad a > 0 \
            Z = & a X + b \
      F_Z (z) = & P(a X + b <= z) = P(X <= (z - b)/a) = F_X ((z - b)/a) \
    phi_X (z) = & F'_X ((z - b)/a) = 1/a phi_X ((z - b)/a)
  $,
)

== Mittelwert und Median

#let num = 100

#let xs = lq.linspace(0, 1, num: num)
#let (rng, rys) = suiji.normal(rng, loc: .5, scale: 1, size: num)
#let ys = range(num).map(i => (
  (rys.slice(-i - 1).sum())
    / num
    * (if i > (num / 2) { i / (num / 2 + 5) } else { 1 })
))
#for i in range(num) {
  ys.at(i) = if i == 0 { ys.at(i) } else if ys.at(i - 1) > ys.at(i) {
    ys.at(i - 1)
  } else { ys.at(i) }
}

#let med = ys.position(y => y > 0.5) / num
#let avg = ys.position(y => y > ys.sum() / ys.len()) / num
#let q75 = ys.position(y => y > 0.75) / num
#let q25 = ys.position(y => y > 0.25) / num
#v(1em)
#diagram2d(
  xlabel: $x$,
  ylabel: $F$,
  width: 100%,
  height: 15em,
  legend: (position: top + center),
  yaxis: (ticks: (.25, .5, .75, 1)),
  xaxis: (ticks: none),
  ylim: (-.3, 1.1),
  lq.line((0, 1), (1, 1)),
  lq.line((0, .5), (1, .5)),
  lq.line((0, .75), (1, .75), stroke: .5pt),
  lq.line((0, .25), (1, .25), stroke: .5pt),
  lq.line((q75, -.1), (q75, 1), stroke: colors-l.fg + 1.5pt),
  lq.place(q75, -.15, $x_(0.75)$),
  lq.line((q25, -.1), (q25, 1), stroke: colors-l.fg + 1.5pt),
  lq.place(q25, -.15, $x_(0.25)$),
  lq.line((q25, -.05), (q75, -.05), tip: tiptoe.stealth, toe: tiptoe.stealth),
  lq.place(q25 + (q75 - q25) / 2, -.1, $Q = x_(0.75) - x_(0.25)$),
  lq.line((1, -.3), (1, 1)),
  lq.line((0, -.25), (1, -.25), tip: tiptoe.stealth, toe: tiptoe.stealth),
  lq.place(0, -.35, $x_min$),
  lq.place(1, -.35, $x_max$),
  lq.place(.5, -.3, $R = x_max - x_min$),
  lq.line(
    (avg, 0),
    (avg, 1),
    stroke: colors.purple + 1.5pt,
  ),
  lq.place(avg, 1.1, tp[Mittelwert]),
  lq.line((med, 0), (med, 1), stroke: colors.green + 1.5pt),
  lq.place(med, 1.1, tg[Median]),
  lq.plot(xs, ys, mark: none),
)

/ Mittelwert: $
    "Allgemein": overline(x) = 1/n sum_(i=1)^n x_i, quad "minimiert"
    sum_(i=1)^n (x_i - overline(x))^2 space "(Queadratische Abweichung)"
  $
/ Gewichteter Mittelwert: $
    overline(x) = (sum_(i=1)^n w_i x_i)/(sum_(i=1)^n w_i), quad "minimiert"
    sum_(i=1)^n w_i (x_i - overline(x))^2
  $
/ Modus / Modalwert: Häufigster Wert
/ Spannweite: $R = x_max - x_min$
/ Median: $x_(0.5)$
/ Quartilabstand: $Q = x_(0.75) - x_(0.25)$

/*
#todo[diagram]
  Verteilungsfunktion und Erwartungswert
  $
    E(X) approx & sum_(k = 0)^n xi_k dot (F(xi_(k+1)) - F(xi_k)) \
             -> & integral xi dif F(xi) quad "Stieltjes-Integral" \
          "mit" & abs(xi_(k+1) - xi_k) < epsilon, space "Fehler" approx O(epsilon)
  $
*/

== Wahrscheinlichkeitsdichte

=== Riemann- und Stieltjes-Integral

#let xs = lq.linspace(0, calc.pi * 5 / 4, num: 51)
#let fn = x => (calc.cos(x) + 1.5) * (x + .5) - 1
#let ys = xs.map(fn)
#let wsi = xs.map(x => calc.sin(x / 1.5 + .3) - .2)
#let ws = wsi.chunks(5, exact: true).map(ns => ns.sum() / 5)
#let ysg = range(51).map(i => wsi.slice(-i - 1).sum())

#{
  let diagram2d = diagram2d.with(
    xaxis: (ticks: none),
    yaxis: (ticks: none),
    width: 90%,
  )
  table(
    columns: (1fr, 1fr),
    [Riemann-Integral], [Stieltjes-Integral],
    $
      sum_i td(f(x_i)) dot tr((x_(i+1) - x_i)) -> integral td(f(x)) tr(dif x)
    $,
    $
      sum_i td(f(x_i)) dot tr((g(x_(i+1)) - g(x_i))) -> integral td(f(x)) tr(dif g(x))
    $,

    {
      v(1em)
      align(center, diagram2d(
        xlabel: $x$,
        ylabel: $f(x)$,
        ..range(10)
          .map(i => {
            let ifrom = i * 5
            let ito = (i + 1) * 5
            let yfrom = ys.at(ifrom)
            let yto = ys.at(ito)
            let xfrom = xs.at(ifrom)
            let xto = xs.at(ito)
            let (ylg, ysm) = if yfrom > yto { (yfrom, yto) } else {
              (yto, yfrom)
            }
            (
              lq.rect(
                xfrom,
                0,
                width: xto - xfrom,
                height: ylg,
                fill: colors-l.purple.transparentize(50%),
                stroke: colors.purple,
              ),
              lq.rect(
                xfrom,
                0,
                width: xto - xfrom,
                height: ysm,
                fill: colors-l.purple.transparentize(50%),
                stroke: colors.purple,
              ),
              lq.line(
                (xfrom, .2),
                (xto, .2),
                tip: tiptoe.stealth,
                toe: tiptoe.stealth,
                stroke: colors.green,
              ),
            )
          })
          .join(),

        lq.plot(xs, ys, mark: none),
      ))
    },

    {
      v(1em)
      align(center, diagram2d(
        xlabel: $x$,
        ylabel: $f(x)$,
        ..range(10)
          .zip(ws)
          .map(((i, w)) => {
            let ifrom = i * 5
            let ito = (i + 1) * 5
            let yfrom = ys.at(ifrom)
            let yto = ys.at(ito)
            let xfrom = xs.at(ifrom)
            let xto = xs.at(ito)
            let (ylg, ysm) = if yfrom > yto { (yfrom, yto) } else {
              (yto, yfrom)
            }
            let width = (xto - xfrom) * w
            let xfrom2 = xfrom + ((xto - xfrom) * (1 - w)) / 2
            let xto2 = xfrom2 + width
            (
              lq.rect(
                xfrom,
                0,
                width: xto - xfrom,
                height: ylg,
                stroke: colors.purple,
              ),
              lq.rect(
                xfrom,
                0,
                width: xto - xfrom,
                height: ysm,
                stroke: colors.purple,
              ),
              lq.rect(
                xfrom2,
                0,
                width: width,
                height: ylg,
                fill: colors-l.purple.transparentize(50%),
                stroke: colors.purple,
              ),
              lq.line(
                (xfrom2, .2),
                (xto2, .2),
                tip: tiptoe.stealth,
                toe: tiptoe.stealth,
                stroke: colors.green,
              ),
            )
          })
          .join(),

        lq.plot(xs, ys, mark: none),
      ))
    },

    {
      v(1em)
      align(center, diagram2d(
        xlabel: $x$,
        ylabel: $y = x$,
        ..range(10)
          .map(i => {
            let ifrom = i * 5
            let ito = (i + 1) * 5
            let xto = xs.at(ito)
            let xfrom = xs.at(ifrom)
            (
              lq.line(
                (xto, 0),
                (xto, xto),
                stroke: colors.red,
              ),
              lq.line(
                (xfrom, xto),
                (xto, xto),
                stroke: colors.red,
              ),
              lq.line(
                (xfrom, xto),
                (xfrom, xfrom),
                stroke: colors.green,
                tip: tiptoe.stealth,
                toe: tiptoe.stealth,
              ),
            )
          })
          .join(),
        lq.plot(xs, xs, mark: none, stroke: colors.red),
      ))
    },

    {
      v(1em)
      align(center, diagram2d(
        xlabel: $x$,
        ylabel: $y = g(x)$,
        ..range(10)
          .map(i => {
            let ifrom = i * 5
            let ito = (i + 1) * 5
            let yto = ysg.at(ito)
            let xto = xs.at(ito)
            let yfrom = ysg.at(ifrom)
            let xfrom = xs.at(ifrom)
            (
              lq.line(
                (xto, 0),
                (xto, yto),
                stroke: colors.red,
              ),
              lq.line(
                (xfrom, yto),
                (xto, yto),
                stroke: colors.red,
              ),
              lq.line(
                (xfrom, yto),
                (xfrom, yfrom),
                stroke: colors.green,
                tip: tiptoe.stealth,
                toe: tiptoe.stealth,
              ),
            )
          })
          .join(),
        lq.plot(
          xs,
          ysg,
          mark: none,
          stroke: colors.red,
        ),
      ))
    },
  )
}

=== Wahrscheinlichkeitsdichte

Die Ableitung der Verteilungsfunktion heisst _Wahrscheinlichkeitsdichte_ (gibt
es nur für stetige Zufallsvariablen).

$
         phi(x) = & dif/(dif x) F(x) = F'(x) \
  P(a < X <= b) = & F(b) - F(a) = integral_a^b phi(x) dif x
$


#block(breakable: false, {
  let xs = lq.linspace(-3, 3, num: 50)
  let pfn = normpdf(0, 1)
  let cfn = normcdf(0, 1)
  let a = -1
  let b = 1.5
  let axs = xs.filter(x => x < a)
  let bxs = xs.filter(x => x < b)
  let abxs = xs.filter(x => x < b and x > a)
  let diagram2d = diagram2d.with(
    xaxis: (ticks: none),
    yaxis: (ticks: none),
    height: 5em,
  )
  grid(
    columns: 2,
    $ td(F(x)) $, $ tr(phi(x)) $,
    grid.cell(rowspan: 3, diagram2d(
      legend: (position: (0%, -5em)),
      height: 12em,
      lq.line((b, -.05), (b, cfn(b))),
      lq.line((a, cfn(b)), (b, cfn(b))),
      lq.place(a, -.1, $a$),
      lq.place(b, -.1, $b$),
      lq.line((a, -.05), (a, cfn(a))),
      lq.plot(xs, xs.map(cfn), mark: none),
      lq.plot(
        (b,),
        (cfn(b),),
        stroke: none,
        mark: mark => place(
          center + horizon,
          circle(fill: colors.green, stroke: colors.green, radius: 2.5pt),
        ),
        label: $P(X<=b)$,
      ),
      lq.line(
        (a, cfn(a)),
        (a, cfn(b)),
        stroke: colors.purple + 1.5pt,
        label: $P(a<X<=b) = F(b) - F(a)$,
      ),
      lq.plot(
        (a,),
        (cfn(a),),
        stroke: none,
        mark: mark => place(
          center + horizon,
          circle(fill: colors.red, stroke: colors.red, radius: 2.5pt),
        ),
        label: $P(X<=a)$,
      ),
    )),
    diagram2d(
      lq.fill-between(
        bxs,
        bxs.map(pfn),
        y2: range(bxs.len()).map(_ => 0),
        fill: colors-l.green.transparentize(50%),
        label: $P(X<=b)$,
      ),
      lq.plot(xs, xs.map(pfn), mark: none, stroke: colors.red),
    ),
    diagram2d(
      lq.fill-between(
        abxs,
        abxs.map(pfn),
        y2: range(abxs.len()).map(_ => 0),
        fill: colors-l.purple.transparentize(50%),
        label: $P(a<=X<=b)$,
      ),
      lq.plot(xs, xs.map(pfn), mark: none, stroke: colors.red),
    ),
    diagram2d(
      lq.fill-between(
        axs,
        axs.map(pfn),
        y2: range(axs.len()).map(_ => 0),
        fill: colors-l.red.transparentize(50%),
        label: $P(X<=a)$,
      ),
      lq.plot(xs, xs.map(pfn), mark: none, stroke: colors.red),
    ),
  )
})

=== Erwartungswert

/ Gegeben: Zufallsvariable $X$ mit Wahrscheinlichkeitsdichte $phi(x)$.
/ Erwartungswert: $
    E(tg(X)) = & td(sum) && tg("Wert") dot && tr("Wahrscheinlichkeit") \
    = & td(integral_(-oo)^oo) && tg(x) && tr(phi(x) dif x) \
    E(tg(X^2)) = & td(integral_(-oo)^oo) && tg(x^2) && tr(phi(x) dif x) \
    E(tg(f(X))) = & td(integral_(-oo)^oo) && tg(f(x)) && tr(phi(x) dif x) \
  $

// === Stetige Gleichverteilung
//
// #todo[]

=== Faltung

Sind $X$ und $Y$ unabhängige Zufallsvariable mit Wahrscheinlichkeitsdichte
$phi_X (x)$ und $phi_Y (y)$, dann hat die Zufallsvariable $Z = X + Y$ die
Wahrscheinlichkeitsdichte
$
  phi_Z (z) = phi_(X+Y) (z) = (phi_X * phi_Y) (z) = integral_(-oo)^oo phi_X (x) phi_Y (z - x) dif x
$
Für die Verteilungsfunktionen gilt
$
  F_Z (z) = F_(X+Y) (z) = & (F_X * phi_Y) (z) = integral_(-oo)^oo F_X (x) phi_Y (z - x) dif x \
  = & (phi_X * F_Y) (z) = integral_(-oo)^oo phi_X (x) F_Y (z - x) dif x \
$

= Katalog von Wahrscheinlichkeitsverteilungen

#let diag-elems-e-v(xs, E, v, fn) = {
  let mx = calc.max(..xs.map(fn))
  let mn = calc.min(..xs.map(fn))
  let unit = (mx - mn) / 10
  let xunit = (calc.max(..xs) - calc.min(..xs)) / 50
  (
    lq.line((E, -unit * 2), (E, mx), stroke: colors.purple + 1.5pt),
    lq.place(E, mx + unit, tp[$E(X)$]),
    lq.line(
      (E - calc.sqrt(v), -unit),
      (E, -unit),
      tip: tiptoe.stealth,
      toe: tiptoe.stealth,
      stroke: colors.green,
    ),
    lq.line(
      (E - calc.sqrt(v), -unit),
      (E - calc.sqrt(v), fn(E - calc.sqrt(v))),
      stroke: varstroke,
    ),
    lq.place(E - xunit, -unit * 2.5, $tg(sqrt(var(X)))$, align: right),
    lq.line(
      (E + calc.sqrt(v), -unit),
      (E, -unit),
      tip: tiptoe.stealth,
      toe: tiptoe.stealth,
      stroke: colors.green,
    ),
    lq.line(
      (E + calc.sqrt(v), -unit),
      (E + calc.sqrt(v), fn(E + calc.sqrt(v))),
      stroke: varstroke,
    ),
    lq.place(E + xunit, -unit * 2.5, $tg(sqrt(var(X)))$, align: left),
  )
}

#let F-phi-diag(xs, F, p, E, v, ..dargs) = {
  let Fs = xs.map(F)
  let ps = xs.map(p)
  let common = diag-elems-e-v.with(xs, E, v)
  grid(
    columns: (1fr, 1fr),
    align: center,
    diagram2d(
      ..dargs,
      width: 20em,
      yaxis: (
        ticks: none,
        label: td[$F(x)$],
      ),
      xaxis: (
        ticks: none,
        label: $x$,
      ),
      lq.plot(
        xs,
        Fs,
        mark: none,
        stroke: colors.darkblue,
      ),
      ..common(F),
    ),
    diagram2d(
      ..dargs,
      width: 20em,
      yaxis: (
        ticks: none,
        label: tr[$phi(x)$],
      ),
      xaxis: (
        ticks: none,
        label: $x$,
      ),
      ..plot-fill(
        xs,
        ps,
        stroke: colors.red,
      ),
      ..common(p),
    ),
  )
}

#let (
  equal,
  normal,
  erlang,
  exponential,
  poisson,
  binomial,
  hypergeometric,
  power-law,
  chi-sq,
) = distributions

== Gleichverteilung

$
  F(x) = & cases(0 & x <= a, (x - a)/(b-a) space & a<=x<=b, 1 & x > b) #h(5em) &
  E(X) = & (a + b)/2 &
  x_(1/2) = & (a+b)/2 \
  phi(x) = & cases(1/(b-a) space & a<=x<=b, 0 & "sonst") &
  E(X^2) = & (a^2 + a b + b^2)/3 #h(5em) &
  var(X) = & (b - a)^2/12 \
$

#F-phi-diag(lq.linspace(0, 3, num: 100), ..equal(.5, 2.5))

== Exponentialverteilung

Findet Anwendung bei gedächtnislosen Prozessen, beispielsweise bei:
- Radioaktivem Zerfall
- Warteschlangen

$
  F(x) = & cases(0 & x < 0, 1 - e^(-a x) space & x >= 0) #h(5em) & E(X) = & 1/a & x_(1/2) = & 1/a log 2 \
  phi(x) = & cases(0 & x < 0, a e^(-a x) space & x >= 0) & E(X^2) = & 2/a^2 #h(5em) & var(X) = & 1/a^2 \
$
$1/a =$ Mean Time Between Failure, Masseinheit $1/s$

#F-phi-diag(lq.linspace(-1, 3, num: 100), ..exponential(1))

#exbox(
  title: [Mit welcher Wahrscheinlichkeit wird ein Bauteil, das eine mittlere
    Lebensdauer von $1000$ Tagen hat, älter als $500$ Tage?],
  [
    $
             a = & 1/1000 \
          F(t) = & 1 - e^(-t/1000) \
      P(T>500) = & 1 - P(T<= 500) = 1 - F(500) = e^(-1/2)
    $
  ],
)

=== Gedächtnislose Prozesse

Die positive Zufallsvariable $T$ ist der Zeitpunkt, zu dem ein Ereignis
eintritt.
$
  F(x) = P(T <= x), space G(x) = 1 - F(x) = P(T > x)
$

/ Gedächtnislos: $T$ ist gedächtnislos, wenn die Wahrscheinlichkeit, dass das
  Ereignis in einem Intervall eintritt, immer gleich ist, wenn es zu Beginn des
  Intervalls noch nicht eingetreten ist.
  $
    P(T <= x + y mid(|) T > x) = P(T <= y)
  $

Herleitung des $G(x)$:
$
      && P(T > x + y)/P(T>x) = & P(T>y) \
  <=> &&       G(x + y)/G(x) = & G(y) \
  <=> &&            G(x + y) = & G(y)G(x) quad && "Ableitung nach" y "bei" y=0 \
      &&               G'(x) = & G'(0)G(x) \
   => &&                G(x) = & C e^(-a x)    && "mit" a = -G'(0) \
   => &&              phi(x) = & a C e^(-a x)  && "für" x > 0 \
$
Normierung: $C = 1$

=== Halbwertszeit

Gegeben ein $T$ exponentialverteilt mit Parameter $a$, finde den Median von $T$,
also $t_(1/2)$ derart, dass
$ P(T<=t_(1/2)) = 1/2 $
$t_(1/2)$ heisst _Halbwertszeit_.
$
      && P(T <= t_(1/2)) = & 1/2 = F(t_(1/2)) = 1 - e^(-a t_(1/2)) \
  <=> &&  e^(-a t_(1/2)) = & 1/2 \
  <=> &&      -a t_(1/2) = & -log 2 \
  <=> &&         t_(1/2) = & (log 2)/a \
  <=> &&               a = & (log 2)/(t_(1/2)) \
$

== Erlang-Verteilung

Beschreibt die Wartezeit bis zum $k$-ten Ereignis, wenn Ereignisse unabhängig
und mit gleichbleibender Rate $lambda$ auftreten, beispielsweise:
- Wartezeit in einer Telefonzentrale
- Warteschlangenprobleme

Gegeben $X_i$ unabhängige exponentialverteilte Zufallsvariablen mit Parameter
$a$ ist die Erlang-Verteilung

$
       F(x) = & cases(
                  1 - e^(- a x) sum_(i=0)^(k - 1) (a x)^i/i!
                  space & x>= 0,
                  0 & "sonst"
                ) #h(5em) &   E(X) = & k / a   &           \
  phi_k (x) = & cases(
                  a^k (x^(k-1))/((k-1)!) e^(-a x) space & x>= 0,
                  0 & "sonst"
                )         & E(X^2) = & (k(k+1)) / a^2
                                       #h(5em) & var(X) = & k / a^2 \
$
$lambda = a x =$ mittlere Anzahl Ereignisse innerhalb vom intervall $x$ \
$k = 1:$ Exponentialverteilung

#F-phi-diag(lq.linspace(-1, 6, num: 100), ..erlang(1, 2))

#exbox(
  title: [Die Wahrscheinlichkeit für den Verlust eines Datenbits innerhalb von
    $100$ Jahren ist $10^(-6)$. Wie gross ist die Wahrscheinlichkeit, dass das
    dritte Bit nach $20000$ Jahren verloren gegangen ist?],
  $
    1 - e^(-100 a) = & 10^(-6) \
             <=> a = & -ln(1 - 10^(-6))/100 approx 10^(-8) \
      P(T_3 < 20000) & = 1 - e^(-20000 dot 10^(-8)) (1 + 20000 dot 10^(-8) +
                         (20000 dot 10^(-8))^2/2!) approx 1.33 dot 10^(-12) \
  $,
)

=== Summe von Exponentialverteilungen

$
  tp(phi_(k + 1) (x)) = tr(phi_k) * td(phi_1) (x) = integral_0^x tr(phi_k (t))
  td(phi_1 (x - t)) dif t = (a^(k+1))/(k!) e^(-a x) x^k
$

#{
  let k = 2
  let a = 4
  let x = 2
  let xs = lq.linspace(-.5, x + .5, num: 100)
  let xs1 = xs.filter(x1 => x1 < x)

  align(center, diagram2d(
    xaxis: (label: $t$, tick-distance: .5),
    yaxis: (label: $phi$, ticks: none),
    width: 15cm,
    height: 5cm,
    ..plot-fill(
      xs,
      xs.map(erlcdf(a, k)),
      stroke: colors.red,
      label: $phi_k (t)$,
    ),
    ..plot-fill(
      xs,
      xs.map(erlcdf(a, k + 1)),
      stroke: colors.purple,
      label: $phi_(k+1) (t)$,
    ),
    ..plot-fill(
      xs1,
      xs1.map(t => erlcdf(a, 1)(x - t)),
      stroke: colors.darkblue,
      label: $phi_1 (x - t)$,
    ),
    lq.place(2, -.5, $x$),
  ))
}

== Poisson-Verteilung

Gegeben gedächtnisloser Prozesse $T_i$ mit gleichem $a$, wie gross ist die
Wahrscheinlichkeit, dass in einem Intervall der Länge $l$ genau $k$ Prozesse
stattfinden?

$
  S_k = & T_1 +...+T_k \
  P(S_k <= x) = & F_k (x) && "Erlang-Verteilung" \
  P(S_k <= l and S_(k+1) > l) = & P({S_k <= l} without {S_(k+1) <= l}) \
  = & F_k (l) - F_(k+1) (l) \
  = & P_lambda (k) && "Poisson-Verteilung" \
  = & e^(- a l) (a l)^k/k! = e^(-lambda) lambda^k/k! \
  E(X) = & lambda \
  E(X^2) = & e^(-lambda) lambda (e^lambda + lambda e^lambda) \
  var(X) = & lambda \
$

#let diag-dist-discrete(xs, F, E, v) = {
  let mx = calc.max(..xs.map(F)) + .01
  let mn = calc.min(..xs.map(F))
  let unit = (mx - mn) / 10
  let xunit = (calc.max(..xs) - calc.min(..xs)) / 50

  align(center, diagram2d(
    width: 15cm,
    height: 6cm,
    xaxis: (ticks: none, label: $k$),
    yaxis: (ticks: none, label: $P(X=k)$),
    lq.bar(xs, xs.map(F), ..barstyle),
    lq.line((E, -unit * 2), (E, mx), stroke: colors.purple + 1.5pt),
    lq.place(E, mx + unit, tp[$E(X)$]),
    lq.line(
      (E - calc.sqrt(v), -unit),
      (E, -unit),
      tip: tiptoe.stealth,
      toe: tiptoe.stealth,
      stroke: colors.green,
    ),
    lq.line(
      (E - calc.sqrt(v), -unit),
      (E - calc.sqrt(v), mx),
      stroke: varstroke,
    ),
    lq.place(
      E - xunit,
      -unit * 2.5,
      $tg(sqrt(var(X)))$,
      align: right,
    ),
    lq.line(
      (E + calc.sqrt(v), -unit),
      (E, -unit),
      tip: tiptoe.stealth,
      toe: tiptoe.stealth,
      stroke: colors.green,
    ),
    lq.line(
      (E + calc.sqrt(v), -unit),
      (E + calc.sqrt(v), mx),
      stroke: varstroke,
    ),
    lq.place(
      E + xunit,
      -unit * 2.5,
      $tg(sqrt(var(X)))$,
      align: left,
    ),
  ))
}

#diag-dist-discrete(range(15), ..poisson(7.5))

#exbox(title: "London Bombing Raids")[
  #grid(
    columns: 2,
    [
      / Frage: Wurden $n = 538$ Bomben gezielt oder ziellos geschossen?
      / Methode: Zielgebiet in $N = 576$ gleich grosse Quadrate aufteilen, $X_k$
        Anzahl Quadrate mit genau $k$ Treffern.
      / Modell: Erwartete Trefferrate pro Feld: $lambda = n/N$
        $
          P(k "Treffer") = & P_lambda (k) \
                  E(X_k) = & N dot P_lambda (k)
        $
      Empirische Wahrscheinlichkeiten $n_k/N$ stimmen mit $P_lambda (k)$ überein
      $=>$ ziellose/zufällige Treffer.
    ],
    table(
      columns: 4,
      $k$, $P(X = k)$, $E(X_k)$, $n_k$,
      $0$, $0.39298$, $226.35$, $229$,
      $1$, $0.36704$, $211.42$, $211$,
      $2$, $0.17141$, $98.73$, $93$,
      $3$, $0.05337$, $30.74$, $35$,
      $4$, $0.01246$, $7.19$, $7$,
      $> 4$, $0.00274$, $1.58$, $1$,
    ),
  )
]

== Normalverteilung

Summe vieler kleiner Einflüsse, beispielsweise:
- Messwerte
- Wiederholte Experimente
- Verteilung der in einem Medium diffundierender Moleküle, die in
  einem Punkt konzentriert waren

$
  F(x) = & 1/(sqrt(2 pi) sigma) integral_(-oo)^x e^(-1/2 ((x - mu)/sigma)^2)
  dif t #h(5em) & E(X) = & mu
  #h(5em) & x_(1/2) = & mu \
  phi(x) = & 1/(sqrt(2 pi) sigma) e^((x - mu)^2/(2 sigma^2)) & E(X^2) = & sigma^2 + mu^2 & var(X) = & sigma^2 \
  sigma = & "Standardabweichung" \
$
$
  E(X) = & 1/(sqrt(2 pi sigma^2)) integral_(-oo)^(+oo) x e^(- (x - mu)^2/(2
  sigma^2)) dif x \
  var(X) = & 1/(sqrt(2 pi sigma^2)) integral_(-oo)^(+oo) (x - mu)^2 e^(- (x - mu)^2/(2 sigma^2)) dif x
$

#F-phi-diag(lq.linspace(0, 6, num: 100), ..normal(3, 1))

#exbox(todo[])

Das Maximum ist bei $x = mu$ und die Wendepunkte liegen bei $x = mu plus.minus
sigma$. Die Ableitungen liegen bei:
$
  phi'(x) = & 1/(sqrt(2 pi) sigma) e^((x - mu)^2/(2 sigma^2)) (-(x - mu)/(sigma^2)) \
  phi''(x) = & 1/(sqrt(2 pi) sigma) e^((x - mu)^2/(2 sigma^2)) 1/sigma^4 ((x - mu)^2-sigma^2) \
$

Die Wahrscheinlichkeitsdichte der Normalverteilung hat keine Stammfunktion in
geschlossener Form. Berechnungen sind jedoch möglich, numerisch mit dem Computer
oder Tabellen (@wertetabelle).

=== Typische Werte

Fast alle Realisierungen landen innerhalb
von diesen 3 Standardabweichungen

#{
  let xs = lq.linspace(-3, 3, num: 100)
  let m = 0
  let s = 1
  let pdf = normpdf(m, s)
  grid(
    columns: (1fr, 1fr, 1fr),
    ..(68, 95, 99.7)
      .enumerate()
      .map(((i, p)) => {
        let j = i + 1
        let xs1 = xs.filter(x => x > m - s * j and x < m + s * j)
        diagram2dnx(
          width: 6cm,
          height: 3cm,
          lq.plot(xs, xs.map(pdf), stroke: colors.darkblue, mark: none),
          lq.fill-between(
            xs1,
            xs1.map(pdf),
            y2: xs1.map(_ => 0),
            fill: colors-l.red.transparentize(50%),
            label: $#p%$,
          ),
          lq.place(m, -.05, $tp(mu)$),
          lq.place(m - s * j, -.05, $-#if j != 1 { j } sigma$),
          lq.place(m + s * j, -.05, $#if j != 1 { j } sigma$),
        )
      })
  )
}

=== Rechenregeln

/ Linearität: Ist $X tilde N(mu,sigma^2)$ mit $E(X) = mu$ und $var(X) = sigma^2$, dann ist $a X + b$ normalverteilt mit
  $
    E(a X + b) = a mu + b quad "und" quad var(a X + b) = a^2 sigma^2 space => sigma_X
    = a sigma
  $
/ Summensatz: Ist $X_1 tilde N(mu_1,sigma^2_1)$ und  $X_2 tilde
  N(mu_2,sigma^2_2)$, dann ist $X = X_1 +X_2$ normalverteilt mit $ E(X) = mu_1 +
  mu_2 quad "und" quad var(X) = sigma_1^2 + sigma_2^2 space => sigma_X =
  sqrt(sigma_1^2 + sigma_2^2) $

==== Summe Normalverteilter Zufallsvariablen

Sind $X_1, X_2, ..., X_n$ normalverteilte und unabhängige Zufallsvariablen mit
$E(X_i) = mu$ und $var(X_i) = sigma^2$ und $X = X_1 + X_2 + ... + X_n$,
dann gilt

$
  E(X) = & n mu \
  var(X) = & var(X_1 + ... + X_n) = var(X_1) + ... + var(X_n) = n sigma^2 \
  sigma_X = & sqrt(n sigma^2) quad && "Pythagoraische Addition" \
$

#exbox(todo[])

==== Durchschnitt Normalverteilter Zufallsvariablen

Sind $X_1, X_2, ..., X_n$ normalverteilte und unabhängige Zufallsvariablen mit
$E(X_i) = mu$ und $var(X_i) = sigma^2$ und $X = 1/n (X_1 + X_2 + ... + X_n)$,
dann gilt
$
     E(X) = & 1/n sum_(i=1)^n E(X_i) = (n mu)/n = mu = "Mittelwert" overline(X) \
   var(X) = & var(X_1/n + ... + X_n/n) = var(X_1)/n^2 + ... + var(X_n)/n^2 = (n
              sigma^2)/n^2 = sigma^2/n \
  sigma_X = & sqrt(sigma^2/n) = sigma/sqrt(n)
$

#exbox(todo[])

=== Standardnormalverteilung

/ Standardisierung: Sei $X ~ N(mu, sigma^2)$, dann ist $Z = (X - mu)/sigma$
  normalverteilt mit $E(Z) = 0$ und $var(Z) = 1$.

$Z$ heisst _Standardnormalverteilung_ mit
Verteilungsfunktion $Phi(z)$. $Phi(-z) = 1 - Phi(z)$

#exbox(todo[W8 S10])

Anhand der Wertetabelle (@wertetabelle), kann man nach Standardisierung die Werte
ablesen.

=== Parameter bestimmen

// $mu$ und $sigma$ kann man entweder durch schätzen bestimmen:
// $
//        hat(mu) = & E(X) = 1/n sum_(i=1)^n x_i \
//   hat(sigma)^2 = & E(X^2) - E(X)^2 = 1/n sum_(i=1)^n x_i^2 - (1/n sum_(i=1)^n x_i)^2 \
// $
// Schätzung $hat(sigma)^2$ ist nicht erwartungstreu (biased)
// - $hat(mu)$ und $hat(sigma)^2$ sind Zufallsvariablen
// - $hat(mu)$ und $hat(sigma)^2$ eingesetzt in Normalverteilung ist keine Normalverteilung (t-Verteilung)
//
// oder durch gegebene Wahrscheinlichkeit:
$
                            P(X <= x) = & p \
  P((X - mu)/sigma <= (x - mu)/sigma) = & p \
               P(Z <= (x - mu)/sigma) = & p \
                  Phi((x - mu)/sigma) = & p \
      tp(mu) + Phi^(-1) (p) tp(sigma) = & x \
$
Als zweiten Term kann man den Median nehmen, um die #tp[Unbekannten] aufzulösen:
$
               p = & 0.5 \
  Phi^(-1) (0.5) = & 0 => mu = x \
$

=== Zentraler Grenzwertsatz

Sind $X_1, X_2, ...$ identisch verteilte, unabhängige Zufallsvariablen mit
$E(X_i) = mu$ und $var(X_i) = sigma^2$, dann gilt
$
  S_n = & sum_(i=1)^n X_i space & => & E(S_n) = n mu quad & var(S_n) = & n sigma^2 \
  Z_n = & (S_n - n mu)/(sqrt(n) sigma) space & => & E(Z_n) = 0 quad & var(Z_n) = & 1
$

Für $n->oo$ strebt die Verteilung von $Z_n$ gegen die Standardnormalverteilung,
d.h.
$
  lim_(n->oo) P(Z_n <= z) = Phi(z)
$
$=>$ die Summe vieler vergleichbarer kleiner Einflüsse ist annähernd normalverteilt.

#todo[W8 S8,23]

==== Momenterzeugende Funktion

Ist $X$ eine Zufallsvariable, dann heisst die Funktion $ M_X (t) = E(e^(t X)) = sum_(k=0)^n t^k/k! E(X^k) = integral_(-oo)^oo e^(t x)
phi(x) dif x $ die momenterzeugende Funktion von $X$. Für sie gelten folgende Rechenregeln
$
       M_(X+Y) (t) = & M_X (t) M_Y (t) \
  M_(lambda X) (t) = & M_X (lambda t) \
$

== Warteschlange

#{
  let pn(c, p) = node(
    p,
    shape: user.with(
      stroke: c,
      fill: c.paint.lighten(50%),
      width: 4em,
      height: 4em,
    ),
    " ",
  )
  let gs = (paint: colors.green, dash: "dotted")
  let gpn = pn.with(gs)
  let ppn = pn.with((paint: colors.purple))
  let bpn = pn.with((paint: colors.darkblue))
  align(center, diagram(
    spacing: (2em, 1em),
    node((-3, 1), stroke: none, tg[Verteilung der\ Ankunftszeiten]),
    gpn((-1, 0)),
    edge((0, .9), "-|>", stroke: gs),
    gpn((-2, .25)),
    edge((0, 1), "-|>", stroke: gs),
    gpn((-2, 1.25)),
    edge((0, 1.1), "-|>", stroke: gs),
    gpn((-1, 2)),
    edge((0, 1.2), "-|>", stroke: gs),
    ppn((1, 1)),
    ppn((2, 1)),
    ppn((3, 1)),
    ppn((4, 1)),
    bpn((5, 1)),
    bpn((5, 2)),
    node((7, 2), stroke: none, height: 2em, box(
      height: 4em,
      td[*Server*\ Verteilung der\ Servicezeiten],
    )),

    edge(
      (.75, 0),
      (4.25, 0),
      "<|-|>",
      stroke: colors.purple,
      tp[*Warteschlange*\ Länge, Wartezeit],
    ),
    edge((0, 1.5), (6, 1.5)),
    edge((4.5, 1.5), (4.5, 2.5)),
  ))
}

=== Kendall-Notation

$ text(size: #1.5em, tg(A) \/ td(S) \/ td(m) comment(\/ B \/ K\/ S D)) $

/ A: #tg("Ankunftszeiten"). Beispiele:
  - $M$: "Markov", exponentialverteilt
  - $G$: Deterministisch (konstant)
  - $E_k$: Erlang
/ S: #td("Servicezeiten")
/ m: #td("Anzahl Server")
/ B: #tp[Kapazität]. Wieviele Anfragen in der Warteschlange stehen können. Default:
  $oo$
/ K: #tg[Populationsgrösse]. Default: $oo$
/ SD: #td[Servicedisziplin]. Default: $"FIFO"$

=== $M\/M\/1$-Warteschlange

#grid(
  columns: 2,
  [
    / Zustand $k$: repräsentiert $k$ Personen in der Warteschlange.

    / Übergang $k -> k+1$: ist eine Ankunft einer neuen Person (unabhängig von $k$) mit
      $M$: exponentialverteilt mit Rate $lambda$ (mittlere Ankunftsrate).

    / Übergang $k -> k-1$: ist die Erledigung einer Anfrage (unabhängig von $k$) mit
      $M$: exponentialverteilt mit Rate $mu$ (mittlere Behandlungsrate).

    / Wahrscheinlichkeitsverteilung: Vektor $p(t)$ mit Komponenten $p_k (t) =$
      Wahrscheinlichkeit für $k$ Anfragen im System zur Zeit $t$.

    #let clambda = $tp(lambda)$
    #let cmu = $ty(mu)$
    $
      p_0 (t + Delta t) = & & +& (1 - clambda Delta t&&) p_(k - 1)& (t)+& cmu Delta t p_1 &(t) \
      ... \
      p_(k-1) (t + Delta t) = & comment(
        lambda Delta t p_(k - 2) & (t) + & (1 - lambda Delta t
                                           - mu Delta t && )
      ) p_(k - 1) &(t)+ &cmu Delta t p_k &(t) \
      p_k (t + Delta t) = & comment(lambda Delta t p_(k - 1) & (t)+)& (1 - clambda Delta t
        - cmu Delta t&&) p_k &(t) comment(+ &mu Delta t p_(k+1) &(t)) \
      p_(k+1) (t + Delta t) = & clambda Delta t p_k & (t)+& comment(
        (1 - lambda Delta t
          - mu Delta t&&)
      ) p_(k+1) & (t) comment(+& mu Delta t p_(k+2) &(t)) \
    $
    $
      (dif p_k (t))/(dif t) = & clambda p_(k-1) (t) - (clambda + cmu) p_k (t) + cmu p_(k+1) (t) \
      (dif p (t))/(dif t) = & mat(
        -clambda, cmu, , , , ;
        clambda, -clambda -cmu, cmu, , , ;
        , clambda, -clambda -cmu, cmu, , ;
        , , clambda, -clambda -cmu, cmu, ;
        , , , dots.down, dots.down, dots.down;
      ) p(t) = Q p(t) \
    $
  ],
  {
    let ns = node.with(shape: circle, width: 1.5em, height: 1.5em)
    diagram(
      spacing: (2em, 2em),
      node((-1, 0), ty[idle], stroke: none),
      node((-1, 1), td[busy], stroke: none),
      node((-1, 2), tp[wait], stroke: none),
      node((-1, 3), tp[wait], stroke: none),
      node((-1, 4), tp[wait], stroke: none),

      ns((0, 0), fill: colors-l.yellow, $0$),
      edge("-|>", $lambda$, bend: 45deg, label-side: left),
      edge("<|-", $mu$, bend: -45deg, label-side: right),
      ns((0, 1), fill: colors-l.darkblue, $1$),
      edge("-|>", $lambda$, bend: 45deg, label-side: left),
      edge("<|-", $mu$, bend: -45deg, label-side: right),
      ns((0, 2), fill: colors-l.purple, $2$),
      edge("-|>", $lambda$, bend: 45deg, label-side: left),
      edge("<|-", $mu$, bend: -45deg, label-side: right),
      ns((0, 3), fill: colors-l.purple, $3$),
      edge("-|>", $lambda$, bend: 45deg, label-side: left),
      edge("<|-", $mu$, bend: -45deg, label-side: right),
      ns((0, 4), fill: colors-l.purple, $dots.v$),
    )
  },
)

== Stationäre Verteilung

Wenn gleich viele Leute kommen, wie die, die die Warteschlange verlassen.

$
  (dif p)/(dif t) = & Q p => "stationär:" Q p = 0 \
          rho.alt = & lambda/mu                   && = "Auslastung" \
              p_k = & rho.alt^k (1 - rho.alt) \
$

#grid(
  columns: (1fr, auto),
  [
    / Mittlere Anzahl Anfragen: $
        L = E(k) = sum_(k=0)^oo k dot p_k = rho.alt/(1 - rho.alt)
      $
    / Wahscheinlichkeit dafür, dass das System arbeitet: $
        P(k>0) = 1 - p_0 = rho.alt
      $
  ],
  {
    let xs = lq.linspace(0, .9)
    let ys = lq.linspace(0, 6)
    diagram2d(
      xaxis: (label: $rho.alt$, lim: (-.1, 1.1)),
      yaxis: (label: $L$),
      width: 5cm,
      lq.plot(xs, xs.map(x => x / (1 - x)), mark: none),
      lq.line((1, 0), (1, 9), stroke: colors.comment),
    )
  },

  [
    / Mittlere Queue-Länge: $
        L_Q = E(k - 1 | k > 1) = sum_(k=2)^oo (k - 1) dot p_k = rho.alt^2/(1 - rho.alt)
      $
    / Durchsatz des Systems: $ mu > lambda => "Durchsatz" = lambda $
    / Durchlaufzeit einer Anfrage: $ w = L dot 1/lambda = 1 / (mu - lambda) $
    / Mittlere Durchlaufzeit einer Anfrage: $
        w_Q = L_Q dot 1/lambda = rho.alt / (mu - lambda)
      $
    / Gesetz von Little: $ L = w dot lambda $
  ],
  {
    let xs = lq.linspace(0, .9)
    let ys = lq.linspace(0, 6)
    diagram2d(
      xaxis: (label: $rho.alt$, lim: (-.1, 1.1)),
      yaxis: (label: $L_Q$),
      width: 5cm,
      lq.plot(xs, xs.map(x => x * x / (1 - x)), mark: none),
      lq.line((1, 0), (1, 8.1), stroke: colors.comment),
    )
  },
)

== Binomialverteilung

Zufallsexperiment mit zwei möglichen Ausgängen $A$ oder $overline(A)$,
Wahrscheinlichkeit $p = P(A)$.

$X =$ Anzahl Eintritte von $A$ in $n$ unabhängigen Durchführungen.

$
  X tilde "Bi"(n, p) space => space P(X=k) = & binom(n, k) p^k (1
                                                 - p)^(n-k) \
                                           = & "Anzahl Auswahlen" dot P(k "Eintritte von" A) dot P(n - k "Eintritte von"
                                                 overline(A)) \
                                    E(X_i) = & p \
                                  var(X_i) = & p(1-p) \
                                      E(X) = & sum_(i=1)^n E(X_i) =n p \
                                    var(X) = & sum_(i=1)^n var(X_i) =n p (1 - p) \
$

#diag-dist-discrete(range(15), ..binomial(14, .5))

#exbox(
  title: [Wie gross ist die Wahrscheinlichkeit, dass bei $10$ Würfen eines
    fairen Würfels $7$ mal die $5$ kommt?],
  $
           p = & P("Augenzahl" 5) = 1/6 \
    P(X = 7) = & binom(10, 7) 1/6^7 (5/6)^3 = 0.000248
  $,
)

=== Berechnungsprobleme

Ein Computer kann die Binomialverteilung bei sehr grossen oder sehr kleinen
Zahlen nicht berechnen. Deswegen brauchen wir eine Approximationsformel, die
leichter zu berechnen ist.

/ $p^k (1 - p)^(n - k)$ zu klein: `double`-Unterlauf: $p^k=0$ für grosse $k$
/ $binom(n, k)$ zu gross: `double`-Überlauf für $n>142$

=== Normalapproximation

#table(
  columns: (1fr, 1fr),
  [Binomialverteilung], [Normalverteilung],
  [$X =$ Anzahl Erfolge bei $n$ Versuchen mit Wahrscheinlichkeit $p$],
  [$Y$ normalverteilt mit Parametern $mu$ und $sigma$],

  $
      E(X)= & n p \
    var(X)= & n p (1 - p) \
  $,
  $
      E(Y)= & mu \
    var(Y)= & sigma^2 \
  $,
)

// #todo[W9A S6 diagram]
// #{
//   let n = 8
//   let p = .6
//   let (_, fnn, _, _) = normal(n * p, calc.sqrt(n * p * (1 - p)))
//   let (fnb, _, _) = binomial(n, p)
//   let xsn = lq.linspace(0, n)
//   let xsb = range(n)
//   diagram2d(
//     lq.plot(xsn, xsn.map(fnn), mark: none),
//     lq.plot(xsb, xsb.map(fnb), mark: none),
//   )
// }

Approximation: $X$ ist die Summe von $n$ 0-1-Einflüssen $=>$ approximativ
normalverteilt (laut dem zentralen Grenzwertsatz) mit $mu = n p$ und $sigma^2 =
n p (1 - p)$.

$ => (X - mu)/sigma = (X - n p)/sqrt(n p(1 - p)) $ angenähert
standardnormalverteilt.

#{
  let n = 10
  let p = .5
  let xsb = range(n + 1)
  let (fnb, _, _) = binomial(n, p)
  let xsn = lq.linspace(0, n)
  let (fnn, _, _, _) = normal(n * p, calc.sqrt(n * p * (1 - p)))
  align(center, diagram2d(
    width: 15cm,
    xlabel: $x$,
    ylabel: $P$,
    lq.bar(xsb, xsb.map(fnb), ..barstyle, label: $P(X=k)$),
    lq.plot(xsn, xsn.map(fnn), mark: none, label: $phi(x)$),
  ))
}

==== Standardisierung

#{
  show "a": tg
  show "X": tg
  show "b": tg
  $
    P(a < X <= b) = & P((a-n p)/sqrt(n p(1-p)) < (X-n p)/sqrt(n p(1-p)) <= (b-n p)/sqrt(n p(1-p))) \
    = & Phi((b-n p)/sqrt(n p(1-p))) - Phi((a-n p)/sqrt(n p(1-p))) \
  $
}

Für $a,b in ZZ$ (de Moivre und Laplace):
Falls man eine genauere approximierung möchte, sollte man $tr(1/2)$ hinzuaddieren
oder abziehen (je nach dem ob #ty[inklusive] Grenze oder #to[nicht]).

#{
  show "a": tg
  show "X": tg
  show "b": tg
  $
    P(a < X <= b) = & Phi((b tr(+1/2) -n p)/sqrt(n p(1-p))) - Phi((a tr(+1/2)-n p)/sqrt(n p(1-p))) \
  $
}

#{
  let n = 10
  let p = .5
  let xsb = range(n + 1)
  let (fnb, _, _) = binomial(n, p)
  let xsn = lq.linspace(0, n)
  let (fnn, _, _, _) = normal(n * p, calc.sqrt(n * p * (1 - p)))
  align(center, diagram2d(
    width: 15cm,
    xlabel: $x$,
    ylabel: $P$,
    lq.bar(xsb, xsb.map(fnb), ..barstyle, label: $P(X=k)$),
    lq.plot(xsn, xsn.map(fnn), mark: none, label: $phi(x)$),
    ..xsb
      .map(x => {
        let xa = x - .5
        let xb = x + .5
        let (ca, cb) = if x > 5 {
          (colors-l.orange, colors-l.yellow)
        } else {
          (colors-l.yellow, colors-l.orange)
        }
        (
          lq.fill-between(
            (xa, x),
            (xa, x).map(fnn),
            y2: (xa, x).map(_ => fnb(x)),
            fill: ca,
          ),
          lq.fill-between(
            (x, xb),
            (x, xb).map(fnn),
            y2: (x, xb).map(_ => fnb(x)),
            fill: cb,
          ),
          lq.line((xa, 0), (xa, calc.max(fnb(x), .1)), stroke: (
            paint: colors.red,
            dash: "dashed",
          )),
          lq.line((xb, 0), (xb, calc.max(fnb(x), .1)), stroke: (
            paint: colors.red,
            dash: "dashed",
          )),
          lq.line((x, 0), (x, calc.max(fnb(x), .1)), stroke: (
            paint: colors.red,
            dash: "dotted",
          )),
          lq.line((xa, .1), (x, .1), stroke: colors.red, toe: tiptoe.stealth),
          lq.line((x, .1), (xb, .1), stroke: colors.red, tip: tiptoe.stealth),
        )
      })
      .join(),
  ))
}

#exbox(
  title: [
    Wie gross ist die Wahrscheinlichkeit, bei $600$ Würfen eines fairen Würfels weniger als
    $90$ oder mehr als $110$ Sechser zu werfen ($A$)?
  ],
  [
    $
             n = & 600 \
             p = & 1/6 \
             X = & "Anzahl Sechser" tilde "Bi"(600, 1/6) \
          E(X) = & n dot p \
        var(X) = & n dot p dot (1 - p) \
      1 - P(A) = & P(90<=X<=110) = sum_(k=90)^110 binom(600, k)
                   (1/6)^k (5/6)^(600-k) = 0.7501249 \
    $
    Normalapproximation:
    $
      P(89.5<=X<=110.5) = Phi((110.5 - mu)/sigma) - Phi((89.5 - mu)/sigma) = 0.7499456
    $
  ],
)

=== Approximation für seltene Ereignisse

$
  P(X=k) = binom(n, k) p^k (1 - p)^(n-k) quad =^(n -> oo) quad
  P_lambda (k) = e^(-lambda) lambda^k/k! quad => p -> 0
$

#tr[
  Falls an der Prüfung "selten" steht, *muss* mit der Poisson-Verteilung
  approximiert werden.
]

#exbox(todo[E9/W9A S14])

== Hypergeometrische Verteilung

Von $N$ Objekten sind $M$ markiert. Daraus werden $n$ Objekte zufällig ausgewählt.

$X =$ Anzahl markierte Objekte unter den zufällig ausgewählten.

$
  X tilde "H"(N, M, n) space => space P(X = m) = & (binom(M, m)
  binom(N - M, n - m))/binom(N, n) = h(m|N;M;n) \
  = & (binom("Alle Ereignisse" top, "Stichprobenereignisse" top)
  binom("Alle Ereignisse" bot, "Stichprobenereignisse" bot))/
  binom("Alle Ereignisse", "Stichprobenereignisse") \
  E(X) = & n M/N \
  var(X) = & n M/N (1 - M/N) (N-n)/(N-1) \
$

#diag-dist-discrete(range(15), ..hypergeometric(50, 12, 30))

#exbox(
  title: [
    In einer Kiste mit $20$ Äpfeln sind $5$ wurmstichig. Wie gross ist die
    Wahrscheinlichkeit, in einer Stichprobe von $8$ Äpfeln $2$ wurmstichige zu finden?
  ],
  grid(
    columns: (1fr, 1fr),
    align: horizon,
    $
      N = & 20 \
      M = & 5 \
      n = & 8 \
      m = & 2
    $,
    $
      P(X=2) = & (binom(5, 2) binom(15, 6))/binom(20, 8) = 0.3973
    $,
  ),
)

#grid(
  columns: (1fr, 1fr),
  align: center,
  $
         tr(n) "aus" N "auswählen" = & binom(N, tr(n)) \
         td(m) "Treffer aus" td(M) = & binom(td(M), td(m)) \
    n - m "Nichttreffer aus" N - M = & binom(N - M, n - m) \
  $,
  canvas(length: 2.5cm, {
    import cetz.draw: *
    let (a, b, c) = ((0, 0), (0, 2), (1.75, 1))
    let (d, e, f) = ((0, 0.5), (0, 1.5), (1, 1))
    scale(y: 50%)

    circle-through(a, b, c, name: "c")
    circle-through(d, e, f, name: "d", fill: colors-l.red)
    line(a, b, name: "e")

    boolean(
      "c",
      {
        boolean(
          "d",
          { line(e, b, (0, 3), (3, 3), (3, -3), a, d, close: true) },
          op: "union",
        )
      },
      op: "difference",
      fill: colors-l.darkblue,
    )
    content((-.4, 1), td[*$M$*])
    content((-.1, 1), td[*$m$*])
    content((.5, 1.8), tr[*$n$*])
    content((.5, 1), [*$n - m$*])
    content((1.4, 1), [*$N - M$*])
    content((1.4, 2.1), [*$N$*])
  }),
)

#todo[W9B S3 Symmetrie W9S 14:00]

/ Normierung: $
    sum_(k=0)^n (binom(M, k) binom(
      N -M, n
      -k
    ))/binom(N, n) = & 1
  $
/ Binomialkoeffizient: $
    binom(M, k) = & M/k binom(M-1, k-1) \
  $

=== Hypergeometrische Reihe

/ Geometrische Reihe: $
    sum_(k=0)^oo a_k = & sum_(k=0)^oo a q^k \
         a_(k+1)/a_k = & (a q^(k+1))/(a q^k) = q
  $

$sum a_k z^k$ heisst _hypergeometrisch_, wenn $ a_(k+1)/a_k = & p(k)/q(k), quad p(k), q(k) in RR[k] $ eine rationale Funktion von $k$ ist.

/ Erzeugende Funktion: $
    F(z) = & sum_(k=0)^n (binom(M, k) binom(
               N -M, n
               -k
             ))/binom(N, n) z^k \
  $

/ Pochhammer-Symbol: $
          (a)_k = & a dot (a+1) dot (a+2) dot ... dot (a+k-1) \
          (1)_k = & k! \
    binom(n, k) = & (n - k + 1)_k/(1)_k
  $

#let h2F1 = $attach(F, bl: 2, br: 1)$

=== Hypergeometrische Funktion #h2F1

$
  h2F1 (a,b;c;z) = sum_(k=0)^oo ((a)_k (b)_k)/(c)_k z^k/k!
$
/ Quotient: $
    ((a)_(k+1) (b)_(k+1))/((c)_(k+1) (k+1)!) ((c)_k k!)/((a)_k (b)_k)
    = & ((a+k) (b+k))/((c+k) (k+1))
        = ((-M + k) (-n + k))/((N - M - n + k + 1) (k+1))
  $
/ Erzeugende Funktion: $
    sum_(k=0)^n h(k|M;n;M)z^k = & h2F1 (-M, -n; N - M - n + 1; z)
  $
#exbox[
  $
         1/(1-z) = & h2F1 (1,1;1;z) \
     (1+z)^alpha = & h2F1 (-alpha,1;1;-z) \
    1/z log(1+z) = & h2F1 (1,1;2;-z) \
  $
]

== Potenzgesetze

Für skaleninvariante Prozesse, gegeben Parameter $alpha$ und $x_min$

$
  F(x) = & cases(0 & x < x_min, 1 - (x/x_min)^(1 - alpha) quad &x >= x_min)
  & x_(1/2) = & 2^(1/(alpha-1)) x_min quad &alpha > 1 \
  phi(x) = & cases(0 & x < x_min, (alpha - 1)/x_min (x/x_min)^(- alpha) quad &x >= x_min)
  & E(X) = & (alpha-1)/(alpha-2) x_min quad &alpha > 2 \
  var(X) = & ((alpha - 1)/(alpha - 3) - ((alpha - 1)/(alpha - 2))^2) x^2_min quad alpha > 3
  #h(5em) & E(X^2) = & (alpha - 1)/(alpha - 3) x_min^2 &quad alpha > 3
$

#{
  let min = 1
  let max = 4
  F-phi-diag(lq.linspace(min, max, num: 100), ..power-law(max, min), xlim: (
    0,
    max,
  ))
}

$x_min =$ untere Grenze des Bereichs, in dem das Potenzgesetz gilt.

$alpha =$ wie schnell die Häufigkeit großer Werte abnimmt. Je größer
$alpha$, desto steiler fällt die Dichte und desto seltener sind sehr große Werte.

=== Skaleninvariante Prozesse

/ Skaleninvarianz: Form von $phi(x)$ ändert sich nicht wenn $x$ mit $b$ skaliert
  wird: $ phi(b x) = g(b) phi(x) $ für $x>x_min$ (bei kleineren Werten können
  andere Effekte dominieren).
Der Faktor $g(b)$ heisst _Skalierungsfaktor_ oder _Renormierung_.

Anwendungen: Städte und Bewohner, Tierarten und ihre Häufigkeit, Mondkrater und Durchmesser,
Bücher und Bestseller, Namen und Häufigkeit

=== 80/20-Regel

Auch Pareto-Effekt genannt, besagt, dass ein großer Anteil eines Gesamtwerts auf
einen vergleichsweise kleinen Anteil der Fälle entfallen kann. (Faustregel:
$W(x)=80%$ der Ergebnisse werden mit $P(x)=20%$ des Gesamtaufwandes erreicht)

#grid(
  columns: (1fr, auto),
  $
      P(x) = & "Anteil der Werte" > x \
           = & 1 - P(X <= x) = 1 - F(x) \
           = & integral_x^oo phi(xi) dif xi \
           = & cases(
                 1 & x < x_min,
                 (x/x_min)^(1-alpha) quad & x >= x_min
               ) \
      W(x) = & "Anteil an kumuliertem Wert" \
           = & (integral_x^oo xi phi(xi) dif xi)/(E(X)) \
           = & P(x)^((alpha-2)/(alpha-1)) = P(x)^lambda \
     alpha = & (lambda - 2)/(lambda - 1) \
    lambda = & (ln(W))/(ln(P)) \
  $,
  {
    let xmin = 1
    let a = 4
    let x = 2
    let xs = lq.linspace(xmin, a, num: 100)
    let xpos = xs.position(n => n >= x)
    let xs2 = xs.slice(xpos)
    // let (F, p, E, v) = power-law(a, xmin)
    let P = n => calc.pow(n, -3)
    let W = n => calc.pow(n, -2)
    let diag = i => {
      let yl = if i { $xi phi(xi)$ } else { $phi$ }
      diagram2dnx(
        width: 8cm,
        yaxis: (
          // lim: (0, 2),
          label: yl,
        ),
        xaxis: (
          lim: (0, a - 1),
          ticks: ((xmin, $x_min$), (x, $x$)),
          subticks: none,
          label: $xi$,
        ),
        lq.fill-between(
          xs,
          xs.map(P),
          y2: xs.map(_ => 0),
          fill: colors-l.darkblue.transparentize(50%),
        ),
        ..(
          if not i {
            (
              lq.plot(xs, xs.map(P), mark: none, stroke: colors.darkblue),
              lq.fill-between(
                xs2,
                xs2.map(P),
                y2: xs2.map(_ => 0),
                fill: colors-l.darkblue,
                label: $ P(x) = integral_x^oo #yl dif xi $,
              ),
            )
          } else {
            (
              lq.plot(xs, xs.map(W), mark: none, stroke: colors.purple),
              lq.fill-between(
                xs,
                xs.map(W),
                y2: xs.map(_ => 0),
                fill: colors-l.purple.transparentize(50%),
                label: $ E(X) $,
              ),
              lq.fill-between(
                xs2,
                xs2.map(W),
                y2: xs2.map(_ => 0),
                fill: colors-l.purple,
                label: $ integral_x^oo #yl dif xi $,
              ),
            )
          }
        ),
      )
    }
    diag(false)
    [\ ]
    diag(true)
  },
)

Je kleiner $lambda$, desto langsamer sinkt $W$, wenn $P$ kleiner wird. Der
Gesamtwert ist dann stärker auf wenige große Werte konzentriert.

#{
  xs = lq.linspace(0, 1, num: 100)
  let afn = a => x => calc.pow(x, (a - 2) / (a - 1))
  align(center, diagram2d(
    width: 8cm,
    height: 8cm,
    xlabel: $P(x)$,
    ylabel: $W(x)$,
    legend: (position: horizon + right),
    ..(2.01, 2.161, 2.6, 3.6).map(a => lq.plot(
      xs,
      xs.map(afn(a)),
      mark: none,
      label: $alpha = #a$,
    )),
  ))
}

#exbox(title: [Die 1%-Topverdiener in Amerika besitzen 40% des Vermögens], [
  Berechne den zugehörigen Exponenten $alpha$:
  $
      P(x) = & 0.01, quad W(x) = 0.4 \
    lambda = & ln(.4)/ln(0.01) approx 0.1989700043 \
     alpha = & (lambda - 2)/(lambda - 1) approx (0.1989700043 - 2)/(0.1989700043 - 1)
               approx 2.248392701 \
  $
  Welchen Anteil am Volksvermögens haben diejenigen, welche weniger als das Median-Vermögen
  haben?
  $
                P(x) = & 0.5 = 50% "Topverdiener" \
                W(x) = & P(x)^lambda approx 0.5^0.1989700043 approx 0.8711723049 \
    1 - 0.8711723049 = & 0.1288276951 => "Weniger als" 13%
  $
  Die unteren 80% der Amerikaner haben nur 7% des Volksvermögens. Auf welchen
  Exponenten lässt dies schliessen?
  $
      P(x) = & 0.2, quad W(x) = 0.93 \
    lambda = & ln(0.93)/ln(0.2) approx 0.04509070668 \
     alpha = & (0.04509070668 - 2)/(0.04509070668 - 1) approx 2.047219885 \
  $
  $=>$ Ungleichheit scheint noch grösser zu sein als beim ersten Resultat
])

= Schätzen

#todo[put into appropriate section

  Wie löst man eine WrStat-Aufgabe?
  #table(
    columns: (1fr, 1fr),
    [Welche Zufallsgrössen liegen vor?], [Messwerte, Zufallszahlen,Wartezeiten],
    [Welche Art von Zufallsprozess erzeugt die Zufallsgrösse?],
    [
      - Gedächtnislos: Exponentialverteilung
      - Summe kleiner Einflüsse: Normalverteilung
    ],

    [Welche Parameterwerte müssen verwendet werden? $->$ Schätzen],
    [
      - Exponentialverteilung: $a$
      - Normalverteilung: $mu,sigma$
      - Binomialverteilung: $p,n$
    ],

    [Wahrscheinlichkeiten berechnen], [$F(x), phi(x)$],
  )
]

== Schätzproblem

// Wie bestimmt man Parameter einer Verteilung aus gegebenen Daten?
// - Schätzung von $mu$ einer Normalverteilung
// - Schätzung von $sigma^2$ einer Normalverteilung
// - Schätzung von $lambda$ einer Poissonverteilung
// - Schätzung von $p$ einer Binomialverteilung
// Allgemeiner Parameter $theta.alt: hat(theta.alt) (x_i, ..., x_n)$

Sei $X$ eine Zufallsvariable mit Verteilung $phi(x, theta.alt)$ und
Beobachtungen $x_i, ..., x_n$. Finde eine möglichst gute Schätzung
$hat(theta.alt) (x_i, ..., x_n)$, die folgende Eigenschaften aufweisen soll:

/ Konsistent: Korrekt für genügend grosse Stichproben
  $ lim_(n->oo) hat(theta.alt) (x_1, ... , x_n) = theta.alt $
/ Erwartungstreu: Im Mittel korrekt selbst für kleine Stichproben
  $ E(hat(theta.alt) (X_1, ... , X_n)) = theta.alt $

=== Konsistente Schätzer

Der Mittelwert der Stichprobe ist ein konsistenter Schätzer, denn nach Bernoulllis Gesetz der
grossen Zahlen gilt
$ lim_(n->oo) (X_1 + ... + X_n)/n = E(X) $

Der Stichprobenmittelwert ist ein konsistenter und erwartungstreuer Schätzer:
/ Stichprobenmittelwert: Der Schätzer $ minus(X) = (X_1 + ... + X_n)/n $ heisst der Stichprobenmittelwert der Stichprobe $X_1, ..., X_n$

=== Erwartungstreue Schätzer

Die Stichprobenvarianz ist ein erwartungstreuer Schätzer für die Varianz einer
Zufallsvariable.

/ Stichprobenvarianz: $
    S^2 = 1/(n - 1) sum_(i=1)^n (X_i - minus(X))^2
  $

=== Maximum Likelihood Prinzip

Gegeben einer Verteilung mit Wahrscheinlichkeitsdichte $phi(x, theta.alt)$ und
Stichprobe $x_1, ... , x_n$ ist die

/ Likelihood-Funktion: Wahrscheinlichkeit für die Werte $x_i$ $ L(theta.alt,x_1,...,x_n) = phi(theta.alt, x_1) dot phi(theta.alt, x_2) dot ...
  dot phi(theta.alt, x_n) $

Der _Maximum-Likelihood-Schätzer_ $hat(theta.alt) (x_i, ..., x_n)$ maximiert $L(theta.alt,x_1,...,x_n)$.
Die Idee ist $theta.alt$ so zu wählen, dass die Messungen $x_i$ am wahrscheinlichsten sind.
$ hat(theta.alt) = argmax_theta.alt L(theta.alt, x_1, ..., x_n) $

=== Beispiele von Schätzern

/ Länge eines Intervalls:
  Ist $X_i$ eine Stichprobe einer auf dem Intervall $[0, theta.alt]$ gleichverteilten Zufallsvariable
  $X$, dann ist
  $
    theta.alt(X_1, ..., X_n) = (n + 1)/n max(X_1, ..., X_n)
  $
  ein erwartungstreuer Schätzer für die Intervalllänge $theta.alt$.
/ Poissonverteilung: Ein erwartungstreuer Schätzer für den Parameter $lambda$
  einer Poissonverteilung ist $ lambda(k_1, ..., k_n) = 1/n sum_(i=1)^n k_i $
/ Binomialverteilung: Ein erwartungstreuer Schätzer für die Wahrscheinlichkeit einer Binomialverteilung
  $"Bin"(m, k, p)$ ist $1/m minus(X)$.
/ Normalverteilung: Der Stichprobenmittelwert ist der Maximum-Likelihood-Schätzer für den
  Erwartungswert einer normalverteilten Zufallsvariable
  $mu = 1/n sum_(i=1)^n x_i$.
/ Bernoulli-Experiment:
  Der Stichprobenmittelwert ist der Maximum-Likelihood-Schätzer für die
  Wahrscheinlichkeit $p$ eines positiven Ausgangs eines Bernoulliexperimentes.
  $p = K/n$

// #todo[script S149..150]

// #exbox(todo[W10A S6,8])

// #todo[W10A S12..]

// == Schätzung von $b$ einer Gleichverteilung auf $[0,b]$
//
// Sei $X$ gleichverteilt auf $[0,b]$ und $X_1, ..., X_n$ eine Stichprobe, schätze
// $b$.
//
// / Maximum Likelihood: Maximum: das kleinste $b$ mit $>= X_i forall i$ $ L(b, x_1, ..., x_n) = cases(1/b^n quad &x_i < b forall i, 0 quad &"sonst") $
// / Schätzer: $ hat(b) = hat(b) (X_1, ..., X_n) = max_(1<=i<=n) X_i $
//   erwartungstreuer Schätzer: $ hat(b) = (n+1)/n max_(1<=i<=n) X_i $
// / Verteilung der Schätzwerte: $
//       F_(max_(1<=i<=n) X_i) (x) = & F_X (x)^n \
//     phi_(max_(1<=i<=n) X_i) (x) = & n phi_X (x) F_X (x)^(n-1) \
//                                 = & cases(n/b (x/b)^(n-1) quad & x <= b, 0 & "sonst")
//   $
// / Erwartungswert: #todo[W10A S11]

== Konfidenzintervall

Ein Intervall $[theta.alt_−, theta.alt_+]$ heisst _Konfidenzintervall_ zum
_(Vetrauens-)Niveau_ $1-a$, wenn der wahre Wert des Parameters $theta.alt$ mit
Wahrscheinlichkeit höchstens $alpha$ ausserhalb des Intervalls liegt.

#{
  let xs = lq.linspace(0, 6, num: 100)
  let (F, p, E, v) = normal(3, 1)
  let tn = 15
  let tp = 85
  let xs2 = xs.slice(tn, tp + 1)
  align(center, diagram2dnx(
    xaxis: (
      label: $theta.alt$,
      ticks: ((xs.at(tn), $theta.alt_-$), (xs.at(tp), $theta.alt_+$)),
      subticks: none,
    ),
    ylabel: $phi(theta.alt)$,
    lq.plot(xs, xs.map(F), mark: none, stroke: colors.darkblue),
    lq.fill-between(
      xs2,
      xs2.map(F),
      y2: xs2.map(_ => 0),
      fill: colors-l.darkblue.transparentize(50%),
      label: $1 - alpha$,
    ),
  ))
}

+ Finde Verteilung von $hat(theta.alt)$: Wahrscheinlichkeitsdichte $phi(theta.alt)$ und Verteilungsfunktion $F_theta.alt$
+ Finde $theta.alt$-Werte so, dass $1 − alpha = F(theta.alt_+) - F(theta.alt_-)$

#exbox(todo[W10A S18,20])

#exbox(title: "Normalverteilung mit bekannter Varianz")[
  Gegeben: Stichporbenmittelwert $minus(X)$, $sigma$, $X$ normalverteilt \
  Gesucht: Konfidenzintervall, $mu$ \

  + Standardabweichung/Standardfehler: $sigma/sqrt(n)$
  + Standardisierung: $ Z = (minus(X) - mu)/(sigma/sqrt(n)) $
  + Signifikanzniveau: $ P(mu + sigma/sqrt(n) x_- <= minus(X) <= mu + sigma/sqrt(n) x_+) = 1 - alpha $
  + Konfidenzintervall: $ [minus(X) + sigma/sqrt(n) x_-, minus(X) + sigma/sqrt(n) x_+] $
  + $x_-, x_+$ Aus @quantile-norm ablesen
]

#exbox(title: "Normalverteilung mit unbekannter Varianz")[
  Gegeben: Stichporbenmittelwert $minus(X)$, $X$ normalverteilt \
  Gesucht: Konfidenzintervall, $mu$, $sigma$ \

  + $sigma$ durch Stichprobenstandardabweichung $S$ ersetzen
  + Standardisierung: $ Z = (minus(X) - mu)/(S/sqrt(n)) $
  + Signifikanzniveau: $ P(mu + sigma/sqrt(n) x_- <= minus(X) <= mu + sigma/sqrt(n) x_+) = 1 - alpha $
  + Konfidenzintervall: $ [minus(X) + S/sqrt(n) t_-, minus(X) + S/sqrt(n) t_+] $
  + $t_-, t_+$ Aus @ttabelle ablesen

  Ist $Z$ eine standardnormalverteilte Zufallsvariable und $V$ ein $chi^2_k$,
  dann heisst die Verteilung von $ t = Z/sqrt(V/k) $ die $t$-Verteilung mit
  $k$ Freiheitsgraden.
]

// #todo[script S154,155]

= Hypothesentest

#todo[script S158..170]

Grundsätzliche Testmethode:
+ Nullhypothese $H_0$ formulieren
+ Messgrösse bestimmen, mit der $H_0$ getestet werden kann (Teststatistik)
+ Verteilung der Messgrösse ermitteln
+ Parameter der Verteilung schätzen
+ Kritischen Wert für die Testgrösse bestimmen, der nur mit Wahrscheinlichkeit
  $alpha$ überschritten wird.
+ Ist die Messgrösse im vorliegenden Experiment "unwahrscheinlich gross"? $=> H_0$ verwerfen

Vorgehen Hypothesentest:
+ Nullhypothese $H_0$ und Alternativhypothese $H_1$
+ Testgrösse und Verteilung unter der Annahme der Nullhypothese
+ Wahl des Signifikanzniveaus $alpha$
+ Kritischer Wert für Testgrösse, die nur mit Wahrscheinlichkeit $alpha$ erreicht wird
+ Kritischer Wert erreicht $=>$ Nullhypothese $H_0$ verwerfen

Einschränkungen:
- Alternative muss die Negation der Nullhypothese sein (Fehschluss des falschen Dilemmas)
- Es kann viele Möglichkeiten der Widerlegung der Nullhypothese geben
- Wenn ein Test scheitert, heisst das nicht, dass die Nullhypothese wahr ist, sondern nur, dass sie noch nicht widerlegt werden konnte

#exbox(title: "Wirkung eines Medikaments", [
  / Fragestellung: Hilft das neue Medikament dem Patienten, schneller gesund zu werden?
  / Nullhypothese $H_0$: Das neue Medikament hat keine Wirkung, es ist kein Unterschied feststellbar.
  / Alternativhypothese $H_1$: Das neue Medikament hat eine Wirkung. (beantwortet die Frage nicht!)
  / Nullhypothese $H'_0$: Es ist kein Unterschied in der Genesungszeit zwischen Medikament und Placebo feststellbar
  / Alternativhypothese $H'_1$: Die Genesungszeit zwischen Medikament und Placebo ist verschieden
])

== Fehlerarten

+ Nullhypothese verworfen, obwohl wahr (zufallsbedingt unwahrscheinlicher Wert der Teststatistik, falsch positives Ergebnis)
+ Nullhypothese nicht verworfen, obwohl falsch (falsch negatives Ergebnis)
Fehler 1. Art tritt mit Wahrscheinlichkeit $alpha$ auf. Übliche Werte: \
$alpha = 0.05 =>$ "signifikant" \
$alpha < 0.01 =>$ "hoch signifikant"

#exbox(title: "Normalverteilung: Faire Münzen", [
  + $H_0$: im Umlauf befindliche Münzen sind fair $p=0.5$
  + Messgrösse: Häufigkeit $X$ von Kopf in einer Stichprobe von $n=100$ Würfen
  + Verteilung: Binomialverteilung, approximiert mit Normalverteilung mit $mu =
    n p = 50$ und Varianz $sigma^2 = n p (1 - p) = n/4 = 25$
  + Schätzen nicht notwendig
  + Kritischer Wert $ alpha = P(abs(X-mu) > x_"krit") = 1 - P(-x_"krit"/sigma < (X - mu)/sigma <=
      x_"krit"/sigma) = 2 Phi(x_"krit"/sigma) - 1 $
  + $H_0$ verwerfen falls $abs(X - n p) > x_"krit"$
  Mit einem Signifikanzniveau von $alpha = 0.05$ wäre laut @quantile-norm
  bei einem zweiseitigen Test mit $0.025$
  Wahrscheinlichkeit in den beiden Randbereichen
  $x_"krit" = 1.96 dot sigma = 1.96 dot 5 = 9.8$, also verwerfen wir $H_0$,
  falls $X <= 40 or X >= 60$.
])

#exbox(title: "Binomialverteilung: Ausschuss", [
  + $H_0$: Ausschuss tritt mit Wahrscheinlichkeit $<= p = 0.02$ auf
  + Messgrösse: Anzahl $X$ fehlerhafte Teile in einer Stichprobe von $n = 200$ Teilen
  + Verteilung: $X$ ist binomialverteilt mit Parametern $p$ und $n$
  + Schätzen: nicht nötig, da $p$ und $n$ bekannt
  + Kritischer Wert: $ alpha = P(X > x_"krit") approx 1 - P((X - n p)/sqrt(n p (1 - n p)) <=
      (x_"krit" - n p)/sqrt(n p (1 - n p))) = 1 - Phi(
      (x_"krit" - n p)/sqrt(
        n p (1 -
          n p)
      )
    ) $
  + Falls $X > x_"krit"$ Stichprobe verwerfen
  Mit $alpha = 0.05$ und @quantile-norm ergibt sich $x_"krit" = n p + 1.645 sqrt(n p (1 - p)) = 4 +
  1.645 sqrt(3.92) approx 7.26$, also verwerfen wir $H_0$, falls $X >= 8$
])

== $t$-Test

Die $t$-Verteilung wird verwendet, wenn man die Varianz einer Normalverteilung
schäzt: $ T = (minus(X) - mu)/(S/sqrt(n)) $

/ Nullhypothese: Die Stichproben $X_1, ... , X_n$ und $Y_1, ... , Y_m$ mit gleicher Varianz haben den gleichen Erwartungswert.
/ Teststatistik: ist $t$-verteilt mit $m + n - 2$ Freiheitsgraden $ t = (overline(X) - overline(Y))/sqrt((n-1) S^2_X + (m-1) S^2_Y) sqrt((n m (n + m - 2))/(n + m)) $

Schätzen der Varianz:
$
  overline(X) = & (X_1 + ... + X_n)/n quad & S^2_X = & 1/(n-1) sum_(i=1)^n (X_i - overline(X))^2 \
  overline(Y) = & (Y_1 + ... + Y_m)/m quad & S^2_Y = & 1/(m-1) sum_(i=1)^m (Y_i - overline(Y))^2
$

Werte für $t_"krit"$ können aus @ttabelle ausgelesen werden.

#exbox(title: "Vergleich von Mittelwerten")[
  Gibt es einen Unterschied der $n_1$ Messungen $X_i$ und der $n_2$ Messungen
  $Y_i$?

  + $H_0$: Mittelwert von $X$ und $Y$ (normalverteilt) sind gleich
  + Messgrösse: Differenz der gemessenen Mittelwerte: $D = overline(X) - overline(Y)$
  + Verteilung: normalverteilt mit Mittelwert $0$ und Varianz $sigma^2 =
    sigma^2_1/n_1 + sigma^2_2/n_2$
  + Schätzen mit den bekannten Schätzern für Erwartungswert und Varianz
  + Kritischer Wert: $ P(abs(D) > x_"krit") = 1 - (Phi(x_"krit"/sigma) - Phi(- x_"krit"/sigma)) = 1 - 2 Phi(x_"krit"/sigma) = alpha $
  + $H_0$ verwerfen falls $abs(D) > x_"krit"$

  #grid(columns: (1fr, auto))[
    Gegeben folgender Messungen bei einem einseitigen Test mit $alpha = 0.05$:
    $
      minus(X) = & (86+97+102)/3 = 95 \
      minus(Y) = & (103+97+104)/3 approx 101.333 \
      D = & minus(X) - minus(Y) approx -6.333 \
      S_X^2 = & 1/2 ((86 - 95)^2+(97 - 95)^2+(102 - 95)^2) = 67 \
      S_Y^2 = & 1/2 ((103 - 101.3)^2+(97 - 101.3)^2+(104 - 101.3)^2) = 14.335 \
      t = & (95 - 101.3)/sqrt(2 dot 67 + 2 dot 14.335) dot sqrt((9 dot 4)/6) = -1.209936119 \
    $
  ][#table(
    columns: 2,
    $X$, $Y$,
    $86$, $103$,
    $97$, $97$,
    $102$, $104$,
  )]
  Mit $3+3-2=4$ Freiheitsgraden ergibt sich $t_"krit" = 2.1318$, da
  $1.209936119$ kleiner ist, wird $H_0$ nicht verworfen
]

== $p$-Value

/ Definition: $p$-Wert ($p$-Value) der Messung $x$ eines Wertes der
  Zufallsvariable $X$ ist die Wahrscheinlichkeit, einen Wert $> x$ zu erhalten.
  $ p"-value" = P(X>x) = 1 - F(x) $
/ Interpretation: $p$-Werte = Wahrscheinlichkeit für einen Fehler erster Art
/ Fehlschluss: $P("Beoachtung"|"Nullhypothese") !=
  P("Nullhypothese"|"Beoachtung")$ (Nullhypothese erfinden und den Test rund um
  gestalten, "$p$-Value hacking" = Auswertemethode finden für die Daten, damit
  man ein signifikantes Resultat erhält)
#{
  let xs = lq.linspace(0, 6, num: 100)
  let m = 3
  let s = 1
  let unit = .1
  let xunit = .1
  let (F, p, E, v) = normal(m, s)
  let tn = 20
  let tp = 80
  let xs1 = xs.slice(0, tn)
  let xs2 = xs.slice(tp + 1)
  align(center, diagram2dnx(
    xlabel: $x$,
    ylabel: $phi(x)$,
    lq.plot(xs, xs.map(F), mark: none, stroke: colors.darkblue),
    lq.fill-between(
      xs1,
      xs1.map(F),
      y2: xs1.map(_ => 0),
      fill: colors-l.darkblue.transparentize(50%),
      label: $alpha$,
    ),
    lq.fill-between(
      xs2,
      xs2.map(F),
      y2: xs2.map(_ => 0),
      fill: colors-l.darkblue.transparentize(50%),
    ),
    lq.line((m, 0), (m, .4)),
    lq.place(m, -.03, $mu = n p$),
    lq.line(
      (E - calc.sqrt(v), F(E - calc.sqrt(v))),
      (E + calc.sqrt(v), F(E - calc.sqrt(v))),
      tip: tiptoe.stealth,
      toe: tiptoe.stealth,
      stroke: colors.green,
      label: $sigma = sqrt(n p (1 - p))$,
    ),
  ))
}
Beispiel: Angenommen, die Nullhypothese lautet "Der wahre Mittelwert ist
$100$". Ein $p$-Wert von $0.03$ bedeutet: Falls der wahre Mittelwert tatsächlich
$100$ ist, läge die Wahrscheinlichkeit bei $3%$, Daten zu erhalten, die mindestens
so widersprüchlich zur Nullhypothese sind wie die beobachteten.


== Bernoulli-Experiment

Gegeben: $n, p$ \
$
    X = & "Anzahl" A \
  X_1 = & "Anzahl" A = X \
  X_2 = & "Anzahl" overline(A) = n - X_1 \
$
mit Wahrscheinlichkeiten $p_1 = p$ und $p_2 = 1 - p$ \
Kritischer wert: $x_"krit"$ \
Testgrösse (Standardisierte Abweichung): $ T = (X - n p)/sqrt(n p (1 - p)) $
Verwerfen, falls: $T > x_"krit"$ \
Teststatistik sollte symmetrisch in $p_1$ und $p_2$ sein:
$
  T^2 = & (X - n p)^2/(n p (1 - p)) \
      = & (X - n p)^2/n (1/p + 1/(1 - p)) \
      = & (X - n p)^2/(n p) + (X - n p)^2/(n(1 - p)) \
      = & (X_1 - n p_1)^2/(n p_1) + (X_2 - n p_2)^2/(n p_2)
$
Verallgemeinerung auf $k$ Versuchsausgänge: $ sum_(i=1)^k (X_i - n p_i)^2/(n p_i) = D space "(Diskrepanz)" $ ist $chi^2$-Verteilt mit $k=d-1$ Freiheitsgraden\
$X_i =$ Beobachtete Anzahl \
$n p_i =$ Erwartete Anzahl \

Schätzen nicht nötig, da keine Parameter. Kritischer Wert: $D_"krit"$, abzulesen
aus @chi2tabelle

== $chi^2$-Test

Test einer diskreten Verteilung mit $P(X = i) = p_i, i = 1, ... , d$
/ Nullhypothese: Die Werte $i$ haben genau die Wahrscheinlichkeit $p_i$
/ Teststatistik: Diskrepanz ist $chi^2$-verteilt mit $k = d - 1$ Freiheitsgraden:
  $ D = sum_(i=1)^d (n_i - n p_i)^2/(n p_i) $ wobei $n_i$ die Anzahl $i$ in $n$
  Versuchen ist (muss sich ungefähr wie Normalverteilung verhalten $=>$ Anzahl
  Versuche $n_i >= 5$, Zentraler Grenzwertsatz)

Kritischer Wert $D_"krit"$ ist auszulesen aus @chi2tabelle

#todo[W11 S20..]
#exbox[
  Diskrete Verteilung $P(X = x_i) = p_i$ mit $n_i$ Beobachtungen für jeden Wert.
  + $H_0$: Die beobachteten Häufigkeiten $n_i$ entsprechen den Wahrscheinlichkeiten
    $p_i$
  + Messgrösse: Diskrepanz $ D = sum_(i=1)^d (n_i - n p_i)^2/(n p_i) $
  + Verteilung: $chi^2$-Verteilung mit $k − 1$ Freiheitsgraden
  + Schätzen: nicht nötig
  + Kritischer Wert: $D_"krit"$ aus der $chi^2$-Tabelle
  + $H_0$ verwerfen wenn $D > D_"krit"$
  Einschränkung: $n_i >= 5$ (zentraler Grenzwertsatz)

  #todo[concrete example]
]

#todo[W12 S11

  Ausgänge an den Enden der Verteilung haben nur wenige Einträge ($n < 5$)
]

== $chi^2$-Verteilung

Seien $X_i$ unabhängige standardnormalverteilte Zufallsvariablen, dann ist
$
  chi_n^2 = & sum_(i=1)^n X_i^2
$
eine $chi^2$-verteilte Zufallsvariable mit $n$ Freiheitsgraden.

$
         E(chi_n^2) = & n \
       var(chi_n^2) = & 2n \
  chi_n^2 + chi_m^2 = & chi_(n+m)^2 \
$

#todo[W11 S27]
#todo[W12 S4,5,6]
#exbox(todo[W12 S7])
#todo[W12 S12,13,14]

// #{
//   let xs = lq.linspace(0, 3, num: 100)
//   diagram2dnx(
//     lq.plot(xs, range(100).map(chi-sq(xs).at(0))),
//   )
// }

== Einseitig vs Zweiseitig

#todo[W12 S9]

== Verteilung von $F(X)$

#todo[
  W12 S13

  Wenn man auf eine Zufallsvariable $X$ ihre Verteilungsfunktion $G(x)$
  anwendet, wirds zu einer Gleichverteilung. Falls beobachtete Werte wenig von
  der Geraden abweichen, dann hat man die richtige Verteilung gefunden.
]

#todo[https://github.com/KROIA/OST_WrStat/tree/main]

== Test stetiger Verteilungen

#todo[W12 S16,17]

== Kolmogorov-Smirnov-Test

/ Teststatistik: Abweichung der empirischen Verteilungsfunktion von der
  Verteilungsfunktion: $ K_n^+ = & sqrt(n) max_x (F_"empirisch" (x) - F(x)) = sqrt(n) max_j (j/n - F(x_j)) \
  K_n^- = & sqrt(n) max_x (F(x) - F_"empirisch" (x)) = sqrt(n) max_j (F(x_j) - (j-1)/n) \ $
/ Faktor $sqrt(n)$: $
    "Abweichung" tilde & "Summe von" n "Abweichungen" O(1/n) \
    tilde & 1/sqrt(n) dot "Summe von" n "Abweichungen" O(1/sqrt(n)) \
    tilde & 1/sqrt(n) dot "Standardnormalverteilung") \
    sqrt(n) dot "Abweichung" tilde & "Standardnormalverteilung" \
  $

@kgtabelle

#todo[W12 S23..]

== $F$-Test

#todo[]

Gegeben seien $X_i$ normalverteilte "Erträge" mit verschiedenen "Behandlungen".
$var(X_i) = & sigma^2$. Frage: Sind die $mu_i = E(X_i)$ verschieden?

/ Nullhypothese: $mu_i = mu_j forall i,j$
/ Nullhypothese$'$: Randomisiertes Experiment $X$ hat Varianz $sigma^2$

Durchführung:
+ Messungen für alle $i$ mehrfach messen: $x_(i j)$
+ Berechne empirische Varianz für alle Gruppen und für die Gruppe $i$
+ Teststatistik: $ F = ("Varianz über alle" i)/("Varianz in der Gruppe" i) $
+ Nullhypothese: $F = 1$
+ Verteilung von $F$: Fisher $F$-Verteilung

#todo[W12B S1..]

== Shapiro-Wilk-Test

Zum testen, ob $x_1, ... , x_n$ eine normalverteilte Stichprobe ist.

- Varianz ist proportional zur Steigung im QQ-Diagramm
- Varianz wird grösser, wenn "etwas nicht stimmt"
- Varianzen vergleichen: empirische Varianz der Stichprobe und Varianz einer normalverteilten Stichprobe

/ Teststatistik: $
      W = & b^2/((n-1) s^2) \
    s^2 = & 1/(n-1) sum_(k=1)^n (x_i - overline(x))^2 \
      b = & a_1 (x_n - x_1) + a_2 (x_n - x_2) + ...
  $
- Funktioniert gut für kleine Stichproben
- Bestimmung der kritischen Werte $W$ ist nichttrivial: Monte-Carlo-Simulation

= Anhang

#figure(
  alt: "Wertetabelle",
  caption: "Verteilungsfunktion der Normalverteilung",
  table(
    columns: range(11).map(_ => 1fr),
    $x$, $+0.00$, $+0.01$, $+0.02$, $+0.03$, $+0.04$, $+0.05$, $+0.06$, $+0.07$, $+0.08$, $+0.09$,

    emph[$0.0$], $0.5000$, $0.5040$, $0.5080$, $0.5120$, $0.5160$, $0.5199$, $0.5239$, $0.5279$, $0.5319$, $0.5359$,

    emph[$0.1$], $0.5398$, $0.5438$, $0.5478$, $0.5517$, $0.5557$, $0.5596$, $0.5636$, $0.5675$, $0.5714$, $0.5753$,

    emph[$0.2$], $0.5793$, $0.5832$, $0.5871$, $0.5910$, $0.5948$, $0.5987$, $0.6026$, $0.6064$, $0.6103$, $0.6141$,

    emph[$0.3$], $0.6179$, $0.6217$, $0.6255$, $0.6293$, $0.6331$, $0.6368$, $0.6406$, $0.6443$, $0.6480$, $0.6517$,

    emph[$0.4$], $0.6554$, $0.6591$, $0.6628$, $0.6664$, $0.6700$, $0.6736$, $0.6772$, $0.6808$, $0.6844$, $0.6879$,

    emph[$0.5$], $0.6915$, $0.6950$, $0.6985$, $0.7019$, $0.7054$, $0.7088$, $0.7123$, $0.7157$, $0.7190$, $0.7224$,

    emph[$0.6$], $0.7257$, $0.7291$, $0.7324$, $0.7357$, $0.7389$, $0.7422$, $0.7454$, $0.7486$, $0.7517$, $0.7549$,

    emph[$0.7$], $0.7580$, $0.7611$, $0.7642$, $0.7673$, $0.7704$, $0.7734$, $0.7764$, $0.7794$, $0.7823$, $0.7852$,

    emph[$0.8$], $0.7881$, $0.7910$, $0.7939$, $0.7967$, $0.7995$, $0.8023$, $0.8051$, $0.8078$, $0.8106$, $0.8133$,

    emph[$0.9$], $0.8159$, $0.8186$, $0.8212$, $0.8238$, $0.8264$, $0.8289$, $0.8315$, $0.8340$, $0.8365$, $0.8389$,

    emph[$1.0$], $0.8413$, $0.8438$, $0.8461$, $0.8485$, $0.8508$, $0.8531$, $0.8554$, $0.8577$, $0.8599$, $0.8621$,

    emph[$1.1$], $0.8643$, $0.8665$, $0.8686$, $0.8708$, $0.8729$, $0.8749$, $0.8770$, $0.8790$, $0.8810$, $0.8830$,

    emph[$1.2$], $0.8849$, $0.8869$, $0.8888$, $0.8907$, $0.8925$, $0.8944$, $0.8962$, $0.8980$, $0.8997$, $0.9015$,

    emph[$1.3$], $0.9032$, $0.9049$, $0.9066$, $0.9082$, $0.9099$, $0.9115$, $0.9131$, $0.9147$, $0.9162$, $0.9177$,

    emph[$1.4$], $0.9192$, $0.9207$, $0.9222$, $0.9236$, $0.9251$, $0.9265$, $0.9279$, $0.9292$, $0.9306$, $0.9319$,

    emph[$1.5$], $0.9332$, $0.9345$, $0.9357$, $0.9370$, $0.9382$, $0.9394$, $0.9406$, $0.9418$, $0.9429$, $0.9441$,

    emph[$1.6$], $0.9452$, $0.9463$, $0.9474$, $0.9484$, $0.9495$, $0.9505$, $0.9515$, $0.9525$, $0.9535$, $0.9545$,

    emph[$1.7$], $0.9554$, $0.9564$, $0.9573$, $0.9582$, $0.9591$, $0.9599$, $0.9608$, $0.9616$, $0.9625$, $0.9633$,

    emph[$1.8$], $0.9641$, $0.9649$, $0.9656$, $0.9664$, $0.9671$, $0.9678$, $0.9686$, $0.9693$, $0.9699$, $0.9706$,

    emph[$1.9$], $0.9713$, $0.9719$, $0.9726$, $0.9732$, $0.9738$, $0.9744$, $0.9750$, $0.9756$, $0.9761$, $0.9767$,

    emph[$2.0$], $0.9772$, $0.9778$, $0.9783$, $0.9788$, $0.9793$, $0.9798$, $0.9803$, $0.9808$, $0.9812$, $0.9817$,

    emph[$2.1$], $0.9821$, $0.9826$, $0.9830$, $0.9834$, $0.9838$, $0.9842$, $0.9846$, $0.9850$, $0.9854$, $0.9857$,

    emph[$2.2$], $0.9861$, $0.9864$, $0.9868$, $0.9871$, $0.9875$, $0.9878$, $0.9881$, $0.9884$, $0.9887$, $0.9890$,

    emph[$2.3$], $0.9893$, $0.9896$, $0.9898$, $0.9901$, $0.9904$, $0.9906$, $0.9909$, $0.9911$, $0.9913$, $0.9916$,

    emph[$2.4$], $0.9918$, $0.9920$, $0.9922$, $0.9925$, $0.9927$, $0.9929$, $0.9931$, $0.9932$, $0.9934$, $0.9936$,

    emph[$2.5$], $0.9938$, $0.9940$, $0.9941$, $0.9943$, $0.9945$, $0.9946$, $0.9948$, $0.9949$, $0.9951$, $0.9952$,

    emph[$2.6$], $0.9953$, $0.9955$, $0.9956$, $0.9957$, $0.9959$, $0.9960$, $0.9961$, $0.9962$, $0.9963$, $0.9964$,

    emph[$2.7$], $0.9965$, $0.9966$, $0.9967$, $0.9968$, $0.9969$, $0.9970$, $0.9971$, $0.9972$, $0.9973$, $0.9974$,

    emph[$2.8$], $0.9974$, $0.9975$, $0.9976$, $0.9977$, $0.9977$, $0.9978$, $0.9979$, $0.9979$, $0.9980$, $0.9981$,

    emph[$2.9$], $0.9981$, $0.9982$, $0.9982$, $0.9983$, $0.9984$, $0.9984$, $0.9985$, $0.9985$, $0.9986$, $0.9986$,

    emph[$3.0$], $0.9987$, $0.9987$, $0.9987$, $0.9988$, $0.9988$, $0.9989$, $0.9989$, $0.9989$, $0.9990$, $0.9990$,
  ),
) <wertetabelle>

#figure(
  alt: "Quantilen der Normalverteilung",
  caption: "Quantilen der Normalverteilung",
  table(
    columns: (5em, 5em),
    $p$, $x$,
    $0.75$, $0.6745$,
    $0.8$, $0.8416$,
    $0.9$, $1.2816$,
    $0.95$, $1.6449$,
    $0.975$, $1.9600$,
    $0.99$, $2.3263$,
    $0.995$, $2.5758$,
    $0.999$, $3.0902$,
    $0.9995$, $3.2905$,
  ),
) <quantile-norm>

#figure(alt: "t-Tabelle", caption: [Quantilen der $t$-Verteilung], table(
  columns: (auto, ..range(7).map(_ => 1fr)),
  $k$, $0.75$,
  $0.8$, $0.9$,
  $0.95$, $0.975$,
  $0.99$, $0.995$,
  emph[$1$], $1.0000$,
  $1.3764$, $3.0777$,
  $6.3138$, $12.7062$,
  $31.8205$, $63.6567$,
  emph[$2$], $0.8165$,
  $1.0607$, $1.8856$,
  $2.9200$, $4.3027$,
  $6.9646$, $9.9248$,
  emph[$3$], $0.7649$,
  $0.9785$, $1.6377$,
  $2.3534$, $3.1824$,
  $4.5407$, $5.8409$,
  emph[$4$], $0.7407$,
  $0.9410$, $1.5332$,
  $2.1318$, $2.7764$,
  $3.7469$, $4.6041$,
  emph[$5$], $0.7267$,
  $0.9195$, $1.4759$,
  $2.0150$, $2.5706$,
  $3.3649$, $4.0321$,
  emph[$6$], $0.7176$,
  $0.9057$, $1.4398$,
  $1.9432$, $2.4469$,
  $3.1427$, $3.7074$,
  emph[$7$], $0.7111$,
  $0.8960$, $1.4149$,
  $1.8946$, $2.3646$,
  $2.9980$, $3.4995$,
  emph[$8$], $0.7064$,
  $0.8889$, $1.3968$,
  $1.8595$, $2.3060$,
  $2.8965$, $3.3554$,
  emph[$9$], $0.7027$,
  $0.8834$, $1.3830$,
  $1.8331$, $2.2622$,
  $2.8214$, $3.2498$,
  emph[$10$], $0.6998$,
  $0.8791$, $1.3722$,
  $1.8125$, $2.2281$,
  $2.7638$, $3.1693$,
  emph[$100$], $0.6770$,
  $0.8452$, $1.2901$,
  $1.6602$, $1.9840$,
  $2.3642$, $2.6259$,
  emph[$10^3$], $0.6747$,
  $0.8420$, $1.2824$,
  $1.6464$, $1.9623$,
  $2.3301$, $2.5808$,
  emph[$10^4$], $0.6745$,
  $0.8417$, $1.2816$,
  $1.6450$, $1.9602$,
  $2.3267$, $2.5763$,
  emph[$10^5$], $0.6745$,
  $0.8416$, $1.2816$,
  $1.6449$, $1.9600$,
  $2.3264$, $2.5759$,
  emph[$10^6$], $0.6745$,
  $0.8416$, $1.2816$,
  $1.6449$, $1.9600$,
  $2.3264$, $2.5758$,
)) <ttabelle>

#figure(
  // alt: [Quantilen der $xi^2$-Verteilung],
  caption: [Quantilen der $chi^2$-Verteilung],
  table(
    columns: (auto, ..range(9).map(_ => 1fr)),
    $k$, $p = 0.01$,
    $p = 0.05$, $p = 0.1$,
    $p = 0.25$, $p = 0.5$,
    $p = 0.75$, $p = 0.9$,
    $p = 0.95$, $p = 0.99$,

    emph[$1$], $0.000$,
    $0.004$, $0.016$,
    $0.102$, $0.455$,
    $1.323$, $2.706$,
    $3.841$, $6.635$,

    emph[$2$], $0.020$,
    $0.103$, $0.211$,
    $0.575$, $1.386$,
    $2.773$, $4.605$,
    $5.991$, $9.210$,

    emph[$3$], $0.115$,
    $0.352$, $0.584$,
    $1.213$, $2.366$,
    $4.108$, $6.251$,
    $7.815$, $11.345$,

    emph[$4$], $0.297$,
    $0.711$, $1.064$,
    $1.923$, $3.357$,
    $5.385$, $7.779$,
    $9.488$, $13.277$,

    emph[$5$], $0.554$,
    $1.145$, $1.610$,
    $2.675$, $4.351$,
    $6.626$, $9.236$,
    $11.070$, $15.086$,

    emph[$6$], $0.872$,
    $1.635$, $2.204$,
    $3.455$, $5.348$,
    $7.841$, $10.645$,
    $12.592$, $16.812$,

    emph[$7$], $1.239$,
    $2.167$, $2.833$,
    $4.255$, $6.346$,
    $9.037$, $12.017$,
    $14.067$, $18.475$,

    emph[$8$], $1.646$,
    $2.733$, $3.490$,
    $5.071$, $7.344$,
    $10.219$, $13.362$,
    $15.507$, $20.090$,

    emph[$9$], $2.088$,
    $3.325$, $4.168$,
    $5.899$, $8.343$,
    $11.389$, $14.684$,
    $16.919$, $21.666$,

    emph[$10$], $2.558$,
    $3.940$, $4.865$,
    $6.737$, $9.342$,
    $12.549$, $15.987$,
    $18.307$, $23.209$,

    emph[$11$], $3.053$,
    $4.575$, $5.578$,
    $7.584$, $10.341$,
    $13.701$, $17.275$,
    $19.675$, $24.725$,

    emph[$12$], $3.571$,
    $5.226$, $6.304$,
    $8.438$, $11.340$,
    $14.845$, $18.549$,
    $21.026$, $26.217$,

    emph[$13$], $4.107$,
    $5.892$, $7.042$,
    $9.299$, $12.340$,
    $15.984$, $19.812$,
    $22.362$, $27.688$,

    emph[$14$], $4.660$,
    $6.571$, $7.790$,
    $10.165$, $13.339$,
    $17.117$, $21.064$,
    $23.685$, $29.141$,

    emph[$15$], $5.229$,
    $7.261$, $8.547$,
    $11.037$, $14.339$,
    $18.245$, $22.307$,
    $24.996$, $30.578$,

    emph[$16$], $5.812$,
    $7.962$, $9.312$,
    $11.912$, $15.338$,
    $19.369$, $23.542$,
    $26.296$, $32.000$,

    emph[$17$], $6.408$,
    $8.672$, $10.085$,
    $12.792$, $16.338$,
    $20.489$, $24.769$,
    $27.587$, $33.409$,

    emph[$18$], $7.015$,
    $9.390$, $10.865$,
    $13.675$, $17.338$,
    $21.605$, $25.989$,
    $28.869$, $34.805$,

    emph[$19$], $7.633$,
    $10.117$, $11.651$,
    $14.562$, $18.338$,
    $22.718$, $27.204$,
    $30.144$, $36.191$,

    emph[$20$], $8.260$,
    $10.851$, $12.443$,
    $15.452$, $19.337$,
    $23.828$, $28.412$,
    $31.410$, $37.566$,

    emph[$21$], $8.897$,
    $11.591$, $13.240$,
    $16.344$, $20.337$,
    $24.935$, $29.615$,
    $32.671$, $38.932$,

    emph[$22$], $9.542$,
    $12.338$, $14.041$,
    $17.240$, $21.337$,
    $26.039$, $30.813$,
    $33.924$, $40.289$,

    emph[$23$], $10.196$,
    $13.091$, $14.848$,
    $18.137$, $22.337$,
    $27.141$, $32.007$,
    $35.172$, $41.638$,

    emph[$24$], $10.856$,
    $13.848$, $15.659$,
    $19.037$, $23.337$,
    $28.241$, $33.196$,
    $36.415$, $42.980$,

    emph[$25$], $11.524$,
    $14.611$, $16.473$,
    $19.939$, $24.337$,
    $29.339$, $34.382$,
    $37.652$, $44.314$,

    emph[$26$], $12.198$,
    $15.379$, $17.292$,
    $20.843$, $25.336$,
    $30.435$, $35.563$,
    $38.885$, $45.642$,

    emph[$27$], $12.879$,
    $16.151$, $18.114$,
    $21.749$, $26.336$,
    $31.528$, $36.741$,
    $40.113$, $46.963$,

    emph[$28$], $13.565$,
    $16.928$, $18.939$,
    $22.657$, $27.336$,
    $32.620$, $37.916$,
    $41.337$, $48.278$,

    emph[$29$], $14.256$,
    $17.708$, $19.768$,
    $23.567$, $28.336$,
    $33.711$, $39.087$,
    $42.557$, $49.588$,

    emph[$30$], $14.953$,
    $18.493$, $20.599$,
    $24.478$, $29.336$,
    $34.800$, $40.256$,
    $43.773$, $50.892$,

    emph[$50$], $29.707$,
    $34.764$, $37.689$,
    $42.942$, $49.335$,
    $56.334$, $63.167$,
    $67.505$, $76.154$,

    emph[$100$], $70.065$,
    $77.929$, $82.358$,
    $90.133$, $99.334$,
    $109.141$, $118.498$,
    $124.342$, $135.807$,

    emph[$500$], $429.388$,
    $449.147$, $459.926$,
    $478.323$, $499.333$,
    $520.950$, $540.930$,
    $553.127$, $576.493$,

    emph[$1000$], $898.912$,
    $927.594$, $943.133$,
    $969.484$, $999.333$,
    $1029.790$, $1057.724$,
    $1074.679$, $1106.969$,
  ),
) <chi2tabelle>
#figure(
  caption: [Quantilen für den Kolmogorov-Smirnov-Test],
  table(
    columns: (auto, ..range(9).map(_ => 1fr)),
    $n$, $p = 0.01$,
    $p = 0.05$, $p = 0.1$,
    $p = 0.25$, $p = 0.5$,
    $p = 0.75$, $p = 0.9$,
    $p = 0.95$, $p = 0.99$,

    emph[$1$], $0.01000$,
    $0.05000$, $0.10000$,
    $0.25000$, $0.50000$,
    $0.75000$, $0.90000$,
    $0.95000$, $0.99000$,

    emph[$2$], $0.01400$,
    $0.06749$, $0.12955$,
    $0.29289$, $0.51764$,
    $0.70711$, $0.96700$,
    $1.09799$, $1.27279$,

    emph[$3$], $0.01699$,
    $0.07919$, $0.14714$,
    $0.31117$, $0.51469$,
    $0.75394$, $0.97828$,
    $1.10166$, $1.35889$,

    emph[$4$], $0.01943$,
    $0.08789$, $0.15899$,
    $0.32023$, $0.51104$,
    $0.76419$, $0.98531$,
    $1.13043$, $1.37774$,

    emph[$5$], $0.02152$,
    $0.09471$, $0.16750$,
    $0.32490$, $0.52449$,
    $0.76741$, $0.99948$,
    $1.13916$, $1.40242$,

    emph[$6$], $0.02336$,
    $0.10022$, $0.17385$,
    $0.32717$, $0.53193$,
    $0.77028$, $1.00520$,
    $1.14634$, $1.41435$,

    emph[$7$], $0.02501$,
    $0.10479$, $0.17873$,
    $0.32804$, $0.53635$,
    $0.77552$, $1.00929$,
    $1.15373$, $1.42457$,

    emph[$8$], $0.02650$,
    $0.10863$, $0.18256$,
    $0.32802$, $0.53916$,
    $0.77971$, $1.01346$,
    $1.15859$, $1.43272$,

    emph[$9$], $0.02786$,
    $0.11191$, $0.18560$,
    $0.32745$, $0.54109$,
    $0.78246$, $1.01731$,
    $1.16239$, $1.43878$,

    emph[$10$], $0.02912$,
    $0.11473$, $0.18803$,
    $0.32975$, $0.54258$,
    $0.78454$, $1.02016$,
    $1.16582$, $1.44397$,

    emph[$11$], $0.03028$,
    $0.11718$, $0.19000$,
    $0.33304$, $0.54390$,
    $0.78633$, $1.02249$,
    $1.16885$, $1.44837$,

    emph[$12$], $0.03137$,
    $0.11933$, $0.19160$,
    $0.33570$, $0.54527$,
    $0.78802$, $1.02458$,
    $1.17139$, $1.45207$,

    emph[$13$], $0.03239$,
    $0.12123$, $0.19291$,
    $0.33789$, $0.54682$,
    $0.78966$, $1.02649$,
    $1.17357$, $1.45527$,

    emph[$14$], $0.03334$,
    $0.12290$, $0.19396$,
    $0.33970$, $0.54856$,
    $0.79122$, $1.02823$,
    $1.17552$, $1.45810$,

    emph[$15$], $0.03424$,
    $0.12439$, $0.19482$,
    $0.34122$, $0.55002$,
    $0.79259$, $1.02977$,
    $1.17728$, $1.46060$,

    emph[$16$], $0.03509$,
    $0.12573$, $0.19552$,
    $0.34250$, $0.55123$,
    $0.79377$, $1.03113$,
    $1.17888$, $1.46283$,

    emph[$17$], $0.03589$,
    $0.12692$, $0.19607$,
    $0.34360$, $0.55228$,
    $0.79482$, $1.03237$,
    $1.18032$, $1.46483$,

    emph[$18$], $0.03665$,
    $0.12799$, $0.19650$,
    $0.34454$, $0.55319$,
    $0.79578$, $1.03351$,
    $1.18162$, $1.46664$,

    emph[$19$], $0.03738$,
    $0.12895$, $0.19684$,
    $0.34535$, $0.55400$,
    $0.79667$, $1.03457$,
    $1.18282$, $1.46830$,

    emph[$20$], $0.03807$,
    $0.12982$, $0.19709$,
    $0.34607$, $0.55475$,
    $0.79752$, $1.03555$,
    $1.18392$, $1.46981$,

    emph[$30$], $0.04354$,
    $0.13510$, $0.20063$,
    $0.35087$, $0.56047$,
    $0.80362$, $1.04243$,
    $1.19164$, $1.48009$,

    emph[$50$], $0.05005$,
    $0.13755$, $0.20794$,
    $0.35713$, $0.56644$,
    $0.80988$, $1.04933$,
    $1.19921$, $1.48969$,

    emph[$100$], $0.05698$,
    $0.14472$, $0.21370$,
    $0.36331$, $0.57269$,
    $0.81634$, $1.05627$,
    $1.20666$, $1.49864$,

    emph[$200$], $0.06049$,
    $0.14887$, $0.21816$,
    $0.36784$, $0.57725$,
    $0.82099$, $1.06117$,
    $1.21180$, $1.50458$,
  ),
) <kgtabelle>


#figure(
  caption: [Quantilen der $F$-Verteilung],
  table(
    columns: (auto, auto, ..range(8).map(_ => 1fr)),
    table.cell(colspan: 2, $F^alpha_(n,m)$),
    table.cell(colspan: 8, $m$),
    $n$, $alpha [%]$, $1$, $2$, $3$, $4$, $5$, $6$, $7$,
    $8$,
    table.cell(rowspan: 6, $1$),
    $25.0$,
    $5.828$,
    $7.500$,
    $8.200$,
    $8.581$,
    $8.820$,
    $8.983$,
    $9.102$,

    $9.192$,
    $10.0$,
    $39.86$,
    $49.50$,
    $53.59$,
    $55.83$,
    $57.24$,
    $58.20$,
    $58.91$,
    $59.44$,

    $5.0$,
    $161.4$,
    $199.5$,
    $215.7$,
    $224.6$,
    $230.2$,
    $234.0$,
    $236.8$,
    $238.9$,
    $2.5$,

    $647.8$,
    $799.5$,
    $864.2$,
    $899.6$,
    $921.8$,
    $937.1$,
    $948.2$,
    $956.7$,
    $1.0$, $4052$,
    $5000$,

    $5403$,
    $5625$,
    $5764$,
    $5859$,
    $5928$,
    $5981$,
    $0.5$,
    $162.1 e 2$,
    $200.0 e 2$,
    $216.1 e 2$,

    $225.0 e 2$,
    $230.6 e 2$,
    $234.4 e 2$,
    $237.1 e 2$,
    $239.3 e 2$,
    table.cell(rowspan: 6, $2$),
    $25.0$,
    $2.571$,
    $3.000$,
    $3.153$,

    $3.232$,
    $3.280$,
    $3.312$,
    $3.335$,
    $3.353$,
    $10.0$,
    $8.526$,
    $9.000$,
    $9.162$,
    $9.243$,

    $9.293$,
    $9.326$,
    $9.349$,
    $9.367$,
    $5.0$,
    $18.51$,
    $19.00$,
    $19.16$,
    $19.25$,
    $19.30$,

    $19.33$,
    $19.35$,
    $19.37$,
    $2.5$,
    $38.51$,
    $39.00$,
    $39.17$,
    $39.25$,
    $39.30$,
    $39.33$,

    $39.36$,
    $39.37$,
    $1.0$,
    $98.50$,
    $99.00$,
    $99.17$,
    $99.25$,
    $99.30$,
    $99.33$,
    $99.36$,

    $99.37$,
    $0.5$,
    $198.5$,
    $199.0$,
    $199.2$,
    $199.2$,
    $199.3$,
    $199.3$,
    $199.4$,
    $199.4$,

    table.cell(rowspan: 6, $3$),
    $25.0$,
    $2.024$,
    $2.280$,
    $2.356$,
    $2.390$,
    $2.409$,
    $2.422$,
    $2.430$,
    $2.436$,

    $10.0$,
    $5.538$,
    $5.462$,
    $5.391$,
    $5.343$,
    $5.309$,
    $5.285$,
    $5.266$,
    $5.252$,
    $5.0$,

    $10.13$,
    $9.552$,
    $9.277$,
    $9.117$,
    $9.013$,
    $8.941$,
    $8.887$,
    $8.845$,
    $2.5$,
    $17.44$,

    $16.04$,
    $15.44$,
    $15.10$,
    $14.88$,
    $14.73$,
    $14.62$,
    $14.54$,
    $1.0$,
    $34.12$,
    $30.82$,

    $29.46$,
    $28.71$,
    $28.24$,
    $27.91$,
    $27.67$,
    $27.49$,
    $0.5$,
    $55.55$,
    $49.80$,
    $47.47$,

    $46.19$,
    $45.39$,
    $44.84$,
    $44.43$,
    $44.13$,
    table.cell(rowspan: 6, $4$),
    $25.0$,
    $1.807$,
    $2.000$,
    $2.047$,

    $2.064$,
    $2.072$,
    $2.077$,
    $2.079$,
    $2.080$,
    $10.0$,
    $4.545$,
    $4.325$,
    $4.191$,
    $4.107$,

    $4.051$,
    $4.010$,
    $3.979$,
    $3.955$,
    $5.0$,
    $7.709$,
    $6.944$,
    $6.591$,
    $6.388$,
    $6.256$,

    $6.163$,
    $6.094$,
    $6.041$,
    $2.5$,
    $12.22$,
    $10.65$,
    $9.979$,
    $9.605$,
    $9.364$,
    $9.197$,

    $9.074$,
    $8.980$,
    $1.0$,
    $21.20$,
    $18.00$,
    $16.69$,
    $15.98$,
    $15.52$,
    $15.21$,
    $14.98$,

    $14.80$,
    $0.5$,
    $31.33$,
    $26.28$,
    $24.26$,
    $23.15$,
    $22.46$,
    $21.97$,
    $21.62$,
    $21.35$,
  ),
) <ftabelle1>

#figure(
  caption: [Quantilen der $F$-Verteilung],
  table(
    columns: (auto, auto, ..range(8).map(_ => 1fr)),
    table.cell(colspan: 2, $F^alpha_(n,m)$),
    table.cell(colspan: 8, $m$),
    $n$, $alpha [%]$,
    $9$,
    $10$,
    $11$,
    $12$,
    $15$,
    $20$,
    $24$,
    $30$,
    table.cell(rowspan: 6, $1$),
    $25.0$,
    $9.263$,
    $9.320$,
    $9.367$,
    $9.406$,
    $9.493$,
    $9.581$,
    $9.625$,
    $9.670$,
    $10.0$,
    $59.86$,
    $60.19$,
    $60.47$,
    $60.71$,
    $61.22$,
    $61.74$,
    $62.00$,
    $62.26$,
    $5.0$,
    $240.5$,
    $241.9$,
    $243.0$,
    $243.9$,
    $245.9$,
    $248.0$,
    $249.1$,
    $250.1$,
    $2.5$,
    $963.3$,
    $968.6$,
    $973.0$,
    $976.7$,
    $984.9$,
    $993.1$,
    $997.2$,
    $1001$,
    $1.0$, $6022$,
    $6056$,
    $6083$,
    $6106$,
    $6157$,
    $6209$,
    $6235$,
    $6261$,
    $0.5$,
    $240.9 e 2$,
    $242.2 e 2$,
    $243.3 e 2$,
    $244.3 e 2$,
    $246.3 e 2$,
    $248.4 e 2$,
    $249.4 e 2$,
    $250.4 e 2$,
    table.cell(rowspan: 6, $2$),
    $25.0$,
    $3.366$,
    $3.377$,
    $3.386$,
    $3.393$,
    $3.410$,
    $3.426$,
    $3.435$,
    $3.443$,
    $10.0$,
    $9.381$,
    $9.392$,
    $9.401$,
    $9.408$,
    $9.425$,
    $9.441$,
    $9.450$,
    $9.458$,
    $5.0$,
    $19.38$,
    $19.40$,
    $19.40$,
    $19.41$,
    $19.43$,
    $19.45$,
    $19.45$,
    $19.46$,
    $2.5$,
    $39.39$,
    $39.40$,
    $39.41$,
    $39.41$,
    $39.43$,
    $39.45$,
    $39.46$,
    $39.46$,
    $1.0$,
    $99.39$,
    $99.40$,
    $99.41$,
    $99.42$,
    $99.43$,
    $99.45$,
    $99.46$,
    $99.47$,
    $0.5$,
    $199.4$,
    $199.4$,
    $199.4$,
    $199.4$,
    $199.4$,
    $199.4$,
    $199.5$,
    $199.5$,
    table.cell(rowspan: 6, $3$),
    $25.0$,
    $2.441$,
    $2.445$,
    $2.448$,
    $2.450$,
    $2.455$,
    $2.460$,
    $2.463$,
    $2.465$,
    $10.0$,
    $5.240$,
    $5.230$,
    $5.222$,
    $5.216$,
    $5.200$,
    $5.184$,
    $5.176$,
    $5.168$,
    $5.0$,
    $8.812$,
    $8.786$,
    $8.763$,
    $8.745$,
    $8.703$,
    $8.660$,
    $8.639$,
    $8.617$,
    $2.5$,
    $14.47$,
    $14.42$,
    $14.37$,
    $14.34$,
    $14.25$,
    $14.17$,
    $14.12$,
    $14.08$,
    $1.0$,
    $27.35$,
    $27.23$,
    $27.13$,
    $27.05$,
    $26.87$,
    $26.69$,
    $26.60$,
    $26.50$,
    $0.5$,
    $43.88$,
    $43.69$,
    $43.52$,
    $43.39$,
    $43.08$,
    $42.78$,
    $42.62$,
    $42.47$,
    table.cell(rowspan: 6, $4$),
    $25.0$,
    $2.081$,
    $2.082$,
    $2.082$,
    $2.083$,
    $2.083$,
    $2.083$,
    $2.083$,
    $2.082$,
    $10.0$,
    $3.936$,
    $3.920$,
    $3.907$,
    $3.896$,
    $3.870$,
    $3.844$,
    $3.831$,
    $3.817$,
    $5.0$,
    $5.999$,
    $5.964$,
    $5.936$,
    $5.912$,
    $5.858$,
    $5.803$,
    $5.774$,
    $5.746$,
    $2.5$,
    $8.905$,
    $8.844$,
    $8.794$,
    $8.751$,
    $8.657$,
    $8.560$,
    $8.511$,
    $8.461$,
    $1.0$,
    $14.66$,
    $14.55$,
    $14.45$,
    $14.37$,
    $14.20$,
    $14.02$,
    $13.93$,
    $13.84$,
    $0.5$,
    $21.14$,
    $20.97$,
    $20.82$,
    $20.70$,
    $20.44$,
    $20.17$,
    $20.03$,
    $19.89$,
  ),
) <ftabelle2>

#todo[rest of the tables]
