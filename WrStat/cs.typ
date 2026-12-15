#import "../lib.typ": *
#import "./info.typ": info
#import "./shared.typ": *
#show: cheatsheet.with(..info, columnsnr: 4)

#todo[
  Auf wieviele Arten kann man die Schuhe binden? Diese Frage stellt sich Youtuber Mathologer in
  einem Video, das er am 20. Juni 2020 veröffentlich hat1 . Bei einer Schuhbindung wird der Bändel ab-
  wechselnd durch zwei Reihen von Ösen gefädelt bis alle Ösen benutzt sind. Dabei kommt es offenbar
  nicht darauf an, ob man den Bändel von innen oder von aussen durch die Öse fädelt.
  n Ösenpaare

  a)Auf wieviele Arten kann man einen Schuh mit 2n Ösen binden, wenn der Bändel abwechselnd
  durch Ösen der beiden Reihen gefädelt werden soll?

  b)Auf wieviele Arten kann man einen Schuh mit 2n Ösen binden, wenn es zusätzlich darauf an-
  kommt, ob der Bändel von innen oder von aussen durch die Öse gefädelt wird?

  c)Auf wieviele Arten kann man einen Schuh mit 2n Ösen binden, wenn es nicht einmal darauf
  ankommt, dass der Bändel abwechselnd durch Ösen beider Reihen gefädelt wird?
]

#todo[Punkteverteilungen]
#let hinweis = text.with(fill: colors.black)
#let tr-constructs-button = $ script(abs(ballot) cases(ballot, ballot)) $
#let ti-key = k => box(fill: colors.comment, radius: .5em, k, inset: 1pt)
#let keycombo = ks => (
  ks.map(ti-key).join(`+`)
)
#let ti-item = (title, ..keys, math: none, res: none, comment: none) => [
  / #title: #keycombo(keys.pos()) #{ math } #{ res } #if (
      comment != none
    ) [#hinweis[(#comment)]]
]
#let exsol = (p, s, ..args) => exbox(..args)[
  #p
  #v(-.5em)
  #line(length: 100%, stroke: colors.comment)
  #v(-.5em)
  #s
]
#let deftype = (t, p, s, comment: none, ..args) => defbox(
  [Aufgabenstellung #t],
  ..args,
)[
  / Aufgabe: #p
  / Vorgehensweise: #s
  #if comment != none {
    v(-.5em)
    line(length: 100%, stroke: colors.comment)
    v(-.5em)
    [/ TI-Nspire tipps: #comment]
  }
]
#let theorybox = notbox.with(title: "Theorie")

= Vorwort

- Originalzusammenfassung: https://github.com/grnin/Zusammenfassungen/tree/main/WrStat
- TI-Nspire Zusammenfassung: https://github.com/jasmin-f/Zusammenfassungen/tree/main/WrStat
- TI-Nspire Scripts: https://github.com/KROIA/OST_WrStat

= Prüfungsaufbau

== Aufgabe 1

/ @kombinatorik: Gegeben ist ein Fliesstext oder ein Bild.\
  #hinweis["Auf wie viele Arten..." / "Wie viele verschiedene Kombinationen"]

== Aufgabe 2

/ @linreg: Gegeben ist eine Tabelle mit zwei Spalten und/oder eine Grafik mit Punkten oder einer Linie.\
  #hinweis["Finden Sie ein Modell ...."]

== Aufgabe 3

/ @dichte: Gegeben ist eine Funktion und das Wort "Wahrscheinlichkeitsdichte" kommt vor.\
  #hinweis["Betrachten Sie die Funktion ..." / "Gegeben ist die Funktion ..."]

== Aufgabe 4

/ @verteilung:
  Gegeben ist meist ein längerer Text mit Prozentzahlen.\
  #hinweis["Wann ist ..." / "Zu welcher Zeit ..." / "Mit wie vielen ...", "Wie gross ist die Wahrscheinlichkeit ..."]
/ @test:
  Gegeben ist eine Studie oder Untersuchung mit diversen Messdaten.\
  #hinweis["Kann man daraus schliessen ..." / "Kann damit eine Aussage über xy gemacht werden" / "Formulieren Sie einen Test ..."]

== Aufgabe 5

/ @test: Gegeben ist eine Studie oder Untersuchung mit diversen Messdaten.\
  #hinweis["Kann man daraus schliessen ..." / "Kann damit eine Aussage über xy gemacht werden" / "Formulieren Sie einen Test ..."]

== Aufgabe 6

/ @verteilung: Gegeben ist meist ein längerer Text mit Prozentzahlen.\
  #hinweis["Wann ist ..." / "Zu welcher Zeit ..." / "Mit wie vielen ...", "Wie gross ist die Wahrscheinlichkeit ..."]

== Aufgabe 7 / 8

/ @verteilung:
  Gegeben ist meist ein längerer Text mit Prozentzahlen\
  #hinweis["Wann ist ..." / "Zu welcher Zeit ..." / "Mit wie vielen ...", "Wie gross ist die Wahrscheinlichkeit ..."]
/ @test:
  Gegeben ist eine Studie oder Untersuchung mit diversen Messdaten\
  #hinweis["Kann man daraus schliessen ..." / "Kann damit eine Aussage über xy gemacht werden" / "Formulieren Sie einen Test ..."]
/ @ereignisse:
  Gegeben ist eine komplizierte Situation. Nur "Ja / Nein"-Resultate, keine Messwerte, Abhängigkeit.\
  #hinweis["Wie gross ist die Wahrscheinlichkeit, dass ..." / "Wie wahrscheinlich ist es, ..." / "Wie häufig ..."]

#colbreak()

= Aufgabentypen

== Kombinatorik <kombinatorik>

#deftype[Kombinatorik][
  Gegeben ist ein Fliesstext oder ein Bild. \
  Die Frage ist meist "Auf wie viele Arten ..." / "Wie viele verschiedene Kombinationen ..."
][
  + Aufgabe zuerst auslassen und am Schluss der Prüfung lösen, weil meist relativ kompliziert und zeitintensiv.
  + Versuchen, die Texte auf eines der untenstehenden Probleme herunterzubrechen
  + Entsprechende Regeln anwenden
]
#theorybox[
  / Disjunkte Vereinigung: $abs(A union B) = abs(A) + abs(B)$
  / Schnittmenge: $abs(A union B) = abs(A) + abs(B) - abs(A inter B)$
  / Paare/Produkt: $abs(A times B) = abs(A) dot abs(B)$
]
#todo[
  === Produktregel

  Für jede der $n$ Möglichkeiten gibt es eine von der ersten Position unabhängige
  Anzahl $k$ Möglichkeiten für den Rest, also $n dot k$ Möglichkeiten.
  $
    product_(i=1)^k n_i
  $
  #exsol[Wie viele mögliche Würfelkombinationen können entstehen, wenn $i$
    verschiedene Würfel mit je $j$ Augen geworfen werden?][Da die Würfel voneinander unabhängig sind, gibt es $i dot j$ verschiedene Kombinationen.]
  #exsol[Ein Autohändler bietet 5 verschiedene Fahrzeugtypen in 30 verschiedenen Farben an. Zu jedem Fahrzeugtyp gibt es
    7 verschiedene Extraausstattungen. Wie viele verschiedene Fahrzeuge kann der
    Autohändler verkaufen?][
    Da die Fahrzeugtypen ($i$), die Farben ($j$) und die Extraausstattungen ($k$) voneinander unabhängig sind, gibt es
    $i dot j dot k$ verschiedene Fahrzeuge, also $5 dot 30 dot 7 = 1050$.
  ]
]

=== Permutation

Auf wieviele Arten kann man $n$ Objekte anordnen?
$ P_n = n! $
Bei mehreren Gruppen: $n! dot m!$

#exsol[
  In wie vielen verschiedenen Reihenfolgen können 8 Läufer ins Ziel gelangen?
][
  $ 8! = 40320 $
]
#exsol[
  Es treten 7 Frauen und 7 Männer an. Es gibt geschlechtergetrennte Ranglisten. Wie viele Kombinationen gibt es?
][
  $ 7! dot 7! = 5040^2 = 254001600 $
]

#todo[more examples]

=== Kombination

Auf wieviele Arten kann man $k$ Objekte aus $n$ auswählen?
$ C_k^n = binom(n, k) = n!/(k! dot (n - k)!) $

#exsol[
  In einem Wald mit $1000$ Bäumen schlägt fünfmal der Blitz ein. Wir dürfen annehmen, dass kein Baum zweimal getroffen wird.
  Auf wie viele Arten können die getroffenen Bäume im Wald verteilt sein?
][
  $ binom(1000, 5) = 8250291250200 $
]

#exsol[
  In einem von $n = 6$ Koffern befindet sich eine Waffe. Es dürfen zwei Koffer geöffnet werden.
  Wie viele Möglichkeiten gibt es für Erfolg und wie viele für Misserfolg?
][
  Es gibt $binom(6, 2) = 15$ Möglichkeiten, zwei Schachteln auszuwählen, aber nur $binom(5, 2) = 10$ Möglichkeiten,
  zwei Schachteln auszuwählen, die die Tatwaffe nicht enthalten. Es gibt also 5 Möglichkeiten für Erfolg und
  10 Möglichkeiten für Misserfolg.
]

=== Variation

Auf wieviele Arten kann man $k$ mal unter $n$ verschiedenen
Objekten auswählen?
$ V_k^n = n^k $

#exsol[
  Auf wie viele Arten kann man eine Perlenkette der Länge $k = 10$ aus $n = 4$ Farben von Perlen herstellen?
][
  $ V_10^4 = 4^10 = 1048576 $
]

#todo[more examples]

#colbreak()

== Lineare Regression <linreg>

#deftype[Lineare Regression][
  Gegeben ist eine Tabelle mit zwei Spalten und/oder eine Grafik mit Punkten
  oder einer Linie. \
  Die Frage ist meist "Finden Sie ein Modell ...."
][
  + Beiblatt _"Lineare Regression"_ verwenden
  + TR-Skript _"linreg"_ verwenden: $ "linreg" mat(
      x_1, y_1;
      dots.v, dots.v;
      x_n, y_n;
    ) $
  + Auf die Prüfung schreiben, dass die Lineare Regression auf dem Beiblatt steht
  + Formel $y(x) = a dot x + b$ mit $a$ und $b$ von linearer Regression verwenden, um Aufgabe zu lösen
]

#theorybox[#{
    let rng = suiji.gen-rng(3)
    let xs = range(0, 10)
    let ys = range(0, 10)
    let (rng, ys) = deviate-x(rng, ys, m: 1 / 10)
    let ys = ys.map(y => y - 5)
    let (m, b) = linear-regression(xs, ys)
    let ysl = xs.map(x => m * x + b)

    [

      / Abweichung eines Punktes: $ tg(Delta) = tr(Y) - (a tr(X) + b) $
      / Quadratische Abweichung: $ abs(tg(Delta))^2 = (tr(Y) - a tr(X) - b)^2 $
      / Mittlere quadratische Abweichung: $
          tg("Fehler") = E((tr(Y) - a tr(X) - b)^2) = var(tr(Y) - a tr(X) - b)
        $
      / Minimalproblem: Finde $a$ und $b$ so, dass Fehler, bzw
        $var(tr(Y) - a tr(X) - b)$ minimal wird (z.B. ableiten)

      #diagram2d(
        width: 100%,
        height: 3cm,
        xaxis: (ticks: none, lim: (-.5, 10)),
        yaxis: (ticks: none, lim: (-.5, 15)),
        lq.plot(xs, ysl),
        lq.scatter(xs, ys, stroke: colors.red),
        ..xs
          .zip(ys, ysl)
          .map(((x, y, y2)) => lq.line((x, y), (x, y2), stroke: colors.green)),
        lq.place(xs.at(3), ys.at(3) + 1.2, $tr((X\,Y))$),
        lq.place(xs.at(3) - .4, ys.at(3) - 2, $tg(Delta)$),
      )
      / Lösung Minimalproblem: $
          a = & (E(X dot Y) - E(X) dot E(Y)) / (E(X^2) - E(X)^2) = cov(X, Y) / var(x) \
          b = & E(Y) - a dot E(X)
        $
      / Regressionskoeffizient: $
          r = cov(X, Y) / sqrt(var(X) dot var(Y))
        $
        - *$r = 0$*: kein linearer Zusammenhang zwischen $X$ und $Y$
        - *$r approx plus.minus 1$*: kein Fehler bei der Approximation, strikter linearer Zusammenhang
          #hinweis[($+1$: positiver/steigender linearer Zusammenhang, $-1$: negativer/fallender Zusammenhang)]
    ]
  }

  #context shared.corrdiags
]

#exsol[
  Wie viele $y$ werden innerhalb vom Zeitraum $x = 10 "Tage"$ verwendet?
][
  $ y(x) = a dot 10 + b $
]
#exsol[
  An welchem Zeitpunkt $x$ ist $y = 100$?
][
  $ 100 = a dot x + b quad arrow.double quad (100 - b) / a = x $
]

#todo[more examples]

#colbreak()

== Wahrscheinlichkeit <dichte>

#deftype(comment: [
  - Integral: #ti-key(tr-constructs-button)-Taste (Betrag und Cases-Icon) drücken, Integral-Symbol auswählen
  - Solve-Funktion: Menu-3-1
  - Wenn Solve beim Lösen eines Integrals ein Integral zurück gibt, auszurechnende Variabel aus dem Integral herausnehmen
  - Zahlen in Brüche umwandeln: Menu-Zahl-Brüche approximieren
])[Wahrscheinlichkeit][
  Gegeben ist eine Funktion und das Wort "Wahrscheinlichkeitsdichte" kommt vor.
  \
  Die Frage ist oft: "Betrachten Sie die Funktion ..." / "Gegeben ist die Funktion ..."
][
  + Zuerst muss überprüft werden, ob es sich wirklich um eine Wahrscheinlichkeitsdichte handelt.\
    Dafür muss die Variable #hinweis[(oft $a$)] so gewählt werden, dass das Integral von $phi$ den Wert 1 hat.
  + Integral mit TR ausrechnen
  + Erwartungswert ausrechnen #hinweis[Falls Funktion $y$-Achsensymmetrisch, ist $E(X) =$ Mittelpunkt der Funktion]
  + Varianzformel $"var"(X) = E(X^2) - E(X)^2$ hinschreiben, ausrechnen
]

#theorybox[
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

  Die Wahrscheinlichkeit eines Ereignisses $A subset Omega$ ist ist eine Zahl
  $
    P(A) = lim_(n -> oo) ("Anzahl Eintreten von" A)/("Anzahl" n "Versuche")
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
]

#exsol(title: [Symmetrische Funktion])[
  Die Funktion
  $
    phi(x) = cases(
      0 & x <= -1,
      a sqrt(x+1) quad quad & -1 < x <= 0,
      a sqrt(1-x) & 0 < x <= 1,
      0 & x > 1
    )
  $

  soll als Wahrscheinlichkeitsdichte einer Zufallsvariable $X$ verwendet werden.

  #{
    let xs = lq.linspace(-1.5, 1.5)
    let a = 3 / 4
    let fn = x => if x <= -1 { 0 } else if x <= 0 {
      a * calc.sqrt(x + 1)
    } else if x <= 1 { a * calc.sqrt(1 - x) } else { 0 }
    phi-diag(xs, fn, 0, 8 / 35, width: 100%, height: 3cm)
  }

  + Wie muss $alpha$ gewählt werden, damit $phi$ wirklich eine Wahrscheinlichkeitsdichte ist?
  + Bestimmen Sie den Erwartungswert $E(X)$
  + Bestimmen Sie die Varianz $var(X)$
][
  + Es muss gelten: #hinweis[(Integralgrenzen aus der Wahrscheinlichkeitsfunktion übernehmen)]

    $
      1 = integral_(-infinity)^infinity phi(x) space dif x
      = integral^0_(-1) a sqrt(x+1) space dif x + integral^1_0 a sqrt(1 - x) space dif x
    $

    Formel mit dem Taschenrechner mit der Funktion $"solve" ()$ lösen:

    $
      "solve" (1 = integral^0_(-1) a sqrt(x+1) space dif x + integral^1_0 a sqrt(1 - x) space dif x, space a)
      arrow.double a = 3 / 4
    $

  + Da die Funktion $phi(x)$ symmetrisch bzw. gerade ist, ist $E(X) = 0.$\
    #hinweis[(Ist die Funktion gerade, aber nicht um 0, ist $E(X) =$ Mittelpunkt)]

  + Für die Varianz brauchen wir $E(X^2)$:

    $
      E(X^2) = integral^infinity_(-infinity) x^2 phi(x) space dif x
      = 2a integral^1_0 x^2 sqrt(1-x) space dif x
    $

    Wieder mit TR lösen ($e =$ Variable für $E(X^2)$):

    $
      "solve" (e = 2 dot overbracket(3/4, a) integral^1_(0) x^2 sqrt(1-x) space dif x, e)
      arrow.double e = 8 / 35 arrow.double E(X^2) = 8 / 35
    $

    Varianz berechnen:
    $
      "var"(X) = E(X^2) - E(X)^2 = E(X^2) - 0^2 = E(X^2) = 8 / 35 approx 0.22857
    $
]

#colbreak()
#exsol(title: [Symmetrische Funktion, konstant])[
  Man betrachte die Funktion
  $
    phi(x) = cases(
      a quad & -3/2 <= x <= -1/2 "oder" 1/2 <= x <= 3/2,
      0 & "sonst"
    )
  $

  + Wie muss $a$ gewählt werden, damit $phi(x)$ die Wahrscheinlichkeitsdichte einer Zufallsvariable $X$ wird?
  + Zeichnen Sie einen Graphen der Verteilungsfunktion $F_X (x)$.
  + Bestimmen Sie $E(X)$.
  + Bestimmen Sie die Varianz $var(X)$.
][
  + Das Integral von $phi(x)$ muss $1$ werden.
    $
      1 = integral^infinity_(-infinity) phi(x) space dif x = integral^(-1 / 2)_(-3 / 2) a space dif x
      + integral^(3 / 2)_(1 / 2) a space dif x overbracket(arrow.double, "TR solve") a = 1 / 2
    $

  + $F_X$ ist konstant in den Teilen des Definitionsbereiches, wo $phi(x) = 0$ ist. Ausserhalb dieses Bereichs hat der Graph
    die Steigung $a = 1/2$. Der Graph von $F_X(x)$ sieht also wie folgt aus:

    #{
      let xs = lq.linspace(-2, 2, num: 100)
      let a = 1 / 2
      let p = x => if (
        (-3 / 2 <= x and x <= -1 / 2) or (1 / 2 <= x and x <= 3 / 2)
      ) { a } else { 0 }
      let F = x => if x <= -3 / 2 {
        0
      } else if x <= -1 / 2 {
        (x + 1.5) * a
      } else if x <= 1 / 2 {
        a
      } else if x <= 3 / 2 {
        (x + 0.5) * a
      } else { 1 }
      let unit = .1
      let E = 0
      let v = 13 / 12
      diagram2dnx(
        width: 100%,
        height: 3cm,
        xaxis: (ticks: (-1, 1)),
        yaxis: (ticks: (1,), lim: (-.2, 1.1)),
        ..plot-fill(
          xs,
          xs.map(p),
          stroke: colors.red,
        ),
        lq.plot(
          xs,
          xs.map(F),
          mark: none,
          stroke: colors.darkblue,
        ),
        lq.place(1.75, .5, $tr(phi (x))$),
        lq.place(1.75, .9, $td(F_X (x))$),
        lq.place(-.25, .6, $tp(a = 1/2)$),

        lq.line(
          (E - calc.sqrt(v), -unit * 1.5),
          (E, -unit * 1.5),
          tip: tiptoe.stealth,
          toe: tiptoe.stealth,
          stroke: colors.green,
        ),
        lq.line(
          (E - calc.sqrt(v), -unit * 1.5),
          (E - calc.sqrt(v), .9),
          stroke: varstroke,
        ),
        lq.place(E - unit, -unit * 2.5, $tg(sqrt(var(X)))$, align: right),
        lq.line(
          (E + calc.sqrt(v), -unit * 1.5),
          (E, -unit * 1.5),
          tip: tiptoe.stealth,
          toe: tiptoe.stealth,
          stroke: colors.green,
        ),
        lq.line(
          (E + calc.sqrt(v), -unit * 1.5),
          (E + calc.sqrt(v), .9),
          stroke: varstroke,
        ),
        lq.place(E + unit, -unit * 2.5, $tg(sqrt(var(X)))$, align: left),
      )
    }

  + Da $phi(x)$ eine gerade Funktion ist, ist $E(X) = 0$.

  + Die Varianz kann mit Hilfe von $E(X^2)$ berechnet werden.
    $
      E(X^2) &= integral^infinity_(-infinity) x^2 phi(x) space dif x\
      &= integral^(-1 / 2)_(-3 / 2) a x^2 space dif x + integral^(3 / 2)_(1 / 2) a x^2 space dif x\
      &= integral^(-1 / 2)_(-3 / 2) 1 / 2 x^2 space dif x + integral^(3 / 2)_(1 / 2) 1 / 2 x^2 space dif x
      overbracket(arrow.double, "TR solve") E(X^2) = 13 / 12
    $

    Varianz berechnen:
    $
      "var"(X) = E(X^2) - E(X)^2 = E(X^2) - 0^2 = E(X^2) = 13 / 12 approx 1.08333
    $
]
#colbreak()
#exsol(title: [Asymmetrische Funktion, Median])[
  Die Funktion
  $
    phi(x) = cases(
      0 & x <= 0,
      a(x^2 - x^4) quad & 0 < x <= 1,
      0 & 1 < x
    )
  $
  soll als Wahrscheinlichkeitsdichte einer Zufallsvariable $X$ verwendet werden.

  #{
    let xs = lq.linspace(-.25, 1.25)
    let a = 15 / 2
    let fn = x => if x <= 0 { 0 } else if x <= 1 {
      a * (calc.pow(x, 2) - calc.pow(x, 4))
    } else { 0 }
    phi-diag(xs, fn, 5 / 8, 17 / 448, width: 100%, height: 3cm)
  }
  + Wie muss $a$ gewählt werden, damit $phi(x)$ tatsächlich eine Wahrscheinlichkeitsdichte sein kann?
  + Bestimmen Sie den Erwartungswert von $X$.
  + Bestimmen Sie die Verteilungsfunktion $F_X (x)$.
  + Bestimmen Sie die Varianz von $X$.
  + Bestimmen Sie den Median von $X$.
][
  + $a$ muss so gewählt werden, dass das Integral von $phi$ über $RR$ den Wert $1$ haben muss.
    Man berechnet daher:
    $
      1 = integral^infinity_(-infinity) phi(x) space dif x = integral^1_0 a(x^2 - x^4) space dif x
      = a integral^1_0 (x^2 - x^4) space dif x overbracket(arrow.double, "TR solve") a = 15 / 2
    $
  + Der Erwartungswert ist das Integral von $x dot phi(x)$:
    $
      E(X) & = integral^infinity_(-infinity) x dot phi(x) space dif x = integral^1_0 x dot a(x^2 - x^4) space dif x
             overbracket(=, "TR solve") 5 / 8
    $

  + Die Verteilungsfunktion ist für $x$-Werte zwischen 0 und 1:
    $
      F_X (x) = integral^x_(-infinity) phi(xi) space dif xi = integral^x_0 a(x^2 - x^4) space dif x
      overbracket(=, "TR") (-x^3 dot (3x^2 - 5)) / 2
    $

    Die Verteilungsfunktion ist damit
    $
      F_X (x) = cases(
        0 & x <= 0,
        display((-x^3 dot (3 x^2 - 5))/2) quad quad & 0 < x <= 1,
        1 & x > 1,
      )
    $

  + Für die Varianz brauchen wir zunächst $E(X^2)$:
    $
      E(X^2) = integral^infinity_(-infinity) x^2 dot phi(x) space dif x = integral^1_0 x^2 dot a(x^2 - x^4) space dif x
      overbracket(=, "TR solve") 3 / 7
    $

    Daraus kann nun die Varianz berechnet werden:
    $
      "var"(X) = E(X^2) - E(X)^2 = 3 / 7 - (5 / 8)^2 overbracket(=, "TR") 17 / 448 approx 0.037946
    $

  + Der Median $x_"med"$ ist derjenige Wert, für den $F_X (x_"med") = 1/2$. Es gilt also
    $
      (-x^3_"med" dot (3 x^2_"med" - 5)) / 2 = 1 / 2 overbracket(arrow.double, "TR solve") x_"med" = -1.343209 "oder" 0.643138
    $
    Da die Funktion nur zwischen $0$ und $1$ Werte annimmt, muss der erste $x_"med"$ Wert verworfen werden.\
    $x_"med"$ ist also $0.643138$.
]

#todo[more examples]

#pagebreak()

== Wahrscheinlichkeitsverteilung <verteilung>

#deftype[Wahrscheinlichkeitsverteilung][
  Gegeben ist meist ein längerer Text mit Prozentzahlen \
  Die erste Frage ist meist "Wann ist ..." / "Zu welcher Zeit ..." / "Mit wie vielen ..." und die zweite
  "Wie gross ist die Wahrscheinlichkeit ..."
][
  + Erkennen, welche Verteilung verwendet werden sollte
    / Exponentialverteilung: Etwas geht kaputt, Radioaktiver Zerfall, Warteschlangen
    / Normalverteilung: Messungen weichen von einem Mittelwert ab
    / Binomialverteilung: Ereignis tritt ein / Person ist X $=>$ ja/nein
    / Poissonverteilung: In der Aufgabenstellung steht das Wort "selten"
  + Ähnlichstes Beispiel verwenden, Formeln entsprechend aufschreiben und ausrechnen
]

#todo[theory, when to choose what]

#colbreak()

#(
  dists
    .pairs()
    .map(((n, (mafs, diag))) => [
      === #n

      #diag

      #mafs
    ])
    .join(colbreak())
)

#colbreak()

== Hypothesentest <test>

#deftype[Hypothesentest][
  Gegeben ist eine Studie oder Untersuchung mit diversen Messdaten. \
  Die Frage ist meist "Kann man daraus schliessen ..." / "Kann damit eine Aussage über xy gemacht werden" /
  "Formulieren Sie einen Test ... "
][
  + Korrekte Testmethode auswählen und entsprechendes Beiblatt verwenden
  + Anleitung des ausgewählten Tests folgen

  #hinweis[Sinnvolles $alpha$: $0.05, 0.01, 0.001$ (Häufig $0.05$)]
]

#let testdef = (wann, was, gegeben, h, b) => [
  / Wann verwenden: #wann
  / Was der Test macht: #was
  / Gegeben: #gegeben
  / Beispiel Nullhypothese $H_0$: #h

  #b
]

=== $t$-Test

#testdef[
  Beim Vergleich der Mittelwerte zweier _kontinuierlicher_ Datengruppen,
  Daten sind _Normalverteilt_ und weisen die gleiche Varianz auf. Die Beobachtungen sind _unabhängig_.
][
  Testet, ob sich zwei Stichproben _nicht_ signifikant voneinander unterscheiden.
][
  2 Listen an Datenwerten oder Anzahl Stichproben, Mittelwert und Varianz
][
  Die Stichproben $X_1, .... , X_n$ und $Y_1, ... , Y_m$ mit gleicher Varianz haben den gleichen Erwartungswert.
][
  + Beiblatt "$t$-Test" verwenden
  + Falls 2 Listen an Datenwerten gegeben: TR-Skript _"tverttest"_ verwenden:
    $
      "tverttest"(mat(X_1; X_2; dots.v; X_n), mat(Y_1; Y_2; dots.v; Y_m), alpha)
    $
  + Falls zwei Datengruppen mit Anzahl Messpunkte, Durchschnittswert und Standardabweichung gegeben:
    TR-Skript _"tverttest2"_ verwenden #hinweis[(Der obere Teil des Beiblattes mit den Messdaten bleibt in diesem Fall leer)]
    $ "tverttest2"(n, m x, s x, m, m y, s y, alpha) $
    #hinweis[
      $n =$ Anzahl Werte Messreihe X, $m x =$ Durchschnitt der X-Werte, $s x =$ Standardabweichung der X-Werte\
      $m =$ Anzahl Werte Messreihe Y, $m y =$ Durchschnitt der Y-Werte, $s y =$ Standardabweichung der Y-Werte
    ]
  + Auf Prüfung schreiben, dass der T-Test auf dem Beiblatt steht
]

#todo[example]

=== $chi^2$-Test

#testdef[
  Um zu prüfen, ob sich die _Häufigkeitsverteilung_ einer kategorialen Variable von einer
  angenommenen Gleichverteilung unterscheidet.
][
  Häufigkeiten oder Anteile von zwei oder mehr Gruppen kategorialer Daten vergleichen und
  feststellen, ob sie sich signifikant unterscheiden
][
  Eine Messung für jede Kategorie
][
  Die beobachteten Häufigkeiten $n_i$ entsprechen den Wahrscheinlichkeiten $p_i$
][
  - Beiblatt _"$bold(chi^2)$-Test"_ verwenden
  - TR-Skript _"x2test"_ verwenden:\
    #hinweis[(Achtung: wenn $P(x_i) = 18%$, muss in Tabelle $0.18$ geschrieben werden und nicht $18$)]
    $
      "x2test"(mat(Rho(x_1), x_1; Rho(x_2), x_2; dots.v, dots.v; Rho(x_n), x_n), alpha)
    $
  - Auf Prüfung schreiben, dass der $chi^2$-Test auf dem Beiblatt steht
]

#todo[example]

=== Kolmogorov-Smirnov-Test

#testdef[
  Wenn mehrere Zufallsvariablen und Grenzen angegeben sind.
][
  Testet, ob eine gegebene Zufallsvariable einer _Gleichverteilung_ folgt.
][
  $n$ Werte, die scheinbar gleichverteilt sind, Min- und Max Grenze.
][
  #todo[]
][
  - Beiblatt _"Beiblatt Kolmogorov-Smirnov-Test"_ verwenden
  - TR-Skript _"smirnovtest"_ verwenden #hinweis[(Skript sortiert Werte automatisch)]:
    $ "smirnovtest"(mat(x_1; x_2; dots.v; x_n), "minVal", "maxVal") $
    #hinweis[(Achtung: $K_"krit"$ muss manuell aus Tabelle ausgelesen werden)]
  - Auf Prüfung schreiben, dass der Kolmogorov-Smirnov-Test auf dem Bleiblatt steht
]

#todo[example]

#colbreak()

== Ereignisse <ereignisse>

#deftype[Ereignisse][
  Gegeben ist eine komplizierte Situation. Nur "ja / nein"-Resultate, keine
  Messwerte, Abhängigkeit. \
  Die Frage ist oft: Mit welcher Wahrscheinlichkeit passiert etwas? "Wie gross ist die Wahrscheinlichkeit, dass ..." /
  "Wie wahrscheinlich ist es, ..." / "Wie häufig ..."
][
  + Ereignisse ableiten und hinschreiben
  + Bedingte Wahrscheinlichkeiten zuordnen
  + Gesuchte bedingte Wahrscheinlichkeiten identifizieren
  + Rechenregeln anwenden: Satz von Bayes und/oder Totale Wahrscheinlichkeit
]

#colbreak()

= TI-Nspire cheatsheet

#ti-item("Matrix erstellen", `ctrl`, `(`, math: $mat()$)
#ti-item(
  "Neue Spalte",
  `shift`,
  `enter`,
  math: $mat(x, ...)$,
  comment: "rechtes enter",
)
#ti-item(
  "Neue Zeile",
  `↵`,
  math: $mat(x; ...)$,
  comment: "enter bei buchstaben unten",
)
#ti-item("Integral", `shift`, `+`, math: $integral$)
#ti-item("Kopieren", `ctrl`, `c`)
#ti-item("Einfügen", `ctrl`, `v`)
#ti-item(
  "Gleichung auflösen",
  `menu`,
  `3`,
  `1`,
  math: $x/a+b=x$,
  res: `solve(x/a+b=x, x)`,
)
#ti-item(
  "Zahlen in Dezimalform darstellen",
  `on`,
  `5`,
  `2`,
  comment: "Berechnungsmodus=Approximiert",
)
#ti-item("Binomialverteilung", `menu`, `5`, `5`, `A`)
#ti-item("Binom", `menu`, `5`, `3`, math: $binom(n, k)$, res: `nCr(n, k)`)

#todo[
  https://github.com/jasmin-f/Zusammenfassungen/blob/main/WrStat/WrStat-Zusatzinfos.pdf
  / Binom: `menu+5+5+2`
  / Binom: `menu+5+5+3`
  ```
  script import => https://github.com/KROIA/OST_WrStat/blob/main/README.md
  ```
]

#page(columns: 3)[
  #tables.wertetabelle <wertetabelle>
  #tables.quantile-norm <quantile-norm>
  #tables.ttabelle <ttabelle>
  #tables.chi2tabelle <chi2tabelle>
  #tables.kgtabelle <kgtabelle>
  #tables.ftabelle1 <ftabelle1>
  #tables.ftabelle2 <ftabelle2>
]

#{
  set text(12pt)
  show table.cell: set text(12pt)
  set page(margin: 1cm)
  let hd = it => [= #text(12pt, it)]
  page(columns: 1, flipped: false)[
    #hd[Lineare Regression]

    #helpers.linreg
  ]
  page(columns: 1, flipped: false)[
    #hd[$T$-Test]

    #helpers.t-test
  ]
  page(columns: 1, flipped: false)[
    #hd[$chi^2$-Test]

    #helpers.chi-sq
  ]
  page(columns: 1, flipped: false)[
    #hd[Kolmogorov-Smirnov-Test]

    #helpers.kg
  ]
}
