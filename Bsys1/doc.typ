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

#let exbox = exbox.with(breakable: false)

= Prozessor

Der Prozessor und Speicher sind getrennt und sind durch einen Speicherbus
verbunden. Dieser umfasst:

/ Adressbus: enthält Adresse der Speicherzelle, auf die zugegriffen werden soll
/ Datenbus: enthält Daten, die aus Speicherzelle gelesen wurde bzw. in diese
  geschrieben werden soll
/ Steuersignale: die z.B. angeben, ob gelesen oder geschrieben werden soll

#table(
  columns: (50%, 50%),
  [Schreibvorgang], [Lesevorgang],
  [
    + Prozessor legt Adresse auf Adressbus
    + Prozessor legt Daten auf Datenbus
    + Prozessor aktiviert Speicherbus zum Schreiben
  ],
  [
    + Prozessor legt Adresse auf Adressbus
    + Prozessor aktiviert Speicherbus zum Lesen
    + Speicher legt Daten auf Datenbus
  ],
)

- Jeder Prozessor enthält eine kleine Menge an Speicher: die _Register_
- Jeder Prozessor besteht aus vielen kleinen Bausteinen, die jeweils eine
  _Operation_ durchführen können
  - Operationen können Register und/oder den Speicherbus lesen und/oder
    schreiben
  - Operationen können 0 bis n Operanden (Register, Adressen, Daten) haben
  - Die Anzahl und Art von Operationen ist immer prozessor-spezifisch, aber auf
    den meisten Prozessoren ähnlich

== Instruktionen

Eine _Instruktion_ ist die Kombination einer Operation mit Operanden, z.B.
"Kopiere Wert aus Register x in Register y". #box[```asm mov y, x ```]

=== Codierung

Operationen und Register werden durchnummeriert. Gemeinsam mit Daten- und/oder
Adressoperanden ergibt sich eine Bytesequenz.

#exbox(
  title: ["Addiere 12345678#sub[h] zu Register 1" auf Intel 64 Architektur],

  bytes-tbl(
    big-endian: false,
    smol-byte: false,
    show-addr: false,
    [12],
    [34],
    [56],
    [78],
    [C1],
    [81],
    extra: (
      grid.cell(colspan: 2, [Opcode]),
      grid.cell(colspan: 4, [12345678#sub[h]]),
    ),
  ),
)

Die Gesamtheit aller möglichen (binären) Instruktionscodes eines Prozessors
(Maschine) ist sein Maschinencode und wird vom Hersteller festgelegt.

=== Sequenzen

Die Sequenzen der Instruktionen können an mehreren Orten liegen:
- Hart-codiert im Prozessor: Sequenz kann nach Produktion des Prozessors nie
  geändert werden
- Im Hauptspeicher: Sequenz kann beliebig geändert werden, muss über den
  Speicherbus abgefragt werden

Der Prozessor hat ein spezielles Register, das die Adresse des nächsten Befehls
im Hauptspeicher enthält (Befehlszeiger / _instruction pointer_ IP / _program
counter_ PC).

=== Takt / Zyklus

Der gesamte Computer ist getaktet: Alle Bausteine (auch im Prozessor, im
Speicher etc) erhalten ein Takt-Signal (_Clock_)

Über mehrere Takte hinweg führt der Prozessor folgende Schritte aus (_Zyklus_):
+ Prozessor fordert Instruktion ab der Adresse an, die im Befehlszeiger steht
+ Prozessor decodiert Operation und Operanden aus Instruktion
+ Prozessor wählt mit Operation korrespondierenden Baustein aus
+ Aktiver Baustein liest ggf. aus den Registern
+ Aktiver Baustein führt ggf. Berechnung aus
+ Aktiver Baustein schreibt ggf. in die Register
+ Prozessor erhöht Befehlszeiger entsprechend der Länge der Instruktion
Diese Schritte können stark parallelisiert werden (_Pipelining_)

= Maschinencode

Intel 64 Prozessoren basieren auf einer Little-Endian-Architektur. Es gibt 2
Modi: 32 Bit (Legacy) und 64 Bit, befassen uns hier aber nur mit 64 Bit.

== Intel Terminologie

#deftbl(
  [Byte],
  [8 Bit],
  [Word],
  [2 Byte / 16 Bit],
  [Doubleword],
  [4 Byte / 32 Bit, auch DWord],
  [Quadword],
  [8 Byte / 64 Bit, auch QWord],
  [Double Quadword],
  [16 Byte / 128 Bit, auch DQWord],
)

Intel-Prozessoren verwenden als kleinste Einheiten einzelne Bytes (8 Bit). Ein
einzelnes Bit muss immer mit dem gesamten Byte verarbeitet werden. Dargestellt
werden die Bytes als 2 hexadezimale Stellen $s_0$ und $s_1$, wobei die
höherwertige Ziffer immer links steht ($s_1 s_0$).

Ein Word hat 4 hexadezimale Stellen $s_0$ bis $s_3$, wobei es üblich ist, die
Stellen *von rechts nach links* ($s_3 s_2 s_1 s_0$) zu schreiben.

== Formate

Die Bytes werden im _Big-Endian_ Format *von rechts nach links* und im
_Little-Endian_ Format *von links nach rechts* geschrieben.

#table(
  columns: (1fr, 1fr),
  table-header([Big-Endian], [Little-Endian]), bytes-tbl([CA], [FE]),
  bytes-tbl([CA], [FE], big-endian: false),
  [
    Zahlen beginnen mit dem "grossen Ende", dem _MSByte_ (Most Significant)
  ],

  [
    Zahlen beginnen mit dem "kleinen Ende", dem _LSByte_ (Least Significant)
  ],

  bytes-tbl([87], [65], [43], [21]),
  bytes-tbl([87], [65], [43], [21], big-endian: false),
)

Vorteil von Little-Endian ist, dass man ein DWord mit Nullen in den
höherwertigen Stellen als Word oder Byte mit derselben Adresse verwenden kann.

#table(
  columns: (1fr, 1fr),
  table-header([Big-Endian], [Little-Endian]),
  bytes-tbl([00], [00], [00], [56], extra: (
    grid.cell(colspan: 3, stroke: none)[],
    [Byte],
    grid.cell(colspan: 2, stroke: none)[],
    grid.cell(colspan: 2)[Word],
    grid.cell(colspan: 4)[DWord],
  )),

  bytes-tbl(
    [00],
    [00],
    [00],
    [56],
    extra: (
      [Byte],
      grid.cell(colspan: 3, stroke: none)[],
      grid.cell(colspan: 2)[Word],
      grid.cell(colspan: 2, stroke: none)[],
      grid.cell(colspan: 4)[DWord],
    ),
    big-endian: false,
  ),
)

= Assembler

Der Assembler ist ein Programm, das textuelle Befehle in Maschinencodes
übersetzt. Konventionen hängen massgeblich vom Hersteller des Assemblers ab,
selbst für denselben Prozessor. Wir verwenden in diesem Modul den Netwide
Assembler #link("https://www.nasm.us/xdoc/2.13.01/html/", "NASM").

== Spezifikation von Daten

#table(
  columns: (1fr, 1fr),
  table-header([Quellcode], [Resultat im Binär-Output]), ```asm db 48```,
  [das Byte `48d`], ```asm db 0x35, 0h21, 049h```,
  [die drei Byte `35h, 21h, 49h`], ```asm db 'a'```,
  [das Byte mit dem ASCII-Code von `a` = `61h`\ $equiv space$```asm db 0x61```],
  ```asm db 'Hallo'```,

  [die ASCII-Codes von `H`, `a`, `l`, `l` und `o`\
    $equiv space$```asm db 0x48, 0x61, 0x6c, 0x6c, 0x6f```],
)
Statt einzelnen Bytes können auch Words, DWords und QWords spezifiziert werden,
Endianness muss dann zwingend beachtet werden:

```asm
dw 0x2135 ; = db 0x35, 0x21
dd 0x2135 ; = db 0x35, 0x21, 0x00, 0x00
dq 0x2135 ; = db 0x35, 0x21, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
```

=== Spezifikation von Zahlen

`$` Präfix auch möglich.

#table(
  columns: 3,
  [Base], [Suffix], [Präfix],
  [Hex], `H / X`, `0h / 0x`,
  [Dec], `D / T`, `0d / 0t`,
  [Oct], `Q / O`, `0q / 0o`,
  [Bin], `B / Y`, `0b / 0y`,
)

== Bits

NASM übersetzt fast jede Anweisung direkt in Binärzahlen und schreibt diese als
Sequenz von Bytes in die Zieldatei
```asm
nop           ; 90h
not rax       ; 48h F7h D0h
mov rax, rbx  ; 48h 89h D8h
```
Traditionell arbeitet der NASM im historischen 16-Bit-Modus, Operationen haben
hier andere Opcodes als im 64-Bit-Modus. Der 64-Bit-Modus wird mit der Direktive
#box(```asm BITS 64```) aktiviert (möglichst als 1. Zeile)

== Offset

Nummeriert man die Bytes in der Ausgabe-Sequenz fortlaufend, erhält jedes Byte
einen _Offset_ (Adresse, Index).

#grid(
  columns: 2,
  gutter: 2em,
  ```asm
  ...
  dd 0x12345678
  ...
  ```,
  bytes-tbl(
    big-endian: false,
    show-byte: false,
    [12],
    [34],
    [56],
    [78],
  ),
)

`$` bezeichnet den aktuellen Offset, bevor die von der aktuellen Zeile
generierten Bytes in die Ausgabe-Sequenz geschrieben werden.

```asm
db 'BSys 1?!'
dq $
; erzeugt                 42 53 79 73 20 31 3f 21 08 00 00 00 00 00 00 00
```

== Labels

Am Anfang jeder Zeile in der Quelle kann ein Label stehen, das *nicht* in
Maschinencode übersetzt wird:

```asm
my_text: db 'BSys 1?!'
current: dq current
; erzeugt auch            42 53 79 73 20 31 3f 21 08 00 00 00 00 00 00 00
```

Intern assoziiert der Assembler das Label $w$ mit dem Offset $A(w)$ des
nachfolgenden Befehls in der Ausgabedatei und ersetzt jede Verwendung von $w$ in
der Quelle durch $A(w)$ in der Ausgabe-Sequenz.

#bytes-tbl(
  show-byte: false,
  show-i-addr: false,
  columns: range(16).map(_ => 2.5em),
  [42],
  [53],
  [79],
  [73],
  [20],
  [31],
  [3f],
  [21],
  [08],
  [00],
  [00],
  [00],
  [00],
  [00],
  [00],
  [00],
  extra: (
    grid.cell(colspan: 8, align(left, ` ^ my_text`)),
    grid.cell(colspan: 8, align(left, ` ^ current`)),
  ),
)

NASM kann während der Übersetzung einfache Arithmetik ausführen:

```asm
length: dq after_my_text - my_text
my_text: db 'BSys 1?!'
after_my_text:
; erzeugt                 08 00 00 00 00 00 00 00 42 53 79 73 20 31 3f 21
```

== Flat-Form Binaries

Per default erzeugt der NASM sogenannte _Flat-Form Binaries_ (plain/pure/raw):
Die reine Bytesequenz analog zum Quell-Text ohne Zusatzinformationen.

== Objekt-Dateien

Objekt-Dateien enthalten darüber hinaus noch weitere Informationen, die später
benötigt werden, u.a. die Symboltabelle.
/ Exportierte Symbole: mit ```asm global``` deklarierte Label
/ Importierte Symbole: mit ```asm extern``` deklarierte Label, haben keinen
  definierten Wert innerhalb der Objekt-Datei
Auf 64-Bit Linux sind Objekt-Dateien im Format ELF64 mit Endung `*.o`
```sh
nasm -f elf64 prog.asm -o prog.o
```
ELF64 kann mit dem Tool `objdump` analysiert werden:
```sh
objdump -t -d -Mintel prog.o
```

=== Symboltabelle

Die Symboltabelle enthält einen Eintrag pro Symbol.

```asm
global x, y
extern z
dq 0, 0
w: dq 0x12345678
x: dq 0xCAFEFACE
y: dq z
```

#grid(
  columns: (2fr, 2.5fr, 1fr, 2fr, 1fr),
  gutter: 5pt,
  ..(
    [Offset],
    [Attribute (g)lobal, (l)ocal],
    [Sektion],
    [Zusatzinformationen],
    [Name],
  ).map(
    i => [*#i*],
  ),
  `0000000000000010`, `l`, `.text`, `0000000000000000`, `w`,
  `0000000000000000`, ` `, `*UND*`, `0000000000000000`, `z`,
  `0000000000000018`, `g`, `.text`, `0000000000000000`, `x`,
  `0000000000000020`, `g`, `.text`, `0000000000000000`, `y`,
)
Das als extern deklarierte Label `z` erscheint als `*UND*` (undefined)

== Register

Es wird zwischen "General Purpose" und "Special Purpose" Register unterschieden.

/ General Purpose: Kann nach belieben verwendet werden
/ Special Purpose: Wird von der CPU für einen spezifischen Zweck verwendet, nur
  gewisse Operationen können darauf zugreifen.

Ursprünglich hatten Intel-Prozessoren (ab dem 8088) 16-Bit-Register, die in zwei
8-Bit-Register (`AH AL`) unterteilt wurden.

Man kann sowohl `AX` als auch `AL` oder `AH` in Instruktionen verwenden.

Mit der 32-Bit-Architektur wurden diese Register um namenlose 16-Bit erweitert
($->$ `EAX`), Mit der 64-Bit-Architektur um weitere 32-Bit ($->$ `RAX`).

Mit der ISA Erweiterung enstand aber auch eine neue Limitierung: `ah`, `bh`,
etc. können nicht in allen Situation verwendet werden.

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

=== Allzweckregister

General Purpose Registers (GPRs)

/ RAX: Accumulator, für einige Rechenoperationen das einzige mögliche Register
/ RCX: Counter für Schleifen und Stringoperationen
/ RDX: Pointer für I/O-Operationen
/ RBX: Datenpointer
/ RSI, RDI: Quell- und Zielindizes für Stringoperationen
/ RSP: Stackpointer, Adresse des allozierten Stacks
/ RBP: Basepointer, Basis des Stackframe der Funktion
/ R8 - R15: Zusätzliche Register

*Wichtig:* Die Verwendungszwecke sind reine Konvention und nicht zwingend.

=== Spezialregister

Special Purpose Registers (SPRs)

/ RIP: Instruction Pointer, zeigt auf die nächste Instruktion
/ SS, CS, DS, ES, FS, GS: Segment Register (kaum noch verwendet)
/ RFLAGS: Flags die spezifische Situationen markieren (z.B. Integer Overflow)
/ CR0 - CR15: Control-Registers um die CPU zu konfigurieren
/ GDTR: Enthält die Adresse der GDT - verwendent für VM
/ LDTR: Enthält die Adresse der LDT - verwendent für VM
/ IDTR: Enthält die Adresse der IDT - verwendent für VM
/ TR: Enthält die Adresse des TSS - verwendet für Task Switching

#pagebreak()

=== Übersicht

#let byteblock(n) = grid.with(
  columns: (n, n),
  inset: (y: 2pt),
  gutter: 0pt,
  align: center + horizon,
)

#align(center, grid(
  columns: range(8).map(_ => 5em),
  inset: (y: 2pt),
  gutter: 0pt,
  align: center + horizon,
  ..range(8)
    .rev()
    .map(x => grid.cell(stroke: colors.fg, [#{ x * 8 + 7 }...#{ x * 8 }])),

  ..("A", "C", "D", "B")
    .map(x => (
      grid.cell(colspan: 4, rowspan: 2, stroke: colors.orange, raw(
        "R" + x + "X",
      )),
      grid.cell(colspan: 2, rowspan: 2, stroke: colors.green, raw(
        "E" + x + "X",
      )),
      grid.cell(stroke: colors.darkblue, raw(x + "H")),
      grid.cell(stroke: colors.purple, raw(x + "L")),
      grid.cell(stroke: colors.red, colspan: 2, raw(x + "X")),
    ))
    .join(),
  grid.hline(stroke: 2pt + colors.fg),
  ..("S", "B")
    .map(x => (
      grid.cell(colspan: 4, rowspan: 2, stroke: colors.orange, raw(
        "R" + x + "P",
      )),
      grid.cell(colspan: 2, rowspan: 2, stroke: colors.green, raw(
        "E" + x + "P",
      )),
      grid.cell(stroke: colors.darkblue, raw("-")),
      grid.cell(stroke: colors.purple, raw(x + "PL")),
      grid.cell(stroke: colors.red, colspan: 2, raw(x + "P")),
    ))
    .join(),
  ..("S", "D")
    .map(x => (
      grid.cell(colspan: 4, rowspan: 2, stroke: colors.orange, raw(
        "R" + x + "I",
      )),
      grid.cell(colspan: 2, rowspan: 2, stroke: colors.green, raw(
        "E" + x + "I",
      )),
      grid.cell(stroke: colors.darkblue, raw("-")),
      grid.cell(stroke: colors.purple, raw(x + "IL")),
      grid.cell(stroke: colors.red, colspan: 2, raw(x + "I")),
    ))
    .join(),
  grid.hline(stroke: 2pt + colors.fg),
  ..("8", "...", "15")
    .map(x => (
      grid.cell(colspan: 4, rowspan: 2, stroke: colors.orange, raw(
        "R" + x,
      )),
      grid.cell(colspan: 2, rowspan: 2, stroke: colors.green, raw(
        "R" + x + "D",
      )),
      grid.cell(stroke: colors.darkblue, raw("-")),
      grid.cell(stroke: colors.purple, raw(x + "B")),
      grid.cell(stroke: colors.red, colspan: 2, raw("R" + x + "W")),
    ))
    .join(),
))

Kompatibilität: 64-Bit ISA Instruktionen haben `REX` Präfix (Der NASM fügt
diesen ein wenn nötig). Betroffen sind `SPL, BPL, SIL` und `DIL`.

Bsp: ```asm mov ah, sil``` entspricht ```asm REX mov ah, sil```

Würde ```asm mov spl, sil``` bedeuten, wird nicht vom Assembler akzeptiert. Die
Instruktionen könnten kodiert werden, hätten aber falsche Semantik.

== Instruktionen

Operationen benötigen unterschiedlich lange: Die schnellsten benötigen 1
Prozessorzyklus, die langsamsten mehrere 100.

Operationen, die auf den Speicher zugreifen müssen, müssen auf den Speicher
warten: Ist der Operand im Cache: 4 bis 70 Zyklen, ansonsten: mehrere 100 Zyklen

Bestimmte Operationen könnten nur mit immensem Aufwand schneller gemacht werden
(z.B. Division)

Instruktionen sind Binärzahlen, die die Operation und die Operanden codieren.
Sie können auf Intel 64 unterschiedlich lang sein (1 bis 15 Byte). Die Anzahl
und Grösse der Parameter hängen von der Operation ab. Die Länge einer
Instruktion ist nicht in der Sequenz enthalten, eine Sequenz muss von Anfang an
Instruktion für Instruktion durchgegangen werden, um diese richtig decodieren zu
können.

=== Datentransfer-Operationen

```asm mov ziel, quelle ```
Kopiert in das Ziel von der Quelle. Nach Ausführung der Operation enthalten
Quelle und Ziel den gleichen Wert.

In ein _Register_ kann man kopieren:
#block(breakable: false, table(
  columns: 3,
  table-header([Woher], [Befehl], [Auswirkung]),
  [Von einem anderen Register],
  [ ```asm mov rax, rbx``` ],

  [Setze Inhalt von `rax` gleich Inhalt von `rbx`],
  [Eine Konstante],
  [ ```asm mov rax, 0x8000``` ],

  [Setze Inhalt von `rax` gleich `8000h`],
  [Vom Speicher],
  [ ```asm mov rax, [0x8000]``` ],

  [Setze Inhalt von `rax` gleich Inhalt von `8000h ... 8007h`],
))

In den _Speicher_ kann man kopieren:
#table(
  columns: 3,
  table-header([Woher], [Befehl], [Auswirkung]),
  [Von einem Register],
  [ ```asm mov [0x800], rbx``` ],

  [Setze Inhalt von `8000h ... 8007h` gleich Inhalt von `rax`],
  [Eine Konstante],
  [ ```asm mov qword [0x8000], 5``` ],

  [Setze Inhalt von `8000h ... 8007h` gleich `5`],
)
aber *nicht* direkt vom Speicher in den Speicher.

Operandengrössen können explizit mit `byte, word, dword, qword`, etc angegeben
werden.

Generell können die Operanden 8 Bit, 16 Bit, 32 Bit oder 64 Bit betragen, die
Operanden müssen aber gleich gross sein, z.B.

```asm mov eax, ebx``` #h(1em) OK, beide Register 32-Bit gross

```asm mov eax, rbx``` #h(1em) Fehler, `eax 32` Bit, `rbx 64` Bit

Im Maschinencode gibt es für jede Operandengrösse eine eigene Instruktion

#table(
  columns: (1fr, 2fr, 2fr),
  table-header([Bit], [Befehl], [Code]), `8`, ```asm mov al, bl```,
  `88 D8`, `16`, ```asm mov ax, bx```,
  `66 89 D8`, `32`, ```asm mov eax, ebx```,
  `89 D8`, `64`, ```asm mov rax, rbx```,
  `48 89 D8`,
)

=== Adressierung

Speicherstellen können auf verschiedene Weisen spezifiziert werden.
/ Displacement: `[ a ]` Die Adresse `a` der Speicherstelle folgt unmittelbar \
  ```asm
  mov rax, [0x8000]
  ```
/ Base (Register): `[ r ]` Die Adresse der Speicherstelle steht in einem
  Register `r` \
  ```asm
  mov rbx, 0x8000
  mov rax, [rbx]
  ```
/ Scaled Index: `[ i * s ]` Die Adresse `i * s` besteht aus einem Index `i`
  (Register) skaliert mit einer Konstante `s` (1,2,4 oder 8) \
  ```asm
  mov rcx, 0x1000
  mov rax, [rcx * 8]
  ```
/ Jede Summe der drei vorherigen: Alle drei Adressierungsmodi können beliebig
  addiert werden \
  ```asm
  mov rbx, 0x4000
  mov rcx, 0x1000
  mov rax, [0x2000 + rbx + rcx * 2]
  ```

Wenn man nur die Adresse berechnen möchte, kann man die Operation `lea` (Load
Effective Address) verwenden (greift nicht auf Speicher zu):

```asm
mov rbx, 0x4000
mov rcx, 0x1000
lea rax, [0x2000 + rbx + rcx * 2]
```

== Linker

Programme werden üblicherweise aus mehreren Assemblerdateien generiert. Der
Assembler erzeugt aus einer Assemblerdatei eine Objekt-Datei. Der Linker `ld`
erstellt aus einer oder mehreren Objekt-Dateien ein Executable.

Mit ```sh ld -r prog.o prog2.o -o prog3.o``` können wir partiell linken: Jedes
Symbol erhält einen eigenen Platz im gelinkten Objekt; globale Symbole werden an
einen neuen Offset verschoben. Durch `-r` wird kein Executable erzeugt, sondern
eine weitere Objekt-Datei.

=== Einsprungspunkt

In jedem Executable muss der Einsprungspunkt (entry point) definiert werden (die
Adresse, auf die der IP gesetzt wird, wenn das Programm gestartet wird). Die
wird vom Linker gesetzt und ist standartmässig die Adresse des Labels `_start`,
Kann auf der Kommandozeile geändert werden

```sh ld -e main my_prog.o -o my_prog```

=== Syscalls

Die Instruktion `syscall` übergibt die Ausführung an das OS. Wenn das OS fertig
ist, geht es an der Stelle nach dem Syscall weiter. In `rax` übergibt man den
Code für die OS-Funktion, für allfällige Parameter werden auf Intel 64
verwendet: `rdi, rsi, rdx, r10, r8, r9`. Codes und Parameter können je nach
Architektur ändern; sind aber im allgemeinen recht konstant

=== Ende des Programms

Programme müssen explizit beendet werden: das OS weiss nicht, wann das Programm
zuende ist. Dazu gibt es den OS-Syscall `exit`, üblicherweise Code `60` mit
einem einzigem Parameter: einem 8-Bit Exit-Code. Ein Programm hat also immer
folgenden Rahmen:
```asm
global _start
_start:
...
mov rax, 60     ; syscall exit
mov rdi, 0      ; exit code
syscall
```

= C

== Toolchain

Die Bestandteile der C Toolchain sind:
+ C Präprozessor
+ C Compiler
+ Assembler
+ Linker

#diagram(
  node((0, 0), `.c`),
  node((1, 0), shape: fletcher.shapes.chevron, [Präprozessor]),
  node((2, 0), `.c`),
  node((3, 0), shape: fletcher.shapes.chevron, [Compiler]),
  node((4, 0), `.asm`),
  node((5, 0), shape: fletcher.shapes.chevron, [Assembler]),
  node((6, 0), `.o`),
  node((7, 0), shape: fletcher.shapes.chevron, [Linker]),
  node((8, 0), `exe`),
)

Es lassen sich 3 Sprachebenen unterscheiden:
/ Präprozessor: definiert Direktiven, die im Programm vor dem eigentlichen
  Übersetzen als Textersetzung durchgeführt werden
/ Basiskonstrukte: bestimmen das Grundgerüst eines Programms, z.B. Variablen,
  Schleifen, Verzweigungen.
/ Standardbibliotheken: stellen Funktionen und Typen bereit, die die
  Basis-Funktionalität enthalten

== Präprozessor

Der Präprozessor verarbeitet die Input-Datei in mehreren Durchläufen. In jedem
Durchlauf verarbeitet er die gesamte Datei einmal.

+ Entfernen aller Kommentare und umwandeln fortgesetzter Zeilen, die mit \\
  enden, in eine einzige Zeile.
+ Tokenization
+ Preprocessor directives + Macro expansion

=== Tokenization

Es gibt 5 Klassen von Tokens:
/ Bezeichner (identifiers):
  beginnt mit einem Buchstaben (a-zA-Z) oder \_ gefolgt von einer Sequenz aus
  Buchstaben, \_ oder Ziffern (0-9)
/ Präprozessor-Zahlen:
  Beginnt mit einer Ziffer Gefolgt von einer Sequenz aus Ziffern, Buchstaben,
  \_, ., oder Exponenten (e+, E+, e−, E−, p+, P+, p−, P−). Vor der ersten Ziffer
  kann auch ein Punkt . stehen.
/ String- und Character-Literale:
  String-Literale beginnen und enden mit \", Character-Literale beginnen und
  enden mit \'
/ Operatoren und Satzzeichen (punctuators):
  Jede der folgenden Zeichen bzw. Zeichenkombinationen gilt als Punctuator:
  ```
  ( ) [ ] { } . , : ; ? ... -> # ##
  = + - * / % & | ^ ~ ! << >> == != < > <= >= && ||
  *= /= %= += -= ++ -- <<= >>= &= |= ^=
  ```
  Der Präprozessor ist greedy, d.h. er versucht immer das grösstmögliche Token
  zu bilden.
/ Sonstige: \
  #align(center)[Dinosaurs are my best friends \
    Through thick and thin, till the very end \
    People tell me, do not prеtend \
    Stop living in your made up world again \
    But the dinosaurs, thеy're real to me \
    They bring me up and make me happy \
    I wish the whole world could see \
    The dinosaurs are a part of me]

=== Präprozessor-Direktiven

Ist das erste Token auf einer Zeile \#, wird das nächste Token als Direktive
interpretiert. Beide Token werden entfernt und die entsprechende Direktive
ausgeführt. Die wichtigsten Direktiven sind:
/ include: Fügt einen Header ein
/ define: Definiert ein Makro \
/ if: Bedingte Kompilation
/ else: Alternativer Zweig der bedingten Kompilation
/ endif: Ende der bedingten Kompilation

=== Includes

Präprozessor öffnet die Datei anhand des nächsten Tokens
- ```c #include <file.h>``` sucht nur in den Systemverzeichnissen
- ```c #include "file.h"``` sucht erst im aktuellen Verzeichnis und dann in den
  Systemverzeichnissen
Präprozessor führt Durchläufe 1 bis 3 für file .h durch und setzt Arbeit nach
der Direktive in Orignaldatei fort. Der Präprozessor kann dadurch mehrere
Dateien zu einer _Translation Unit_ zusammenführen

=== Macros

Es gibt objektartige und funktionsartige Makros. Objektartige Makros haben keine
Parameterliste.
```c
#define ANSWER 42
```
Der Präprozessor ersetzt im Programmtext nach der Definition des Makros jedes
Token, das dem Makronamen entspricht, durch die Tokenliste. Nach der Ersetzung
durchsucht der Präprozessor die Ersetzung auf weitere Makronamen und ersetzt
diese. Taucht der eigene Makroname in der Ersetzung auf, wird er nicht ersetzt,
um infinite Rekursion zu verhindern.

== Compiler

Der Compiler übersetzt eine C-Datei in eine Assembler-Datei.

Eine C Translation Unit ist eine Folge von Deklarationen und Definitionen von
- Globalen Variablen
- Funktionen
- Typen

#exbox(
  align(center, ```c
  static int x = 0;     // [00] 8b 04 25 00 00 00 00    mov eax, [x]
  extern void g();
  void f() {
    if (x == 0) {       // [07] 85 c0                   test eax, eax
                        // [09] 75 05                   jne 0x10
      g();              // [0b] e8 00 00 00 00          call g
    }                   // [10] c3                      ret
  }
  ```),
)

=== clang commands

#deftbl(
  ```sh clang prog.c -o prog```,
  [Gesamte Toolchain],
  ```sh clang prog.c```,
  [Ohne Linker-Schritt, erzeugt `prog.o`],
  ```sh clang -S prog.c```,
  [Ohne Linker oder Assembler, erzeugt `prog.s`],
  ```sh clang -masm=intel -S prog.c```,
  [NASM-Kompatibles assembly],
  ```sh clang -E prog.c prog.prep.c```,
  [Nur Präprozessor],
)

=== Deklaration und definition

Deklarationen haben keinen direkten Einfluss auf den erzeugten Byte-Stream
(ähnlich wie Label in Assembler). Innerhalb einer Translation Unit darf jeder
Bezeichner beliebig oft deklariert werden, solange die Deklaration gleich ist.

Eine Entität darf in einer Translation Unit nicht mehrfach definiert werden,
auch nicht wenn die Definition exakt gleich ist.

=== Variablen

#table(
  columns: (1fr, 1fr, 1fr),
  table-header([global], [extern], [static]),
  [
    Für jede globale Variable wird im Programm Speicher fix reserviert. Globale
    Variablen ohne Initialwert werden mit 0 initialisiert.

    Globale Variablen werden standardmässig exportiert:
    ```c
    int c = 5;
    ```
    entspricht in Assembler
    ```asm
    global c
    c: dd 5
    ```
  ],
  [
    Globale Variablen, die aus anderen Objekt-Dateien verwendet werden sollen,
    werden mit extern deklariert:
    ```c
    extern int c;
    ```
    entspricht in Assembler
    ```asm
    extern c
    ```
  ],

  [
    Variablen, die nicht exportiert werden sollen, werden mit static bezeichnet:
    ```c
    static int c = 5;
    ```
    entspricht in Assembler:
    ```asm
    c: dd 5
    ```
  ],
)

#block(breakable: false, table(
  columns: (1fr, 1fr, 1fr, 1fr),
  [Bez. in Obj.-Datei], [Deklaration in Asm], [Bez. in C], [Deklaration in C],
  [lokal], [–], [global, internal Linkage], [static],
  [global], [global], [global, external Linkage], [–],
  [–], [extern], [extern], [extern],
))

==== Quirks

```c
// a.c
extern int x;
// b.c
short x;
// Wird kompiliert und gelinkt, kann aber crashen
// Im besten Fall passiert ein segfault
// Sollte in header Files definiert und überall inkludiert werden

static int x = 4;
extern int x;
// Compiler legt Speicher an für static int x, extern int x macht nichts
```

==== Objekte

/ Objekt: ist ein zusammenhängender Speicherbereich; sein Inhalt kann als Wert
  interpretiert werden.
/ Wert: Genaue Bedeutung des Inhalts eines Objekts, wenn dieses mit einem Typ
  versehen ist.
Der Inhalt eines Objekts kann verschieden interpretiert werden.

=== Typen

C kennt verschiedene Arten von Typen:
- Basistypen
- Abgeleitete Typen
- Enumerationen

Typen beschreiben Objekte bzw. deren Eigenschaften:
- Jeder Typ ```c T``` hat eine feste Objektgrösse ```c sizeof(T)```, die *immer*
  zu Compilezeit ausgewertet wird
  - ```c sizeof(T)``` wird in Vielfachen von ```c char``` angegeben, genaue
    Grösse in ```c CHAR_BIT``` in ```c <limits.h>```. \
    Bsp: Anzahl bits eines Typen ```c T``` ist ```c sizeof(T) * CHAR_BIT```
- Bei Operationen erzwingt C Typgleichheit der Operanden
- Typinformationen existieren nur auf Sprachlevel C (Nach der Übersetzung in
  Assembler gibt es keine Typen mehr, sondern nur noch Speicher)

Der Compiler kann dank Typen statische checks durchführen, automatisch die
richtige Grösse für bestimmte Objekte allozieren und die richtigen Operationen
auswählen, z.B. unsigned oder signed Multiplikation.

Typen hängen in C von der verwendeten Maschine (und dem Compiler) ab,
insbesondere ihre Grösse.
/ Vorteil: C-Programme laufen auf jeder Maschine möglichst effizient
/ Nachteil: Plattform-Unabhängigkeit von C-Programmen erfordert sehr viel
  Knowhow

==== char, signed char, unsigned char

- ```c char``` ist wie ```c signed char``` oder ```c unsigned char```, je nach
  Zielsystem und Implementierung, jedoch trotzdem ein eigener Typ
- mindestens 8 Bit gross (kleinste Einheit von Bits, die einzeln adressierbar
  sind)
8 Bit auf Intel 64, aber z.B. 32 Bit auf Analog Devices SHARC

==== integer

Es gibt die folgenden 5 Signed-Integer-Basistypen:
/ signed char: $>=$ 8 Bit
/ short int: $>=$ 16 Bit
/ int: $>=$ 16 Bit und $>=$ ```c short```, soll der "natürlichen" Grösse der
  Architektur der Ausführungsumgebung entsprechen
/ long int: $>=$ 32 Bit und $>=$ int
/ long long int: $>=$ 64 Bit und $>=$ long

Bei den letzten 4 Typen kann in einer Deklaration ```c signed``` davor
geschrieben werden und ```c int``` kann auch weggelassen werden.

Zu jedem Signed-Integer-Basistypen gibt es das ```c unsigned```-Gegenstück, das
die gleiche Grösse hat.

==== void

```c void``` hat keine Werte und wird verwendet, wenn keine Werte zulässig sind
- wenn eine Funktion keinen Rückgabewert hat
- wenn eine Funktion keine Argumente hat
- untypisierte Pointer (können nicht dereferenziert werden)

==== Abgeleitete Typen

/ Array: Mehrere Elemente vom gleichen Typ nacheinander
/ Struct: Mehrere Elemente beliebiger Typen nacheinander
/ Union: Mehrere Elemente beliebiger Typen im selben Speicherbereich
/ Pointer: Adresse eines Objekts \
  ```c void *``` ist ein void-Pointer (Adresse eines Objekts, dessen Typ nicht
  bekannt ist)
/ Funktion: Adresse einer Funktion

=== Ausdrücke

Jeder Ausdruck hat einen Typen, den der Compiler aus den Operanden ableitet.
Primäre Ausdrücke sind Konstanten und Literale sowie Bezeichner. Alle anderen
Ausdrücke werden durch Operatoren und Casts erzeugt.

==== Integer-Konstanten

/ Dezimalzahl: Folge von Ziffern (`0..9`), die *nicht* mit `0` beginnt
/ Oktalzahl: Folge von Ziffern (`0..7`), die mit `0` beginnt
/ Hexadezimalzahl: Folge von Ziffern (`0..F`), die mit `0x` beginnt

Es kann ein Typen-Suffix angehängt werden: `l, ll, u, ul, ull`. Der inferrierte
Typ ist der kleinste, in den die Konstante passt, aber mindestens ```c int```

==== Typkonversionen

Verwendet man Ausdrücke zweier verschiedener Typen in einem Ausdruck, muss einer
davon an den anderen angepasst werden. Die Regeln für implizite Typkonversionen
in C sind zahlreich. Will man explizit von einem Typen in einen anderen
konvertieren, kann man casten:

```c
int x = 5; long y = 7;
y = ((long) x) + y;
x = x + (int) y;
```

= Arithmetische und logische Operationen

== Logische Operationen

=== NAND

Die Basisoperationen können ausschliesslich aus `|` (NAND) dargestellt werden.
NAND-Bausteine sind technisch leicht als Transistoren zu realisieren.

#let edge = edge.with(bend: 0deg, corner-radius: 0pt)
#let (ndot, gate) = fletcher-circuit-elems()
#table(
  columns: (1fr, 1fr),
  gutter: 0pt,
  inset: 1em,
  table.cell(colspan: 2)[wzb diese und weitere...],
  diagram(
    edge((-1, 0), (1, 0), "O-", label: $x$, label-pos: -1em),
    edge((-1, 1), (1, 1), "O-", label: $y$, label-pos: -1em),
    gate(enclose: ((1, 0), (1, 1)), $\&$, width: 2.5em),
    edge((1, 0.5), (3, 0.5), "O-o", label: $x | y$, label-pos: 3em),
  ),
  diagram(
    edge((-1, 0), (.5, 0), "O-", label: $x$, label-pos: -1em),
    ndot((.5, 0)),
    edge((.5, 0), (2, 0), "-"),
    edge((.5, 0), (2, 1), "-", corner: left),
    gate(enclose: ((2, 0), (2, 1)), $\&$, width: 2.5em),
    edge((2, 0.5), (4, 0.5), "O-o", label: $not x$, label-pos: 3em),
  ),
  diagram(
    edge((-1, 0), (1, 0), "O-", label: $x$, label-pos: -1em),
    edge((-1, 1), (1, 1), "O-", label: $y$, label-pos: -1em),
    gate(enclose: ((1, 0), (1, 1)), $\&$, width: 2.5em),
    edge((1, 0.5), (2, 0.5), "O-"),
    ndot((2, 0.5)),
    edge((2, 0.5), (3, 0), "-", corner: right),
    edge((2, 0.5), (3, 1), "-", corner: left),
    gate(enclose: ((3, 0), (3, 1)), $\&$, width: 2.5em),
    edge((3, 0.5), (5, 0.5), "O-o", label: $x and y$, label-pos: 3em),
  ),
  diagram(
    edge((-1, 0), (.5, 0), "O-", label: $x$, label-pos: -1em),
    ndot((.5, 0)),
    edge((.5, 0), (2, 0), "-"),
    edge((.5, 0), (2, 1), "-", corner: left),
    gate(enclose: ((2, 0), (2, 1)), $\&$, width: 2.5em),
    edge((2, 0.5), (4, 0.5), (4, 1), (5, 1), "O-", corner: right),

    edge((-1, 2), (.5, 2), "O-", label: $y$, label-pos: -1em),
    ndot((.5, 2)),
    edge((.5, 2), (2, 2), "-"),
    edge((.5, 2), (2, 3), "-", corner: left),
    gate(enclose: ((2, 2), (2, 3)), $\&$, width: 2.5em),
    edge((2, 2.5), (4, 2.5), (4, 2), (5, 2), "O-", corner: left),

    gate(enclose: ((5, 1), (5, 2)), $\&$, width: 2.5em),
    edge((5, 1.5), (7, 1.5), "O-o", label: $x or y$, label-pos: 3em),
  ),
)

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

==== Grössenangaben

Bei manchen Instruktionen kann die Grösse nicht abgeleitet werden, z.B.
```asm not [myvar]```.

In diesem Fall muss man einen size specifier hinzufügen, z.B.
```asm not word [myvar]```

=== C

==== Bitwise Operatoren

Die bitweisen Operatoren entsprechen direkt den Assembler-Operationen:

$
  & #```c x =   ~ z```      && =      && x <- overline(z) \
  & #```c x = z & q``` quad && = quad && x <- z and q \
  & #```c x = z | q```      && =      && x <- z or q \
  & #```c x = z ^ q```      && =      && x <- z xor q \
$

==== Logische Operatoren

Die logischen Operatoren bedeuten etwas anderes als auf Assembler-Ebene:

$
  & #```c x =   !  z``` && = && x <- cases(1 "if" z = 0, 0 "otherwise") \
  & #```c x = z && q``` quad && = quad && x <- cases(1 "if" z != 0 and p != 0, 0 "otherwise") \
  & #```c x = z || q``` && = && x <- cases(1 "if" z != 0 or p != 0, 0 "otherwise") \
$
Der Typ dieser Ausdrücke ist immer ```c int```, der Wert immer `0` oder `1`.

== Arithmetische Operationen

=== Assembler

Aufgrund der Definition des Zweierkomplements sind diese Operationen für signed
und unsigned gleich.

$
  & #```asm add z, q``` quad && = quad && z <- z + q \
  & #```asm sub z, q``` && = && z <- z - q \
  & #```asm adc z, q``` && = && z <- z + q + c \
  & #```asm sbb z, q``` && = && z <- z - q - c \
  & #```asm neg z``` && = && z <- 0 - z && quad "Zweierkomplement" \
  & #```asm inc z``` && = && z <- z + 1 \
  & #```asm dec z``` && = && z <- z - 1 \
$

$c$ ist das Carry-Flag, das z.B. bei einer vorhergehenden Addition gesetzt
wurde.

==== Weitere Operationen ohne Unterscheidung

Folgende Operationen sind für Signed und Unsigned gleich:
- Bitweise Operationen ohne Interpretation als Gesamtzahl: ```asm and, or, xor, not```
- Aufgrund der Definition des Zweierkomplements: ```asm add, adc, sub, sbb, inc, dec```
- ```asm shl```, wegen $2 dot N(b) = 2(2^n −b) = 2^(n+1) −2b =>$
  Zweierkomplement von $2b$ als $n + 1$-Bit-Zahl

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

=== Links- und Rechts-Shift

Links-Shift um $m$ Bits: $dot 2^m$ \
Rechts-Shift um $m$ Bits: $div 2^m$ \
Im Zweierkomplement mit $4$ Bit: $1110b div 2 = 0111b = 7 != −1$. Der
Rechts-Shift mit Sign-Extension heisst "Arithmetischer Rechts-Shift".

==== Sign-Extension

Wird eine $n$-Bit-Zahl auf eine $n + m$-Bit-Speicherstelle kopiert, werden die
$m$ oberen Bits auf $0$ gesetzt. Bei einer Zahl im Zweierkomplement ändert sich
dadurch aber die Bedeutung. Z.B. $4$ Bit auf $8$ Bit kopieren:
$ b = −1 = 1111b => 0000 space 1111b = 15d != −1 = 1111 space 1111b $
Statt einer $0$ muss überall eine $1$ kopiert werden. Dieser Vorgang heisst
_sign extension_: das Vorzeichen wird auf alle zusätzlichen Bits ausgedehnt. Die
Sign-Extension wird *nicht* in allen Befehlen automatisch ausgeführt (z.B.
```asm mov```).

==== Assembler

Shifts können ähnlich performant wie die elementaren Operationen implementiert
werden. Rotates füllen statt mit $0$ oder $1$ mit den ursprünglichen Bits auf.

$
  & #```asm shl z, i``` quad && = quad && z <- z dot 2^i \
  & #```asm shr z, i``` && = && z <- z dot 2^(-i) && z "unsigned" \
  & #```asm sar z, i``` && = && z <- z dot 2^(-i) && z "signed" \
  & #```asm rol z, i``` && = && z <- "Left-Rotate" i "Bits" \
  & #```asm ror z, i``` && = && z <- "Right-Rotate" i "Bits" \
$

==== C

$
  & #```c q << p``` quad && = quad && z <- q dot 2^p \
  & #```c q >> p```      && =      && z <- q div 2^p \
$
Beim Rechts-Shift wählt der Compiler die Instruktion abhängig vom Typ aus:
- unsigned: ```asm shr```
- signed: ```asm sar```
Rotates können in C nicht direkt ausgedrückt werden.

=== Multiplikation

==== Unsigned

Unsigned Multiplikation hat nur einen Operanden, der andere ist implizit:
```asm mul z```

Je nach Bit-Grösse von $z$ sind Ergebnis und der andere Operand:
#table(
  columns: (1fr, 1fr, 2fr),
  [Bits], [Ergebnis MSBs], [Ergebnis LSBs und zweiter Operand],
  `64`, `RDX`, `RAX`,
  `32`, `EDX`, `EAX`,
  `16`, `DX`, `AX`,
  `8`, `AH`, `AL`,
)

==== Signed

```asm imul``` ist das signed Äquivalent zu ```asm mul```. Zusätzlich zu den
fixen Registern wie bei ```asm mul``` gibt es drei flexiblere Versionen für jede
Grösse, bei denen der zweite Operand explizit mitgegeben werden kann:
```asm imul r, z```. Diese Versionen verwenden aber nur die LSBs des
Ergebnisses.

=== Division

Umgekehrt gibt es die Division mit fixen Registern: ```asm div``` und
```asm idiv``` Der Dividend $d$ verwendet dieselben Register wie das Produkt bei
```asm mul``` bzw. ```asm imul```, z.B. `RDX:RAX`.
- Division schreibt den Quotienten $q = d/z$ in die LSBs von $d$, z.B. `RAX`
- Division schreibt den Rest $r = d mod z$ in die MSBs von $d$, z.B. `RDX`

Division in Assembler sollte gemieden werden, da sehr langsame Operation. Sie
kann für Zweierpotenzen durch Rechts-Shift und bei anderen Konstanten oft durch
Multiplikation oder Umstellen der Formel ersetzt werden.

=== C

- Multiplikation: ```c a * b```
- Division: ```c a / b```
- Rest: ```c a % b```
- Die richtige Operation (signed oder unsigned) wird aus Typ abgeleitet
- Aber: Typ bleibt gleich, d.h. `int * int -> int`

=== Optimierungen

Der Compiler darf immer andere Instruktionen verwenden, solange diese funktional
äquivalent sind.

==== Multiplikation

Für zwei negative $n$-Bit-Zahlen $N(a)$ und $N(b)$, die das Zweierkomplement von
$a$ und $b$ sind, gilt:
$
  N(a) dot N(b) = & (2^n −a)(2^n −b) \
                = & 2^(2n) −2^n (a + b) + a dot b \
                = & underbrace(2^n (2^n −a −b), "Zahl mit" n "Nullen") +a dot b \
$

Beschränkt man sich auf $n$-Bit, dann ist
$
  N(a) dot N(b) = a dot b
$

#exbox([
  ```c
  unsigned int ux = 4u;
  unsigned int uy = 7u;

  ux = ux * uy;
  ```
  wird zu
  ```asm
  mov edx, [uy]
  mov eax, [ux]
  imul eax, edx   ; und nicht mul!
  mov [ux], eax
  ```
])

==== Division

Der GCC ersetzt automatisch die Division durch Zweierpotenzen durch die richtige
Shiftoperation:

#block(breakable: false, grid(
  columns: (1fr, 1fr),
  ```c
  unsigned ux;
  ux = ux / 8;
  ```,
  ```c
  int sx;
  sx = sx / 4;
  ```,

  [wird zu], [wird zu],
  ```asm
  mov eax, [ux]
  shr eax, 3
  mov [ux], eax
  ```,
  ```asm
  mov eax, [sx]
  sar eax, 2
  mov [sx], eax
  ```,
))

#exbox(title: "Division durch unsigned konstante", [
  ```c
  unsigned ux;
  ux = ux / 3;
  ```
  wird zu
  ```asm
  mov eax, [ux]
  mov edx, 0xaaaaaaab
  mul edx                ; edx:eax = [ux] * aaaa aaab
  mov eax, edx           ; eax = ([ux] * aaaa aaab) / 2^32
  shr eax, 1             ; eax = ([ux] * aaaa aaab) / 2^33
  mov [ux], eax
  ```
])

= Kontrollfluss

== Flags

Flags (Fahnen) sind einzelne Bits, die eine eigenständige Bedeutung haben. Sie
liegen in einem gemeinsamen Register `RFLAGS`, das nicht direkt verwendet werden
kann. Operationen verändern Flags in unterschiedlichem Masse.

/ Carry Flag (CF): Gibt Überlauf bei *unsigned* Arithmetik an und entspricht dem
  Übertrag bei den MSBs
/ Overflow Flag (OF): Gibt Überlauf bei *signed* Arithmetik an und wird gesetzt,
  wenn die Vorzeichen nicht mehr stimmen
/ Zero Flag (ZF): Wird immer gesetzt, wenn das Resultat `0` ist
/ Sign Flag (SF): Entspricht immer dem höchstwertigen Bit des Resultats
/ Parity Flag (PF): Wird immer gesetzt, wenn das niederwertigste Byte des
  Resultats eine gerade Anzahl an gesetzten Bits enthält

Der Prozessor weiss nicht, ob mit signed oder unsigned gearbeitet wird
- Carry Flag und Overflow Flag werden immer beide bestimmt
- Das Programm muss später das richtige Flag verwenden

== Condition Codes (CC)

Einige Zustände von Flags oder deren Kombinationen werden als Condition Codes
bezeichnet.

Bspw. bedeutet die Bedingung "Above" (kurz: `A`), dass `CF = 0 AND ZF = 0`. Zu
jedem Flag gibt es einen CC mit einem Buchstaben:
```
C <=> CF = 1
Z <=> ZF = 1
```
Zu vielen CCs gibt es den negierten CC mit vorangestelltem `N`
```
NC <=> CF = 0
NA <=> CF = 1 OR ZF = 1
```

Condition Codes werden in bestimmten Befehlen dazu verwendet, eine Bedingung
anzugeben. Der Befehl wird nur dann ausgeführt, wenn in diesem Moment die Flags
genau so gesetzt sind, wie der Condition Code angibt.
#exbox(title: "Conditional Move", ```asm
dec rax                   ; sets ZF = 1 if rax == 0
cmovz rax, [q]            ; sets rax = [q] if rax == 0
```)

=== Unsigned

Die Differenz $a − b$ zeigt an, ob $a$ kleiner, grösser oder gleich $b$ ist:

#table(
  columns: (1fr, 2fr, 4fr),
  [Fall], [Flags], [Begründung],
  $a = b$, $"ZF" = 1$, $a - b = 0$,
  $a < b$, $"CF" = 1$, $a − b "ergibt einen (unsigned) Überlauf"$,
  $a >= b$, $"CF" = 0$, $a >= b space <=> space overline(a < b)$,
  $a <= b$, $"ZF" = 1 or "CF" = 1$, $a <= b space <=> space a < b or a = b$,
  $a > b$,
  $"ZF" = 0 and "CF" = 0$,
  $a > b space <=> space overline(space a <= b)$,
)

=== Signed

#table(
  columns: (1fr, 2fr, 4fr),
  [Fall], [Flags], [Begründung],
  $a = b$, $"ZF" = 1$, $a - b = 0$,
  $a < b$,
  $"OF" != "SF"$,
  $
    (a < 0 and b > 0) space <=> space & "OF" = 1 and "SF" = 0 quad && "Overflow" \
                a < b space <=> space & "OF" = 0 and "SF" = 1      && "No overflow" \
  $,

  $a >= b$, $"OF" = "SF"$, $a >= b space <=> space overline(a < b)$,
  $a <= b$, $"ZF" = 1 or "OF" != "SF"$, $a <= b space <=> space a < b or a = b$,
  $a > b$, $"ZF" = 0 and "OF" = "SF"$, $a > b space <=> space overline(a <= b)$,
)

=== Intel CCs

#table(
  columns: (auto, 1fr, .5fr, 2fr, 1fr, .5fr, 2fr),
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

#block(breakable: false, table(
  columns: (1fr, 2fr, 2fr, 1fr, 2fr, 2fr),
  [CC], [Name], [Flags], [CC], [Name], [Flags],
  `A`, [Above], $"CF" = 0 and "ZF" = 0$, `AE`, [Above or Equal], $"CF" = 0$,
  `B`, [Below], $"CF" = 1$, `BE`, [Below or Equal], $"CF" = 1 or "ZF" = 1$,
  `G`,
  [Greater],
  $"ZF" = 0 and "SF" = "OF"$,
  `GE`,
  [Greater or Equal],
  $"SF" = "OF"$,

  `L`,
  [Less],
  $"SF" != "OF"$,
  `LE`,
  [Less or Equal],
  $"ZF" = 1 or "SF" != "OF"$,

  `PE`, [Parity Even], $"PF" = 1$, `PO`, [Parity Odd], $"PF" = 0$,
  `E`, [Equal], $"ZF" = 1$,
))

== jmp

Der Befehl ```asm jmp d``` setzt $"RIP" <- "RIP" + d$ bezogen auf $"RIP"$ nach
dem Befehl selbst. $d$ ist eine 8- oder 32-Bit-Zahl, die auf 64-Bit
sign-extended wird. Das Programm springt um $d$: vorwärts, wenn $d$ positiv,
oder rückwärts wenn $d$ negativ ist.

Verwendet man ein Label, berechnet der Assembler die korrekte relative Adresse.

== Vergleiche

=== cmp

Die Operation ```asm cmp``` entspricht der Operation ```asm sub``` ohne
Veränderung der Operanden.

=== test

Die Operation ```asm test``` entspricht der Operation ```asm and``` ohne
Veränderung des Ziel-Operanden, setzt aber trotzdem die Flags.

== Bedingte Anweisungen

Es gibt auf Intel-Prozessoren 3 Familien von bedingten Operationen
- ```asm cmovcc```: Conditional MOV
- ```asm jcc```: Conditional JMP
- ```asm setcc```: Schreibt 1 in das 8-Bit grosse Ziel, wenn CC erfüllt, sonst 0

=== Bedingte Sprünge

Bedingte Sprünge benötigen einen Condition Code und springen nur dann, wenn der
CC erfüllt ist, ansonsten fährt der Prozessor mit der nächsten Instruktion fort.

==== C

Verzweigungen werden in C mit ```c if``` implementiert. Der Body wird genau dann
ausgeführt, wenn die Bedingung nicht `0` ist.

Falls ein ```c else``` vorhanden ist, kommt am Ende des ersten Bodys ein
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

Springen wir rückwärts, können wir eine Schleife implementieren:

```asm
loop:
  ; body
  dec rcx
  jnz loop
```

==== C

In C ist die do-while-Schleife das Analogon zur Schleife in Assembler:
```c
do {
  /* body */
} while (condition);
```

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

In Assembly sind funktionen nichts anderes als labels mit jumps, genauso wie bei
loops.

=== Parameter

Parameter können auf verschiedene Arten angegeben werden.

#table(
  columns: (auto, 1fr, 13em),
  [Art], [Schwierigkeiten], [Beispiel],
  [Register],
  [
    - Begrenzte Anzahl Register
    - Schwierig, Wenn aus einer Sequenz eine andere Sequenz aufgerufen wird
  ],
  ```asm
    ; ...
    mov rbx, 5
    jmp myfun
  return_to:

  myfun:
    mov rax, rbx
    ; do some stuff
  ```,

  [Globale Variablen],
  [
    - Für jede Sequenz muss Speicher für die Parameter statisch reserviert
      werden
    - Für jede Sequenz gibt es jeden Parameter genau einmal
    - Rekursion würde Parameter überschreiben
    - Paralellisierungsprobleme
  ],
  ```asm
  section .data
    op db 5

  section .text
  global _start

  _start:
    jmp myfun

  myfun:
    mov rax, [op]
    ; do some stuff
  ```,

  [Stack],
  [
    - Falls `call` verwendet wird, wird die Rücksprungadresse auch auf den Stack
      gelegt
  ],
  ```asm
    ; ...
    push 5
    jmp myfun

  myfun:
    pop rax
    ; do some stuff
  ```,
)

Damit der Prozessor weiss, wohin nach Ausführung der Funktion zurückzuspringen
ist, muss die Rücksprungadresse irgendwo hinterlegt werden. Dies kann auch
jeweils mit Register, globalen Variablen oder dem Stack geregelt werden.

=== Stack

Das Konzept "Stack" umfasst einen Stackpointer und Operationen ```asm push```
und ```asm pop```: Der Stackpointer (```asm rsp```) zeigt immer auf das zuletzt
abgelegte Element.

```asm push q``` kopiert das Element aus ```asm q``` oben auf den Stack und
passt Stackpointer an.

#{
  let node = node.with(width: 6em, height: 2em)
  let addr = text.with(fill: colors-l.fg)
  let lnode = node.with(fill: colors-l.comment)
  align(center, diagram(
    spacing: (2em, 0pt),
    node((0, 0), `RAX`, stroke: none),
    node((0, 1), [1234]),
    node((0, 3), [#addr(`2E0`)]),
    edge((0, 3), (.5, 3), (.5, 2), (1, 2), "-|>"),
    node((0, 4), `RSP`, stroke: none),

    node((1, 0), align(left)[#addr(`2D0`)]),
    node((1, 1), align(left)[#addr(`2D8`) 8456]),
    lnode((1, 2), align(left)[#addr(`2E0`)]),
    lnode((1, 3), align(left)[#addr(`2E8`)]),
    lnode((1, 4), align(left)[#addr(`2F0`)]),

    node((2, 2), stroke: none, width: 10em),
    edge((1, 2), (3, 2), "-|>", label: box(width: 10em)[
      ```asm
      push rax
      ```
      $ approx $
      ```asm
      sub rsp, 8
      mov [rsp], rax
      ```
    ]),
    node((2, 2), [], stroke: none),

    node((3, 0), `RAX`, stroke: none),
    node((3, 1), [1234]),
    node((3, 2), [], stroke: none),
    node((3, 3), [#addr(`2D8`)]),
    edge((3, 3), (3.5, 3), (3.5, 1), (4, 1), "-|>"),
    node((3, 4), `RSP`, stroke: none),

    node((4, 0), align(left)[#addr(`2D0`)]),
    lnode((4, 1), align(left)[#addr(`2D8`) 1234]),
    lnode((4, 2), align(left)[#addr(`2E0`)]),
    lnode((4, 3), align(left)[#addr(`2E8`)]),
    lnode((4, 4), align(left)[#addr(`2F0`)]),
  ))
}

```asm pop z``` kopiert das oberste Element vom Stack nach ```asm z``` und passt
den Stackpointer an.

```asm push rax``` entspricht nicht ganz ```asm sub```: die Flags werden nicht
gesetzt.

#{
  let node = node.with(width: 6em, height: 2em)
  let lnode = node.with(fill: colors-l.comment)
  let addr = text.with(fill: colors-l.fg)
  align(center, diagram(
    spacing: (2em, 0pt),
    node((0, 0), `RAX`, stroke: none),
    node((0, 1), [9876]),
    node((0, 3), [#addr(`2D8`)]),
    edge((0, 3), (.5, 3), (.5, 1), (1, 1), "-|>"),
    node((0, 4), `RSP`, stroke: none),

    node((1, 0), align(left)[#addr(`2D0`)]),
    lnode((1, 1), align(left)[#addr(`2D8`) 1234]),
    lnode((1, 2), align(left)[#addr(`2E0`)]),
    lnode((1, 3), align(left)[#addr(`2E8`)]),
    lnode((1, 4), align(left)[#addr(`2F0`)]),

    node((2, 2), stroke: none, width: 10em),
    edge((1, 2), (3, 2), "-|>", label: box(width: 10em)[
      ```asm
      pop rax
      ```
      $ approx $
      ```asm
      mov rax, [rsp]
      add rsp, 8
      ```
    ]),
    node((2, 2), [], stroke: none),

    node((3, 0), `RAX`, stroke: none),
    node((3, 1), [1234]),
    node((3, 2), [], stroke: none),
    node((3, 3), [#addr(`2E0`)]),
    edge((3, 3), (3.5, 3), (3.5, 2), (4, 2), "-|>"),
    node((3, 4), `RSP`, stroke: none),

    node((4, 0), align(left)[#addr(`2D0`)]),
    node((4, 1), align(left)[#addr(`2D8`) 1234]),
    lnode((4, 2), align(left)[#addr(`2E0`)]),
    lnode((4, 3), align(left)[#addr(`2E8`)]),
    lnode((4, 4), align(left)[#addr(`2F0`)]),
  ))
}

Elemente auf dem Stack sind jeweils 8 Byte gross. Das "oberste" Element liegt an
der *niedrigsten* Adresse, d.h. der Stack wächst in Richtung der niedrigen
Adressen. Der Prozessor überprüft keine obere oder untere Grenze.

```asm pop rax``` entspricht nicht ganz ```asm add```: die Flags werden nicht
gesetzt.

==== Nutzen

Der Stack bietet einen Mechanismus, um automatisch Speicher zu allozieren. Auf
dem Stack kann man z.B. Zwischenwerte, Argumente, Rückgabewerte oder die
Rücksprungadresse speichern.

#exbox(grid(
  columns: (1fr, 14em),
  ```asm
    ; n in rax, S(n) in rax
  S:
    test rax, rax       ; n == 0?
    jz final            ; if (n == 0) jump back
    push rax            ; push n
    dec rax             ; rax <- n-1
    push after          ; push retaddr for S(n-1)
    jmp S               ; rax <- S(n-1)

  after:
    pop rcx             ; rcx <- n
    add rax, rcx        ; rax <- S(n-1) + n

  final:
    pop rsi             ; rsi <- retaddr
    jmp rsi             ; jump back
  ```,
  {
    [
      Stack am Beispiel für $n = 2$, `IP` an Label `S` bei $n=0$:
    ]
    let node = node.with(width: 6em, height: 2em)
    diagram(
      spacing: (2em, 0pt),
      node((0, 0), `RSP`),
      edge("-|>"),
      node((1, 0), [after]),
      node((1, 1), [1]),
      node((1, 2), [after]),
      node((1, 3), [2]),
      node((1, 4), [a]),
      node((1, 5), []),
    )
  },
))

=== CALL/RET

Vorteile: Rücksprungadresse ist automatisch bekannt, nämlich ist es die direkt
nach dem Sprung

/ `call a`: #grid(
    columns: (5fr, 1fr, .5fr, 1.5fr),
    [Nachfolgende Adresse $r$ auf den Stack und Sprung an $a$],
    ```asm
    call S
    ```,
    ```asm
    ==
    ```,
    ```asm
    push cont
    mov rip, S
    cont:
    ```,
  )
/ `ret`: Adresse $r$ vom Stack und Sprung an $r$

=== Funktion

Der Bereich vom Einsprungslabel `f` bis zum letzten `RET` heisst "Funktion `f`"
In der Praxis gibt es oft mehr als ein `RET` pro Funktion.
/ Aufruf der Funktion: Verwendung von `CALL`
/ Rücksprung aus der Funktion: Ausführung von `RET`
/ Caller: Aufrufende Funktion
/ Callee: Aufgerufene Funktion

=== Argumente

Argumente werden nacheinander auf den Stack gepusht, Rücksprungadresse kommt
*zuletzt* auf den Stack durch `CALL`. Argumente liegen unter der
Rücksprungadresse und können nicht gepoppt werden. Stattdessen bleiben Argumente
bis zum `RET` auf dem Stack.

=== Frame Pointer

Durch konsekutive `CALL` Operationen springt der Stackpointer ständig hin und
her. Um die Adressen der Argumente nicht relativ zum Stackpointer verwalten zu
müssen gibt es einen stabilen Pointer: den Frame Pointer. Auf Intel 64: `RBP`
(Base Pointer)

Am Beginn der Funktion steht der _Prolog_:
```asm
push rbp          ; push caller's frame pointer
mov rbp, rsp      ; rbp <- rsp
```
Am Ende der Funktion steht der _Epilog_:
```asm
mov rsp, rbp      ; rsp <- rbp, only if rsp changed
pop rbp           ; restore caller's frame pointer
```

#exbox(breakable: true)[```asm
f:
  push [x]
  call g
  ; ...
g:
  push rbp
  mov rbp, rsp
  mov rcx, [rbp + 0x10]   ; access argument on stack
  mov rsp, rbp
  pop rbp
  ret
```]

=== Calling Convention

Vereinbarung zwischen Caller und Callee darüber:
- wo Argumente übergeben werden
- wo Rückgabewerte übergeben werden
- welche Register die Funktion verändern darf
- wer den Stackframe für Argumente wieder abbaut
- wer den Stackframe für lokale Variablen ab- und aufbaut

Sie
- wird durch Betriebssystem (zwischen Programmen) bzw. Compiler (innerhalb eines
  Programms) bestimmt
- ist für verschiedene Betriebssysteme oft verschieden
- ist für verschiedene Compiler oft verschieden
- ist ein Hauptgrund, warum verschiedene Compiler/Betriebssysteme oft nicht
  kompatibel sind

Die Calling Convention bestimmt die Performance des Gesamtsystems als Tradeoff:
- Werden mehr Register verwendet, können weniger Register für Rechnungen
  verwendet werden
- Wird mehr Stack verwendet, werden mehr langsame Speicherzugriffe generiert
Es gibt also kein allgemeines Optimum

=== Zwischenergebnisse

Der Stack kann auch für Zwischenergebnisse verwendet werden. Anstatt jedes
Zwischenergebnis einzeln zu pushen, kann man den benötigten Speicher mit einer
Instruktion (de)allozieren:
```asm
sub rsp, 0x20         ; allocates 0x20 bytes on stack
add rsp, 0x20         ; deallocates 0x20 bytes on stack
```
Die Zwischenergebnisse liegen dann *über* derm Framepointer
```asm
mov rcx, [rbp - 0x8]  ; access memory for results
```

=== C

Aller ausführbarer Code muss in Funktionen stehen. Der Rückgabewert wird *immer
kopiert*: Je nach Grösse und Calling-Convention in Registern oder auf dem Stack.

Eine Funktion ohne Parameterliste kann mit Argumenten aufgerufen werden. Eine
Funktion mit Parameterliste ```c void``` kann nur mit leerer Argumentenliste
aufgerufen werden.

```c
void f ();
void g (void);

f();            // OK
g();            // OK
f(1, 2, 3);     // OK
g(1, 2, 3);     // ERR
```

Parameter werden je nach Calling Convention des Compilers in Registern oder auf
dem Stack übergeben. Argumente werden auch immer kopiert.

==== Lifetimes

Jedes Objekt in C hat eine Lebensdauer (lifetime), während derer Speicherplatz
mit dem richtigen Wert garantiert ist:
/ Globale Variablen: so lange, wie das Programm läuft
/ Argumente: bis zum Ende der Ausführung der Funktion
/ Rückgabewerte: vom Ende der Ausführung der Funktion bis zur Auswertung durch
  den Aufrufer
/ Jede andere Variable: vom Zeitpunkt ihrer Definition bis zum Ende des Blocks,
  in dem sie definiert wurde

==== Variablen

Werden bei jedem Aufruf auf dem Stack oder in Registern neu angelegt. Werden sie
nicht initialisiert, ist ihr Wert, anders als bei globalen Variablen, nicht
definiert.

Globale Variablen haben eine fixe Adresse im Speicher.

#grid(
  columns: (2fr, 1fr),
  [
    Rückgabe lokaler Variablen ist zwar erlaubt aber führt zu nicht definiertem
    Verhalten.
    - Code, der diese Adressen schreibt, korrumpiert den Stack
    - Code, der von diesen Adressen liest, liest ganz andere Daten
  ],
  ```c
  int * f (int **x) {
    int y = 123;
    *x = &y;
    return &y;
  }
  ```,
)

==== Funktionspointer

Jede Funktion hat eine Adresse, die auch in einer Variablen gespeichert werden
kann.
```c
int f (int x, int y);
int g (int x, int y);
int (*p) (int, int) = &f;
p = g;
int i = (*p) (1, 2);        // Ruft Funktion auf, deren Adresse in p ist
int j = p (3, 4);           // Alternativer Aufruf
```

==== printf

Jede Konvertierungs-Spezifikation beginnt mit `%` gefolgt von einem
Format-Zeichen:

#deftbl(
  `%i`,
  [Die nächsten ```c sizeof(int)``` Bytes vom Stack als signed Dezimalzahl],
  `%u`,
  [Die nächsten ```c sizeof(int)``` Bytes vom Stack als unsigned Dezimalzahl],
  `%x, %X`,
  [Die nächsten ```c sizeof(int)``` Bytes vom Stack als Hexadezimalzahl],
  `%li`,
  [Die nächsten ```c sizeof(long)``` Bytes vom Stack als signed Dezimalzahl],
  `%lli`,
  [Die nächsten ```c sizeof(long long)``` Bytes vom Stack als signed
    Dezimalzahl],
  `%p`,
  [Die nächsten ```c sizeof(void *)``` Bytes vom Stack als Pointer
    (hexadezimal)],
  `%s`,
  [Interpretiert die nächsten ```c sizeof(char *)``` Bytes als Pointer auf einen
    null-terminierten String],
)

= Datentypen

== Typen-Alias

Mit dem Schlüsselwort ```c typedef``` kann ein bestehender Typ einen weiteren Namen
(Alias) erhalten.
```c
        int int_var;                // variable definition
typedef int int_t;                  // type definition
        int_t int_t_var = int_var;  // OK, same type
```
Vordefinierte Integer-Typen-Aliase sind:
/ int8_t, int16_t, int32_t, int64_t: ```c int``` mit genau der Anzahl Bits
/ intmax_t: grösster Signed-Integer-Typ
/ intptr_t: Signed-Integer-Typ, in den eine Adresse passt
/ uint8_t, ..., uintmax_t, uintptr_t: Unsigned-Varianten
/ size_t: Ergebnistyp des Operators ```c sizeof```. Unsigned-Integer-Typ,
  Gross genug, um die Grösse beliebiger Objekte zu enthalten

== Adressen

=== Interpretation

In Assembler sind Adressen immer untypisiert, das C-Äquivalent dazu ist ```c void *```
In C bedeutet ```c T *a```:
```c a``` enthält die Adresse des ersten Maschinenbytes eines Speicherbereichs ```c m```
, welches ```c sizeof(T)``` Maschinenbytes (= 8 Bit auf Intel) umfasst.

=== Kopieren

Der folgende Code kopiert 4 Byte:
```c
int32_t x, y;
x = y;
```
Auch dieser Code kopiert 4 Byte:
```c
int32_t *x, *y;
*x = *y;
```
aber wir geben nur die Adresse des ersten Bytes an.
Die Bytes an den nachfolgenden Adressen werden implizit mit kopiert.

=== Differenz

Differenz zweier ```c T*```-Adressen berücksichtigt die Grösse von ```c T```.
Sie ist vom Signed-Integer-Typ ```c ptrdiff_t```
```c
int32_t *y = (int32_t *) 100;
int32_t *x = (int32_t *) 120;
ptrdiff_t z = x - y;
// z == 5
```
#tr[Achtung:] Kann nur von gleichen Typen gebildet werden.

== Arrays

Die Definition eines Arrays ```c T a[n];```
reserviert Speicher für ```c n``` Elemente vom Typ ```c T```
und assoziiert den Identifier (Label) ```c a``` mit der Adresse des ersten Bytes (ähnlich wie
Labels in Assembler).
```c
int32_t a[10];          // 10 int32_t: 40 Bytes
int * b[10];            // 10 pointers to ints (80 Bytes on my machine)
void * c[10];           // 10 untyped addresses (80 Bytes on my machine)
```
Arrays werden über eine Liste von Werten in geschweiften Klammern initialisiert
```c
int a[] = {42, 2, 17};  // size of 4 is inferred
int b[4] = {0x20, 10};  // b[2] and b[3] initialized to 0
```
```c sizeof``` gibt die Anzahl Maschinenbytes zurück
, die Anzahl Elemente erhält man durch Division durch Elementgrösse:
```c
uint32_t a[] = {8, 7, 3, 1, 0};
size_t b = sizeof a;                // b == 20 (chars)
size_t n = sizeof a / sizeof a[0];  // n == 5 (elements)
```

=== Indexierung

```c a[b]``` ist definiert als ```c *(a+b)```.
Der eine Operand muss eine typisierte Adresse sein,
der andere Operand muss ein Integer sein.
```c
int32_t x = 0;
int32_t *y = &x;

// all have the same effect
y[0] = 0x42;            // equivalent to *(y + 0) = 0x42
(&x)[0] = 0x42;         // equivalent to *(&x + 0) = 0x42
0[&x] = 0x42;           // equivalent to *(0 + &x) = 0x42
// Error: no address
100[200] = 0x42;        // equivalent to *(100 + 200) = 0x42
```

=== Decaying

Arrays können nicht als Ganzes (by value) übergeben werden.
Stattdessen werden immer Adressen übergeben, auch wenn der Parameter als
Array-Typ deklariert wird (array-to-pointer decay)
und Arraygrenzen werden ignoriert.
Die folgenden Deklarationen sind vollständig äquivalent:
```c
int f (int *a);
int f (int a[]);
int f (int a[4]);
```

== Strings

Strings sind essenziell nur ```c char```-Arrays, deren letztes Element
```c '\0'``` (ASCII-Code 0) ist. Sie werden jedoch an einem anderen Ort
gespeichert. Sie werden häufig in ```c char *``` oder ```c char const *``` gespeichert.
```c
char s[] = {'H','a','i','\0'};  // same as char s[] = {'H','a','i',0};
                                // or approximately char *s = "Hai";
char *pc = s;
while (*pc != '\0') {           // often simply: while(*pc)
  // do something
  ++pc;
}
```

Da Arrays keine Information über ihre Grösse haben, werden sie meistens mit
einem zusätzlichen Parameter der Grössenangabe an eine Funktion übergeben. Dank
der null-terminierung der Strings, braucht es (theoretisch) keinen zusätzlichen
Grössen-Parameter.

=== String-Funktionen

```c
#include <string.h>

size_t size = strlen("hello"); // 6
```
Es ist potenziell gefährlich, denn String-Funktionen können in "fremde" Speicherbereiche laufen.
z.B. Was passiert, wenn keine ```c '\0'``` kommt (wenn Programm benutzer-definierte Strings zulässt)?
Es gibt beschränkte String-Funktionen, die maximal ```c max``` Zeichen lesen,
z.B:
```c
size_t safe_size = strnlen("hello", 4); // 4
```
Für Vergleiche gibt es auch Hilfsfunktionen:
```c
// a = b => 0, a < b => < 0, a > b => > 0
int strcmp (char const *a, char const *b);
```

== const

```c const``` bedeutet, dass der Wert nicht geändert werden darf (lies als
read-only). Der Wert kann sich aber (durch äussere Einflüsse) ändern:
```c
int f(const char *c) {
  // c contains the address of a "const char"
  ++c;          // OK: c can be changed (changing non-const pointer)
  *c = 'o';     // Error: *c is const char (changing const char)
}
```

```c const``` bezieht sich immer auf den Typ links davon.
Steht ```c const``` ganz links, bezieht es sich auf den Typ rechts davon.

```c
char const * c; // Pointer to const char
char * const d; // const Pointer to char

++c;            // OK: c is pointer
++d;            // Error: d is const pointer
*c = 'a';       // Error: *c is const char
*d = 'a';       // OK: *d is char
```

== Strukturen

Belegen denselben Speicherplatz wie die Summe aller einzelnen beinhalteten Variablen:
```c
typedef struct {
  int x;
  int y;
} Point;
Point t;
```
Der Zugriff erfolgt über die Variable strukturierte globale Variable ```c t```:
```c
t.x = t.y;
```
Ansonsten verhält sich der Member selbst wie eine globale Variable, insbesondere
hat jeder Member eine eigene Adresse:
```c
int *p = &t.y;
```
Für Pointer, die die Adresse eines Structs enthalten, gibt es einen eigenen
Member-Operator ```c ->```:
```c
T *t;
t->x = t->y;
```

=== Layout

Der erste Member eines Structs hat immer dieselbe Adresse wie der Struct.
Alle anderen Member haben grössere Adressen als ihr vorhergehender Member.
Member müssen nicht dicht liegen, der Compiler darf Padding einfügen:
```c
struct {
  char c;           // Offset 0
  int x;            // Offset 4 -> Padding
  char d;           // Offset 8 (not 1!)
} t;                // sizeof t == 12 -> Padding
```

=== Typen

Ein Struct kann einen _Tag_ ```c T``` erhalten.
Der Typ der Variablen heisst dann ```c struct T```, nicht nur ```c T```. Mit
```c typedef``` kann man einen neuen Typen definieren und brauch das ```c struct```
nicht mehr. Weitere Variablen können dann mit diesem Typ deklariert werden.
Der Typ kann auch ohne Variable definiert werden.
#grid(
  columns: (1fr, auto, 1fr),
  align: horizon,
  ```c
  struct T {
    int x;
    int y;
  } t;
  struct T u;
  ```,
  $<=>$,
  ```c
  struct T {
    int x;
    int y;
  };
  struct T t, u;
  ```,
)

=== Zuweisung

Zuweisung in C entspricht immer der Zuweisung des Inhalts einer Variablen.
Zuweisung eines Structs kopiert somit gesamten Inhalt (memberwise copy).
Zuweisung eines Pointers ändert nicht den Inhalt des Structs.

=== Initialisierung

Structs können wie Arrays mit einer Liste von Werten initialisiert werden:
```c
Point p = {2, 3};
```
Member, für die kein Wert in der Liste bleibt, werden mit 0 initialisiert.
Alternativ können Member explizit benannt und in beliebiger Reihenfolge initialisiert
werden:
```c
Point p = {.x = 2, .y = 3};
```

=== Vollständige und unvollständige Typen

Ein Typ heisst _vollständig_ (complete), wenn der Compiler genug Informationen
hat, um die Grösse eines Objekts dieses Typs zu bestimmen, andernfalls
_unvollständig_ (incomplete).
Oft muss man mit unvollständigen Typen arbeiten, weil zwei Typen nicht
gleichzeitig definiert werden können, aber aufeinander referenzieren müssen.
Unvollständige Typen werden durch sogenannte Forward-Deklarationen eingeführt.

```c
struct Folder;              // Forward-Deklaration
struct File {
  struct Folder *parent;    // OK: all pointer types have same size
  char name[256];           // OK: fixed size array
};                          // --> Type complete
struct Folder {
  struct File * file[256];  // OK: fixed size array
};                          // --> Type complete
```

== Unions

Unions werden wie Structs definiert; ihre Member beginnen aber alle an der Adresse
der Union.

```c
typedef union State {
  struct { char name[64]; char **history; } logged_in;
  struct { int session; } anonymous;
} State;

struct User {
  int state;
  State data;
};
```
Die Grösse der Union ist so gross, dass der grösste Member hineinpasst, im Beispiel:
```c sizeof State >= sizeof State.logged_in && sizeof State >= sizeof State.anonymous```

Mit Unions lassen sich Casts vermeiden:
```c
User *u;
if (u->state == 0) { printf("Hello %s\n", u->data->logged_in->name); }
if (u->state == 1) { printf("Session %i\n", u->data->anonymous->session); }
```

== Casting

=== Implizite Konvertierungen

Integers werden immer implizit ineinander umgewandelt. Wenn der Zieltyp:
- den Wert darstellen kann, bleibt der Wert unverändert
- ein unsigned Integer mit $n$ Bits ist, wird so lange $2^n$ abgezogen, bis der Wert darstellbar ist
- ein signed Integer ist, ist das Resultat implementierungs-abhängig
Ein Pointer auf ein Objekt kann implizit in einen ```c void```-Pointer konvertiert werden und
auch wieder zurück:
```c
int x;
int *px = &x;
void *p = px;
px = p;
```
Der Integer-Wert 0 wird in Verwendung mit Pointern als Null-Pointer
interpretiert:
```c
if (px == 0) {}         // OK: tests for null pointer
if (px) {}              // OK: tests for null pointer
x = 0;
if (px == x) {}         // Not OK: tests for integer value 0
```

=== Explizite Konvertierungen

Ein Cast ```c (T) x``` ändert den Typ des Ausdrucks ```c x``` auf ```c T```.
```c
int *p = 3;             // Error: types don't match
int *b = (int *) 3;     // OK: int 3 cast to pointer
```
Man kann nicht beliebig ohne Warnungen casten:
```c
char c = 5;
int * p = &c;           // Warning: incompatible pointer types
p = (int *) &c;         // Warning: incompatible pointer types
void *z = &c;           // OK: can cast any * to void *
p = z;                  // OK: can cast void * to any *
```

= Hauptspeicher und Cache

== Optimierungszyklus

#{
  let node = node.with(width: 22em, stroke: none)
  align(center, diagram(
    node((0, 1), [Programme "passen sich an"]),
    edge("-|>"),
    node((0, 0), [HW-Hersteller analysiert typische Programme]),
    edge("-|>"),
    node((1, 0), [HW-Hersteller entwickelt neues HW-Feature]),
    edge("-|>"),
    node((1, 1), [Compiler berücksichtigen HW-Optimierung]),
    edge((0, 1), "-|>"),
  ))
}

Es gibt kein System, das optimal für alle Anwendungszwecke eingesetzt werden kann.
Jede Optimierung geschieht auf einen oder mehrere Anwendungsfälle hin.

== Modelle

/ Software-Basis-Modell: Die Schnittstelle zwischen Compiler und Prozessor. \
  Compiler generiert Befehlssequenzen, Prozessor führt die Befehlssequenzen aus.
  Beide Seiten optimieren für sich, das Modell bleibt dasselbe.
/ Speicher-Programmiermodell: Frühere Computer hatten einen einfachen Aufbau:
  - Prozessor mit sehr wenig Speicher (Register)
  - Hauptspeicher (RAM) als primärer Speicher
  - Prozessor angebunden an Hauptspeicher über Speicherbus
#{
  let node = node.with(width: 8em)
  align(center, diagram(
    spacing: (2em, 0pt),
    node((0, 0), [Register]),
    edge("-|>", bend: 15deg),
    edge("<|-", bend: -15deg),
    node((1, 0), [Prozessor]),
    edge("-|>", bend: 15deg),
    edge("<|-", bend: -15deg),
    node((2, 0), [Hauptspeicher]),
  ))
}
/ Aufgabe des Compilers: Generiert Code, um Werte zwischen Hauptspeicher und
  Prozessor zu transportieren + Registerverwaltung
/ Aufgabe des Betriebssystems: Weist den Programmen Speicherbereiche zu,
  abstrahiert Speicherzugriff und Zuweisung.
  Verteilt Hauptspeicher unter den gleichzeitig laufenden Programmen,
  Organisiert die Interaktion mit dem sekundären Speicher.
/ Aufgabe des Prozessors und Cache: Optimiert Transport zwischen Hauptspeicher und Registern,
  Spekuliert über zukünftige Zugriffe auf den Hauptspeicher

== Grenzen in der Computertechnik

Moderne Computer benötigen aus physikalischen, logischen und ökonomischen
Gründen eine Speicherhierarchie, in der verschiedene Sorten Speicher eingesetzt
werden.

=== Physikalisch

Lichtgeschwindigkeit: $approx 30 "cm"/"ns"$
- Absolute Schranke für jegliche physikalische Wirkungen
- Eine 3-GHz-CPU könnte also pro Takt Teile in maximal 10 cm Entfernung direkt ansprechen
- Übertragung eines Bits aus 3000 km Entfernung braucht mindestens 10 ms
- In der Praxis propagiert elektrische Energie sogar nur mit 2/3 Lichtgeschwindigkeit

Hitzeentwicklung:
- CMOS-Logik verbraucht Strom, wenn Transistoren schalten (1-mal pro Takt)
- Je schneller Transistoren schalten, desto mehr Strom wird in Hitze umgesetzt

$=>$ grosse Teile der CPU sind meist ausgeschaltet

=== Logisch

Skalierbarkeit von Algorithmen und Datenstrukturen:
- RAM mit mehr Adressen braucht länger zum Adressieren (oder mehr Hardware)
- Grössere assoziative Felder brauchen länger zum Lookup (oder mehr Hardware)

Material: Prozessoren sind aus teurerem Material als RAM

Ausschuss-Raten: Prozessoren sind komplexer und haben höheren Ausschuss in der
Produktion

== Speicher

=== Aufbau des Hauptspeichers

Der Speicher ist eine feste Menge an _Speicherzellen_, die jeweils einen Wert speichern
können.
Zugriff auf den Speicher geschieht über den _Speichercontroller_
Kommunikation zwischen Speichercontroller und Prozessor geschieht über den
_Speicherbus_.
#{
  let node = node.with(width: 10em, height: 4em, inset: 0pt)
  align(center, diagram(
    spacing: (2em, 1.5em),
    node((1, 1.5), [Speicherbus], stroke: none),
    node((1, .75), [Adresse], stroke: none),
    node((1, -.75), [Daten], stroke: none),
    node(enclose: ((1, -1), (1, 1)), width: 8em),
    node((0, 0), [Prozessor]),
    edge(<addr>, "-|>"),
    edge(<data>, "<|-|>"),
    node(
      (1, -.25),
      shape: fletcher.shapes.circle,
      height: 1em,
      width: 2em,
      name: <addr>,
    ),
    edge(<addr>, (2, 0), "-|>"),
    node(
      (1, .25),
      shape: fletcher.shapes.circle,
      height: 1em,
      width: 2em,
      name: <data>,
    ),
    edge(<data>, (2, 0), "<|-|>"),
    node((2, 0), [Speichercontroller]),
    edge("-|>", bend: 15deg),
    edge("<|-", bend: -15deg),
    node((3, 0), [Speicherzellen]),
  ))
}

=== Flüchtiger und nichtflüchtiger Speicher

/ Flüchtiger Speicher: verliert ohne Strom seinen Inhalt
  - Prozessor-Register
  - Prozessor-Cache auf verschiedenen Leveln
  - Hauptspeicher (RAM, primärer Speicher)
/ Nichtflüchtiger Speicher: behält ohne Strom seinen Inhalt
  - Festplatte (HDD, SSD)
  - Externe Datenträger (CD, Flashdrive)
  - Netzwerkspeicher, Cloudspeicher
  - Backupspeicher, Archiv
/ Vorteile höherwertigen Speichers:
  - Niedrigere Distanz zur CPU
  - Höhere Zugriffs- und Transfergeschwindigkeit
  - Geringere Fehleranfälligkeit der Übertragung
  - Geringere Sicherheitsanforderungen
/ Vorteile niederwertigeren Speichers:
  - Niedrigerer Preis per Byte
  - Höhere Kapazität
  - Grössere Transfereinheiten

=== Lokalitätsdiagramme

Ein Lokalitätsdiagramm zeigt Speicher-Zugriffe im zeitlichen Verlauf.
Jeder Zugriff auf eine Speicherstelle $s$ zum Zeitpunkt $t$ wird an der Koordinate
$(t, s)$ ausgezeichnet.

Der Arbeitsbereich $W(t, Delta t)$ eines Programms sind alle Speicherstellen,
die im Zeitraum $Delta t$ vor dem Zeitpunkt $t$ verwendet wurden, also im
Zeit-Intervall $[t - Delta t, t]$. Im Beispiel sind 102#sub[h] und 103#sub[h] in
$W(t, Delta t)$.

#let xs = range(6).map(x => x + 1)
#let ys = (1, 2, 2, 3, 2, 4)

#let ws = xs.slice(1, 4)

#align(center, diagram2d(
  yaxis: (
    lim: (0, 4.5),
    label: "Adresse",
    format-ticks: (ts, ..) => ts.map(t => [10#t#sub[h]]),
  ),
  xaxis: (
    lim: (0, 6.5),
    label: "Zeit",
    format-ticks: (ts, ..) => ts.map(t => [#{ t }ns]),
  ),

  lq.fill-between(
    ws,
    ws.map(_ => 0),
    y2: ws.map(_ => 4),
    fill: colors-l.purple.transparentize(50%),
  ),
  lq.place(ws.first(), -1, $t - Delta t$),
  lq.place(ws.last(), -1, $t$),
  lq.scatter(
    xs,
    ys,
    color: (
      colors.darkblue,
      ..range(3).map(_ => colors.purple),
      ..range(2).map(_ => colors.darkblue),
    ),
    size: xs.map(_ => 1em),
  ),
))

==== Lokalitätsprinzip

Empirische Beobachtung: In realen Programmen ist $W(t, Delta t)$ auch für
grössere $Delta t$ konstant.

Konsequenzen: Rückblick auf $W (t, Delta t)$ ermöglicht Vorhersage über $W (t +
  n, Delta t)$

Voraussetzung für den Nutzen einer Speicherhierarchie:
Wären alle Speicherzugriffe unvorhersehbar, brächte Zwischenspeichern geringen
Vorteil.
$=>$ Man bräuchte nur langsamste Speicherstufe
$=>$ Systeme wären um Grössenordnungen langsamer

Programmierer können $Delta t$ aktiv beeinflussen und möglichst gross halten,
durch z.B.: Arrays systematisch durcharbeiten oder
Modular programmieren (mit grosser Köhäsion).

/ Zeitliche Lokalität: Dieselbe Speicherstelle bleibt längere Zeit im Arbeitsbereich.
  #{
    let ys = range(6).map(_ => 2)
    align(center, diagram2d(
      height: 8em,
      yaxis: (lim: (0, 4.5), label: "Adresse", ticks: none),
      xaxis: (lim: (0, 6.5), label: "Zeit", ticks: none),

      lq.scatter(xs, ys, size: xs.map(_ => 1em)),
    ))
  }
/ Räumliche Lokalität: Arbeitsbereich enthält nahe beieinander liegende
  Speicherstellen.
  #{
    let ys = range(6).map(y => int(y / 2) + 1)
    align(center, diagram2d(
      height: 8em,
      yaxis: (lim: (0, 4.5), label: "Adresse", ticks: none),
      xaxis: (lim: (0, 6.5), label: "Zeit", ticks: none),

      lq.scatter(xs, ys, size: xs.map(_ => 1em)),
    ))
  }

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
      - Zeitliche Lokalität auf der Variablen ```c s```, ```c i``` und ```c n```
      - Räumliche Lokalität auf dem Array ```c a```
    ],
    align(center, [#diagram2d(
        height: 8em,
        width: 16em,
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

        lq.scatter(xs, ys, size: xs.map(_ => 1em)),
      )#v(1em)]),
  ))
}

== Cache

#let addr-bits = (0, 0, 1, 1, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 0, 0)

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

Ein Cache ist ein Zwischenspeicher mit schnelleren Zugriffszeiten und
kleiner als der ursprüngliche Speicher. Der Vorteil des Caches ergibt sich aus
dem Lokalitätsprinzip: Manche Daten werden oft und/oder zusammenhängend benötigt,
der Cache hält diese Daten vor.

/ Adressen/Daten im Hauptspeicher: Hauptspeicher enthält die Adresse
  *implizit* als Ort der Speicherzelle
/ Adressen/Daten im Cache: Cache muss die (Hauptspeicher-)Adresse *explizit*
  mit den Daten speichern. $=>$ Logik eines Caches ist aufwändiger und teurer
  als die des Hauptspeichers

=== Cache zwischen Prozessor und Hauptspeicher

Wichtigster Cache: Ohne wären heutige Computersysteme unbrauchbar.
- Schneller Zwischenspeicher sehr nahe am Prozessor, oft im gleichen Chip
- Sehr geringe Zugriffszeiten
- Hält Daten und Instruktionen vor
Autonomes System: kann meist nicht vom Programmierer direkt gesteuert werden

/ Cache-Grösse: Anzahl Nutz-Bytes (Payload). Platz für Adressen kommt hinzu, wird aber nicht explizit angegeben
/ Cache-Hit: Gesuchte Adresse ist im Cache
/ Cache-Miss: Gesuchte Adresse ist nicht im Cache
$
  T_C & = "Zugriffszeit auf den Cache" \
  T_M & = "Zugriffszeit auf den Hauptspeicher" \
  p_C & = "Wahrscheinlichkeit eines Cache-Hits, wegen Lokalitätseffekt oft" > 0.9 \
  E(T) & = "Durchschnittliche Zugriffszeit" = p_C dot T_C + (1 - p_C) dot T_M \
$

#exbox(
  title: [Bei einem Computer mit Zugriffszeit zum Cache von 1% Rel. zu Hauptspeicher
    und einem Programm mit \~95% Cache-Hits
    ist die mittlere Zugriffszeit gesucht],
  [
    $
       T_C = & 0.01 dot T_M \
       p_C = & 0.95 \
      E(T) = & p_C dot T_C + (1 - p_C) dot T_M \
           = & 0.95 dot 0.01 T_M + 0.05 dot T_M \
           = & 0.0595 T_M
    $
    $=>$ Bei 5% Cache-Misses reduziert der Einsatz des Caches die Zugriffszeit auf 6 %.
  ],
)

=== Cachezeilen

Beim Speichern einzelner Bytes im Cache gibt es hohen Overhead (zu jedem Byte
müsste eine $n$-Bit Adresse gespeichert werden).
Wegen räumlicher Lokalität ist die Wahrscheinlichkeit benachbarter Bytes im
Cache hoch.
Statt einzelner Bytes werden also ganze Cachezeilen, üblicherweise der Grösse $l=64$ Byte
geladen.

Eine $l$ Byte lange Cachezeile $k$ beginnt immer an durch $l$ teilbarer Adresse $c_k$.
Die unteren $log_2 l$ Bits von $c_k$ sind immer $0$.
Eine Zeile $k$ umfasst die $l$ Adressen $c_k + 0$ bis $c_k + l - 1$
Die unteren $log_2 l$ Bits der Adressen in $k$ sind die Zahlen von $0$ bis $l - 1$.
Die oberen $n - log_2 l$ Bits sind gleich (Bei $n$ Bit grossen Adressen).
Jede Cachezeile wird durch die oberen $n - log_2 l$ Bits bestimmt, das Tag $t_k =
c_k 2^(-log_2 l)$.

#block(breakable: false, exbox(title: $l=64, n=16$)[
  $
        log_2(l) = & log_2(64) && = 6 \
    n - log_2(l) = & 16 - 6    && = 10 \
  $
  ```
  v nur die untersten 6 bit verändern sich innerhalb einer cachezeile
                                          vvvvvv
  Addresse 1: 0xC240 = 49728 = 11000010 01000000
                               ^^^^^^^^ ^^vvvvvv
  Addresse 2: 0xC280 = 49792 = 11000010 10000000
                               ^^^^^^^^ ^^
  ^ die oberen 10 bit verändern sich nur von einer cachezeile zur nächsten
  ```
  #grid-mem(
    columns: (4em, ..range(16).map(_ => 1.5em), 1fr),
    [],
    `0`,
    `1`,
    `2`,
    `3`,
    `4`,
    `5`,
    `6`,
    `7`,
    `8`,
    `9`,
    `A`,
    `B`,
    `C`,
    `D`,
    `E`,
    `F`,
    [],
    `0xC240`,
    ..range(16).map(_ => ``),
    grid.cell(
      rowspan: 4,
      $
                    &&        k= & 0 \
              c_k = &&     c_0 = & #`0xC240` \
        t_k = t_0 = && c_0/2^6 = & #`0x309`
      $,
    ),
    `0xC250`,
    ..range(16).map(_ => ``),
    `0xC260`,
    ..range(16).map(_ => ``),
    `0xC270`,
    ..range(16).map(_ => ``),
    `0xC280`,
    ..range(16).map(_ => ``),
    grid.cell(
      rowspan: 4,
      $
                    &&        k= & 1 \
              c_k = &&     c_1 = & #`0xC280` \
        t_k = t_1 = && c_1/2^6 = & #`0x30A`
      $,
    ),
    `0xC290`,
    ..range(16).map(_ => ``),
    `0xC2A0`,
    ..range(16).map(_ => ``),
    `0xC2B0`,
    ..range(16).map(_ => ``),
  )])

=== Fully-Associative Cache

#grid(
  columns: (1fr, auto),
  [
    Bei Cache-Zeilen der Grösse $l$ teilt der Fully-Associative Cache den \
    $2^m = M$ Byte grossen Cache in $P = M/l = 2^(m - log_2 l)$ Einträge auf
    - Eintrag $i$ besteht jeweils aus Tag $t_i$ und Datenbytes ${d_(i,0), d_(i,1),
        ..., d_(i, l - 1)}$ (die im Hauptspeicher an den Adressen $c_i, ..., c_i + l - 1$ abgelegt sind)
    - Die $n$-Bit-Adressen werden zusätzlich zu den Daten gespeichert
    - Tag: $t_i = c_i/l$ (die oberen $n − log_2 l$ Bits)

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

==== Lookups

Im Lookup soll überprüft werden, ob der Cache die gegebene $n$-Bit-Adresse $a^∗$
enthält.

Zu jedem Eintrag gibt es einen Hardware-Baustein $c_i$, der $a^∗= a_i$
überprüft: $a^∗$ wird in Tag $t^∗$ (obere $n − log_2 l$ Bit) und Offset $j^∗$
(untere $log_2 l$ Bit) aufgeteilt. Alle $c_i$ vergleichen *gleichzeitig*, ob $t^∗= t_i$.
Passt ein $c_i$, wird $d_i,j^∗$ zurückgegeben.

#{
  let node = node.with(width: 8em)
  align(center, diagram(
    spacing: (2em, 0pt),
    node((-.5, 2), $t^*$),
    edge((-.5, 2), (.5, 2), (.5, 0), (1, 0), "-|>"),
    edge((-.5, 2), (.5, 2), (.5, 1), (1, 1), "-|>"),
    edge((-.5, 2), (.5, 2), (.5, 3), (1, 3), "-|>"),

    node(width: 4em, (1, 0), $c_0$),
    edge((2, 0), "<|-"),
    node(width: 4em, (1, 1), $c_1$),
    edge((2, 1), "<|-"),
    node(width: 4em, (1, 3), $c_(P-1)$),
    edge((2, 3), "<|-"),

    node((2, 0), $t_0$),
    node((2, 1), $t_1$),
    node((2, 3), $t_(P-1)$),

    node((2, 2), $dots.v$, stroke: none),

    node(width: 4em, (2.8, 0), $d_(0,0)$),
    node(width: 4em, (2.8, 1), $d_(1,0)$),
    node(width: 4em, (2.8, 3), $d_(P-1,0)$),

    node(width: 4em, (3.55, 0), $d_(0,1)$),
    node(width: 4em, (3.55, 1), $d_(1,1)$),
    node(width: 4em, (3.55, 3), $d_(P-1,1)$),

    node(width: 4em, stroke: none, (4.5, 0), $...$),
    node(width: 4em, stroke: none, (4.5, 1), $...$),
    node(width: 4em, stroke: none, (4.5, 3), $...$),

    node(width: 4em, (5.5, 0), $d_(0,l-1)$),
    node(width: 4em, (5.5, 1), $d_(1,l-1)$),
    node(width: 4em, (5.5, 3), $d_(P-1,l-1)$),
  ))
}

#block(breakable: false, exbox(
  title: $l=64, space n = 16, space a = #`0x3A7C` = #`0b0011101001111100`$,
  grid(
    columns: (1fr, auto),
    align: center + horizon,
    grid.cell(colspan: 2, grid-bits(
      fill: (x, y) => if y == 1 {
        if x > 0 and x < 11 { colors-l.darkblue } else if x > 10 {
          colors-l.purple
        }
      },
      [],
      ..range(16).rev().map(i => raw(str(i))),
      `0x3A7C`,
      ..addr-bits.slice(0, 10).map(b => raw(str(b))),
      ..addr-bits.slice(10).map(b => raw(str(b))),
      [],
      grid.cell(colspan: 10, td[Tag `t` (10 b) = `0x0E9`]),
      grid.cell(colspan: 6, tp[Offset `j` (6 b) = `60`]),
    )),

    grid-mem(
      fill: (x, y) => if x == 13 and y == 4 { colors-l.purple },
      [],
      `0`,
      `1`,
      `2`,
      `3`,
      `4`,
      `5`,
      `6`,
      `7`,
      `8`,
      `9`,
      `A`,
      `B`,
      `C`,
      `D`,
      `E`,
      `F`,
      `0x3A40`,
      ..range(16).map(_ => ``),
      `0x3A50`,
      ..range(16).map(_ => ``),
      `0x3A60`,
      ..range(16).map(_ => ``),
      `0x3A70`,
      ..range(16).map(_ => ``),
      `0x3A80`,
      ..range(16).map(_ => ``),
      `0x3A90`,
      ..range(16).map(_ => ``),
      `0x3AA0`,
      ..range(16).map(_ => ``),
      `0x3AB0`,
      ..range(16).map(_ => ``),
    ),

    grid-cache(
      fill: (x, y) => if x == 3 and y > 0 and y != 6 { colors-l.comment },
      [],
      [V],
      [t],
      [Daten (64 B)],
      [],
      [0],
      `1`,
      td[`1A2`],
      ``,
      tr[`!= 0E9`],
      [1],
      `1`,
      td[`07F`],
      ``,
      tr[`!= 0E9`],
      [2],
      `1`,
      td[`3C0`],
      ``,
      tr[`!= 0E9`],
      [3],
      `1`,
      td[`0E8`],
      ``,
      tr[`!= 0E9`],
      [4],
      `1`,
      td[`255`],
      ``,
      tr[`!= 0E9`],
      [5],
      `0`,
      td[`   `],
      ``,
      tr[`!= 0E9`],
      [6],
      `1`,
      td[`101`],
      ``,
      tr[`!= 0E9`],
      [7],
      `1`,
      td[`2F3`],
      ``,
      tr[`!= 0E9`],
    ),
    grid.cell(align: horizon, [
      $=>$ Neue Cache-Zeile bei `5` mit Eintrag]),
    box(grid-cache(
      [],
      [V],
      [t],
      [Daten (64 B)],
      [],
      [5],
      `1`,
      td[`0E9`],
      ``,
    )),
  ),
))

==== Nutzen

Fully-Associative Caches nutzen den Lokalitätseffekt bestmöglich aus.
Alle $c_i$ arbeiten parallel, dadurch sehr hohe Geschwindigkeit. Sie sind aber
aufwendig zu implementieren:
- Lookups benötigen viel Hardware ($c_i$) und sind dann teuer
- Oder Lookups werden iterativ durchgeführt, um $c_i$ einzusparen, und dauern dann länger

=== Direct-Mapped Cache

Der Direct-Mapped Cache enthält $P = 2^p$ Einträge, die mit $p$ Bits durchnummeriert werden.
Eine Cachezeile mit Tag $t$ kann nur in einem einzigen Eintrag $e(t)$, dem "index",
gespeichert werden.
$e(t)$ sind die unteren $p$ Bits von $t$: $e(t) = t mod 2^p$. Der Teil des Tags
ohne das $e(t)$ heisst reduziertes Tag $t' = t/2^p$. $t$ kann aus $t'$ und $e$
bestimmt werden: $t = t' dot 2^p + e$.

==== Lookups

Gegebene Adresse $a^∗$ wird in $t'^∗$, $e^∗$ und $j^∗$ aufgeteilt.
$t'^∗$ kann sich per Definition nur am Eintrag $e^∗$ befinden, somit
benötigt man nur *einen einzigen* Vergleichsbaustein.

Wenn $t'^* = t'_(e^*)$, dann wird $d_(e^*, j^*) = [(t'_(e^*) dot 2^p + e^*) dot 2^(log_2 l) + j^*]$ zurückgegeben.

#{
  let node = node.with(width: 8em)
  align(center, diagram(
    spacing: (2em, 0pt),
    node((-.5, 0), $t'^*$),
    edge("-|>"),
    node(width: 4em, (1, 0), $c$),
    edge((1, 0), (1, 1), (2, 1), "<|-"),

    node((2, 0), $t'_0$),
    node((2, 1), $t'_1$),
    node((2, 3), $t'_(P-1)$),

    node((2, 2), $dots.v$, stroke: none),

    node(width: 4em, (2.8, 0), $d_(0,0)$),
    node(width: 4em, (2.8, 1), $d_(1,0)$),
    node(width: 4em, (2.8, 3), $d_(P-1,0)$),

    node(width: 4em, (3.55, 0), $d_(0,1)$),
    node(width: 4em, (3.55, 1), $d_(1,1)$),
    node(width: 4em, (3.55, 3), $d_(P-1,1)$),

    node(width: 4em, stroke: none, (4.5, 0), $...$),
    node(width: 4em, stroke: none, (4.5, 1), $...$),
    node(width: 4em, stroke: none, (4.5, 3), $...$),

    node(width: 4em, (5.5, 0), $d_(0,l-1)$),
    node(width: 4em, (5.5, 1), $d_(1,l-1)$),
    node(width: 4em, (5.5, 3), $d_(P-1,l-1)$),
  ))
}

#block(breakable: false, exbox(
  title: $l=64, space n = 16, space a = #`0x3A7C` = #`0b0011101001111100`$,
  grid(
    columns: (1fr, auto),
    align: center + horizon,
    grid.cell(colspan: 2, grid-bits(
      fill: (x, y) => if y == 1 {
        if x > 0 and x <= 7 { colors-l.darkblue } else if x > 7 and x <= 10 {
          colors-l.green
        } else if x > 10 {
          colors-l.purple
        }
      },
      [],
      ..range(16).rev().map(i => raw(str(i))),
      `0x3A7C`,
      ..addr-bits.slice(0, 10).map(b => raw(str(b))),
      ..addr-bits.slice(10).map(b => raw(str(b))),
      [],
      grid.cell(colspan: 7, td[Tag `t'` (7 b) = `0x1D`]),
      grid.cell(colspan: 3, tg[`e` (3 b) = `1`]),
      grid.cell(colspan: 6, tp[Offset `j` (6 b) = `60`]),
      [],
      grid.cell(colspan: 10, [Tag `t` (10 b) = `0x0E9`]),
    )),

    grid-mem(
      fill: (x, y) => if x == 13 and y == 4 { colors-l.purple },
      [],
      `0`,
      `1`,
      `2`,
      `3`,
      `4`,
      `5`,
      `6`,
      `7`,
      `8`,
      `9`,
      `A`,
      `B`,
      `C`,
      `D`,
      `E`,
      `F`,
      `0x3A40`,
      ..range(16).map(_ => ``),
      `0x3A50`,
      ..range(16).map(_ => ``),
      `0x3A60`,
      ..range(16).map(_ => ``),
      `0x3A70`,
      ..range(16).map(_ => ``),
      `0x3A80`,
      ..range(16).map(_ => ``),
      `0x3A90`,
      ..range(16).map(_ => ``),
      `0x3AA0`,
      ..range(16).map(_ => ``),
      `0x3AB0`,
      ..range(16).map(_ => ``),
    ),

    grid-cache(
      fill: (x, y) => if x == 3 and y > 0 and y != 6 { colors-l.comment },
      [],
      [V],
      [t],
      [Daten (64 B)],
      [],
      [0],
      `1`,
      td[`41`],
      ``,
      [],
      grid.cell(fill: colors-l.green)[1],
      `1`,
      td[`1D`],
      ``,
      td[`== 1D`],
      [2],
      `1`,
      td[`07`],
      ``,
      [],
      [3],
      `1`,
      td[`77`],
      ``,
      [],
      [4],
      `1`,
      td[`3F`],
      ``,
      [],
      [5],
      `0`,
      td[`   `],
      ``,
      [],
      [6],
      `1`,
      td[`0D`],
      ``,
      [],
      [7],
      `1`,
      td[`1C`],
      ``,
      [],
    ),
    grid.cell(colspan: 2, [
      $=>$ Cache-Zeile `0x3A40-0x3A7F` liegt schon im Cache
    ]),
  ),
))

==== Kollisionen

Im FAC kann eine beliebige Zeile entfernt werden, wenn eine neue gespeichert
werden soll.
Im DMC hingegen wird immer die Zeile ersetzt, die in dem Eintrag $i = e(t)$ steht, in dem die neue
Zeile gespeichert werden muss.
#exbox[
  #show "34": tr
  Die Zeilen mit den Tags `0x1234h` und `0xAB34` werden bei $p = 8$ immer im Eintrag `34`
  gespeichert.
  Ist `0x1234` schon im Cache, dann wird sie von `0xAB34` verdrängt, falls diese gespeichert
  werden soll.
  Im FAC könnten beide gleichzeitig gespeichert werden.
]
Der Direct-Mapped Cache ist ein sehr einfach zu implementierender Cache mit
einem sehr schnellen Lookup.
Da es aber sehr viele Kollisionen gibt, wird für gleiche Performance wie FAC eine
viel grössere Kapazität benötigt.

=== $k$-Way Set-Associative Cache

Ein Set-Associative Cache ist die parallele Verwendung von $k$ Direct-Mapped
Caches mit jeweils $P/k$ vielen Einträgen.
Jede Cachezeile kann in $k$ verschiedenen Cacheeinträgen gespeichert werden.

Die Menge an $k$ Einträgen, in der die Cachezeile gespeichert werden kann, heisst
ihr _Set_.

Jeder DMC in diesem SAC heisst _Way_.
Jeder Way arbeitet autonom, aber die Logik zum Aufteilen der Adresse kann
gemeinsam verwendet werden.

==== Lookups

Die Set-Nummer ist die Nummer des Eintrags $i$ in jedem Way und wird genauso
aus der Adresse bestimmt. Der Lookup funktioniert genau wie im DMC.

#{
  let node = node.with(width: 5em)
  align(center, diagram(
    spacing: (2em, 0pt),
    node((3, -1), "", stroke: none, width: 1pt, height: 2em),
    node((2, -2), $t'$),
    edge((2, -2), (2, -1), (1, -1), (1, 0), "-|>"),
    edge((2, -2), (2, -1), (5, -1), (5, 0), "-|>"),

    node(
      enclose: ((2, 0), (3.65, 3), (2.7, 4)),
      fill: colors-l.darkblue.lighten(50%),
    ),
    node(
      enclose: ((6, 0), (7.65, 3), (6.7, 4)),
      fill: colors-l.darkblue.lighten(50%),
    ),
    node((8.5, 1), [Set 1], stroke: none),
    node(
      enclose: ((2, 1), (8.5, 1)),
      inset: 0pt,
      fill: colors-l.purple.transparentize(50%),
    ),

    node(width: 4em, (1, 0), $c_0$),
    edge((1, 0), (1, 1), <t01>, "<|-"),

    node((2, 0), fill: colors.bg, $t'_(0,0)$),
    node((2, 1), fill: colors.bg, $t'_(0,1)$, name: <t01>),
    node((2, 3), fill: colors.bg, $t'_(0,P/k-1)$),

    node((2, 2), $dots.v$, stroke: none),

    node(width: 4em, fill: colors.bg, (2.7, 0), $d_(0,0)$),
    node(width: 4em, fill: colors.bg, (2.7, 1), $d_(1,0)$),
    node(width: 4em, fill: colors.bg, (2.7, 3), $d_(P/k-1,0)$),

    node(width: 4em, stroke: none, (3.15, 0), $...$),
    node(width: 4em, stroke: none, (3.15, 1), $...$),
    node(width: 4em, stroke: none, (3.15, 3), $...$),

    node(width: 4em, fill: colors.bg, (3.65, 0), $d_(0,l-1)$),
    node(width: 4em, fill: colors.bg, (3.65, 1), $d_(1,l-1)$),
    node(width: 4em, fill: colors.bg, (3.65, 3), $d_(P/k-1,l-1)$),

    node(width: 4em, (2.7, 4), [Way 0], stroke: none),

    node(width: 4em, (5, 0), $c_1$),
    edge((5, 0), (5, 1), <t11>, "<|-"),

    node((6, 0), fill: colors.bg, $t'_(1,0)$),
    node((6, 1), fill: colors.bg, $t'_(1,1)$, name: <t11>),
    node((6, 3), fill: colors.bg, $t'_(1,P/k-1)$),

    node((6, 2), $dots.v$, stroke: none),

    node(width: 4em, fill: colors.bg, (6.7, 0), $d_(0,0)$),
    node(width: 4em, fill: colors.bg, (6.7, 1), $d_(1,0)$),
    node(width: 4em, fill: colors.bg, (6.7, 3), $d_(P/k-1,0)$),

    node(width: 4em, stroke: none, (7.15, 0), $...$),
    node(width: 4em, stroke: none, (7.15, 1), $...$),
    node(width: 4em, stroke: none, (7.15, 3), $...$),

    node(width: 4em, fill: colors.bg, (7.65, 0), $d_(0,l-1)$),
    node(width: 4em, fill: colors.bg, (7.65, 1), $d_(1,l-1)$),
    node(width: 4em, fill: colors.bg, (7.65, 3), $d_(P/k-1,l-1)$),

    node(width: 4em, (6.7, 4), [Way 1], stroke: none),
  ))
}

Der SAC ist ein guter Kompromiss zwischen FAC und DMC:
Weniger komplex als der FAC,
Weniger Kollisionen als ein DMC,
Genauso schnell wie FAC und DMC.

=== Mehrstufiger Cache

Caches werden in der Praxis mehrstufig eingesetzt, z.B. Intel Skylake Mikroarchitektur
Level 1 Befehls-Cache (L1I) und Daten-Cache (L1D), jeweils:
- $32$ KB 8-way-set-assoziativ
- $2^15$ Byte = $2^12$ Byte pro Way = $2^6$ Sets
Level 2 Cache:
- $256$ KB 4-way-set-assoziativ
- $2^18$ Byte = $2^16$ Byte pro Way = $2^10$ Sets
Level 3 Cache
- Bis zu 2 MB pro Core 16-way-set-assoziativ
- $2^21$ Byte = $2^17$ Byte pro Way = $2^11$ Sets
Side Cache (optional):
- 128 MB eDRAM

#{
  let node = node.with(width: 6em)
  align(center, diagram(
    spacing: (0pt, 1em),
    node(enclose: ((0, 0), (2, 0)), [CPU Core], height: 2em),
    edge((0, 0), (0, 1)),
    edge((2, 0), (2, 1)),

    node((0, 1), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((0, 2)),
    node((2, 1), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((2, 2)),

    node((0, 2), [Level 1\ Instruction\ Cache]),
    edge((0, 3)),
    node((2, 2), [Level 1\ Data\ Cache]),
    edge((2, 3)),

    node((0, 3), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((0, 3), (0, 4)),
    node((2, 3), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((2, 3), (2, 4)),

    node(enclose: ((0, 4), (2, 4)), [Level 2 Cache], height: 2em),
    edge((1, 4), (1, 5)),
    node((1, 5), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((1, 5), (1, 6)),

    node(enclose: ((4, 0), (6, 0)), [CPU Core], height: 2em),
    edge((4, 0), (4, 1)),
    edge((6, 0), (6, 1)),

    node((4, 1), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((4, 2)),
    node((6, 1), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((6, 2)),

    node((4, 2), [Level 1\ Instruction\ Cache]),
    edge((4, 3)),
    node((6, 2), [Level 1\ Data\ Cache]),
    edge((6, 3)),

    node((4, 3), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((4, 3), (4, 4)),
    node((6, 3), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((6, 3), (6, 4)),

    node(enclose: ((4, 4), (6, 4)), [Level 2 Cache], height: 2em),
    edge((5, 4), (5, 5)),
    node((5, 5), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((5, 5), (5, 6)),

    node(enclose: ((0, 6), (6, 6)), [Level 3 Cache], inset: 0pt),
    edge((3, 6), (3, 7)),
    node((3, 7), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge((3, 7), (3, 8)),
    node((3, 8), width: 10em, [Memory Controller]),
    edge(),
    edge((3, 8), (3, 9), "-|>", bend: 20deg),
    edge((3, 8), (3, 9), "<|-", bend: -20deg),
    node((4, 8), height: 1em, width: 1em, shape: fletcher.shapes.circle),
    edge(),
    node((5, 8), [Side Cache]),
    node((3, 9), width: 10em, [Main Memory]),
  ))
}

= Dynamischer Speicher

In vielen praktischen Problemen ist nicht bekannt, wie viel Speicher man
braucht. Idealerweise definiert man $t$ nur so gross wie nötig.

Statisch allozierter Speicher ist nicht ausreichend, da man nur auf eine
maximale Grösse beschränkt ist und Speicher verschwendet, falls man ihn nicht
ganz ausnutzt.

```c
# define max_size 1 << 10
typedef struct thumbnail { /* ... */ } thumbnail_t;

thumbnail_t thumbnails [max_size];
create_thumbnails (thumbnails);
display_thumbnails (thumbnails);
```

Dynamische Allokation auf dem Stack hat auch Probleme, nämlich muss sich der
Programmfluss an den Speicherbedarf anpassen und die Funktion ```c f()``` muss
den gesamten Speicherbedarf kennen. Gut für einige Anforderungen, aber
unflexibel und unsicher (Stackgrösse ist beschränkt).
```c
void f() {
  size_t s = count_images();
  thumbnail_t *thumbnails = alloca(s * sizeof(thumbnail_t));
  create_thumbnails(thumbnails);
  display_thumbnails(thumbnails);
}
```

== Heap

Die allgemeine Lösung präsentiert sich als _Heap_.
Der Heap ist ein Speicherbereich für vollständig dynamischen Speicher.
Er wird vom OS verwaltet und kann zu beliebigen
Zeitpunkten reserviert und freigegeben werden.
$=>$ Beliebige Lebensdauer der Speicherblöcke.


Wünschenswerte Eigenschaften des Heaps:
- Beliebige Grösse der Speicherblöcke
- Minimaler Zeit-Overhead für Reservation und Rückgabe
- Minimale Metadaten (Blockgrösse, Startadresse, Status: frei oder benutzt, etc)
- Minimaler Daten-Overhead (Verschnitt)
In der Praxis ist es aber nicht möglich, alle Aspekte zu optimieren

== Speicherfreigabe

Reservierter Speicher muss freigegeben werden, sonst gibt es Speicherlecks.
In Multitasking-Systemen ist das ein wichtiges Problem, damit
andere Programme den Speicher wiederverwenden können,
sonst werden sie "ausgehungert".
Steigende Speicherlecks können das ganze System lahm legen.
Speicherfreigabe kann auf zwei Arten passieren:
/ Explizit: Programmierer definiert, wann Speicher freigegeben wird
/ Implizit: Speicher wird automatisch freigegeben, wenn sicher nicht mehr benötigt

Betriebssysteme stellen nur explizite Speicherverwaltung zur Verfügung.
Implizite Speicherverwaltung muss von Applikation (oder entsprechender
Laufzeitumgebung) eingebracht werden.

=== Implizite Speicherfreigabe

Virtuelle Laufzeitumgebungen (z.B. Java, .NET) schränken Pointer stark ein:

- Pointer zeigt immer auf Objekt oder ist ```java null```
- Keine Konvertierung von Integer auf Pointer
- Statisch bestimmt, ob Inhalt einer Speicherzelle Pointer ist

Alle möglichen Pointer auf Objekt sind während der Laufzeit bekannt, somit kann der
Garbage-Collector das Objekt entfernen, wenn kein Pointer mehr darauf verweist.

#procontra(columns: (1fr, 2fr))[
  - Keine direkten Speicherlecks
][
  - Keine Kontrolle über Zeitpunkt der Speicherfreigabe
  - Zeitverhalten wird indeterministisch
  - Zeit- und Speicheroverhead zur Laufzeit
    - Garbage-Collection kann sehr lange dauern
    - ```java new``` kann sehr lange dauern, wenn GC angestossen wird
]

=== Explizite Speicherfreigabe

Programmierer bestimmt Zeitpunkte von Reservation und Freigabe explizit,
dafür gibt es zwei komplementäre OS-Funktionen:
In C sind es ```c malloc``` und ```c free```.
Oft sind sie nur dünne Wrapper um OS-Funktionen.

#grid(
  columns: (2fr, 3fr),
  align: horizon,
  ```c
  #include <stdlib.h>
  void * malloc(size_t s);
  ```,
  [
    Alloziert einen Speicherblock der Grösse $s$ und
    gibt die kleinste verwendbare Adresse des Blocks zurück.
  ],

  ```c
  void free(void *p);
  ```,
  [
    Gibt den Speicherblock frei, der an Adresse $p$ beginnt.
  ],
)

Beide Funktionen werden in der standardmässig verlinkten, system-spezifischen
Standard-Bibliothek definiert, z.B. glibc.

=== Einfache Implementierung

Speichere die Grösse direkt vor dem Block: ```c size_t *s = p - sizeof(size_t)```
#align(center, diagram(
  spacing: (0pt, 1em),
  node((1.7, 0), ```c s```, stroke: none),
  edge((1.7, 0), (1.7, 1), "-|>"),
  node((2.35, 0), ```c p```, stroke: none),
  edge((2.35, 0), (2.35, 1), "-|>"),
  node((0, 1), [Grösse $a$]),
  node((1, 1), [Nutzbarer Speicher  $a$]),
  node((2, 1), [Grösse $b$]),
  node((3, 1), [Nutzbarer Speicher  $b$]),
  node((4, 1), [Grösse $c$]),
  node((5, 1), [Nutzbarer Speicher  $c$]),
  node(
    enclose: ((2, 1),),
    height: 2em,
    inset: 0pt,
    shape: fletcher.shapes.brace.with(
      label: ```c size_t```,
    ),
  ),
  node(
    enclose: ((3, 1),),
    height: 2em,
    inset: 0pt,
    shape: fletcher.shapes.brace.with(
      label: [Grösse ```c b```],
    ),
  ),
))

```c free(p)```  bestimmt ```c size_t *s = p - sizeof(size_t)```,
Daten und Metadaten werden freigegeben,
```c p``` wird nicht verändert.

#align(center, diagram(
  spacing: (0pt, 1em),
  node((2.7, 0), ```c p```, stroke: none),
  edge((2.7, 0), (2.7, 1), "-|>"),
  node((0, 1), [Grösse $a$]),
  node((1.2, 1), [Nutzbarer Speicher  $a$]),
  node((3, 1), [Freier Speicher], width: 15em),
  node((4, 1), [Grösse $c$]),
  node((5, 1), [Nutzbarer Speicher  $c$]),
))

=== Fehlerquellen

Der Programmierer muss vorsichtig sein, dass bei manueller Speicherallozierung
und -freigabe keine dieser Fehler passieren:
/ Doppelte Freigabe: ```c free(p)``` wird zwei mal auf ```c p``` aufgerufen und
  gibt damit *irgendetwas* frei.
/ Fehlende Freigabe: Speicher wird nicht mehr benötigt, aber nicht freigegeben.
  Das OS kann ohne explizite Freigabe nicht wissen, ob Speicher noch benötigt wird
  oder nicht.
  - Die Liste des freien Speichers wird nicht aktualisiert
  - Der Speicher kann nie wieder für andere Zwecke reserviert werden
  - Über die Zeit geht so mehr und mehr Speicher verloren
  - Irgendwann kann kein Speicher mehr reserviert werden

// #todo[W10 S24,25]

=== Richtige Verwendung

```c malloc``` und ```c free``` gehören immer zusammen.
Abstraktionen sollten so gewählt werden, dass die Dualität erhalten bleibt.

Es muss vereinbart und dokumentiert sein, welcher Programmteil welchen
Speicher "besitzt", der Besitzer ist für die Freigabe zuständig.
Wenn der Besitz von einem Teil zum andern "übertragen" werden soll, muss das
klar dokumentiert sein.

#exbox[
  ```c
  struct T * create_t (/* ... */ ) {
    struct T * t = malloc(sizeof(struct T));
    /* ... initialize ... */
    return t;
  }

  void destroy (struct T * t) {
    /* ... clean up dependents ... */
    free(t);
  }
  ```
]

== Fragmentierung

=== Intern

Falls die Heap-Implementierung grösseren Speicherblock als benötigt reserviert,
wird zusätzlicher Speicherbereich vom reservierenden Programm nicht verwendet,
kann aber auch für kein anderes Programm verwendet werden.

Eigenschaft einiger, aber nicht aller Heaps.

Mögliche Lösung: Programm übernimmt selbst feingranulare Verwaltung, z.B.
Java oder .NET Runtime.

#let hbn = node.with(corner-radius: .5em)
#exbox(
  title: [Heap-Impl kann nur Vielfache von 8 Byte allozieren, Programm
    fordert 12 Byte an],
  align(center, diagram(
    spacing: (0pt, .5em),
    ..range(16).map(i => node(
      (i, 0),
      [#i],
      width: 2em,
      height: 1em,
      stroke: none,
    )),
    ..range(16).map(i => hbn((i, 1), width: 2em, height: 2em, fill: if i > 11 {
      colors.comment
    })),
    node((0, 2), stroke: none, width: 2em, height: 1em),
    node((15, 2), stroke: none, width: 2em, height: 1em),
    node(
      enclose: ((0, 1), (11, 1)),
      inset: 1pt,
      shape: fletcher.shapes.brace.with(label: "angefordert"),
    ),
    node(
      enclose: ((12, 1), (15, 1)),
      inset: 1pt,
      shape: fletcher.shapes.brace.with(label: "verschnitt"),
    ),
    node(
      enclose: ((0, 2), (15, 2)),
      inset: 1pt,
      shape: fletcher.shapes.brace.with(label: "alloziert"),
    ),
  )),
)

=== Extern

Falls das Programm immer wieder Speicher reserviert und ihn unregelmässig wieder
freigibt, entsteht über längere Zeit ein Speicherbild, in dem es nur noch kleine
Löcher gibt.
Speicherreservationen für grössere Bereiche können dann nicht bedient werden, obwohl
die Summe der Löcher gross genug wäre.

#align(center, {
  diagram(
    spacing: (0pt, .5em),
    hbn((1, 0), width: 8em, height: 2em),
    hbn((2, 0), width: 1em, height: 2em, fill: colors.comment),
    hbn((3, 0), width: 6em, height: 2em),
    hbn((4, 0), width: 2em, height: 2em, fill: colors.comment),
    hbn((5, 0), width: 6em, height: 2em),
    hbn((6, 0), width: 1em, height: 2em, fill: colors.comment),
    hbn((7, 0), width: 10em, height: 2em),
    hbn((8, 0), width: 6em, height: 2em, fill: colors.comment),
  )
})

Eigenschaft einiger, aber nicht aller Programme.

Einige Heaps können das Problem teilweise adressieren.
Programmierer können das Problem häufig im Programm umgehen, durch z.B.
- Object Pool (Arenas): Vorallozieren vieler Objekte am Anfang des Programms, Programm
  bedient sich daraus.
- Komposition statt Aggregation: Zusammenfassen vieler kleiner Objekte zu einem
  grossen Objekt

== Varianten von Heap-Implementierungen

Die Basis-Varianten beinhalten Variable Zuordnungsgrösse, Mehrfache fester Blockgrösse,
Grössenklassen und das Buddy-System. Die meisten Heap-Implementierungen
sind eine Kombination der Basis-Varianten, durch z.B:
- Hierarchische Verkettung
- Verschiedene Varianten für unterschiedliche Blockgrössen
- Beides zusammen

Heap-Implementierungen kommerzieller Anbieter sind häufig geheim, da sie
gatekeeping proprietärchuds sind.

Es gibt keine optimale Heap-Implementierung:
- Hängt vom Einsatzgebiet ab
- Heap-Implementierungen ständig angepasst und sind Forschungsthema
- Teilweise kann man Heap auswählen, z.B. auf Systemebene im Linux Kernel oder
  auf Programmebene in einem Winbloat-Programm
- Teilweise kann Programm mehr als einen Heap haben

=== Mehrfache fester Blockgrösse

Implementierung definiert grundlegende Blockgrösse $b >= 1$.
Der Speicher wird nur in Bereichen $n dot b, n in NN without {0}$ reserviert.
Blöcke liegen dicht im Speicher, ohne Zwischenräume.
Anfangsadressen von Blöcken können, wie Elemente in einem Array, schnell
bestimmt werden.

#align(center, diagram(
  spacing: (0pt, .5em),
  ..range(4).map(i => hbn(enclose: ((i * 4, 1), (i * 4 + 3, 1)), inset: 0pt)),
  ..range(16).map(i => hbn((i, 1), width: 2em, height: 2em, fill: if i > 11 {
    colors.comment
  })),
  node((0, 2), stroke: none, width: 2em, height: 1em),
  node((11, 2), stroke: none, width: 2em, height: 1em),
  node(
    enclose: ((0, 1), (3, 1)),
    inset: 1pt,
    shape: fletcher.shapes.brace.with(label: "Block"),
  ),
  node(
    enclose: ((0, 2), (11, 2)),
    inset: 1pt,
    shape: fletcher.shapes.brace.with(label: "Bereich mit 3 Blöcken"),
  ),
))

Grösse des Blocks ist ein Tradeoff, der massgeblich die Performance bestimmt:
/ Kleinere Blöcke: mehr Metadaten, langsamer
/ Grössere Blöcke: höhere interne Fragmentierung

Metadaten können zentral oder dezentral gespeichert werden.

==== Dezentrale Speicherung der Metadaten

Metadaten liegen bei den Speicherblöcken, z.B. vorher oder hinterher oder
beides.
- Schnelle Rekombination von freigegebenen Blöcken zu grösseren Blöcken möglich.
- Kein genereller Schutz gegen Programmierfehler, die die Daten überschreiben,
  z.B. Überläufe bei Arrays
- Überlauferkennung wird mit "magischen Zahlen" umgesetzt

==== Zentrale Speicherung der Metadaten

Metadaten in einer zentralen Struktur jenseits der Speicherblöcke
- Metadaten geschützt vor Überläufen
- Speicherplatz für Metadaten muss extra reserviert werden.
  Entweder gibt es ein maximales Limit oder eine aufwändigere Speicherverwaltung
  für Metadaten, durch z.B. Bitlisten oder verkettete Listen.

===== Bitlisten

In der Bitliste wird ein Bit pro Speicherblock gesetzt:
_0_ heisst Block ist frei, _1_ heisst Block wird verwendet.

Die Anzahl der benötigten Bits ist die Speichergrösse / Blockgrösse:
_Kleinere Blockgrösse_ bedeutet mehr Bits,
_grössere Blockgrösse_ bedeutet höhere interne Fragmentierung.

Um freien Speicherbereich zu finden, muss man eine Sequenz von ausreichend
vielen Nullen finden (= angefragte Speichergrösse / Blockgrösse).
Suche ist linear und kann sehr lange dauern: je weiter hinten der freie Platz liegt,
desto länger dauert die Suche.

===== Verkettete Listen

Ein Listen-Element wird pro Speicherbereich erstellt:
/ Status: Benutzt (_1_) oder frei (_0_)
/ Start: Adresse erster Block
/ Size: Anzahl Blöcke
/ Next: Adresse des nächsten Listenelements

Elemente bilden eine verkettete Liste sortiert nach Adressen:

#{
  let nnnnnnnn = hbn.with(width: 5em, height: 1.25em, inset: 0pt)
  align(center, diagram(
    spacing: 0pt,
    ..range(5).map(i => hbn((i + 1, -1), width: 6em, height: 2em)),
    hbn((0, 0), stroke: none, " "),

    hbn(enclose: ((0, 1), (0, 4))),
    nnnnnnnn((0, 1), [Status=1]),
    nnnnnnnn((0, 2), [Start], name: <s1>),
    edge(<s1>, (1, 2), (1, -1), "--|>"),
    nnnnnnnn((0, 3), [Size=3]),
    nnnnnnnn((0, 4), [Next], name: <n1>),
    edge(<n1>, (1.5, 4), (1.5, 1), <st>, "--|>"),

    hbn(enclose: ((3, 1), (3, 4))),
    nnnnnnnn((3, 1), [Status=1], name: <st>),
    nnnnnnnn((3, 2), [Start], name: <s2>),
    edge(<s2>, (4, 2), (4, -1), "--|>"),
    nnnnnnnn((3, 3), [Size=2]),
    nnnnnnnn((3, 4), [Next], name: <n2>),
    edge(<n2>, (5, 4), "--|>"),
  ))
}
=== Grössenklassen

Bereiche werden nur in bestimmten Grössen zur Verfügung gestellt, z.B.:
- Alle Zahlen von $1$ bis $m$
- Alle Zweierpotenzen von $2^0$ bis $2^n$
- Eine Kombination davon: Jede Grösse von $1$ bis $2^m$ und Zweierpotenzen von
  $2^m$ bis $2^n$
Alle freien Bereiche jeweils einer Grössenklasse werden in jeweils einer Liste
vorgehalten.

/ Quick Fit: Um schneller eine Stelle zu finden, wo Memory alloziert werden
  kann: Sucht erstes Element aus der Liste der kleinsten
  passenden Grösse. Nachteil: Nachbarn sind nicht leicht zu finden und
  die Rekombination freier Bereiche ist aufwendig

=== Buddy-System

Variante des Verfahrens "Grössenklassen" mit Zweierpotenzen von $2^m$ (kleinste
Speicherbereichsgrösse) bis $2^n$ (gesamter Speicher).
Am Anfang gibt es nur einen $2^n$-Bereich (den gesamten Speicher).

#grid(
  columns: 2,
  [
    Bei der Allokation geht man wie folgt vor: Ein freier $2^k$-Bereich wird immer zuerst aus der entsprechenden Liste
    zugewiesen. Ansonsten ist die Allokation von Bereichen rekursiv:
    - Wird ein $2^k$-Bereich benötigt, wird ein freier $2^(k+1)$-Bereich in zwei Buddys halbiert
    - Der eine Buddy wird verwendet, der andere kommt in die $2^k$-Freiliste
    - Gibt es auch keinen freien $2^(k+1)$-Bereich, wird ein $2^(k+2)$-Bereich geteilt, usw.
  ],
  exbox(
    title: [Min. Bereichsgrösse: 4 KB\ Speichergrösse: 32 KB\ Allokation: 7 KB],
    align(center, diagram(
      spacing: (0pt, .5em),
      ..range(4).map(i => node((i, 0), stroke: none, width: 3em)),
      ..range(4).map(i => node((i, 1), stroke: none, width: 3em)),
      ..range(4).map(i => node((i, 2), stroke: none, width: 3em)),
      hbn(
        enclose: ((0, 0), (3, 0)),
        height: 2em,
        [32 KB],
        inset: 0pt,
        fill: colors.comment,
      ),
      hbn(
        enclose: ((0, 1), (1, 1)),
        height: 2em,
        [16 KB],
        inset: 0pt,
        fill: colors.comment,
      ),
      hbn(
        enclose: ((2, 1), (3, 1)),
        height: 2em,
        [16 KB],
        inset: 0pt,
        fill: colors.comment,
      ),
      hbn((0, 2), height: 2em, width: 3em, [8 KB], inset: 0pt),
      hbn(
        (1, 2),
        height: 2em,
        width: 3em,
        [8 KB],
        inset: 0pt,
        fill: colors.comment,
      ),
      hbn(
        enclose: ((2, 2), (3, 2)),
        height: 2em,
        [16 KB],
        inset: 0pt,
        fill: colors.comment,
      ),
    )),
  ),
)

Wird ein $2^k$-Bereich freigegeben, wird überprüft, ob sein Buddy in der $2^k$-Freiliste
ist
- Nein: Füge den Bereich in die $2^k$-Freiliste ein
- Ja: Entferne Buddy aus Freiliste und verfahre weiter mit Freigabe des
  kombinierten $2^(k+1)$-Bereichs
Die Rekombination eines $2^k$-Bereichs erfolgt ausschliesslich mit seinem Buddy,
nicht mit dem anderen Nachbarn oder einem Bereich anderer Grösse.

#grid(
  columns: 2,
  [
    Teilt man einen $2^k$ grossen Bereich an Adresse $a$ in zwei Buddys, dann gilt:
    Die Startadresse des ersten Buddys ist $a$, die des anderen Buddys ist $a + 2^(k−1)$.
    Die Adresse $a$ ist $2^k$-aligned (durch $2^k$ teilbar).
    Die untersten $k$ Bit von $a$ sind alle $0$.

    Der Eltern-Bereich ist $2^(k+1)$-aligned an $a$: In den Adressen beider $2^k$-Buddys sind
    die untersten $k$ Bits alle $0$. Bit $k$ ist $0$ in $a$ und $1$ in $a + 2^k$.
    Zwei Bereiche sind genau dann Buddys, wenn sie die gleiche Grösse $2^k$ haben und
    sich ihre Startadressen genau im Bit $k$ unterscheiden.
  ],
  diagram(
    spacing: (0pt, .5em),
    ..range(3)
      .map(j => range(4).map(i => node(
        (i, j),
        stroke: none,
        width: 3em,
        height: 2em,
      )))
      .join(),
    ..range(4).map(i => node((i, 3), stroke: none, width: 3em, height: 1em)),

    hbn(enclose: ((0, 0), (3, 0)), height: 2em, [32 KB], inset: 0pt),
    hbn(enclose: ((0, 1), (1, 1)), height: 2em, [16 KB], inset: 0pt),
    hbn(enclose: ((2, 1), (3, 1)), height: 2em, [16 KB], inset: 0pt),
    hbn((0, 2), height: 2em, width: 3em, [8 KB], inset: 0pt),
    hbn((1, 2), height: 2em, width: 3em, [8 KB], inset: 0pt),
    hbn((2, 2), height: 2em, width: 3em, [8 KB], inset: 0pt),
    hbn((3, 2), height: 2em, width: 3em, [8 KB], inset: 0pt),
    node(
      enclose: ((1, 2), (2, 2)),
      inset: 1pt,
      shape: fletcher.shapes.brace.with(label: "Keine Buddys"),
    ),
    node(
      enclose: ((0, 3), (1, 3)),
      inset: 1pt,
      shape: fletcher.shapes.brace.with(label: "Buddys"),
    ),
    node(
      enclose: ((2, 3), (3, 3)),
      inset: 1pt,
      shape: fletcher.shapes.brace.with(label: "Buddys"),
    ),
  ),
)

=== Objekt-Pools

Häufig in Kernels für Kernelobjekte fixer Grösse zu finden.
Ein Speicherbereich fester Grösse (_Page_) wird in kleinere Bereiche mit gleicher
Grösse unterteilt (_Objekte_). Dies hat interne Fragmentierung zufolge, wenn
Pagegrösse kein ganzzahliges Vielfaches der Objektgrösse ist.

Bei der Rückgabe gibt es keine Rekombination, da die Grösse der Objekte fest
ist. Wenn mehr Objekte benötigt werden, wird neue Page angelegt und in Objekte
aufgeteilt. Freie Objekte werden in einer Freiliste vorgehalten, häufig auch initialisiert.

=== Speicherverwaltung in Linux

#todo[
  Buddy-System für grosse Blöcke
  - Kleinste Blockgrösse = Pagegrösse (4 KB)
  - Weitere Allokatoren für die Feinallokation
  - Subsysteme holen sich im Normalfall Vielfache der Pagegrösse
  malloc für Benutzer-Applikationen
  - Teil der Standard C library (glibc), nicht des OS
  - Variable Zuordnungsgrösse mit First Fit und dezentralen Metadaten
  - Vor und nach dem Bereich, um schnelles Rekombinieren zu ermöglichen

  ...
  - Objekt-Pools für häufig reservierte und freigegebene Kernel-Objekte
  - Objekte werden initialisiert vorgehalten
  - Ein Pool («Cache») pro Objekttyp mit 3 Listen: volle, teilweise volle, leere Slabs
  - Slab = Speicherblock vom Buddy-System für Objekte gleichen Typs
  - 3 verschiedene Implementierungen unterschiedlicher Komplexität
    - SLAB: Ursprünglich der einzige
    - SLOB: Für eingebettete Systeme
    - SLUB: Heutiger Standard
]

=== Speicherverwaltung in Winbloat

#todo[
  Backend mit Grössenklassen und Blockgrösse 8 Byte
  - Freie Bereiche werden im Array FreeList[128] vorgehalten
    - FreeList[n]: Pointer auf Linked List für alle Bereiche mit n Blöcken
    - FreeList[0]: Pointer auf Linked List für alle Bereiche mit mehr als 128 Blöcken
  - Zusätzlich gibt es ein Bitmap über die FreeList zum schnellen Auffinden von Listen, die freie Bereiche haben
  - Ausserdem gibt es einen Cache über die Einträge in FreeList[0]
    - Array mit 896 Elementen für jede mögliche Bereichsgrösse von 1 KB bis 8 KB
    - Element i verweist auf erstes Element in FreeList [0] mit dieser Grösse 8 · i + 1024
  - Und schliesslich noch ein Bitmap über den Cache zum schnellen Auffinden von freien Bereichen
  Frontends
  - Programme können zwei Frontends optional auf dem Backend verwenden, die den eigentlichen Heap implementieren
    - Look-Aside Lists
    - Low-Fragmentation Heap
    - Implementierung dieser ist nicht veröffentlicht und ändert sich von Version zu Version
  - Ein Programm kann mehr als einen Heap haben: Verschiedene Heaps für verschiedene Anforderungen
  - Zusätzliche Heaps werden mit HeapCreate erzeugt, Windows wählt den Heap-Typ selbständig aus
  - Allokation und Freigabe erfolgen mit HeapAlloc und HeapFree
]

= Virtueller Speicher (Hardware)

== Prozesse

Programme werden als Prozesse ausgeführt. Jeder Prozess benötigt Hauptspeicher, den das
OS zuweist. Das OS schützt auch den Hauptspeicher der Prozesse gegeneinander,
es gibt jedoch keinen Schutz innerhalb eines Prozesses.

=== Zugriff auf fremden Speicher

Zugriff eines Prozesses auf fremden Speicher könnte fatale Auswirkungen auf das OS
und/oder andere Prozesse haben.
//
// Lösungsversuch: Zugriff auf den Speicher geschieht nur über OS, der
// Prozess ist entkoppelt vom Speicher und kann somit nichts zerstören.
//
// #todo[W11 S12 diagram]

Der Prozessor muss also beschränkt werden, wenn der Prozess läuft,
der volle Befehlsumfang sollte aber fürs OS vorhanden sein.
$=>$ Verschiedene Prozessor-Modi (_Privilege levels_) für Prozesse und OS.

=== Privilege Levels

Intel 64 hat verschiedene Privilege-Levels (PL0 bis PL3).
Auf PL0 sind alle Befehle verfügbar (OS), Programme laufen auf PL3.

// Wenn ein Programm Unterfunktionen mit `CALL` aufruft, ändert sich das PL nicht
// #todo[Wie kann ein Programm das Betriebssystem in PL0 erreichen?]

Intel 64 verwendet das nur in PL0 beschreibbare Register `IA32_LSTAR`, um die
Adresse des Systemaufruf-Handlers zu speichern. Das Betriebssystem trägt diese
Adresse beim Start ein. Führt ein Programm in PL3 die `syscall` aus, lädt die
CPU die Adresse aus `IA32_LSTAR` in den Instruktionszeiger und wechselt in PL0.
Der Kernel-Handler übernimmt anschließend die weitere Verarbeitung und kann
dabei einen Context-Switch veranlassen.

== Virtuelle Adressen

Das OS gibt dem Prozess nicht die reale Adresse, sondern eine andere, virtuelle Adresse.
Der Prozess verwendet nur virtuelle Adressen und kennt keine realen.
OS konfiguriert MMU per Prozess, welcher virtuelle in reale Adressen übersetzt und
Beschränkungen überprüft.

Benennung:
- Physische = reale Adresse
- Logische = virtuelle = lineare Adresse

#{
  let cnode = node.with(shape: fletcher.shapes.circle, width: 1em, height: 1em)
  let node = node.with(height: 3em, width: 10em)
  let aaaaa = box.with(stroke: 1pt, radius: 1em, inset: .25em)
  align(center, diagram(
    spacing: 2em,
    node(
      (1, 1.5),
      width: 6em,
      stroke: none,
      box(width: 10em, tp[Virtual Address]),
      height: 1em,
    ),
    node((1, 2.75), width: 6em, stroke: none, tp[Data], height: 1em),
    node((0, 2), [Process 1]),
    edge((0, 1.8), (1, 1.8), "-|>"),
    edge((0, 2.2), (1, 2.2), "<|-|>"),
    cnode((1, 1.8), fill: colors-l.darkblue),
    edge((1, 1.8), (2, 1.8), "-|>"),
    cnode((1, 2.2)),
    edge((2, 2.2), "<|-|>"),
    node((2, 0), [OS]),
    edge(<mos>, "-|>", bend: 10deg),
    edge(<mos>, "<|-", bend: -10deg),
    edge("-|>", bend: 20deg),
    edge("<|-", bend: -20deg),
    node(
      (2, 1),
      [
        Mapping Table\
        #aaaaa(fill: colors-l.darkblue, [VA])#aaaaa[RA]\
        #v(-1.5em) ...
      ],
      height: 4em,
      corner-radius: 1em,
    ),
    edge("-|>"),
    node((2, 2), [MMU]),
    edge(<mp1>, "-|>", bend: 10deg),
    edge(<mp1>, "<|-", bend: -10deg),
    node(enclose: (<mp1>, (3, -1)), corner-radius: 1em),
    node((3, -1), [Main memory], stroke: none, height: 1em),
    node((3, 1), text(2em, $dots.v$), stroke: none, height: 1em),
    node((3, 0), [Area for OS], name: <mos>, corner-radius: 1em),

    node((3, 2), [Area for Process 1], name: <mp1>, corner-radius: 1em),
  ))
}

Der Prozess kann die reale Adresse nicht "raten": Adressübersetzung ist eine Einbahnstrasse.
Das OS stellt das Übersetzungs-Mapping bereit und MMU führt Übersetzung durch.
Weder OS noch MMU teilen Prozessen die reale Adresse mit, die somit
keinen Zugriff aufs Mapping haben.

=== Gültiger Zugriff

+ Prozess will auf gültige Adresse zugreifen
+ MMU findet Mapping in Mappingtabelle
+ MMU legt reale Adresse auf Speicherbus
+ Prozessor liest/schreibt Daten von/auf Speicherbus

#{
  let cnode = node.with(shape: fletcher.shapes.circle, width: 1em, height: 1em)
  let node = node.with(height: 2em, width: 8em)
  let aaaaa = box.with(stroke: 1pt, radius: 1em, inset: .25em)
  align(center, diagram(
    node(
      (1, 2),
      [
        Mapping Table\
        #aaaaa(fill: colors-l.darkblue, [VA#sub[1]])#aaaaa[RA#sub[1]]\
        #v(-1em) #aaaaa(fill: colors-l.darkblue, [VA#sub[2]])#aaaaa[RA#sub[2]]\
        #v(-1.5em) ...
        #v(-1em) #aaaaa(fill: colors-l.darkblue, [VA#sub[n]])#aaaaa[RA#sub[n]]\
      ],
      corner-radius: 1em,
      height: 7em,
    ),
    edge((1, 3.5), "-|>", label: [2]),

    node(enclose: ((-1, 3.5), (-1, 4.5)), [Processor]),
    edge((-1, 3.5), (0, 3.5), "-|>", label: [1]),
    edge((0, 3.5), (1, 3.5), "-|>"),
    cnode((0, 3.5), fill: colors-l.darkblue),
    edge((-1, 4.5), <cb>, label: [4]),
    edge(<cb>, (3, 4.5)),
    node((1, 3.5), [MMU]),
    edge(<ca>, "-|>", label: [3]),
    edge(<ca>, (3, 3.5), "-|>"),
    cnode((2, 3.5), name: <ca>),
    node((0, 3), tp[Virtual Address], stroke: none),
    node((2, 3), tp[Real Address], stroke: none),
    node((2, 5), [Memory Bus], stroke: none),
    node((2, 4), tp[Data], stroke: none),
    cnode((2, 4.5), name: <cb>),
    node(enclose: ((2, 3.5), (2, 5)), corner-radius: 1em),
    node(enclose: ((3, 3.5), (3, 4.5)), [Memory\ Controller]),
  ))
}

=== Ungültiger Zugriff

+ Prozess will auf ungültige Adresse zugreifen
+ MMU stellt fehlendes Mapping fest
+ MMU signalisiert Fault-Interrupt
+ CPU ruft OS-Interrupt-Handler auf
+ OS übernimmt
- Vorbereitung:
  + OS stellt Mappingtabelle pro Prozess bereit
  + OS hat sich auf Fault-Interrupt registriert
  + MMU kann Fault-Interrupt triggern

#{
  let cnode = node.with(shape: fletcher.shapes.circle, width: 1em, height: 1em)
  let node = node.with(height: 2em, width: 8em)
  align(center, diagram(
    spacing: 2em,
    node((2, 0), [OS]),
    edge("-|>", label: [1]),
    node((0, 0), [Mapping Table 6)a)], corner-radius: 1em, height: 3em),
    edge("-|>", label: [2]),
    node((0, 1), [MMU]),
    edge((0, 2), "-|>", label: [3]),
    node((-.6, 2), tp[Interrupt Flag], stroke: none),
    cnode((0, 2)),
    edge("-|>"),
    node((0, 3), [Processor]),
    node(enclose: ((1, 2), (1, 3.5)), corner-radius: 1em, inset: 0pt),
    node(
      (1, 3),
      [Fault Interrupt 6)c)],
      corner-radius: 1em,
      name: <fi>,
      width: 10em,
    ),
    node((1, 2), [Interrupt Vector Table], stroke: none, width: 12em),
    node((1, 2.5), $dots.v$, stroke: none),
    node((1, 3.5), $dots.v$, stroke: none),
    node((2, 3), [OS Fault\ Handler 6)b)], height: 3em),
    edge(<fi>, (0, 3), "-|>"),
    edge(<fi>, (2, 3), "--|>", label: [4]),
  ))
}

=== Flexible Adressräume

Prozesse sollen beliebig im realen Speicher verschoben und ausgelagert werden können.
Z.B. wenn es im Main Memory an Speicher fehlt kann das OS die Pages, die lange
nicht verwendet worden sind, in den sekundären Speicher verschieben.

OS kann dann jederzeit Prozesse einfach verschieben und virtuelle Adressräume
rekonfigurieren, z.B. in einem Interrupt. Der Prozess bemerkt davon nichts.

Ablauf bei fehlenden Inhalten:
+ Prozess greift auf fehlenden Speicher zu: Fault-Interrupt
+ OS Interrupt Handler unterbricht Prozess und triggert den OS Memory Manager
+ OS Memory Manager passt Speicher an
  + Lagert nicht benötigte Inhalte auf sekundären Speicher aus
  + Lädt fehlende Inhalte vom sekundären Speicher in Hauptspeicher
  + Passt Mapping Table an
+ OS setzt Prozess fort

#{
  let cnode = node.with(shape: fletcher.shapes.circle, width: 1em, height: 1em)
  let node = node.with(height: 2em, width: 11em)
  align(center, diagram(
    spacing: 3em,
    node((0, 1), [Main Memory], corner-radius: 1em),
    node((2, 1), [Secondary Memory], corner-radius: 1em),
    node((1, 0), [Mapping Table], corner-radius: 1em),
    node((0, 2.5), [Fault Interrupt], corner-radius: 1em),
    edge("--|>", label: [1]),
    node((1, 2.5), [OS Fault Handler]),
    edge("-|>", label: [2]),
    cnode((1, 1.6)),
    edge("-|>"),
    node((1, 1), [OS Memory Manager]),
    edge((1, 0), "-|>", label: [3)c)]),
    edge((0, 1), "-|>", bend: 5deg, label: [3)b)]),
    edge((0, 1), "<|-", bend: -5deg),
    edge((2, 1), "-|>", bend: 5deg, label: [3)a)]),
    edge((2, 1), "<|-", bend: -5deg, label: [3)b)]),
  ))
}

=== Effekte virtuellen Speichers

/ Mehr Speicher pro Prozess: Prozess kann mehr Speicher verwenden als Hauptspeicher oder reale Adressbits ermöglichen
/ Monoprogrammierung: Absolute Adressen, Prozess kann gesamten Adressraum nutzen und muss nicht auf andere Prozesse Rücksicht nehmen

== Arten des virtuellen Speichers

/ Segmentbasiert: (Veraltet) Segmente sind unterschiedlich gross
/ Seitenbasiert: Seiten sind immer gleich gross
/ Kombiniert: (Veraltet) Segment- und seitenbasiert

#grid(
  columns: 2,
  [
    === Seitenbasierter virtueller Speicher

    Eine Verwaltungseinheit nennt man _Seite_ bzw. _Page_.
    Sie ist typischerweise 4 KB gross (entspr. 12 Bit Offsets).

    Der Hauptspeicher besteht aus _Page Frames_.
    Die Page Frame bietet Speicherplatz, darin passt genau eine Page.
    Start-Adressen sind Vielfache der Pagegrösse.
    _Page Frame Number_ = Startadresse des
    Page Frames ohne Offset-Bits.

    Beispiel im 32-Bit System:
    - Hauptspeicher-Adresse = AB789000h
    - Page Frame Number = AB789h
  ],
  grid(
    columns: (auto, 5em, auto),
    stroke: (x, y) => if x == 1 and y < 7 and y > 0 { colors.fg },
    gutter: 0pt,
    inset: .5em,
    [Address], [], [Frame\ Number],
    `AB788000`, [], `AB788`,
    `AB789000`, [], `AB789`,
    `AB78A000`, [], `AB78A`,
    `AB78B000`, [], `AB78B`,
    `AB78C000`, [], `AB78C`,
    [], [], [$cases(reverse: #true)$ 4 KB],
    [], $ dots.v $,
  ),
)

#todo[mafs]

Der _Virtuelle Adressraum_ besteht aus Pages: Eine Page repräsentiert die Daten.
Sie ist kein Speicher, sondern benötigt einen Page Frame.

Pro Prozess gibt es einen virtueller Adressraum und eine Page-Table (Mapping).

#{
  let node = node.with(width: 6em)
  let mnode = node.with(corner-radius: 1em)
  let xnode = node.with(stroke: none)
  align(center, diagram(
    mnode((0, 0), [Page A.1], fill: colors-l.darkblue),
    xnode((0, 1), $dots.v$),
    mnode((0, 2), [Page A.m], fill: colors-l.darkblue),
    node(enclose: ((1, 0), (1, 2)), [Process A]),
    mnode((0, 3), [Page Table\ Process A]),
    edge((0, 0), (1, 0), "-|>", bend: 10deg),
    edge((0, 0), (1, 0), "<|-", bend: -10deg),
    edge((0, 2), (1, 2), "-|>", bend: 10deg),
    edge((0, 2), (1, 2), "<|-", bend: -10deg),
    edge((0, 3), (-1, 3), (-1, 2), (0, 2), "--|>"),
    edge((0, 3), (-1, 3), (-1, 0), (0, 0), "--|>"),

    mnode((3, 0), [Page B.1], fill: colors-l.darkblue),
    xnode((3, 1), $dots.v$),
    mnode((3, 2), [Page B.n], fill: colors-l.darkblue),
    node(enclose: ((4, 0), (4, 2)), [Process B]),
    mnode((3, 3), [Page Table\ Process B]),
    edge((3, 0), (4, 0), "-|>", bend: 10deg),
    edge((3, 0), (4, 0), "<|-", bend: -10deg),
    edge((3, 2), (4, 2), "-|>", bend: 10deg),
    edge((3, 2), (4, 2), "<|-", bend: -10deg),
    edge((3, 3), (2, 3), (2, 2), (3, 2), "--|>"),
    edge((3, 3), (2, 3), (2, 0), (3, 0), "--|>"),

    node(enclose: ((0, 4), (3, 4)), [OS]),
    edge((0, 4), (0, 3), "-|>", bend: 10deg),
    edge((0, 4), (0, 3), "<|-", bend: -10deg),
    edge((3, 4), (3, 3), "-|>", bend: 10deg),
    edge((3, 4), (3, 3), "<|-", bend: -10deg),
  ))
}

Pages brauchen einen Speicherort, entweder im Hauptspeicher
oder im sekundären Speicher.

Es ist die Aufgabe des OS, Pages zu platzieren. OS entscheidet, welche Pages
wann wo liegen müssen. MMU kennt nur den Hauptspeicher und kann nur das Fehlen einer Page
bemerken (Page ist nicht im Hauptspeicher $=>$ Page ist entweder im Sekundärspeicher oder
Page existiert nicht).

== Memory Management Unit (MMU)

Virtuellen Speicher kann es nur geben, falls ein MMU vorhanden ist, denn
nur das MMU kann Speicherzugriffe überwachen und das Erzeugen
der realen Adressen übernehmen. CPU legt dann die Adressen nicht mehr direkt
auf den Speicherbus, sondern übergibt sie ans MMU.

Virtuelle Adressen sind prozess-spezifisch. OS muss bei Prozesswechsel
den Pointer auf die entsprechende Page-Table des neuen Prozesses
setzen (Basis-Register bei relativen Adressen, z.B. `CR3` in x86).

MMU übersetzt jede virtuelle Adresse basierend auf diesem Basis-Register.
Sie enthält einen eigenen Cache, den _Translation Lookaside Buffer_,
für häufig benutzte Adressen.

#{
  let node = node.with(width: 8em)
  let mnode = node.with(corner-radius: 1em)
  let xnode = node.with(stroke: none)
  let cnode = node.with(shape: fletcher.shapes.circle, width: 1em, height: 1em)
  align(center, diagram(
    node(enclose: ((1.5, -2), (4.5, -2)), [OS]),
    edge((2, -2), <ptr>, "-|>"),
    edge((2.5, -2), (2.5, -1), "-|>", bend: 10deg),
    edge((2.5, -2), (2.5, -1), "<|-", bend: -10deg),
    edge((3.5, -2), (3.5, -1), "-|>", bend: 10deg),
    edge((3.5, -2), (3.5, -1), "<|-", bend: -10deg),
    mnode((2.5, -1), [Page Table\ Process A]),
    mnode((3.5, -1), [Page Table\ Process B]),
    edge(<tu>, "-|>"),
    edge(<ptr>, (3.5, -1), "--|>"),
    xnode((4.5, -1), $...$),

    node(enclose: ((2, .25), <ptr>, <tu>, <tlb>)),
    xnode((4, 1), [MMU]),
    mnode((2, 1), [Page Table\ Register], name: <ptr>),
    edge("-|>"),
    node((2, 2), [Translation Unit], name: <tu>),
    edge(<tu>, <tlb>, "-|>", bend: 10deg),
    edge(<tu>, <tlb>, "<|-", bend: -10deg),
    mnode((4, 2), [Translation\ Lookaside\ Buffer], name: <tlb>),

    cnode((1, 2), fill: colors-l.darkblue),
    edge(<tu>, "-|>"),
    xnode((.1, 2), tp[Virtual Address]),
    cnode((2, 3)),
    edge(<tu>, "<|-"),
    xnode((2.5, 3), tp[Real Address]),
  ))
}

Virtuelle Adresse wird aufgeteilt in einen _Offset_ (Adresse innerhalb der Page, 12 LSBs) und die
_Page Number_ (Restliche Bits).
Nur die Page Number wird auf die Frame Number übersetzt, der Offset bleibt immer
gleich.

#exbox(grid(
  columns: (1fr, auto),
  [
    + Prozess greift auf virtuelle Adresse 87654321#sub[h] zu
    + MMU ermittelt Page Number 87654#sub[h]
    + MMU schaut in Page Table nach
    + Page Frame Number dort ist ABCD0#sub[h]
    + MMU bestimmt reale Adresse ABCD0321#sub[h]
  ],
  {
    let node = node.with(width: 8em)
    let mnode = node.with(corner-radius: 1em)
    let xnode = node.with(stroke: none)
    align(center, diagram(
      spacing: (0pt, 1em),
      xnode((-1, 0), tp[Virtual Address]),
      xnode((-1, 2), tp[Page Number]),
      xnode((1, 2), tp[Offset], width: 4em),
      xnode((-1, 4), tp[Frame Number]),
      xnode((-1, 6), tp[Real Address]),
      mnode((0, 0), [87654321], fill: colors-l.darkblue),
      edge((-.2, 0), (-.2, 2), "-|>"),
      edge((.4, 0), (.4, 2), "-|>"),
      mnode((-.2, 2), [87654], width: 5em),
      edge((-.2, 4), "-|>"),
      mnode((.4, 2), [321], width: 3em),
      edge((.4, 6), "-|>"),
      mnode((-.2, 4), [ABCD0], width: 5em),
      edge((-.2, 6), "-|>"),
      mnode((0, 6), [ABCD0321]),
      mnode((-1, 3), [Page Table]),
      edge((-.2, 3), "-|>"),
    ))
  },
))

=== Translation Lookaside Buffer

Lokalitätsprinzip: Ein paar wenige Pages werden sehr oft benutzt,
die meisten Pages werden selten gebraucht.

Der TLB ist ein Cache für häufig benötigte Mappings. Er speichert nur Mappings,
keine Daten. Er kann hierarchisch sein (L1/L2) und
kann getrennt sein für Befehle/Daten.

Beispiel: Intel i7 Skylake (vereinfacht)
- Instruction TLB: 128 Einträge, 8-way set associative
- Data TLB: 64 Einträge, 4-way set associative
- Second Level TLB: 1536 Einträge, 12-way set associative

== Page-Table

Jede virtuelle Adresse wird via Page-Table in reale Adressen übersetzt.
Die Page-Table wird vom OS konfiguriert.

Die MMU muss wissen in welchem Page Frame die Page liegt und ob die Adresse der Page gültig ist.

Das OS muss wissen, ob die Page im Hauptspeicher oder im
sekundären Speicher liegt, ob sie überhaupt verwendet wird und ob
die Page seit dem letztem Einlagern verwendet wurde.

Es gibt verschieden Implementierungsmethoden:
- Single-Level
- Multi-Level
- Inverted
- Hashtable

=== Single-Level

Es gibt einen Array mit einem Eintrag pro Page mit der Page Frame Number und
den Page-Status-Bits. Der Lookup ist sehr schnell (Index = Page Number).

#{
  let node = node.with(width: 11em)
  let mnode = node.with(corner-radius: 1em)
  let xnode = node.with(stroke: none)
  exbox(title: "Address-Lookup")[
    - Prozess greift auf virtuelle Adresse 87654321#sub[h] zu
    - MMU ermittelt Page Number 87654#sub[h]
    - MMU schaut im Array an Index 87654#sub[h] nach (= 100000#sub[h] + 87654#sub[h] = 187654#sub[h])
    - Page Frame Number dort ist ABCD0#sub[h]
    - MMU bestimmt reale Adresse ABCD0321#sub[h]
    #align(center, diagram(
      spacing: 0pt,
      mnode(enclose: ((1.5, -1), (1.5, 4), (1, 3), (2, 3))),

      xnode((-1, 3), width: 4em, tp[Index]),
      xnode((1.5, -1), [Page Table]),

      xnode((1.5, 0), $dots.v$),
      mnode((1, 1), [#tp[Page 0:] EF452]),
      mnode((2, 1), [Status Bits for 87653]),
      mnode((1, 2), [#tp[Page 1:] ABCD0], fill: colors-l.purple),
      mnode((2, 2), [Status Bits for 87654]),
      mnode((1, 3), [#tp[Page 2:] ABDDD]),
      mnode((2, 3), [Status Bits for 87655]),
      xnode((1.5, 4), $dots.v$),

      xnode((0, 0), width: 5em, $dots.v$),
      xnode((0, 1), width: 5em, [87653]),
      xnode((0, 2), width: 5em, [87654]),
      xnode((0, 3), width: 5em, [87655]),
      xnode((0, 4), width: 5em, $dots.v$),

      xnode((4, 1), width: 4em, []),
      xnode((6, 1), width: 6em, tp[Page Nr]),
      edge((5, 1), (5, -2), (-1, -2), (-1, 2), (0, 2), "--|>"),
      edge((3, 2), (5, 2), "-|>"),
      mnode((5, 1), width: 4em, [87654]),
      edge("-|>"),
      mnode((5, 3), width: 4em, [ABCD0], fill: colors-l.purple),
      xnode((6, 3), width: 6em, tp[Frame Nr]),
    ))
  ]
}

Die Grösse der Page-Table hängt von Grösse des virtuellen Adressraums ab (MMU/OS
kann diese Grösse beschränken). Für jede mögliche Page gibt es einen Eintrag.

Der Speicherbedarf kann dadurch sehr schnell sehr gross werden: Für jeden
Prozess wird eine volle Page-Table benötigt (auch für Pages, die gar nicht
verwendet werden).

#exbox(title: "Speicherbedarf", [
  - 32-Bit System
  - Seitengrösse 4 KB (= $2^12$ B)
  - Hauptspeicher sei 4 GB (= $2^32$ B)
    - Enthält $2^20$ = 1M Page Frames
    - Page Frame Number braucht 20 Bit
  - Virtueller Speicher eines Prozesses sei 4 GB
    - Entspricht $2^20$ = 1M Pages
    - Plus zahlreiche Statusbits ⇒32 Bit pro Eintrag
  - Page Table enthält 1M Einträge zu je 32 Bit = 4 MB für einen Prozess
    - Entspricht Level 3 Cache
    - Auch für Prozesse benötigt, die nur wenig Speicher brauchen
])

=== Two-Level

Page Number wird aufgeteilt in Directory Index und Page Table Index.

Es gibt viele Page Tables: Alle Pages mit gleichem Directory Index sind in derselben Page Table.

Die Page Directory zeigt auf Page Tables.
Der Lookup ist zweistufig:
+ Page Table in Directory bestimmen via Directory Index
+ Weiter wie bei Single-Level Page-Table, aber mit Page Table Index statt
  Page Number.

#exbox[
  - Prozess greift auf virtuelle Adresse 87654321#sub[h] zu
  - MMU ermittelt Directory = 21D#sub[h]
  - MMU schaut in Top-Level-Page-Table an Index 21D#sub[h] nach
  - Dort Pointer auf reale Adresse der Second-Level-Page-Table (SLPT) (= 2000#sub[h])
  - MMU ermittelt relative Page Number = 254#sub[h]
  - MMU schaut in der SLPT an Index 254#sub[h]
  - Page Frame Number dort ist ABCD0#sub[h]
  - MMU bestimmt reale Adresse ABCD0321#sub[h]

  #{
    let node = node.with(width: 12.1em)
    let mnode = node.with(corner-radius: 1em)
    let xnode = node.with(stroke: none)
    align(center, diagram(
      spacing: 0pt,
      xnode((-.75, 3), width: 4em, tp[Index]),
      xnode((-.75, 11), width: 4em, tp[Index]),

      mnode(enclose: ((1.5, -1), (1.5, 4), (1, 3), (2, 3))),

      xnode((1.5, -1), [Page Directory]),

      xnode((1.5, 0), $dots.v$),
      mnode((1, 1), [#tp[FrameNr Table0:] 34]),
      mnode((2, 1), [StatusBits Table 21C]),
      mnode((1, 2), [#tp[FrameNr Table1:] 2], fill: colors-l.purple, name: <t>),
      mnode((2, 2), [StatusBits Table 21D]),
      mnode((1, 3), [#tp[FrameNr Table2:] 47D]),
      mnode((2, 3), [StatusBits Table 21E]),
      xnode((1.5, 4), $dots.v$),

      xnode((0, 0), width: 4em, $dots.v$),
      xnode((0, 1), width: 4em, [21C]),
      xnode((0, 2), width: 4em, [21D]),
      xnode((0, 3), width: 4em, [21E]),
      xnode((0, 4), width: 4em, $dots.v$),

      xnode((1, 5), width: 4em, height: 3em, []),
      mnode(enclose: ((1.5, 7), (1.5, 12), (1, 10), (2, 10)), name: <pt>),

      xnode((1.5, 7), [Page Table 21D]),

      xnode((1.5, 8), $dots.v$),
      mnode((1, 9), [#tp[FrameNr Page0:] EF452]),
      mnode((2, 9), [StatusBits Page 21D.253]),
      mnode((1, 10), [#tp[FrameNr Page1:] ABCD0], fill: colors-l.purple),
      mnode((2, 10), [StatusBits Page 21D.254]),
      mnode((1, 11), [#tp[FrameNr Page2:] ABDDD]),
      mnode((2, 11), [StatusBits Page 21D.255]),
      xnode((1.5, 12), $dots.v$),

      xnode((0, 8), width: 4em, $dots.v$),
      xnode((0, 9), width: 4em, [253]),
      xnode((0, 10), width: 4em, [254]),
      xnode((0, 11), width: 4em, [255]),
      xnode((0, 12), width: 4em, $dots.v$),

      xnode((5, -2), width: 8em, tp[Page Number]),
      mnode((5, -1), width: 8em, [87654]),
      edge((4.6, -1), (4.6, 1), "-|>"),
      edge((5.4, -1), (5.4, 1), "-|>"),
      mnode((4.6, 1), width: 4em, [21D]),
      xnode((4.6, 2.5), height: 1em, width: 6em, tp[Directory Index]),
      mnode((5.4, 1), width: 4em, [254]),
      xnode((5.4, 2.5), height: 1em, width: 6em, tp[Table\ Index]),

      edge((4.6, 1), (4, 1), (4, -2), (-1, -2), (-1, 2), (0, 2), "--|>"),
      edge(
        (5.4, 1),
        (6, 1),
        (6, 5),
        (4, 5),
        (-1, 5),
        (-1, 10),
        (0, 10),
        "--|>",
      ),

      edge(<t>, <pt>, "--|>"),

      edge(<pt>, (5, 9.5), (5, 11), "-|>"),
      mnode((5, 11), width: 8em, [ABCD0], fill: colors-l.purple),
      xnode((5, 12), width: 8em, tp[Frame Number]),
    ))
  }
]

Status-Bit "Used" gibt an, ob virtuelle Seite überhaupt benutzt wird.

Vorteil: Nur benötigte Page-Tables existieren
- Wenn Page $P$ nicht verwendet, wird Used-Bit in Index $P$ von Page-Table $T =
  0$ gesetzt
- Wenn alle Used-Bits an allen Indizes von $T$ auf $0$ gesetzt sind, dann muss
  $T$ nicht alloziert werden und es wird Used-Bit $= 0$ an Index $T$ im Directory gesetzt

// #todo[W11 S41 diagram]

#exbox(title: "Speicherbedarf", [
  - Directory Index = 10 Bit
  - Page Table Index = 10 Bit
  - Offset = 12 Bit
  - Entry in Directory oder Table jeweils 32-Bit
  - 1024 Page Tables mit je 1024 Pages
  - Directory-Grösse = 4 KB
  - Table-Grösse = 4 KB
  - Page-Grösse = 4 KB
  - Mechanismus zum Allozieren und Nachladen gleich für Tables und Pages
])

=== Multi-Level

Die Intel Pentium-Pro-Implementierung besteht aus 3 Levels:
- Page Directory Pointer Table
- Page Directory
- Page Table
Die Einträge sind 64-Bit gross, um mehr als 4GB Hauptspeicher adressieren zu
können. Page Directory und Page Table bleiben 4KB gross $=>$ nur $2^9 = 512$
Einträge. Page Directory Pointer Table hat nur 4 Einträge zu je 8 Byte = 32 Byte.
Virtueller Adressraum pro Prozess bleibt $2^2 dot 2^9 dot 2^9 dot 2^12 = 2^32 =$ 4GB

AMDs x86_64 Implementierung hat zusätzlich ein viertes Level: "page map level
4". Der Virtuelle Adressraum steigt damit auf $2^9 dot 2^9 dot 2^9 dot 2^9 dot
2^12 = 2^48 =$ 256TB

=== Inverted

In 64-Bit-Systemen wird der virtuelle Speicher sehr gross -- es gibt deutlich mehr Pages als Page Frames.
Idee: Pro Page Frame ein Eintrag
- Index in Tabelle = Page Frame Number
- Eintrag = Page Number + Status + Prozess
Es gibt nur eine Tabelle für alle Prozesse, der Nachteil dabei ist, dass die Suche sehr lange dauert.
Schlimmstenfalls muss jeder Eintrag überprüft werden. Für reine HW-Implementierung ist
die Tabelle zu gross und so nicht praktikabel.

// #todo[W11 S45 diagram]

=== Hashed

Idee: Hashtable mit Page Number als Key
- Hash wird aus Page Number berechnet
- Hash = Index in Tabelle
- Bei gleichen Hashes: Linked List am Index

Nachteil: Suche kann lange dauern, bei Hash-Kollisionen muss Linked List
iteriert werden.

Aber sie findet Verwendung in TLBs, da Performance praktikabel genug ist und
Hash-Kollisionen im Mittel nicht so gravierend sind (wenn eine Seite oft benutzt
wird, ist sie ohnehin im TLB).

// #todo[W11 S46 diagram]

= Virtueller Speicher (Software)

== Intel x86

Intel x86 = 32-Bit-Vorläufer der Intel 64 Architektur.
Jeder Page-Table-Eintrag hat 32 Bit.

Unterstes Bit = P-Bit ("Present"), entspricht dem Used-Bit von vorhin.
Das P-Bit definiert das Layout der Page:
#{
  let node = node.with(width: 11em)
  let mnode = node.with(corner-radius: 1em)
  let xnode = node.with(stroke: none)
  table(
    columns: (1fr, 1fr),
    [P = 1], [P = 0],
    [Page ist im Hauptspeicher], [Page ist nicht im Hauptspeicher],
    [MMU kann direkt übersetzen, Layout der Page ist MMU-spezifisch],
    [MMU wirft Interrupt und schaut andere Bits nicht an],

    align(center, {
      diagram(
        spacing: (0pt, .5em),
        hbn((0, 0), width: 8em, height: 2em, [Frame Number]),
        hbn((1, 0), width: 2em, height: 2em, [...]),
        hbn((3, 0), width: 1em, height: 2em),
        hbn((4, 0), width: 1em, height: 2em, [D]),
        hbn((5, 0), width: 1em, height: 2em, [A]),
        hbn((6, 0), width: 1em, height: 2em),
        hbn((7, 0), width: 1em, height: 2em),
        hbn((8, 0), width: 1em, height: 2em),
        hbn((9, 0), width: 1em, height: 2em),
        hbn((10, 0), width: 1em, height: 2em, [1], fill: colors-l.darkblue),
      )
    }),
    align(center, {
      diagram(
        spacing: (0pt, .5em),
        hbn((1, 0), width: 16em, height: 2em, [Page Location Information]),
        hbn((2, 0), width: 1em, height: 2em, [0], fill: colors-l.darkblue),
      )
    }),

    [
      - MMU setzt A-Bit ("Accessed") bei jedem Zugriff auf Page
      - MMU setzt D-Bit ("Dirty") bei jedem Schreibzugriff auf Page
      - Nur das OS kann beide Bits löschen
    ],
    [
      - OS kann frei bestimmen, was es speichert
      - Page Location Information: Informationen, um Page im sekundären Speicher zu finden
      - Wenn diese Informationen ungültig, dann Schutzverletzung ("Segmentation Fault")
    ],
  )
}

#{
  let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
    height: 4em,
    width: 10em,
  )
  let decide = decide.with(height: 3em, width: 8em)
  align(center, diagram(
    spacing: (6em, 3em),
    node((-.75, 0), rotate(-90deg, reflow: true)[*Prozess*], stroke: none),
    node((-.75, 1), rotate(-90deg, reflow: true)[*MMU*], stroke: none),
    node((-.75, 2.5), rotate(-90deg, reflow: true)[*OS*], stroke: none),
    node(enclose: ((-.75, 0), (2, 0))),
    node(enclose: ((-.75, 1), (2, 1))),
    node(enclose: ((-.75, 2.5), (0, 3), (2, 2))),

    start((0, 0), [Zugriff auf virtuelle\ Adresse], name: <z>),
    next(<z>, <b>),
    desc((0, 1), [Bestimme Page\ Table Eintrag E], name: <b>),
    next(),
    decide((1, 1), [P-Bit in E auf 1?], name: <p>),
    yes(),
    no(<p>, <e>),
    desc(
      (2, 1),
      [Übersetze virt. in \ reale Adresse,
        lege \ sie auf Speicherbus],
      name: <u>,
    ),
    next(<u>, <f>),
    end((2, 0), [Führe Zugriff durch], name: <f>),
    decide((1, 2), [E gültig?], name: <e>),
    no(),
    yes((0, 2)),
    end((2, 2), [Fehler: Page nicht\ alloziert]),
    desc((0, 2), [Entferne eine alte\ Page aus\ Hauptspeicher]),
    next(),
    desc((0, 3), [Lade fehlende Page\ in Hauptspeicher]),
    next((0, 3), (-.6, 3), (-.6, 0), (0, 0)),
  ))
}

== Paging

Ablauf im Interrupt:
- OS prüft, ob Lokalisierungsinformationen gültig sind (wenn nicht: Schutzverletzung)
- Wenn Hauptspeicher voll: OS entscheidet, welche andere Page entfernt wird
- OS initiiert Page-Transfer von sekundärem Speicher
- In der Zwischenzeit können andere Prozesse laufen
Sobald die Page geladen wurde:
- OS setzt Prozess mit der Instruktion fort, wegen der die MMU den Interrupt warf
- Prozess wiederholt Zugriff
- MMU kann Zugriff nun bedienen, da Present-Bit gesetzt

== Dreschen (Thrashing)

Problem: Häufiges Pagen.
Wenn der Hauptspeicher viel zu klein ist oder es zu viele Prozesse gibt,
ist das System immer mehr und mehr mit dem Pagen beschäftigt.

// #todo[W12 S14 diagrams]

Das Dreschen kann vermindert werden durch:
- mehr Hauptspeicher
- Laststeuerung, z.B. Beschränkung der Anzahl der Prozesse
- Paging-Strategien

Es gibt verschiedene Paging-Teilstrategien:
/ Ladestrategien (fetching policies): Welche Pages aufs Mal laden und wann?
/ Entladestrategien (cleaning policies): Wann modifizierte Pages zurückschreiben?
/ Verdrängungsstrategien (page replacement policies): Welche Page entfernen, wenn kein Platz mehr im Hauptspeicher?

== Ladestrategien

Entscheiden, welche Page wann geladen wird und beeinflussen somit die Häufigkeit von Page-Faults.

Dabei gibt es auch verschiedene Strategien:
- Demand Paging
- Prepaging
- Demand Paging with Prepaging
- Zunehmend auch Heuristiken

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

// #todo[W12 S21 diagram]

== Entladestrategien

Entscheidet, wann modifizierte Pages zurückgeschreiben werden.
Pages, die in Hauptspeicher und sekundärem Speicher gleich sind, müssen nicht mehr
geschrieben werden. Beeinflusst Verzögerung bei Page-Fault.

Dabei gibt es auch verschiedene Strategien:
- Demand Cleaning
- Precleaning, z.B. Page Buffering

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

#exbox(title: "Precleaning Page buffering", grid(columns: 2)[
  Zwei Listen:
  - Liste mit Page Numbers der unveränderten Pages (U)
  - Liste mit Page Numbers der veränderten Pages (M)
  MMU setzt D Bit beim Schreiben auf die Page,
  OS läuft periodisch im Hintergrund:
  - "Verschiebt" Pages mit Dirty Bit von U nach M
  - Schreibt Pages von M in sekundären Speicher und "verschiebt" sie von M nach
    U $=>$ löscht D Bit
][
  #let node = node.with(width: 6em, height: 3em)
  #diagram(
    node((1, 0), shape: fletcher.shapes.pill, [Secondary Storage]),
    edge("<|-"),
    node((1, 1), [OS]),
    edge("-|>", corner: left),
    node((0.25, 2), shape: fletcher.shapes.pill, [Unmodified Pages]),
    edge("-|>", corner: left),
    node((1, 3), [Prozess/MMU]),
    edge("-|>", corner: left),
    node((1.75, 2), shape: fletcher.shapes.pill, [Modified Pages]),
    edge((1, 1), "-|>", corner: left),
  )])

== Verdrängungsstrategien

Entscheided welche Page aus dem Hauptspeicher entfernt wird, sobald der Speicher
knapp wird.

Massiver Einfluss auf Systemperformance und somit aktives Forschungsthema.

Dabei gibt es zahlreiche Strategien:
- FIFO
- Second Chance
- Clock
- Least Recently Used
- Not Frequently Used
- Working Set
- Working Set mit Clock

=== Grundlagen

MMU setzt Statusbits, OS löscht sie
/ Dirty-Bit: "Page im Hauptspeicher anders als im sekundären Speicher"
  - MMU setzt es bei jedem Schreibzugriff
  - OS soll es erst löschen, wenn Page tatsächlich zurückgeschrieben wurde
/ Accessed-Bit: "Page wurde kürzlich im Prozess verwendet"
  - MMU setzt es bei jedem Lese- oder Schreibzugriff
  - OS soll es z.B. in Zeitintervallen löschen

Mögliche Kombinationen:
- A = 0, D = 0: Es gab seit längerer Zeit keinen Zugriff
- A = 1, D = 0: Vor kurzer Zeit gelesen
- A = 1, D = 1: Vor kurzer Zeit geschrieben
- A = 0, D = 1: Vor längerer Zeit geschrieben
"Saubere" Pages (D=0) werden bevorzugt ersetzt
$=>$ OS muss Page nicht zurückschreiben

#let vtbl = (r, h1, h2, h3, s1, s2, s3, p) => table(
  columns: (auto, ..range(11).map(_ => 1fr)),
  fill: (x, y) => if y == 1 { colors.comment } else if y > 1 and y < 5 {
    colors-l.comment
  },
  [Schritt], ..range(11).map(x => [#{ x + 1 }]),
  emph[Referenz auf], tr[2], tr[5], tr[6], tg[2], ..r.map(x => [#x]),
  table.cell(rowspan: 3, emph[Hauptspeicher]),
  tr[2], [2], [2], tg[2], ..h1.map(x => [#x]),
  [], tr[5], [5], [5], ..h2.map(x => [#x]),
  [], [], tr[6], [6], ..h3.map(x => [#x]),
  table.cell(rowspan: 3, emph[Sekundärer\ Speicher]),
  [], [], [], [], ..s1.map(x => [#x]),
  [], [], [], [], ..s2.map(x => [#x]),
  [], [], [], [], ..s3.map(x => [#x]),
  emph[Page-Fault], [F], [F], [F], [], ..p,
)

=== Optimale Verdrängungsstrategie

Idee: "Ersetze Seite, die am spätesten in der Zukunft gebraucht werden wird"

In der Praxis quasi nicht umsetzbar
- Nur wenn Zukunft völlig bekannt
- Z.B. beim zweiten Lauf eines Programms
- Z.B. bei abgeschlossenen Systemen
Aber gut als theoretische Vergleichsbasis
- Untere Grenze der Anzahl Page-Wechsel
- Kein besseres Verfahren möglich, alle anderen müssen schlechter sein

#exbox(vtbl(
  (tr[1], tg[2], tg[5], tr[3], tg[2], tr[7], tg[2]),
  (2, 5, 2, 2, tg[2], 2, tg[2]),
  (5, tg[2], tg[5], tr[3], 3, 3, 3),
  (tr[1], 1, 1, 5, 5, tr[7], 7),
  (6, 6, 6, 1, 1, 5, 5),
  ([], [], [], 6, 6, 1, 1),
  ([], [], [], [], [], 6, 6),
  ([F], [], [], [F], [], [F], []),
))

=== FIFO

Idee: "Ersetze jeweils die älteste Seite"

Page-Numbers liegen in einer Linked List in der Reihenfolge, in der sie geladen
wurden. Beim Page-Wechsel wird der Kopf der Linked List entfernt. Benötigt keine
Statusbits.

/ Probleme: Alte, häufig benutzte Seiten Werden entfernt und gleich wieder
  geladen.\ Béládys Anomalie: Grösserer Hauptspeicher kann zu mehr Page Faults führen

#align(center, {
  let node = node.with(width: 6em)
  diagram(
    node-shape: fletcher.shapes.pill,
    node((0, -1), box(width: 12em)[Wird als nächstes entfernt], stroke: none),
    node((3, -1), box(width: 12em)[Am letzten hinzugefügt], stroke: none),
    node((0, 0), [Page 7]),
    edge("-|>"),
    node((1, 0), [Page 3]),
    edge("-|>"),
    node((2, 0), [Page 6]),
    edge("-|>"),
    node((3, 0), [Page 9]),
  )
})

#exbox(vtbl(
  (tr[1], tr[2], tr[5], tr[3], tg[2], tr[7], tr[2]),
  (tr[1], tr[2], tr[5], tr[3], 3, tr[7], tr[2]),
  (6, 1, 2, 5, 5, 3, 7),
  (5, 6, 1, 2, tg[2], 5, 3),
  (2, 5, 6, 1, 1, 2, 5),
  ([], [], [], 6, 6, 1, 1),
  ([], [], [], [], [], 6, 6),
  ([F], [F], [F], [F], [], [F], [F]),
))

=== Second Chance

Erweiterung von FIFO, Prüft zusätzlich A-Bit der ältesten Page:
- Wenn 0: Page alt und nicht benutzt $=>$ weg
- Wenn 1: OS löscht A-Bit und schiebt Page ans Ende der Linked-List, dann weiter mit nächster Page
Entfernt älteste nicht verwendete Page.
Wenn alle Pages verwendet wurden = FIFO.

#align(center, {
  let node = node.with(width: 8em)
  let hl = highlight.with(fill: colors.comment)
  diagram(
    node-shape: fletcher.shapes.pill,
    node((0, -1), box(width: 12em)[Wird als nächstes entfernt], stroke: none),
    node((3, -1), box(width: 12em)[Am letzten hinzugefügt], stroke: none),
    node((0, 0), [Page 7 #hl[A = 1]]),
    edge((3, 1), "--|>", shift: (-.3, .3)),
    edge("-|>"),
    node((1, 0), [Page 3 #hl[A = 1]]),
    edge("-|>"),
    node((2, 0), [Page 6 #hl[A = 0]]),
    edge("-|>"),
    node((3, 0), [Page 9 #hl[A = 1]]),

    node((0, 1), [Page 3 #hl[A = 1]]),
    edge((3, 2), "--|>", shift: (-.25, .55)),
    edge("-|>"),
    node((1, 1), [Page 6 #hl[A = 0]]),
    edge("-|>"),
    node((2, 1), [Page 9 #hl[A = 1]]),
    edge("-|>"),
    node((3, 1), [Page 7 #hl[A = 0]]),

    node((0, 2), [Page 6 #hl[A = 0]]),
    edge("-|>"),
    node((1, 2), [Page 9 #hl[A = 1]]),
    edge("-|>"),
    node((2, 2), [Page 7 #hl[A = 0]]),
    edge("-|>"),
    node((3, 2), [Page 3 #hl[A = 0]]),
  )
})

=== Clock

Effiziente Implementierung von Second-Chance: Linked-List wird zum Kreis (= Clock),
Elemente werden nicht verschoben, sondern nur noch der Next-Pointer.

#align(center, {
  let node = node.with(width: 4.5em)
  let hl = highlight.with(fill: colors.comment)
  let nps = (
    ((2, 0), (1, 0)),
    ((1.75, 2), (1.75, 1)),
    ((0, 2), (1, 2)),
  )
  let diag = i => diagram(
    node-shape: fletcher.shapes.pill,
    // spacing: .25em,
    node(nps.at(i).at(0), [Next], stroke: none, width: 3em),
    edge(nps.at(i).at(1), "-|>"),

    node((0.25, 0), [Last], stroke: none, width: 3em),
    edge((0.25, 1), "-|>"),
    node((1, 0), [Page 7\ #hl[A = #if i < 1 [1] else [0]]]),
    edge("-|>"),
    node((1.75, 1), [Page 3\ #hl[A = #if i < 2 [1] else [0]]]),
    edge("-|>"),
    node((1, 2), [Page 6\ #hl[A = 0]]),
    edge("-|>"),
    node((0.25, 1), [Page 9\ #hl[A = 1]]),
    edge((1, 0), "-|>"),
  )
  grid(
    columns: (1fr, 1fr, 1fr),
    ..range(3).map(diag)
  )
})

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

#exbox(vtbl(
  (tr[1], tg[2], tr[5], tr[3], tg[2], tr[7], tg[2]),
  (tr[1], tg[2], tr[5], tr[3], tg[2], tr[7], tg[2]),
  (2, 1, 2, 5, 3, 2, 7),
  (6, 6, 1, 2, 5, 3, 3),
  (5, 5, 6, 1, 1, 5, 5),
  ([], [], [], 6, 6, 1, 1),
  ([], [], [], [], [], 6, 6),
  ([F], [], [F], [F], [], [F], []),
))

==== Interrupt

Was kann man tun, wenn die HW die Zeit nicht messen kann?

OS kann die Zeit messen:
- OS registriert Timer-Interrupt (z.B. alle 20 ms)
- OS kann im Timer-Interrupt A-Bits aller Pages auswerten und löschen
Effektiv: Zeit in Intervalle aufgeteilt
- OS sieht nur, ob Page in diesem Intervall benutzt wurde oder nicht
- OS sieht nicht wie oft oder wann genau
Tradeoff über Länge der Intervalle
- Kleines Intervall: Mehr Laufzeit-Overhead
- Grosses Intervall: Ungenauer

=== Not Frequently Used (NFU)

#grid(
  columns: 2,
  [
    Benötigt zusätzliche Counter Table: Pro Page-Table-Eintrag ein Counter am selben
    Index.

    OS zählt Intervalle, in denen es Zugriff gab.
    - Wenn es einen Zugriff gab, Counter erhöht
    - Interrupt-Handler iteriert über alle Pages: \
      Page.Counter = Page.Counter + Page.A;

    Ersetzt Page mit niedrigstem Counter
  ],
  table(
    columns: 3,
    [Page Table], [Index], [Counter Table],
    [PTE 0], [0], [Counter 0],
    [PTE 1], [1], [Counter 1],
    [PTE 2], [2], [Counter 2],
    $ dots.v $, $ dots.v $, $ dots.v $,
    [PTE n - 1], [n - 1], [Counter n - 1],
  ),
)

#let vscvs = (f: false, c, ..args) => exbox(align(center, canvas(length: .4cm, {
  import cetz.draw: *
  let ctrs = (0, 8, 16, 24, 32).zip(c)
  let rs = (0, 2, 8, 10, 16, 24, 26, 32).zip((0, 1, 0, 1, 0, 0, 1, 0))
  let es = (1, 3, 5, 7, 9, 15, 23, 25, 27, 31).zip((
    0,
    0,
    0,
    1,
    0,
    1,
    1,
    0,
    0,
    1,
  ).map(i => if i == 0 [A] else if f [F] else [T]))
  content((-4, 4), [Counter])
  ctrs.map(((i, c)) => content((i, 4), [*#c*], padding: .2)).join()
  content((-4, 2), [A Bit])
  rs.map(((i, c)) => content((i, 2), [#c], padding: .2, frame: "circle")).join()
  content((-4, 0), [Event])
  es.map(((i, c)) => content((i, 0), [#c], padding: .3, frame: "rect")).join()
  line((-1.5, -1.5), (34, -1.5), mark: (end: ">"), fill: colors.fg)
  line((-1.5, -1.5), (-1.5, 5))
  content((8, -3), [A = Access to Page, T = Timer Interrupt])
  content((32, -3), [Time])
  args.pos().join()
})))

#vscvs((0, 1, 2, 2, 3))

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

#vscvs(([0000], [1000], [1100], [0110], [1011]))

=== Working Set

Idee: Behalte Pages vom Working Set (mit Intervall T)

Pro Page-Table-Eintrag ein Zeitstempel t

Statt Timer-Interrupt: Scanne alle Pages im Fault-Interrupt
- Wenn A = 1: Setze t = now und A = 0
- Wenn A = 0:
  - Wenn now - t < T: Page im Working Set und bleibt
  - Wenn now - t >= T: Page nicht im Working Set und wird entfernt
Wenn keine Page gefunden wird: Entferne älteste Page (bevorzuge saubere Page)

#{
  import cetz.draw: *
  vscvs(
    f: true,
    ([0], [8], [13], [13], [35]),
    content((1, -2), [2]),
    content((7, -2), [8]),
    content((15, -2), [13]),
    content((23, -2), [18]),
    content((31, -2), [35]),
    content((24, 7), [
      Time - Timestamp = 5.
      Page will\ be removed if limit set $<=$ 5
    ]),
    line((24, 6), (24, 4.5)),
  )
}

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

// #exbox(todo[W12 S46])
//
// #todo[W12 S47]

= Ein- und Ausgabe

== Peripherie

Eingabegeräte übersetzen physikalische Sachverhalte in Daten. Z.B.:
- Tastatur: "Taste x wurde gedrückt und losgelassen"
- Maus: "Um x cm horizontal und y cm vertikal bewegt"

Ausgabegeräte erzeugen aus Daten physikalische Vorgänge. Z.B.:
- Bildschirm: "Setze Punkt (x, y) auf Farbe z"
- Lautsprecher: "Spiele Frequenz 440 Hz"

Einige Geräte sind Ein- und Ausgabegeräte. Z.B.:
- Festplatte, SSD: schreiben und lesen
- Netzwerkkarte: senden und empfangen

=== Datenkommunikation

Kommunikation passiert konzeptionell über Register, die vom Hersteller definiert
und vom Gerät bereitgestellt werden.
Die CPU kann dann die Register lesen oder schreiben, oder beides.

Beispiele von schreibbaren Registern:
- Kommandos (Steuerregister, control register)
- Zu sendende Daten

Beispiele von lesbaren Registern:
- Status (Statusregister)
- Empfangene Daten

#let cnode = node.with(shape: fletcher.shapes.circle, width: 1em, height: 1em)
#{
  let nbn = node.with(stroke: none)
  let node = node.with(height: 8em)
  align(center, diagram(
    edge((0, -.4), (1, -.4), "-|>"),
    edge((0, .4), (1, .4), "<|-|>"),
    edge((1, -.4), (2, -.4), "-|>"),
    edge((1, .4), (2, .4), "<|-|>"),
    node((0, 0), [CPU]),
    nbn((1, -.7), [Address]),
    cnode((1, -0.4)),
    nbn((1, .1), [Data]),
    cnode((1, 0.4)),
    edge((2, -.6), (3, -.6), "-|>"),
    edge((2, 0), (3, .0), "<|-"),
    edge((2, .6), (3, .6), "<|-|>"),
    edge((3, -.6), (4, -.6), "-|>"),
    edge((3, 0), (4, .0), "<|-"),
    edge((3, .6), (4, .6), "<|-|>"),
    node((2, 0), [Device Interface]),
    nbn((3, -.9), [Command Register]),
    cnode((3, -0.6)),
    nbn((3, -.3), [Status Register]),
    cnode((3, 0)),
    nbn((3, .3), [Data Register]),
    cnode((3, 0.6)),
    node((4, 0), [Device]),
  ))
}

Direktes Verdrahten aller Register an die CPU wäre zu aufwendig und
unflexibel. Geräte haben deswegen eine Schnittstelle für die Verwaltung von
Adressen und Daten:
- Gerät hat Adress-Pins und Daten-Pins
- System hat Adress- und Datenbus
- CPU legt Adresse des Registers auf Bus
- Vergleiche Lösung beim Speicher

=== Memory-mapped I/O

Geräte liegen am Speicherbus:
Pro Gerät muss ein eigener Adressbereich reserviert werden.
Diese Adressbereiche können nicht für Speicher verwendet werden.

CPU-Instruktionen für Geräte sind die gleichen wie die des Speicherzugriffs.

#{
  let nbn = node.with(stroke: none)
  let node = node.with(height: 8em)
  align(center, diagram(
    nbn((1, -.9), [Memory Bus]),
    node(
      enclose: (<a>, <d>, (1, -.5), (1, .5)),
      shape: fletcher.shapes.pill,
      inset: 0pt,
    ),
    edge((0, -.2), <a>, "-|>"),
    edge((0, .2), <d>, "<|-|>"),
    edge(<a>, (2, -.2), "-|>"),
    edge(<d>, (2, .2), "<|-|>"),
    node((0, 0), [CPU]),
    nbn((1, -.5), [Address]),
    cnode((1, -0.2), name: <a>),
    cnode((1, 0.2), name: <d>),
    nbn((1, .5), [Data]),
    node((2.2, -0.2), width: 5em, fill: colors.bg),
    node((2.1, -0.1), width: 5em, fill: colors.bg),
    node((2, 0), width: 5em, [Device\ Interface], fill: colors.bg),
  ))
}

/ Vorteil: Einfachheit
  - CPU weiss nicht, was Geräte sind
  - CPU braucht keine I/O-Logik
/ Nachteil: Speicherbeschränkung
  - Adressraum des Speichers kann nicht für Speicher ausgenutzt werden

// #todo[W13 S15 diagram]

=== Port-mapped I/O

Geräte haben separaten Bus, die
Adressbereiche werden separat vom Speicher verwaltet.

Es gibt spezielle CPU-Instruktionen:
die zwei Adressräume (Speicher und Geräte)
haben ihre eigene Instruktionen.

#{
  let nbn = node.with(stroke: none)
  let node = node.with(height: 8em)
  align(center, diagram(
    nbn((1, -.9), [IO Bus]),
    node(
      enclose: (<a>, <d>, (1, -.5), (1, .5)),
      shape: fletcher.shapes.pill,
      inset: 0pt,
    ),
    edge((0, -.2), <a>, "-|>"),
    edge((0, .2), <d>, "<|-|>"),
    edge(<a>, (2, -.2), "-|>"),
    edge(<d>, (2, .2), "<|-|>"),
    node(enclose: ((0, -.5), (0, 1.9)), [CPU], height: 16em),
    nbn((1, -.5), [Address]),
    cnode((1, -0.2), name: <a>),
    cnode((1, 0.2), name: <d>),
    nbn((1, .4), [Data]),
    node((2.2, -0.2), width: 5em, fill: colors.bg),
    node((2.1, -0.1), width: 5em, fill: colors.bg),
    node((2, 0), width: 5em, [Device\ Interface], fill: colors.bg),

    nbn((1, .8), [Memory Bus]),
    node(
      enclose: (<a2>, <d2>, (1, 1.1), (1, 1.9)),
      shape: fletcher.shapes.pill,
      inset: 0pt,
    ),
    edge((0, 1.3), <a2>, "-|>"),
    edge((0, 1.7), <d2>, "<|-|>"),
    edge(<a2>, (2, 1.3), "-|>"),
    edge(<d2>, (2, 1.7), "<|-|>"),
    nbn((1, 1.1), [Address]),
    cnode((1, 1.3), name: <a2>),
    cnode((1, 1.7), name: <d2>),
    nbn((1, 1.9), [Data]),
    node((2, 1.5), width: 5em, [Memory], fill: colors.bg),
  ))
}

/ Vorteil: Speicherverwendung
  - Speicher kann gesamten Adressraum belegen
/ Nachteil: Komplexität
  - CPU benötigt zusätzliche Logik, System benötigt zusätzlichen Bus

==== Via Speicherbus

Geräte liegen am Speicherbus,
welcher eine zusätzliche Bitleitung hat.
Die gibt an, ob der Bus für Speicher oder I/O verwendet werden soll.
Effektiv wird der Adressraum um 1 Bit
erweitert.

Auch hier hat die CPU spezielle Instruktionen für I/O
und zwei Adressräume.

Diese Methode verbindet die Vorteile beider Verfahren:
- Speicher kann gesamten Adressraum verwenden
- Einfaches Systemdesign (nur ein Bus)

#{
  let nbn = node.with(stroke: none)
  let node = node.with(height: 8em)
  align(center, diagram(
    spacing: (1em, 3em),
    nbn((1, -1), [Memory Bus]),
    node(
      enclose: (<a>, <d>, (1, -.7), (1, .7)),
      shape: fletcher.shapes.pill,
      inset: 3pt,
    ),
    edge((0, -.4), <s>, "-|>"),
    edge((0, 0), <a>, "-|>"),
    edge((0, .4), <d>, "<|-|>"),
    edge(<s>, (2, -.4), "-|>"),
    edge(<a>, (2, 0), "-|>"),
    edge(<d>, (2, .4), "<|-|>"),
    node((0, 0), [CPU]),
    nbn((1, -.7), [], height: 2em, width: 6em),
    nbn((1, -.6), [Selector Bit]),
    cnode((1, -0.4), name: <s>),
    nbn((1, -.2), [Address]),
    cnode((1, 0), name: <a>),
    nbn((1, .2), [Data]),
    cnode((1, 0.4), name: <d>),
    node((2.2, -0.2), width: 5em, fill: colors.bg),
    node((2.1, -0.1), width: 5em, fill: colors.bg),
    node((2, 0), width: 5em, [Device\ Interface], fill: colors.bg),
  ))
}

#todo[W13 S19]

== Kommunikationsmechanismen

// #todo[W13 S20 diagram]

Gerät und CPU tauschen Daten wie folgt aus:
- Grundsätzlich von der CPU gesteuert
- Gerät muss bereit sein zum Senden und Empfangen
- CPU arbeitet asynchron zum Gerät

Es gibt dabei verschiedene Steuerungsmechanismen:
/ Programmgesteuert (Polling): CPU fragt regelmässig Gerät, ob es bereit ist
/ Interruptgesteuert: Gerät meldet CPU, dass es bereit ist
/ Direct Memory Access (DMA): DMA-Controller übernimmt Kommunikation mit Gerät asynchron zur CPU

=== Polling

Polling ist der einfachster Mechanismus: CPU fragt regelmässig das Gerät.
- Programm _pollt_ Statusregister
- Wenn Status OK, kann Programm auf Gerät schreiben oder von Gerät lesen

==== Mit busy wait

Software pollt kontinuierlich.

/ Vorteil: minimale Verzögerung (limitiert durch CPU-Takt)
/ Nachteil: legt die CPU quasi lahm

Gilt gewöhnlich als unprofessionell, bei sehr schnellen Geräten unumgänglich.

#{
  let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
    height: 4em,
    width: 8em,
  )
  let decide = decide.with(height: 3em, width: 4em)
  let nbn = node.with(stroke: none)
  set par(justify: false)
  align(center, diagram(
    spacing: (4em, 1em),
    nbn((-.75, 0), rotate(-90deg, reflow: true)[CPU]),
    nbn((-.75, 1), rotate(-90deg, reflow: true)[Device\ Interface]),
    edge((-1, .5), (3.5, .5)),

    desc((0, 0), [Send address of status register]),
    next(),
    desc((0, 1), [Send value of status register]),
    next((0, 1), (1, 1), (1, 0)),
    decide((1, 0), [Has data?]),
    no((0, 0), label: tr[NO]),
    yes(label: tg[YES]),
    desc((2, 0), [Send address of data register and read cmd]),
    next(),
    desc((2, 1), [Send value of data register]),
    next((2, 1), (3, 1), (3, 0)),
    desc((3, 0), [Put value in CPU register]),
  ))
}

==== Ohne busy wait

Software pollt in regelmässigen Abständen und
arbeitet an anderen Aufgaben, wenn Gerät nicht bereit.
Häufig in Echtzeitsystemen anzutreffen, da ohnehin zeitgesteuert.

/ Nachteil: erfordert genaue zeitliche Analyse

#{
  let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
    height: 4em,
    width: 8em,
  )
  let decide = decide.with(height: 3em, width: 4em)
  let nbn = node.with(stroke: none)
  set par(justify: false)
  align(center, diagram(
    spacing: (4em, 1em),
    nbn((-1.5, 0), rotate(-90deg, reflow: true)[CPU]),
    nbn((-1.5, 1), rotate(-90deg, reflow: true)[Device\ Interface]),
    edge((-1.5, .5), (3, .5)),

    desc((0, 0), [Do some other things], width: 6em),
    next(),
    desc((-.75, 0), [Send address of status register]),
    next(),
    desc((-.75, 1), [Send value of status register]),
    next((-.75, 1), (1, 1), (1, 0)),
    decide((1, 0), [Has data?]),
    no((0, 0), label: tr[NO]),
    yes(label: tg[YES]),
    desc((2, 0), [Send address of data register and read cmd]),
    next(),
    desc((2, 1), [Send value of data register]),
    next((2, 1), (2.75, 1), (2.75, 0)),
    desc((2.75, 0), [Put value in CPU register], width: 6em),
  ))
}

=== Interrupts

Idee: Gerät unterbricht Software, sobald bereit
+ CPU führt Prozess P aus
+ Gerät sendet Interrupt an CPU, wenn bereit
+ CPU unterbricht P und führt Interrupt-Handler aus
+ Interrupt-Handler kommuniziert mit Gerät
+ CPU fährt mit P fort, wenn Interrupt-Handler fertig

#{
  let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
    height: 4em,
    width: 9em,
  )
  let decide = decide.with(height: 3em, width: 4em)
  let nbn = node.with(stroke: none)
  set par(justify: false)
  align(center, diagram(
    spacing: (2em, 1em),
    nbn((-.8, 0), rotate(-90deg, reflow: true)[CPU]),
    nbn((-.8, 1), rotate(-90deg, reflow: true)[Device\ Interface]),
    edge((-.75, .5), (3.5, .5)),

    desc((0, 0), [Process P]),
    next((1, 0)),
    desc((0, 1), [Set Interrupt Signal]),
    next(),
    desc((1, 0), [Send address of data register and read command]),
    next(),
    desc((1, 1), [Send value of data register]),
    next(),
    desc((2, 0), [Put value in CPU register]),
    next(),
    desc((3, 0), [Continue Process P]),
  ))
}

Der _Interrupt Controller (IC)_
ist verbunden mit jedem Gerät, das einen Interrupt senden will, sowie
mit dem Interrupt Pin der CPU. Er gibt der CPU die Interrupt-Nummer an.

#{
  let nbn = node.with(stroke: none)
  let node = node.with(height: 8em)
  align(center, diagram(
    node(
      (0, 2),
      [Interrupt Vector\ Table],
      height: 4em,
      width: 8em,
      shape: fletcher.shapes.pill,
    ),
    edge((0, 2), (0, 0), "<|-", bend: 20deg, shift: (0, -1)),
    edge((0, 2), (0, 0), "-|>", bend: -20deg, shift: (0, 1)),
    edge((0, -.4), (1, -.4), "<|-"),
    edge((0, .4), (1, .4), "<|-"),
    edge((1, -.4), (2, -.4), "<|-"),
    edge((1, .4), (2, .4), "<|-"),
    node((0, 0), [CPU], width: 8em),
    nbn((1, -.7), [Interrupt Pin]),
    cnode((1, -0.4)),
    nbn((1, .1), [Interrupt Number]),
    cnode((1, 0.4)),
    edge((2, -.6), (3, -.6), "<|-"),
    edge((2, .6), (3, .6), "<|-"),
    edge((3, -.6), (4, -.6), "<|-"),
    edge((3, .6), (4, .6), "<|-"),
    node((2, 0), [Interrupt Controller]),
    cnode((3, -0.6)),
    node((3, 0), stroke: none, $dots.v$),
    cnode((3, 0.6)),
    node((4, -.6), [Device 1], height: 2em),
    node((4, 0), stroke: none, $dots.v$),
    node((4, .6), [Device $n$], height: 2em),
  ))
}

Die CPU beinhaltet eine _Interrupt-Vektor-Tabelle_,
eine Tabelle von Pointern (=Interrupt-Vektoren) auf Funktionen
(=Interrupt-Service-Routinen).
Bei einem Interrupt übergibt der IC die Interrupt-Nummer an die CPU,
welche den Index in der Tabelle repräsentiert.
CPU ruft dann die entsprechende Funktion auf.

#{
  let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
    height: 4em,
    width: 8em,
  )
  let decide = decide.with(height: 3em, width: 6em)
  let nbn = node.with(stroke: none)
  let yes = yes.with(label: tg[YES])
  let no = no.with(label: tr[NO])
  set par(justify: false)
  align(center, diagram(
    spacing: (6em, 3em),
    desc((0, 0), [Execute intruction at IP]),
    next(),
    decide((0, 1), [Interrupt flagged?]),
    no(),
    yes((1, 1)),
    decide((0, 2), [Instruction = IRET?]),
    no(),
    yes((1, 2)),
    desc((0, 3), [Increase IP]),
    next((0, 3), (-.75, 3), (-.75, 0), (0, 0)),
    desc((1, 1), [Save IP and context]),
    next(),
    desc((1.75, 1), [Get interrupt number n]),
    next(),
    desc((2.5, 1), [Set IP to IV (n)]),
    next((2.5, 1), (2.5, 0), (0, 0)),
    desc((1, 2), [Restore IP and context]),
    next((1, 2), (3, 2), (3, 0), (0, 0)),
  ))
}


#[
  #set enum(numbering: "1.1)")
  + CPU prüft nach (fast) jeder Instruktion, ob Interrupt Pin gesetzt
  + Wenn ja: CPU unterbricht normale Ausführung
    + CPU sichert Instruction-Pointer und Kontext (z.B. CPU-Flags), normalerweise auf dem Stack
    + CPU holt sich die Nummer n des Interrupts
    + CPU springt zum Interrupt-Handler, der an Index n in der Interrupt Vector Table notiert ist
    + CPU fährt an der Stelle mit der Ausführung fort
  + Rücksprung aus Interrupt mit einer speziellen Instruktion (bei Intel IRET)
    - Stellt den Instruction Pointer und Kontext wieder her
  + Ausführung geht dann dort weiter, wo der Interrupt unterbrochen hatte
]

Interrupt-Handler müssen den Kontext erhalten, sie
müssen alle Register sichern, die sie verwenden (z.B. auf dem Stack).
Dabei ist keine Unterstützung vom OS möglich.
Dies ist ein kritischer Teil, der leicht zum Crash führen kann.

Interrupts können verschachtelt auftreten,
der neue Interrupt-Handler unterbricht dann den gerade laufenden Interrupt-Handler.

Interrupts können teilweise abgeschaltet werden, Z.B. in kritischen Sektionen.
NMI = non-maskable Interrupt, kann nie abgeschaltet werden.

=== Direct Memory Access (DMA)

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

#{
  let node = node.with(width: 8em)
  align(center, diagram(
    spacing: (8em, 1em),
    node((0, -.5), [CPU]),
    edge("-|>", label: [Virtual\ Address]),
    node((1, -.5), [MMU]),
    edge((2, -.5), "-|>", label: [Real\ Address]),
    node((2, 0), [Main Memory], height: 6em),
    node((0, .5), [Device]),
    edge("-|>", label: [Device\ Address]),
    node((1, .5), [IOMMU]),
    edge((2, .5), "-|>", label: [Real\ Address]),
  ))
}

==== Betriebsarten

#table(
  columns: (1fr, 1fr),
  [Einzeltransfer], [Blocktransfer],
  [
    - CPU stösst DMA nur für einen einzelnen Transfer an, DMA gibt Bus gleich wieder frei
    - Verwendet, wenn Gerät periodisch wenige Daten liefert
  ],
  [
    - DMA belegt Bus bis Transfer vollständig
    - Verwendet, wenn Gerät viele Daten aufs Mal liefern kann
    - Z.B. Geräte mit eigenem Datenpuffer (Festplatte, Netzwerkkarte)
  ],
)

#todo[W13 S36 diagram]

== Treiber

Ein Treiber ist eine Komponente zur Kommunikation mit der HW.
Sie laufen meist im Kernel-Mode
(Beliebte Quelle für System-Crashes).

=== Ohne Treiber

Einfachster Ansatz:
Benutzerprogramm verwaltet Hardware.
Im Benutzerprogramm ist Code enthalten,
der direkt mit der Hardware kommuniziert.

Probleme:

/ Sicherheit, Stabilität: Benutzerprogramm kann OS beeinflussen
/ Komplexität: Benutzerprogramme werden sehr gross und
  müssen jede mögliche Hardware kennen.
  Erfordert grosses Wissen der Programmierer.
/ Multiprogrammierung: Wie können mehrere Prozesse auf die
  gleiche Hardware zugreifen (z.B. Netzwerk)?

// #todo[W13 S37 diagram]

=== Treiber im Kern

Betriebssystem verwaltet Hardware
- Benutzerprogramme können nur über OS-API auf HW zugreifen
- OS abstrahiert von der HW $=>$ HW-Klassen
- Hersteller stellt HW-Treiber zur Verfügung
- Für standardisierte HW bietet OS Standardtreiber (z.B. Festplatten, Netzwerk)
- Separat ins OS integrierbar

// #todo[W13 S38 diagram]

#todo[W13 S39,40]

=== Treiber ausserhalb des Kerns (Microkernel-Architektur)

Vollständige Separation aller Treiber:
- Treiber laufen als Prozesse im User-Mode
- Nur Microkernel läuft im Kernel-Mode

Alle Interrupt-Handler standardisiert:
Stossen entsprechende Treiber-Prozesse an.

/ Vorteil: Stabilität
/ Nachteil: Performance (vielleicht)

// #todo[W13 S41 diagram]
