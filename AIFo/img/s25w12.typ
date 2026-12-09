#import "./_fig.typ": *
#let fnt = i18n-fonts(language: "en", fsize: 11pt)
#set text(..fnt.font)
#show lq.selector(lq.diagram): set text(..fnt.math-f)
#show lq.selector(lq.tick-label): set text(size: 11pt - 4pt)
#show lq.selector(lq.legend): set grid(gutter: .25em)
#set page(width: 36em, height: 11.5em, margin: 4pt)
#fig-s25w12()
