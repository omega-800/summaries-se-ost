#import "../lib.typ": *
#import "./info.typ": info
#import "./shared.typ": *
#show: cheatsheet.with(..info)

= Kombinatorik

= Wahrscheinlichkeit

= Lineare Regression

= Wahrscheinlichkeitsverteilung

= Schätzen

= Hypothesentest

= TI-Nspire cheatsheet

/ Matrix erstellen: `ctrl+(`
  / Neue Spalte: `shift+enter` (rechtes enter)
  / Neue Zeile: `↵` (enter bei buchstaben unten)
/ Integral: `shift++`
/ Kopieren: `ctrl+c`
/ Einfügen: `ctrl+v`
/ Gleichung auflösen: `menu+3+1` Bsp: `solve(x/a+b=x, x)`
/ Zahlen in Dezimalform darstellen: `on+5+2` Berechnungsmodus=Approximiert

#todo[
  https://github.com/jasmin-f/Zusammenfassungen/blob/main/WrStat/WrStat-Zusatzinfos.pdf
  / Binomialverteilung: `menu+5+5+A`
  / Binom: `menu+5+3`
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
