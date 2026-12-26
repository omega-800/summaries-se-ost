# Summaries Bachelor Software Engineering at OST

[Link to summaries as a website (not being updated currently)](https://omega-800.github.io/summaries-se-ost/)

## Structure

```
.
└── ModuleName
    ├── img       # assets
    ├── info.typ  # module info
    ├── cit.bib   # citations
    ├── deck.apkg # anki deck
    ├── deck.typ  # deck sourcecode
    ├── cs.pdf    # cheatsheet
    ├── cs.typ    # cheatsheet sourcecode
    ├── doc.pdf   # summary
    └── doc.typ   # summary sourcecode
```

## Development

`nix run .#typ` is just \<./lib/scripts/typ.sh> wrapped with the required deps.

```sh
nix run .#typ -- ModuleName doc    # work on summary
nix run .#typ -- ModuleName cs     # work on cheatsheet
nix run .#typ -- ModuleName deck   # generate anki deck .apkg

nix run .#typ -- all img compile   # update all images
nix run .#typ -- all pdf compile   # update all pdfs
nix run .#typ -- all deck compile  # generate all anki decks
nix run .#typ -- web all compile   # generate website
```

## ~Stolen from~ Inspired by:

- https://github.com/grnin/Zusammenfassungen
- https://gitlab.com/Yutubi/typst-template-ost
- https://github.com/jasmin-f/Studium-Informatik
- https://github.com/Nicicalu/OST-CN2-Spick
- https://autospr.ch
