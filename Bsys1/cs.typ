#import "../lib.typ": *
#import "./info.typ": info

#show: cheatsheet.with(..info, fsize: 5pt)

#let pro = it => [#tg(sym.checkmark) #tg[#it]]
#let contra = it => [#tr(sym.crossmark) #tr[#it]]

#let addr-bits = (0, 0, 1, 1, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 0, 0)
#let grid-base = grid.with(
  gutter: 0pt,
  inset: .5em,
  align: center + horizon,
)
#let grid-bits = grid-base.with(
  columns: range(16).map(_ => 1em),
  rows: 1em,
  stroke: (x, y) => if y == 1 { .5pt },
)
#let grid-mem = grid-base.with(
  columns: (3em, ..range(16).map(_ => 1em)),
  rows: 1em,
  stroke: (x, y) => if x > 0 {
    if (4, 8).contains(y) {
      (bottom: 1pt, x: colors-l.comment)
    } else {
      (bottom: colors-l.comment, x: if y > 0 { colors-l.comment })
    }
  },
)
#let grid-cache = grid-base.with(
  columns: (1em, 1em, 2em, 4em, 3em),
  rows: 1em,
  stroke: (x, y) => if x > 0 and x < 4 and y > 0 { .5pt },
  fill: (x, y) => if x == 3 and y > 0 { colors-l.comment },
)

// #let todo = it => []
// #let comment = it => []

= Binärrechnen

/ Zweierkomplement: $2K(b) = ~b + 1$ ($~ =$ bits invertieren)
/ Subtraktion: $a - b equiv a + 2K(b)$

= Prozessor

/ Adressbus: Adresse der zuzugreifenden Speicherzelle
/ Datenbus: Daten, die aus Speicher gelesen wurden/geschrieben werden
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
  columns: (1fr, 1fr),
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
  [Von rechts nach links $<-$
    Zahlen beginnen mit dem "grossen Ende", dem _MSByte_
  ],

  [Von links nach rechts $->$
    Zahlen beginnen mit dem "kleinen Ende", dem _LSByte_
  ],

  bytes-tbl(
    inset: .25em,
    [00],
    [00],
    [CA],
    [FE],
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
    inset: .25em,
    [00],
    [00],
    [CA],
    [FE],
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

```asm
dw 0x2135 ; = db 0x35, 0x21
dd 0x2135 ; = db 0x35, 0x21, 0x00, 0x00
dq 0x2135 ; = db 0x35, 0x21, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
```

// Traditionell arbeitet der NASM im 16-Bit-Modus, Operationen haben hier andere
// Opcodes als im 64-Bit-Modus. #box(```asm BITS 64```)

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
#grid(
  columns: (1fr, auto, 1fr),
  align: (right, center, left),
  [0],
  [
    #set text(size: .75em)
    #align(center, bytes-tbl-custom(
      inset: .25em,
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
  ],
  [63],
)

=== Allzweckregister (GPR)

#grid(
  columns: 2,
  [/ RAX: Accumulator (Rechenop.)], [/ RCX: Counter (Schleifen/String)],
  [/ RDX: Pointer (I/O)], [/ RBX: Datenpointer],
  [/ RSI, RDI: Quell- und Zielindizes für Stringoperationen],
  [/ RSP: Stackpointer (Adresse des allozierten Stacks)],

  [/ RBP: Basepointer (Stackframe)], [/ R8 - R15: Zusätzliche Register],
)

=== Spezialregister (SPR)

64-Bit ISA (SPL, BPL, SIL und DIL) Instruktionen haben REX Präfix. Bsp: \
```asm mov ah, sil``` entspricht ```asm REX mov ah, sil```
/ RIP: Instruction Pointer, zeigt auf die nächste Instruktion
/ SS, CS, DS, ES, FS, GS: Segment Register
/ RFLAGS: Flags die spezifische Situationen markieren
/ CR0 - CR15: Control-Registers um die CPU zu konfigurieren
/ GDTR: Enthält die Adresse der GDT - verwendent für VM
/ LDTR: Enthält die Adresse der LDT - verwendent für VM
/ IDTR: Enthält die Adresse der IDT - verwendent für VM
/ TR: Enthält die Adresse des TSS - für Task Switching

=== Datentransfer-Operationen

```asm mov ziel, quelle ```
In ein _Register_ kann man kopieren:
#v(-.5em)
#table(
  columns: (.5fr, 1fr, 1fr),
  table-header([Woher], [Befehl], [Auswirkung]),
  [Andere Reg.],
  [ ```asm mov rax, rbx``` ],

  [Inhalt `rax`=Inhalt `rbx`], [Eine Konstante], [ ```asm mov rax, 0x8000``` ],

  [Inhalt `rax`=`8000h`], [Vom Speicher], [ ```asm mov rax, [0x8000]``` ],

  [Inhalt `rax`=Inhalt `800[0..7]h`],
)
#v(-.5em)
In den _Speicher_ kann man kopieren:
#v(-.5em)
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
#v(-.5em)
aber *nicht* direkt vom Speicher in den Speicher.
Operandengrössen mit `byte,word,dword,qword` angegeben. Operanden müssen
gleich gross sein.
#colbreak()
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
erstellt daraus Executable. Standard-Einsprungspunkt: ```asm _start:```

=== Syscalls

#grid(
  columns: 2,
  gutter: 1em,
  ```asm
  mov rax, 60 ; exit
  mov rdi, 0  ; code
  syscall
  ```,
  [
    ```asm syscall``` übergibt Ausführung an OS. ```asm rax``` übergibt
    den Code, ```asm rdi,rsi,rdx,r8,r9,r10``` die Parameter.
  ],
)

= C

#{
  let node = node.with(inset: 1pt, stroke: .5pt)
  align(center, diagram(
    spacing: (.5em, 0pt),
    node((0, 0), `.c`, stroke: none),
    node((1, 0), shape: fletcher.shapes.chevron, [Präprozessor]),
    node((2, 0), `.c`, stroke: none),
    node((3, 0), shape: fletcher.shapes.chevron, [Compiler]),
    node((4, 0), `.asm`, stroke: none),
    node((5, 0), shape: fletcher.shapes.chevron, [Assembler]),
    node((6, 0), `.o`, stroke: none),
    node((7, 0), shape: fletcher.shapes.chevron, [Linker]),
    node((8, 0), `exe`, stroke: none),
  ))
}

/ Präprozessor: Kommentare, macros, directives, tokenization. Mehrere
  Durchläufe, jedes mal gesamte Datei.
  ```c #include <file.h>``` sucht in Systemverzeichnissen,
  ```c #include "file.h"``` erst aktuelles Verzeichnis, dann System.
  Wird alles zu _Translation Unit_ zusammengeführt.
  Taucht eigener Makroname in Ersetzung auf, wirds nicht ersetzt
  (infinite Rekursion)
/ Compiler: übersetzt C-Datei in Assembler-Datei.
  Deklarationen haben keinen Einfluss auf erzeugten Byte-Stream
  (wie Label in asm).
  #contra[Mehrfache definition]
  #pro[Mehrfache deklaration (solange gleiche Typsignatur)]

=== Variablen

Lokale Variablen werden bei jedem Aufruf auf dem Stack/Registern neu angelegt. Wert ist
*ohne initialisierung nicht definiert* (anders bei globalen).
Rückgabe ist erlaubt aber führt zu nicht definiertem
Verhalten: Schreiben korrupiert den Stack, Lesen gibt andere Daten.
/ Objekt: Zusammenhängender Speicherbereich, versch. interpretierbar
/ Wert: Genaue Bedeutung des Inhalts, wenn Typisiert
/ global:
  Speicher wird fix reserviert (fixe Adresse), die ohne Initialwert werden mit 0 initialisiert,
  standardmässig exportiert:#h(1fr) ```asm global c``` \ ```c int c = 5; ``` entspricht in Assembler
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

=== Typen

- C kennt: Basistypen, Abgeleitete Typen, Enums
- Jeder Typ ```c T``` hat feste Grösse ```c sizeof(T)```, angegeben in Vielfachen
  von ```c char```. Bit-Grösse: ```c CHAR_BIT``` in
  ```c <limits.h>```. Bsp: ```c sizeof(T) * CHAR_BIT```.
// - Bei Operationen erzwingt C Typgleichheit der Operanden.
- Compiler kann statische checks durchführen, richtige Grösse für Objekte
  allozieren, richtige Operationen auswählen, z.B. unsigned/signed.
- Typen hängen in C von der verwendeten Maschine (und dem Compiler) ab,
  insbesondere ihre Grösse
- Spezialfall: ```c signed char```, da die signdness von ```c char```
  Implementationsabhängig ist, ansonsten sind Zahlen standartmässig ```c signed```

#table(
  columns: (auto, 1fr),
  [Typ], [Grösse],
  ```c char```, [$>= 8$ Bit],
  ```c short int```, [$>= 16$ Bit],
  ```c int```,
  [$>= 16$ Bit $and >=$ ```c short```, "natürliche" Grösse der Architektur],

  ```c long int```, [$>= 32$ Bit $and >=$ ```c int```],
  ```c long long int```, [$>= 64$ Bit $and >=$ ```c long```],
)

/ Dezimalzahl: Folge von Ziffern (`0..9`), die *nicht* mit `0` beginnt
/ Oktalzahl: Folge von Ziffern (`0..7`), die mit `0` beginnt
/ Hexadezimalzahl: Folge von Ziffern (`0..F`), die mit `0x` beginnt

- Typen-Suffixe können angehängt werden: `l,ll,u,ul,ull`. Inferrierte Typ ist der
  kleinste, in den Konstante passt, mindestens aber ```c int```
- Expliziter cast: ```c int x = 5; long y = (long) x;```

Die richtige Arithmetische Operation (signed oder unsigned) wird aus Typ abgeleitet. Aber: Typ
bleibt gleich, d.h. `int * int -> int`

= Arithmetische und Logische Operationen

Alle Operationen können ausschliesslich aus NAND dargestellt werden. Sie sind
leicht als Transistoren zu realisieren.

== Logische Operationen

=== Assembler
#grid(
  columns: (3fr, 2fr),
  [
    Intel 64: Ziel ist gleichzeitig Operand.
    Bitweise Ops interpretieren den Operanden *nicht* als Gesamtzahl
    (signed/unsigned).
  ],
  $
    & #```asm not z```         && =      && z <- overline(z) \
    & #```asm and z, q``` quad && = quad && z <- z and q \
    & #```asm or  z, q```      && =      && z <- z or q \
    & #```asm xor z, q```      && =      && z <- z xor q \
  $,
)
Bei manchen Instruktionen kann Grösse nicht abgeleitet werden, z.B.
```asm not [myvar]```. Dann ist ein size specifier benötigt,
z.B. ```asm not word [myvar]```

=== C

#table(
  columns: (2fr, 3fr),
  [Bitweise Operatoren], [Logische Operatoren],

  [
    Entsprechen direkt den Asm-Ops
  ],

  [
    Typ der Ausdrücke ist immer ```c int```, der Wert `0` oder `1`
  ],
  $
    & #```c x =   ~ z```      && =      && x <- overline(z) \
    & #```c x = z & q``` quad && = quad && x <- z and q \
    & #```c x = z | q```      && =      && x <- z or q \
    & #```c x = z ^ q```      && =      && x <- z xor q \
  $,

  $
    & #```c x =   !  z``` && = && x <- cases(1 "if" z = 0, 0 "otherwise") \
    & #```c x = z && q``` quad && = quad && x <- cases(1 "if" z != 0 and p != 0, 0 "otherwise") \
    & #```c x = z || q``` && = && x <- cases(1 "if" z != 0 or p != 0, 0 "otherwise") \
  $,
)

== Arithmetische Operationen

=== Assembler

#grid(
  columns: (2fr, 3fr),
  [

    Dank des Zweierkomplements sind diese Ops für (un-)signed gleich.
    $c$ ist das Carry-Flag, z.B. bei vorherigen Addition gesetzt.
  ],
  $
    & #```asm add z, q``` quad && = quad && z <- z + q \
    & #```asm sub z, q```      && =      && z <- z - q \
    & #```asm adc z, q```      && =      && z <- z + q + c \
    & #```asm sbb z, q```      && =      && z <- z - q - c \
    & #```asm neg z```         && =      && z <- 0 - z     && quad "2-Kompl." \
    & #```asm inc z```         && =      && z <- z + 1 \
    & #```asm dec z```         && =      && z <- z - 1 \
  $,
)

Folgende Operationen sind für Signed und Unsigned gleich:
- Bitweise Op ohne Interpretation als Gesamtzahl: ```asm and, or, xor, not```
- Aufgrund des Zweierkomplements: ```asm add, adc, sub, sbb, inc, dec```
- ```asm shl```, wegen $2 dot N(b) = 2(2^n −b) = 2^(n+1) −2b =>$
  2K von $2b$ als $n + 1$-Bit-Zahl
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

- Links-Shift um $m$ Bits: $dot 2^m$, Rechts-Shift um $m$ Bits: $div 2^m$
- Im Zweierkomplement mit $4$ Bit: $1110b div 2 = 0111b = 7 != −1$
- `>>` mit Sign-Extension heisst "Arithmetischer Rechts-Shift".

=== Sign-Extension

Beim Kopieren einer $n$-Bit-Zahl auf $n + m$-Bit-Speicherstelle werden die
$m$ oberen Bits auf $0$ gesetzt. Problem: Zweierkomplement
$ b = −1 = 1111b => 0000 space 1111b = 15d != −1 = 1111 space 1111b $
Anstatt $0$ muss $1$ kopiert werden
(_sign extension_): wird *nicht* in allen Befehlen automatisch ausgeführt (z.B.
```asm mov```).

=== Assembler

#grid(
  columns: (1fr, 3fr),
  [
    Rotates füllen statt mit $0$ oder $1$ mit ursprünglichen Bits auf.
  ],
  $
    & #```asm shl z, i``` quad && = quad && z <- z dot 2^i \
    & #```asm shr z, i``` && = && z <- z dot 2^(-i) && z "unsigned" \
    & #```asm sar z, i``` && = && z <- z dot 2^(-i) && z "signed" \
    & #```asm rol z, i``` && = && z <- "Left-Rotate" i "Bits" \
    & #```asm ror z, i``` && = && z <- "Right-Rotate" i "Bits" \
  $,
)

=== C

#grid(
  columns: (2fr, 1fr),
  [
    Beim `>>` wählt Compiler die Instruktion abhängig vom Typ: unsigned:
    ```asm shr```, signed: ```asm sar```.
    Rotates können in C nicht direkt ausgedrückt werden.
  ],
  $
    & #```c q << p``` space && = space && z <- q dot 2^p \
    & #```c q >> p```       && =       && z <- q div 2^p \
  $,
)

== Multiplikation

=== Unsigned

- Hat nur einen Operanden, der andere ist implizit: ```asm mul z```
- Je nach Bit-Grösse von $z$ sind Ergebnis und andere Operand:
#table(
  columns: (1fr, 2fr, 4fr),
  [Bits], [Ergebnis MSBs], [Ergebnis LSBs und zweiter Operand],
  `64`, `RDX`, `RAX`,
  `32`, `EDX`, `EAX`,
  `16`, `DX`, `AX`,
  `8`, `AH`, `AL`,
)

=== Signed

```asm mul```$=>^"Signed"$```asm imul```. Zusätzlich gibts drei Reg. pro
Grösse, zweiter Operand wird dabei explizit
mitgegeben: ```asm imul r, z```. (verwenden nur Ergebniss LSBs)

== Division

```asm div```$=>^"Signed"$```asm idiv```. Dividend $d$ verwendet dieselben
Register wie ```asm mul```, z.B. `RDX:RAX`. Quotient $q = d/z$ wird in LSBs von
$d$ geschrieben, z.B. `RAX`. Rest $r = d mod z$ wird in MSBs von $d$
geschreiben, z.B. `RDX`.

= Kontrollfluss

== Flags

Einzelne Bits, liegen im gemeinsamen Register `RFLAGS`, das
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

#grid(
  columns: 2,
  [
    Zu vielen CCs gibt es den negierten CC mit vorangestelltem `N`
    ```
    NC <=> CF = 0
    NA <=> CF = 1 OR ZF = 1
    ```],
  exbox(title: "Conditional Move", ```asm
  ; sets ZF = 1    if rax == 0
  dec rax
  ; sets rax = [q] if rax == 0
  cmovz rax, [q]
  ```),
)
=== Unsigned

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
#colbreak()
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

- ```asm cmp``` $approx$ ```asm sub``` ohne Veränderung der Operanden
- ```asm test``` $approx$ ```asm and``` ohne Veränderung des Ziel-Operanden, setzt aber Flags

== Bedingte Anweisungen

- ```asm cmovcc```: Conditional MOV
- ```asm jcc```: Conditional JMP
- ```asm setcc```: Schreibt $1$ in 8-Bit grosses Ziel wenn CC erfüllt, sonst $0$

=== C

Body von ```c if``` wird ausgeführt, wenn Bedingung nicht `0`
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

/*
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
*/
== Pointer-addition

Die Addition eines Integers zu einem ```c T*```-Pointer berücksichtigt die
Grösse ```c sizeof(T)```. Z.B. Bei
```c int *p = (int *)0x20;``` ist ```c p+1 == 0x24```
usw.

== Funktionen

Parameter können auf verschiedene Arten angegeben werden:
/ Register: Begrenzte Anzahl. Schwierig, wenn aus einer Sequenz eine andere Sequenz aufgerufen
  wird.
/ Globale Variablen: Speicher muss statisch reserviert werden. Rekursion- und
  Paralellisierungsprobleme.
/ Stack: Falls `call` verwendet wird, wird die Rücksprungadresse auch auf den Stack
  gelegt

=== Stack

/ Stackpointer: ```asm rsp```, zeigt auf zuletzt abgelegtes Element

- ```asm push q``` kopiert Element aus ```asm q``` auf den Stack und passt
  Stackpointer an\ #h(1fr) $approx$ ```asm sub rsp, 8``` #h(2em) ```asm mov [rsp], rax```
- ```asm pop z``` kopiert oberstes Element vom Stack nach ```asm z``` und passt
  den Stackpointer an #h(1fr) $approx$ ```asm mov rax, [rsp]``` #h(2em) ```asm add rsp, 8```

=== call/ret

Rücksprungadresse automatisch bekannt (die direkt nach dem Sprung).
- ```asm call a``` Nachfolgende Adresse $r$ auf den Stack und Sprung an $a$
- ```asm ret``` Adresse $r$ vom Stack und Sprung nach $r$

=== Frame Pointer

Durch ```asm call```s springt ```asm rsp``` hin und
her. Um Argumenten-Adressen nicht relativ zum Stackptr verwalten zu
müssen gibt es den Frame Pointer  ```asm rbp```

#grid(
  columns: (1fr, 2fr),
  [
    / Prolog: Am Beginn der Funktion
  ],
  ```asm
  push rbp     ; push caller's frame ptr
  mov rbp, rsp ; rbp <- rsp
  ```,

  [
    / Epilog: Am Ende der Funktion
  ],
  ```asm
  mov rsp, rbp ; rsp <- rbp, if rsp changed
  pop rbp      ; restore caller's frame ptr
  ```,
)

=== Calling Convention (CC)

Vereinbarung zwischen Caller und Callee darüber:
- wo Argumente übergeben werden
- wo Rückgabewerte übergeben werden
- welche Register die Funktion verändern darf
- wer den Stackframe für Argumente wieder abbaut
- wer den Stackframe für lokale Variablen ab- und aufbaut

#v(-.75em)
#line(length: 100%, stroke: .5pt)
#v(-.75em)

- wird durch Betriebssystem (zwischen Programmen) bzw. Compiler (innerhalb eines
  Programms) bestimmt
- für verschiedene Betriebssysteme oft verschieden
- für verschiedene Compiler oft verschieden
- ein Hauptgrund der Inkompatibilität verschiedener Compiler/OS

// CC bestimmt Performance des Gesamtsystems als Tradeoff:
// - Mehr Register verwendet $->$ weniger für Rechnungen verwendbar
// - Mehr Stack verwendet $->$ mehr langsame Speicherzugriffe generiert

=== Zwischenergebnisse

Man kann den benötigten Speicher mit einer Instruktion (de)allozieren:
```asm
sub rsp, 0x20         ; allocates 0x20 bytes on stack
add rsp, 0x20         ; deallocates 0x20 bytes on stack
```
Die Zwischenergebnisse liegen dann *über* derm Framepointer
```asm
mov rcx, [rbp - 0x8]  ; access memory for results
```

=== Lifetimes

Garantie, dass Speicherplatz den richtigen Wert beinhaltet:
/ Globale Variablen: so lange, wie das Programm läuft
/ Argumente: bis zum Ende der Ausführung der Funktion
/ Rückgabewerte: vom Ende der Ausführung der Funktion bis zur Auswertung durch
  den Aufrufer
/ Jede andere Variable: von Definition bis zum Ende des Blocks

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
/ int8_t, int16_t, int32_t, int64_t: ```c int``` mit genau $n$ Bits
/ intmax_t: grösster Signed-Integer-Typ
/ intptr_t: Signed-Integer-Typ, in den eine Adresse passt
/ uint8_t, ..., uintmax_t, uintptr_t: Unsigned-Varianten
/ size_t: Ergebnistyp des Operators ```c sizeof```. Unsigned Integer,
  Gross genug, um Grösse beliebiger Objekte zu enthalten
/ ptrdiff_t: Differenz zweier ```c T*```-Adressen (berücksichtigt die Grösse
  von ```c T```, muss gleicher Typ sein). Signed Integer.

== Arrays

```c T a[n];```
reserviert Speicher für ```c n``` Elemente vom Typ ```c T```
und assoziiert den Identifier (Label) ```c a``` mit der Adresse des ersten
Bytes. ```c a[b] == *(a+b)```

== Strings

```c
#include <string.h>
char s1[] = "abc"; /* == */ char s2[] = {'a', 'b', 'c', '\0'};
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
typedef struct Point { int x; int y; } Point;
Point p = {.x = 2, .y = 3}; /* == */ Point p = {2, 3};
```

Ein Typ heisst _vollständig_, wenn der Compiler genug Infos
hat, um die Grösse eines Objekts dieses Typs zu bestimmen, sonst
_unvollständig_.

== Unions

Member beginnen aber alle an der Adresse der Union.

== Casting

Integers werden immer implizit ineinander umgewandelt. Wenn Zieltyp:
- den Wert darstellen kann, bleibt der Wert unverändert
- unsigned Integer mit $n$ Bits ist, wird $2^n$ abgezogen, bis Wert darstellbar ist
- signed Integer ist, ist das Resultat implementierungs-abhängig

```c
if (px == 0) {}         // OK: tests for null pointer
if (px) {}              // OK: tests for null pointer
x = 0;
if (px == x) {}         // Not OK: tests for integer value 0
```

= Hauptspeicher

_Speicherzellen_, die jeweils einen Wert
speichern. Zugriff geschieht über _Speichercontroller_,
der mit Prozessor über _Speicherbus_ kommuniziert
#{
  let node = node.with(height: 1.5em, inset: 1pt, stroke: .5pt)
  let edge = edge.with(stroke: .5pt)
  align(center, diagram(
    spacing: (1.5em, 3pt),
    node((1, 1.5), [Speicherbus], stroke: none),
    node((1, .75), [Adresse], stroke: none),
    node((1, -.75), [Daten], stroke: none),
    node(enclose: ((1, -1), (1, 1)), width: 4em),
    node((0, 0), [Prozessor]),
    edge((0, -.25), <addr>, "-|>"),
    edge((0, .25), <data>, "<|-|>"),
    node(
      (1, -.25),
      shape: fletcher.shapes.circle,
      height: .5em,
      width: .5em,
      name: <addr>,
    ),
    edge(<addr>, (2, -.25), "-|>"),
    node(
      (1, .25),
      shape: fletcher.shapes.circle,
      height: .5em,
      width: .5em,
      name: <data>,
    ),
    edge(<data>, (2, .25), "<|-|>"),
    node((2, 0), [Speichercontroller]),
    edge("-|>", bend: 5deg),
    edge("<|-", bend: -5deg),
    node((3, 0), [Speicherzellen]),
  ))
}
/ Flüchtiger Speicher: verliert ohne Strom den Inhalt, schnell, klein
/ Nichtflüchtiger Speicher: behält ohne Strom den Inhalt, langsam, gross

== Lokalitätsprinzip

Arbeitsbereich $W(t, Delta t)$ eines Programms sind alle Speicherstellen,
die im Zeitraum $Delta t$ vor dem Zeitpunkt $t$ verwendet wurden (im
Intervall $[t - Delta t, t]$).

/ Zeitliche Lokalität: Speicherstelle bleibt längere Zeit im Arbeitsbereich
/ Räumliche Lokalität: Arbeitsbereich enthält benachbarte
  Speicherstellen

#{
  let ys = (1, 2, 1, 1, 3, 1, 1, 4, 1, 1, 5, 1)
  let xs = range(12).map(i => i + 1)
  exbox(grid(
    columns: (1fr, 1fr),
    [
      ```c
      for (i = 0; i < n; ++i) {
        s = s + a[i];
      }
      m = s / n;
      ```
      - Zeitliche Lokalität auf Variablen ```c s```, ```c i``` und ```c n```
      - Räumliche Lokalität auf Array ```c a```
    ],
    align(left, [#diagram2d(
        height: 8em,
        width: 90%,
        yaxis: (
          lim: (0, 6),
          label: "Adresse",
          ticks: xs.zip((
            ```c s```,
            ```c a[0]```,
            ```c a[1]```,
            ```c a[2]```,
            ```c a[3]```,
          )),
          subticks: none,
        ),
        xaxis: (lim: (0, 13), label: "Zeit", ticks: none),

        lq.scatter(xs, ys, size: .5em),
      )#v(1em)]),
  ))
}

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

- $l$ Byte lange Cachezeile $k$ beginnt immer an durch $l$ teilbarer Adresse $c_k$
- Unteren $log_2 l$ Bits von $c_k$ sind immer $0$
- Zeile $k$ umfasst die $l$ Adressen $c_k + 0$ bis $c_k + l - 1$
  - Unteren $log_2 l$ Bits der Adressen in $k$ sind die Zahlen von $0$ bis $l - 1$
  - Oberen $n - log_2 l$ Bits sind gleich (Bei $n$ Bit grossen Adressen)
- Cachezeilen bestimmbar durch oberen $n - log_2 l$ Bits (Tag $t_k = c_k 2^(-log_2 l)$)

== Fully-Associative Cache (FAC)

- Teilt den $2^m = M$ Byte grossen Cache in $P = M/l = 2^(m - log_2 l)$ Einträge auf.
- Overhead (Gesamtspeicherplatz der Tags): $P dot (n - log_2 l)$ Bit.
- Eintrag $i$ besteht jeweils aus Tag $t_i$ und Datenbytes ${d_(i,0), d_(i,1),
    ..., d_(i, l - 1)}$ (die im Hauptspeicher an den Adressen $c_i, ..., c_i + l - 1$ abgelegt sind)
- Die $n$-Bit-Adressen werden zusätzlich zu den Daten gespeichert
- Tag: $t_i = c_i/l$ (die oberen $n − log_2 l$ Bits)

#todo[diagrams]

=== Lookups

Zu jedem Eintrag gibt es einen Hardware-Baustein $c_i$, der $a^∗= a_i$
überprüft: $a^∗$ wird in Tag $t^∗$ (obere $n − log_2 l$ Bit) und Offset $j^∗$
(untere $log_2 l$ Bit) aufgeteilt. Alle $c_i$ vergleichen *gleichzeitig*, ob $t^∗= t_i$.
Passt ein $c_i$, wird $d_i,j^∗$ zurückgegeben.

#todo[diagrams]

#{
  let node = node.with(width: 3em, inset: 0pt, stroke: .5pt, height: 1.25em)
  let edge = edge.with(stroke: .5pt)
  align(center, diagram(
    spacing: (1.4em, 0pt),
    node((-.5, 2), $t^*$),
    edge((-.5, 2), (.25, 2), (.25, 0), (1, 0), "-|>"),
    edge((-.5, 2), (.25, 2), (.25, 3), (1, 3), "-|>"),

    node((1, 0), $c_0$),
    edge((2, 0), "<|-"),
    node((1, 3), $c_(P-1)$),
    edge((2, 3), "<|-"),

    node(width: 6em, (2, 0), $t_0$),
    node(width: 6em, (2, 3), $t_(P-1)$),

    node((2, 2), $dots.v$, stroke: none),

    node((2.8, 0), $d_(0,0)$),
    node((2.8, 3), $d_(P-1,0)$),

    node((3.55, 0), $d_(0,1)$),
    node((3.55, 3), $d_(P-1,1)$),

    node(stroke: none, (4.5, 0), $...$),
    node(stroke: none, (4.5, 3), $...$),

    node((5.5, 0), $d_(0,l-1)$),
    node((5.5, 3), $d_(P-1,l-1)$),
  ))
}
#grid(
  columns: (1fr, auto),
  align: center + horizon,
  $
    l & = 64 quad        && td((10 b) &"Tag" t &= #`0x0E9`) \
    n & = 16 quad        & \
    a & = #`0x3A7C` quad && tp((6 b) &"Offset" j &= #`60`) \
  $,
  grid-bits(
    fill: (x, y) => if y == 1 {
      if x >= 0 and x < 10 { colors-l.darkblue } else if x >= 10 {
        colors-l.purple
      }
    },
    ..range(16).rev().map(i => raw(str(i))),
    ..addr-bits.slice(0, 10).map(b => raw(str(b))),
    ..addr-bits.slice(10).map(b => raw(str(b))),
  ),
)

== Direct-Mapped Cache (DMC)

- $P = 2^p$ Einträge, mit $p$ Bits durchnummeriert
- Cachezeile mit Tag $t$ kann nur im Eintrag $e(t)$ (index) gespeichert werden \
  $=>$ Man benötigt man nur *einen einzigen* Vergleichsbaustein
- $e(t)$ sind die unteren $p$ Bits von $t$: $e(t) = t mod 2^p$
- Der Teil des Tags ohne das $e(t)$ heisst reduziertes Tag $t' = t/2^p$
- $t$ kann aus $t'$ und $e$ bestimmt werden: $t = t' dot 2^p + e$

=== Lookups

- Adresse $a^∗$ wird in $t'^∗$, $e^∗$ und $j^∗$ aufgeteilt
- Wenn $t'^* = t'_(e^*)$, dann ist $d_(e^*, j^*) = [(t'_(e^*) dot 2^p + e^*) dot 2^(log_2 l) + j^*]$

#todo[diagrams, collisions]

#{
  let node = node.with(width: 3em, inset: 0pt, stroke: .5pt, height: 1.25em)
  let edge = edge.with(stroke: .5pt)
  align(center, diagram(
    spacing: (1.4em, 0pt),
    node((-.5, 0), $t'^*$),
    edge("-|>"),
    node((1, 0), $c$),
    edge((1, 0), (2, 0), "<|-"),

    node(width: 6em, (2, 0), $t'_0$),
    node(width: 6em, (2, 3), $t'_(P-1)$),

    node((2, 2), $dots.v$, stroke: none),

    node((2.8, 0), $d_(0,0)$),
    node((2.8, 3), $d_(P-1,0)$),

    node((3.55, 0), $d_(0,1)$),
    node((3.55, 3), $d_(P-1,1)$),

    node(stroke: none, (4.5, 0), $...$),
    node(stroke: none, (4.5, 3), $...$),

    node((5.5, 0), $d_(0,l-1)$),
    node((5.5, 3), $d_(P-1,l-1)$),
  ))
}

#grid(
  columns: (1fr, auto),
  align: center + horizon,
  $
    l & = 64 quad        && td((7 b) &"Tag" t' &= #`0x1D`) \
    n & = 16 quad        && tg((3 b) &e &= #`1`) \
    a & = #`0x3A7C` quad && tp((6 b) &"Offset" j &= #`60`) \
  $,
  grid-bits(
    fill: (x, y) => if y == 1 {
      if x >= 0 and x < 7 { colors-l.darkblue } else if x >= 7 and x < 10 {
        colors-l.green
      } else if x >= 10 {
        colors-l.purple
      }
    },
    ..range(16).rev().map(i => raw(str(i))),
    ..addr-bits.slice(0, 10).map(b => raw(str(b))),
    ..addr-bits.slice(10).map(b => raw(str(b))),
    grid.cell(colspan: 10, [Tag `t` (10 b) = `0x0E9`]),
  ),
)

== $k$-Way Set-Associative Cache (SAC)

- Parallele Verwendung von $k$ DMC mit jeweils $P/k$ vielen Einträgen
- Jede Cachezeile kann in $k$ verschiedenen Einträgen gespeichert werden
- $k =$ _Set_. Jeder DMC im SAC heisst _Way_. Jeder Way arbeitet autonom
- #comment[Logik zum Aufteilen der Adresse kann gemeinsam verwendet werden]

=== Lookups

- Set-Nummer = Nummer des Eintrags $i$ in jedem Way und wird genauso
  aus der Adresse bestimmt. Der Lookup funktioniert genau wie im DMC.

#todo[diagrams, Mehrstufig]

#{
  let node = node.with(width: 3em, inset: 0pt, stroke: .5pt, height: 1.25em)
  let edge = edge.with(stroke: .5pt)
  // let node = node.with(width: 5em)
  v(-1em)
  align(center, diagram(
    spacing: (1.4em, 0pt),
    node((3, -1), "", stroke: none, width: 1pt, height: 2em),
    node((2, -1), $t'$),
    edge((2, -1), (1, -1), (1, 0), "-|>"),
    edge((2, -1), (5, -1), (5, 0), "-|>"),

    node(
      enclose: ((2, 0), (3.65, 2)),
      fill: colors-l.darkblue.lighten(50%),
    ),
    node(
      enclose: ((6, 0), (7.65, 2)),
      fill: colors-l.darkblue.lighten(50%),
    ),
    node((8.5, 1), [Set 1], stroke: none),
    node(
      enclose: ((2, 1), (8.5, 1)),
      inset: 0pt,
      fill: colors-l.purple.transparentize(50%),
    ),

    node(width: 2em, (1, 0), $c_0$),
    edge((1, 0), (1, 1), <t01>, "<|-"),

    node((2, 0), fill: colors.bg, $t'_(0,0)$),
    node((2, 1), fill: colors.bg, $t'_(0,1)$, name: <t01>),
    node((2, 2), $dots.v$, stroke: none),

    node(fill: colors.bg, (2.7, 0), $d_(0,0)$),
    node(fill: colors.bg, (2.7, 1), $d_(1,0)$),
    node((2.7, 2), $dots.v$, stroke: none),

    node(stroke: none, (3.15, 0), $...$),
    node(stroke: none, (3.15, 1), $...$),

    node(fill: colors.bg, (3.65, 0), $d_(0,l-1)$),
    node(fill: colors.bg, (3.65, 1), $d_(1,l-1)$),
    node((3.65, 2), $dots.v$, stroke: none),

    node((1.2, 2), td[Way 0], stroke: none),

    node(width: 2em, (5, 0), $c_1$),
    edge((5, 0), (5, 1), <t11>, "<|-"),

    node((6, 0), fill: colors.bg, $t'_(1,0)$),
    node((6, 1), fill: colors.bg, $t'_(1,1)$, name: <t11>),
    node((6, 2), $dots.v$, stroke: none),

    node(fill: colors.bg, (6.7, 0), $d_(0,0)$),
    node(fill: colors.bg, (6.7, 1), $d_(1,0)$),
    node((6.7, 2), $dots.v$, stroke: none),

    node(stroke: none, (7.15, 0), $...$),
    node(stroke: none, (7.15, 1), $...$),

    node(fill: colors.bg, (7.65, 0), $d_(0,l-1)$),
    node(fill: colors.bg, (7.65, 1), $d_(1,l-1)$),
    node((7.65, 2), $dots.v$, stroke: none),

    node((5.2, 2), td[Way 1], stroke: none),
  ))
}

= Dynamischer Speicher / Heap

Wünschenswerte Eigenschaften des Heaps:
- Beliebige Grösse der Speicherblöcke
- Minimaler Zeit-Overhead für Reservation und Rückgabe
- Minimale Metadaten (Blockgrösse, Startadresse, Status)
- Minimaler Daten-Overhead (Verschnitt)
/ Implizite Speicherfreigabe: #pro[Keine direkten Speicherlecks],
  #contra[Indeterministisches Zeitverhalten, Laufzeit Overhead, keine Kontrolle]
/ Interne Fragmentierung: _Heap-Implementierung_ reserviert grösseren Block als
  benötigt $=>$ zusätzlicher Speicher wird vom Programm nicht
  verwendet und kann nicht für andere Programme verwendet werden
/ Externe Fragmentierung: _Programm_ reserviert mehrmals Speicher, gibt
  unregelmässig frei $=>$ Speicherbild mit Löchern entsteht.
  Grosse Bereiche sind nicht reservierbar, obwohl
  Summe der Löcher genug wäre

== Mehrfache fester Blockgrösse

Speicher wird in Bereichen $n dot b$ reserviert mit Blockgrösse $b >= 1$.
Blöcke liegen dicht im Speicher $=>$
Anfangsadressen schnell
bestimmtbar (Array).
/ Kleinere Blöcke: mehr Metadaten, langsamer
/ Grössere Blöcke: höhere interne Fragmentierung
/ Dezentrale Metadatenspeicherung: Metadaten liegen bei den Blöcken
  - #pro[Schnelle Rekombination möglich]
  - #contra[Kein Schutz gegen Programmierfehler, die die Daten überschreiben]
  - #contra[Umsetzung Überlauferkennung mit "magischen Zahlen"]
/ Zentrale Metadatenspeicherung: Liegen in zentralen Struktur jenseits
  - #pro[Metadaten geschützt vor Überläufen]
  - #contra[Speicherplatz für Metadaten muss extra reserviert werden]\
    $=>$ Maximales Limit / Bitlisten / verkettete Listen

=== Bitlisten

- Bitliste beinhaltet ein Bit pro Speicherblock: _0_ = frei, _1_ = verwendet
- Freie Speicherbereich = Sequenz von ausreichend vielen Nullen
- #contra[Suche ist linear, kann sehr lange dauern, falls freier Platz erst
    hinten]

=== Verkettete Listen

Ein Listen-Element wird pro Speicherbereich erstellt mit Attributen
Status, Start (Adresse), Size (Anzahl Blöcke), Next
/ Reservation: Sequentielles Suchen nach freien Bereich $>=$ Node.Size
/ Freigabe: #pro[Schnelles Zusammenführen freier Bereiche]
// Rekombination freier Bereiche passiert wie folgt:
// - *Kein Nachbar frei:* Keine Rekombination
// - *Vorheriger N. frei:* Erweitere vorheriges Element, entferne dieses
// - *Nachfolgender N. frei:* Erweitere dieses, entferne nachfolgendes
// - *Beide N. frei:* Erweitere vorheriges, entferne dieses + nachfolgendes
/ Suchalgorithmen für freie Bereiche:
  / First Fit: Erste passende Lücke am Anfang. \
    $=>$ Ansammlung vieler kleiner Lücken am Anfang
  / Next Fit: Erste passende nach zuletzt reserviertem Bereich. \
    $=>$ Kleine Lücken überall, schlechter als First Fit
  / Best Fit: Durchsucht alle Lücken, wählt kleinste passende \
    $=>$ Grösster Speicherverschnitt, sehr langsam
  / Worst Fit: Durchsucht alle Lücken und wählt die grösste aus. \
    $=>$ Ebenso langsam und auch keine guten Ergebnisse

== Grössenklassen

Bereiche werden nur in bestimmten Grössen zur Verfügung gestellt
/ Quick Fit: Schnellere Suche nach freier Stelle: Sucht erstes Element aus der
  Liste der kleinsten passenden Grösse. Nachteil: Nachbarn nicht leicht zu finden,
  Rekombination freier Bereiche ist aufwendig

== Buddy-System

"Grössenklassen" mit Zweierpotenzen von $2^m$ (kleinste
Speicherbereichsgrösse) bis $2^n$ (gesamter Speicher)
/ Allokation: Freier $2^k$-Bereich wird aus der entsprechenden Liste
  zugewiesen. Falls nur grössere frei, führe rekursiv durch:
  - Halbiere freien $2^(k+1)$-Bereich in zwei Buddys
  - Der erste wird verwendet, anderer kommt in die $2^k$-Freiliste
  - Gibt es keinen freien $2^(k+1)$-Bereich teile $2^(k+2)$-Bereich, usw.
/ Freigabe: Überprüfe, ob Buddy des Bereichs in $2^k$-Freiliste
  - Nein: Füge den Bereich in die $2^k$-Freiliste ein
  - Ja: Entferne Buddy aus Freiliste, gebe
    $2^(k+1)$-Bereich frei
/ Rekombination: erfolgt nur mit Buddy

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

== Objekt-Pools

Bereich fester Grösse (_Page_) unterteilt in kleinere Bereiche gleicher
Grösse (_Objekte_). #contra[interne Fragmentierung] #pro[keine externe
  Fragmenierung]
- Keine Rekombination bei Rückgabe, da feste Objektgrösse.
- Falls mehr Objekte benötigt, wird neue Page angelegt und aufgeteilt
- Freie Objekte werden in Freiliste vorgehalten, häufig auch initialisiert

#todo[
  == Kombination (linux/winbloat)
]

= Virtueller Speicher (Hardware)

Verschiedene Privilege-Levels (PL0 bis PL3).
PL0 = alle Befehle verfügbar (OS), PL3 = Programme.
Nur in PL0 beschreibbares Register `IA32_LSTAR` beinhaltet
Adresse des Systemaufruf-Handlers.

#todo[diagrams]

== Virtuelle adressen

/ Transparenz: Prozess kennt nur seine virtuellen
  Adressen, merkt Übersetzung nicht, hat kein
  Zugriff auf reale Adressen / Mapping-Tabelle
/ Speicherschutz: MMU prüft bei jedem Zugriff
  Berechtigungen. Bei ungültigen Zugriffen wird ein Fault-Interrupt ausgelöst,
  den das OS behandelt
/ Flexibilität: Prozesse können im realen Speicher verschoben
  oder auf die Festplatte (sekundärer Speicher)
  ausgelagert werden (Swapping) // , ohne dass der Prozess dies merkt

=== Gültiger Zugriff

// + Prozess will auf gültige Adresse zugreifen
+ MMU findet Mapping in Mappingtabelle
+ MMU legt reale Adresse auf Speicherbus
+ Prozessor liest/schreibt Daten von/auf Speicherbus

=== Ungültiger Zugriff

// + Prozess will auf ungültige Adresse zugreifen
+ MMU stellt fehlendes Mapping fest
+ MMU signalisiert Fault-Interrupt
+ CPU ruft OS-Interrupt-Handler auf, OS übernimmt
/*
- Vorbereitung:
  + OS stellt Mappingtabelle pro Prozess bereit
  + OS hat sich auf Fault-Interrupt registriert
  + MMU kann Fault-Interrupt triggern
*/

=== Flexible Adressräume

OS kann Prozesse verschieben & virtuelle Adressräume
rekonfigurieren, z.B. bei Interrupt. Ablauf bei fehlenden Inhalten:
+ Prozess greift auf fehlenden Speicher zu: Fault-Interrupt
+ OS Interrupt Handler unterbricht Prozess, triggert OS Memory Manager
+ OS Memory Manager passt Speicher an
  + Lagert nicht benötigte Inhalte auf sekundären Speicher aus
  + Lädt fehlende Inhalte vom sekundären Speicher in Hauptspeicher
  + Passt Mapping Table an
+ OS setzt Prozess fort

== Arten des virtuellen Speichers

/ Segmentbasiert: (Veraltet) Segmente sind unterschiedlich gross
/ Seitenbasiert: Seiten sind immer gleich gross
/ Kombiniert: (Veraltet) Segment- und seitenbasiert

=== Seitenbasiert

Verwaltungseinheit = _Seite_ / _Page_.
Hauptspeicher besteht aus _Page Frames_,
bieten Speicherplatz für genau eine Page.
_Page Frame Number_ = Startadresse des
Page Frames ohne Offset-Bits.

#comment[
  Beispiel im 32-Bit System: Hauptspeicher-Adresse = `AB789000h`, Page Frame Number = `AB789h`
]

== MMU

#todo[shorten, mafs + diagrams]

- OS konfiguriert MMU per Prozess,
  welches virt. Adressen in reale übersetzt, Speicherzugriffe überwacht, Erzeugen
  realer Adressen übernimmt
- Virtuelle Adressen sind prozess-spezifisch. OS muss bei P-wechsel
  Pointer auf Page-Table des neuen P setzen (_Basis-Register_ `CR3` in x86)
- MMU übersetzt virt. Adr. basierend auf Basis-Register.
  Für häufig benutzte Adr. (keine Daten) gibts
  den _Translation Lookaside Buffer_ Cache
- Virtuelle Adresse wird aufgeteilt in _Offset_ (Adresse innerhalb der Page, 12 LSBs) und
  _Page Number_ (Restliche Bits).
  Nur die Page Number wird auf die Frame Number übersetzt, der Offset bleibt immer
  gleich

#exbox(grid(
  columns: (1fr, auto),
  [
    + Prozess greift auf virtuelle Adresse 87654321#sub[h] zu
    + MMU ermittelt Page Nr 87654#sub[h]
    + MMU schaut in Page Table nach
    + Page Frame Nr dort ist ABCD0#sub[h]
    + MMU bestimmt reale Adresse ABCD0321#sub[h]
  ],
  {
    let node = node.with(width: 6em, height: 1.25em, stroke: .5pt, inset: 0pt)
    let edge = edge.with(stroke: .5pt)
    let mnode = node.with(corner-radius: .5em)
    let xnode = node.with(stroke: none)
    align(center, diagram(
      spacing: (0pt, .4em),
      xnode((-1, 0), tp[Virtual Addr]),
      xnode((-1, 2), tp[Page Nr]),
      xnode((1, 2), tp[Offset], width: 3em),
      xnode((-1, 4), tp[Frame Nr]),
      xnode((-1, 6), tp[Real Addr]),
      mnode((0, 0), [87654321], fill: colors-l.darkblue),
      edge((-.2, 0), (-.2, 2), "-|>"),
      edge((.4, 0), (.4, 2), "-|>"),
      mnode((-.2, 2), [87654], width: 4em),
      edge((-.2, 4), "-|>"),
      mnode((.4, 2), [321], width: 2em),
      edge((.4, 6), "-|>"),
      mnode((-.2, 4), [ABCD0], width: 4em),
      edge((-.2, 6), "-|>"),
      mnode((0, 6), [ABCD0321]),
      mnode((-1, 3), [Page Table]),
      edge((-.2, 3), "-|>"),
    ))
  },
))

== Page Table

/ Inverted: 1 Eintrag pro physisches Frame #pro[spart Platz] #contra[Suche langsam]
/ Hashed: Nutzung einer Hashtabelle zur Adressierung #contra[Hash-Kollisionen]
/ Multi-Level: Wie Two-Level, nur wird Adresse bei $n$ Levels in $2 -> n$
  aufgeteilt mit $n - 1$ "Directories" + $1$ Page Table

/*Wird vom OS konfiguriert.
Die MMU muss wissen in welchem Page Frame die Page liegt und ob die Adresse der Page gültig ist.
Das OS muss wissen, ob die Page im Hauptspeicher oder im
sekundären Speicher liegt, ob sie überhaupt verwendet wird und ob
die Page seit dem letztem Einlagern verwendet wurde.*/

#todo[diagrams]

=== Single-Level

- Array mit Einträgen pro Page (Page Frame Number + Page-Status-Bits)
- #pro[Lookup ist sehr schnell (Index = Page Number)]
- #contra[Eintrag für jede mögliche Page $=>$ grosser Speicherbedarf]

=== Two-Level

#todo[diagram]

- Page Number aufgeteilt in _Directory Index_ und _Page Table Index_
- Es gibt viele Page Tables: Alle Pages mit gleichem Directory Index sind in derselben Page Table
- #pro[Nur benötigte Page-Tables existieren]
  - Page $P$ nicht verwendet $=>$ Used-Bit in Index $P$ von Page-Table $T = 0$
  - Alle Used-Bits von $T = 0 =>$ $T$ muss nicht alloziert werden $=>$
    Used-Bit $= 0$ an Index $T$ im Directory gesetzt
// - Die Page Directory zeigt auf Page Tables
// - Der Lookup ist zweistufig:
//   + Page Table in Directory bestimmen via Directory Index
//   + Weiter wie bei Single-Level Page-Table, aber mit Page Table Index statt
//     Page Number.

= Virtueller Speicher (Software)

Unterstes Bit = P-Bit ("Present"), entspricht dem Used-Bit.

#todo[shorten]

#table(
  columns: (1fr, 1fr),
  [P = 1], [P = 0],
  [Page ist im Hauptspeicher], [Page ist nicht im Hauptspeicher],
  [MMU kann direkt übersetzen, Layout der Page ist MMU-spezifisch],
  [MMU wirft Interrupt und schaut andere Bits nicht an],

  [
    - MMU setzt A-Bit ("Accessed") bei jedem Zugriff auf Page
    - MMU setzt D-Bit ("Dirty") bei jedem Schreibzugriff auf Page
    - Nur das OS kann beide Bits löschen
  ],
  [
    - OS kann frei bestimmen, was es speichert
    - Page Location Information: Infos, um Page im sekundären Speicher zu finden
    - Wenn diese Informationen ungültig, dann Schutzverletzung ("Segmentation Fault")
  ],
)

Ablauf im Interrupt:
- OS prüft, ob Lokalisierungsinfos gültig sind (sonst Schutzverletzung)
- Falls Hauptspeicher voll: OS entscheidet, welche andere Page entfernen
- OS initiiert Page-Transfer von sekundärem Speicher
- In der Zwischenzeit können andere Prozesse laufen
Sobald die Page geladen wurde:
- OS setzt Prozess mit Instruktion fort, bei der die MMU den Interrupt warf
- Prozess wiederholt Zugriff
- MMU kann Zugriff nun bedienen, da Present-Bit gesetzt
/ Dreschen (Thrashing): Problem: Häufiges Pagen aufgrund von kleinem
  Hauptspeicher oder vielen Prozessen.

== Ladestrategien

Entscheiden, welche Page wann geladen wird, beeinflussen somit die Häufigkeit von Page-Faults.
/ Demand Paging: Lade nur dann, wenn benötigt (Interrupt). \ #pro[Minimaler Aufwand] #contra[Lange Wartezeiten]
/ Prepaging: Lade Seiten frühzeitig. In Reinform kaum anzutreffen.
/ Demand Paging mit Prepaging: Demand Paging+benachbarte Pages mitladen.
  #pro[Weniger Page-Faults] #contra[Mitladen unnötigter Pages (evtl)]

== Entladestrategien

Entscheidet, wann modifizierte Pages zurückgeschreiben werden.
Beeinflusst Verzögerung bei Page-Fault.
/ Demand Cleaning: Zurückschreiben, wenn Frame wieder gebraucht wird.
  #pro[Minimaler Aufwand] #contra[Erhöhte Wartezeit]
/ Precleaning: Frühzeitiges Zurückschreiben.
  #pro[Reduzierte Wartezeit]\ #contra[Mehr Aufwand, falls Page
    verändert, war Schreiben vergebens]

== Verdrängungsstrategien

#todo[diagrams/exercises]

Entscheided welche Page aus dem Hauptspeicher entfernt wird, sobald Speicher
knapp wird. Massiver Einfluss auf Systemperformance.
/ Optimal: Ersetze Page, die am spätesten in der Zukunft gebraucht wird
/ FIFO: Ersetze älteste Page (Linked List). #pro[Keine Statusbits benötigt]\
  #contra[Béládys Anomalie (Grösserer Hauptspeicher $->$ mehr Page Faults)]
/ Second Chance: FIFO, Prüft zusätzlich A-Bit der ältesten Page:
  - Wenn 0: Page alt und nicht benutzt $=>$ weg
  - Wenn 1: OS löscht A-Bit und schiebt Page ans Ende der Linked-List
/ Clock: Second-Chance mit Zirkulärer Liste und Next-Pointer
/ Least Recently Used (LRU): Ersetze am längsten unbenutzte Page. #pro[Sehr nah
    am Optimum] #contra[Braucht Zeiteintrag $T$, manche MMUs unfähig]
/ Not Frequently Used (NFU): LRU aber anstatt $T$ ein Counter.
  #contra[Alte Pages können lange bleiben]
  / Aging: Counter $C$ gewichtet nach Zeit:
    $C <- (C >> 1) + (A << (n - 1))$
/ Working Set: Behalte Pages vom Working Set im Intervall $T$.
  Pro Page-Table-Eintrag Zeitstempel $t$.
  Statt Timer-Interrupt: Scanne Pages im Fault-Interrupt.
  Falls keine Page gefunden: Entferne älteste (saubere). \
  *Wenn $A = 1$:* Setze $t = "now"$ und $A = 0$. *Sonst ($A = 0$):*
  - *Wenn $"now" - t < T$:* Page im Working Set und bleibt
  - *Wenn $"now" - t >= T$:* Page nicht im Working Set und wird entfernt
/ WSClock: Clock + Working Set

= Ein- und Ausgabe (I/O)

#todo[summary S70 diagram]

/ Memory-mapped: Geräte liegen am Speicherbus, Adressbereiche pro Gerät,
  weniger Adressraum für Speicher, CPU braucht keine I/O-Logik
/ Port-mapped I/O: Geräte haben eigenen Bus,
  separat vom Speicher verwaltet.
  Zusätzliche CPU-Instruktionen für Gerät-Addressräume.
  / Via Speicherbus: Speicherbus hat
    zusätzliche Bitleitung (ob Speicher oder I/O verwendet wird).
    CPU braucht spezielle Instruktionen, zwei Adressräume.
    Speicher kann gesamten Adressraum verwenden.

== Kommunikationsmechanismen

=== Polling

CPU fragt regelmässig das Gerät, ob es bereit ist
/ Mit busy wait: Software pollt kontinuierlich.
/ Ohne busy wait: Software pollt in regelmässigen Abständen,
  arbeitet dazwischen an anderen Aufgaben.
  #contra[erfordert genaue zeitliche Analyse]

=== Interrupts

+ CPU führt Prozess P aus
+ Gerät sendet Interrupt an CPU, wenn bereit
+ CPU unterbricht P und führt _Interrupt-Handler (IH)_ aus
+ Interrupt-Handler kommuniziert mit Gerät
+ CPU fährt mit P fort, wenn Interrupt-Handler fertig
- _Interrupt Controller (IC)_
  ist verbunden mit Interrupt Pin der CPU + jedem Gerät, das Interrupts senden will.
  Er gibt der CPU Interrupt-Nr an
- CPU beinhaltet eine _Interrupt-Vektor-Tabelle_
  von Pointern (=Interrupt-Vektoren) auf Funktionen
  (=Interrupt-Service-Routinen).
  Beim Interrupt übergibt der IC die Interrupt-Nr an die CPU,
  welche den Index in der Tabelle repräsentiert.
  CPU ruft dann die entsprechende Funktion auf.
  #todo[diagram]

#[
  #set enum(numbering: "1.1)")
  + CPU prüft nach (fast) jeder Instruktion, ob Interrupt Pin gesetzt
  + Wenn ja: CPU unterbricht normale Ausführung
    + CPU sichert IP und Kontext (z.B. CPU-Flags), meist auf dem Stack
    + CPU holt sich die Nummer $n$ des Interrupts
    + CPU springt zum IH an Index $n$ in der Interrupt Vector Table
    + CPU fährt an der Stelle mit der Ausführung fort
  + Rücksprung aus Interrupt mit speziellen Instruktion (bei Intel `IRET`)
    - Stellt den Instruction Pointer und Kontext wieder her
  + Ausführung geht dann dort weiter, wo der Interrupt unterbrochen hatte
]

- IH müssen den Kontext erhalten:
  alle Register sichern (z.B. auf Stack).
  Keine Unterstützung vom OS möglich,
  kann leicht zum Crash führen
- Verschachtelte Interrupts: neuer IH unterbricht den gerade laufenden IH
- Interrupts können teilweise abgeschaltet werden, Z.B. in kritischen Sektionen.
  NMI = non-maskable Interrupt, kann nie abgeschaltet werden.

=== Direct Memory Access (DMA)

DMA-Controller übernimmt Kommunikation mit Gerät asynchron zur CPU
/ Idee: Gerät greift direkt auf Speicher zu
/ Zusätzlicher Baustein: DMA-Controller,
  steuert den Speicherbus anstelle der CPU,
  aus CPU-Sicht ein weiteres Gerät
/ Ablauf: #[
    #set enum(numbering: "1.1)")
    + CPU programmiert DMA für Transfer: Quelle, Ziel, Menge, Betriebsart
    + CPU gibt Speicherbus an DMA frei
    + DMA lässt Gerät direkt in Speicher kopieren
    + Für jedes Datum:
      + DMA legt Adresse auf Speicherbus
      + Gerät legt Daten auf Speicherbus
    + Nach Beendigung setzt DMA Interrupt
  ]

#todo[W13 S33 diagram]

==== DMA für Memory-mapped I/O (IOMMU)

Analog zur "normalen" MMU
- Erlaubt Speichervirtualisierung für den für Geräte reservierten Bereich
- Nur die CPU kann die IOMMU konfigurieren

Wichtig für Beschleunigung von virtuellen Maschinen
- Erlaubt es einem Gast-OS DMA einzusetzen.
- Host-OS konfiguriert die IOMMU
- $=>$ Geräte-DMA wird in Speicherbereich des Gast-OS umgeleitet
- $=>$ Gast-OS muss nichts von Virtualisierung wissen

#todo[diagram]

==== Betriebsarten

#table(
  columns: (1fr, 1fr),
  [Einzeltransfer], [Blocktransfer],
  [
    - CPU stösst DMA nur für einzelnen Transfer an, DMA gibt Bus gleich wieder frei
    - Wenn Gerät periodisch wenige Daten liefert
  ],
  [
    - DMA belegt Bus bis Transfer vollständig
    - Wenn Gerät viele Daten aufs Mal liefert
    - Z.B. Geräte mit eigenem Datenpuffer (Festplatte, Netzwerkkarte)
  ],
)

#todo[W13 S36 diagram]

== Treiber

Abstraktionslayer für HW-Kommunikation, gewährleistet Sicherheit, Stabilität,
Multiprogrammierung, Komplexitätsverringerung.

=== Treiber im Kern (klassisch)

- Benutzerprogramme können nur über OS-API auf HW zugreifen
- Für standardisierte HW bietet OS Standardtreiber
- Crash im Treiber kann OS-Crash zufolge haben

=== Treiber ausserhalb des Kerns (Microkernel-Architektur)

Alle Interrupt-Handler standardisiert: Stossen entsprechende Treiber-Prozesse an.
#pro[Stabilität] #contra[Performance (evtl)]
- Treiber laufen als Prozesse im User-Mode
- Nur Microkernel läuft im Kernel-Mode



#todo[
  = tododododo

  - examples
  - exercises

  = extras

  - binary/hex calc rules
  - which steps does the processor do when executing e.g. ```asm sub rdx, rbx```
  - components of a cpu/mmu etc
]
