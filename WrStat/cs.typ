#import "../lib.typ": *
#import "./info.typ": info
#import "./shared.typ": *
#show: cheatsheet.with(..info, columnsnr: 4)

#todo[Punkteverteilungen]

#let hinweis = text.with(fill: colors.black)
#let exsol = (p, s) => exbox(breakable: false)[
  #p
  #v(-.5em)
  #line(length: 100%, stroke: colors.comment)
  #v(-.5em)
  #s
]
#let deftype = (t, p, s, comment: none) => defbox(
  breakable: false,
  [Aufgabenstellung #t],
)[
  / Aufgabe: #p
  / Vorgehensweise: #s
  #if comment != none {
    v(-.5em)
    line(length: 100%, stroke: colors.comment)
    v(-.5em)
    comment
  }
]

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
  + TR-Skript _"linreg"_ verwenden: $ "linreg"mat(
      x_1, y_1;
      x_2, y_2;
      dots.v, dots.v;
      x_n, y_n;
    ) $
  + Auf die Prüfung schreiben, dass die Lineare Regression auf dem Beiblatt steht
  + Formel $y(x) = a dot x + b$ mit $a$ und $b$ von linearer Regression verwenden, um Aufgabe zu lösen
]

#colbreak()

== Wahrscheinlichkeit <dichte>

#deftype[Wahrscheinlichkeit][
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

#colbreak()

== Wahrscheinlichkeitsverteilung <verteilung>

#deftype[Wahrscheinlichkeitsverteilung][
  Gegeben ist meist ein längerer Text mit Prozentzahlen \
  Die erste Frage ist meist "Wann ist ..." / "Zu welcher Zeit ..." / "Mit wie vielen ..." und die zweite
  "Wie gross ist die Wahrscheinlichkeit ..."
][
  + Erkennen, welche Verteilung verwendet werden sollte
    - _Exponentialverteilung:_ Etwas geht kaputt, Radioaktiver Zerfall, Warteschlangen
    - _Normalverteilung:_ Messungen weichen von einem Mittelwert ab
    - _Binomialverteilung:_ Ereignis tritt ein oder nicht, Person ist X $=>$ ja/nein
    - _Poissonverteilung:_ In der Aufgabenstellung steht das Wort "selten"
  + Ähnlichstes Beispiel verwenden, Formeln entsprechend aufschreiben und ausrechnen
]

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
]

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

= Theorie

== Kombinatorik

/ Disjunkte Vereinigung: $abs(A union B) = abs(A) + abs(B)$
/ Schnittmenge: $abs(A union B) = abs(A) + abs(B) - abs(A inter B)$
/ Paare/Produkt: $abs(A times B) = abs(A) dot abs(B)$

== Wahrscheinlichkeit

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

== Lineare Regression

== Wahrscheinlichkeitsverteilung

== Schätzen

== Hypothesentest

== Ereignisse

= TI-Nspire cheatsheet

#let keycombo = ks => (
  ks.map(k => box(fill: colors.comment, radius: .5em, k, inset: 1pt)).join(`+`)
)
#let ti-item = (title, ..keys, math: none, res: none, comment: none) => [
  / #title: #keycombo(keys.pos()) #{ math } #{ res } #if (
      comment != none
    ) [#hinweis[(#comment)]]
]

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
