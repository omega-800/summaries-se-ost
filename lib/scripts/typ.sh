#!/usr/bin/env bash

# deps: tanki-rs (+env), shiroa (+env), typst (+env), zathura, fd, feh, xdg-open
#
# TODO: &

help() {
  printf "Usage: %s [all|web|MODULE] [all|pdf|doc|cs|img|deck] [develop|compile|open|watch]\n" "$0"
}

{ [ "$1" = "--help" ] || [ "$1" = "-h" ]; } && help && exit 1

mod="${1:-all}"
type="${2:-doc}"
action="${3:-develop}"

modules=$(fd info.typ --exclude template | cut -d'/' -f1)

trap 'kill 0' SIGINT 

compile() {
  local cmd

  cmd=$([ "$3" = watch ] && printf "watch" || printf "compile")

  printf "%s %s %s\n" "$cmd" "$1" "$2"

  if [ "$2" = "doc" ] || [ "$2" == "cs" ]; then 
    typst "$cmd" "$1/$2.typ" --root . --features html
  elif [ "$1" = "web" ]; then 
    shiroa build --path-to-root /summaries-se-ost/ --root . --mode static-html # --package-path "${unpublished-typst-deps}"
  elif [ "$2" = "deck" ]; then
    tanki-rs "$1/$2.typ" --root . --features html
  else
    typst "$cmd" --format svg "$1/img/$2.typ" "$1/img/$2.svg" --root . --features html
  fi
}

open() {
  printf "open %s %s\n" "$1" "$2"

  if [ "$2" = "doc" ] || [ "$2" == "cs" ]; then 
    zathura "$1/$2.pdf"
  elif [ "$1" = "web" ]; then 
    xdg-open summaries-se-ost/index.html
  elif [ "$2" != "deck" ]; then
    # TODO: feh img/*.svg
    feh "$1/img/$2.svg"
  fi
}

act() {
  if [ "$3" = develop ]; then 
    open "$@" & compile "$1" "$2" watch
  elif [ "$3" = open ]; then 
    open "$@"
  else
    compile "$@"
  fi
}

_formod() {
  local docs css decks imgs things

  docs=$(fd --full-path "$1/doc.typ" --exclude template | cut -d'/' -f2 | cut -d'.' -f1)
  css=$(fd --full-path "$1/cs.typ" --exclude template | cut -d'/' -f2 | cut -d'.' -f1)
  decks=$(fd --full-path "$1/deck.typ" --exclude template | cut -d'/' -f2 | cut -d'.' -f1)
  imgs=$(fd --full-path "$1/img/[^_].*\.typ" | cut -d'/' -f3 | cut -d'.' -f1)
  things=""
  if [ "$2" = doc ]; then
    things="$docs"
  elif [ "$2" = cs ]; then
    things="$css"
  elif [ "$2" = deck ]; then
    things="$decks"
  elif [ "$2" = img ]; then
    things="$imgs"
  fi
  # TODO: feh img/*.svg
  for f in $things; do
    act "$1" "$f" "$3"
  done
}

formod() {
  local t

  if [ "$type" = all ]; then 
    for t in img doc cs deck; do 
      _formod "$1" "$t" "$3"
    done
  elif [ "$type" = pdf ]; then 
    for t in img doc cs; do 
      _formod "$1" "$t" "$3"
    done
  else
    _formod "$@"
  fi
}

dothething() {
  local m

  if [ "$mod" = all ]; then
    for m in $modules; do 
      formod "$m" "$type" "$action"
    done
  elif [ "$mod" = web ]; then
    act "$mod" "$type" "$action"
  else
    formod "$mod" "$type" "$action"
  fi
}

_completion_bash() {
  cat <<'EOF'
_typ_completion() {
  local cur prev modules types actions

  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD-1]}"

  case "$COMP_CWORD" in
    1)
      modules=$(fd info.typ --exclude template 2>/dev/null |
        cut -d'/' -f1 | sort -u)
      COMPREPLY=( $(compgen -W "all web $modules" -- "$cur") )
      ;;
    2)
      types="all pdf doc cs img deck"
      COMPREPLY=( $(compgen -W "$types" -- "$cur") )
      ;;
    3)
      actions="develop compile open watch"
      COMPREPLY=( $(compgen -W "$actions" -- "$cur") )
      ;;
    *)
      COMPREPLY=()
      ;;
  esac
}

complete -F _typ_completion typ
EOF
}
_completion_zsh() {
  cat <<'EOF'
#compdef typ

_typ() {
  local state
  local -a modules

  _arguments -C \
    '1:module:->modules' \
    '2:type:->types' \
    '3:action:->actions'

  case "$state" in
    modules)
      modules=( ${(f)"$(fd info.typ --exclude template 2>/dev/null | cut -d'/' -f1 | sort -u)"} )
      compadd -- all web "${modules[@]}"
      ;;
    types)
      compadd -- all pdf doc cs img deck
      ;;
    actions)
      compadd -- develop compile open watch
      ;;
  esac
}

_typ "$@"
EOF
}

if [ "${1-}" == completion ]; then
  if [ "${2-}"  == zsh  ]; then
    _completion_zsh
  elif [ "${2-}" == bash ]; then
    _completion_bash
  fi
else
  dothething
fi
