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
#let icon-img = p => icon-size(image(p, height: 1em))

#let keynode = (
  ..args,
  label: none,
  fill: colors.darkblue,
  stroke: colors-l.darkblue,
) => node(
  ..args,
  width: 4em,
  height: 2em,
  shape: key.with(label: label, fill: fill, stroke: stroke),
)

#let dkeynode = keynode
#let pkeynode = keynode.with(fill: colors.purple, stroke: colors-l.purple)
#let rkeynode = keynode.with(fill: colors.red, stroke: colors-l.red)
#let gkeynode = keynode.with(fill: colors.green, stroke: colors-l.green)

= Preface

This is basically just copypasta from the lecture slides.

= Introduction

OSI Stack:
#table(
  columns: (auto, 1fr),
  [Communication layers], [Security protocols],
  [Application layer], [Web Application Security, VoIP Security, SW Security],
  [Transport layer], [TLS],
  [Network layer], [IPsec],
  [Data Link layer], [L2TP, IEEE 802.1X, IEEE 802.1AE, IEEE 802.11i (WPA2)],
  [Physical layer], [Quantum Key Exchange],
)

The CIA triad is a foundational information-security model stating that systems
should protect:
/ Confidentiality: Keeping information secret
/ Integrity: Keeping information correct and unaltered
/ Availability: Ensuring information and systems remain accessible

Additional desired properties include:
/ Authenticity: Adversary cannot claim to be someone else
/ Accountability/Non-repudiation: Actions can be traced to actor

= TLS

SSL and TLS are protocols for internet handshakes and encrypted transmission.
Secure Socket Layer (SSL) came first, then after v3.0 it became Transport Layer
Security (TLS), currently v1.3. People still use SSL as a term, even though
technically it’s now TLS.

/ TLS 1.2: Introduced authenticated encryption, which is the most modern form of
  encryption. It's a more flexible protocol, lots of TLS extensions, the hashing
  function has been improved.
/ TLS 1.3: The protocol has been redesigned to make it faster. A lot of the old
  ciphers have been removed to make it more secure. It only supports
  authenticated encryption (AEAD).

#shared.ciphersuites

== Specification

#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  align: center,
  fill: colors-l.darkblue,
  gutter: 5pt,
  inset: 5pt,
  [Handshake],
  [Cipher Change Spec],
  [Alert],
  [Application Data],
  grid.cell(colspan: 4)[Record Protocol],
)

=== Record protocol

All TLS packets are sent using the record protocol. This header is attached to
every single message.

#custom-frame(
  columns: (1fr, 2fr, 2fr, 2fr),
  table.cell(colspan: 3)[Header],
  table.cell(colspan: 1)[Data],
  [Type (1B)],
  [Version (2B)],
  [Length (2B)],
  [...],
)

/ Type: which kind of TLS message is sent (20,21,22,23)
/ Version: which TLS version is used
/ Length: how long is the payload of the message

=== Subprotocols

#deftbl(
  term: "Protocol",
  [20 ChangeCipherSpec],
  [
    The sender has sufficient information and is switching to encryption or to a
    new cipher suite (sent very rarely).

    By starting encryption for the first time, it is saying that the handshake
    has been successful, and encryption can start
  ],
  [21 Alert],
  [
    An SSL-level alert notification (example close_notify). Not necessarily an
    error. Example: problem with the handshake, received data length is wrong,
    warning.
  ],
  [22 Handshake],
  [
    Messages sent right at the beginning (example ServerKeyExchange). Eg. To
    establish a cipher, to establish our keys
  ],
  [23 Application Data],
  [
    Opaque application data. Any applications data once we start the encryption
    is going to be sent under protocol 23
  ],
)

=== Handshake

#grid(
  columns: 3,
  [], align(center)[TLS 1.2], align(center)[TLS 1.3],
  [
    The TLS handshake protocol is used to establish parameters for the remainder
    of the session. It must:

    - Agree ciphers and protocols
    - Establish shared secrets
    - Authenticate server and client
    - Be robust to tampering and attacks
  ],
  seqdiag({
    _par("Client")
    _par("Server")

    _seq("Client", "Server", comment: "Hello")
    _seq("Server", "Client", comment: "Hello")
    _seq("Client", "Server", comment: [Key Share, Change\ cipher spec,
      Finished])
    _seq("Server", "Client", comment: [Change cipher spec,\ Finished])
    _seq(
      "Client",
      "Server",
      slant: 0,
      dashed: true,
      start-tip: ">",
      end-tip: ">",
      comment: "Data",
    )
  }),

  seqdiag({
    _par("Client")
    _par("Server")

    _seq("Client", "Server", comment: "Hello, Key Share")
    _seq("Server", "Client", comment: [Key Share, Certificate\ verify,
      Finished])
    _seq(
      "Client",
      "Server",
      slant: 0,
      dashed: true,
      start-tip: ">",
      end-tip: ">",
      comment: "Data",
    )
  }),
)

== Modern TLS Variants

=== DTLS

#grid(
  columns: (1fr, auto),
  [
    - TLS on top of UDP
    - Used for WebRTC, VoIP
    - Does not provide ordering of packets
    - Packets may drop, retransmission is delegated to application
  ],
  grid(
    align: center,
    fill: colors-l.darkblue,
    gutter: 3pt,
    inset: 3pt,
    [WebRTC/VoIP],
    grid.cell(fill: colors-l.purple)[DTLS],
    [UDP],
    [IP],
  ),
)

=== QUIC

#grid(
  columns: (1fr, auto),
  [
    - TLS 1.3 + UDP
    - Provides reliable communication
      - Stateful
      - Multiple streams
    - Used for HTTP/3, RPC
  ],
  grid(
    align: center,
    fill: colors-l.darkblue,
    gutter: 3pt,
    inset: 3pt,
    [HTTP/3, RPC],
    grid.cell(fill: colors-l.purple)[QUIC],
    [UDP],
    [IP],
  ),
)

== Attacks

=== Heartbleed

The Heartbeat extension is a keep-alive feature of TLS. The `heartbeat_request`
message includes payload length, payload and padding fields. The Heartbleed bug
is an implementation flaw in that extension.

+ Send message that indicates the maximum payload length (64 KB) that only
  includes the minimum payload (16 bytes)
+ Receive almost 64 KB of random memory that the server returns
+ Profit (look for private keys, auth cookies, etc.)

Countermeasures: Update OpenSSL

=== Syn Flooding

Idea: Fill the TCB (Transmission Control Block) queue storing the half-open
(never ACKed) TCP connections so that there will be no space to store TCB for
any new half-open connections. Basically the server cannot accept any new SYN
packets.

+ Use random source IP addresses; otherwise the attacks may be blocked by the
  firewalls.
+ Spam TCP requests
+ Profit (sleep well knowing you're a menace to society)

The SYN+ACK packets sent by the server may be dropped because forged IP address
may not be assigned to any machine. If it does reach an existing machine, a RST
packet will be sent out, and the TCB will be dequeued.

Countermeasures: SYN Cookies
- After a server receives a SYN packet, it calculates a keyed hash (H) from the
  information in the packet using a secret key that is only known to the server.
- This hash (H) is sent to the client as the initial sequence number from the
  server. H is called SYN cookie.
- The server will not store the half-open connection in its queue.
- If the client is an attacker, H will not reach the attacker.
- If the client is not an attacker, it sends H+1 in the acknowledgement field.
- The server checks if the number in the acknowledgement field is valid or not
  by recalculating the cookie.

=== TCP Reset

Spoof RST Packet to break up a TCP connection between Alice and Bob.

The following fields need to be set correctly: Source IP address, Source Port,
Destination IP address, Destination Port, Sequence number (within the receiver’s
window)

=== FREAK

- Man-in-the-middle (MitM) downgrades used TLS cipher suite to use export RSA
- MitM then factors 512 bit RSA to get session key

#todo[https://ciphersuite.info/cs/TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256/]

= Cryptography

/ Parties: The abstract entities in cryptographic protocols (servers, switches,
  humans)
/ Attacker model: Defines the capabilities of the attacker (computational
  limits, corruption)
/ Secure channel: Provides Confidentiality (we allow length leakage) and
  Authenticity (we don't care about liveness)
/ Authentic channel: Only provides Authenticity

== Protocols

#{
  let edge = edge.with(marks: "-|>")
  let node = node.with(width: 10.5em)
  diagram(
    spacing: (2em, 1.5em),

    node(name: <secc>, (2, 0), [Secure Channel], fill: colors-l.purple),
    node(name: <conf>, (1, 1), [Confidentiality], fill: colors-l.green),
    node(name: <auth>, (3, 1), [Authenticity], fill: colors-l.darkblue),
    node(name: <encr>, (1, 2), [Encryption], fill: colors-l.green),
    node(name: <maut>, (2.5, 2), [Msg Authentication], fill: colors-l.darkblue),
    node(name: <digs>, (3.5, 2), [Digital Signatures], fill: colors-l.darkblue),
    node(name: <symc>, (0.5, 3), [Symmetric Ciphers], fill: colors-l.green),
    node(name: <asym>, (1.5, 3), [Asymmetric Ciphers], fill: colors-l.green),
    node(name: <bloc>, (0.5, 4), [Block Ciphers], fill: colors-l.green),
    node(name: <strm>, (1.5, 4), [Stream Ciphers], fill: colors-l.green),
    node(name: <hash>, (3.5, 3), [Hash Functions], fill: colors-l.blue),
    node(name: <nonc>, (1.5, 5), [Nonces / IV], fill: colors-l.yellow),
    node(name: <keys>, (3.5, 5), [Keys], fill: colors-l.red),
    node(name: <kexm>, (3.5, 6), [KEX / KEM], fill: colors-l.red),
    node(name: <prfp>, (0.5, 5), [PRF / PRP], fill: colors-l.orange),
    node(name: <rand>, (0.5, 6), [Randomness Source], fill: colors-l.orange),
    node(name: <prng>, (1.5, 6), [cPRNGs], fill: colors-l.orange),

    edge(<conf>, <secc>, stroke: colors.green),
    edge(<auth>, <secc>, stroke: colors.darkblue),
    edge(<encr>, <conf>, stroke: colors.green),
    edge(<symc>, <encr>, stroke: colors.green),
    edge(<asym>, <encr>, stroke: colors.green),
    edge(<asym>, <maut>, stroke: colors.green),
    edge(<bloc>, <symc>, stroke: colors.green),
    edge(<strm>, <symc>, stroke: colors.green),
    edge(<maut>, <auth>, stroke: colors.darkblue),
    edge(<digs>, <auth>, stroke: colors.darkblue),
    edge(<hash>, <maut>, stroke: colors.blue),
    edge(<hash>, <digs>, stroke: colors.blue),
    edge(<nonc>, <bloc>, stroke: colors.yellow),
    edge(<nonc>, <strm>, stroke: colors.yellow),
    edge(<nonc>, (2.5, 5), (2.5, 4), <asym>, stroke: colors.yellow),
    edge(<nonc>, (2.5, 5), <maut>, stroke: colors.yellow),
    edge(<nonc>, (2.5, 5), (2.5, 3), <digs>, stroke: colors.yellow),
    edge(<keys>, (3.5, 4.5), (0.5, 4.5), <bloc>, stroke: colors.red),
    edge(<keys>, (3.5, 4.5), (2.5, 4.5), <strm>, stroke: colors.red),
    edge(<keys>, (3.5, 4.5), (2, 3), <asym>, stroke: colors.red),
    edge(
      <keys>,
      (3.5, 4.5),
      (4.25, 4.5),
      (4.25, 2),
      <digs>,
      stroke: colors.red,
    ),
    edge(<kexm>, <keys>, stroke: colors.red),
    edge(<prng>, <keys>, stroke: colors.orange),
    edge(<prng>, <nonc>, stroke: colors.orange),
    edge(<prng>, <kexm>, stroke: colors.orange),
    edge(<prfp>, <prng>, stroke: colors.orange),
    edge(<rand>, <prng>, stroke: colors.orange),
  )
}

== Standards

Don't roll your own crypto, except if you work at FAANG, they shall perish.

National Institute of Standards and Technology (NIST) publishes
- Special Publications (SP), guidelines and recommendations
- Federal Information Processing Standards (FIPS), standards for US government
Internet Society (ISOC)
- Organizes working groups for TCP/IP
- Publishes RFCs

== Symmetric-Key Cryptography

/ Insecure channel: Vulnerable to MITM Attacks
/ Shared key: Secure means the adversary has no information about the shared
  key. Establishing a shared key is non-trivial
  - Pre-shared key (Code book)
  - Quantum key exchange
  - Public Key Cryptography
/ Message Authentication Codes (MAC): Provides authentic channel over an
  insecure channel (a short piece of information used for authenticating and
  integrity-checking a message, like a signature but symmetric). Vulnerable to
  length-extension-attacks.
/ Cryptographic hash function: Should be collision-resistant and one-way.
  #tg[Good: SHA2, SHA3], #tr[Bad: MD5, SHA-1]
/ Symmetric Encryption: Provides secure channel over an authentic channel
/ Hash-based MAC (HMAC): Fixes length-extension-attack vulnerability.
  $ "Hash"("key" xor "opad" | "Hash" ("key" xor "ipad" | m)) $
/ Block Size: Size of transformed/compressed data in the hash function for each
  iteration.
/ Message Digest Size: The output size of the hash function, also called hash
  value.

=== Block Cipher

#shared.blockcipher.desc

==== Electronic Code Block (ECB)

#shared.blockcipher.ecb

==== Cipher Block Chaining (CBC)

#shared.blockcipher.cbc

=== Stream Cipher

#shared.streamcipher

=== Overall Construction

#align(center, diagram(
  keynode((0, 0), label: [M]),
  edge("-|>"),
  node((1, 0), "Insecure Channel", fill: colors-l.red),
  edge("-|>"),
  keynode((2, 0), label: [V]),
  node((1, .75), [Message Authentication\ Protocol], stroke: none),
  node((4, 0), $->$, stroke: none),
  node((5, 0), "Authentic Channel", fill: colors-l.darkblue),

  keynode((0, 2), label: [E]),
  edge("-|>"),
  node((1, 2), "Authentic Channel", fill: colors-l.darkblue),
  edge("-|>"),
  keynode((2, 2), label: [D]),
  node((1, 2.75), [Symmetric Encryption\ Protocol], stroke: none),
  node((4, 2), $->$, stroke: none),
  node((5, 2), "Secure Channel", fill: colors-l.green),

  keynode((-1, 4), label: [E]),
  edge("-|>"),
  keynode((0, 4), label: [M]),
  edge("-|>"),
  node((1, 4), "Insecure Channel", fill: colors-l.red),
  edge("-|>"),
  keynode((2, 4), label: [V]),
  edge("-|>"),
  keynode((3, 4), label: [D]),
  node((4, 4), $->$, stroke: none),
  node((5, 4), "Secure Channel", fill: colors-l.green),
))

/ Authenticity: E.g. HMAC-SHA256
/ Confidentiality: E.g. AES-CBC
/ Authenticity & Confidentiality: E.g. HMAC-SHA256-AES-CBC, AES-GCM

== Asymmetric Cryptography

=== Signature Schemes

*Private key* used to *sign* messages. *Public key* used to *verify* signature.
Signatures provide authenticity and non-repudiation. Examples: RSA, DSA, ECDSA

Signing is (often) computationally heavy. Some signature schemes natively only
support small messages (naive RSA). Solution: Sign the hash of the message
instead of the message itself

=== Public Key Infrastructure (PKI)

#shared.pki.components

Each party has a private key and every other party knows their public key, e.g.
via a registry. X.509 certificates and Certificate Authorities (CA) are used.

PKI provides an authentic channel over an insecure channel.

=== Signatures vs MACs

#table(
  columns: (1fr, 1fr),
  [Signatures], [MACs],
  [Authenticity, non-repudiation], [Authenticity only (key shared)],
  [Slow (asymmetric)], [Fast (symmetric)],
  [Often: Use with long term keys], [Often: Used with ephemeral keys],
)

=== Establishing a shared key

Has to be established over an authentic channel.

#tg[Good pratice:] Ephemeral keys, randomly generated for each session. Provides
Independence between sessions and limits impact if compromised.

#tr[Problem:] Authenticity, you need to know with whom we agree on a key,
otherwise MitM possible. One cannot use MACs (no shared key available).

/ Key Exchange Protocol (KEX): Both parties contribute to the key, often the
  same protocol for both parties (e.g. DH KEX)
/ Key Encapsulation Mechanism (KEM): One party generates the key, Key is wrapped
  (= encrypted) and sent to the other party // #todo[W2 S46 diagram]

==== Diffie-Hellmann

#shared.diffiehellman

=== Asymmetric Encryption

- Public key used to encrypt messages
- Private key used to decrypt messages

E.g. RSA (factorization) or ElGamal (discrete logarithm)

// #todo[W2 S51]

=== Overall Construction

#align(center, diagram(
  node((0, 0), [S]),
  edge("-|>"),
  node((1, 0), "Insecure Channel", fill: colors-l.red),
  edge("-|>"),
  node((2, 0), [V]),
  node((1, .75), "Signature Authentication Protocol", stroke: none),
  node((4, 0), $->$, stroke: none),
  node((5, 0), "Expensive Authentic Channel", fill: colors-l.darkblue),

  node((0, 2), [K]),
  edge("-|>"),
  node((1, 2), "E. Authentic Channel", fill: colors-l.darkblue),
  edge("-|>"),
  node((2, 2), [K]),
  node((1, 2.75), "KEX/KEM Protocol", stroke: none),
  node((4, 2), $->$, stroke: none),
  node((5, 2), "Shared Secret Key", fill: colors-l.green),

  node((1, 4), "Shared Secret Key", fill: colors-l.green),
  edge("-|>", (0, 5), corner: left),
  edge("-|>", (2, 5), corner: right),
  node((0, 5), [ADAE]),
  edge("-|>"),
  node((1, 5), "Insecure Channel", fill: colors-l.red),
  edge("-|>"),
  node((2, 5), [ADAE]),
  node((1, 5.75), "Authenticated Encryption Protocol", stroke: none),
  node((4, 5), $->$, stroke: none),
  node((5, 5), "Secure Channel", fill: colors-l.green),
))

== Maths \<3

#todo[W2, merge with DigCod]

== Quantum Cryptography

/ Quantum Cryptography: Using quantum effects to do cryptography, All parties
  have access to quantum systems. Example: Quantum Key Exchange BB84
/ Post-Quantum Cryptography: Cryptography secure even if quantum computers
  exist, the adversary has access to a quantum computer, honest parties are
  (often) classic. Example: ML-KEM

A big enough quantum computer could
- #tr[break] known *asymmetric* schemes (Shor algorithm) e.g. RSA (factoring)
  and ElGamal, DH, ECDSA (discret log.)
- #tg[not break] *symmetric* schemes e.g. Hash functions (SHA-2) and AES-256

=== Quantum Key Distribution

QKD's security is based on physical properties of quantum systems instead of
hard math problems.

=== BB84 (By example of polarized light)

#{
  let nd = node.with(
    height: 1em,
    width: 1em,
    inset: 2pt,
  )
  let ndn = nd.with(stroke: none)
  let ndb = nd.with(height: 2em, width: 2em)
  let pv(p) = nd(
    p,
    shape: fletcher.shapes.circle,
    text(size: 2em, { sym.arrow.l.r }),
  )
  let ph(p) = nd(
    p,
    shape: fletcher.shapes.circle,
    text(size: 2em, { sym.arrow.t.b }),
  )
  let pd(p) = nd(
    p,
    shape: fletcher.shapes.circle,
    text(size: 2em, { rotate(45deg, sym.arrow.l.r) }),
  )
  let gv(p) = ndb(
    p,
    shape: fletcher.shapes.rect,
    text(size: 2em, { sym.times }),
  )
  let gh(p) = ndb(
    p,
    shape: fletcher.shapes.rect,
    text(size: 2em, { sym.plus }),
  )
  let edge = edge.with("-|>")
  [
    Signals are encoded via a laser which passes through a polarized filter
    (first box), creating a polarized proton (vertical or horizontal). The proton
    then can either pass through the receiver's filter (second box) if it's of the
    same polarization.

  ]

  align(center, diagram(
    ndn((-1, 1), [A]),
    ndn((9, 1), [B]),
    ndn((0, 0), [1]),
    edge(),
    gh((2, 0)),
    edge(),
    ph((4, 0)),
    edge(),
    gh((6, 0)),
    edge(),
    ndn((8, 0), [1]),

    ndn((0, 2), [0]),
    edge(),
    gh((2, 2)),
    edge(),
    pv((4, 2)),
    edge(),
    gh((6, 2)),
    edge(),
    ndn((8, 2), [0]),
  ))

  [
    The output is randomized if e.g. the polarization is diagonal but the filter is
    horizontal or vertical.
  ]

  align(center, diagram(
    pd((4, 0)),
    edge(),
    gh((6, 0)),
    edge((10, -1), label: "50%"),
    edge((10, 1), label: "50%"),
    pv((10, -1)),
    edge(),
    ndn((12, -1), [1]),
    ph((10, 1)),
    edge(),
    ndn((12, 1), [0]),
  ))

  [
    Possible outcomes are
  ]

  align(center, diagram(
    ndn((0, 0), [b]),
    edge(),
    gh((2, 0)),
    edge(),
    gh((6, 0)),
    edge(),
    ndn((8, 0), [b]),

    ndn((0, 2), [b]),
    edge(),
    gv((2, 2)),
    edge(),
    gv((6, 2)),
    edge(),
    ndn((8, 2), [b]),

    ndn((0, 4), [b]),
    edge(),
    gv((2, 4)),
    edge(),
    gh((6, 4)),
    edge(),
    ndn((8, 4), [?]),

    ndn((0, 6), [b]),
    edge(),
    gh((2, 6)),
    edge(),
    gv((6, 6)),
    edge(),
    ndn((8, 6), [?]),
  ))
}

/ No cloning theorem: One cannot duplicate photons. This prevents the idea of
  duplication and then measuring one while sending the other along.
/ Simplified protocol: For $1..k$:
  + Alice selects random bit $b$
  + Alice sends $b$ using random base (+ or x)
  + Bob measures photon with random base (+ or x)
  Bob and Alice exchange information on used bases over authentic channel
  - They know which photons Bob measured correctly
  - They have a common bit-string
  - Errors imply listeners

==== Eavesdropping

Without Eavesdropping (Theoretical error rate: 0%):
#grid(
  columns: (1fr, 1fr),
  stroke: .5pt,
  gutter: 0pt,
  inset: .5em,
  grid.cell(fill: colors-l.comment)[50% chance Alice and Bob disagree on base],
  grid.cell(fill: colors-l.green)[Bob gets correct bit],
)
With Eavesdropping (Theoretical error rate: 25%):
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  rows: (3em, 3em),
  gutter: 0pt,
  inset: .5em,
  stroke: .5pt,
  grid.cell(colspan: 2, rowspan: 2, fill: colors-l.comment)[50% chance Alice and
    Bob disagree on base],
  grid.cell(colspan: 2, fill: colors-l.green)[50% chance attacker guesses right
    base],
  grid.cell(fill: colors-l.green)[Wrong base but Bob gets correct bit],
  grid.cell(fill: colors-l.red)[Wrong base and Bob gets wrong bit],
)

= IPsec

A collection of protocols that allow secure communication over IP networks.
Provides confidentiality and/or authenticity and integrity of (parts of) IP
packets.

== Protocols

A collection of protocols that allow secure communication over IP networks:

/ Security Architecture for the Internet Protocol: #rfc(4301) Defines basic
  architecture and requirements for IPsec gateways. In particular: Security
  Associations Management, e.g. "MUST support ESP", z.B. "MAY support AH"
/ Authentication Header (AH): #rfc(4302) Protocol to protect the
  integrity/authenticity of both payload and header data
/ Encapsulating Security Payload (ESP): #rfc(4303) Protocol to protect the
  confidentiality and integrity/authenticity of payload data
/ Internet Key Exchange v2 (IKEv2): #rfc(7296) Protocol for manual and automated
  key exchange \ Relevant for creating Security Associations used in AH and ESP

=== Authentication Header (AH)

Protects the #highlight(fill: colors-l.darkblue)[integrity/authenticity] of the
payload and parts of the IP header (#tp[purple]). Provides (optional) replay
protection, does not provide confidentiality.

Protocol Field in the IP header: 0x33

#let sargs = (fill: colors-l.purple)

Protected IP Header:
#frame(
  (
    Version: (args: sargs, size: 4),
    IHL: (args: sargs, size: 4),
    DSCP: (args: sargs, size: 6),
    ECN: (args: sargs, size: 2),
    "Total Length": (args: sargs, size: 16),
  ),
  (
    Identification: (args: sargs, size: 16),
    RS: (size: 1),
    DF: (size: 1),
    MF: (size: 1),
    "Fragment Offset": (size: 13),
  ),
  (
    "Time to Live": (size: 8),
    "Protocol": (args: sargs, size: 8),
    "Header Checksum": 16,
  ),
  ("Source IP Address": (args: sargs, size: 32)),
  ("Destination IP Address": (args: sargs, size: 32)),
  ("Options (if IHL > 5)": (size: 32)),
)

IP Packet with AH:

#{
  set text(font: code-font, size: .9em)
  show "Authenticated": highlight.with(fill: colors-l.darkblue)
  align(center, diagram(
    spacing: (0pt, 1em),
    edge((0.5, 0), (3, 0), "->", label: "Authenticated"),
    edge((-1, 0), (.5, 0), "<.."),
    node((0, 1), width: 8em)[IP Header],
    node((1, 1), fill: colors-l.purple, width: 8em)[AH],
    node((2, 1), width: 16em)[Payload],
  ))
}

Authentication Header:

#frame(
  (
    "Next Header": (
      size: 8,
      desc: "ID of the protocol of the payload (eg. TCP/UDP)",
    ),
    "Payload Len": 8,
    "RESERVED": (size: 16, desc: "All zeroes"),
  ),
  (
    "Security Parameters Index (SPI)": (
      size: 32,
      desc: [Identifies the Security Association (SA), which in turn defines
        security attributes like Keys and Authentication algorithms],
    ),
  ),
  ("Sequence Number Field": (desc: "For replay protection", size: 32)),
  (
    "Integrity Check Value - ICV (variable)": (
      desc: "e.g. HMAC_SHA2_512_256",
      size: 32,
    ),
  ),
)

The sender increments the sequence number by one for every packet sent., the
receiver stores the highest sequence number received so far.
- Too old or already received packets are rejected
- "Too old" is defined via the anti-replay window (default: 64)
The sequence number (32-bit value) is tracked per security association (SA)
- #todo[max 232-1 packets can be sent per SA]
- Periodically a new SA is built
Extended Sequence Numbering are 64-bit values used for high-speed connections
(>100 Gbps)

=== Encapsulating Security Payload (ESP)

Provides #highlight(fill: colors-l.green)[Confidentiality and authenticity] of
the payload. Authenticity (via ICV) and replay protection is optional (but
recommended).

The IP header is not protected. Protocol Field in the IP header: 0x34

#{
  set text(font: code-font, size: .9em)
  show "Authenticated": highlight.with(fill: colors-l.darkblue)
  show "Encrypted": highlight.with(fill: colors-l.green)
  align(center, diagram(
    spacing: (0pt, 1em),
    edge((0.5, 0), (5, 0), "<->", label: "Authenticated"),
    edge((1.325, 2), (3.5, 2), "<->", label: "Encrypted"),
    node((0, 1), width: 8em)[IP Header],
    node((1, 1), fill: colors-l.purple, width: 8em)[ESP-Header],
    node((2, 1), width: 16em)[Payload],
    node((3, 1), fill: colors-l.purple, width: 8em)[ESP-Trailer],
    node((4, 1), fill: colors-l.purple, width: 8em)[ESP-ICV],
  ))
}

The ESP-Header contains the Security Parameters Index (SPI) as well as a
Sequence Number for replay protection like in AH.

== Modes of Operation

=== Transport vs. Tunnel Mode

Both AH and ESP have two modes of operation:
/ Transport Mode: Protects IP packets directly
#{
  set text(font: code-font, size: .9em)
  show "Authenticated": highlight.with(fill: colors-l.darkblue)
  show "Encrypted": highlight.with(fill: colors-l.green)
  grid(
    columns: 1,
    diagram(
      spacing: (0pt, 1em),
      edge((0.5, 0), (3, 0), "->", label: "Authenticated"),
      edge((-1, 0), (.5, 0), "<.."),
      node((0, 1), width: 8em)[IP Header],
      node((1, 1), fill: colors-l.purple, width: 8em)[AH],
      node((2, 1), width: 10em)[Payload],
    ),
    diagram(
      spacing: (0pt, 1em),
      edge((0.5, 0), (5, 0), "<->", label: "Authenticated"),
      edge((1.45, 2), (3.5, 2), "<->", label: "Encrypted"),
      node((0, 1), width: 8em)[IP Header],
      node((1, 1), fill: colors-l.purple, width: 8em)[ESP-Header],
      node((2, 1), width: 10em)[Payload],
      node((3, 1), fill: colors-l.purple, width: 8em)[ESP-Trailer],
      node((4, 1), fill: colors-l.purple, width: 8em)[ESP-ICV],
    ),
  )
}
/ Tunnel Mode: IP packets are packed into a new IP packet (as payload) which is
  then protected
#{
  set text(font: code-font, size: .9em)
  show "Authenticated": highlight.with(fill: colors-l.darkblue)
  show "Encrypted": highlight.with(fill: colors-l.green)
  grid(
    columns: 1,
    diagram(
      spacing: (0pt, 1em),
      edge((-.5, 0), (3, 0), "->", label: "Authenticated"),
      edge((-2, 0), (-.5, 0), "<.."),
      node((-1, 1), width: 8em)[new IP H.],
      node((0, 1), fill: colors-l.purple, width: 8em)[AH],
      node((1, 1), width: 8em)[IP Header],
      node((2, 1), width: 10em)[Payload],
    ),
    diagram(
      spacing: (0pt, 1em),
      edge((-0.5, 0), (5, 0), "<->", label: "Authenticated"),
      edge((0.5, 2), (3.5, 2), "<->", label: "Encrypted"),
      node((-1, 1), width: 8em)[new IP H.],
      node((0, 1), fill: colors-l.purple, width: 8em)[ESP-Header],
      node((1, 1), width: 8em)[IP Header],
      node((2, 1), width: 10em)[Payload],
      node((3, 1), fill: colors-l.purple, width: 8em)[ESP-Trailer],
      node((4, 1), fill: colors-l.purple, width: 8em)[ESP-ICV],
    ),
  )
}

=== Transport Mode

- The IP traffic is intended for the IPsec endpoints
- End-to-end security, but transparent for applications
- ESP: secure channel
- AH: authentic channel

=== ESP Tunnel Mode

/ Site-to-Site VPN:
  - Tunnel between two IPsec gateways
  - Transparent for endpoints. Independent of application
  - Internal IP addresses remain confidential
  - E.g. VPN tunnel between corporate networks

/ Client-to-Site VPN:
  - Tunnel between an IPsec client and an IPsec gateway
  - Internal IP addresses remain confidential
  - E.g. Remote access to corporate network

== Security Associations

For IPsec communication the peers need to share information on
- Cipher Suite, Key Length, Keys, ...
- Protocol: AH or ESP
- Mode: Transport or Tunnel
- Sequence number counter
- Validity period of security associations

This information is stored in a security association (SA), Identified by a
Security Parameters Index (SPI). Separate SAs for each communication direction,
i.e. one per sender, and separate SAs for AH and ESP.

=== SAD and SPD

/ Security Policy Database (SPD): decides how to handle an IP packet
  - Decision: #tr[Discard], #tg[Bypass], #to[Protect]
  - Based on selectors: IP addresses, Next Layer Protocol, ...
/ Security Association Database (SAD): holds all the security associations
  - Incoming packets: SPI and possibly IP address point to SAD entry
  - Outgoing packets: SPD entry points to SA

=== Handling of outbound packets

#let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
  height: 3em,
  width: 8em,
)
#align(center, diagram(
  spacing: (5em, 4em),
  start((0, 0), [Outbound\ IP packet]),
  next(),
  decide((1, 0), [Match found\ in SPD?]),
  no((0, 1)),
  yes(),
  decide((1, 1), [Determine\ Policy]),
  next(stroke: colors.red, label: tr[DISCARD], bend: 20deg),
  next((2, 1), stroke: colors.orange, label: to[PROTECT], bend: -20deg),
  next((1, 2), stroke: colors.green, label: tg[BYPASS]),
  end((0, 1), [Discard\ Packet]),
  decide((2, 1), [Match found\ in SAD?]),
  no(bend: 20deg),
  yes((2, 2)),
  desc((2, 0), [Internet key\ exchange]),
  next((2, 1), bend: 20deg),
  desc((2, 2), [Process\ (AH/ESP)]),
  next(),
  end((1, 2), [Forward packet\ via IP]),
))

=== Handling of inbound packets

#align(center, diagram(
  spacing: (5em, 4em),
  start((0, -1), [Inbound\ IP packet]),
  next(),
  decide((0, 0), [Packet type?]),
  next(label: [IP]),
  next((1, 1), label: [IPsec]),
  decide((1, -1), [BYPASS\ in SPD?]),
  no((1, 0)),
  yes((2, 0)),
  decide((1, 1), [Match\ in SAD?]),
  no(),
  yes((2, 1), bend: 20deg),
  end((1, 0), [Discard\ packet]),
  desc((2, 1), [Process\ (AH/ESP)]),
  next(),
  end((2, 0), [Deliver packet\ to higher layer]),
))

== Internet Key Exchange v2 (IKEv2)

Protocol for mutual authentication and building of security associations between
an Initiator and a Responder. #rfc(7296)

Goal: Initiator and Responder each have
- a security association for IKE transport (IKE-SA)
- security associations for ESP or AH traffic (CHILD-SA)

IKE messages are transmitted over UDP (port 500).

Protocol Phases:
#align(center, diagram(
  node-shape: fletcher.shapes.chevron,
  node((0, 0), [INIT], fill: colors-l.darkblue),
  node((1, 0), [AUTH], fill: colors-l.purple),
  node(enclose: ((0, 0), (1, 0)), shape: fletcher.shapes.brace.with(
    dir: bottom,
    label: [Initial Exchanges],
  )),
  node((2, 0), [Child SA Exchange], fill: colors-l.green),
  node((3, 0), [Child SA Exchange], fill: colors-l.green),
  node((4, 0), [...], stroke: none),
))

=== Initial Exchanges

- The first two messages (IKE_SA_INIT) negotiate the security parameters and do
  a DH key exchange.
- The second pair of messages (IKE_AUTH) verifies the identities and establishes
  a first CHILD_SA.

#let gridlp(..args) = {
  pad(left: 2em, top: .5em, grid(..args, columns: (4em, 16em), gutter: .5em))
}

#align(center, seqdiag({
  _par("Initiator")
  _par("Responder")

  _seq("Initiator", "Responder", comment: [#h(2em) IKE_SA_INIT #h(2em)])
  _note("right", gridlp(
    columns: 2,
    [HDR],
    [IKE Header, incl. SPI of I],
    [SAi1],
    [Crypto algorithms supported by I],
    [KEi],
    [I's Diffie-Hellman value],
    [Ni],
    [I's Nonce],
  ))
  _seq("Responder", "Initiator", comment: "IKE_SA_INIT")
  _note("right", gridlp(
    columns: 2,
    [HDR],
    [IKE Header, incl. SPI of R],
    [SAr1],
    [Chosen crypto algo (from SAi1)],
    [KEr],
    [R's Diffie-Hellman value],
    [Nr],
    [R's Nonce],
  ))
  _grp("Encrypted & Authenticated", {
    _seq("Initiator", "Responder", comment: "IKE_AUTH")
    _note("right", gridlp(
      columns: 2,
      [HDR],
      [IKE Header, incl. SPI of I],
      [IDi],
      [Identity of I],
      [[CERT],],
      [[CERT-Request]],
      [AUTH],
      [Signature or MAC],
      [SAi2],
      [Sup. Crypto Algos for IPsec by I],
      [TSi, TSr],
      [Traffic selectors],
    ))
    _seq("Responder", "Initiator", comment: "IKE_AUTH")
    _note("right", gridlp(
      columns: 2,
      [HDR],
      [IKE Header, incl. SPI of R],
      [IDr],
      [Identity of R],
      [[CERT]],
      [],
      [AUTH],
      [Signature or MAC],
      [SAr2],
      [Sup. Crypto Algos for IPsec by R],
      [TSi, TSr],
      [Traffic selectors],
    ))
  })
}))

// #todo[W4 S30,31]

=== AUTH

In the IKE_AUTH messages

- The identity of peers is verified by means of
  - Signatures (Certificates are sent in the messages)
  - Symmetric MAC if using a pre-shared-key
- The authenticity of the IKE_INIT messages is verified as well
- Instead of AUTH one can use Extensible Authentication (EAP)
  - Initiator omits the AUTH field to indicate this mode
  - Normally used to authenticate an initiator
  - Uses an additional exchange IKE_AUTH messages

=== Child SA Exchange

Happens on new Child-SA or Rekeying of a Child-SA or Rekeying of the IKE-SA.
Based on existing key material, optionally rekeying using DH.

#align(center, seqdiag({
  _par("Initiator")
  _par("Responder")

  _grp("Encrypted & Authenticated", {
    _seq("Initiator", "Responder", comment: [#h(1em) CREATE_CHILD_SA #h(1em)])
    _note("right", gridlp(
      columns: 2,
      [HDR],
      [Header],
      [SA],
      [SA offer],
      [Ni],
      [Nonce],
      [KEi],
      [Diffie-Hellman share],
      [TSi,TSr],
      [Traffic Selectors],
    ))
    _seq("Responder", "Initiator", comment: "CREATE_CHILD_SA")
    _note("right", gridlp(
      columns: 2,
      [HDR],
      [Header],
      [SA],
      [Accepted SA],
      [Nr],
      [Nonce],
      [KEr],
      [Diffie-Hellman share],
      [TSi,TSr],
      [Traffic Selectors],
    ))
  })
}))

=== INFORMATIONAL

For Control messages, e.g. error messages, event notification, deletion of SAs.

#align(center, seqdiag({
  _par("Initiator")
  _par("Responder")

  _grp("Encrypted & Authenticated", {
    _seq("Initiator", "Responder", comment: [#h(1em) INFORMATIONAL #h(1em)])
    _seq("Responder", "Initiator", comment: "INFORMATIONAL")
  })
}))

=== Key Derivation (Function)

/ PRF: Pseudo Random Function
/ KDF: Key Derivation Function

IKEv2 uses a PRF to derive key material, the PRF depends on cipher suite, e.g.
AES-CMAC. Inputs to the PRF comes from Existing key material, the Nonce, and DH
key exchange (ephemeral key).

#diagram(
  node((.5, -2), [IKE-SA], stroke: none),
  node(enclose: ((-2, -1), (1.5, 2))),
  node((3, -2), [CHILD-SA], stroke: none),
  node(enclose: ((3, -1), (3, 2))),
  node((4, -2), [Re-Keying IKE-SA], stroke: none),
  node(enclose: ((4, -1), (4, 2))),
  node((1, -1), stroke: none, $N_i | N_r | "SPI"_i | "SPI"_r$),
  edge((1, 1), "->"),
  node((-1, 0), stroke: none, $N_i | N_r$),
  edge((0, 0), "->"),
  node((0, -1), stroke: none, $g^(i r)$, name: <a>),
  edge("->"),
  node((0, 0), shape: fletcher.shapes.trapezium.with(dir: bottom), [PRF]),
  edge("->", label: "SKEYSEED", corner: left, label-pos: .3),
  node((1, 1), shape: fletcher.shapes.trapezium.with(dir: bottom), [PRF+]),
  edge((1, 2), "->"),
  node((-.5, 2), stroke: none, $ underbrace("SK"_d, "") $),
  node(
    (0.1, 2),
    stroke: none,
    $
      underbrace(
        "SK"_(a i) space "SK"_(a
        r), "authenticity"
      )
    $,
  ),
  node(
    (.75, 2),
    stroke: none,
    $
      underbrace(
        "SK"_(e i) space "SK"_(e
        r), "encryption"
      )
    $,
  ),
  node(
    (1.5, 2),
    stroke: none,
    $
      underbrace(
        "SK"_(p i) space "SK"_(p
        r), "for AUTH"
      )
    $,
  ),
  node((3, -1), stroke: none, $g^(i r) | N_i | N_r$, name: <b>),
  edge("->"),
  node((3, 0), shape: fletcher.shapes.trapezium.with(dir: bottom), [PRF+]),
  edge("->"),
  node((3, 1), stroke: none, [KEYMAT]),
  node((4, -1), stroke: none, $g^(i r) | N_i | N_r$, name: <c>),
  edge("->"),
  node((4, 0), shape: fletcher.shapes.trapezium.with(dir: bottom), [PRF+]),
  edge("->"),
  node((4, 1), stroke: none, [SKEYSEED]),
  edge((-.5, 2), (-.5, 2.5), (2.5, 2.5), (2.5, 0), (3, 0), "->"),
  edge((-.5, 2), (-.5, 2.5), (3.65, 2.5), (3.65, 0), (4, 0), "->"),

  node((-.5, -3), width: 1pt, stroke: none, box(
    width: 8em,
    height: 2em,
    fill: colors.bg,
    text(.75em)[DH key computed from INIT DH shares],
  )),
  edge(<a>),

  node((1, -3), width: 1pt, stroke: none, box(
    width: 8em,
    height: 2em,
    fill: colors.bg,
    text(.75em)[Optional DH key from\ CREATE_CHILD_SA],
  )),
  edge(<b>),

  node((3.5, -3), width: 1pt, stroke: none, box(
    width: 8em,
    height: 2em,
    fill: colors.bg,
    text(.75em)[From INIT or later\ CREATE_CHILD_SA],
  )),
  edge(<b>, shift: .3),

  node((5, -3), width: 1pt, stroke: none, box(
    width: 8em,
    height: 2em,
    fill: colors.bg,
    text(.75em)[Freshness from\ CREATE_CHILD_SA],
  )),
  edge(<c>, corner: right),
)

An alternative to Re-Keying is just re-doing the Init/Auth sequence.

=== Algorithms

IPsec use various cryptographic algorithms (in IKEv2 negotiated (SAs)). #rfc(8247) specifies "mandatory-to-implement" algorithms for IKEv2. #rfc(8221) specifies
algorithms for AH. Various RFCS define cipher suites with the goal of
interoperability and a certain level of security, like #rfc(4308): Cryptographic
Suites for IPsec (2005).

== IPsec & NAT

In one-to-one NAT, the NAT:
- replaces source address with its public address
- only works with one client

In Port Address Translation (PAT), the NAT:
- replaces source address with its public address
- Replaces (UDP/TCP) source port with unique free port
- Relays incoming packets to the right client based on the port number.

=== Problems

AH is incompatible as IP addresses are authenticated.

In ESP:
- PAT: The payload (UDP/TCP) is encrypted and cannot be changed by the NAT
- One-to-One NAT: TCP (and UDP in IPv6) has checksums that break when swapping
  out IP

In IKE:
- Using IP addresses as an identifier (IKEv1) causes issues.
- IKE responder needs to accept packets from a non 500 port.

=== NAT-T and IPsec

#rfc(3948): UDP-Encapsulation of IPsec ESP Packets
- UDP-Header between IP-Header and ESP-Header
- Source und destination port: 4500

#align(center, diagram(
  spacing: 0pt,
  node((0, 0), [IP Hdr]),
  node((1, 0), fill: colors-l.comment, [UDP Hdr]),
  node((2, 0), fill: colors-l.purple, [ESP Hdr]),
  node((3, 0), [Payload]),
  node((4, 0), fill: colors-l.purple, [ESP Trailer]),
  node((5, 0), fill: colors-l.purple, [ICV]),
))

#rfc(4306): IKEv2 can (implementation optional)
- Detect NAT (NAT_DETECTION_SOURCE_IP and NAT_DETECTION_DESTINATION_IP in
  INIT-msg)
- Negotiate UDP-Encapsulation for IKE and ESP
- Source und dst. port: 4500, reply to arbitrary port

#align(center, diagram(
  spacing: 0pt,
  node((0, 0), [IP Hdr]),
  node((1, 0), fill: colors-l.comment, [UDP Hdr]),
  node((2, 0), fill: colors-l.purple, [Non-ESP Marker]),
  node((3, 0), fill: colors-l.purple, [IKE]),
))

= WireGuard

Wireguard is a Fast, Modern, Secure, Free, Open Source, Best, Bestest VPN
Tunnel.

== Crypto stack

Symmetric:
- ChaCha20 for symmetric encryption, authenticated with Poly1305, using #rfc(7539)'s AEAD construction
- BLAKE2s for hashing and keyed hashing, described in #rfc(7693)
- SipHash24 for hashtable keys
- HKDF for key derivation, as described in #rfc(5869)
Asymmetric:
- Curve25519 for ECDH, the public and private keys are for DH

== Setup

- Both parties generate a DH key pair.
- Exchange public keys with each other (done by an admin not the WireGuard
  protocol).
- Each party has a config file that maps the other party's public key to their
  AllowedIPs
- When connecting a handshake of two messages is exchanged to verify the
  identity of the other party

== Protocol Phases

#align(center, diagram(
  node-shape: fletcher.shapes.chevron,
  node((0, 0), [Handshake], fill: colors-l.darkblue),
  node((1, 0), [Data Packet Exchange], fill: colors-l.green),
  node((2, 0), [...], stroke: none),
  node((3, 0), [Rekeying], fill: colors-l.purple),
  node((4, 0), [Data Packet Exchange], fill: colors-l.green),
  node((5, 0), [...], stroke: none),
))

=== Connection establishment

WireGuard uses the #link("https://noiseexplorer.com/patterns/IK/", "Noise_IK")
handshake pattern of the Noise Protocol Framework
/ I (Immediate): The initiator's own static public key is transmitted
  (encrypted) inside Message 1, so the responder learns the initiator's identity
  during the handshake itself.
/ K (Known): The initiator already knows the responder's static public key
  before the handshake begins, because both sides configured each other's public
  keys out-of-band as part of setup.

=== First Handshake Message

Initiator sends a message to the responder with:
/ Ephemeral (public key): Initiator's one-time key for this session, in
  plaintext.
/ Encrypted Static (public key): Initiator’s long-term static public key,
  encrypted under a combination of the initiator’s ephemeral key and the
  responder’s pre-known static public key.
/ Encrypted Timestamp (TAI64N): 12 Byte, for replay protection

=== Second Handshake Message

Responder sends a message to the responder, after processing the first message,
with:
/ Ephemeral (public key): Responder's one-time key for this session, in
  plaintext.
/ Encrypted Empty (payload): Proof of key possession $->$ Encrypting an empty
  payload forces the responder to demonstrate it has correctly derived the same
  session key material as the initiator, without transmitting any additional
  identifying information.

=== Key Derivation

Conceptually a combination of DH and KDF as in IKE, but the overall design
simpler than IKE.
- Long-term keys are used for authentication
- Ephemeral keys provide forward secrecy

/ Encryption: One key for each direction of communication
/ Post-quantum: Add pre-shared key into the mix

== IKEv2/IPsec vs WireGuard

#table(
  columns: 3,
  table-header([Aspect], [IKEv2/IPSEC], [WireGuard]),
  [Connectivity],
  [Connection-oriented],

  [Connectionless], [On Top Of], [IP (alt. UPD)],
  [UDP], [Configuration Complexity], [Medium],
  [Low (static keys)], [Configuration Possibilities], [Wide],
  [Limited], [Speed], [Fast],
  [Generally faster], [Quantum Resistance], [Yes (Right Config)],
  [Yes (with PSK enabled)],
  [Which one to pick?],
  [Frequent Mobile Roaming, Enterprise and Legacy Hardware, Regulatory
    Compliance],

  [High-Performance Streaming and Gaming, Simple DIY and Self-Hosted VPNs,
    Resource-Constrained Hardware],
)

= DNSSEC

== Dan Kaminsky DNS Vulnerability (cache poisoning)

+ Bad guy sends a DNS query to the victim nameserver for the hostname it wishes
  to hijack
+ Knowing that the victim will shortly be asking ns1.bankofsteve.com (as
  directed from the root/GTLD servers) for an IP address, the bad guy starts
  flooding the victim with forged DNS reply packets. All purport to be from
  ns1.bankofsteve.com, but include the answer with the IP of badguy's fraudulent
  webserver
+ Root/GTLD servers provide referral to ns1.bankofsteve.com
+ Victim nameserver asks ns1.bankofsteve.com for the IP address of
  www.bankofsteve.com, and it uses query ID 1001 (one higher than the previous
  query)
+ The real nameserver provides a legitimate response to this query, with
  QID=1001. But if the bad guy has successfully matched the query ID in the step
  2) flood, this legal reply arrives too late and is ignored
+ With the bogus IP address (of the bad guy's webserver) in cache it provides
  this poisoned answer to the requesting DNS client
+ Future DNS clients asking for www.bankofsteve.com will receive the same
  fraudulent answer

== DNS Security Extensions (DNSSEC)

#rfc(4033), #rfc(4034), #rfc(4035)

Provides *end-to-end protection through the use of digital signatures* that are
created by responding zone administrators and verified by a recipient's resolver
software.

*Avoids the need to trust intermediate name servers and resolvers* that cache or
route the DNS records originating from the responding zone administrator before
they reach the source of the query.

Consists of a set of *new resource record types and modifications to the
existing DNS protocol*.

=== RRsets

Group all the records with the same *type* and the same *name* into a _resource
record set_ (#highlight(fill: colors-l.comment)[RRset]). The full RRset gets
digitally signed and not the individual DNS records .

#{
  let node = node.with(fill: colors.bg)
  align(center, diagram(
    node((0, 0), [AAAA]),
    node((1, 0), [AAAA]),
    node((2, 0), [AAAA]),
    node(enclose: ((0, 0), (2, 0)), fill: colors-l.comment),
    node(enclose: ((0, 0), (2, 0)), shape: fletcher.shapes.brace.with(
      sep: 2pt,
      label: [RRset],
    )),

    node((4, 0), [MX]),
    node((5, 0), [MX]),
    node((6, 0), [MX]),
    node((7, 0), [MX]),
    node(enclose: ((4, 0), (7, 0)), fill: colors-l.comment),
    node(enclose: ((4, 0), (7, 0)), shape: fletcher.shapes.brace.with(
      sep: 2pt,
      label: [RRset],
    )),
  ))
}

=== Zone Signing Keys (ZSK)

Each zone in DNSSEC has a zone-signing key pair (#highlight(fill: colors-l.darkblue)[ZSK])
- The private key digitally signs each RRset in the zone
- The public key portion verifies the signature

A zone operator creates digital signatures (RRSIG) for each RRset using the
private ZSK. The RRSIG is stored in the name server as a RRSIG record.

The zone operator also needs to make their public ZSK available by adding it to
the name server in a DNSKEY record.

=== Validation

When a DNSSEC resolver requests a particular record type (e.g., AAAA), the name
server also returns the corresponding RRSIG and DNSKEY records. The resolver can
validate the response with the RRset, RRSIG, and public ZSK.

=== Key Signing Keys (KSK)

In addition to a zone-signing key, DNSSEC name servers also have a key-signing
key (#highlight(fill: colors-l.purple)[KSK]). The KSK validates the DNSKEY
records in exactly the same way as our ZSK secured our RRsets. The name server
publishes the public KSK in another DNSKEY record.

#todo[for rotating keys]

=== Overview

#{
  let node = node.with(width: 8em, height: 3em)
  show raw: box.with(fill: colors.comment, outset: .25em)
  align(center, diagram(
    spacing: (4em, 1em),
    node((0, 1), [`RRset`\ DNSKEY], fill: colors-l.comment),
    edge((1, 2), "-|>"),
    node((0, 2), [`RRSIG`\ RRSIG], fill: colors-l.purple),
    edge((1, 2), "-|>"),
    node((0, 3), [`DNSKEY`\ Public KSK], fill: colors-l.purple),
    edge((1, 2), "-|>"),

    node((1, 0), [`RRset`\ AAAA], fill: colors-l.comment),
    edge((2, 1), "-|>"),
    node((1, 1), [`RRSIG`\ RRSIG], fill: colors-l.darkblue),
    edge((2, 1), "-|>"),
    node((1, 2), [`DNSKEY`\ Public ZSK], fill: colors-l.darkblue),
    edge((2, 1), "-|>"),

    node((2, 1), [Verified RRset], fill: colors-l.green),
  ))
}

=== Resource Records

==== DNS Public Key (DNSKEY)

The DNS Public Key used to sign the RRsets of a zone
#{
  show "256": highlight.with(fill: colors-l.darkblue)
  show "257": highlight.with(fill: colors-l.purple)
  show "13": highlight.with(fill: colors-l.green)
  ```
  switch.ch.		23248	IN	DNSKEY	256 3 13
                jVcj6ASFVqqUcjqtEjUG38+WVvbplnyelv9VBrSck5F5jzeionSDfn1F
                vreNQh37pLNpR2wlV+yrsLcpbM7qYQ==
  switch.ch.		23248	IN	DNSKEY	257 3 13
                75SbTSctA8tgapqpGQSk8wpDl/ngvY4av6XJ/79ABB1cd1AxTNZDhl8y
                +8h0j8+TPmfwGD2CLvqnMQCsjyvmwQ==
  ```
}

Flags field
- #highlight(fill: colors-l.darkblue)[256] $->$ Zone Signing Key (ZSK)
- #highlight(fill: colors-l.purple)[257] $->$ Key Signing Key (KSK) with secure
  entry point (SEP) flag set
Algorithm field
- 5 $->$ SHA-1 with RSA
- 8 $->$ SHA-256 with RSA
- 10 $->$ SHA-512 with RSA
- #highlight(fill: colors-l.green)[13] $->$ SHA-256 with ECDSA
- 14 $->$ SHA-384 with ECDSA

==== Resource Record Signature (RRSIG)

Contains a public key signature over a resource record set.

#{
  show "20261107122148": highlight.with(fill: colors-l.green)
  show "20260922112148": highlight.with(fill: colors-l.green)
  show "26104": highlight.with(fill: colors-l.darkblue)
  ```
  switch.ch.		22738	IN	RRSIG	DNSKEY 13 2 86400
                20261107122148 20260922112148 26104 switch.ch.
                UoCt+fO0/Xs8j9SeKOqol1rTociNYnbhJDF1Up2bWLimYNEaV/x682Pt
                Iih9nNxTqXNjnRwY1U6Cv2s+T8NWkQ==
  ```
}

#highlight(fill: colors-l.green)[Signature Expiration and Inception Fields]: The
signature is not valid before Inception and after Expiration date.

#highlight(fill: colors-l.darkblue)[Key Tag Field]: Contains the key tag of the
key which signed the RRset.

==== Delegation Signer Records (DS)

DNSSEC introduces a delegation signer (DS) record to allow the transfer of trust
from a parent zone to a child zone. A zone operator hashes the DNSKEY record
containing the public KSK and gives it to the parent zone to publish as a DS
record.

#{
  show "KSK": highlight.with(fill: colors-l.purple)
  align(center, diagram(
    spacing: (2em, 1em),
    node(enclose: ((0, 0), (0.5, -1), (1, 0)), fill: colors-l.red),
    node((0.5, -1), [Root\ server zone], stroke: none),
    node((0, 0), [`DNSKEY`\ Public KSK]),
    node((1, 0), [`DS`\ Hashed KSK], fill: colors-l.orange),
    edge((3, 0), "-|>"),
    node(enclose: ((3, 0), (3.5, -1), (4, 0)), fill: colors-l.orange),
    node((3.5, -1), [TLD\ server zone], stroke: none),
    node((3, 0), [`DNSKEY`\ Public KSK]),
    node((4, 0), [`DS`\ Hashed KSK], fill: colors-l.yellow),
    edge((6, 0), "-|>"),
    node(enclose: ((6, 0), (6, -1)), fill: colors-l.yellow),
    node((6, -1), [Authoritative\ server zone], stroke: none),
    node((6, 0), [`DNSKEY`\ Public KSK]),
  ))
}

Every time a resolver is referred to a child zone, the parent zone also provides
a DS record. This DS record is how resolvers know that the child zone is
DNSSEC-enabled.

To check the validity of the child zone's public KSK, the resolver hashes it and
compares it to the DS record from the parent. If they match, the resolver can
assume that the public KSK hasn't been tampered with, which means it can trust
all of the records in the child zone.

This is how a chain of trust is established in DNSSEC.

=== Denial of existence

If you ask DNS for the IP address of a domain that doesn't exist, it returns an
empty answer This is a problem if you want to authenticate the response, since
there's no message to sign. DNSSEC fixes this by adding the NSEC and NSEC3
record types.

==== Next Owner Name (NSEC)

#[
  #show "nsec3.switch.ch": highlight.with(fill: colors-l.green)
  #show "25876": highlight.with(fill: colors-l.darkblue)
  #show "ns2.switch.ch": highlight.with(fill: colors-l.darkblue)
  ```
  ns2.switch.ch. 179 IN NSEC  nsec3.switch.ch.
                 A PTR AAAA RRSIG NSEC
  ns2.switch.ch. 179 IN RRSIG NSEC 13 3 180
                 20161112201311 20161021040550 25876 switch.ch.
                 3mDDwKXFtgeJSUBe0WEvtVhwwjO2MPxa
                 2KONRTGz6/24+v0qB0PMrKsaQVtK26Ls
                 1Vmk/hbQCorRcIByLrglzQ==
  ```

  Proof that there is no name between ns2.switch.ch. and nsec3.switch.ch.
]

#tr[Allows enumeration of complete zone data.]

==== Next Owner Name in Hashed Order (NSEC3)

#[
  #show "h9p7u7tr2u91d0v0ljs9l1gidnp90u3h.org": highlight.with(
    fill: colors-l.darkblue,
  )
  #show "h9rsfb7fpf2l8hg35cmpc765tdk23rp6": highlight.with(fill: colors-l.green)
  #show "???.org": highlight.with(fill: colors-l.green)
  ```
  h9p7u7tr2u91d0v0ljs9l1gidnp90u3h.org. 691 IN NSEC3
                 1 1 1 d399eaab
  h9rsfb7fpf2l8hg35cmpc765tdk23rp6
                 NS SOA RRSIG DNSKEY NSEC3PARAM ; flags: optout
  h9p7u7tr2u91d0v0ljs9l1gidnp90u3h.org. 691 IN RRSIG NSEC3 7 2
                 86400 20091202211702 20091118201702 5273 org.
                 a+CC37hRM7yCFBaZn2SeRgY9h247GXptCuBYf45TwaoR
                 xvBwTAXPT+UwZ/4hxwc2v7AR7ZZ8UOMiNJvYsl59eFW8
                 Xtgws4/Aih0fJ2/O8yUHwI695fRf9PrpxXEpqzStjSZP
                 5arJ1oldDAHcnxgLqdAMW6wnK1FNrslfJblJlmU=
  ```
  Proof that there is no name between #highlight(fill: colors-l.darkblue, [org]). and ???.org.
]

#tg[Does not allow straight enumeration of zone data.]

=== DNS-Based Authentication of Named Entities (DANE)

Through DANE the browser can check the TLSA record for a public fingerprint of a
certificate that the user has marked as safe.

DANE, defined in #rfc(6698), is a protocol to allow X.509 certificates, commonly
used for Transport Layer Security (TLS), to be bound to DNS names using DNSSEC,
as a means to authenticate TLS client and server entities without a certificate
authority (CA). The purpose of DANE is to replace reliance on the security of
the CA system with reliance on the security provided by DNSSEC. It defines a new
DNS record type, TLSA, that can be used for a secure method of authenticating
SSL/TLS certificates.

The TLSA RRs used by DANE store hashes of entire certificates or the public
key (subject- PublicKeyInfo) or their complete encoding. There are four ways
of establishing trust in the server certificate, which were given new acronyms
with #rfc(7218):
- A CA certificate is referenced which must appear in the normally verified
  chain of trust ("CA constraint" or PKIX-TA).
- Reference the end entity certificate of the server whose chain of trust is
  otherwise normally verified ("service certificate constraint" or PKIX-EE).
- The trust anchor (CA) is referenced, which does not have to be known to the
  client beforehand - this also works for self-signed CAs ("trust anchor
  assertion" or DANE-TA).
- You reference the certificate of the server whose trust chain is not
  checked. This works with self-signed certificates ("domain-issued
  certificate" or DANE-EE). The names in the certificate do not even have to
  match the host name.

Since this in combination with the type of reference (certificate or PK) and
the data to be transmitted (complete, SHA-256 or SHA-512 hash) results in 24
possible configurations, only certain combinations were recommended for use by
#rfc(7671). This should simplify the implementation of clients and deployment
as well.

A client locates TLSA RRs by the name `_<port>._<proto>.<domain>`, where
`<proto>` is the transport protocol (tcp, udp, etc.) and `<port>` represents
the port used (e.g. 443 for HTTPS).

#frame(
  (
    "Cert. Usage": (
      size: 8,
      desc: [
        `0` = CA Certificate Constraint \
        `1` = Server Certificate Constraint \
        `2` = Trust Anchor Assertion for Private CA \
        `3` = Domain Issued Certificate (self-signed)
      ],
    ),
    "Selector": (
      size: 8,
      desc: [
        `0` = Full Certificate \
        `1` = Public Key Info (Public Key plus Key Type Information)
      ],
    ),
    "Matching Type": (
      size: 8,
      desc: [
        `0` = Exact Match on Selected Content \
        `1` = SHA-256 Hash of Selected Content \
        `2` = SHA-512 Hash of Selected Content
      ],
    ),
    "": 8,
  ),
  (
    "Certificate Association Data": 32,
  ),
)

=== Verifying Server and CA Certificates

#let certnode = (..args, label: none) => node(
  ..args,
  shape: cert.with(label: label),
  width: 2em,
  height: 2em,
)
#{
  let node = node.with(width: 10em)
  align(center, diagram(
    spacing: (3em, 2em),
    node((1, 1.5), [OR], stroke: none, width: 2em),
    node((2, 0), stroke: none, [DNS Server\ example.com]),
    dkeynode((.8, 0), label: [private key]),
    node((0, 0), stroke: none, [TLS Server\ www.example.com]),
    edge(),
    node((0, 1), [www.example.com]),
    edge((0, 1.7), "-|>"),
    edge((2, 1), "-|>", label: [check server\ certificate]),
    certnode((.5, 1.3), label: [Kool CA]),
    node((0, 1.7), stroke: none, [TLS Client]),
    node((0, 2), [Kool CA]),
    edge((2, 2), "-|>", label: [check CA\ certificate]),
    certnode((.5, 2.3), label: [Kool CA]),

    node(
      (2, 1),
      width: 16em,
      [www.example.com. TLSA 1 0 1\ #box(stroke: 1pt, inset: .25em)[SHA-256 Hash]],
    ),
    certnode((2.7, 1.3), label: [ZSK]),
    node(
      (2, 2),
      width: 16em,
      [www.example.com. TLSA 0 0 2\ #box(stroke: 1pt, inset: .25em)[SHA-256 Hash]],
    ),
    certnode((2.7, 2.3), label: [ZSK]),
  ))
}

=== Getting CA Certificate or Public Key

#{
  let node = node.with(width: 10em)
  align(center, diagram(
    spacing: (3em, 2em),
    node((2, 0), stroke: none, [DNS Server\ example.com]),
    dkeynode((.8, 0), label: [private key]),
    node((0, 0), stroke: none, [TLS Server\ www.example.com]),
    edge(),
    node((0, 1), [www.example.com]),
    edge("-|>"),
    node((0, 2.5), stroke: none, [TLS Client]),
    certnode((.5, 1.3), label: [Example CA]),

    node(
      (2, 2),
      width: 16em,
      [www.example.com. TLSA 2 0 0\ #box(stroke: 1pt, inset: .25em, width: 6em)[
          Example CA #v(1em)
        ]],
    ),
    edge((0.3, 2), "-|>", [get CA\ certificate], shift: .2),
    certnode((2, 2.3), label: [Example CA]),
    certnode((2.7, 2.3), label: [ZSK]),
    node(
      (2, 3),
      width: 16em,
      [www.example.com. TLSA 2 1 0\ #box(stroke: 1pt, inset: .25em, width: 6em, height: 2em)[
        ]],
    ),
    edge((0.3, 3), "-|>", [get CA\ public key], shift: -.1),
    certnode((2.7, 3.4), label: [ZSK]),
    dkeynode((2, 3.15)),

    node((.8, 2.5), [OR], stroke: none, width: 2em),
  ))
}

=== Verifying Self-Signed Server Certificates

#{
  let node = node.with(width: 10em)
  align(center, diagram(
    spacing: (3em, 2em),
    node((2, 0), stroke: none, [DNS Server\ example.com]),
    dkeynode((.8, 0), label: [private key]),
    node((0, 0), stroke: none, [TLS Server\ www.example.com]),
    edge(),
    node((0, 1), [www.example.com]),
    edge((0, 1.7), "-|>"),
    edge((2, 1), "-|>", label: [check server\ certificate]),
    certnode((.5, 1.3), label: [Self]),
    node((0, 1.7), stroke: none, [TLS Client]),

    node(
      (2, 1),
      width: 16em,
      [www.example.com. TLSA 3 0 1\ #box(stroke: 1pt, inset: .25em)[SHA-256 Hash]],
    ),
    certnode((2.7, 1.3), label: [ZSK]),
  ))
}

=== Verifying Raw RSA Keys

#{
  let node = node.with(width: 10em)
  align(center, diagram(
    spacing: (3em, 2em),
    node((2, 0), stroke: none, [DNS Server\ example.com]),
    dkeynode((.8, 0), label: [private key]),
    node((0, 0), stroke: none, [TLS Server\ www.example.com]),
    edge(),
    dkeynode((0, 1)),
    edge((0, 1.7), "-|>"),
    edge((2, 1), "-|>", label: [check server\ public key]),
    node((0, 1.7), stroke: none, [TLS Client]),

    node(
      (2, 1),
      width: 16em,
      [www.example.com. TLSA 3 1 1\ #box(stroke: 1pt, inset: .25em)[SHA-256 Hash]],
    ),
    certnode((2.7, 1.3), label: [ZSK]),
  ))
}


=== Getting Server Certificate or Public Key

#{
  let node = node.with(width: 10em)
  align(center, diagram(
    spacing: (3em, 2em),
    node((2, 0), stroke: none, [DNS Server\ example.com]),
    dkeynode((.8, 0), label: [private key]),
    node((0, 0), stroke: none, [TLS Server\ www.example.com]),
    edge("-|>"),
    node((0, 2.5), stroke: none, [TLS Client]),

    node(
      (2, 2),
      width: 16em,
      [www.example.com. TLSA 3 0 0\ #box(stroke: 1pt, inset: .25em, width: 10em)[
          www.example.com #v(1em)
        ]],
    ),
    edge((0.3, 2), "-|>", [get Server\ certificate], shift: .2),
    certnode((2, 2.3), label: [Self]),
    certnode((2.7, 2.3), label: [ZSK]),
    node(
      (2, 3),
      width: 16em,
      [www.example.com. TLSA 3 1 0\ #box(stroke: 1pt, inset: .25em, width: 10em, height: 2em)[
        ]],
    ),
    edge((0.3, 3), "-|>", [get Server\ public key], shift: -.1),
    certnode((2.7, 3.4), label: [ZSK]),
    dkeynode((2, 3.15)),

    node((.8, 2.5), [OR], stroke: none, width: 2em),
  ))
}

=== Deployment

DNSSEC's adoption isn't too wide-spread at the moment. :(

=== Root zone signing key

The root DNS zone has no parent, so how can we trust the integrity and
authenticity of its information?

That's the purpose of the Root Signing Ceremony - a rigorous procedure around
signing the root DNS zone's public keying information. The private signing key
used in this process is quite literally the key to the entire DNSSEC-protected
Internet. (I don't see any problem there...)

There are two geographically distinct locations that safeguard the root
key-signing key: El Segundo, CA and Culpeper, VA. Both are secure facilities,
and they contain redundant copies of the key.

= Network Access Control (NAC)

Network Access Control is an umbrella term for managing access to a network:
- Users logging into the network are authenticated and determined what data they
  can access and actions they can perform
- The health of the user's computer or mobile device is checked. E.g. It can
  then be put into the isolation network if the device misses updates and can
  fetch them there

It provides an authentic channel on the data link layer. Auth doesn't happen at
authenticator (enforcement point) but at server.

#{
  let node = node.with(width: 4em, height: 5em)
  align(center, diagram(
    node-stroke: colors.darkblue,
    spacing: (6em, 6em),

    node((0, 0), shape: monitor.with(label: [NAC Client])),
    edge(label: to[block]),
    node(
      (1, 0),
      shape: switch.with(label: align(center)[NAC Policy\ Enforcement Point]),
      name: <nacpep>,
    ),
    edge(<nacsrv>, <nacpep>, label: tg[allow]),
    node((2, 0), shape: server.with(label: "NAC Server"), name: <nacsrv>),
    edge(),
    node((3, 0), shape: server.with(label: "Policy Manager")),
    node((1, 1), shape: server, name: <srv>),
    edge(<srv>, <nacpep>, label: tr[isolate]),

    node(enclose: ((2, 0), (3, 0), (2, .5)), shape: cloud, inset: 4em),
    node((2.5, -0.25), box(width: 8em, tg[Corporate\ Network]), stroke: none),
    node(enclose: ((1, 1), (0, 1.75), (1.5, 1)), shape: cloud),
    node((0.5, 1.25), box(width: 8em, tr[Isolation\ Network]), stroke: none),
  ))
}

There are many network access enforcement methods, the common ones include:
- Layer 2: IEEE 802.1X (switches and WLAN access points)
- Layer 2: Virtual local area networks (VLAN)
- Layer 3: VPN (IKEv2)
- Layer 4: VPN proprietary over TLS
- Firewalls
- DHCP management

== Port-Based Network Access Control - IEEE 802.1X

/ EAP: Extensible Authentication Protocol
/ EAPOL: EAP over LAN
/ #tp[MSK]: EAP Master Session Key
/ PAE: Port Access Entity. 802.1X Supplicants and Authenticators are both PAEs
#{
  let node = node.with(width: 4em, height: 5em)
  align(center, diagram(
    node-stroke: colors.darkblue,
    spacing: (10em, 6em),

    node(
      (-.5, -.5),
      shape: user.with(
        fill: colors.green,
        stroke: colors-l.green,
        label: tg[1. User\ Credentials],
      ),
      height: 3em,
      width: 3em,
    ),
    node(
      (2, -.5),
      shape: user.with(
        fill: colors.green,
        stroke: colors-l.green,
      ),
      height: 3em,
      width: 3em,
    ),

    pkeynode((0, -.5), label: tp[2. MSK]),
    pkeynode((1, -.5)),

    node((0, 0), shape: monitor.with(label: [802.1X Supplicant])),
    edge("<|-|>", label: [EAPOL]),
    node((1, 0), shape: switch.with(label: align(center)[802.1X
      Authenticator])),
    edge("<|-|>", label: [EAP RADIUS]),
    node((2, 0), shape: server.with(label: [802.1X Authentication Server])),
  ))
}
#tp[MSK] is established between supplicant and authenticator after successful
#tg[authentication].

/ Authentication Server: The device that handles authentication, authorization,
  and accounting (AAA) services on a network. User accounts are created and
  stored; privileges and policies are applied.
/ Authenticator: The network device that is attempted to be accessed, e.g.
  wireless router/access point or a network switch. It has no idea of what EAP
  type is in use, or if the user's credentials are valid. It simply takes the
  unmodified EAP frame and encapsulates it within the RADIUS packet sent to the
  authentication server and authorizes the port if the authentication server
  tells it to.
/ Supplicant: The client device, such as a smartphone or laptop computer, that
  wants to access the network.

The actual EAP identity exchange and authentication is occurring between the
supplicant and the authentication server.

=== Authentication

The authentication can be initiated by either authenticator or supplicant:
/ Authenticator: If the link state changes from down to up or periodically as
  long as the port remains up and unauthenticated. The switch sends an
  EAP-request/identity frame to the endpoint to request its identity
/ Supplicant: Triggers the authenticator to request an identity by sending an
  `EAPoL_Start` message at any time.

== Extensible Authentication Protocol (EAP)

#rfc(3748), #rfc(5247)

EAP Provides a protocol to encapsulate different authentication methods.

=== Native mode

#{
  let node = node.with(width: 4em, height: 5em)
  align(center, diagram(
    node-stroke: colors.darkblue,
    spacing: (10em, 1em),

    node(
      enclose: ((1.1, -1), (1.9, -1)),
      fill: colors-l.red,
      stroke: colors.red,
      height: 3em,
    ),
    node(
      enclose: ((0, -1), (2, -1)),
      [EAP Authentication],
      fill: colors-l.green,
      stroke: colors.green,
      height: 2em,
    ),
    node((1.5, -.5), tr[RADIUS], width: 8em, stroke: none),

    node((0, 0), shape: monitor.with(label: [Supplicant])),
    edge("<|-|>"),
    node((1, 0), shape: switch.with(label: align(
      center,
    )[Authenticator])),
    edge("<|-|>"),
    node((2, 0), shape: server.with(label: [Authentication Server])),
  ))
}

/ EAP-MD5: Uses the MD5 message-digest algorithm to hide the credentials in a
  hash. It does not have a mechanism for mutual authentication. That means the
  server validates the client, but the client does not authenticate the server.
/ EAP-TLS: Uses TLS to provide the secure identity transaction through X.509
  certificates, which provide strong authentication. It's an open IETF standard.
  Authentication occurs automatically, with no intervention by user, there's no
  dependency on user password. Autonomous enrollment benefits from this (IoT
  devices can each have their certificate instead of username/password)

=== Tunneled mode

#{
  let node = node.with(width: 4em, height: 5em)
  align(center, diagram(
    node-stroke: colors.darkblue,
    spacing: (10em, 1em),

    node(
      enclose: ((1.1, -1), (1.9, -1)),
      fill: colors-l.red,
      stroke: colors.red,
      height: 4em,
    ),
    node(
      enclose: ((.05, -1), (1.95, -1)),
      [EAP Authentication],
      fill: colors-l.purple,
      stroke: colors.purple,
      height: 3em,
    ),
    node(
      enclose: ((0, -1), (2, -1)),
      [EAP Authentication],
      fill: colors-l.green,
      stroke: colors.green,
      height: 2em,
    ),
    node((1.5, -.5), tr[RADIUS], width: 8em, stroke: none),
    node((.5, -.5), tp[TLS Outer Tunnel], width: 10em, stroke: none),

    node((0, 0), shape: monitor.with(label: [Supplicant])),
    edge("<|-|>"),
    node((1, 0), shape: switch.with(label: align(
      center,
    )[Authenticator])),
    edge("<|-|>"),
    node((2, 0), shape: server.with(label: [Authentication Server])),
  ))
}

Whereas the native EAP types send their credentials immediately, tunneled EAP
types form an encrypted tunnel first and then transmit the credentials with
native EAP within that tunnel.

With tunneled EAP types, there is a concept of inner and outer identities:

/ Inner identity: is the user or device's actual identity credentials sent with
  the native EAP protocol.
/ Outer identity: is typically set to "anonymous". It's the identity that is
  used between the supplicant and the authentication server for the initial TLS
  tunnel setup.

Cisco ISE is able to read that outer identity and use it to help make identity
store selection decisions. Most supplicants (except e.g. Android) will hide this
option from the end user, and only administrators see the outer identity.

==== Protected EAP (PEAP)

Forms an encrypted TLS tunnel between the client and server, using the X.509
certificate on the server. After the tunnel has been formed, PEAP uses one of
the following EAP types as an inner method for authenticating the client using
EAP within the outer tunnel.
/ MSCHAPv2: is the most common inner method, as it allows for simple
  transmission of username and password, or even computer name and computer
  password, to the RADIUS server. (Microslop Challenge Handshake Authentication
  Protocol Version 2)
/ PEAP: is capable of using EAP-TLS as an inner method but it is rarely used.

==== Flexible Authentication via Secure Tunneling (EAP-FAST)

Created by Cisco Systems as an alternative to PEAP to allow for faster
re-authentications and support faster wireless roaming. FAST forms a TLS outer
tunnel and then transmits the client credentials within this TLS tunnel. It has
the ability to use Protected Access Credentials (PACs). A PAC can be thought of
like a secure "cookie", stored locally on the host as "proof" of a successful
authentication.
/ EAP-MSCHAPv2: is the most common inner method.
/ EAP-TLS: EAP-FAST is capable of using it as an inner method. This has become
  quite popular with EAP-Chaining (Authenticating Computer and User).


#{
  [Step 1: Key established between supplicant and Authentication Server]
  let node = node.with(width: 4em, height: 5em)
  align(center, diagram(
    node-stroke: colors.darkblue,
    spacing: (10em, 1em),

    node(
      enclose: ((1.1, -1), (1.9, -1)),
      fill: colors-l.red,
      stroke: colors.red,
      height: 4em,
    ),
    node(
      enclose: ((.05, -1), (1.95, -1)),
      [EAP Authentication],
      fill: colors-l.purple,
      stroke: colors.purple,
      height: 3em,
    ),
    node(
      enclose: ((0, -1), (2, -1)),
      [EAP Authentication],
      fill: colors-l.green,
      stroke: colors.green,
      height: 2em,
    ),
    pkeynode((-.25, -1)),
    pkeynode((2.25, -1)),
    node((1.5, -.5), tr[RADIUS], width: 8em, stroke: none),
    node((.5, -.5), tp[TLS Outer Tunnel], width: 10em, stroke: none),

    node((0, 0), shape: monitor.with(label: [Supplicant])),
    edge("<|-|>"),
    node((1, 0), shape: switch.with(label: align(
      center,
    )[Authenticator])),
    edge("<|-|>"),
    node((2, 0), shape: server.with(label: [Authentication Server])),
  ))

  [
    But with TLS the authenticator can't see the key, so:

    Step 2: Authentication Server sends key to Authenticator
  ]

  align(center, diagram(
    node-stroke: colors.darkblue,
    spacing: (10em, 1em),

    pkeynode((0, -1)),
    pkeynode((2, -1)),
    edge("-|>"),
    pkeynode((1, -1)),

    node((0, 0), shape: monitor.with(label: [Supplicant])),
    edge("<|-|>"),
    node((1, 0), shape: switch.with(label: align(
      center,
    )[Authenticator])),
    edge("<|-|>"),
    node((2, 0), shape: server.with(label: [Authentication Server])),
  ))
}

== Secure Device Identity (DevID) - IEEE 802.1AR-2018

/ DevID: Secure Device Identifier
/ IDevID: Initial Device Identifier \
  Created during manufacturing and cannot be modified Either reaches end of
  lifetime (certificate) or can be disabled
/ LDevID: Local Device Identifier \
  One or several may be created by network administrator
/ DevID Module: Hardware module which stores the DevID secrets, credentials and
  the entire credential chain up to the root certificate. It contains a strong
  RNG and Implements Asymmetric Algorithms (2048 bit RSA and/or 256 bit ECDSA)
  as well as a SHA-256 Hash Function.

A DevID is cryptographically bound to a device and supports authentication of
the device's identity. An IDevID provided by the supplier of a device can be
supplemented by LDevIDs facilitating enrollment (provisioning of authentication
and authorization credentials) by local network administrators.

=== Use of DevIDs

/ EAP-TLS Authentication: Device authentication can be based on its DevID
  certificate.
/ Consumer Devices: Similar but more secure than access control based on a MAC
  address list which can easily be spoofed. A switch, router or access point can
  allow access based on a registered commonName (CN), serialNumber (SN) or a
  subjectAltName contained in the DevID certificate.
/ Enterprise Devices:
  Similar to the consumer device use case but the DevID is usually registered
  with a central AAA server (white-listing).
/ DevID Module based on Trusted Platform Module (TPM):
  Each TPM has a unique non-erasable Endorsement Key (EK) to which DevID secrets
  and credentials can be bound.

== Media Acccess Layer Security (MACsec) - IEEE 802.1AE

A network security standard that operates at the medium access control layer and
defines connectionless data confidentiality and integrity for media access
independent protocols.

#{
  show "SecY": text.with(fill: colors.black)
  let node = node.with(width: 4em, height: 5em)
  align(center, diagram(
    spacing: (2em, 2em),
    node(
      enclose: ((0, 0), (0, 1.5), (2, 0)),
      shape: fletcher.shapes.ellipse,
      stroke: colors.green + 2pt,
    ),
    gkeynode((-1, 0), label: tg[CAK]),
    gkeynode((-1, 1.5), label: tg[CAK]),
    gkeynode((3, 0), label: tg[CAK]),
    node((.7, -.7), text(size: 1.5em, tg[CA#sub[ABC]]), stroke: none),
    node((0, 0), shape: monitor.with(label: align(center)[A\ SecY])),
    node((2, 0), shape: monitor.with(label: align(center)[B\ SecY])),
    node((0, 1.5), shape: monitor.with(label: align(center)[C\ SecY])),
    node((2, 2.5), shape: monitor.with(label: align(center)[D])),

    edge((0, 0), (1, .5), "-|>", label: [SC#sub[A]]),
    edge((2, 0), (1, .5), "<|-"),
    edge((0, 1.5), (1, .45), "<|-"),

    edge(shift: (.1, 0), (0, 0), (1, .4), "<|-", stroke: colors.darkblue),
    edge(
      shift: (-.1, 0),
      (2, 0),
      (1, .4),
      "-|>",
      label: td[SC#sub[B]],
      label-side: right,
      label-sep: -2pt,
      stroke: colors.darkblue,
    ),
    edge(shift: (.1, 0), (0, 1.5), (1, .35), "<|-", stroke: colors.darkblue),

    edge(shift: (-.1, 0), (0, 0), (1, .6), "<|-", stroke: colors.purple),
    edge(shift: (.1, 0), (2, 0), (1, .6), "<|-", stroke: colors.purple),
    edge(
      shift: (-.1, 0),
      (0, 1.5),
      (1, .55),
      "-|>",
      label: tp[SC#sub[C]],
      label-side: right,
      label-sep: -4pt,
      stroke: colors.purple,
    ),
  ))
}

D should not get any messages

/ CA: Connectivity Association, the "in group" which should be able to read the
  messages
/ SecY: MAC Security Entity
/ CAK: CA Key, shared between the MAC Security Entities in a CA
/ SC: Secure Channel, from one party to all the others. 3 entities = 3 channels.
/ SA: Secure Association, like in IPSec IKE

Each SC comprises a succession of SAs each with a different SAK (SA Key) (for
rekeying).

#todo[
  two-station: eg client and switch, secure association

  frame format: everything is encrypted
]

=== SC and SA Identifiers

#{
  set text(font: code-font, size: .9em)
  align(center, diagram(
    spacing: (0pt, 1em),
    edge((-1, 2), (3, 2), "<->", label: "SCI"),
    edge((-1, 4), (1.8, 4), "<->", label: "SAI"),
    node((0, 1), height: 3em, width: 40em)[System Identifier],
    node((1, 1), height: 3em, width: 8em)[Port\ Identifier],
    node((2, 1), height: 3em, width: 2em),
    edge("<|-"),
    node((1.2, 0), width: 2em, stroke: none, box(
      width: 20em,
      [Association Number],
    )),
  ))
}

/ SCI: Secure Channel Identifier
/ SAI: Secure Association Identifier
/ System Identifier: MAC address of sender
/ Port Identifier: Allows for multiple channels

The Association Number (2 bits) allows the overlapping rekeying of the Secure
Association during which two different SAKs co-exist.

=== Frame Format

#{
  set text(font: code-font, size: .9em)
  align(center, diagram(
    spacing: (0pt, 1em),
    edge((-1, 3), (1.2, 3), "<->", label: [MAC\ Addr]),
    edge((1.2, 3), (4.8, 3), "<->", label: "MPDU"),
    edge((-1, -2), (4.8, -2), "<->", label: [Authenticity]),
    edge((2.35, 0), (3.65, 0), "<->", label: [Encryption]),
    node((0, 1), height: 3em, width: .9 * 3em)[DA],
    node((1, 1), height: 3em, width: .9 * 3em)[SA],
    node((2, 1), height: 3em, width: .9 * 12em)[SecTag],
    node((3, 1), height: 3em, width: .9 * 24em)[Secure Data],
    node((4, 1), height: 3em, width: .9 * 12em)[ICV],
    node((5, 1), height: 3em, width: .9 * 3em)[FCS],
  ))
}
/ MSDU: MAC Service Data Unit
/ MPDU: MACsec Protocol Data Unit
/ ICV: Integrity Check Value

==== Security Tag (SecTag)

#frame(
  unit: "bytes",
  (
    "0x88E5": (size: 2, desc: [MACsec Ethertype is 0x88E5]),
    "TCI": (size: .5, desc: [TAG Control information]),
    "AN": (size: .5, desc: [Association Number (2bits)]),
    "SL": (
      size: 1,
      desc: [Short Length (6bits) - length of user data if < 48 octets, 0
        otherwise],
    ),
    "PN": (
      size: 4,
      desc: [Packet Number - replay protection and IV for encryption],
    ),
    "SCI": (
      size: 8,
      desc: [Secure Channel Identifier (0 or 8 bytes) - identifies the secure
        channel.],
    ),
  ),
)

In point-to-point links the SCI consists of the Source MAC Address and the fixed
Port Identifier 00-01. Thus, no need to encode the SCI.

==== Tag Control Information Bits (TCI)

#frame((
  V: (size: 1, desc: [version, currently 0]),
  ES: (
    size: 1,
    desc: [If set (=1) means that the Source MAC Address is part of the SCI and
      the SCI does not need to be explicitly encoded],
  ),
  SC: (
    size: 1,
    desc: [If set an explicitly coded SCI is present in the SecTag],
  ),
  SCB: (
    size: 1,
    desc: [Single Copy Broadcast capability, if ES and SCB are set, then the
      implict SCI has a reserved Port Identifier of 00-00.],
  ),
  E: (size: 1, desc: [Encryption, if set means encryption enabled]),
  C: (
    size: 1,
    desc: [Changed Text, if not set means the Secure Data is equal to User
      Data],
  ),
  AN: (size: 2),
))

=== MACsec Key Agreement (MKA) - IEEE 802.1X

#[
  #show "MSK": tp
  #show "CAK": tg
  #show "CKN": text.with(fill: colors-l.green)
  #show "SAK": tr
  #show "ICK": to
  #show "KEK": [#text(fill: colors.green.darken(40%))[KEK] #icon-img(
      "./img/kek.png",
    )]
  #grid(
    columns: 2,
    [
      KDF allow to generate keys for a context given a master key. It's
      deterministic and normally a PRF (HMAC or CMAC).

      The MKA KDF is a PRF based on AES-CMAC with a 128 or 256 bit key. \
      Output $<-$ KDF(Key, Label, Context, Length)

      #align(center, diagram(
        spacing: (8em, 0pt),
        pkeynode((0, 0), label: [MSK]),
        edge("-|>"),
        gkeynode((1, 0), label: [CAK]),
        edge("-|>"),
        rkeynode((2, 0), label: [SAK]),
      ))
    ],
    diagram(
      pkeynode((0, 0)),
      edge((.5, 1), "-|>"),
      node((1, 0), td[*Context*], stroke: none),
      edge("-|>"),
      node((.5, 1), shape: fletcher.shapes.trapezium.with(dir: bottom), [KDF]),
      edge("-|>"),
      gkeynode((.5, 2)),
    ),
  )


  ==== Connectivity Association Key (CAK)

  / CKN: (public) CA Key Name
  / CAK as a Pre-Shared-Key (PSK): Can be used either as a pairwise CAK or group
    CAK and is statically configured (admin must do it manually). CKN can be
    chosen arbitrarily with a size of 1..32 octets.
  / CAK via EAP: Can be used as a pairwise CAK. Dynamically derived CAK and CKN
    between two PAEs via EAP.
    $
      "CAK" <- & "KDF"("MSK"[0..15]\/"MSK"[0..31], "\"IEEE8021 EAP CAK\"", && td("mac1")|td("mac2"), 128\/256) \
      "CKN" <- & "KDF"("MSK"[0..15]\/"MSK"[0..31], "\"IEEE8021 EAP CKN\"",
      "Session-ID", && td("mac1")|td("mac2"), 128\/256)
    $
    where #tg[mac1, mac2] are the MAC addresses of the PAEs and the Master
    Session Key (#td[MSK]) and Session-ID of the EAP method (EAP-TLS, EAP-PEAP,
    etc) is included.

  ==== Secure Association Key (SAK)

  + Members of CA have shared CAK
  + Key Server (KS) generates SAK From CAK via KDF or using fresh randomness
  + KS distributes SAK to other members of CA using MKPDU over EAPOL. MKPDU is
    an "ad-hoc" secure channel which requires keys for integrity (ICK) and
    encryption (KEK) which are generated from CAK via KDF.

  KS can be e.g. the EAP Authenticator.

  ==== MKA random SAK distribution using CAK

  #{
    let edge = edge.with(label-size: .75em, label-fill: colors-l.comment)
    let dedge = edge.with(
      stroke: colors.darkblue,
      label-fill: colors-l.darkblue,
    )
    let gedge = edge.with(stroke: colors.green, label-fill: colors-l.green)
    align(center, diagram(
      spacing: (4em, 3em),
      node-stroke: none,
      node((-.5, 0), [Key Derivation], fill: colors-l.darkblue),
      node((-.5, 2), [Auth. Enc.], fill: colors-l.green),
      dedge((5, 0), (3, 0), "->", label: [Key Server RNG]),
      node((3, 0), [OR]),
      dedge((3, 2), "->"),
      node((1, 0), [CAK]),
      dedge("->", label: "CMAC"),
      dedge((3, 0), "->", label: [CMAC\ \+ Key Server RNG\ \+ Public MKA Data]),
      dedge((2, 1), "->", label: "CMAC"),
      node((0, 1), [ICK]),
      gedge((1, 2), "->", label: [MKA Integrity]),
      node((2, 1), [KEK]),
      gedge("->", label: [Key Wrap]),
      node((1, 2), [+]),
      edge((2, 3), "->", label: [MKPDU]),
      node((3, 2), [SAK]),
      gedge((1, 2), "->"),
      edge("..>"),
      node((2, 3), [distributed SAK]),
    ))
  }

  / CMAC: Is just a specific KDF in this case
  / Integrity key: MAC key
  / Wrapping key: encrypting it
  / MKPDU: MACsec Key Agreement Protocol Data Unit - carried via EAPOL
  / CAK: Connectivity Association Key - pairwise or group root key
  / ICK: ICV Key - used for MKPDU Data Integrity
  / KEK: Key Encrypting Key - used for AES Key Wrap in MKPDU
  / SAK: Secure Association Key

  ==== MKA Key Derivation Function for CAK

  / KS: Key Server - either elected or EAP Authenticator
  / MI: Member Identifier - all members of a CA
  / KN: Key Number - assigned by Key Server
  $
    "KEK" <- & "KDF"("CAK", "\"IEEE8021 KEK\"", "CKN"[0..15], 128\/256) \
    "ICK" <- & "KDF"("CAK", "\"IEEE8021 ICK\"", "CKN"[0..15], 128\/256) \
    "SAK" <- & "KDF"("CAK", "\"IEEE8021 SAK\"", "KS-nonce" | "MI-value list" | "KN" 128\/256) \
  $

  === Use of Pairwise CAKs to Distribute a Group CAK

  #{
    let node = node.with(stroke: none)
    let edge = (..args, label: none) => edge(
      marks: "-|>",
      ..args,
      label: if label != none { text(.75em, label) },
    )
    align(center, diagram(
      spacing: (1em, 3em),
      node((1, 0), [Pairwise\ CAK#sub[1]]),
      edge(label: "CMAC"),
      edge((2, 1), label: "CMAC"),
      node((0, 1), [ICK#sub[1]]),
      edge((1, 2), label: [MKA\ Integrity]),
      node((2, 1), [KEK#sub[1]]),
      edge(label: [Key\ Wrap]),
      node((1, 2), [+]),
      edge((3, 3), label: "MKPDU"),

      node((5, 0), [Pairwise\ CAK#sub[2]]),
      edge(label: "CMAC"),
      edge((6, 1), label: "CMAC"),
      node((4, 1), [ICK#sub[2]]),
      edge((5, 2), label: [MKA\ Integrity]),
      node((6, 1), [KEK#sub[2]]),
      edge(label: [Key\ Wrap]),
      node((5, 2), [+]),
      edge((3, 3), label: "MKPDU"),

      node((3, 0), [Key Server mg()]),
      edge(),
      node((3, 2), [group CAK]),
      edge((1, 2)),
      edge((5, 2)),

      node((3, 3), [distributed\ group CAK]),
      edge(label: "CMAC"),
      edge((4, 4), label: "CMAC"),
      edge((6, 3), label: [
        CMAC\
        \+ Key Server RNG \
        \+ Public MKA Data \
        #h(1em) from other RNGs
      ]),
      node((2, 4), [ICK]),
      edge((3, 5), label: [MKA\ Integrity]),
      node((4, 4), [KEK]),
      edge(label: [Key\ Wrap]),
      node((3, 5), [+]),
      edge(label: "MKPDU"),

      node((3, 6), [distributed SAK]),

      node((6, 3), [OR]),
      edge(),
      node((6, 5), [SAK]),
      edge((3, 5)),
      edge((3, 6), stroke: (dash: "dashed")),
    ))
  }
]

== Trusted Network Connect (TNC)

Host is given access to sanitized network only after successful Network
Endpoint Assessment (NEA) Using Trusted Network Connect (TNC).

The Platform Trust Service (PTS), comprised of a TSS and TPM, verifies that
the device is not "lying". The root of trust is usually given by the TPM.

Integrity Measurement Verifiers (IMVs) are the pieces that gather information
(e.g. open ports).

#todo[W6 S56..]

= Firewalls

A Network Firewall is a host that mediates access to a network. So, it allows,
disallows accesses based on configuration and type of access. A Network
Firewall's characteristics are:
+ All traffic from inside to outside, and vice versa, must pass through the
  firewall
+ Only authorized traffic, as defined by the local security policy, is allowed
  to pass
+ The firewall itself is immune to penetration #comment[\*rawr\*]
Techniques used to control authorized access:
+ Service control (original use): e.g. https
+ Direction control: e.g. ftps inbound only
+ User control: e.g. rdp only in the corporate network for authenticated
  internal users
+ Behaviour control: e.g. SPAM filtered out of email protocols

#[
  #let (
    monitor,
    router,
    switch,
    l3-switch,
    server,
    cloud,
    key,
    user,
    firewall,
  ) = to-fletcher-shapes(icons(..cnargs, flat: true))

  / Bastion host: Critical hardened server in the network that serves as a
    platform for application level or circuit level gateways. \
    #diagram(
      node((0, 0), shape: server, width: 2em, height: 2em),
      node((.5, 0), shape: lock, width: 1em, height: 1em),
    )
  / Single Bastion Inline: Single firewall device between internal and external
    router, typically with stateful filters or application proxies implemented
    (typical setup for S(M)Es). \
    #diagram(
      node((0, 0), shape: cloud, width: 2em, height: 2em),
      edge(),
      node((1, 0), shape: firewall, width: 2em, height: 2em),
      edge(),
      node((2, 0), width: 3em, [LAN]),
    )
  / Single Bastion T: Has an additional network interface where externally
    visible servers are placed (DMZ). \
    #diagram(
      node((0, 0), shape: cloud, width: 2em, height: 2em),
      edge(),
      node((1, 0), shape: firewall, width: 2em, height: 2em),
      edge(),
      edge((1, 1)),
      node((2, 0), width: 3em, [LAN]),
      node((1, 1), width: 3em, [DMZ]),
    )
  / Double Bastion Inline: A setup with the DMZ sandwiched between bastion
    firewalls (typical Setup for medium and large enterprises). \
    #diagram(
      node((0, 0), shape: cloud, width: 2em, height: 2em),
      edge(),
      node((1, 0), shape: firewall, width: 2em, height: 2em),
      edge(),
      node((2, 0), width: 3em, [DMZ]),
      edge(),
      node((3, 0), shape: firewall, width: 2em, height: 2em),
      edge(),
      node((4, 0), width: 3em, [LAN]),
    )
  / Firewall-on-a-Stick: One interface with VLAN trunk. \
    #diagram(
      node((0, 0), shape: firewall, width: 2em, height: 2em),
      edge(),
      node((1, 0), shape: switch, width: 2em, height: 2em),
      edge(),
      edge((2, 0)),
      edge((2, .5)),
      node((2, -.5), width: 8em, height: 1em, inset: 1pt, [VLAN 10 - LAN]),
      node((2, 0), width: 8em, height: 1em, inset: 1pt, [VLAN 20 - DMZ]),
      node((2, .5), width: 8em, height: 1em, inset: 1pt, [VLAN 30 - EXT]),
    )
  / Personal Firewall / Host-Resident Firewall: The firewall functionality is
    deployed on the machine itself. \
    #diagram(
      node((0, 0), shape: monitor, width: 1.5em, height: 2em),
      node((.5, 0), shape: lock, width: 1em, height: 1em),
    )
]
== Types

There are different firewall types:

#table(
  columns: (auto, 1fr),
  [Layer], [Type],
  table.cell(rowspan: 2)[_Application_],
  [
    Application Level Firewall ("deep packet inspection")
  ],
  [
    Application Gateways / Proxies ("termination of connection & inspection")
  ],
  [_Transport_],
  [
    Packet Filtering Firewall ("check header")
  ],
  table.cell(rowspan: 2)[_Network_],
  [
    "Primitive Packet" Filter
  ],
  [
    "Secure" Router / Screening Router
  ],
)

All of these types of firewalls can also provide stateful inspection, e.g.
analyzing th order of tcp packets.

Firewalls don't solve all problems:

#table(
  columns: (1fr, 1fr),
  [What is possible], [What isn't possible],
  [Act as a Bottleneck / Choke point. Unauthorized users are kept out,
    vulnerable services cannot enter/leave. Various kinds of IP spoofing and
    routing attacks are impeded and Security management is simplified (single
    point)
  ],
  [
    Alternative routes to the traffic inspected are not protected
  ],

  [
    Monitor Security-related events an implement Audits and alarms
  ],
  [
    There's no protection against inside attacks, only inspected traffic can be
    used
  ],

  [
    Non Security Functions like NAT or Network management (auditing or logging
    of Internet usage)
  ],
  [
    Unprotected WLANs can be accessed
  ],

  [
    A firewall can be used for implementing VPNs
  ],
  [
    Mobile Device Management (MDM)
  ],
)

=== Packet Filtering Firewalls

#table(
  columns: 3,
  [Name], [Description], [Countermeasure],
  emph[IP address\ spoofing],
  [The intruder transmits packets from the outside with a source IP address
    field containing an address of an internal host],
  [Discard packets with an inside source address if the packet arrives on an
    external interface],

  emph[Source\ routing\ attacks],
  [The source station specifies the route for a packet to take as it crosses the
    Internet, in the hopes that this bypasses security measures that do not
    analyze the source routing information],
  [Discard all packets that use this option],

  emph[Tiny\ fragment\ attacks],
  [The intruder uses the IP fragmentation option to create extremely small
    fragments and force the TCP header information into a separate packet
    fragment],
  [Enforce rule that the first fragment of a packet must contain a predefined
    minimum amount of the transport header, also for all subsequent fragments],
)

==== Packet Filter Rules

First match wins: Rules are evaluated top-down; the first matching rule decides.
A default deny rule should be present in the last place so that whatever is not
explicitly allowed is dropped.

==== IPv6

/ Two rule sets: Dual-stack hosts are reachable via IPv4 and IPv6. An IPv4-only
  policy leaves IPv6 open -- including tunnels (6in4, Teredo).
/ No NAT by accident: IPv6 hosts have global addresses. Only a stateful
  default-deny inbound rule keeps them unreachable.
/ ICMPv6 is essential: Neighbor discovery, router advertisements and “Packet Too
  Big” must pass -- filter selectively #rfc(4890).
/ Extension headers & fragments: Long header chains can push the TCP header out
  of the first fragment -- drop such packets #rfc(7112).

=== Stateful Inspection Firewalls

For TCP connections, connection packets must be in the right order (no ACK
without SYN). A stateful inspection firewall checks that. For UDP and some
multi-port protocols (such as FTP), the connection state is difficult to
maintain, but may be implemented in a basic manner.

=== Application Level Gateway

Also called an application proxy, it acts as a relay of application-level
traffic. It is more "secure" than a packet filter, but brings additional
processing overhead on each connection.

=== Circuit Level Gateway

#align(center, diagram(
  spacing: (10em, 0pt),
  node(
    (0, 0),
    [*Inner host*\ trusted user],
    fill: colors-l.green,
    stroke: colors.green,
  ),
  edge("-|>", [TCP connection 1]),
  node(
    (1, 0),
    [*Circuit level gateway*\ relays segments\ no content check],
    fill: colors-l.darkblue,
    stroke: colors.darkblue,
  ),
  edge("-|>", [TCP connection 2]),
  node(
    (2, 0),
    [*Outside host*\ Internet],
    fill: colors-l.red,
    stroke: colors.red,
  ),
))

A stand-alone system or a specialized function performed by an application-level
gateway for a limited number of applications.

As with an application gateway, it does not permit an end-to-end TCP connection.
Rather, the gateway sets up two TCP connections, one between itself and a TCP
user on an inner host and one between itself and a TCP user on an outside host.
Once the two connections are established, the gateway typically relays TCP
segments from one connection to the other without examining the contents. The
security function determines which connections are allowed.

Typical use case: setups in which the system administrator trusts the internal
users.

=== Next Generation Firewall

Hardware or software based component capable of detecting and blocking
complicated attacks by enforcing security measures at the protocol, port, and
application levels.

The main difference to a standard firewall is that the it performs more in-depth
inspection in smarter ways #icon-img("./img/nerd.png"). It inspects the full
packet by checking the signatures and payload of packets for any anomalies or
malware.

Next-generation firewalls also provide additional features such as Active
Directory integration support, SSH and TLS inspection, as well as malware
filtering based on reputation.

The common functionalities present in traditional firewalls -- such as state
inspection, virtual private networking, and packet filtering -- are also present
in next-generation firewalls.

=== Web Application Firewall (WAF)

#align(center, diagram(
  spacing: (4em, 0pt),
  node(
    (0, 0),
    [*Client*\ Browser/attacker],
    fill: colors-l.red,
    stroke: colors.red,
  ),
  edge("-|>"),
  node(
    (1, 0),
    [*WAF*\ Reverse proxy in the DMZ],
    fill: colors-l.darkblue,
    stroke: colors.darkblue,
  ),
  edge("-|>"),
  node(
    (2, 0),
    [*Web server*\ Application + DB],
    fill: colors-l.green,
    stroke: colors.green,
  ),
))

It inspects HTTP requests and responses: URL parameters, headers, cookies,
bodies -- after TLS termination.
It decides on Signatures (e.g. OWASP Core Rule Set), anomaly scoring,
allow-lists of valid input, rate limiting.

#tr[Limits:] False positives need tuning. It does not fix the vulnerable code --
it is a virtual patch.

=== Comparison

#table(
  columns: (1.5fr, 1fr, 1fr, 1fr, 1fr),
  [], [L3 IP header], [L4 TCP Header], [TLS record], [L7 Enc. data],
  [Packet filter],
  table.cell(colspan: 2)[addresses, ports, protocol (per packet)],
  table.cell(colspan: 2, fill: colors.comment)[],
  [Stateful inspection],
  table.cell(colspan: 2)[\+ flags, sequence nr. $->$ state],
  table.cell(colspan: 2, fill: colors.comment)[],
  [Circuit-level gateway],
  table.cell(colspan: 2)[session set-up, payload unchecked],
  table.cell(colspan: 2, fill: colors.comment)[],
  [NGFW, no TLS inspection],
  table.cell(colspan: 3)[\+ TLS metadata: SNI, certificate, fingerprint],
  table.cell(fill: colors.comment)[],
  [NGFW with TLS inspection, app proxy, WAF],
  table.cell(colspan: 4)[decrypts $->$ sees the data (e.g. SQL injection)],
)

= Network Security Designs

+ Define Who May Talk to Whom. Set explicit rules and zones to be implemented.
+ Have only a Few Standard Zones (KISS)
+ Separate the Admin Traffic
+ Technology (regardless if it's physical/virtual/host-based
  etc.) follows the Policy

// #todo[diagram]

== DMZ Networks

Typical setup of a DMZ has:
- External firewall for basic filtering
- Internal firewall for additional protection of the internal network
- Services that should be reachable from external network inside (with
  additional system hardening)

== Air Gap

An air gap secures a server or network by isolating it physically from other
networks.

Examples:
- Critical infrastructure, e.g. industrial controllers for water supply or in a
  power plant.
- Medical equipment
- Military systems (e.g. a missile silo)
- Cold wallet for cryptocurrency

=== Data Transfer

An air gap network may still need a way to transfer data (e.g. system updates)
E.g. using removable media such as USB stick, DVD, etc.

One needs to sanitize the media properly, it's a labor intensive process.

=== Attack Vectors

- Infected USB sticks (Stuxnet)
- Malicious (or deceived) Insiders
- Compromised hardware (supply-chain attack)
- Van Eck phreaking, eavesdropping via electromagnetic emissions

= Intrusion Detection

#todo[W8 S7 diagram]

#todo[new slides]

== Terminology

#let TP = math.op("TP")
#let TN = math.op("TN")
#let FP = math.op("FP")
#let FN = math.op("FN")
/ Sensor: Hardware and/or software component that directly monitors system or network activity
/ Event: Generated by a sensor when it detects "noteworthy" activity
/ Alert: Raised when an event or a combination of events requires human or automated intervention
/ Database & correlation engine: Central host that collects events from sensors, correlates them and generates alerts
/ Management console: Host used by the IDS operator for configuration, reports etc.
/ False positive (FP): A false alert reported by the IDS
/ False negative (FN): A security-critical event missed by the IDS
/ True positive (TP): A correct alert reported by the IDS
/ True negative (TN): An event correctly flagged as normal by the IDS
/ Accuracy: Share of all events classified correctly $ (TP + TN) / (TP + TN + FP
  + FN) $
/ Detection rate: Share of real attacks that are reported -- the true positive rate
  $ TP / (TP + FN) $
/ False alarm rate: Share of normal events reported as attacks -- the false positive rate
  $ FP / (FP + TN) $

=== Intruders

Three classes of intruders:
/ Masquerader: Not authorized to use the system; penetrates access controls to
  exploit a legitimate user's account. \
  typically an outsider
/ Misfeasor: Legitimate user who accesses resources without authorization -- or
  misuses granted privileges. \
  typically an insider
/ Clandestine user: Seizes supervisory control to evade auditing and access
  controls or to suppress audit collection. \
  outsider or insider

Typical attacks:

- Remote root compromise of an e-mail server; web server defacement
- Copying a database with credit card numbers
- Viewing payroll or medical records without authorization
- Packet sniffer capturing usernames and passwords
- Pirated files distributed via a misconfigured anonymous FTP server
- Posing as an executive to have the help desk reset a password
- Using an unattended, logged-in workstation

Today: most intrusions use valid, stolen accounts -- the masquerader has become the norm.

=== Principles (the Attacker's Side)

*Goal:* Insert a backdoor into the system.
This *requires privilege:* Modify configuration files or programs -- entering as
an unprivileged user.
*Means:* Commands that violate the security policy, or programs acting against their specification

/ Denning's general model:
  Exploiting vulnerabilities requires abnormal use of commands or
  instructions. \
  Deviation from usual actions #h(1fr) $->$ anomaly detection \
  Actions leading to break-ins #h(1fr) $->$ misuse detection  \
  Actions inconsistent with specifications of privileged programs #h(1fr) $->$
  specification-based detection

== Intrusion Detection System (IDS)

=== Why we need an IDS

A firewall Provides a good basis to protect networks and hosts. But it cannot
see:
- Allowed traffic (e.g. to the mail or web server). That passes without inspection -- exploits go undetected
- Users importing malware: dangerous apps, malicious downloads, a laptop infected at home
- Attacks that never cross the firewall
Firewalls are not enough. Intrusion Detection Systems
continuously monitor network and system activity to detect malware and intrusion
attempts.

=== Host-based IDS (HIDS) vs. Network IDS (NIDS)

#table(
  columns: (auto, 1fr, 1fr),
  [], [Host-based IDS], [Network IDS],
  tg[Pros],
  [
    - Effects of an attack are clearly visible (e.g. file modifications)
    - No problems with encrypted network data
    - Few false positives thanks to context (OS, apps)
  ],
  [
    - Broad view of all activity in the segment
    - No additional load on monitored systems
    - Sensors well protected (passive, no IP address needed)
  ],

  tr[Cons],
  [
    - Limited view on one host
    - Additional load on the monitored system
    - Cannot easily be hidden - attackable
    - Sensor untrustworthy after a successful attack
  ],
  [
    - Problems with encrypted traffic
    - Result of an attack attempt hard to see
    - Additional hardware required
    - Large traffic volumes (10/100 Gbit/s links)
    - Hard to see all traffic in switched networks
  ],
)

/ EDR: Endpoint Detection and Response
/ NDR: Network Detection and Response
Today: the HIDS lives on as EDR, the NIDS as NDR -- most organizations run both and correlate them in a SIEM.

=== Hybrid IDS

Basic idea: combining host-based and network sensors.
It can combine the advantages to detect attacks with high precision, e.g.
- A network sensor first detects a possible attack against a host and generates an event
- If the host sensor reports a suspicious file modification briefly afterwards, the probability is high that the attack was indeed successful and generating an alert is certainly justified

// #todo[W8 S19 diagram]

== IDS Models

#todo[merge]

There are three detection models:
/ Anomaly detection:
  #tg[KNOWN] what is usual
  #tr[FLAGGED] what is unusual -- a possible intrusion
/ Misuse detection:
  #tg[KNOWN] what is bad -- a possible intrusion
  #tr[FLAGGED] only what matches; everything else counts as good
/ Specification-based:
  #tg[KNOWN] what is good
  #tr[FLAGGED] everything that is not good -- a possible intrusion

#table(
  columns: 5,
  [Model], [Knows], [Detects], [Strength], [Limitation],
  emph[Anomaly],
  [normal behavior (profile)],
  [deviations from normal],
  [can find unknown attacks],
  [unusual $!=$ malicious $->$ false positives],

  emph[Misuse],
  [known attacks (rule sets)],
  [matches with signatures],
  [precise, few false positives],
  [misses unknown attacks; rule sets incomplete],

  emph[Specification-\ based],
  [correct behavior of privileged programs],
  [violations of the specification],
  [finds unknown attacks on these programs],
  [a specification is needed per program],
)

#todo[
  Underlying assumption:  misuse - rule sets followed ⇒policy not violated; specification - specification followed ⇒policy not violated.

  In practice:  much of the policy is unspecified - so rule sets describe attacks and are never complete.

  Today: specification-based detection lives on as allow-listing - only approved programs and connections.
]

=== Anomaly Detection

Anomaly detection analyzes a set of characteristics of system and compares
their values with expected values. It reports when computed statistics do not match
expected statistics.

For the determination of a deviation, the following approaches are used:
- Threshold metrics
- Statistical methods
- Markov model

#let xs = lq.linspace(0, 9, num: 100)
#let (F1, ..) = (distributions.normal)(3, 1)
#let (F2, ..) = (distributions.normal)(6, 1)
#align(center, diagram2dbx(
  ylim: (0, .7),
  ..plot-fill(xs, F1, stroke: colors.green, label: [Authorized user behavior]),
  ..plot-fill(xs, F2, stroke: colors.red, label: [Intrudor behavior]),
  lq.place(4.5, -.05, [Overlap]),
))
Hard to distinguish if a lot of overlap is present.

=== Threshold Metrics

- Count the events that occur
- Expect between $m$ and $n$ events (inclusive)
- Outside this range $->$ anomalous

Example:
- Windows locks a user out after $k$ sequential failed logins
- Range: $0 ... k-1$
- $k$ or more failures $->$ anomalous

Pitfalls:
The right threshold may depend on non-obvious factors,
a low threshold causes many false alarms.

Today: the same idea drives lock-out policies and rate limiting -- and Snort's detection_filter (see "IDS in Practice").

=== Statistical Methods

- Compute mean and standard deviation of events
- Values outside the expected interval $->$ anomaly

Adapting over time
- The profile of the system evolves
- Age or weight older data -- or alter the statistical rule base

Challenges
- Assumes that the behavior of users and processes can be modeled statistically
- Ideal: a known distribution (e.g. normal) -- otherwise use e.g. clustering
- Real-time computation is an issue

Today: behavior analytics (UEBA) -- e.g. "impossible travel": logins from
distant countries within an hour

=== Protocol Anomaly

Detect protocol violations -- traffic that does not comply with the specification.

- Past attacks abused protocols (e.g. Ping of Death)
- Protocols are small and well defined $->$ few false positives and negatives
- Standardized $->$ little fine-tuning needed

Example: TCP flags
- All or none of the flags set -- as used in Xmas or NULL port scans

Today: Zeek's protocol analyzers and the inspectors in Snort and Suricata flag specification violations automatically.

=== System Call Tracing

Normal behavior = the sequences of system calls a process (e.g. sendmail) makes during normal runs.
+ Observe a normal run, tracing the process
+ Build the database
+ Compare a later trace. Mismatch $->$ possible anomaly

Today: Falco and other eBPF-based tools watch container system calls -- e.g. a shell started in a web container.

=== Machine Learning

Machine learning does not assume an a priori distribution of the data.

/ Supervised learning: Starts with already classified data,
  Split into training data and test data: train the classifier, then test it
/ Unsupervised learning: No pre-classified data -- learns on real data.
  Assumes that anomalous data is a small part of it

Today: ML is built into EDR, NDR and spam filters - but the base-rate problem remains.

=== Misuse (Signature-Based) Detection

+ *Rule sets:* Descriptions of known exploits -- a large, regularly updated signature database
+ *Matching:* The IDS matches the observed data against the rule sets
+ *Match:* Potential attack found $->$ event or alert

Blind spot: attacks unknown to the authors of the rule sets cannot be detected

Challenges:
- Not too specific: Minor variations must not evade detection: `/etc/passwd` vs `/etc/./passwd`
- Not too generic: Otherwise many false positives: `/etc/passwd` may be legitimate in some packets
- Hard to evade: Encoding (Unicode instead of ASCII), fragmentation (`/etc/pa` + `sswd` in two packets)

Today: signatures exist for every layer - Snort/Suricata for packets, YARA for files, Sigma for log events.

== IDS Architectures

#{
  let node = node.with(width: 14em)
  align(center, diagram(
    node((0, 0), [*Agent*\ $approx$ logger]),
    edge("->"),
    node((1, 0), [*Director*\ $approx$ analyzer]),
    edge("->"),
    node((2, 0), [*Notifier*\ takes action]),
    node((0, 1), height: 10em, stroke: none, align(left + top)[
      Gathers data for analysis $->$\
      Preprocesses records: extracts relevant parts, deletes unneeded
      information $->$\ Sends it to the director, which may request more
    ]),
    node((1, 1), height: 10em, stroke: none, align(left + top)[
      Analyzes the data obtained from the agents $->$\
      Applies its internal rules
    ]),
    node((2, 1), height: 10em, stroke: none, align(left + top)[
      Get results from director $->$\
      Notifies the security officer $->$\
      Reconfig agents/director $->$\
      Activates a response mechanism
    ]),
  ))
}
Consequence: an IDS has to be integrated with logging and audit.

Today: agents, director and notifier are EDR/NDR sensors, the SIEM and SOAR

== IDS Responses

There are various options about what to do if an alert is raised
- Do nothing (only reasonable if IDS is used for forensics)
- Manual intervention (slow)
- Automated intervention: Close connection, Dynamically adapt firewall rules
- Prevent malicious traffic from reaching target systems in first place: Intrusion Prevention Systems

=== Reactive responses

All reactive actions share some fundamental weaknesses:
/ Too late: Some packets always get through before the response takes effect
/ One packet: Single-packet attacks always get through (e.g. SQL Slammer, 2003)
/ Repeatable: The same attack can be repeated from the same or another host
/ DoS abuse: Blocking with firewall rules can be abused for denial of service

Don't just monitor the traffic: stop it and forward it only if it is legitimate. Malicious traffic is blocked
before it reaches the target: IPS

Today: automated playbooks (SOAR) isolate the host, disable the account and revoke sessions in seconds.

=== Intrusion Prevention System (IPS)

An IPS is an IDS with active interception capabilities
- If a sensor generates an event, the traffic is blocked temporarily
- If no alert is generated, the traffic is forwarded
- If the event results in an alert (e.g. by correlating it with other events
  from other sensors), the traffic is blocked. Blocked traffic is logged and discarded

==== Considerations

#procontra[
  - If operated correctly, no attack traffic reaches the target: suspicious packets are held and forwarded only if no alert is raised
  - Protects against single-packet attacks
][
  - Packets can only be held very briefly, so legitimate communication is not noticeably delayed
  - Resource-intensive: analysis in near-real time
  - Limited correlation with other events and sensors
  - False positives lock out legitimate users (an IDS only registers them)
]

Rule of thumb: an IPS sits in the path of every packet -- it must be both fast and precise.

Today: the IPS is a module of the NGFW -- new signatures often run in detect-only mode until tuned.

== IDS Evasion

Typical strategy: make sure the IDS sees the data differently than the target system

/ Fragmentation: Split the attack across IP fragments or packets
/ Reordering: Send packets or fragments out of sequence
/ Encoding: Represent the payload in an unexpected encoding
/ Chaff: Insert junk data that the target ignores but the IDS analyzes

=== Fragmentation

The attacker fragments the IP packet with the attack traffic, "hoping" that the IDS does not (correctly) reassemble
the fragments before analyzing them.

#let fb = box.with(fill: colors.comment, inset: 2pt)
#let fba = fb.with(fill: colors-l.purple)
/ Simple fragmentation: IDS sees only harmless pieces #h(1fr) #fb[AT] #fb[TAC]
  #fb[K] $->$ #fba[ATTACK]
/ Out of sequence: fragments arrive in any order #h(1fr) #fb[T] #fb[K] #fb[A]
  #fb[C] #fb[T] #fb[A] $->$ #fba[ATTACK]
/ Overlapping fragments: IDS and target may resolve overlaps differently #h(1fr)
  #fb[AT] #fb[TTA] #fb[TAC] #fb[K] $->$ #fba[ATTACK]

Same principle: the attack can also be spread across multiple IP packets.

Today: HTTP request smuggling -- proxy and server parse the same request differently.

==== Countering

Don't inspect every IP fragment or packet on its own -- use the entire context:

Reassemble before analyzing (minimum):
- Detects attack patterns spread across the fragments of one IP packet
- Must handle reordered and overlapping fragments correctly

Analyze the whole session (even better):
- Detects attacks spread across multiple IP packets
- Also helps with attacks that need more than one step

Cost: the IDS must keep state and buffer data -- throughput becomes the bottleneck

=== Encoding

HTTP offers many encodings
/ Compression: none, gzip or deflate
/ Character sets: ASCII, UTF-8, UTF-7, UTF-16LE/BE, UTF-32LE/BE
Declared in the HTTP header, the initial bytes of the
document, or an HTML tag

This leads to thousands of combinations, which makes it hard to pattern match.

/ Countermeasure: normalize first
- The IDS must cope with all these encodings
- Decode (normalize) the data to a base encoding before comparing it to the signatures
- Difficult: many possibilities – and HTTP is only one protocol

== IDS in Practice

=== Snort

Snort is an Open-source, signature-based network IDS/IPS – maintained by Cisco.

/ Sniffer / logger: Prints or records packets – like tcpdump
/ NIDS: Passive: analyzes a copy of the traffic (SPAN port, tap) and raises alerts
/ Inline IPS: Traffic flows through Snort – drop rules block packets

Processing pipeline:
#{
  let node = node.with(width: 10em, height: 6em)
  align(center, diagram(
    node((0, 0), [*Decode*\ parse packet\ headers]),
    edge("-|>"),
    node(
      (1, 0),
      width: 12em,
      [*Preprocessors*\ frag3, stream5,\ http_inspect, sfportscan],
    ),
    edge("-|>"),
    node((2, 0), [*Detection engine*\ match the rules]),
    edge("-|>"),
    node((3, 0), [*Output*\ alerts, logs, drops]),
  ))
}

Preprocessors reassemble and normalize traffic – the countermeasure to fragmentation and encoding evasion.

==== Snort Rules

Syntax (simplified):
```bnf
alert = "alert" | "drop" | "pass"
protocol = "tcp" | "udp" | "icmp" | "ip"
ip = digits | "any"
port = digits | "any"
source = ip port
direction = "->" | "<>"
destination = ip port
snort_header = alert protocol source direction destination
```

#exbox(
  title: [Protocol anomaly
    Xmas scan: FIN, PSH and URG
    set],
  ```snort
  alert tcp any any -> $HOME_NET any (
    msg:"Xmas scan"; flags:FPU;
    sid:1000002; rev:1; )
  ```,
)

#exbox(
  title: [Threshold metric
    5 SYNs to SSH from one
    source within 60 s],
  ```snort
  alert tcp $EXTERNAL_NET any -> $HOME_NET 22 (
    msg:"Possible SSH brute force"; flow:to_server; flags:S;
    detection_filter:track by_src, count 5, seconds 60;
    sid:1000003; rev:1; )
  ```,
)

#exbox(
  title: [Signature (misuse)
    SQL injection pattern in the
    URI],
  ```snort
  alert tcp $EXTERNAL_NET any -> $HOME_NET 80 (
    msg:"SQL injection attempt (OR 1=1)"; flow:to_server,established;
    content:"' OR '1'='1"; nocase; http_uri;
    sid:1000001; rev:1; )
  ```,
)

=== IDS in today's day and age (2026)

/ XDR (extended detection and response): one vendor integrates endpoint,
  network, cloud and identity data – with built-in correlation and response.
Components:
/ Endpoints: EDR agent ≈ host-based IDS
/ Network: NIDS / NDR sensors (Snort, Suricata, Zeek) ≈ network IDS
/ Logs: firewalls, proxies, cloud, identity ≈ logging & audit
The output of which gets fed into an
/ SIEM: Security Information and Event Management: collects, correlates, alerts ≈ database & correlation engine
And analyzed by
/ SOC analysts + SOAR: triage, investigate, respond with automated playbooks ≈ notifier / response

=== Detection in Encrypted Traffic

Most traffic is TLS-encrypted – a network IDS no longer sees the payload. What remains?

/ Metadata & flows: Who talks to whom, when and how much – e.g. regular beaconing to a command-and-control server
/ TLS fingerprints: JA3 / JA4 fingerprint the ClientHello – malware often uses unusual TLS libraries
/ DNS: Lookups reveal contacted domains, e.g. newly registered ones – unless DNS over HTTPS hides them
/ Decrypt – or move: TLS inspection on a proxy, or detect on the endpoint (EDR), where data is in the clear

Trend: ECH, QUIC and DNS over HTTPS hide ever more metadata – detection moves to the endpoint.

= IoT Security

#table(
  columns: 5,
  [],
  [IT: Information technology],
  [OT: Operational technology],
  [PT: Personal technology],
  [IoT: Sensor / actuator technology],

  emph[examples],
  [PCs, servers, routers, firewalls],
  [Machines with embedded IT from non-IT vendors: medical machinery, SCADA, process control, kiosks],
  [Smartphones, tablets, e-book readers],
  [Single-purpose devices as part of larger systems],

  emph[bought by],
  [Enterprise IT],
  [Enterprise OT],
  [Consumers (employees)],
  [Consumers, IT and OT],

  emph[connectivity],
  [Mostly wired],
  [Mostly wired],
  [Wireless -- often several kinds],
  [Wireless -- usually one kind],
)

IoT devices come in billions, bought and run by people who are not security experts.

== What is an IoT System

/ Sensor: Electrical component that detects events or changes in environment. \
  Sensors can measure defined physical, chemical or biological indicators, and on the
  digital level, they collect information about the network and applications: accelerometers,
  temperature sensors, acoustic sensors...
/ Actuator: Any component of a machine responsible for moving or controlling a
  mechanism or system. \
  An actuator operates in the reverse direction
  of a sensor: it takes an electrical input and
  turns it into physical action.
/ Software: Compiled instructions that control the sensors and actuators. Can
  sit on a sensor or actuator device, major part typically in a central
  component.
/ Network: Channel through which the devices communicate. The letter "I" in IoT
  represents the deployment of many of these systems over the Internet

The "Everything becomes connected" hype is accelerated by financial gains,
new business models and opportunities, advanced data collection and processing.

=== IoT in Numbers

In 2025, around 21.1 Billion connected IoT devices are in use
-- about 45% of all connections are enterprise devices -- projected to
grow to over 50 Billion in 2035.
Wi-Fi, Bluetooth and cellular carry nearly 80% of all connections.
#tr[Every device is a potential bot.]

== IoT Architecture

=== Layered Architecture

#align(center, diagram(
  spacing: (4em, 2em),
  node(enclose: ((1, 1), (1, 0), (2, .5), (2, 1.5), (2, 0)), inset: 1em),
  node(enclose: ((0, 1), (0, 0)), stroke: colors.green),
  node((0, 0), tg[Cloud Layer], stroke: none),
  node(enclose: ((1, 1), (1, 0)), stroke: colors.purple),
  node((1, 0), tp[Gateway Layer], stroke: none),
  node(enclose: ((2, .5), (2, 1.5), (2, 0)), stroke: colors.darkblue),
  node((2, 0), td[Devices Layer], stroke: none),
  node((0, 1), shape: cloud-c, width: 4em, height: 3em, name: <c>),
  edge(<c>, <g>, "<|-|>"),
  node((1, 1), shape: server, width: 4em, height: 4em, name: <g>),
  edge(<g>, <d1>, "<|-|>"),
  edge(<g>, <d2>, "<|-|>"),
  node((2, .5), shape: monitor, width: 3em, height: 3em, name: <d1>),
  edge("<|-|>"),
  node((2, 1.5), shape: mobile, width: 1.5em, height: 3em, name: <d2>),
))

Client-server architectures do not need an intermediate Gateway layer -- why does IoT?

/ Scale: There are many times more devices than clients -- servers cannot handle that many connections.
/ Energy: Talking to the cloud directly would "kill" battery-powered devices.
/ Reach: Long-haul communication is costly; many devices are far away from any wired infrastructure.
/ Security: TLS is required, but not all devices have full-fledged cryptographic support.

Consequence: the gateway structures the traffic -- and becomes a high-value target itself.

=== Edge Device Architecture

#grid(
  columns: (auto, ..range(6).map(_ => 1fr)),
  align: center + horizon,
  stroke: (x, y) => if x > 0 {
    color-cycle.at(y)
  } else {
    (left: 1pt + colors.fg)
  },
  inset: .5em,
  grid.cell(rowspan: 2)[Software],
  grid.cell(colspan: 2)[Communications],
  grid.cell(colspan: 2)[Actuator Application],
  grid.cell(colspan: 2)[Sensor Application],
  grid.cell(colspan: 6)[Real Time Operating System],
  grid.cell(rowspan: 2)[#tg[MCU]\ Hardware &\ Firmware],
  grid.cell(colspan: 2)[RAM],
  grid.cell(colspan: 2)[Flash],
  grid.cell(colspan: 2)[I/O Lines],
  grid.cell(colspan: 2)[Power Management],
  grid.cell(colspan: 2)[Communication\ Hardware],
  grid.cell(colspan: 1)[Actuator Hardware],
  grid.cell(colspan: 1)[Sensor Hardware],
)

=== Gateway Architecture

#grid(
  columns: (auto, ..range(6).map(_ => 1fr)),
  align: center + horizon,
  stroke: (x, y) => if x > 0 {
    color-cycle.at(y - 1)
  } else {
    (left: 1pt + colors.fg)
  },
  inset: .5em,
  grid.cell(rowspan: 3)[Software],
  grid.cell(colspan: 6)[Software Programming Frameworks (Business logic, Device
    C&C, Data Collection, Message Orchestration, Gateway/Device Management)],
  grid.cell(colspan: 2)[Network & Device\ Security],
  grid.cell(colspan: 2)[TCP/IP Communication\ Stack],
  grid.cell(colspan: 2)[Device Communication\ Stack],
  grid.cell(colspan: 6)[Standard Operating System],
  grid.cell(rowspan: 2)[#tg[Multi-Core CPU]\ Hardware &\ Firmware],
  grid.cell(colspan: 2)[RAM],
  grid.cell(colspan: 2)[Flash],
  grid.cell(colspan: 2)[I/O Lines],
  grid.cell(colspan: 1)[Power Mgmt],
  grid.cell(colspan: 1)[Storage],
  grid.cell(colspan: 2)[Long Range\ Communication\ Hardware],
  grid.cell(colspan: 2)[Short Range\ Communication\ Hardware],
)

== IoT Botnets

=== Mirai Attack

#link("https://github.com/jgamblin/Mirai-Source-Code", "have fun")

+ Attacker infects many devices via Telnet default passwords
+ Attacker sets up several C&C servers that command and control the DDoS attack on Dyn
+ Each C&C server instructs its bots (thousands of IoT devices) to flood Dyn
+ Dyn's DNS is flooded by up to 100,000 bots $->$ major sites down

==== Countermeasures

/ End users: Change the default passwords of your devices,
  Disable network ports and interfaces you do not use
/ Manufacturers: Support updates for all devices -- including administrator
  credentials, Force a change of the default password before the device goes online
  and Patch IoT devices regularly

Today: UK PSTI (2024) and the EU RED (2025) make "no universal default passwords" a legal requirement.

// ==== Ten years later
// #todo[W9 S25]

=== Botnets beyond DDoS

A hacked router or camera is valuable even when it never attacks anyone:

/ Residential proxies: Criminals rent out infected home devices as "clean" residential IP
  addresses -- their traffic looks like normal users. \
  Example: Aisuru (2025): shift from DDoS to proxy rental
/ Espionage infrastructure: State actors route attacks through
  thousands of hacked SOHO routers and cameras to hide their origin. \
  Example: Raptor Train (Flax Typhoon): 260,000+ devices, disrupted by the FBI in Sept 2024
/ Stepping stone into the LAN: A compromised device inside the
  network attacks what the firewall was supposed to protect. \
  Example: Kimwolf (2025): infected TV boxes scanned home networks

Consequence: an IoT device that "works fine" for its owner may still be working for someone else.

== Cybercrime Actors

/ Script kiddie: Uses established, often automated tools against known vulnerabilities; likes to
  "hunt" brand trophies. \ Examples: Students
/ Hacktivist: Hacker + activist; promotes a political agenda, often freedom of
  information. \ Examples: Anonymous
/ Cyber criminal: Hacks for financial gain; extensive skills, may even use
  zero-days. \ Examples: Organized crime (e.g., Camorra)
/ Insider: Damage depends on position and privileges -- the typical threat for
  air-gapped systems. \ Examples: Current and former employees
/ Terrorist: Politically motivated; aims at severe disruption or widespread
  fear. \ Examples: IS
/ Nation-state: Sponsored by a state for offensive cyber operations -- the most
  powerful profile. \ Examples: China, North Korea, Russia, USA

Consequence: not every actor matters equally - ask who would attack this IoT system, why, and how likely.

== Threat Analysis

=== Where to start

/ Areas to secure: Systems (authentication, access control), Application,
  Communication / network, Cloud, Gateway, Device

Approaches:

/ Threat analysis: e.g., STRIDE, MITRE ATT&CK
/ Security recommendations: Implement NIST, IETF, ... guidance
/ Learn from attacks: What went wrong elsewhere?
/ Design patterns: Follow proven architectures

=== Threat Modeling

The structured analysis of a system's vulnerabilities from the point of view of a
hypothetical attacker.

*Identify* the risks $->$ *Quantify* likelihood and potential severity $->$
*Prioritize* mitigation and prevention

There are many methodologies like STRIDE, OWASP IoT, ENISA, ...

Rule of thumb: the method matters less than doing it systematically -- and repeating it when the system changes.

Today: the EU CRA requires a documented risk assessment for every product.

=== Likely Attack Scenarios

#{
  show "Crucial": tr
  show "High": to
  show "Medium": ty
  table(
    columns: 2,
    [Attack scenarios], [Importance level],
    [Against the network link between controller(s) and actuators],
    [High -- Crucial],

    [Against sensors, modifying the values read by them or their threshold values and settings],
    [High -- Crucial],

    [Against actuators, modifying or sabotaging their normal settings],
    [High -- Crucial],

    [Against the administration systems of IoT], [High -- Crucial],
    [Exploiting protocol vulnerabilities], [High],
    [Against devices, injecting commands into the system console],
    [High -- Crucial],

    [Stepping-stone attacks], [Medium -- High],
    [DDoS using an IoT botnet], [Crucial],
    [Power source manipulation and exploitation of vulnerabilities in data readings],
    [Medium -- High],

    [Ransomware], [Medium -- Crucial],
  )
}

== Security Architecture

=== Security Design Principles

/ Open design: Security must not depend on secret constructions, publishing
  the design must not weaken it.
/ Economy of mechanism: The simpler, the better for security.
/ Fail-safe defaults: Default deny instead of default accept, accept only what is explicitly allowed.
/ Separation of privilege: Elevated privileges require two independent conditions (e.g., two keys).
/ Complete mediation: Check every access, every time -- never cache access decisions (avoid TOCTOU gaps).
/ Least privilege: Give a program only the minimum privileges it needs to run
/ Least common mechanism: Minimize mechanisms shared between users and processes
  -- each is a potential channel between them.
/ Defense in depth: Layers of independent defenses make a system much more robust against attacks.
/ Trust no one: Establish a root of trust and verify everything else back to it.
/ Secure the weakest link: Attackers have finite resources too -- they go for the weakest link.

=== OWASP IoT Top 10

+ Weak, guessable, or hardcoded passwords $->$ only this was enough vor Mirai
+ Insecure network services
+ Insecure ecosystem interfaces
+ Lack of secure update mechanism
+ Use of insecure or outdated components
+ Insufficient privacy protection
+ Insecure data transfer and storage
+ Lack of device management
+ Insecure default settings
+ Lack of physical hardening

== Device Lifecycle and Trust

=== Device Lifecycle

#table(
  columns: 6,
  [], [Manufacture], [Onboard], [Operate], [Update], [Decommission],

  emph[security\ task],
  [unique identity and keys],
  [authenticated provisioning],
  [attestation, monitoring],
  [signed updates],
  [wipe data, revoke identity],

  emph[threat],
  [cloned or backdoored devices],
  [rogue devices join],
  [compromise goes unnoticed],
  [malicious firmware],

  [secrets leak from resold devices],
)
Rule of thumb: security is not a feature at shipping time -- it has to cover the whole life of the device (10+ years).

=== Firmware

#tr[*Attack surfaces*:]
/ Freely available: Vendors publish images on websites and update servers.
/ Easy to unpack: Often unencrypted; standard file systems (e.g., SquashFS).
/ Secrets inside: Hardcoded passwords, private keys, API tokens.
/ Old components: Years-old BusyBox, OpenSSL or kernel versions.
/ One image, many devices: One bug $->$ millions of identical victims.
#tg[*Defenses*:]
/ Sign and encrypt: the firmware image
/ No secrets in the image: per-device credentials instead
/ Know your componentsc: SBOM -- and update them

=== Physical attacks

#tr[*Attack surfaces*:]
/ Debug interfaces: UART console, JTAG/SWD -- often left open
/ Flash dumping: read the memory chip directly
/ Side channels & fault injection: power analysis, voltage/clock glitching
/ Theft & tampering: modify a device and put it back
#tg[*Defenses*:]
/ Lock debug ports: disable or password-protect in production
/ Encrypt the flash: keys stored in secure hardware
/ Secure element: keys never leave the chip
/ Per-device keys: one broken device must not unlock all others

Rule of thumb: assume the attacker has one device on the lab bench -- design so that this does not compromise the fleet.

=== Secure Boot

Secure boot is the defense against malicious firmware.

#{
  let node = node.with(width: 8em)
  align(center, diagram(
    spacing: 4.5em,
    node((0, 0), [*Boot ROM*\ immutable:\ pubkey in fuses]),
    edge("-|>", label: "verifies", label-pos: .45),
    node((1, 0), [*Bootloader*\ signed by\ vendor]),
    edge("-|>", label: "verifies", label-pos: .45),
    node((2, 0), [*OS kernel*\ signed by\ vendor]),
    edge("-|>", label: "verifies", label-pos: .45),
    node((3, 0), [*Application*\ signed by\ vendor]),
  ))
}

*Root of trust*: The first stage is immutable (ROM) and holds the key --
everything else is checked against it. \
*If a check fails*: Refuse to boot, or fall back to a known-good recovery image.
\
*Limitation*: Secure boot proves what was loaded -- not that it still runs correctly. $->$ Attestation

=== Roots of trust in hardware

#table(
  columns: 3,
  [Type], [What it is], [Typical use],
  [TPM (Trusted\ Platform Module)],
  [Standardized chip (Trusted Computing Group); measures the boot process, stores keys],
  [Gateways, industrial PCs],

  [Secure element],
  [Tamper-resistant chip that stores keys and runs crypto; keys never leave it],
  [Smart cards, payment, small IoT devices],

  [TEE (Trusted\ Execution Environment)],
  [Isolated "secure world" on the main CPU (e.g., Arm TrustZone)],
  [Phones, gateways, set-top boxes],

  [PUF (Physical\ Uncloneable Function)],
  [Key derived from tiny manufacturing differences of the chip -- nothing stored],
  [Low-cost device identity],
)

Rule of thumb: keys belong in hardware - a key in flash memory is a key in the firmware dump.

=== Remote Attestation

#grid(
  columns: 2,
  [
    The verifier learns which software actually
    booted (Proves state).

    The nonce prevents replaying an old
    "good" answer.

    The guiding Standard is
    IETF RATS architecture (#rfc(9334)).

    Today: cloud IoT platforms and Zero Trust can admit only devices that attest successfully.
  ],
  seqdiag({
    _par("a", display-name: align(center)[IoT device])
    _par("b", display-name: align(center)[Verifier])
    _seq("b", "a", comment: "random nonce")
    _seq("a", "b", comment: "signed measurements")
    _seq("b", "b", comment: "compare with reference values")
    _seq("b", "a", comment: "grant or deny access")
  }),
)

=== Secure Firmware Updates

*Vendor signs* image and manifest $->$ *Distributes* through cloud/CDN \
*Device verifies* signature and version $->$ *Installs to slot B*, A keeps
running $->$ *Reboot and check* then commit or roll back to A

/ Signed manifest: Describes the image and its conditions (IETF SUIT).
/ Anti-rollback: Monotonic version counter -- no downgrade to a vulnerable version.
/ A/B partitions: A failed update never bricks the device.
/ Staged rollout: First 1%, then everyone -- stop if devices fail.

Today: the EU Cyber Resilience Act requires security updates for the whole support period of a product.

== Secure Connections

=== Protection of small devices

Most important rule: small devices have few resources - protect them through gateways and other network
infrastructure.

/ Turn off unneeded ports: No SNMP or Telnet; manage via HTTPS or MQTT over TLS.
/ Run as a normal user: Network code exposed on a port never runs as root.
/ Fuzz test: All open ports.
/ Static code analysis: Before every release.
/ Reboot often: And use a secure boot mechanism.
/ Update securely: Everything - e.g., signed and verified updates.
/ Authenticate first: All communication before sending payload.
/ Gather tiny devices: Behind a firewall.

=== Protection of bigger devices

Bigger devices can afford more. Small devices rely on the network to protect
them -- bigger devices protect themselves as well.

/ Firewalls everywhere: On the device, at the gateway and at the cloud interface
/ Filter + host IDS: Filter incoming traffic for known attacks
/ Allow-list: A secured list of trusted endpoints
/ Secure channel: Confidentiality, integrity, authenticity
/ Hardware protection: Use what the device offers

=== Hop-by-Hop vs. End-to-End security

/ Hop-by-Hop: e.g. TLS/DTLS per link\
  simple, standard, gateway can filter but it must be trusted with all data\ #{
    let node = node.with(height: 4em, width: 6em)
    diagram(
      spacing: (4em, 2pt),
      node((0, 0), [*Device*\ sensor]),
      edge(label: tg[TLS], stroke: colors.green + 4pt),
      node(width: 12em, (1, 0), [*Gateway*\ decrypts and re-encrypts\ #tr[sees plaintext]]),
      edge(label: tg[TLS], stroke: colors.green + 4pt),
      node((2, 0), [*Cloud*\ application]),
    )
  }
/ End-to-End: e.g. OSCORE object security\
  A hacked gateway does not expose the data but it also
  can no longer inspect or filter
  \ #{
    let node = node.with(height: 4em, width: 6em)
    diagram(
      spacing: (4em, 2pt),
      edge((-.4, -1), (2.4, -1), stroke: colors.green + 4pt),
      node((0, 0), [*Device*\ sensor]),
      edge(),
      node(
        width: 12em,
        (1, 0),
        [*Gateway*\ decrypts and re-encrypts\ #tg[sees no plaintext]],
      ),
      edge(),
      node((2, 0), [*Cloud*\ application]),
    )
  }

=== Crypto for constrained devices

#table(
  columns: 3,

  [Need], [Standard], [In one line],
  [Secure channel],
  [DTLS 1.3 (#rfc(9147))],
  [TLS for UDP - handshake and records for lossy links],

  [End-to-end messages],
  [OSCORE (#rfc(8613))],
  [protects CoAP messages across proxies and gateways],

  [Key exchange],
  [EDHOC (#rfc(9528))],
  [compact authenticated key exchange for OSCORE],

  [Lightweight cipher],
  [Ascon (NIST SP 800-232, 2025)],
  [authenticated encryption and hashing for small microcontrollers],

  [Credentials],
  [PSK, raw public keys, certificates],
  [from cheapest to most manageable],
)

== Network Design & Detection

=== Segmenting the IoT Network

IoT is an untrusted zone.

/ Separate zone: Put IoT devices into their own VLAN / Wi-Fi -- never into the corporate LAN.
/ Default-deny egress: Devices may only reach the endpoints they really need.
/ Admin from one place: Management only from the management zone.

// #todo[W9 S72,73]

=== Why Endpoint Security Fails on IoT

/ No agent: You cannot install EDR or antivirus on a camera or a PLC.
/ No logs: Little or no logging; closed firmware you cannot inspect.
/ No owner: Nobody knows the device exists -- "shadow IoT" bought by facilities or users.
/ No quick patch: Updates take months -- or never come.

Consequence: for IoT, the network is the sensor.

=== Detecting Compromised IoT Devices

+ Discover: find every device
+ Profile: what is it? (fingerprint)
+ Baseline: learn normal traffic
+ Detect: flag deviations
+ Respond: isolate, patch, replace

What to Watch:
/ New destinations: a camera talking to new countries or hosts
/ Volume spikes: sudden outbound floods -- DDoS participation
/ Scanning: connection attempts to Telnet (23/2323) or SSH -- bot spreading
/ Odd DNS: queries to random-looking or newly registered domains

Why it works: IoT behavior is narrow and predictable -- ideal for anomaly-based detection.

Today: IoT/OT security platforms and NGFW device identification automate discovery and profiling.

== Secure IoT Cloud

=== Challenges

/ Central data management & analytics:
  Authentication of all IoT devices must scale.
  Incoming data must not look like a DDoS attack.
  End-to-end integrity of data must be ensured.
/ Device provisioning:
  Registration, authentication and authorization.
  Cloud services only talk to legitimate devices.
  Data input by rogue devices must be prevented.
/ Device management & updates:
  IoT devices live 10+ years: software and firmware must
  be securely updatable after deployment
/ Encrypted communication:
  Every channel -- sensor/actuator $->$ gateway $->$ cloud --
  must be considered for encryption

=== Device provisioning (Azure IoT)

#align(center, {
  let nr = box.with(stroke: 1pt, radius: 1em, inset: .25em)
  diagram(
    spacing: (8em, 1pt),
    node((1, 0), [Device Provisioning\ Service (DPS)], stroke: none),
    node((1, 1), [#nr[1] Enrollment List]),
    node((0, 0.4), shape: mobile, width: 2em, height: 4em),
    edge("<|-|>", label: nr[2], shift: .4),
    edge("<|-|>", label: nr[3]),
    edge("<|-|>", label: nr[6], shift: -.4),
    edge(
      (2, 0.4),
      "<|-|>",
      shift: (-.4, .4),
      label: [#nr[7] #nr[8]],
      bend: -20deg,
    ),
    node(enclose: ((1, 0), (1, 1)), width: 12em, height: 6em, inset: 0pt),
    edge("<|-|>", label: nr[4], shift: .2),
    edge("<|-|>", label: nr[5], shift: -.2),
    node((2, 0.4), [IoT Hub], width: 12em, height: 6em),
  )
})

+ Device manufacturer adds the device registration information to the enrollment list.
+ Device contacts the DPS endpoint set at the factory. The device passes the identifying information to DPS to prove its identity.
+ DPS validates the identity of the device by validating the registration ID and key against the enrollment list entry using either a nonce challenge (TPM) or standard X.509 verification (X.509).
+ DPS registers the device with an IoT hub and populates the device’s desired (twin) state.
+ The IoT hub returns device ID information to DPS.
+ DPS returns the IoT hub connection information to the device. The device can now start sending data directly to the IoT hub.
+ The device connects to the IoT hub.
+ The device gets the desired state from its device twin in IoT hub.

== Privacy in IoT

Smart devices have "features" like smart assistants always listening for the wake word or
Automatic content recognition (ACR) of smart TVs that reports what you
watch back to the vendor.

Consequence: every connected device in your home is also a sensor for someone else.

=== Privacy Controls for IoT

/ PII: Personally Identifiable Information

Access controls to PII:
- Mandatory logins
- Restrictive operating system permissions on files
- Password "security"
- 2FA for privileged accounts
- Account "maintenance" (old/unused accounts)

Data anonymization:
- Delete: Remove the data from the data set
- Mask: Hide parts of a value, e.g., \*\*\*\*1234
- Generalize: Replace by a range, e.g., age 30-39
- Tokenize: Replace by a random token

Differential privacy:
- Add a controlled amount of noise to the data or query results.

Retention & deletion:
- Define how long data is kept -- and delete it reliably.

Privacy regulation:
- GDPR (EU)
- Swiss Federal Act on Data Protection (FADP, 2023)
- California Consumer Privacy Act (2018)

== Regulation & Standards

=== Why the IoT Market Fails

/ Externalities: Mirai's victims (Dyn, Twitter users) were not the device owners
  -- owners had no reason to care.
/ Information asymmetry: Buyers cannot see security -- they buy on price and features.
/ Race to the bottom: Cheap, fast to market, no support after the sale -- security is the first cost to cut.

Answer: minimum requirements by law and visible labels -- as for electrical safety (CE marking) or
energy efficiency.

Attackers follow the money; regulation changes who pays.

=== IoT Regulation

#table(
  columns: 4,
  [], [Rule], [Status (Oct 2026)], [Key points],
  emph[EU],
  [Radio Equipment Directive - delegated act 2022/30, standards EN 18031],
  [Mandatory since 1 Aug 2025],
  [Wireless devices: protect the network, personal data, against fraud],

  emph[EU],
  [Cyber Resilience Act (Regulation 2024/2847)],
  [Reporting since 11 Sep 2026, fully from 11 Dec 2027],
  [All products with digital elements; CE marking],

  emph[UK],
  [PSTI Act],
  [In force since 29 Apr 2024],
  [No universal default passwords, disclosure policy, support period],

  emph[US],
  [Cyber Trust Mark (FCC)],
  [Voluntary label; ioXt named lead administrator in Apr 2026],
  [Consumer label, similar to Energy Star],

  emph[CH],
  [Information Security Act (ISA)],
  [Reporting since 1 Apr 2025],
  [Critical infrastructure reports cyberattacks within 24 h],
)

For Swiss vendors: selling into the EU means meeting RED and CRA -- the EU rules set the de facto standard.

=== ETSI EN 303 645

#let gcd = grid.cell.with(fill: colors-l.darkblue)
#let gcp = grid.cell.with(fill: colors-l.purple)
#grid(
  columns: 3,
  inset: .5em,
  gcp[No universal default passwords],
  gcp[Vulnerability disclosure policy],
  gcp[Keep software updated],

  gcd[Store credentials securely],
  gcd[Communicate securely],
  gcd[Minimize attack surfaces],

  gcd[Ensure software integrity],
  gcd[Protect personal data],
  gcd[Resilience to outages],

  gcd[Examine telemetry data],
  gcd[Easy deletion of user data],
  gcd[Easy installation & maintenance],

  gcd[Validate input data],
)

#highlight(fill: colors-l.purple, [Highlighted]): the provisions behind the three UK PSTI requirements.

OWASP lists what goes wrong -- ETSI lists what a product must do. EN 18031 (RED) maps its requirements to it.

=== Cyber Resilience Act

10 Dec 2024: in force \
in between: reporting obligations apply \
11 Dec 2027: fully applicable

/ Secure by design: No known exploitable vulnerabilities at release; secure defaults.
/ Support period: At least 5 years -- or the expected lifetime; security updates free of charge.
/ SBOM: Manufacturers must know and document their components.
/ Report within 24h: Actively exploited vulnerabilities -- via ENISA's platform.

Enforcement: CE marking -- and fines of up to €15 million or 2.5% of worldwide annual turnover.

==== SBOM and Vulnerability Handling

/ SBOM: Software Bill of Materials. A machine-readable inventory of the components in a product

+ SBOM: what is inside? (SPDX, CycloneDX)
+ Match: against CVE databases
+ Assess: CVSS -- and is it actually exploited?
+ Fix & update: signed update to the fleet
+ Disclose: advisory, CVE, users informed

/ Coordinated disclosure: Publish how researchers can report (e.g.,
  security.txt, RFC 9116), agree on a deadline before details go public and
  credit the finder; assign a CVE ID
/ Why IoT is hard: Components come from many suppliers (chip SDKs, BusyBox,
  OpenSSL). Long lifetimes means the supplier may no longer exist. Fixes need a working update channel

=== Conclusions

- IoT systems combine constrained devices, gateways and cloud services - every layer is part of the attack surface.
- Weak defaults and missing updates turned millions of devices into botnets - from Mirai (2016) to Aisuru/Kimwolf (2026).
- Threat modeling starts with the assets and asks who would attack them, how, and with what impact.
- Design principles say how to build securely; the OWASP IoT Top 10 shows what goes wrong in practice.
- Secure IoT needs a root of trust, signed updates over the whole lifecycle, protected communication, segmented networks and detection.
- IoT data reveals more than expected - GDPR, RED, CRA and ETSI EN 303 645 turn good practice into obligations.

// #todo[W9 S101..]
#todo[W10 updated slides]

= IoT Wireless Communication

== Radio Frequency (RF)

#{
  let node = node.with(width: 14em)
  align(center, diagram(
    node((0, -1), stroke: none, [Sender]),
    node((2, -1), stroke: none, [Receiver]),
    node((1, 0), stroke: none, [same bits, if all went well]),
    node((1, 1), stroke: none, [redundancy, error correction]),
    node((1, 2), stroke: none, [bits $<->$ symbols]),
    node((0, 0), [*Data bits*\ from Layer 2]),
    edge("-|>"),
    node((0, 1), [*Encoding*\ Format raw 1s and 0s into digital patterns so the
      receiver can keep time and spot errors]),
    edge("-|>"),
    node((0, 2), [*Modulation*\
      Put digital pattern onto a physical signal wave]),
    edge("-|>"),
    node((0, 3), [*Transmitter*\
      Digital-analog converter, amplifier, antenna/laser]),
    edge("-|>"),
    node((1, 3), [*Medium*\ noise, attenuation]),
    edge("-|>"),
    node((2, 3), [*Receiver front end*\
      Sensor, amplifier, filter, analog-digital converter]),
    edge("-|>"),
    node((2, 2), [*Detection*\
      Recover clock, decide symbol]),
    edge("-|>"),
    node((2, 1), [*Decoding*\
      Reverse encoding, correct errors, extract original bits]),
    edge("-|>"),
    node((2, 0), [*Data bits*\ to Layer 2]),
  ))
}

/ Shared medium: Every receiver in range gets the same signal – including the attacker.
/ Range depends on physics: Frequency, transmit power, antenna, walls and water decide how far a signal goes.
  Signals do not stop at the building wall.
/ Anyone can transmit: Injection, spoofing and jamming need only a cheap radio.
  Jamming cannot be prevented by cryptography.

=== Data Transmission

A pure carrier (sine wave) carries no information -- all its properties are constant.

Modulation adds information by changing:
/ Amplitude: the strength (power) of the signal
/ Frequency: how often the signal repeats per second
/ Phase: the position within the signal's cycle at a given time

This isn't free though:
- *Range costs data rate:* LoRaWAN reaches 10 km -- with a few hundred bit/s.
- *Range costs energy:* Wi-Fi is fast but power-hungry; BLE and LoRa run for years on a battery.
- *Security costs both:* Every extra byte (MAC tag, nonce, handshake) costs airtime and battery.
Consequence: low-power protocols use short MACs and few handshakes

=== Radio Technologies

#table(
  columns: 6,
  [Technology], [Band], [Range], [Data rate], [Power], [Link-layer security],
  emph[NFC],
  [13.56 MHz],
  [< 10 cm],
  [106–424 kbit/s],
  [passive target],
  [none built-in (app layer)],

  emph[RFID (UHF)],
  [860–960 MHz],
  [1–10 m],
  [40–640 kbit/s],
  [passive tag],
  [mostly none / access password],

  emph[Bluetooth LE],
  [2.4 GHz],
  [10–50 m],
  [0.125–2 Mbit/s],
  [very low],
  [AES-CCM after pairing],

  emph[Zigbee/\ Thread],
  [2.4 GHz (802.15.4)],
  [10–100 m (mesh)],
  [250 kbit/s],
  [low],
  [AES-CCM\*, network key],

  emph[Wi-Fi],
  [2.4 / 5 / 6 GHz],
  [10–100 m],
  [Mbit/s – Gbit/s],
  [high],
  [WPA2 / WPA3],

  emph[LoRaWAN],
  [868 MHz (EU) / 915 MHz (US)],
  [2–15 km],
  [0.25–5.5 kbit/s],
  [very low],
  [AES-128: MIC + payload enc.],

  emph[NB-IoT/\ LTE-M],
  [licensed cellular],
  [1–10 km],
  [20 kbit/s – 1 Mbit/s],
  [low],
  [SIM-based (3GPP AKA)],
)

=== Wired vs Wireless

#table(
  columns: (1fr, 1fr),
  [Wired], [Wi-Fi],
  align(center, diagram(
    spacing: 5em,
    node((0, 0), [*Laptop*\ supplicant]),
    edge(label: "cable"),
    node((1, 0), [*Switch port*\ authenticator], fill: colors-l.green),
  )),
  align(center, diagram(
    node((0, 0.5), [*Laptop*]),
    edge((1, 1), "--"),
    node((0, 1.5), [*Sensor*]),
    edge((1, 1), "--"),
    node((2, 1), [*Attacker*], fill: colors-l.red),
    edge((1, 1), "--"),
    node((1, 1), [*Switch port*\ authenticator], fill: colors-l.green),
  )),

  [802.1X opens the physical port; MACsec optional],
  [802.1X/PSK opens a logical association; every data frame is encrypted],
)

/ Encrypt every frame: Eavesdropping is passive and invisible.
/ Authenticate every frame: Not just once at login – any frame could be injected.
/ Availability = Problem: Jamming and (without PMF) deauth.

== Wi-Fi

#deftbl(
  [STA / Supplicant],
  [Station = client device],
  [AP],
  [Access Point (authenticator)],
  [PMK],
  [Pairwise Master Key – long-term key (from PSK or from 802.1X)],
  [PMF],
  [Protected Management Frames -- IEEE 802.11w, encrypts certain Wi‑Fi management frames to prevent attacks like deauthentication and disassociation spoofing],
  [PTK],
  [Pairwise Transient Key – session key for unicast traffic],
  [GTK],
  [Group Temporal Key – shared key for broadcast/multicast traffic],
  [MIC],
  [Message Integrity Code (= MAC in crypto terms)],
  [ANonce / SNonce],
  [Random nonces of authenticator / supplicant],
  [RSNE],
  [Robust Security Network Element – announces supported ciphers and AKMs],
  [Key RSC],
  [Key Receive Sequence Counter – current group-key packet number (replay protection)],
)

=== Standards

Wi-Fi standard is IEEE 802.11-2024: #link("ieeexplore.ieee.org/document/10979691")

There are many amendments: a/b/g/n/ac/ax/be (PHY and MAC) and security amendments that define how the
keys for unicast and multicast traffic are derived (802.11i, 802.11w; SAE came with 802.11s).

Today: Wi-Fi 7 (802.11be) – the security still comes from WPA3

=== Channels

/ 2.4 GHz: channels 1–13 in Europe (14 only in Japan), 20 MHz wide but only 5
  MHz apart $->$ overlapping. Use 1, 6, 11.
/ 5 GHz: channels 36–165, non-overlapping; can be bonded to 40/80/160 MHz. Most channels require DFS (Dynamic Frequency Selection): the AP must vacate the channel when it detects radar.
  - Switzerland: 36–48 without DFS, 52–140 with DFS
/ 6 GHz (Wi-Fi 6E/7): channels 1–233 (5925–7125 MHz); Switzerland/Europe: lower part 5945–6425 MHz

Security note: a forged radar event or interference can force an AP to change channel – DFS is an availability lever.

=== Frame Types

/ Management frames: Beacon, probe, (de)authentication, (dis)association \
  #tr[not protected in WPA2 (unless PMF / 802.11w)]
/ Control frames: RTS, CTS, ACK, block ACK \
  #td[never protected]
/ Data frames: Your IP packets \
  #tg[encrypted + authenticated]

#{
  set text(font: code-font, size: .9em)
  show "Authenticated": highlight.with(fill: colors-l.darkblue)
  show "Encrypted": highlight.with(fill: colors-l.green)
  align(center, diagram(
    spacing: (0pt, 1em),
    edge((-1, 0), (3.5, 0), "<->", label: "Authenticated by the MIC"),
    edge((1.25, 2), (3.5, 2), "<->", label: "Encrypted"),
    node((0, 1), width: 8em)[MAC header],
    node((1, 1), width: 6em)[CCMP hdr],
    node((2, 1), width: 18em)[Payload],
    node((3, 1), width: 6em)[MIC],
    node((4, 1), width: 6em)[FCS],
  ))
}

Not covered by the MIC: mutable header fields (duration, sequence number, retry bit) and the FCS (just a CRC).

Without PMF, management frames are not authenticated – anyone can forge a deauth frame.

=== Message Integrity Code (MIC)

#align(center, diagram(
  spacing: (4em, 2em),
  node((0, 0.5), [*Message*]),
  edge((1, 1), "-|>"),
  gkeynode((0, 1.5), label: [Secret key]),
  edge((1, 1), "-|>"),
  node((1, 1), [*MIC function*\ WPA2: HMAC-SHA1]),
  edge("-|>"),
  node((2, 1), [*MIC*\ tag]),
))

A short tag computed from the message and a secret key.
- Right key + unchanged message $->$ tag matches.
- Wrong key or changed message  $->$ tag is wrong.

In the handshake: the "proof" in each message is a MIC keyed with the KCK (part of the PTK).

Consequence: computing the right MIC proves you know the key – without revealing it.

== Wi-Fi Security

// #todo[W11 S23]

=== Personal vs. Enterprise

#table(
  columns: 2,
  [Personal (PSK/SAE)], [Enterprise (IEEE 802.1X)],
  [
    One shared passphrase for everybody.
    All keys are derived from this passphrase.

    #tr[
      - Revoking one user means changing the passphrase for all
      - WPA2: every insider can decrypt the others' traffic
    ]
  ],
  [
    Individual credentials (password or certificate) checked by a RADIUS server.
    EAP method decides the security (EAP-TLS, PEAP, ...)

    #tg[
      - Per-user keys, per-user revocation, dynamic VLANs
    ]#tr[
      - Needs PKI/RADIUS -- hard for headless IoT devices
    ]
  ],
)

Enterprise mode is exactly 802.1X with EAP. Both modes end with the same 4-way handshake that derives the session keys.

=== WPA2 (IEEE 802.11i)

/ CCMP encryption: AES in Counter mode with CBC-MAC (AES-CCM): confidentiality + integrity, 48-bit packet number against replay
/ 4-way handshake: Fresh per-session keys for every connection – even if the passphrase stays the same
/ Mandatory since 2006: Required for Wi-Fi Alliance certification; still the most deployed standard
/ Weak spot: Personal model. The passphrase can be guessed offline from a recorded login; no forward secrecy

Connecting (Personal):
+ Probe: the client sends probe requests to discover nearby networks; APs answer with probe responses (and send beacons).
+ Authentication: 802.11 "Open System" authentication – a legacy step that authenticates nothing.
+ Association: the client requests to join; the AP accepts or rejects.
+ 4-way handshake: four EAPOL-Key messages derive the keys for unicast and broadcast/multicast traffic.

#align(center, seqdiag({
  _par("Station")
  _par("AP")

  _grp("1", {
    _seq("Station", "AP", comment: [Probe Request])
    _seq("AP", "Station", comment: [Probe Response])
  })
  _grp("2", {
    _seq("Station", "AP", comment: [Authentication Request])
    _seq("AP", "Station", comment: [Authentication Response])
  })
  _grp("3", {
    _seq("Station", "AP", comment: [Association Request])
    _seq("AP", "Station", comment: [Association Response])
  })
  _grp("4", {
    _note("over", "SNonce", pos: "Station")
    _note("over", "ANonce", pos: "AP", aligned: true)
    _seq("AP", "Station", comment: [Msg1(ANonce)])
    _seq("Station", "Station", comment: [Calculate PTK using Anonce and SNonce])
    _seq("Station", "AP", comment: [Msg2(SNonce,MIC)])
    _seq("AP", "AP", comment: [Calculate PTK using Anonce and SNonce])
    _seq("AP", "Station", comment: [Msg3(GTK,MIC)])
    _seq("Station", "AP", comment: [Msg4(MIC)])
    _note("over", [Install PTK and GTK], pos: "Station")
    _note("over", [Install PTK], pos: "AP", aligned: true)
  })
}))

=== Creating the keys

Step 1: long-term key (once per network) \
Slow hash function (PBKDF2) takes Passphrase and SSID and produces the 256-bit
master key (PMK)

Step 2: session keys (every connection) \
PMK, both MAC addresses and two random nonces get fast mixed into a PTK (session
key)

The PTK bundles three keys:
#grid(
  columns: (1fr, 1fr, 1fr),
  [*KCK*\ checks the handshake (MIC)],
  [*TK*\ encrypts your data],
  [*KEK*\ wraps the group key GTK],
)

Broadcast/multicast uses a shared group key (GTK) the AP hands out – same for all clients.

=== 4-Way Handshake

Goal: Both sides prove they know the PMK and agree on
fresh nonces – so each session gets its own keys
without ever sending the passphrase.

ANonce = AP's random number \
SNonce = client's random number \
After msg 2 the AP can compute the PTK too, and vice-versa.

Key idea: the nonces make every session key unique – the passphrase alone never travels over the air.

=== Offline Password Guessing (WPA2)

Every step in the handshake is deterministic → a guessed passphrase gives
exactly one MIC.

The attacker needs only one captured handshake (msg 1 + 2):
for each word in a dictionary:
+ compute PMK → PTK → KCK from the guess
+ compute the MIC of message 2
+ does it match the captured MIC? match → the guess is the passphrase.

Offline = no AP contact. The AP never sees the guessing; no lockout, no rate
limit.

SAE makes the recorded traffic useless for guessing. \
#text(6em, link(
  "https://open.spotify.com/playlist/1z04LIVANL4cWYVvfan7tr",
  "dinosaur sounds",
))

=== SAE


#align(center, seqdiag({
  _par("Client")
  _par("AP")

  _sep([both: password → secret curve point P (hash-to-element)])
  _seq("Client", "AP", comment: [Commit: scalar, element (random, masked)])
  _seq("AP", "Client", comment: [Commit: scalar, element])
  _sep([both compute a shared secret → PMK])
  _seq("Client", "AP", comment: [Confirm (proves same PMK)])
  _seq("AP", "Client", comment: [Confirm])
}))

/ Recorded traffic is useless: No value in the transcript lets you test a password guess.
/ One guess per interaction: Online attack only – the AP can rate-limit.
/ Forward secrecy: Learning the password later does not decrypt old sessions. Like an ephemeral DH key exchange.

=== WPA3

/ SAE instead of PSK: The handshake we just saw – no offline guessing, forward secrecy
/ PMF mandatory: Management frames (deauth, disassoc) are authenticated
/ Enterprise 192-bit mode: GCMP-256, SHA-384, EAP-TLS with strong curves (CNSA suite)
/ Enhanced Open (OWE): Encryption for open hotspots (unauthenticated Diffie-Hellman)

== Attacks

=== Key Reuse Attack (KRACK)

WPA2 (CCMP) encrypts in counter mode. simplified:
`
keystream = AES(TK, packet number)
ciphertext = plaintext XOR keystream
`
The packet number (a nonce) must never repeat for a key.
Installing a key resets the packet number to 0.

If the same key + number is used twice:
$
          C_1 = & P_1 xor K \
          C_2 = & P_2 xor K \
  C_1 xor C_2 = & P_1 xor P_2
$
The keystream cancels out – known plaintext reveals
the rest, and frames can be replayed.

/ Key reinstallation: force a device to install an already-used key again → its packet number restarts → nonce reuse.

#align(center, seqdiag({
  _par("c", display-name: "Client")
  _par("m", display-name: "Attacker (MitM)")
  _par("a", display-name: "AP")

  _seq("a", "c", comment: [msg 1,2 (normal)])
  _seq("a", "c", comment: [msg 3])
  _seq("c", "c", comment: [install PTK, PN=0], flip: true)
  _seq("c", "m", comment: [msg 4 - blocked])
  _note("right", [AP times out and resends msg3])
  _seq("a", "c", comment: [msg 3 (retransmitted)])
  _seq("c", "c", comment: [re-install PTK, PN=0 (again)], flip: true)
  _seq("c", "a", comment: [data, PN = 1,2,... (nonces reused)])
}))

/ Not a crypto break: The standard allowed re-installing a key that was already in use.
/ Effect: Packet number restarts → nonce reuse → decrypt and replay (see previous slide).
/ Fix: Patch: never re-install a key already in use (clients and, for fast roaming, APs).

==== What the attacker gets

#table(
  columns: 3,
  [Victim], [Result], [What the attacker can do],
  [WPA2 with CCMP (default)],
  [keystream reuse],
  [decrypt frames with known/guessable content; replay frames],

  [WPA2 with GCMP], [keystream + auth key], [decrypt, replay and forge frames],
  [Linux / Android 6.0+ (wpa_supplicant 2.4/2.5)],
  [all-zero key installed],
  [decrypt everything; inject and manipulate traffic],
)

The passphrase / PMK – and the key itself are not leaked (except the all-zero case).
HTTPS, VPN and other end-to-end encryption on top of Wi-Fi are still protected.

Consequence: KRACK breaks the link layer only – end-to-end encryption (TLS) is what still saves the data.

=== Attacks on the medium

/ Deauthentication: Forged management frame disconnects a client. DoS – or forces a new handshake for the offline attack.
/ Evil twin / rogue AP: Same SSID, stronger signal: clients connect to the attacker. Works with open networks and with leaked PSKs.
/ Jamming: Noise or reactive jamming on a channel. No cryptographic defense – only detection and localization.

Defenses:
+ PMF (802.11w) – authenticates deauth/disassoc frames; mandatory with WPA3
+ WIDS/WIPS – wireless intrusion detection: rogue APs, deauth floods, jamming

In practice: many networks keep PMF "optional" because old IoT clients cannot do it.

== WPA2/3 Enterprise

Basically 802.1X over the air:

#align(center, seqdiag({
  _par("s", display-name: align(center)[*Station*\ Supplicant])
  _par("a", display-name: align(center)[*Access Point*\ Authenticator])
  _par("r", display-name: align(center)[*RADIUS server*\ Authentication Server])

  _seq("s", "a", comment: [802.11 association (open)])
  _seq(
    "s",
    "r",
    start-tip: ">",
    slant: 0,
    comment: [EAP method, e.g. EAP-TLS. AP only relays],
  )
  _seq("r", "a", comment: [Access-Accept + MSK (+ VLAN)])
  _seq(
    "s",
    "a",
    start-tip: ">",
    slant: 0,
    comment: [4-way handshake $->$ PTK,GTK],
  )
}))

The 4-way handshake plays the part MKA plays for MACsec.

=== Comparison to MACsec

#table(
  columns: (auto, 1fr, 1fr),
  [], [MACsec (wired)], [WPA2/3-Enterprise (Wi-Fi)],
  emph[Authentication],
  [IEEE 802.1X / EAP over EAPOL],
  [IEEE 802.1X / EAP over EAPOL],

  emph[Root key from EAP], [MSK → CAK], [MSK → PMK],
  emph[Key agreement],
  [MKA: key server distributes SAK],
  [4-way handshake: PTK + GTK],

  emph[Traffic key],
  [SAK (per connectivity association)],
  [TK (pairwise), GTK (group)],

  emph[Cipher], [GCM-AES-128/256], [AES-CCMP-128, GCMP-256],
  emph[Replay protection],
  [Packet Number (PN) in SecTag],
  [Packet Number (PN) in CCMP header],

  emph[Protects], [one hop: port to port], [one hop: station to AP],
)
Both protect only the first hop – end-to-end protection still needs TLS or IPsec.

== Getting headless IoT onto Wi-Fi

#table(
  columns: 3,
  [Method], [How it works], [Assessment],
  [Shared PSK],
  [one passphrase for all devices],
  [one leak compromises all; no revocation],

  [Per-device PSK],
  [RADIUS returns a PSK (and VLAN) per MAC address (vendor names: iPSK, DPSK, PPSK)],
  [revocation per device; works with WPA2-only clients],

  [MAB + profiling],
  [MAC address is the identity → restricted IoT VLAN (#6: "isolate")],
  [MAC is spoofable – only acceptable with strict segmentation],

  [EAP-TLS + device certificate],
  [IEEE 802.1AR IDevID/LDevID (#6) as client certificate],
  [strongest; needs PKI and capable devices],

  [Wi-Fi Easy Connect (DPP)],
  [scan QR code with the device's public key → provision credentials],
  [modern onboarding without typing secrets],
)

Today: Matter smart-home devices are commissioned via BLE and then join Wi-Fi or Thread with provisioned credentials.

== LoRa(WAN)

#grid(
  columns: 2,
  grid(
    stroke: 1pt,
    inset: .5em,
    gutter: 0pt,
    [
      *Application payload*\
      your sensor data
    ],
    [
      *LoRaWAN (MAC layer)*\
      open spec by the LoRa Alliance: addressing, keys, MIC, join
    ],
    [
      *LoRa (physical layer)*\
      proprietary chirp modulation by Semtech
    ],
    [
      *License-free sub-GHz band*\
      EU: 863–870 MHz · US: 902–928 MHz
    ],
  ),
  [

    LoRa = how bits travel over the air\ LoRaWAN = who may send them and how they are protected.

    Numbers:
    - 2–15 km range (urban – rural)
    - 0.25–5.5 kbit/s EU868, 125 kHz channels
    - 51–222 bytes max. payload per message
    - years on a battery
  ],
)

// #todo[W11 S48..]

= Privacy and Anonymity

/ The Internet is public: Machines on the LAN may see your traffic, Routers see all traffic passing through them
/ Routing information is public: IP headers identify source and destination, Even a passive observer sees who talks to whom
/ Web surfing leaves traces: Logs on web servers and mail transfer agents, ISP
  monitoring, often mandated by law, Transit monitoring by routers and gateways
/ Encryption hides no identities: Hides the payload, not the routing
  information. IPsec tunnel mode still reveals the gateways' IP addresses

Consequence: encryption alone does not hide who talks to whom.

/ PII: Personally Identifiable Information

== Privacy

Privacy is the right of the individual to control his/her personal data.

=== Privacy under threat

Personal data is valuable – it can be used to profile, target and influence people.

/ Profiling: Cambridge Analytica (2018): harvested data of up to 87 million
  Facebook users via a quiz app, Built psychological profiles and sold them to political campaigns
/ Targeted advertising: Traits like age, gender, income and education assign you
  to a target group with the promise to reach the right audience with fewer resources
/ Trolls and fake accounts: Fake "genuine" users spread false information and push a political
  agenda. Red flags: new account, short history, no personal info, many posts in a short time

=== Context

Regulations:
- EU Regulation 2016/679 (General Data Protection Regulation, GDPR)
- Bundesgesetz über den Datenschutz (DSG, SR 235.1) of 19 June 1992, totally revised version in force since 1 September 2023

/ Data Minimization ("Hard" Privacy): Subject provides as little data as possible, reduce as
  much as possible the need to trust other entities, example: anonymity
/ Trusted Controller ("Soft" Privacy): Data subject provides his/her data, data controller
  responsible for its protection

=== Soft Privacy

/ Privacy policy statement: Describes the intended use of the data – the policy the company (claims it) will adhere to.
/ P3P: Privacy Preferences Project is an obsolete protocol allowing websites to declare their intended use of information they collect about web browser users.
  - Standardized XML-based format for privacy policies
  - Enables tool support, e.g., deciding whether to accept a cookie
  - E-P3P: enforces the policy by attaching it to the data within an enterprise
/ Issues: Policies can be ambiguous, No definition of how a policy should be interpreted and
  no enforcement
/ Alternatives to P3P: Global Privacy Control (GPC) – legally binding in about 12 US states; private browsing
/ Do Not Track: voluntary and mostly ignored – removed from Safari (2019) and Firefox 135 (2025)

=== EU General Data Protection Regulation (EU GDPR)

Two categories of compliance for companies under the GDPR (companies doing
business in or collecting/processing data from the EU):

/ Data Protection: Keeping data safe from unauthorized access.
/ Data Privacy: Empowering users to decide who can process their data and for what purpose.

If you process personal data, you must follow seven principles (Art. 5):
#table(
  columns: (auto, 1fr),
  [Principle], [What it means],
  [Lawfulness, fairness, transparency],
  [Processing must be lawful, fair and transparent to the data subject.],

  [Purpose limitation],

  [Process data only for the legitimate purposes stated explicitly at collection.],
  [Data minimization],

  [Collect and process only as much data as necessary for those purposes.],
  [Accuracy],

  [Keep personal data accurate and up to date.], [Storage limitation],
  [Store identifying data only as long as necessary for the purpose.],
  [Integrity and confidentiality],

  [Ensure appropriate security, integrity and confidentiality (e.g., encryption).],
  [Accountability],

  [The controller must be able to demonstrate compliance with all principles.],
)


#table(
  columns: (auto, 1fr),
  table.cell(colspan: 2)[Data subjects have the right],

  [to be informed],
  [Concise, clear and plain language; info per Art. 13/14 (incl. automated decisions, profiling)],
  [of access],
  [Confirmation and a copy of one’s data (Art. 15)],
  [to rectification],
  [Have inaccurate data corrected (Art. 16)],
  [to erasure],
  [Have data deleted – “right to be forgotten” (Art. 17)],
  [to restrict processing],
  [Limit processing, e.g., while accuracy is disputed (Art. 18)],
  [to data portability],
  [Common, machine-readable format; transfer to another controller, even a competitor (Art. 20)],
  [to object],
  [Object to processing, e.g., for direct marketing (Art. 21)],
  [on automated decision-making],
  [No decision based solely on automated processing with significant effects (Art. 22)],
)

=== Consent

/ Freely given, specific, informed, unambiguous: The four conditions of valid consent.
/ Clear request: Clearly distinguishable from other matters, in clear and plain language.
/ Withdrawable at any time: You must honor it – you can’t switch to another legal basis instead.
/ Children: Under 16 (13–16, depending on the member state): parental consent needed.

=== EU-US Data Privacy Framework

Framework for transferring personal data from the EU to the US.
Idea: transfers are allowed if the level of protection is as good as in the EU.

#todo[W12 S16..19]

== Anonymity

Anonymity is the state of being not identifiable within a set of subjects (anonymity set).

- You cannot be anonymous by yourself
- Hide your activities among others’ similar activities

/ Unlinkability of action and identity: For example, a sender and their email are no more related after observing the communication than they were before
/ Unobservability: Any item of interest (message, event, action) is indistinguishable from any other item of interest

=== Attacking

/ Passive traffic analysis:
  - Infer from network traffic who is talking to whom
  - To hide your traffic, you must carry other people’s traffic!
/ Active traffic analysis:
  - Inject packets or put a timing signature on the packet flow
/ Compromise of network nodes:
  - Attacker may compromise some routers
  - It is not obvious which nodes have been compromised
  - Attacker may be passively logging traffic
  - Better not to trust any individual router
  - Assume that some fraction of routers is good, and you do not know which ones

=== Pseudo-Anonymous Remailers

#{
  let node = node.with(width: 4em, height: 4em)
  align(center, diagram(
    spacing: (4em, 2em),
    node((0, 0), shape: monitor.with(label: "Alice")),
    edge("-|>", shift: .1),
    edge("<|-", shift: -.1),
    node((1, 0), shape: server.with(label: "Remailer")),
    edge("-|>", shift: .1),
    edge("<|-", shift: -.1),
    node((2, 0), shape: server.with(label: "Mailing list server")),
    node((0.25, 1), width: 18em, ```
    Subject: Legalize Spaghetti
    From: alice@kool.net
    To: lists@goodfood.net
    ```),

    node((1.75, 1), width: 18em, ```
    Subject: Legalize Spaghetti
    From: anon-123@anon.org
    To: lists@goodfood.net
    ```),
  ))
}

Threats
- Single point of vulnerability: Correlation of incoming with outgoing traffic through monitoring of the remailer's network interfaces.
- Provider of the pseudo-anonymous remailing service might disclose identities due to political pressure, bribery or official injunctions by law enforcement agencies.

== Chaum's Mixers

Early proposal for anonymous email:
David Chaum, “Untraceable electronic mail, return addresses, and digital pseudonyms”, Communications
of the ACM, February 1981, https://doi.org/10.1145/358549.358563

Before spam, people thought anonymous email was a good idea. Proof-of-work was
developed to limit spam.

Core concept: public-key crypto + trusted remailer (mix)
- Untrusted communication medium
- Public keys used as persistent pseudonyms
Modern anonymity systems use mix(ing) as a basic building block

/ Anubis \<3: Blocks scraper bots (Mostly from AI companies). Browser needs to solve a small proof-of-work puzzle.

=== Public-Key Cryptosystem

Chaum originally proposed textbook RSA
- Problem: Textbook RSA is deterministic (for a given public key).
  Same message → same ciphertext
- Solution: Add random string to encryption

Encryption of message $M$ under public key of $B$: ${M}_("pk"(B))$ \
Randomness for indistinguishability: ${r_0, M}_("pk"(B))$ \

=== Simple Mix Design

Adversary knows all senders and all receivers, but cannot link a sent
message with a received message.

#let mixer = (..args) => node(
  ..args,
  [Mix],
  inset: 1em,
  fill: colors-l.darkblue,
  stroke: colors.darkblue,
  shape: fletcher.shapes.hexagon,
)

#{
  let node = node.with(width: 4em, height: 4em)
  align(center, diagram(
    spacing: (16em, 2em),
    node((0, 0), shape: monitor.with(label: [A])),
    edge(<m>, "-|>", label: ${r_0, {r_1, M}_("pk"(B)),B}_("pk"("mix"))$),
    node((0, 1), shape: monitor.with(label: [C])),
    edge(<m>, "-|>", label: ${r_2, {r_3, M'}_("pk"(E)),E}_("pk"("mix"))$),
    node((0, 2), shape: monitor.with(label: [D])),
    edge(<m>, "-|>", label: ${r_4, {r_5, M''}_("pk"(B)),B}_("pk"("mix"))$),
    node((2, .5), shape: monitor.with(label: [B])),
    edge(<m>, "<|-", label: ${r_1, M}_("pk"(B)),B$, shift: (-.25, 0)),
    edge(<m>, "<|-", label: ${r_5, M''}_("pk"(B)),B$, shift: (.25, 0)),
    node((2, 1.5), shape: monitor.with(label: [E])),
    edge(<m>, "<|-", label: ${r_3, M'}_("pk"(E)),E$),
    mixer((1, 1), name: <m>),
  ))
}

=== Mix Design with Return Addresses

#{
  let node = node.with(width: 4em, height: 4em)
  align(center, diagram(
    spacing: (16em, 2em),
    node((0, 1), shape: monitor.with(label: [A])),
    edge(
      <m1>,
      "-|>",
      label: ${r_0, {r_1, M}_("pk"(B)),B}_("pk"("mix"))\
      text(#.75em, M "includes" {K_1,A}_("pk"("mix"))\,K_2 "where"\ K_1\,K_2 "are fresh public keys")$,
    ),
    edge(<m2>, "<|-", label: $A, {{r_2,M'}_(K_2)}_(K_1)$),
    node((2, 1), shape: monitor.with(label: [B])),
    edge(<m1>, "<|-", label: ${r_1, M}_("pk"(B)),B$),
    edge(
      <m2>,
      "-|>",
      label: ${K_1, A}_("pk"("mix")),{r_2,M'}_(K_2)\
      text(#.75em, K_1 "Key acts as randomness")$,
    ),
    mixer((1, 0), name: <m1>),
    mixer((1, 2), name: <m2>),
  ))
}

=== Sequence of Mixes

- Messages are sent through a sequence of mixes
- The sequence can also form an arbitrary network of mixes (“mixnet”)
- Some of the mixes may be controlled by an attacker, but even a single good mix
  guarantees anonymity (depends on the anonymity set)


#{
  let pnode = node.with(width: 6em)
  let cnode = node.with(
    width: 1.5em,
    height: 1.5em,
    shape: fletcher.shapes.circle,
  )
  align(center, diagram(
    pnode((0, 0), [Alice]),
    edge("-|>"),
    mixer((1, 1)),
    edge("-|>"),
    mixer((2, 0)),
    edge("-|>"),
    mixer((3, 1)),
    edge("-|>"),
    mixer((4, 0)),
    edge("-|>"),
    pnode((6, 0), [Bob]),
  ))
}

=== Onion Routing 1. Generation

#{
  let pnode = node.with(width: 4em)
  let cnode = node.with(
    width: 1.5em,
    height: 1.5em,
    shape: fletcher.shapes.circle,
  )
  align(center, diagram(
    spacing: (3em, 1em),
    pnode((0, 0), [Alice], fill: colors-l.black),
    edge("-|>"),
    cnode((1, 1), $R_1$, stroke: colors.darkblue, fill: colors-l.darkblue),
    edge("-|>"),
    cnode((2, 0), $R_2$, stroke: colors.orange, fill: colors-l.orange),
    edge("-|>"),
    cnode((3, 1), $R_3$, stroke: colors.purple, fill: colors-l.purple),
    edge("-|>", label: [TCP], label-side: left, label-sep: 0pt),
    pnode((4, 0), [Bob], fill: colors-l.comment),
    cnode((4, 1), $R_5$, stroke: colors.comment),
    cnode((2, 1), $R_0$, stroke: colors.comment),
    cnode((1, 0), $R_6$, stroke: colors.comment),
  ))
}

$
  #box(inset: 2pt, radius: 5pt, fill: colors-l.darkblue, $ R_1, {
    #box(inset: 2pt, radius: 5pt, fill: colors-l.orange, $ R_2, {
      #box(inset: 2pt, radius: 5pt, fill: colors-l.purple, $ R_3, {
        #box(inset: 2pt, radius: 5pt, fill: colors-l.comment, $ B,
        {M}_("pk"(B)) $)
      }_("pk"(R_3)) $)
    }_("pk"(R_2)) $)
  }_("pk"(R_1)) $)
$

One onion, one pass – Alice picks all keys
- k1, k2, k3 travel inside the onion, protected only by the relays' long-term public keys
- No forward secrecy: Record the onion today, steal R1's private key next year
- Relays must remember every onion to stop replays

=== Request

#{
  let bxs = grid.with(stroke: 1pt, inset: .25em, gutter: 0pt, align: center)
  let rgc = grid.cell.with(fill: colors-l.red)
  let pgc = grid.cell.with(fill: colors-l.purple)
  let ggc = grid.cell.with(fill: colors-l.green)
  let dgc = grid.cell.with(fill: colors-l.darkblue)
  let cgc = grid.cell.with(fill: colors-l.comment)
  let xgc = grid.cell.with(stroke: (dash: "dashed"))
  let rbx = box.with(inset: .25em, fill: colors-l.red)
  let dbx = box.with(inset: .25em, fill: colors-l.darkblue)
  let pbx = box.with(inset: .25em, fill: colors-l.purple)
  let gbx = box.with(inset: .25em, fill: colors-l.green)
  let cbx = box.with(inset: .25em, fill: colors-l.comment)
  let grd = (..args, height: 5em) => box(
    width: 8em,
    height: height,
    place(dx: -6em, grid(gutter: .25em, align: right, ..args)),
  )
  let _seq = _seq.with(slant: 0)

  [
    #align(center, pad(left: 3em, seqdiag({
      import "@preview/cetz:0.3.4"

      _par(
        "u",
        display-name: align(center)[User U],
        shape: "custom",
        custom-image: cetz.canvas(length: 2em, { i-monitor() }),
      )
      _par(
        "a",
        display-name: align(center)[Mix #rbx[A]],
        shape: "custom",
        custom-image: cetz.canvas(length: 2em, { i-server() }),
      )
      _par(
        "e",
        display-name: align(center)[Mix #pbx[E]],
        shape: "custom",
        custom-image: cetz.canvas(length: 2em, { i-server() }),
      )
      _par(
        "c",
        display-name: align(center)[Mix #dbx[C]],
        shape: "custom",
        custom-image: cetz.canvas(length: 2em, { i-server() }),
      )
      _par(
        "s",
        display-name: align(center)[Server S],
        shape: "custom",
        custom-image: cetz.canvas(length: 2em, { i-server() }),
      )

      _seq("u", "a", comment: grd(
        height: 7em,
        columns: 2,
        align: horizon,
        [],
        bxs(columns: (3em, 3em, 1em), ggc[Pad], ggc[Data], ggc[S]),
        dbx($ K_C $),
        bxs(
          columns: (3em, 3em, 1em, 1em),
          dgc[Pad],
          dgc[Data],
          dgc[S],
          ggc[C],
        ),
        pbx($ K_E $),
        bxs(columns: (7em, 1em, 1em), pgc[Blob], pgc[C], ggc[E]),
        rbx($ K_A $),
        bxs(columns: (8em, 1em, 1em), rgc[Blob], rgc[E], ggc[A]),
      ))

      _seq("a", "e", comment: grd(
        [Decrypt with #rbx($ K_A $)],
        bxs(columns: (8em, 1em, 1em), rgc[Blob], rgc[E], xgc[A]),
        bxs(columns: (1em, 7em, 1em, 1em), rgc[J], pgc[Blob], pgc[C], ggc[E]),
      ))

      _seq("e", "c", comment: grd(
        [Decrypt with #pbx($ K_E $)],
        bxs(columns: (8em, 1em, 1em), pgc[Blob], pgc[C], xgc[E]),
        bxs(
          columns: (2em, 3em, 3em, 1em, 1em),
          pgc[J],
          dgc[Pad],
          dgc[Data],
          dgc[S],
          ggc[C],
        ),
      ))

      _seq("c", "s", comment: grd(
        [Decrypt with #dbx($ K_C $) ],
        bxs(
          columns: (2em, 3em, 3em, 1em, 1em),
          dgc[J],
          dgc[Pad],
          dgc[Data],
          dgc[S],
          xgc[C],
        ),
        bxs(
          columns: (3em, 3em, 3em, 1em),
          dgc[J],
          ggc[Pad],
          ggc[Data],
          ggc[S],
        ),
      ))
    })))

    #cbx[J] = Junk
  ]
}



=== High-Latency Anonymizers

How it works:
- Cascade of mixes
- Large message re-sorting buffers → high latency
Implementations:
- Cypherpunk (Type I remailer) – uses PGP for encryption
- Mixmaster (Type II) – requires a special client
- Mixminion (Type III) – requires a special client

#procontra[
  - High degree of anonymity: large re-sorting buffers
    and many mixes in the cascade thwart timing correlation
][
  - High latency rules out near-real-time services like
    web browsing or instant messaging
  - Mixes may be offline when a delayed message arrives
    → message loss; statistics (e.g., “echolot”) help to
    pick a reliable cascade
]

== Low-Latency Mixes

/ How it works:
  - Cascade of mixes
  - Small or no re-sorting buffers → low latency
/ Implementations:
  - Tor – The Second-Generation Onion Router
  - JAP / JonDo – fixed mix cascade, discontinued in 2021

#procontra[
  - Low latency allows interactive services: web browsing, instant messaging, even SSH
][
  - Strength of anonymity drops during periods of low traffic volume
  - Vulnerable to a global observer monitoring all nodes: packet timing can be correlated
]

== Tor

The Second-Generation Onion Router.

Designed at the U.S. Naval Research Laboratory’s Onion Routing program; released
2002 (Dingledine, Mathewson, Syverson)
Development now supported by many sponsors.
Thousands of relays (NSA sus), millions of daily users.

/ Pick 3 relays: From the directory: a guard (kept for a long time), a middle, and an exit whose policy allows Bob’s port
/ TLS on every link: Certificates + ephemeral DH keys protect each link against outside observers
/ TLS is only hop-by-hop: Each relay can read what it forwards – end-to-end layers come from the circuit keys k1, k2, k3

#let cbx = (c, ..args) => box(
  width: 100% - .4em,
  height: 100% - .4em,
  stroke: c + .2em,
  fill: colors.comment,
  ..args,
)

#let bx1 = c => align(center + horizon, box(width: 10em, height: 2.5em, cbx(
  colors.darkblue,
  cbx(
    colors.orange,
    cbx(colors.purple, c),
  ),
)))
#let bx2 = c => align(center + horizon, box(width: 10em, height: 2.3em, cbx(
  colors.orange,
  cbx(colors.purple, c),
)))
#let bx3 = c => align(center + horizon, box(width: 10em, height: 1.9em, cbx(
  colors.purple,
  c,
)))
#let bx4 = c => align(center + horizon, box(width: 10em, height: 1.5em, cbx(
  colors.comment,
  c,
)))
#let bx21 = c => align(center + horizon, box(width: 10em, height: 2.3em, cbx(
  colors.darkblue,
  cbx(
    colors.orange,
    c,
  ),
)))
#let bx22 = c => align(center + horizon, box(width: 10em, height: 1.9em, cbx(
  colors.orange,
  c,
)))
#let bx31 = c => align(center + horizon, box(width: 10em, height: 1.9em, cbx(
  colors.darkblue,
  c,
)))

#{
  set text(.9em)
  // let _seq = _seq.with(slant: 0)
  align(center, seqdiag({
    _par("a", color: colors-l.black, display-name: align(center, box(
      width: 4em,
    )[*Alice*\ Tor client]))
    _par("r1", color: colors-l.darkblue, display-name: align(center, box(
      width: 4em,
    )[*R1*\ Guard]))
    _par("r2", color: colors-l.orange, display-name: align(center, box(
      width: 4em,
    )[*R2*\ Middle]))
    _par("r3", color: colors-l.purple, display-name: align(center, box(
      width: 4em,
    )[*R3*\ Exit]))
    _par("b", color: colors-l.comment, display-name: align(center, box(
      width: 4em,
    )[*Bob*\ Server]))

    _seq("a", "r1", comment: bx4[Create $E_(R_1) (g^(x_1))$])
    _seq("r1", "a", comment: bx4[Created $g^(y_1), H(k_1)$])

    _sync({
      _seq("a", "r1", comment: bx31[Extend $R_2, E_(R_2) (g^(x_2))$])
      _seq("r1", "r2", comment: bx4[Create $E_(R_2) (g^(x_2))$])
    })
    _sync({
      _seq("r2", "r1", comment: bx4[Created $g^(y_2), H(k_2)$])
      _seq("r1", "a", comment: bx31[Extended $g^(y_2), H(k_2)$])
    })

    _sync({
      _seq("a", "r1", comment: bx21[Extend $R_3, E_(R_3) (g^(x_3))$])
      _seq("r1", "r2", comment: bx22[Extend $R_3, E_(R_3) (g^(x_3))$])
      _seq("r2", "r3", comment: bx4[Create $E_(R_3) (g^(x_3))$])
    })
    _sync({
      _seq("r3", "r2", comment: bx4[Created $g^(y_3), H(k_3)$])
      _seq("r2", "r1", comment: bx22[Extended $g^(y_3), H(k_3)$])
      _seq("r1", "a", comment: bx21[Extended $g^(y_3), H(k_3)$])
    })

    _sync({
      _seq("a", "r1", comment: bx1[GET /])
      _seq("r1", "r2", comment: bx2[GET /])
      _seq("r2", "r3", comment: bx3[GET /])
      _seq("r3", "b", comment: bx4[GET / TLS if https])
    })
    _sync({
      _seq("b", "r3", comment: bx4[response])
      _seq("r3", "r2", comment: bx3[response])
      _seq("r2", "r1", comment: bx2[response])
      _seq("r1", "a", comment: bx1[response])
    })
  }))
}

#todo[

  / Step 1 – DH with R1: both sides compute k1 = gx1·y1; k1 itself is never sent. ER1 = R1’s onion key, used only to authenticate R1.
  Alice ⇄R1: one Diffie-Hellman round trip
  - Alice picks a secret x1 and sends gx1, encrypted to R1’s onion key
  - R1 picks a secret y1 and replies gy1 plus H(k1) – proof that it knows k1
  - Both get the same key: k1 = (gy1)x1 = (gx1)y1

  / Step 2 – DH with R2, tunnelled through R1: R1 only forwards – it knows neither x2 nor y2, so it cannot compute k2.
  The circuit grows one hop at a time
  (“telescoping”)
  Extend travels inside the k1 layer; R1 turns it
  into a fresh Create for R2

  / Circuit ready: Alice holds k1, k2, k3 – each relay only its own. Keys are deleted when the circuit closes → forward secrecy.

  / Each relay peels or adds exactly one layer: forward it removes its key, backward it adds it. Symmetric AES only – fast.
]

=== 1st vs 2nd Generation

#table(
  columns: 3,
  [], [1st generation], [2nd generation],

  [Request],
  [Alice picks k1–k3 and sends them in one onion],
  [Alice runs one DH handshake per hop, extending the
    circuit step by step],

  [Who makes the keys?],
  [Alice alone – keys travel inside the onion],
  [Alice and each relay together (DH) – keys are never sent],

  [Relay’s long-term key],
  [encrypts the circuit keys],
  [only authenticates the relay],

  [Relay key stolen later],
  [✗recorded traffic can be decrypted],
  [✓old traffic stays safe: forward secrecy],

  [Replay protection],
  [relays must store every onion],
  [not needed – fresh keys every time],

  [Setup cost], [one pass, no replies], [one round trip per hop],
)
Also new in Tor: many TCP streams per circuit · directory servers · integrity checks · exit policies · onion services

=== Features

- Anonymizes bidirectional TCP streams over the Internet
- Perfect forward secrecy thanks to Diffie-Hellman key exchanges
- Trusted directory authorities list the current onion routers
- Exit policies define the hosts and ports an exit node will connect to
- Leaky-pipe circuit topology and in-band signaling: traffic can leave at any intermediate node
- Rendezvous points allow for hidden (onion) services
- Today, roughly 8,000-10,000 relays are active worldwide

=== Who knows what

#let cbx = (c, ..args) => box(
  radius: .1em,
  width: 100% - .5em,
  height: 100% - .5em,
  stroke: c + .3em,
  fill: colors.comment,
  ..args,
)

#{
  let node = node.with(width: 6em, height: 3em, inset: 0pt, stroke: none)
  align(center, diagram(
    spacing: (0pt, 1em),
    node((1, 0), width: 4em, cbx(colors.darkblue, cbx(colors.orange, cbx(
      colors.purple,
    )))),
    node((3, 0), width: 4em, cbx(colors.orange, cbx(colors.purple))),
    node((5, 0), width: 4em, cbx(colors.purple)),
    node((7, 0), width: 4em, cbx(white.transparentize(100%))),
    node((0, 1), fill: colors-l.black, [*You*\ Tor Browser]),
    edge("-|>"),
    node((2, 1), fill: colors-l.darkblue, [*Guard*\ removes $K_1$]),
    edge("-|>"),
    node((4, 1), fill: colors-l.orange, [*Middle*\ removes $K_2$]),
    edge("-|>"),
    node((6, 1), fill: colors-l.purple, [*Exit*\ removes $K_3$]),
    edge("-|>"),
    node((8, 1), fill: colors-l.comment, [*Website*]),
  ))
  grid(
    columns: range(5).map(_ => 1fr),
    gutter: 0pt,
    [
      *Your ISP*
      - #tr[you use Tor]
      - #tr[your guard]
      - #tg[what you do]
    ],
    [
      *Guard*
      - #tr[your IP address]
      - #tg[destination]
      - #tg[content]
    ],
    [
      *Middle*
      - #tr[guard]
      - #tr[exit]
      - #tg[you]
      - #tg[destination]
    ],
    [
      *Exit*
      - #tr[destination]
      - #tr[content (if no TLS)]
      - #tg[your IP addresss]
    ],
    [
      *Website*
      - #tr[exit's IP address]
      - #tg[your IP (unless browser leaks it)]
    ],
  )
}

#tr[red] = is known to, #tg[green] = hidden

Risk: whoever watches both ends – e.g., your ISP and the website – can correlate timing.

=== Tor Management

/ Shared circuits: Many applications can share one circuit. Multiple TCP streams over one anonymous connection
/ Volunteer relays: A Tor relay does not need root privileges: Encourages people
  to set up relays. More participants = better anonymity for everyone
/ Directory servers: Maintain lists of active onion routers, locations, current
  public keys, etc. Control how new routers join the network. Their keys ship with the Tor code

Sybil attack: An attacker creates a large number of routers – directory servers control who may join.

=== Identifiable Browser metadata

Even behind a new exit IP, three things can still identify you:
/ Cookies and cache: Survive a new circuit – a new exit IP does not help
/ Browser fingerprint: Fonts, screen size, time zone, canvas, … – often unique
/ JavaScript: Reads most fingerprint attributes for the website

Tor Browser: make every user look alike
- Same configuration for all users; letterboxing rounds the window size
- Security level “Safest” disables JavaScript
- “New Identity” clears cookies and cache and builds new circuits

Consequence: you can only be anonymous in a crowd – your fingerprint must not stand out.

#todo[W12 updated slides]

= Messaging

#[
  #let node = node.with(width: 2em, height: 4em)
  / In-transit Encrpytion: Server can read messages \ #diagram(
      spacing: (10em, 0em),
      node((0, 0), shape: mobile.with(label: "Alice")),
      edge("-", label: [Secure Channel], stroke: 4pt + colors.green),
      node((1, 0), shape: server.with(label: "Server"), width: 4em),
      edge("-", label: [Secure Channel], stroke: 4pt + colors.green),
      node((2, 0), shape: mobile.with(label: "Bob")),
    )
  / End-to-end Encrpytion (E2EE): \ #todo(diagram(
      spacing: (10em, 0em),
      node((0, 0), shape: mobile.with(label: "Alice")),
      node((1, 0), shape: server.with(label: "Server"), width: 4em),
      node((2, 0), shape: mobile.with(label: "Bob")),
      edge(
        (0, 0),
        (2, 0),
        "-",
        label: [Secure Channel],
        stroke: 4pt + colors.green,
      ),
    ))
]

Challenges with E2EE Messaging:
- Offline parties (Asynchronous messaging)
- Group chats
- Usability

Desired properties:
- Secure Channel
- Perfect Forward Secrecy
- Post-compromise security
- Maybe: Plausible deniability

== Messaging Layer Security (MLS) Protocol

#rfc(9420) #rfc(9750)

MLS is purpose-built for group communication.

#todo[W13 S10..23]

Protocol stack:
#{
  let node = node.with(width: 16em)
  align(center, diagram(
    spacing: (4em, 0pt),
    node((0, 0), [Application Layer (messages etc)]),
    node((0, 1), [Security Protocol (MLS)]),
    edge((1, 1)),
    node((0, 2), [Delivery Service (DS)]),
    node((1, 1), [Authentication Service]),
  ))
}

=== Epochs

Parties may enter or leave the group
- Ex-member should not be able to read messages
- New members should not read old messages

Every change a new _epoch_ gets created.
Add, Remove or Update is proposed (Proposal) and applied
(Commit), each action gives a fresh group secret.

=== Key Ratcheting

#let cnode = node.with(width: 1em, height: 1em, shape: fletcher.shapes.circle)
#let nbn = cnode.with(stroke: none)
#grid(
  columns: (1fr, auto),
  [
    Idea: Evolve current key and delete old one
    $=>$ Ephemeral Keys, ideally one per message

    KDF Key Ratcheting solves Forward Secrecy, due to it being hard to invert but it
    can't provide Post-Compromise Security.
  ],
  diagram(
    spacing: 2em,
    nbn((0, -1), tr[AES Key]),
    nbn((1, -1), td[KDF]),
    // nbn((2, 1), width: 6em, td[Session secret]),
    cnode((2, 0), stroke: none),
    cnode((1, 0), fill: colors-l.darkblue),
    edge("-|>"),
    cnode((1, 1), fill: colors-l.darkblue),
    edge("-|>"),
    edge((0, 2), "-|>"),
    cnode((1, 2), fill: colors-l.darkblue),
    cnode((0, 2), fill: colors-l.red),
  ),
)

=== Double ratchet

#grid(
  columns: (1fr, auto),
  [
    Idea: Combine KEM with KDF Ratchet

    Allows for offline messaging

    Use KDF to evolve key

    Diffie-Hellman KEM adds fresh randomness (exchanged every now and then for
    forward secrecy)

    #todo[]
  ],
  diagram(
    spacing: 2em,
    nbn((0, -1), tr[AES key]),
    nbn((1, -1), td[KDF]),
    nbn((2, -1), tp[DH KEM]),
    cnode((2, 0), fill: colors-l.purple),
    edge("-|>"),
    cnode((2, 1), fill: colors-l.purple),
    edge("-|>"),
    edge((1, 1), "-|>"),
    cnode((2, 4), fill: colors-l.purple),
    cnode((1, 1), fill: colors-l.darkblue),
    edge("-|>"),
    edge((0, 2), "-|>"),
    cnode((1, 2), fill: colors-l.darkblue),
    edge("-|>"),
    edge((0, 3), "-|>"),
    cnode((1, 3), fill: colors-l.darkblue),
    cnode((0, 2), fill: colors-l.red),
    cnode((0, 3), fill: colors-l.red),
  ),
)

=== Triple ratchet

Signal adopted a triple ratchet protocol, which adds
a post-quantum secure third ratchet.

=== Scaling

#grid(
  columns: 2,
  [
    Double ratchet is built for a two party setting, so groups in e.g. Signal are
    just pairwise secure channels. This becomes inefficient for large (>300) groups.

    The solution that MLS provides is TreeKEM (a tree-based key structure). On each
    key update the secrets on the path from the leaf (member) to the root (group
    secret) get updated. This gives time complexity of $O(log n)$ instead of $O(n)$.
    New root = new group secret = new epoch.
  ],
  diagram(
    spacing: (1pt, 1em),
    cnode((7, 0), fill: colors-l.darkblue),
    cnode((3, 1), fill: colors-l.darkblue),
    edge((7, 0), "-|>"),

    cnode((1, 2), fill: colors-l.darkblue),
    edge((3, 1), "-|>"),
    cnode((5, 2), fill: colors-l.darkblue),
    edge((3, 1), "-|>"),
    cnode((9, 2), fill: colors-l.darkblue),
    edge((7, 0), "-|>"),

    cnode((0, 3), fill: colors-l.darkblue),
    edge((1, 2), "-|>"),
    cnode((2, 3), fill: colors-l.darkblue),
    edge((1, 2), "-|>"),
    cnode((4, 3), fill: colors-l.darkblue),
    edge((5, 2), "-|>"),
    cnode((6, 3), fill: colors-l.darkblue),
    edge((5, 2), "-|>"),
    cnode((8, 3), fill: colors-l.darkblue),
    edge((9, 2), "-|>"),
    cnode((10, 3), fill: colors-l.darkblue),
    edge((9, 2), "-|>"),
  ),
)

== E2EE shortcomings

=== Encryption Ends on the Device

- End device (phone, computer) contains all messages
- Often unencrypted (if device is unlocked)
  - Spyware can exfiltrate them, e.g., Pegasus (NSO group)
- Backups of the end device contain the messages
  - Often not encrypted by default

=== Metadata Remains Visible

- E2EE hides what is said – not who talks to whom
  - Server sees sender, recipients, time, IP address, size, group membership
- Metadata reveals relationships and habits
  - “We kill people based on metadata” – M. Hayden, former NSA/CIA director (2014)
- Mitigations
  - Sealed sender (Signal), no phone number needed (Threema), Tor (lecture #12)

=== Interception

- E2EE traffic can be intercepted if somebody (e.g. glowies) install a backdoor
  into the cryptographic methods used to encrypt the traffic
- The big daddy U.S. government made efforts to prevent access to strong
  cryptography for other nations
