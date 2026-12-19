#import "../lib.typ": *
#import "./info.typ": info
#import "./shared.typ": *
#show: cheatsheet.with(..info, columnsnr: 4)

#let hinweis = text.with(fill: colors.black)
#let tr-constructs-button = $ script(abs(ballot) cases(ballot, ballot)) $
#let tr-integral-button = text(
  size: .5em,
  $ integral_ballot^ballot ballot dif ballot $,
)
#let tr-cases-button = $ script(cases(ballot, ballot)) $
#let ti-key = k => box(fill: colors-l.comment, radius: .5em, k, inset: 1pt)
#let keycombo = ks => (
  ks.map(ti-key).join(`+`)
)
#let ti-item = (title, ..keys, math: none, res: none, comment: none) => [
  / #{ title }#if res != none [ #res]: #keycombo(keys.pos()) #h(1fr) #{
      math
    } #if (
      comment != none
    ) [\ #hinweis[(#comment)]]
]
#let exsol = (p, s, ..args) => exbox(..args)[
  #p
  #v(-.5em)
  #line(length: 100%, stroke: colors.comment)
  #v(-.5em)
  #s
]
#let deftype = (t, p, s, pts, comment: none, ..args) => defbox(
  [Aufgabenstellung #t],
  ..args,
)[
  / Aufgabe: #p
  / Vorgehensweise: #s
  / Punkteverteilung: #pts
  #if comment != none {
    v(-.5em)
    line(length: 100%, stroke: colors.comment)
    v(-.5em)
    [/ TI-Nspire tipps: #comment]
  }
]
#let theorybox = notbox.with(title: "Theorie")

= Vorwort

- Originalzusammenfassung (diese Zusammenfassung ist zum grössten Teil eine reformatierte Kopie
  des Originals, also gebt #link("https://github.com/grnin")[Nina Grässli] und
  #link("https://github.com/TheJanzap")[Jannis Tschan] ein paar GitHub Sterne
  für ihre Arbeit): https://github.com/grnin/Zusammenfassungen/tree/main/WrStat
- TI-Nspire Zusammenfassung: https://github.com/jasmin-f/Zusammenfassungen/tree/main/WrStat
- TI-Nspire Scripts: https://github.com/KROIA/OST_WrStat

= TI-Nspire cheatsheet

#ti-item(
  "Matrix erstellen",
  `ctrl`,
  `(`,
  math: $mat(ballot, ballot; ballot, ballot)$,
)
#ti-item(
  "Neue Spalte",
  `shift`,
  `enter`,
  math: $mat(x, ballot)$,
  comment: "rechtes enter",
)
#ti-item(
  "Neue Zeile",
  `↵`,
  math: $mat(x; ballot)$,
  comment: "enter bei buchstaben unten",
)
#ti-item("Integral", `shift`, `+`, math: $integral$)
#ti-item("Integral", tr-constructs-button, tr-integral-button, math: $integral$)
#ti-item(
  "Binomialkoeffizient",
  `menu`,
  `5`,
  `3`,
  math: $binom(n, k)$,
  res: `nCr(n, k)`,
)
#todo[
  #ti-item(
    "Binomialverteilung",
    `menu`,
    `5`,
    `5`,
    `D`,
    res: `binomPdf(n, p, k)`,
    math: $"Bi"_k (n,p)$,
  )
  #ti-item(
    "Normalverteilung",
    `menu`,
    `5`,
    `5`,
    `2`,
    res: `normCdf(x, m, s)`,
    math: $cal(N)_x (mu,sigma)$,
  )
  #ti-item(
    "Normalverteilung Invers",
    `menu`,
    `5`,
    `5`,
    `3`,
    res: `invNorm(x, 0, 1)`,
    math: $Phi^(-1) (x)$,
  )

  `nPr(n, k)`

  `mean([ ... ])`

  `median([ ... ])`

  `stdDev([ ... ])`

  `variance([ ... ])`
]
#ti-item(
  "Gleichung auflösen",
  `menu`,
  `3`,
  `1`,
  math: $x/a+b=x$,
  res: `solve(x/a+b=x, x)`,
)
#ti-item(
  "Gleichungssystem",
  tr-constructs-button,
  tr-cases-button,
  math: $cases(ballot, ballot)$,
)
#ti-item("Kopieren", `ctrl`, `c`)
#ti-item("Einfügen", `ctrl`, `v`)
#ti-item(
  "Zahlen in Dezimalform darstellen",
  `on`,
  `5`,
  `2`,
  comment: "Berechnungsmodus=Approximiert",
  math: $x/y => 0.a b c$,
)
#ti-item(
  "Zahl in Dezimalform umwandeln",
  `menu`,
  `2`,
  `1`,
  math: $x/y => 0.a b c$,
)
#ti-item(
  "Zahl in Bruch umwandeln",
  `menu`,
  `2`,
  `2`,
  math: $0. a b c => x/y$,
)

#todo[
  ```
  script import => https://github.com/KROIA/OST_WrStat/blob/main/README.md
  ```
]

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

#todo[tr hinweise bei aufgaben aktualisieren]

#colbreak()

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
][
  Punkte sind auf Teilaufgaben verteilt. Pro Erkennung von Problemtyp manchmal auch ein Punkt.
]
#theorybox[
  / Disjunkte Vereinigung: $abs(A union B) = abs(A) + abs(B)$
  / Schnittmenge: $abs(A union B) = abs(A) + abs(B) - abs(A inter B)$
  / Paare/Produkt: $abs(A times B) = abs(A) dot abs(B)$
]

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
#colbreak()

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
#exsol[
  Eine Skiverleihfirma besitzt 6 Paare weisser und 7 Paare schwarzer Skis einer bestimmten Grösse. Die Skis sind
  asymmetrisch, man kann linke und rechte Skis unterscheiden. Nach dem Sommer werden die Skis aus dem Lagercontainer
  geholt, wo sie ziemlich durcheinandergeraten sind.

  + Auf wie viele Arten können die Skis zu Paaren zusammengefügt werden?
  + Der Marketingchef findet, es dürften durchaus auch gemischfarbige Paare vermietet werden, wie viele mögliche
    Paarungen gibt es in diesem Fall?
  + Bei der Revision stellt sich heraus, dass zwei schwarze linke Skis und eine linker weisser Ski nicht mehr zu reparieren
    sind. Wie viele mögliche Paarungen gibt es jetzt noch?
][
  + $ n_S ! dot n_W ! = 7! dot 6! = 5040 dot 720 = 3628800 $
  + $ (n_S + n_W)! = (7 + 6)! = 13! = 6227020800 $
  + Hat man nur $n$ linke und $m$ rechte Skis einer gewissen Farbe, mit $n < m$, muss man zuerst aus den $m$ Skis davon
    $n$ auswählen, die man verwenden will. Das geht auf $binom(m, n)$ Arten. Davon kann man wieder $n!$ Anordnungen bilden.
    Die Gesamtzahl möglicher Paarungen ist also
    $ binom(m, n) dot n! = binom(7, 5) dot 5! = 1814400 $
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

#exsol(title: "Wortanordnungen")[
  #hinweis[Hinweis: Das deutsche Alphabet hat 5 Vokale und 21 Konsonanten.]

  + Wie viele Wörter der Länge 9 gibt es, die genau 4 benachbarte und zwei einzelne Vokale enthalten?
  + Wie viele Wörter der Länge 9 gibt es, die genau 6 benachbarte Vokale enthalten?
][
  + Die Vokalgruppen lassen sich auf 12 Arten anordnen #hinweis[(aufzeichnen und zählen)]. Die insgesamt $6$ Vokalplätze
    lassen sich auf $5^6$ Arten belegen, die $3$ Konsonantenplätze auf $26^3$ Arten. Die Gesamtzahl der Wörter wird daher
    $ 12 dot 5^6 dot 21^3 = 1736437500 $
  + Die Vokalgruppe lässt sich auf $4$ verschiedene Arten platzieren. Da es immer noch $6$ Vokalplätze und
    $3$ Konsonantenplätze gibt, ist die Gesamtzahl der Wörter daher
    $ 4 dot 5^6 dot 21^3 = 578812500 $
]

#colbreak()

#exsol(title: "Kartenspiel")[
  Ein Kartenspiel mit 52 Karten besteht aus 26 roten und 26 schwarzen Karten.
  + Auf wie viele Arten kann man das Kartenspiel mischen?
  + Auf wie viele Arten kann man das Kartenspiel mischen, so dass die oberste und die unterste Karte die gleiche Farbe haben?
  + Welcher Prozentsatz der möglichen Kartenstapel hat gleichfarbige oberste und unterste Karten?
  + Jetzt werden dem Spiel noch drei Joker-Karten hinzugefügt, die sowohl als rot als auch als schwarz betrachtet werden
    können. Auf wie viele Arten kann man das erweiterte Kartenspiel mischen, sodass die oberste und unterste Karte die gleiche
    Farbe haben?
][
  + Dies ist ein Anordnungsproblem, es gibt $52!$ solche Reihenfolgen.
  + Zunächst wählen wir eine von 52 Karten, dies wird die oberste Karte. Dann wählen wir eine Karte der gleichen Farbe,
    davon gibt es noch $25$, dies wird die unterste Karte. Die verbleibenden $50$ Karten können nun in jeder beliebiger
    Reihenfolge dazwischengelegt werden.
    $ 52 dot 25 dot 50! $
  + Dies ist der Quotient
    $ (52 dot 25 dot 50!) / 52! = 0.490 = 49% $
  + Die oberste Karte könnte nun eine Farbkarte #hinweis[(Schwarz oder Rot)] oder eine Jokerkarte sein.

    *Fall 1, Jokerkarte:* Es gibt $3$ mögliche Jokerkarten für die erste Karte, dann passt jede beliebige Karte als unterste
    Karte, davon gibt es $54$. Die verbleibenden Karten können beliebig angeordnet werden.
    $ 3 dot 54 dot 53! $

    *Fall 2, Farbkarte:* Gleich wie Aufgabe b), einfach andere Zahlen
    $ 52 dot 28 dot 53! $

    Die beiden Fälle sind disjunkt, können also addiert werden.
    $ 3 dot 54 dot 53! + 52 dot 28 dot 53! $
]

#exsol(title: "Zugwagen")[
  In einem Zugwagen gibt es $16$ Plätze, davon $8$ Fenster- und $8$ Gangplätze. Je die Hälfte ist in Fahrtrichtung gerichtet.
  Eine Gesellschaft von zwölf Personen will im Zug Platz nehmen.

  + Auf wie viele Arten können die Reisenden die Plätze annehmen?
  + Vier der Personen möchten unbedingt einen Fensterplatz haben. Auf wie viele Arten können die Reisenden nun Platz nehmen?
  + Einer Person wird übel, wenn sie nicht in Fahrtrichtung schauen kann, und benötigt einen Fensterplatz.
    Wie viele Arten gibt es nun?
][
  + Es müssen $12$ der $16$ Plätze ausgewählt werden, das ist auf $binom(16, 12)$ Arten möglich. Auf den $12$ ausgewählten
    Plätzen können die Fahrgäste auf $12!$ Arten angeordnet werden. Deshalb gilt
    $ binom(16, 12) dot 12! = 871782912000 $
  + $4$ der $8$ Fensterplätze können auf $binom(8, 4)$ Arten ausgewählt werden und die Fensterplatzfahrer in $4!$ möglichen
    Arten platziert werden. Dann werden $8$ von $12$ Plätzen für die verbleibenden Gäste gewählt und auf $8!$ Arten angeordnet.
    So ergeben sich
    $
      binom(8, 4) dot 4! dot binom(12, 8) dot 8! = 33530112000
    $
  + Die Person nimmt einen von $4$ Fensterplätzen in Fahrtrichtung ein. Die anderen $4$ Gäste werden auf die $7$ verbleibenden
    Fensterplätze platziert und anschliessen werden $7$ von den verbleibenden $11$ Plätzen gewählt.
    $
      4 dot binom(7, 4) dot 4! dot binom(11, 7) dot 7! = 5588352000
    $
]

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
][
  Methode der linearen Regression (1), Wert von $a$ (1), Wert von $b$ (1), Wert von $r$ (1),
  Beurteilung der linearen Regression (1)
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

== Wahrscheinlichkeitsdichte <dichte>

#deftype(comment: [
  Wenn Solve beim Lösen eines Integrals ein Integral zurück gibt, auszurechnende Variabel aus dem Integral herausnehmen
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
][
  Normierungsbedingung / Formel auf 1 setzen (1), Bestimmen der Variable in der Verteilungsfunktion
  $phi(x)$ (1), Erwartungswert aufschreiben (1), Erwartungswert berechnen (1), Varianzformel aufschreiben (1),
  Varianz berechnen (1)
]

#theorybox[
  Eine Zufallsvariable $X$ ist eine Funktion $X : Omega -> RR$, die einem
  Versuchsausgang $omega$ einen Wert $X(omega)$ zuordnet.

  $
    P(X=a) = & P({omega in Omega mid(|) X(omega)=a})
               = & P({X=a})
  $

  / Diskrete Zufallsvariable: Eine Zufallsvariable heisst _diskret_, wenn sie nur
    einzelne genau bestimmte Zahlenwerte $x_1, x_2, x_3, ...$ annehmen kann
  / Stetige Zufallsvariable: Eine Zufallsvariable heisst _stetig_, wenn sie
    beliebige Werte in einem Intervall annehmen kann (Wertemenge ist nicht
    diskret). $P(X=x) = 0$

  Ist $X$ eine Zufallsvariable, dann ist der _Erwartungswert_:
  $
    E(X) = & sum "Wert" dot "Wahrscheinlichkeit"
             = & sum_(omega in Omega) X(omega) dot P({omega})
                 = & sum_(i=1)^k X(A_i) dot P(A_i)
  $
  wobei $X$ konstant auf $A_i$ und $union.big A_i = omega$ sein muss.
  Der Erwartungswert ist _linear_: Sind $X, Y$ Zufallsvariablen, dann gilt
  $
            E(X + Y) = & E(X) + E(Y) \
     E(lambda dot X) = & lambda dot E(X) \
    E(f(X) dot g(Y)) = & E(f(X)) dot E(g(y)) quad && f, g : RR -> RR \
                E(c) = & c quad                   && c "eine Konstante" \
          E(X dot Y) = & E(X) dot E(Y) quad       && "falls" X "und" Y "unabhängig" \
             E(X^2) != & E(X)^2 \
  $

  Sei $A subset Omega$ ein Ereignis, dann ist die _charakteristische Funktion_ von
  $A$ eine Zufallsvariable:
  $
    chi_A : Omega -> RR, quad chi_A (omega) = cases(
      1 quad & omega in A, 0 & omega
      in.not A
    )
  $
  Ihr Erwartungswert ist
  $
    E(chi_A) space = space & chi_A (A) dot P(A) + chi_A (overline(A)) dot P(overline(A))
                             space = space & 1 dot P(A) + 0 dot (1 - P(A))
                                             space = space & P(A)
  $

  $X$ und $Y$ sind _unabhängig_, wenn die Ereignisse ${X <= x}$ und ${Y <= y}$
  unabhängig sind, also
  $
    fora(
      x\,y in RR,
      P((X <= x) and (Y <= y)) = P(X<=x) dot P(Y<=y)
    )
  $

  Zwei Zufallsvariablen $X, Y$ sind _unkorreliert_, wenn der Erwartungswert des Produktes dasselbe ist
  wie das Produkt des Erwartungswertes
  $ E(X dot Y) = E(X) dot E(Y) $

  Unabhängig $=>$ unkorreliert, unkorreliert $tr(arrow.r.double.not)$ unabhängig

  Die _Kovarianz_ misst die Stärke des Zusammenhangs zwischen zwei Zufallsvariablen.
  $ "cov"(X, Y) = E(X dot Y) - E(X) dot E(Y) $

  Bei einer grossen _positiven Kovarianz_ ist ein starker positiver/gleichläufiger Zusammenhang vorhanden
  #hinweis[(wird $X$ grösser, wird $Y$ auch grösser)], bei grosser _negativen Kovarianz_ ein starker negativer/gegenläufiger
  Zusammenhang #hinweis[(wird $X$ grösser, wird $Y$ kleiner)]. Ist das _Resultat nahe 0_, besteht kein linearer Zusammenhang.

  Die _Varianz_ ist der mittlere quadratische Abweichung vom Erwartungswert.

  $
    var(X) space = space E(X - E(X))^2
    space = space E(X^2) - E(X)^2
  $

  Für *unabhängige* Zufallsvariablen $X$ und $Y$ gilt:
  $
    var(lambda dot X) = & lambda^2 dot var(X) \
    var(X dot Y) = & var(X) dot var(Y) + var(Y) dot E(X)^2
    & + var(X) dot E(Y)^2 \
  $
  Für *unkorrelierte* Zufallsvariablen $X$ und $Y$ gilt:
  $
    var(X + Y) = & var(X) + var(Y) \
    var(X - Y) = & var(X) + var(-Y) = var(X) + var(Y) \
        var(c) = & 0                                  && c "eine Konstante"
  $

  / Ungleichung von Tschebyscheff: Ist eine Zufallsvariable $X$, dann lässt sich die Wahrscheinlichkeit, dass
    $X$ um mehr als $epsilon$ vom Erwartungswert abweicht, wie folgt abschätzen:

    $
      P(|X - mu| > epsilon) <= var(X)/epsilon^2
    $

  / Satz von Bernoulli (Gesetz der grossen Zahlen):
    Sei $X$ eine Zufallsvariable und
    die Stichprobe: $X_1, ... , X_n$ Zufallsvariablen mit gleichem Erwartungswert
    $mu = E(X)$ und gleicher Varianz wie $X$.

    Mittelwert: $M_n = (X_1 + ... + X_n)/n, quad E(M_n) = E(X), quad var(M_n) =
    var(X)/n$

    $
      P(abs(M_n - mu) > epsilon) <= var(X)/(n epsilon^2)
    $

    $=>$ Je mehr Messungen $n$, desto unwahrscheinlicher ist eine grosse Abweichung des
    Mittelwertes vom Erwartungswert.

  Die _Verteilungsfunktion_ einer Zufallsvariable $X$ beschreibt die
  Wahrscheinlichkeiten der Werte von $X$:
  $ F(x) = F_X (x) = P(X <= x) $

  Eigenschaften:
  - $F_X (x)$ ist monoton wachsend
  - $F_X (X) subset [0;1]$
  - $limits(lim)_(x -> -oo) F(x) = 0, quad limits(lim)_(x->oo) F(x) = 1$
  Wahrscheinlichkeit für das Intervall $[a,b] subset RR$:
  $P(a < X <= b) = F_X (b) - F_X (a)$

  Die Ableitung der Verteilungsfunktion heisst _Wahrscheinlichkeitsdichte_ (gibt
  es nur für stetige Zufallsvariablen).

  $
           phi(x) = & dif/(dif x) F(x) = F'(x) \
    P(a < X <= b) = & F(b) - F(a) = integral_a^b phi(x) dif x
  $
]
#colbreak()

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
      E(X^2) & = integral^infinity_(-infinity) x^2 phi(x) space dif x \
      & = integral^(-1 / 2)_(-3 / 2) a x^2 space dif x + integral^(3 / 2)_(1 / 2) a x^2 space dif x \
      & = integral^(-1 / 2)_(-3 / 2) 1 / 2 x^2 space dif x + integral^(3 / 2)_(1 / 2) 1 / 2 x^2 space dif x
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
][
  Korrekter Verteilung verwendet (1), Standardisierung (1), Werte korrekt aus Tabelle ablesen (1),
  Korrekte Gleichung für $mu$ / $sigma$ (1), $mu$ und $sigma$ korrekt berechnet
]

#todo[theory, when to choose what]

#theorybox[
  _Zentraler Grenzwertsatz_:
  Sind $X_1, X_2, ...$ identisch verteilte, unabhängige Zufallsvariablen mit
  $E(X_i) = mu$ und $var(X_i) = sigma^2$, dann gilt
  $
    S_n = & sum_(i=1)^n X_i space & => & E(S_n) = n mu quad & var(S_n) = & n sigma^2 \
    Z_n = & (S_n - n mu)/(sqrt(n) sigma) space & => & E(Z_n) = 0 quad & var(Z_n) = & 1
  $

  Für $n->oo$ strebt die Verteilung von $Z_n$ gegen die Standardnormalverteilung
  $
    lim_(n->oo) P(Z_n <= z) = Phi(z)
  $
  $=>$ Summe vieler vergleichbarer kleiner Einflüsse annähernd normalverteilt
]

#tr[Falls an der Prüfung *"selten"* steht, *muss* mit der Poisson-Verteilung approximiert werden.]

#let (
  Binomial,
  Poisson,
  Hypergeometrisch,
  Gleichverteilung,
  Exponentialverteilung,
  Normal,
  Erlang,
) = (
  dists
    .pairs()
    .map(((n, (mafs, diag))) => (
      n,
      [
        === #n

        #diag

        #notbox(title: "Formeln", mafs)
      ],
    ))
    .to-dict()
)

#Erlang

#colbreak()

#Hypergeometrisch

#colbreak()

#Gleichverteilung

/ Anwendungen: Verteilung von Zufallszahlen, keine bevorzugten Werte.

#colbreak()

#exsol(title: "Masse von Kartoffeln")[
  Selektierte Kartoffeln haben eine Masse zwischen $80$ und $100g$. Diese werden im Intervall besser mit einer
  Gleichverteilung anstatt einer Normalverteilung beschrieben.

  + Wie gross ist die Varianz der Masse einer selektierten Kartoffel?
  + Wie gross muss $n$ sein, damit man mit mindestens $10"kg"$ Kartoffeln rechnen kann?
  + Die Masse der Kartoffeln kann aber immer noch streuen. Wie gross ist die Wahrscheinlichkeit, nicht die verlangten
    $10"kg"$ zu erhalten?
][
  + $
      K = & "Masse einer selektierten Kartoffel" \
      a = & 80g, quad b = 100g, quad E(K) = mu_0 = (80 + 100) / 2 = 90g
    $

    Die Varianz einer Gleichverteilung zwischen $a$ und $b$ ist

    $ sigma^2_0 = "var"(K) = (b - a)^2 / 12 = (100 - 80)^2 / 12 = 33.333g^2 $

  + Die Masse $K_1, ..., K_n$ der $n$ Kartoffeln sind gleichverteilte Zufallsvariablen mit Erwartungswert $90g$, daher hat
    die Summe $X = K_1 + ... + K_n$ den Erwartungswert $E(X) = n dot mu_0$. Damit der Erwartungswert $10"kg"$ erreicht,
    muss $n >= 10"kg"\/mu_0$ sein:

    $
         & E(X) = n dot mu_0, quad E(X) >= 10"kg" \
      => & n = E(X) / mu_0 = (10"kg") / (90g)
           = (10000g) / (90g) = 111.11 => n = 112
    $
  + Nach dem zentralen Grenzwertsatz ist $X$ annähernd normalverteilt mit Erwartungswert $mu = n dot mu_0$ und Varianz
    $sigma^2 = n dot sigma^2_0$. Die Wahrscheinlichkeit, dass $X < 10"kg"$ ist, kann jetzt mit Standardisierung berechnet werden
    $
      P(X < 10"kg") = P(X <= 10"kg") & = P((X - mu)/sigma <= (10"kg" - mu)/sigma)
      = P(Z <= (10"kg" - mu)/sigma) \
      & = P(Z <= (10"kg" - n dot mu_0)/(sqrt(n) dot sigma_0))
      = Phi((10"kg" - n dot mu_0)/(sqrt(n) dot sigma_0))
    $

    Da das Argument $Phi$ negativ ist, gehen wir zum Komplement über #hinweis[(Achtung: Dividend und Einheiten ändern sich!)]
    $
      = & 1 - Phi((n dot mu_0 - 10"kg")/(sqrt(n) dot sigma_0)) && = 1 - Phi(
        (112 dot
        90"g" - 10"kg")/(sqrt(112) dot 33.333"g"^2)
      ) \
      = & 1 - Phi((112 dot 90"g" - 10000"g")/(sqrt(112) dot sqrt(33.333"g"))) && = 1- Phi(1.3093)
    $

    Für $n = 112$ ergibt sich
    #v(-0.5em)
    $
      P(X < 10"kg") = 1 - overbrace(
        Phi(1.3093),
        text(#1.2em, "normCdf"(-infinity, 1.3093, 0, 1))
      ) = 1 - 0.9047
      = 0.0953 = 9.53%
    $
]

#colbreak()

#Exponentialverteilung

/ Anwendungen: gedächtnislose Prozesse.
Wird verwendet für radioaktiver Zerfall oder Warteschlangen. \
$T$ ist _gedächtnislos_, wenn die Wahrscheinlichkeit, dass das Ereignis in einem Intervall eintritt, immer gleich gross ist.
Die Vergangenheit hat _keinen Einfluss_ auf den Ausgang eines Experimentes.\

#colbreak()

#exsol(title: "Komponentenlebensdauer")[
  Mittlere Lebensdauer einer Komponente ist eine Woche. Nach einem Jahr wird diese Komponente also etwa 52 mal ausgewechselt.
  Für Budgetzwecke wird angenommen, dass man mit 10 zusätzlichen Austauschaktionen pro Jahr durchkommt.

  Verwenden Sie eine geeignete, einfache Approximation, um die Wahrscheinlichkeit zu berechnen, dass das Budget nicht reicht.
][
  Jede Komponente hat eine exponentialverteilte Lebensdauer $T_1, ... , T_n$ mit $a = 1$ (Woche).
  Gefragt ist die Wahrscheinlichkeit, dass die gesamte Lebensdauer der $n$ Komponenten kleiner ist als $52$.

  $
    X = T_1 + ... + T_n, quad "gesucht:" P(X < 52)
  $

  _Approximation mit Normalverteilung_

  Eine Summe vieler kleiner Einflüsse kann mit der Normalverteilung approximiert werden. Damit gilt:
  $
      E(X) = & mu      && =n dot E(T)    && = n dot 1["Woche"]   && = n \
    var(X) = & sigma^2 && = n dot var(T) && = n dot 1["Woche"^2] && = n \
     sigma = & sqrt(n)
  $

  Standardisierung:
  $
    P(X < 52) = P(X <= 52) = P((X - mu)/sigma <= (52-mu)/sigma) = P(Z <= (52 - n)/sqrt(n))
  $

  $52 - n < 0$ ist nicht in Tabelle der Verteilungsfunktion, deshalb muss das Komplement abgelesen werden
  $
    P(Z <= (52 - n)/sqrt(n)) = 1 - P(Z <= (- 52 + n)/sqrt(n)) = 1 - P(Z <= (n - 52)/sqrt(n))
  $

  Für $n = 62$ gilt also:
  $
    & 1 - P(Z <= (62 - 52)/sqrt(62)) = 1 - overbrace(
        P(Z <= 1.27),
        text(#1.2em, "normCdf"(-infinity, 1.27, 0, 1))
      )
      = 1 - 0.89796 = 0.102 = 10.2%
  $
]

#colbreak()

#Normal

/ Anwendungen: Messwerte, Summe vieler kleiner Einflüsse mit vergleichbar grosser Varianz, Approximation der Binomialverteilung.
Modellierung vieler kleiner Einflüsse, Messwerte, wiederholte Experimente.

/ Typische Werte der Normalverteilung: #{
    let xs = lq.linspace(-3, 3, num: 100)
    let m = 0
    let s = 1
    let pdf = normpdf(m, s)
    grid(
      ..(68, 95, 99.7)
        .enumerate()
        .map(((i, p)) => {
          let j = i + 1
          let xs1 = xs.filter(x => x > m - s * j and x < m + s * j)
          diagram2dnx(
            width: 80%,
            height: 1cm,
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
/ Standardnormalverteilung: Sei $X ~ cal(N)(mu, sigma^2)$, dann ist $Z = (X - mu)/sigma$
  normalverteilt mit $E(Z) = 0$ und $var(Z) = 1$.
  $Z$ heisst _Standardnormalverteilung_ mit
  Verteilungsfunktion $Phi(z)$. $Phi(-z) = 1 - Phi(z)$

Sollte eine Frage zur Varianz bei $n$ Stichproben kommen, muss die Varianz einfach durch $n$ geteilt werden.
$ "var"(M_n) = "var"(X) / n = sigma^2 / n, sigma_1 = sqrt("var"(M_n)) $

#colbreak()

#exsol[
  Feuerwerk wird in der Silvesternacht ungefähr um Mitternacht gezündet. 5% des Feuerwerks wird schon vor 22 Uhr, 25% erst nach 1 Uhr gezündet.
  + Zu welcher Zeit erreicht die Explosionsdichte ihr Maximum?
  + Wie hoch ist die Wahrscheinlichkeit, nach 2 Uhr noch Explosionen zu hören?
][
  + Die gegebenen Wahrscheinlichkeiten sind:
    $ P(X < 22 "Uhr") = 0.05, quad P(X > 25 "Uhr") = 0.25 => P(X < 25) = 0.75 $

    Wahrscheinlichkeiten standardisieren:
    $
      P((X - mu)/sigma < (22 - mu)/sigma) = 0.05, quad P((X - mu)/sigma < (25 - mu)/sigma) = 0.75
    $

    Da wir die Wahrscheinlichkeiten schon haben, müssen wir die Werte aus der Quantiltabelle herauslesen oder
    mit TR $"invNorm"(p, 0, 1)$ erhalten.
    $
      Phi^(-1)(0.75) = & 0.6745 \
      Phi^(-1)(0.05) = & -1 dot Phi^(-1)(1 - 0.05) = -1 dot 1.6449 = -1.6449
    $

    Gleichungssystem aufstellen und dieses dann mit $"solve"()$ lösen
    $
      cases(
        (22 - mu)/sigma & = -1.6449,
        (25 - mu)/sigma & = 0.6745
      )
      quad => quad mu = 24.1276, quad sigma = 1.2934
    $

    Wandelt man $mu$ in Stunden und Minuten um, erhält man als Mittelwert 00:08 Uhr.
  + $
      P(X > 26) = P(Z > (26 - mu)/sigma) = P(Z > (26 - 24.1276)/1.2934) = P(Z > 1.4477)
    $

    Wert aus Standardnormalverteilungstabelle lesen oder mit TR $"normCdf"(-infinity, 1.4477, 0, 1)$
    $ Phi(1.4477) = 0.9261 $

    Da man nur $P(X < x)$ berechnen kann, muss noch minus 1 gerechnet werden
    $
      P(X > 26) = & 1 - P(X < 26) = 1 - P(Z < 1.4477) \
                = & 1 - 0.9261 = 0.0739 = 7.39%
    $
]

#exsol[
  8.2% aller Babies werden mit einem Geburtsgewicht unter $x_"min" = 2.5"kg"$ geboren und gelten als "low birth weight".
  Das mittlere Gewicht ist 3.5kg. Wie schwer ist ein Baby mindestens, welches schwerer als 95% aller Babies ist?
][
  Die Wahrscheinlichkeiten aus der Aufgabe herauslesen und standardisieren:
  $
    P(X <= x_"min") = 0.082, quad 0.082 = P((X - mu)/sigma <= (x_"min" - mu)/sigma) = P(Z <= (x_"min" - mu)/sigma)
  $

  Wert aus Quantil-Standardnormalverteilungstabelle lesen #hinweis[(1 - Wert rechnen, um ihn aus der Tabelle ablesen zu können,
    danach mit mal -1 wieder zurücktransformieren)] oder direkt mit TR $"invNorm"(0.082, 0, 1)$
  $ Phi^(-1)(0.082) = -1 dot Phi^(-1)(1 - 0.082) = -1 dot 1.392 = -1.392 $

  Standardabweichung $sigma$ berechnen:
  $ sigma = (x_"min" - mu) / (-1.392) = (2.5 - 3.5) / (-1.392) = 0.7184 $

  $Z$-Wert für 95%-Quantile aus der Quantilentabelle ablesen oder mit $"invNorm"(0.95, 0, 1)$:
  $ Z = Phi^(-1)(0.95) = 1.6449 $

  Das kritische Gewicht $x$ mithilfe der Standardnormalverteilungsformel berechnen:
  $
    Z = (x - mu) / sigma quad => quad 1.644 = (x - 3.5) / (0.7184) quad => quad x = 4.682"kg"
  $
]

#colbreak()

#Binomial

/ Anwendungen: Anzahl Eintreten eines Bernoulliexperimentes, z.B. Würfe eines
  fairen Würfels.
Bei einem Zufallsexperiment mit zwei möglichen Ausgängen sind die verschiedenen Versuchsausgänge binomialverteilt.

/ Normalapproximation: $X$ ist die Summe von $n$ 0-1-Einflüssen $=>$ approximativ
  normalverteilt (laut dem zentralen Grenzwertsatz) mit $mu = n p$ und $sigma^2 =
  n p (1 - p)$.

  $ => (X - mu)/sigma = (X - n p)/sqrt(n p(1 - p)) $ angenähert
  standardnormalverteilt.

//   #{
//   let n = 10
//   let p = .5
//   let xsb = range(n + 1)
//   let (fnb, _, _) = binomial(n, p)
//   let xsn = lq.linspace(0, n)
//   let (fnn, _, _, _) = normal(n * p, calc.sqrt(n * p * (1 - p)))
//   align(center, diagram2d(
//     width: 100%,
//     height: 2cm,
//     xlabel: $x$,
//     ylabel: $P$,
//     lq.bar(xsb, xsb.map(fnb), ..barstyle, label: $P(X=k)$),
//     lq.plot(xsn, xsn.map(fnn), mark: none, label: $phi(x)$),
//   ))
// }

Für $a,b in ZZ$ (de Moivre und Laplace):
Falls man eine genauere approximierung möchte, sollte man $tr(1/2)$ abziehen
oder hinzuaddieren (je nach dem ob #ty[inklusive] Grenze (also $a<=X$) oder #to[nicht]
(also $a<X$)).

#{
  show "a": tg
  show "X": tg
  show "b": tg
  $
    P(a < X <= b) = & Phi((b tr(+1/2) -n p)/sqrt(n p(1-p))) - Phi((a tr(+1/2)-n p)/sqrt(n p(1-p))) \
    P(a <= X <= b) = & Phi((b tr(+1/2) -n p)/sqrt(n p(1-p))) - Phi((a tr(-1/2)-n p)/sqrt(n p(1-p))) \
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
    width: 100%,
    height: 2cm,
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
          lq.line(
            (xa, .1),
            (x, .1),
            stroke: .25pt + colors.red,
            toe: tiptoe.stealth,
          ),
          lq.line(
            (x, .1),
            (xb, .1),
            stroke: .25pt + colors.red,
            tip: tiptoe.stealth,
          ),
        )
      })
      .join(),
  ))
}

#colbreak()

#exsol(title: "Schwurbler-Anteil")[
  An eine Verschwörungstheorie glauben 14% der Amerikaner. Ein Dorf hat 87 Einwohner.\
  Wie gross ist die Wahrscheinlichkeit, in diesem Dorf mehr als 10 Anhänger dieser Theorie zu finden?
][
  $ X = "Anzahl Anhänger im Dorf", quad n = 87, quad p = 0.14 $

  / Erwartungswert / Varianz:
    $mu = n dot p = 12.180, quad sigma = sqrt(n p(1-p)) approx 3.2365$

  / Nomalverteilungsapproximation: Standardisierung: $Z = (X - mu)\/sigma$
    $
      P(X <= 10) &approx P(Z < (overbracket(10.5, X + 1/2) - mu)/sigma)
      = P(Z < (10.5 - 12.180)/3.2365)\
      & = overbrace(P(Z < -0.5191), text(#1.2em, "normCdf"(-oo, -0.5191, 0, 1))) = 0.3018\
      => P(X > 10) &approx 1 - 0.3018 = 0.698 = 69.8%
    $

]

#exsol(title: "Würfel, Abweichung mit Grenzen")[
  Wie gross ist die Wahrscheinlichkeit, in hundert Würfen von fairen Sechserwürfeln eine um mehr als 5 von der
  erwarteten Anzahl abweichende Anzahl gerader Augenzahlen zu erhalten?
][
  $
    X = & "Anzahl gerader Augenzahlen", quad n = 100 \
    p = & 1 / 2 ("Wahrscheinlichkeit gerade Augenzahl")
  $

  / Erwartungswert / Varianz: $mu = n dot p = 50, quad sigma = sqrt(n p(1-p)) = 5$

  / Nomalverteilungsapproximation:
    $
      P(X < 45 and X > 55) & = 1 - P(45 <= X <= 55) \
          P(45 <= X <= 55) & = P((45 - mu)/sigma <= (X - mu)/sigma <= (55-mu)/sigma) \
                           & approx P((45 - 50 + 1/2)/5 <= Z <= (55 - 50 + 1/2)/5) \
                           & approx P((-5.5)/5 <= Z <= (5.5)/5) \
                           & = P(-1.1 <= Z <= 1.1)
    $

  Wert für $1.1$ aus Standardnormalverteilungstabelle lesen oder mit TR 5-5-2 $"normCdf"(-infinity, 1.1, 0, 1)$
  $
    Phi(1.1) - Phi(-1.1) = Phi(1.1)-(1-Phi(1.1)) = 0.8643 - (1 - 0.8643) = 0.7286\
    => P(X < 45 and X > 55) = 1 - 0.7286 = 0.2714 = 27.14%
  $
]

#exsol(title: [Mehr als $X$ Ereignisse])[
  $40%$ aller Kreditkartentransaktionen sind Visa-Transaktionen. Wie wahrscheinlich ist es, in einer Stichprobe von 1000
  Transaktionen _mehr als_ 430 Visa-Transaktionen zu finden?
][
  $
    X = & "Anzahl Visa-Transaktionen", quad n = 1000, quad p = 0.4 \
    Y = & "Normalverteilte Zufallsvariable"
  $

  / Erwartungswert / Varianz: $mu = n dot p = 400, quad sigma = sqrt(n p(1-p)) = sqrt(240)$

  / Normalverteilungsapproximation: $P(X <= 430) approx P(Y <= 430 + 1/2)$

    Standardisierung mit $Z = (Y - mu)\/sigma$
    $
      P((Y-mu)/sigma <= (430 + 1/2 - 400)/sigma) = P(Z <= (430.5 - 400)/sqrt(240)) = P(Z <= 1.9688)
    $

    Quantilwert berechnen mit TR: Menü-5-5-2 $"normCdf"()$
    $
      Phi^(-1)(1.9688) = "normCdf"(-infinity, 1.9688, 0, 1) = 0.97551\
      => P(X > 430) = 1 - 0.97551 = 0.02449 = 2.44%
    $

]

#colbreak()

#Poisson

/ Anwendungen: Wenn in einer (Teil-)Aufgabenstellung das Wort "selten" steht.
Für gedächtnislose Prozesse mit gleichem Parameter $a$, einer Anzahl Ereignisse mit exponentialverteilten Intervallen,
Approximation der Binomialverteilung für seltene Ereignisse, die mit Rate $lambda$ eintreten.

#colbreak()

#exsol(title: "Schwurbler-Anteil")[
  1% der Personen glauben, dass die Erde Flach ist. Wie wahrscheinlich ist es, in einem Dorf mit 87 Einwohner
  *mehr als* zwei Flacherdler hat?
][
  $ n = 87, quad p = 0.01, quad lambda = n dot p = 87 dot 0.01 = 0.87 $

  $
    P(X > 2) &= 1 - P(X <= 2)\
    P(X <= 2) &= e^(- lambda) sum^2_(k=0) lambda^k / k! = e^(-lambda) (1 + lambda + lambda^2 / 2) approx 0.9420\
    => P(X > 2) &= 1 - 0.9420 = 0.0508 = 5.08%
  $
]

#exsol(title: "6er mit 5 Würfeln")[
  Es passiert *sehr selten*, dass beim Werfen von 10 fairen Sechserwürfel genau 5 Würfel eine Fünf zeigen.
  Wie wahrscheinlich ist es, dass dies in 100 Versuchen *mehr als 2 mal* passiert?
][
  Genau fünf 5er beim Wurf von 10 Würfeln haben die Wahrscheinlichkeit $p$.

  $
         n = & 100, quad p = binom(10, 5) (1^5 dot 5^5) / 6^10 = 0.013024 \
    lambda = & n dot p = 100 dot 0.013024 = 1.3024
  $

  $
    P(Y > 2) &= 1 - P(X <= 2)\
    P(X <= 2) &= e^(- lambda) sum^2_(k=0) lambda^k / k! = e^(-lambda) (1 + lambda + lambda^2 / 2) = 0.8566\
    => P(Y > 2) &= 1 - 0.8566 = 0.1434 = 14.34%
  $
]

#exsol(title: "Mehr als X Ereignisse")[
  Betrügerische Transaktionen sind *selten*, erreichen aber etwa 1% des gesamten Zahlungsvolumens.

  Unter der Annahme, dass die Wahrscheinlichkeit einer betrügerischen Transaktion $0.1%$ ist, wie wahrscheinlich ist es,
  dass der Händler in einer Stichprobe von $1000$ Transaktionen mehr als $3$ betrügerische findet?
][
  $ n = 1000, quad p = 0.001, quad lambda = n dot p = 1000 dot 0.001 = 1 $

  $
    P(X > 3) &= 1 - P(X <= 3)\
    P(X <= 3)&= e^(- lambda) sum^3_(k=0) lambda^k / k!
    = e^(-lambda) ( 1 + lambda + lambda^2 / 2! + lambda^3 / 3!) approx 0.981012\
    => P(X > 3) &= 1 - 0.981012 = 0.018988 = 1.89%
  $
]

#colbreak()

== Hypothesentest <test>

#deftype[Hypothesentest][
  Gegeben ist eine Studie oder Untersuchung mit diversen Messdaten. \
  Die Frage ist meist "Kann man daraus schliessen ..." / "Kann damit eine Aussage über xy gemacht werden" /
  "Formulieren Sie einen Test ... "
][
  + Korrekte Testmethode auswählen und entsprechendes Beiblatt verwenden
  + Anleitung des ausgewählten Tests folgen

  #hinweis[Sinnvolles $alpha$: $0.05, 0.01, 0.001$ (Häufig $0.05$). Falls Zeit
    übrig an der Prüfung, mehrere $alpha$ vergleichen]
][
  Korrekter Test verwendet (1), Korrekte Nullhypothese (1), sinnvolles $alpha$ (1), Korrekte Werte (1),
  Festlegen, ob Nullhypothese verworfen werden kann (1), Korrekte Schlussfolgerung notieren (1)
]

#theorybox[
  + _Nullhypothese $H_0$_ #hinweis[(Nichts besonderes)] und ggf. Alternativhypothese $H_1$
    #hinweis[(Etwas besonderes)] formulieren
  + _Testgrössen_ und _Verteilung_ unter Annahme der Nullhypothese bestimmen
  + Wahl des _Signifikanzniveaus $bold(alpha)$_ #hinweis[(Oft 0.05, 0.01, 0.001)]
  + _Kritischer Wert_ für Testgrösse bestimmen, die nur mit Wahrscheinlichkeit $alpha$ erreicht wird
  + Kritischer Wert erreicht? _$bold(=> H_0)$ verwerfen_

  - _Fragestellung:_ Hilft das neue Medikament dem Patienten, schneller gesund zu werden?
  - _Nullhypothese $H_0$:_ Es ist kein Unterschied in der Genesungszeit zwischen Medikament und Placebo feststellbar.
  - _Alternativhypothese $H_1$:_ Die Genesungszeit zwischen Medikament und Placebo ist verschieden.
]

#let testdef = (wann, was, gegeben, h, b) => [
  / Wann verwenden: #wann
  / Was der Test macht: #was
  / Gegeben: #gegeben
  / Beispiel Nullhypothese $H_0$: #h

  #b
]

#colbreak()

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

#colbreak()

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
      "x2test"(mat(P(x_1), x_1; P(x_2), x_2; dots.v, dots.v; P(x_n), x_n), alpha)
    $
  - Auf Prüfung schreiben, dass der $chi^2$-Test auf dem Beiblatt steht
]

#exsol[
  Bei einer Untersuchung der Häufigkeit von Verkehrsunfällen in verschiedenen Altersgruppen wurden
  folgende Zahlen für die Anzahl der Unfälle verursacht durch eine standardisierte Anzahl Lenker in
  jeder Kategorie gefunden:

  #table(
    columns: (auto, ..(1fr,) * 6),
    [Altersgruppe], [17–20],
    [21–30], [31–40],
    [41–50], [51–60],
    [über 60], emph[Anzahl Unfälle],
    [45], [39],
    [25], [29],
    [26], [25],
  )
  Kann man daraus ableiten, dass Junglenker mehr Unfälle verursachen?
][
  / Nullhypothese $H_0$: Unfälle sind in allen Alterskategorien gleich häufig.
  $
    "x2test"(mat(
        1/6, 45;
        1/6, 39;
        1/6, 25;
        1/6, 29;
        1/6, 26;
        1/6, 25;
      ), 0.05) => H_0 "Verwerfen", quad "x2test"(mat(
        1/6, 45;
        1/6, 39;
        1/6, 25;
        1/6, 29;
        1/6, 26;
        1/6, 25;
      ), 0.01) => H_0 "Lassen"
  $
  Es gibt in den Daten also einen Hinweis darauf, dass
  Junglenker vielleicht mehr Unfälle verursachen, aber wirklich sicher sein kann man da nicht.
]

#todo[example]

#colbreak()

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

== Ereignisse / Wahrscheinlichkeit <ereignisse>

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
][
  Wahl geeigneter Ereignisse (1), Wahrscheinlichkeiten korrekt zuordnen (1), Korrekte Sätze anwenden (1-2), Gesuchte Wahrscheinlichkeiten berechnen (Rest)
]

#exsol(title: "Monty-Hall-Problem")[
  / Experiment:
    Es gibt drei Türen. Hinter einer ist ein Auto, hinter den anderen beiden eine
    Ziege.

    + Spieler wählt eine Tür (erste Wahl).
    + Spielleiter öffnet eine Tür, hinter der sich eine Ziege verbirgt.
    + Spieler kann bei der Wahl bleiben oder die Tür wechseln.

    Soll der Spieler bei der Wahl bleiben oder die Tür wechseln?
][
  / Ereignisse:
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

  / Spielstrategien:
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
]

#exsol(title: "Positiver HIV-Test")[
  / Experiment:
    Ein HIV-Test ist nicht immer zuverlässig, er kann einer erkrankten Person ein negatives Resultat liefern oder umgekehrt.
    Ist das Auftreten des gesuchten Ereignis seltener als die Fehlerquote, ist der Test schlechter als 50%.
  / Ereignisse:
    $
      Omega = &{ "Alle Testausgänge" } \
      H = &{ "Person mit HIV infiziert" } && tr(P(H)) = 0.001 \
      T = &{ "Test positiv" } && tg(P(T|H)) = 0.999 \
      P(overline(T)|overline(H)) = &{ "negat. Test bei gesunder Pers." } = 0.9999
    $
][
  / Totale Wahrscheinlichkeit für positiven Test, egal ob infiziert:
    $
      P(T) & = tg(P(T|H)) dot tr(P(H)) +  && ty(P(T|dash(H)))
                                             dot to(P(dash(H))) \
           & = tg(P(T|H)) dot tr(P(H)) +  && underbrace(
                                               (1 - td(P(dash(T)|dash(H))))
                                               dot (1 - to(P(H))), "Umkehren des Ereignisses in bekannte Werte"
                                             ) \
           & = tg(0.999) dot tr(0.0001) + && 0.0001 dot 0.9999 = 0.00019899
    $

  / Wahrscheinlichkeit, bei positivem Test infiziert zu sein:
    $
      P(H|T) = P(T|H) dot P(H)/P(T) = 0.999 dot display(0.0001/0.00019899) = 0.502
    $
]

#colbreak()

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

#colbreak()

#exsol(title: "Bedingte Wahrscheinlichkeit, Satz von Bayes")[
  #grid(
    columns: (auto, 1fr),
    table(
      columns: 4,
      align: (x, y) => { if (x > 1 and y > 0) { right } else { auto } },
      [Bereich], [Shirtfarbe], [Bestand], [Tot],
      [Command], ty[gold], [55], [9],
      [Science], td[blau], [136], [7],
      [Engineering], tr[rot], [149], [6],
      [Security], to[rot], [90], [18],
      [*Total*], [], [430], [40],
    ),
    diagram2dbx(
      yaxis: (stroke: none, ticks: none),
      xaxis: (stroke: none, ticks: none),
      height: 1.75cm,
      width: 100%,
      lq.place(.95, 4, [*$Omega$*]),
      lq.place(.95, 3, [*$T$*]),
      lq.place(.1, 0, [Security], align: left),
      lq.place(.1, 1, [Engineering], align: left),
      lq.place(.1, 2, [Science], align: left),
      lq.place(.1, 3, [Command], align: left),
      lq.hbar(
        width: 100%,
        (1, 1, 1, 1),
        range(4).rev(),
        fill: (colors.yellow, colors.darkblue, colors.red, colors.orange).map(
          c => c.darken(20%),
        ),
      ),
      lq.hbar(
        width: 100%,
        ((55 - 9) / 55, (136 - 7) / 136, (149 - 6) / 149, (90 - 18) / 90),
        range(4).rev(),
        fill: (colors.yellow, colors.darkblue, colors.red, colors.orange).map(
          c => c.lighten(50%),
        ),
      ),
    ),
  )

  / Ereignisse: $
      Omega = &{"Alle Besatzungsmitglieder"} quad
      &&G &&= {"Command"} quad
      &&B &&= {"Science"} \
      T = &{"kommt um"}
      &&R &&= {"Redshirts"}
      &&S &&= {"Security"}
    $
  + Was ist die Wahrscheinlichkeit, dass ein Toter ein rotes Shirt trägt?
  + Was ist die Wahrscheinlichkeit, dass ein Redshirt umkommmt?
][
  + $ P(R|T) = P(R inter T)/P(T) = 6/40 = 0.15 $
  + $
      &P(R|T) = P(R inter T)/P(T) dot underbrace(P(R)/P(R), "erweitern")
      = underbrace(P(T inter R)/P(R) dot P(R)/P(T), "umstellen")
      = underbrace(P(T|R), "einsetzen") dot P(R) / P(T) \
      => &P(R|T) = P(T|R) dot P(R)/P(T) = 0.15 dot (90/430)/40 approx 0.0007848837209
    $
]

#page(columns: 3)[
  #tables.wertetabelle <wertetabelle>
  #tables.kgtabelle <kgtabelle>
  #tables.ttabelle <ttabelle>
  #tables.quantile-norm <quantile-norm>
  #tables.chi2tabelle <chi2tabelle>
]

#{
  let (f1, f2, f3) = (tables.mkftables)(10)
  page(columns: 1, f1)
  page(columns: 2, [#f2 #f3])
}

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
