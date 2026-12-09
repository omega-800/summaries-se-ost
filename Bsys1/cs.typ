#import "../lib.typ": *
#import "./info.typ": info

#show: cheatsheet.with(..info, fsize: 5pt)

#let grid-base = grid.with(
  gutter: 0pt,
  inset: .5em,
  align: center + horizon,
)
#let grid-bits = grid-base.with(
  columns: (6em, ..range(16).map(_ => 2em)),
  rows: 2em,
  stroke: (x, y) => if y == 1 and x > 0 { 1pt },
)
#let grid-mem = grid-base.with(
  columns: (4em, ..range(16).map(_ => 1.5em)),
  rows: 1.5em,
  stroke: (x, y) => if x > 0 {
    if (4, 8).contains(y) {
      (bottom: 1pt, x: colors-l.comment)
    } else {
      (bottom: colors-l.comment, x: if y > 0 { colors-l.comment })
    }
  },
)
#let grid-cache = grid-base.with(
  columns: (1.5em, 1.5em, 2.5em, 6.5em, 4.5em),
  rows: 1.5em,
  stroke: (x, y) => if x > 0 and x < 4 and y > 0 { 1pt },
  fill: (x, y) => if x == 3 and y > 0 { colors-l.comment },
)

= Prozessor

/ Adressbus: Adresse der zuzugreifenden Speicherzelle
/ Datenbus: Daten, die aus Speicherzelle gelesen wurde/geschrieben werden soll
/ Steuersignale: Geben an, was getan werden soll
/ Register: Speicher im Prozessor
/ Operation: Prozessorspezifisch, haben $0..n$ Operanden
/ Instruktion: Kombination von Operation + Operanden
/ Sequenzen: Hart-codiert im Prozessor oder Hauptspeicher
/ Zyklus: Prozessor, über mehrere Takte hinweg:
  + Fordert Instruktion ab Adresse vom IP an
  + Decodiert Operation und Operanden aus Instruktion
  + Wählt mit Operation korrespondierenden Baustein aus
  + Aktiver Baustein liest ggf. aus den Registern
  + Aktiver Baustein führt ggf. Berechnung aus
  + Aktiver Baustein schreibt ggf. in die Register
  + Erhöht Befehlszeiger entspr. der Länge der Instruktion

= Maschinencode
#grid(
  columns: 2,
  [/ Byte: 1 Byte / 8 Bit],
  [/ Word: 2 Byte / 16 Bit],
  [/ D(ouble)word: 4 Byte / 32 Bit],
  [/ Q(uad)word: 8 Byte / 64 Bit],
  grid.cell(colspan: 2)[/ D(ouble) Q(uad)word: 16 Byte / 128 Bit],
)
Kleinste Einheite ist ein Byte (8 Bit). Ein einzelnes Bit muss immer mit dem
gesamten Byte verarbeitet werden.
#table(
  columns: (1fr, 1fr),
  table-header([Big-Endian], [Little-Endian]),
  [Von rechts nach links $<-$ \
    Zahlen beginnen mit dem "grossen Ende", dem _MSByte_
  ],

  [Von links nach rechts $->$ \
    Zahlen beginnen mit dem "kleinen Ende", dem _LSByte_
  ],

  bytes-tbl(
    [00],
    [00],
    [80],
    [85],
    extra: (
      grid.cell(colspan: 3, stroke: none)[],
      [Byte],
      grid.cell(colspan: 2, stroke: none)[],
      grid.cell(colspan: 2)[Word],
      grid.cell(colspan: 4)[DWord],
    ),
    show-addr: false,
    show-i-addr: false,
    show-byte: false,
  ),

  bytes-tbl(
    [00],
    [00],
    [80],
    [05],
    extra: (
      [Byte],
      grid.cell(colspan: 3, stroke: none)[],
      grid.cell(colspan: 2)[Word],
      grid.cell(colspan: 2, stroke: none)[],
      grid.cell(colspan: 4)[DWord],
    ),
    big-endian: false,
    show-addr: false,
    show-i-addr: false,
    show-byte: false,
  ),
)

= Assembly

Traditionell arbeitet der NASM im 16-Bit-Modus, Operationen haben hier andere
Opcodes als im 64-Bit-Modus. #box(```asm BITS 64```)

/ Aktueller Offset: (Adresse) `$`
/ Label: Werden nicht in Maschinencode übersetzt
/ Flat-Form binaries: Bytesequenz ohne Zusatzinformationen
/ Objekt-Dateien: Beinhalten Metadaten, u.a. Symboltabelle
/ Exportierte Symbole: mit ```asm global``` deklarierte Label
/ Importierte Symbole: mit ```asm extern``` deklarierte Label, haben keinen
  definierten Wert innerhalb der Objekt-Datei

== Symboltabelle

#grid(
  columns: 2,
  ```asm
  global x, y
  extern z
  dq 0, 0
  w: dq 0x12345678
  x: dq 0xCAFEFACE
  y: dq z
  ```,
  [#grid(
      columns: (1.5fr, 1fr, 1fr, 2.5fr, 1fr),
      gutter: .25em,
      ..(
        [Offset],
        [Attribute],
        [Sektion],
        [Zusatzinformationen],
        [Name],
      ).map(
        i => text(size: .75em)[*#i*],
      ),
      `00000010`, `l`, `.text`, `00000000`, `w`,
      `00000000`, ` `, `*UND*`, `00000000`, `z`,
      `00000018`, `g`, `.text`, `00000000`, `x`,
      `00000020`, `g`, `.text`, `00000000`, `y`,
    )
    Attribute: (g)lobal, (l)ocal. \
    Externes Label `z` ist `*UND*` (undefined)
  ],
)

== Register

/ General Purpose: Kann nach belieben verwendet werden
/ Special Purpose: Wird für einen spezifischen Zweck verwendet, nur gewisse
  Operationen können darauf zugreifen

#[
  #set text(size: .75em)
  #align(center, bytes-tbl-custom(
    [],
    [],
    [],
    [],
    [],
    [],
    [AH],
    [AL],
    extra: (
      grid.cell(colspan: 6, stroke: none)[],
      grid.cell(colspan: 2)[AX],
      grid.cell(colspan: 4, stroke: none)[],
      grid.cell(colspan: 4)[EAX],
      grid.cell(colspan: 8)[RAX],
    ),
  ))
]

=== Allzweckregister (GPR)

#grid(
  columns: 2,
  [/ RAX: Accumulator (Rechenop.)], [/ RCX: Counter (Schleifen/String)],
  [/ RDX: Pointer (I/O)], [/ RBX: Datenpointer],
  [/ RSI, RDI: Quell- und Zielindizes für Stringoperationen],
  [/ RSP: Stackp. (Adresse des allozierten Stacks)],

  [/ RBP: Basep. (Stackframe)], [/ R8 - R15: Zusätzliche Reg.],
)

=== Spezialregister (SPR)

/ RIP: Instruction Pointer, zeigt auf die nächste Instruktion
/ SS, CS, DS, ES, FS, GS: Segment Register
/ RFLAGS: Flags die spezifische Situationen markieren
/ CR0 - CR15: Control-Registers um die CPU zu konfigurieren
/ GDTR: Enthält die Adresse der GDT - verwendent für VM
/ LDTR: Enthält die Adresse der LDT - verwendent für VM
/ IDTR: Enthält die Adresse der IDT - verwendent für VM
/ TR: Enthält die Adresse des TSS - für Task Switching

64-Bit ISA (SPL, BPL, SIL und DIL) Instruktionen haben REX Präfix. Bsp:
```asm mov ah, sil``` entspricht ```asm REX mov ah, sil```

=== Datentransfer-Operationen

```asm mov ziel, quelle ```

In ein _Register_ kann man kopieren:
#table(
  columns: (.5fr, 1fr, 1fr),
  table-header([Woher], [Befehl], [Auswirkung]),
  [Andere Reg.],
  [ ```asm mov rax, rbx``` ],

  [Inhalt `rax`=Inhalt `rbx`], [Eine Konstante], [ ```asm mov rax, 0x8000``` ],

  [Inhalt `rax`=`8000h`], [Vom Speicher], [ ```asm mov rax, [0x8000]``` ],

  [Inhalt `rax`=Inhalt `800[0..7]h`],
)

In den _Speicher_ kann man kopieren:
#table(
  columns: (.5fr, 1fr, 1fr),
  table-header([Woher], [Befehl], [Auswirkung]),
  [Andere Reg.],
  [ ```asm mov [0x800], rbx``` ],

  [Inhalt `800[0..7]h`=Inhalt `rax`],
  [Konstante],
  [ ```asm mov qword [0x8000], 5``` ],

  [Inhalt `800[0..7]h`=`5`],
)
aber *nicht* direkt vom Speicher in den Speicher.
Operandengrössen mit `byte,word,dword,qword` angegeben. Operanden müssen
gleich gross sein.

=== Adressierung

#grid(
  columns: 2,
  [/ Displacement: `[a]` Adresse `a` der Stelle folgt direkt],
  ```asm mov rax, [0x8000] ```,

  [/ Base (Register): `[r]` Adresse der Stelle steht im Register `r`],
  ```asm
  mov rbx, 0x8000
  mov rax, [rbx]
  ```,

  [
    / Scaled Index: `[i*s]` Adresse `i*s` besteht aus Index `i` (Register) skaliert
      Konstante `s` (1,2,4 oder 8)
  ],
  ```asm
  mov rcx, 0x1000
  mov rax, [rcx * 8]
  ```,

  [
    / Jede Summe der drei vorherigen: Alle drei Adressierungsmodi können beliebig
      addiert werden
  ],
  ```asm
  mov rcx, 0x1000
  mov rax, [0x2000
        + rcx * 2]
  ```,
)

== Linker

Assembler erzeugt aus `asm`-Dateien Objekt-Dateien. Linker `ld`
erstellt daraus Executable. Std.-Einsprungspunkt: ```asm _start:```

=== Syscalls

```asm syscall``` übergibt die Ausführung an das OS. In ```asm rax``` übergibt
man den Code, in ```asm rdi, rsi, rdx, r10, r8, r9``` die Parameter.
```asm
mov rax, 60     ; syscall exit
mov rdi, 0      ; exit code
syscall
```

= C

#{
  let node = node.with(inset: 1pt, stroke: .5pt)
  diagram(
    spacing: (0pt, 0pt),
    node((0, 0), `.c`, stroke: none),
    node((1, 0), shape: fletcher.shapes.chevron, [Präprozessor]),
    node((2, 0), `.c`, stroke: none),
    node((3, 0), shape: fletcher.shapes.chevron, [Compiler]),
    node((4, 0), `.asm`, stroke: none),
    node((5, 0), shape: fletcher.shapes.chevron, [Assembler]),
    node((6, 0), `.o`, stroke: none),
    node((7, 0), shape: fletcher.shapes.chevron, [Linker]),
    node((8, 0), `exe`, stroke: none),
  )
}

/ Präprozessor: Kommentare, macros, directives, tokenization. Mehrere
  Durchläufe, jedes mal gesamte Datei einmal.

#todo[tokens?]

```c #include <file.h>``` sucht nur in den Systemverzeichnissen \
```c #include "file.h"``` erst aktuelles Verzeichnis, dann System \
Wird alles zu einer _Translation Unit_ zusammengeführt. \
Taucht eigener Makroname in der Ersetzung auf, wird er nicht ersetzt, um
infinite Rekursion zu verhindern.

/ Compiler: übersetzt eine C-Datei in eine Assembler-Datei.
Deklarationen haben keinen Einfluss auf erzeugten Byte-Stream
(ähnlich wie Label in Assembler).
#tr(sym.crossmark) Mehrfache definition
#tg(sym.checkmark) Mehrfache deklaration (solange gleiche Typsignatur)

=== Variablen

/ global:
  Speicher wird fix reserviert, die ohne Initialwert werden mit 0 initialisiert,
  standardmässig exportiert:\ ```c int c = 5; ``` entspricht in Assembler
  #h(1fr) ```asm global c``` \
  #h(1fr) ```asm c: dd 5 ```
/ extern:
  Globale Variablen, die aus anderen Objekt-Dateien verwendet werden sollen:
  ```c extern int c; ```
  entspricht in Assembler
  ```asm extern c ```
/ static:
  Variablen, die nicht exportiert werden sollen:
  ```c static int c = 5; ```
  entspricht in Assembler:
  ```asm c: dd 5 ```

#table(
  columns: (1fr, 1fr, 2fr, 1fr),
  [Bez. `.o`],
  [Dekl. `.asm`],
  [Bez. `.c`],
  [Dekl.
    `.c`],

  `lokal`, ``, [`global` internal Linkage], `static`,
  `global`, `global`, [`global` external Linkage], ``,
  ``, `extern`, `extern`, `extern`,
)

#exbox[
  ```c
  // a.c            // Kompiliert und Linkt, kann aber
  extern int x;     // crashen. Bestenfalls passiert
  // b.c            // ein segfault. -> in .h Files
  short x;          // definieren, überall inkludieren
  // c.c
  static int x = 4; // Compiler legt Speicher an
  extern int x;     // extern int x macht nichts
  ```
]

/ Objekt: Ein zusammenhängender Speicherbereich. Inhalt kann verschieden
  interpretiert werden.
/ Wert: Genaue Bedeutung des Inhalts, wenn Typisiert

=== Typen

C kennt verschiedene Typen:
Basistypen,
Abgeleitete Typen,
Enums \
Jeder Typ ```c T``` hat feste Objektgrösse ```c sizeof(T)```, wird in Vielfachen
von ```c char``` angegeben, genaue Grösse in ```c CHAR_BIT``` in
```c <limits.h>```. Bsp: ```c sizeof(T) * CHAR_BIT```.
Bei Operationen erzwingt C Typgleichheit der Operanden. \
Compiler kann statische checks durchführen, richtige Grösse für Objekte
allozieren, richtige Operationen auswählen, z.B. unsigned/signed. \
Typen hängen in C von der verwendeten Maschine (und dem Compiler) ab,
insbesondere ihre Grösse.

#table(
  columns: (auto, 1fr),
  [Typ], [Grösse],
  ```c char```, [$>= 8$ Bit],
  ```c short int```, [$>= 16$ Bit],
  ```c int```,
  [$>= 16$ Bit $and >=$ ```c short```, "natürliche" Grösse der Arch.],

  ```c long int```, [$>= 32$ Bit $and >=$ ```c int```],
  ```c long long int```, [$>= 64$ Bit $and >=$ ```c long```],
)

#todo[char/signed/unsigned?]


/ Dezimalzahl: Folge von Ziffern (`0..9`), die *nicht* mit `0` beginnt
/ Oktalzahl: Folge von Ziffern (`0..7`), die mit `0` beginnt
/ Hexadezimalzahl: Folge von Ziffern (`0..F`), die mit `0x` beginnt

Typen-Suffixe können angehängt werden: `l,ll,u,ul,ull`. Inferrierte Typ ist der
kleinste, in den Konstante passt, mind. ```c int```

Expliziter cast: ```c int x = 5; long y = (long) x;```

= Arithmetische und Logische Operationen

Alle Operationen können ausschliesslich aus NAND dargestellt werden. Sie sind
leicht als Transistoren zu realisieren.

== Logische Operationen

=== Assembler

Auf Intel 64 ist das Ziel gleichzeitig ein Operand:
$
  & #```asm not z```         && =      && z <- overline(z) \
  & #```asm and z, q``` quad && = quad && z <- z and q \
  & #```asm or  z, q```      && =      && z <- z or q \
  & #```asm xor z, q```      && =      && z <- z xor q \
$

Bitweise Operatoren agieren ohne Interpretation der Operanden als Gesamtzahl
(signed und unsigned).
Bei manchen Instruktionen kann die Grösse nicht abgeleitet werden, z.B.
```asm not [myvar]```. In diesem Fall muss man einen size specifier hinzufügen,
z.B.
```asm not word [myvar]```

=== C

Bitweise Operatoren entsprechen direkt den Assembler-Ops:

$
  & #```c x =   ~ z```      && =      && x <- overline(z) \
  & #```c x = z & q``` quad && = quad && x <- z and q \
  & #```c x = z | q```      && =      && x <- z or q \
  & #```c x = z ^ q```      && =      && x <- z xor q \
$

Logischen Operatoren bedeuten etwas anderes:

$
  & #```c x =   !  z``` && = && x <- cases(1 "if" z = 0, 0 "otherwise") \
  & #```c x = z && q``` quad && = quad && x <- cases(1 "if" z != 0 and p != 0, 0 "otherwise") \
  & #```c x = z || q``` && = && x <- cases(1 "if" z != 0 or p != 0, 0 "otherwise") \
$
Typ dieser Ausdrücke ist immer ```c int```, der Wert immer `0` oder `1`.

== Arithmetische Operationen

=== Assembler

Dank des Zweierkompl. sind diese Ops für (un-)signed gleich

$
  & #```asm add z, q``` quad && = quad && z <- z + q \
  & #```asm sub z, q``` && = && z <- z - q \
  & #```asm adc z, q``` && = && z <- z + q + c \
  & #```asm sbb z, q``` && = && z <- z - q - c \
  & #```asm neg z``` && = && z <- 0 - z && quad "Zweierkomplement" \
  & #```asm inc z``` && = && z <- z + 1 \
  & #```asm dec z``` && = && z <- z - 1 \
$

$c$ ist das Carry-Flag, z.B. bei vorherigen Addition gesetzt

/*
=== C

$
  & #```c z = q +  p``` quad && = quad && z <- q + p \
  & #```c z = q -  p```      && =      && z <- q - p \
  & #```c z =   -  q```      && =      && z <- 0 - q \
  & #```c z =   ++ q```      && =      && z <- q + 1,quad && q <- q + 1 \
  & #```c z = q ++  ```      && =      && z <- q,quad     && q <- q + 1 \
  & #```c z =   -- q```      && =      && z <- q - 1,quad && q <- q - 1 \
  & #```c z = q --  ```      && =      && z <- q,quad     && q <- q - 1 \
$
*/

== Links- und Rechts-Shift

Links-Shift um $m$ Bits: $dot 2^m$, Rechts-Shift um $m$ Bits: $div 2^m$ \
Im Zweierkomplement mit $4$ Bit: $1110b div 2 = 0111b = 7 != −1$ \
`>>` mit Sign-Extension heisst "Arithmetischer Rechts-Shift".

=== Sign-Extension

#todo[
  Wird eine $n$-Bit-Zahl auf eine $n + m$-Bit-Speicherstelle kopiert, werden die
  $m$ oberen Bits auf $0$ gesetzt. Bei einer Zahl im Zweierkomplement ändert
  sich dadurch aber die Bedeutung. Z.B. $4$ Bit auf $8$ Bit kopieren:
  $ b = −1 = 1111b => 0000 space 1111b = 15d != −1 = 1111 space 1111b $
  Statt einer $0$ muss überall eine $1$ kopiert werden. Dieser Vorgang heisst
  _sign extension_: das Vorzeichen wird auf alle zusätzlichen Bits ausgedehnt.
  Die Sign-Extension wird *nicht* in allen Befehlen automatisch ausgeführt (z.B.
  ```asm mov```).
]

=== Assembler

Rotates füllen statt mit $0$ oder $1$ mit ursprünglichen Bits auf.

$
  & #```asm shl z, i``` quad && = quad && z <- z dot 2^i \
  & #```asm shr z, i``` && = && z <- z dot 2^(-i) && z "unsigned" \
  & #```asm sar z, i``` && = && z <- z dot 2^(-i) && z "signed" \
  & #```asm rol z, i``` && = && z <- "Left-Rotate" i "Bits" \
  & #```asm ror z, i``` && = && z <- "Right-Rotate" i "Bits" \
$

=== C

$
  & #```c q << p``` quad && = quad && z <- q dot 2^p \
  & #```c q >> p```      && =      && z <- q div 2^p \
$
Beim `>>` wählt Compiler die Instruktion abhängig vom Typ: unsigned:
```asm shr```, signed: ```asm sar```.
Rotates können in C nicht direkt ausgedrückt werden.

== Multiplikation

=== Unsigned

Hat nur einen Operanden, der andere ist implizit:
```asm mul z```

Je nach Bit-Grösse von $z$ sind Ergebnis und andere Operand:
#table(
  columns: (1fr, 2fr, 4fr),
  [Bits], [Ergebnis MSBs], [Ergebnis LSBs und zweiter Operand],
  `64`, `RDX`, `RAX`,
  `32`, `EDX`, `EAX`,
  `16`, `DX`, `AX`,
  `8`, `AH`, `AL`,
)

=== Signed

```asm mul```$=>^"Signed"$```asm imul```. Zusätzlich zu Registern bei
```asm mul``` gibt es drei für jede Grösse, wo zweiter Operand explizit
mitgegeben wird: ```asm imul r, z```. Diese verwenden aber nur LSBs des
Ergebnisses

== Division

```asm div```$=>^"Signed"$```asm idiv```. Dividend $d$ verwendet dieselben
Register wie ```asm mul```, z.B. `RDX:RAX`. Quotient $q = d/z$ wird in LSBs von
$d$ geschrieben, z.B. `RAX`. Rest $r = d mod z$ wird in MSBs von $d$
geschreiben, z.B. `RDX`.

== C

Multiplikation: ```c a * b```, Division: ```c a / b```, Rest: ```c a % b``` Die
richtige Operation (signed oder unsigned) wird aus Typ abgeleitet Aber: Typ
bleibt gleich, d.h. `int * int -> int`

#todo[W6 S9..12 (summary S20)]

= Kontrollfluss

== Flags

Flags sind einzelne Bits, die in einem gemeinsamen Register `RFLAGS` liegen, das
nicht direkt verwendet werden kann.

/ Carry Flag (CF): Überlauf *unsigned* (Übertrag MSBs)
/ Overflow Flag (OF): Überlauf *signed* (Vorzeichen geändert)
/ Zero Flag (ZF): Wird immer gesetzt, wenn das Resultat `0` ist
/ Sign Flag (SF): Höchstwertiges Bit des Resultats
/ Parity Flag (PF): Wenn das niederwertigste Byte des Resultats eine gerade
  Anzahl an gesetzten Bits enthält

Prozessor weiss nicht, ob signed/unsigned gearbeitet wird
- CF und OF werden immer beide bestimmt
- Das Programm muss später das richtige Flag verwenden

== Condition Codes (CC)

Zu vielen CCs gibt es den negierten CC mit vorangestelltem `N`
```
NC <=> CF = 0
NA <=> CF = 1 OR ZF = 1
```
#exbox(title: "Conditional Move", ```asm
dec rax         ; sets ZF = 1 if rax == 0
cmovz rax, [q]  ; sets rax = [q] if rax == 0
```)

=== Unsigned

Differenz $a − b$ zeigt an, ob $a$ kleiner, grösser oder gleich $b$ ist:

#table(
  columns: (1fr, 2.6fr, 6fr),
  [Fall], [Flags], [Begründung],
  $a = b$, $"ZF" = 1$, $a - b = 0$,
  $a < b$, $"CF" = 1$, $a − b "ergibt (unsigned) Überlauf"$,
  $a >= b$, $"CF" = 0$, $a >= b space <=> space overline(a < b)$,
  $a <= b$, $"ZF" = 1 or "CF" = 1$, $a <= b space <=> space a < b or a = b$,
  $a > b$,
  $"ZF" = 0 and "CF" = 0$,
  $a > b space <=> space overline(space a <= b)$,
)

=== Signed

#table(
  columns: (1fr, 2.6fr, 6fr),
  [Fall], [Flags], [Begründung],
  $a = b$, $"ZF" = 1$, $a - b = 0$,
  $a < b$,
  $"OF" != "SF"$,
  $
    a < 0 and b > 0 <=> & "OF" = 1 and "SF" = 0 && "Overflow" \
              a < b <=> & "OF" = 0 and "SF" = 1 && "No overf." \
  $,

  $a >= b$, $"OF" = "SF"$, $a >= b space <=> space overline(a < b)$,
  $a <= b$, $"ZF" = 1 or "OF" != "SF"$, $a <= b space <=> space a < b or a = b$,
  $a > b$, $"ZF" = 0 and "OF" = "SF"$, $a > b space <=> space overline(a <= b)$,
)

=== Intel CCs

#table(
  columns: (auto, 2.5fr, 1fr, 3fr, 3fr, 1fr, 5fr),
  [],
  table.cell(colspan: 3, $a < b$),
  table.cell(colspan: 3, $a > b$),
  emph[signed],
  [Less],
  [L],
  $"SF" != "OF"$,
  [Greater],
  [G],
  $"ZF" = 0 and "OF" = "SF"$,
  emph[unsigned],
  [Below],
  [B],
  $"CF" = 1$,
  [Above],
  [A],
  $"ZF" = 0 and "OF" = 0$,
)

#table(
  columns: (auto, auto, 1fr, auto, auto, 1fr),
  [CC], [Name], [Flags], [CC], [Name], [Flags],
  `A`, [Above], $"CF" = 0 and "ZF" = 0$, `AE`, [A. or Eq], $"CF" = 0$,
  `B`, [Below], $"CF" = 1$, `BE`, [B. or Eq], $"CF" = 1 or "ZF" = 1$,
  `G`, [Greater], $"ZF" = 0 and "SF" = "OF"$, `GE`, [G. or Eq], $"SF" = "OF"$,

  `L`, [Less], $"SF" != "OF"$, `LE`, [L. or Eq], $"ZF" = 1 or "SF" != "OF"$,
  `PE`, [P. Even], $"PF" = 1$, `PO`, [P. Odd], $"PF" = 0$,
  `E`, [Equal], $"ZF" = 1$,
)

== jmp

```asm jmp d``` setzt $"RIP" <- "RIP" + d$ bezogen auf $"RIP"$ nach dem Befehl.
$d$ ist 8- oder 32-Bit, wird auf 64-Bit sign-extended. Programm springt
um $d$: $d > 0 =>$ vor, $d < 0 =>$ zurück.
Assembler berechnet relative Adresse bei Labels

== Vergleiche

```asm cmp``` entspricht ```asm sub``` ohne Veränderung der Operanden. \
```asm test``` entspricht ```asm and``` ohne Veränderung des Ziel-Operanden,
setzt aber trotzdem die Flags.

== Bedingte Anweisungen

```asm cmovcc```: Conditional MOV \
```asm jcc```: Conditional JMP \
```asm setcc```: Schreibt $1$ in 8-Bit grosses Ziel wenn CC erfüllt, sonst $0$ \

=== C

Der Body von ```c if``` wird genau dann ausgeführt, wenn die Bedingung nicht `0`
ist. Falls ein ```c else``` vorhanden ist, kommt am Ende des ersten Bodys ein
unbedingter Sprung.

#exbox(grid(
  columns: (1fr, 1fr),
  ```c
  if (ux < 3) {
    // if-body ...
  } else {
    // else-body ...
  }
  ```,
  ```asm
    mov eax, [ux]
    cmp eax, 2
    ja else_body
    ; if-body
    jmp after_if

  else_body:
    ; else-body
  after_if:
  ```,
))

=== Schleifen

In C ist do-while das Analogon zur Schleife in Assembler:
#grid(
  columns: (1fr, 1fr),
  ```c
  do {
    /* body */
  } while (condition);
  ```,

  ```asm
  loop:
    ; body
    dec rcx
    jnz loop
  ```,
)

Bei der while-Schleife wird vor jedem Ausführen die Bedingung geprüft, somit ein
mal öfter als der Body.


#exbox(grid(
  columns: (1fr, 1fr),
  ```c
  int i = 23;
  while (--i) {
    /* body */
  }
  ```,
  ```asm
    mov rcx, 23
    jmp condition
  loop:
    ; body
  condition:
    dec rcx
    jnz loop
  ```,
))

== Pointer-addition

Die Addition eines Integers zu einem ```c T*```-Pointer berücksichtigt die
Grösse ```c sizeof(T)``` (genauso bei ```c ++```). Z.B. Bei
```c int *p = (int *)0x20;``` ist ```c p+1 == 0x24``` und ```c p+2 == 0x28```,
usw.

== Funktionen

Parameter können auf versch. Arten angegeben werden:
/ Register: Begrenzte Anzahl. Schwierig, wenn aus einer Sequenz eine andere Sequenz aufgerufen
  wird.
/ Globale Variablen: Speicher muss statisch reserviert werden. Rekursion- und
  Paralellisierungsprobleme.
/ Stack: Falls `call` verwendet wird, wird die Rücksprungadresse auch auf den Stack
  gelegt

#todo[summary S25..29]

=== `printf`

#table(
  columns: (auto, auto, 1fr),
  [FMT], [$n$ Bytes vom Stack], [Interpretiert als],

  `%i, %d`, ```c sizeof(int)```, [signed Dezimalzahl],
  `%u`, ```c sizeof(int)```, [unsigned Dezimalzahl],
  `%x, %X`, ```c sizeof(int)```, [Hexadezimalzahl],
  `%li`, ```c sizeof(long)```, [signed Dezimalzahl],
  `%lli`,
  ```c sizeof(long long)```,
  [signed
    Dezimalzahl],

  `%p`, ```c sizeof(void *)```, [Pointer (hexadezimal)],
  `%s`, ```c sizeof(char *)```, [Pointer auf null-terminierten String],
)

= Datentypen

/ Aliasing: ```c typedef int my_int;```
Vordefinierte Integer-Typen-Aliase sind:
/ int8_t, int16_t, int32_t, int64_t: ```c int``` mit genau $n$ Bits
/ intmax_t: grösster Signed-Integer-Typ
/ intptr_t: Signed-Integer-Typ, in den eine Adresse passt
/ uint8_t, ..., uintmax_t, uintptr_t: Unsigned-Varianten
/ size_t: Ergebnistyp des Operators ```c sizeof```. Unsigned Integer,
  Gross genug, um Grösse beliebiger Objekte zu enthalten
/ ptrdiff_t: Differenz zweier ```c T*```-Adressen (berücksichtigt die Grösse
  von ```c T```, muss gleicher Typ sein). Signed Integer.

== Arrays

Die Definition eines Arrays ```c T a[n];```
reserviert Speicher für ```c n``` Elemente vom Typ ```c T```
und assoziiert den Identifier (Label) ```c a``` mit der Adresse des ersten
Bytes. ```c a[b] == *(a+b)```

== Strings

```c
#include <string.h>

size_t size = strlen("hello");          // 6
size_t safe_size = strnlen("hello", 4); // 4
// a = b => 0, a < b => < 0, a > b => > 0
int strcmp(char const *a, char const *b);
```

== Const

```c
char const * c; // Pointer to const char
char * const d; // const Pointer to char
```

== Structs

```c
struct {
  char c;           // Offset 0
  int x;            // Offset 4 -> Padding
  char d;           // Offset 8 (not 1!)
} t;                // sizeof t == 12 -> Padding
```

```c
typedef struct Point { int x; int y; } Point;
Point p = {.x = 2, .y = 3}; // ==
Point p = {2, 3};
```

Ein Typ heisst _vollständig_ (complete), wenn der Compiler genug Informationen
hat, um die Grösse eines Objekts dieses Typs zu bestimmen, andernfalls
_unvollständig_ (incomplete).

== Unions

Member beginnen aber alle an der Adresse der Union.

== Casting

Integers werden immer implizit ineinander umgewandelt. Wenn der Zieltyp:
- den Wert darstellen kann, bleibt der Wert unverändert
- ein unsigned Integer mit $n$ Bits ist, wird so lange $2^n$ abgezogen, bis der Wert darstellbar ist
- ein signed Integer ist, ist das Resultat implementierungs-abhängig

```c
if (px == 0) {}         // OK: tests for null pointer
if (px) {}              // OK: tests for null pointer
x = 0;
if (px == x) {}         // Not OK: tests for integer value 0
```

#todo[summary S35..]

= Hauptspeicher

Der Speicher ist eine feste Menge an _Speicherzellen_, die jeweils einen Wert
speichern. Zugriff auf den Speicher geschieht über den _Speichercontroller_,
der mit dem Prozessor über den _Speicherbus_ kommuniziert

/ Flüchtiger Speicher: verliert ohne Strom seinen Inhalt
/ Nichtflüchtiger Speicher: behält ohne Strom seinen Inhalt

== Lokalitätsprinzip

Der Arbeitsbereich $W(t, Delta t)$ eines Programms sind alle Speicherstellen,
die im Zeitraum $Delta t$ vor dem Zeitpunkt $t$ verwendet wurden, also im
Zeit-Intervall $[t - Delta t, t]$.

/ Zeitliche Lokalität: Speicherstelle bleibt längere Zeit im Arbeitsbereich
/ Räumliche Lokalität: Arbeitsbereich enthält benachbarte
  Speicherstellen

= Cache

/ Adressen/Daten im Hauptspeicher:
  _implizit_ als Ort der Speicherzelle
/ Adressen/Daten im Cache: Cache muss die (Hauptspeicher-)Adresse _explizit_
  mit den Daten speichern

$
   T_C & = "Zugriffszeit auf den Cache" \
   T_M & = "Zugriffszeit auf den Hauptspeicher" \
   p_C & = "Cache-Hit probability, Lokalitätseffekt" => p_C > 0.9 \
  E(T) & = "Durchschnittliche Zugriffszeit" = p_C dot T_C + (1 - p_C) dot T_M \
$

== Cachezeilen

Eine $l$ Byte lange Cachezeile $k$ beginnt immer an durch $l$ teilbarer Adresse $c_k$.
Die unteren $log_2 l$ Bits von $c_k$ sind immer $0$.
Eine Zeile $k$ umfasst die $l$ Adressen $c_k + 0$ bis $c_k + l - 1$
Die unteren $log_2 l$ Bits der Adressen in $k$ sind die Zahlen von $0$ bis $l - 1$.
Die oberen $n - log_2 l$ Bits sind gleich (Bei $n$ Bit grossen Adressen).
Jede Cachezeile wird durch die oberen $n - log_2 l$ Bits bestimmt, das Tag $t_k =
c_k 2^(-log_2 l)$.

== Fully-Associative

#grid(
  columns: (1fr, auto),
  [
    Bei Cache-Zeilen der Grösse $l$ teilt der Fully-Associative Cache den
    $2^m = M$ Byte grossen Cache in $P = M/l = 2^(m - log_2 l)$ Einträge auf.

    Overhead (Gesamtspeicherplatz der Tags): $P dot (n - log_2 l)$ Bit
  ],
  grid-cache(
    columns: (3em, 2.5em, 7.5em),
    fill: (x, y) => if x == 2 and y > 0 and y != 3 { colors-l.comment },
    [],
    [t],
    [Daten ($l$ Byte)],
    [0],
    td[`1A2`],
    ``,
    [1],
    td[`07F`],
    td[`   `],
    $dots.v$,
    `...`,
    ``,
    [P - 2],
    td[`101`],
    ``,
    [P - 1],
    td[`2F3`],
    ``,
  ),
)
- Eintrag $i$ besteht jeweils aus Tag $t_i$ und Datenbytes ${d_(i,0), d_(i,1),
    ..., d_(i, l - 1)}$ (die im Hauptspeicher an den Adressen $c_i, ..., c_i + l - 1$ abgelegt sind)
- Die $n$-Bit-Adressen werden zusätzlich zu den Daten gespeichert
- Tag: $t_i = c_i/l$ (die oberen $n − log_2 l$ Bits)

=== Lookups

Zu jedem Eintrag gibt es einen Hardware-Baustein $c_i$, der $a^∗= a_i$
überprüft: $a^∗$ wird in Tag $t^∗$ (obere $n − log_2 l$ Bit) und Offset $j^∗$
(untere $log_2 l$ Bit) aufgeteilt. Alle $c_i$ vergleichen *gleichzeitig*, ob $t^∗= t_i$.
Passt ein $c_i$, wird $d_i,j^∗$ zurückgegeben.

#todo[diagrams]

== Direct-Mapped

Der Direct-Mapped Cache enthält $P = 2^p$ Einträge, die mit $p$ Bits durchnummeriert werden.
Eine Cachezeile mit Tag $t$ kann nur in einem einzigen Eintrag $e(t)$, dem "index",
gespeichert werden.
$e(t)$ sind die unteren $p$ Bits von $t$: $e(t) = t mod 2^p$. Der Teil des Tags
ohne das $e(t)$ heisst reduziertes Tag $t' = t/2^p$. $t$ kann aus $t'$ und $e$
bestimmt werden: $t = t' dot 2^p + e$.

=== Lookups

Gegebene Adresse $a^∗$ wird in $t'^∗$, $e^∗$ und $j^∗$ aufgeteilt.
$t'^∗$ kann sich per Definition nur am Eintrag $e^∗$ befinden, somit
benötigt man nur *einen einzigen* Vergleichsbaustein.

Wenn $t'^* = t'_(e^*)$, dann wird $d_(e^*, j^*) = [(t'_(e^*) dot 2^p + e^*) dot 2^(log_2 l) + j^*]$ zurückgegeben.

#todo[diagrams, collisions]

== $k$-Way Set-Associative

Ein Set-Associative Cache ist die parallele Verwendung von $k$ Direct-Mapped
Caches mit jeweils $P/k$ vielen Einträgen.
Jede Cachezeile kann in $k$ verschiedenen Cacheeinträgen gespeichert werden.

Die Menge an $k$ Einträgen, in der die Cachezeile gespeichert werden kann, heisst
ihr _Set_.

Jeder DMC in diesem SAC heisst _Way_.
Jeder Way arbeitet autonom, aber die Logik zum Aufteilen der Adresse kann
gemeinsam verwendet werden.

=== Lookups

Die Set-Nummer ist die Nummer des Eintrags $i$ in jedem Way und wird genauso
aus der Adresse bestimmt. Der Lookup funktioniert genau wie im DMC.

#todo[diagrams, Mehrstufig]

= Dynamischer Speicher / Heap

Wünschenswerte Eigenschaften des Heaps:
- Beliebige Grösse der Speicherblöcke
- Minimaler Zeit-Overhead für Reservation und Rückgabe
- Minimale Metadaten (Blockgrösse, Startadresse, Status)
- Minimaler Daten-Overhead (Verschnitt)

/ Implizite Speicherfreigabe: #tg[Keine direkten Speicherlecks],
  #tr[Zeitverhalten wird indeterministisch, Zeit- und Speicheroverhead zur
    Laufzeit, keine Kontrolle]
/ Interne Fragmentierung: _Heap-Implementierung_ reserviert grösseren Block als
  benötigt $=>$ zusätzlicher Speicher wird vom reservierenden Programm nicht
  verwendet und kann nicht für andere Programme verwendet werden
/ Externe Fragmentierung: _Programm_ reserviert mehrmals Speicher, gibt ihn
  unregelmässig wieder frei $=>$ Speicherbild mit Löchern entsteht.
  Grössere Bereiche können nicht reserviert werden, obwohl
  Summe der Löcher genug wäre.

#todo[diagrams]

== Mehrfache fester Blockgrösse

Grundlegende Blockgrösse $b >= 1$.
Speicher wird in Bereichen $n dot b$ reserviert.
Blöcke liegen dicht im Speicher.
Anfangsadressen von Blöcken sind schnell
bestimmtbar (Array).
/ Kleinere Blöcke: mehr Metadaten, langsamer
/ Grössere Blöcke: höhere interne Fragmentierung

=== Dezentrale Speicherung der Metadaten

Metadaten liegen bei den Speicherblöcken
- Schnelle Rekombination möglich
- Kein genereller Schutz gegen Programmierfehler, die die Daten überschreiben,
  z.B. Überläufe bei Arrays
- Umsetzung Überlauferkennung mit "magischen Zahlen"

=== Zentrale Speicherung der Metadaten

Metadaten in zentralen Struktur jenseits der Speicherblöcke
- Metadaten geschützt vor Überläufen
- Speicherplatz für Metadaten muss extra reserviert werden\
  Maximales Limit / Bitlisten / verkettete Listen

_Bitlisten_

In der Bitliste wird ein Bit pro Speicherblock gesetzt:
_0_ heisst Block ist frei, _1_ heisst Block wird verwendet.

Um freien Speicherbereich zu finden, muss man eine Sequenz von ausreichend
vielen Nullen finden (= angefragte Speichergrösse / Blockgrösse).
Suche ist linear, kann sehr lange dauern, falls freier Platz hinten.

_Verkettete Listen_

Ein Listen-Element wird pro Speicherbereich erstellt:
/ Status: Benutzt (_1_) oder frei (_0_)
/ Start: Adresse erster Block
/ Size: Anzahl Blöcke
/ Next: Adresse des nächsten Listenelements
/ Reservation: Sequentielles Suchen nach freien Bereich
/ Freigabe: Schnelles Zusammenführen freier Bereiche.

Rekombination freier Bereiche passiert wie folgt:
- *Kein Nachbar frei:* Keine Rekombination
- *Vorheriger Nachbar frei:* Erweitere vorheriges Element, entferne dieses Element
- *Nachfolgender Nachbar frei:* Erweitere dieses Element, entferne nachfolgendes
- *Beide Nachbarn frei:* Erweitere vorheriges Element, entferne dieses und nachfolgendes

Es gibt verschiedene Suchalgorithmen für freie Bereiche:
/ First Fit: Erste passende Lücke am Anfang. \
  $=>$ Ansammlung vieler kleiner Lücken am Anfang
/ Next Fit: Erste passende nach zuletzt reserviertem Bereich. \
  $=>$ Kleine Lücken überall, schlechter als First Fit
/ Best Fit: Durchsucht alle Lücken, wählt kleinste passende \
  $=>$ Grösster Speicherverschnitt, sehr langsam
/ Worst Fit: Durchsucht alle Lücken und wählt die grösste aus. \
  $=>$ Ebenso langsam und auch keine guten Ergebnisse

== Grössenklassen

Bereiche werden nur in bestimmten Grössen zur Verfügung gestellt, z.B.:
- Alle Zahlen von $1$ bis $m$
- Alle Zweierpotenzen von $2^0$ bis $2^n$
- Eine Kombination davon: Jede Grösse von $1$ bis $2^m$ und Zweierpotenzen von
  $2^m$ bis $2^n$
Alle freien Bereiche jeweils einer Grössenklasse werden in jeweils einer Liste
vorgehalten.

/ Quick Fit: Schnellere Suche nach freier Stelle: Sucht erstes Element aus der
  Liste der kleinsten passenden Grösse. Nachteil: Nachbarn nicht leicht zu finden,
  Rekombination freier Bereiche ist aufwendig

== Buddy-System

#todo[deallocation how?]

"Grössenklassen" mit Zweierpotenzen von $2^m$ (kleinste
Speicherbereichsgrösse) bis $2^n$ (gesamter Speicher).
Am Anfang gibt es nur einen $2^n$-Bereich (den gesamten Speicher).

/ Allokation: Freier $2^k$-Bereich zuerst aus der entsprechenden Liste
  zugewiesen. Ansonsten rekursiv:
- Halbiere freien $2^(k+1)$-Bereich in zwei Buddys
- Der erste wird verwendet, anderer kommt in die $2^k$-Freiliste
- Gibt es keinen freien $2^(k+1)$-Bereich teile $2^(k+2)$-Bereich, usw.

/ Freigabe: Überprüfe, ob Buddy des Bereichs in $2^k$-Freiliste
- Nein: Füge den Bereich in die $2^k$-Freiliste ein
- Ja: Entferne Buddy aus Freiliste, gebe
  $2^(k+1)$-Bereich frei
Rekombination eines $2^k$-Bereichs erfolgt nur mit Buddy

/*
Teilt man einen $2^k$ grossen Bereich an Adresse $a$ in zwei Buddys, dann gilt:
Die Startadresse des ersten Buddys ist $a$, die des anderen Buddys ist $a + 2^(k−1)$.
Die Adresse $a$ ist $2^k$-aligned (durch $2^k$ teilbar).
Die untersten $k$ Bit von $a$ sind alle $0$.

Der Eltern-Bereich ist $2^(k+1)$-aligned an $a$: In den Adressen beider $2^k$-Buddys sind
die untersten $k$ Bits alle $0$. Bit $k$ ist $0$ in $a$ und $1$ in $a + 2^k$.
Zwei Bereiche sind genau dann Buddys, wenn sie die gleiche Grösse $2^k$ haben und
sich ihre Startadressen genau im Bit $k$ unterscheiden.
*/

#todo[diagrams]

== Objekt-Pools

Ein Speicherbereich fester Grösse (_Page_) wird in kleinere Bereiche mit gleicher
Grösse unterteilt (_Objekte_). Dies hat interne Fragmentierung zufolge, wenn
Pagegrösse kein ganzzahliges Vielfaches der Objektgrösse ist.

Bei der Rückgabe gibt es keine Rekombination, da die Grösse der Objekte fest
ist. Wenn mehr Objekte benötigt werden, wird neue Page angelegt und in Objekte
aufgeteilt. Freie Objekte werden in einer Freiliste vorgehalten, häufig auch initialisiert.

#todo[
  == Kombination
]

= Virtueller Speicher (Hardware)

Intel 64 hat verschiedene Privilege-Levels (PL0 bis PL3).
Auf PL0 sind alle Befehle verfügbar (OS), Programme laufen auf PL3.
Intel 64 verwendet das nur in PL0 beschreibbare Register `IA32_LSTAR`, um die
Adresse des Systemaufruf-Handlers zu speichern.

#todo[diagrams]

== Virtuelle adressen

Prozess erhält vom OS logische=virtuelle=lineare Adresse, kennt keine
physische=reale. OS konfiguriert MMU per Prozess, welches virtuelle Adressen in
physische übersetzt.

=== Gültiger Zugriff

+ Prozess will auf gültige Adresse zugreifen
+ MMU findet Mapping in Mappingtabelle
+ MMU legt reale Adresse auf Speicherbus
+ Prozessor liest/schreibt Daten von/auf Speicherbus

=== Ungültiger Zugriff

+ Prozess will auf ungültige Adresse zugreifen
+ MMU stellt fehlendes Mapping fest
+ MMU signalisiert Fault-Interrupt
+ CPU ruft OS-Interrupt-Handler auf
+ OS übernimmt
+ Vorbereitung:
  + OS stellt Mappingtabelle pro Prozess bereit
  + OS hat sich auf Fault-Interrupt registriert
  + MMU kann Fault-Interrupt triggern

=== Flexible Adressräume

OS kann dann jederzeit Prozesse verschieben und virtuelle Adressräume
rekonfigurieren, z.B. in einem Interrupt

Ablauf bei fehlenden Inhalten:
+ Prozess greift auf fehlenden Speicher zu: Fault-Interrupt
+ OS Interrupt Handler unterbricht Prozess und triggert den OS Memory Manager
+ OS Memory Manager passt Speicher an
  + Lagert nicht benötigte Inhalte auf sekundären Speicher aus
  + Lädt fehlende Inhalte vom sekundären Speicher in Hauptspeicher
  + Passt Mapping Table an
+ OS setzt Prozess fort

#todo[summary S54..]

== Arten des virtuellen Speichers

/ Segmentbasiert: (Veraltet) Segmente sind unterschiedlich gross
/ Seitenbasiert: Seiten sind immer gleich gross
/ Kombiniert: (Veraltet) Segment- und seitenbasiert

=== Seitenbasiert

Eine Verwaltungseinheit = _Seite_ / _Page_,
typischerweise 4 KB gross (entspr. 12 Bit Offsets).

Hauptspeicher besteht aus _Page Frames_,
sie bieten Speicherplatz, darin passt genau eine Page.
Start-Adressen sind Vielfache der Pagegrösse.
_Page Frame Number_ = Startadresse des
Page Frames ohne Offset-Bits.

Beispiel im 32-Bit System: Hauptspeicher-Adresse = `AB789000h`, Page Frame Number = `AB789h`

Der _Virtuelle Adressraum_ besteht aus Pages, die die Daten repräsentieren.
Sie sind kein Speicher, sondern benötigen einen Page Frame.

Pro Prozess gibt es einen virtueller Adressraum und eine Page-Table (Mapping).

Pages brauchen einen Speicherort, entweder im Hauptspeicher
oder im sekundären Speicher.

Es ist die Aufgabe des OS, Pages zu platzieren. OS entscheidet, welche Pages
wann wo liegen müssen. MMU kennt nur den Hauptspeicher und kann nur das Fehlen einer Page
bemerken (Page ist nicht im Hauptspeicher $=>$ Page ist entweder im Sekundärspeicher oder
Page existiert nicht).

== MMU

#todo[mafs + diagrams]

MMU kann Speicherzugriffe überwachen und das Erzeugen
der realen Adressen übernehmen. CPU legt dann die Adressen nicht mehr direkt
auf den Speicherbus, sondern übergibt sie ans MMU.

Virtuelle Adressen sind prozess-spezifisch. OS muss bei Prozesswechsel
den Pointer auf die entsprechende Page-Table des neuen Prozesses
setzen (Basis-Register bei relativen Adressen, z.B. `CR3` in x86).

MMU übersetzt jede virtuelle Adresse basierend auf diesem Basis-Register.
Sie enthält einen eigenen Cache, den _Translation Lookaside Buffer_,
für häufig benutzte Adressen.

Virtuelle Adresse wird aufgeteilt in einen _Offset_ (Adresse innerhalb der Page, 12 LSBs) und die
_Page Number_ (Restliche Bits).
Nur die Page Number wird auf die Frame Number übersetzt, der Offset bleibt immer
gleich.

=== Translation Lookaside Buffer

Lokalitätsprinzip: Ein paar wenige Pages werden sehr oft benutzt,
die meisten Pages werden selten gebraucht.

Der TLB ist ein Cache für häufig benötigte Mappings. Er speichert nur Mappings,
keine Daten. Er kann hierarchisch sein (L1/L2) und
kann getrennt sein für Befehle/Daten.

== Page Table

Die Page-Table wird vom OS konfiguriert.
Die MMU muss wissen in welchem Page Frame die Page liegt und ob die Adresse der Page gültig ist.
Das OS muss wissen, ob die Page im Hauptspeicher oder im
sekundären Speicher liegt, ob sie überhaupt verwendet wird und ob
die Page seit dem letztem Einlagern verwendet wurde.

=== Single-Level

Array mit Einträgen pro Page (Page Frame Number +
Page-Status-Bits). Lookup ist sehr schnell (Index = Page Number).

Für jede mögliche Page gibt es einen Eintrag. Der Speicherbedarf kann dadurch
sehr schnell sehr gross werden: Für jeden
Prozess wird eine volle Page-Table benötigt (auch für Pages, die gar nicht
verwendet werden).

=== Two-Level

Page Number wird aufgeteilt in Directory Index und Page Table Index.

Es gibt viele Page Tables: Alle Pages mit gleichem Directory Index sind in derselben Page Table.

Die Page Directory zeigt auf Page Tables.
Der Lookup ist zweistufig:
+ Page Table in Directory bestimmen via Directory Index
+ Weiter wie bei Single-Level Page-Table, aber mit Page Table Index statt
  Page Number.

Status-Bit "Used" gibt an, ob virtuelle Seite überhaupt benutzt wird.

Vorteil: Nur benötigte Page-Tables existieren
- Wenn Page $P$ nicht verwendet, wird Used-Bit in Index $P$ von Page-Table $T =
  0$ gesetzt
- Wenn alle Used-Bits an allen Indizes von $T$ auf $0$ gesetzt sind, dann muss
  $T$ nicht alloziert werden und es wird Used-Bit $= 0$ an Index $T$ im Directory gesetzt

=== Multi-Level

=== Inverted

=== Hashed

= Virtueller Speicher (Software)

Unterstes Bit = P-Bit ("Present"), entspricht dem Used-Bit.

#todo[summary S60]

== Paging

/ Dreschen (Thrashing): Problem: Häufiges Pagen aufgrund von kleinem
  Hauptspeicher oder vielen Prozessen.

== Ladestrategien

Entscheiden, welche Page wann geladen wird, beeinflussen somit die Häufigkeiort von Page-Faults.

=== Demand Paging

Pages werden nur dann geladen, wenn sie benötigt werden.
Erfordert jedes Mal einen Interrupt.

/ Vorteil: Minimaler Aufwand
/ Nachteil: Lange Wartezeiten
  (Prozess muss bei jedem Page-Fault angehalten werden)

=== Prepaging

Seiten werden frühzeitig geladen, vor ihrer Verwendung.
System versucht zu ermitteln, welche Pages benötigt werden
durch statische Systemanalyse oder dem Tracken eines Prozesses.
In der Praxis in Reinform kaum anzutreffen

=== Demand Paging mit Prepaging

Wie Demand Paging aber benachbarte Pages werden mit geladen.
Nach dem Lokalitätsprinzip: Wird eine Page benötigt, dann vermutlich auch ihre
Nachbarn. Pages werden in Clustern geladen (z.B. 4 oder 8 Pages).
/ Vorteil: Weniger Page-Faults, Sekundärer Speicher schneller bei Blöcken
/ Nachteil: Möglicherweise nicht benötigte Pages werden mit geladen
In der Praxis überwiegen die Vorteile.

== Entladestrategien

Entscheidet, wann modifizierte Pages zurückgeschreiben werden.
Beeinflusst Verzögerung bei Page-Fault.

=== Demand Cleaning

Entladen auf Nachfrage:
Page wird zurückgeschrieben, wenn Frame wiederverwendet werden soll

/ Vorteil: Minimaler Aufwand. Page wird nur geschrieben, wenn nötig
/ Nachteil: Erhöhte Wartezeit. Prozess, der neue Page braucht, muss lange warten,
  weil alte Page vor dem Laden noch geschrieben

=== Precleaning

Vorausschauendes Schreiben:
Modifizierte Pages werden frühzeitig in den sekundären Speicher geschrieben.

/ Vorteil: Reduzierte Wartezeit. Beim Page-Wechsel muss alte Page nicht mehr geschrieben werden
  und neue Page kann sofort geladen werden
/ Nachteil: Mehr Aufwand. Pages können nach dem Schreiben noch mal verändert werden, dann war das Schreiben vergebens

== Verdrängungsstrategien

Entscheided welche Page aus dem Hauptspeicher entfernt wird, sobald Speicher
knapp wird. Massiver Einfluss auf Systemperformance.

=== Optimal

Ersetze Seite, die am spätesten in der Zukunft gebraucht werden wird

=== FIFO

Ersetze jeweils die älteste Seite.

Page-Numbers liegen in einer Linked List in der Reihenfolge, in der sie geladen
wurden. Beim Page-Wechsel wird der Kopf der Linked List entfernt. Benötigt keine
Statusbits.

/ Probleme: Alte, häufig benutzte Seiten Werden entfernt und gleich wieder
  geladen.\ Béládys Anomalie: Grösserer Hauptspeicher kann zu mehr Page Faults führen

=== Second Chance

Erweiterung von FIFO, Prüft zusätzlich A-Bit der ältesten Page:
- Wenn 0: Page alt und nicht benutzt $=>$ weg
- Wenn 1: OS löscht A-Bit und schiebt Page ans Ende der Linked-List, dann weiter mit nächster Page
Entfernt älteste nicht verwendete Page.
Wenn alle Pages verwendet wurden = FIFO.

=== Clock

Effiziente Implementierung von Second-Chance: Linked-List wird zum Kreis (= Clock),
Elemente werden nicht verschoben, sondern nur noch der Next-Pointer.

=== Least Recently Used (LRU)

Idee: Ersetze am längsten unbenutzte Page.
Bei jedem Zugriff: MMU notiert
Zeitpunkt T in Page-Eintrag in
Page-Table.
Page mit kleinstem T wird ersetzt.

Sehr nah am Optimum, Erfordert abebr grossen Aufwand in HW:
- Page-Einträge werden grösser $=>$ Page-Table und TLB werden grösser.
- Zeit muss bei jedem Zugriff gemessen und notiert werden
Viele MMUs sind dazu nicht in der Lage.

=== Not Frequently Used (NFU)

Benötigt zusätzliche Counter Table: Pro Page-Table-Eintrag ein Counter am selben
Index.

OS zählt Intervalle, in denen es Zugriff gab.
- Wenn es einen Zugriff gab, Counter erhöht
- Interrupt-Handler iteriert über alle Pages: \
  Page.Counter = Page.Counter + Page.A;

Ersetzt Page mit niedrigstem Counter

Problem: Alte Pages können lange bleiben
- Counter hängt u.a. vom Alter ab
- Wenn Page früher oft verwendet wurde, ist ihr Counter sehr hoch
- Jüngere Pages haben kleine Counter
- Alte Page gewinnt noch sehr lange

==== Aging

Aging: Counter gewichtet nach Zeit
- Pro Page ein n-Bit Counter
- Im Timer-Interrupt: Füge A oben an und verliere ältestes Bit, also:
  $
    "Counter" =
    "Counter"/2 + A dot 2^(n−1) <=>
    "Counter" = ("Counter" >> 1) + (A << (n - 1))
  $
Effektiv: Counter entspricht Verlauf
- Counter-Bits geben an, in welchem Intervall es Zugriff gab
- Bit n – 1 = letztes Intervall (t)
- Bit n – 2 = vorletztes Intervall (t - 1)
- Bit 0 = Intervall t - n + 1

=== Working Set

Idee: Behalte Pages vom Working Set (mit Intervall T)

Pro Page-Table-Eintrag ein Zeitstempel t

Statt Timer-Interrupt: Scanne alle Pages im Fault-Interrupt
- Wenn A = 1: Setze t = now und A = 0
- Wenn A = 0:
  - Wenn now - t < T: Page im Working Set und bleibt
  - Wenn now - t >= T: Page nicht im Working Set und wird entfernt
Wenn keine Page gefunden wird: Entferne älteste Page (bevorzuge saubere Page)

=== WSClock

Clock mit Working Set Information: Speichert den Zeitstempel t.
Vermeidet den Aufwand von WS: Muss nicht durch alle PTEs suchen.
Praxistauglich.

Statt Timer-Interrupt: Iteriere über Clock im Fault-Interrupt
- Wenn A = 1:
  - Setze t = now und A = 0
- Wenn A = 0:
  - Wenn now - t < T: Page im Working Set und bleibt
  - Wenn now - t >= T: Page nicht im Working Set und wird entfernt
- Wenn keine Page gefunden wird: Entferne älteste Page (bevorzuge saubere Page)

#todo[
  = extras

  - binary/hex calc rules
  - cache stuff
  - printf table
  - which steps does the processor do when executing e.g. ```asm sub rdx, rbx```
  - components of a cpu/mmu etc
  - ```c <string.h>```
  - calling convention
]
