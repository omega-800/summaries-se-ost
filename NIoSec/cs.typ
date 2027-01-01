#import "../lib.typ": *
#import "./info.typ": info

#show: cheatsheet.with(..info)

#let hd = highlight.with(fill: colors-l.darkblue)
#let hg = highlight.with(fill: colors-l.green)
#let hp = highlight.with(fill: colors-l.purple)
#let hc = highlight.with(fill: colors-l.comment)
#let nr = box.with(fill: colors.comment, radius: 1em, inset: (x: .25em))

#let sbx = box.with(stroke: .5pt + colors.fg, inset: .25em)
#let csbx = sbx.with(fill: colors-l.comment)
#let psbx = sbx.with(fill: colors-l.purple)
#let gsbx = sbx.with(fill: colors-l.green)
#let dsbx = sbx.with(fill: colors-l.darkblue)

// #let todo = it => []
// #let comment = it => []

= TLS

#todo[CySec, summary]

#tr[Encryption]\_#td[KEX]\_#tg[Signature]\_WITH\_#tp[Bulk encryption]\_#ty[MAC]

// #exbox[
+ #tr[TLS]\_#td[ECDHE]\_#tg[ECDSA]\_WITH\_#tp[AES_256_GCM]\_#ty[SHA256]
+ #tr[TLS]\_#td[RSA]\_WITH\_#tp[AES_128_CBC]\_#ty[SHA]
#table(
  columns: (1fr, auto, auto),
  [], [1], [2],
  emph[Confidentiality of user data], tp[AES-256], tp[AES-128-CBC],
  emph[Authenticity + integrity of user data], tp[AES-GCM], ty[HMAC-SHA1],
  emph[Confidentiality of the key exchange], td[ECDHE], td[RSA],
  emph[Authenticity and integrity of the KEX], tg[ECDSA], td[RSA],
)
RSA for KEX provides no perfect forward secrecy,
CBC is insecure,
SHA1 vulnerable to collision attacks
// ]

= Cyptography

== Symmetric cryptography

Relies on shared secret key, distributed to all members before
communication. No non-repudiation or message integrity.
/ Stream ciphers: Approximate OTP by generating infinite
  random keystream, work on messages of any length, nonce guarantees
  uniqueness, fast, no guaranteed integrity
/ Block ciphers: Take input of fixed size and return output of same
  size, use confusion and diffusion (SP-Network) *AES*
/ Electronic Code Block (ECB): #hg[Encrypt] blocks sequentially with same key.
  Weak to redundant data divulging patterns
/ Cipher Block Chaining (CBC): XOR the IV with first input, then XOR output with
  next input. Not parallelizable
/ Counter Mode (CTR): #hg[Encrypt] counter to produce stream cipher and XOR it with
  message. Parallelizable. *AES*

Hash length extension: Knowing MAC, key length, original message length one can infer the hash padding.
One can then append data and forge a MAC

== Asymmetric cryptography

#let e = td[*$e$*]
#let n = tr[*$n$*]
#let d = tg[*$d$*]

Relies on mathematically linked key pairs. $n in NN without {0}, z in ZZ$
- #hg[Encrypting] a message so only one specific recipient can read it. $->$ Recipient's public key
- Decrypting a message that was sent to me. $->$ My own private key
- Producing a digital signature on a message. $->$ Signer's private key
- Verifying a digital signature. $->$ Signer's public key

/ Public-key enc: pubkey (#e, #n) *encrypt*, privkey (#d) *decrypt*
/ Digital signing: privkey (#d) *sign*, pubkey (#e, #n) *verify*
#tp[
  / Discrete logarithm: $f(g,a,p) = g^a mod p$ (Diffie-Hellman)
  / Primitive root: $g$ is primitive root of $p$ if\ $g mod p,g^2 mod p,..., g^n mod p$ are
    distinct
  / Integer Factorization: $f(p,q) = p dot q$ (RSA)
]

#shared.dh-cs

== Quantum cryptography

- Quantum PC could #tr[break *asymmetric*] but
  #tg[not *symmetric*]
- QKD's security is based on physical properties of quantum systems instead of
  math problems.
/ Quantum Cryptography: Using quantum effects to do cryptography. Example: Quantum Key Exchange BB84
/ Post-Quantum Cryptography: Secure cryptography even if quantum computers
  exist. Example: ML-KEM
/ No cloning theorem: No photons duplication, prevents MitM
/ Simplified BB84 protocol: For $1..k$:
  #nr[1] A selects rand bit $b$ \
  #nr[2] A sends $b$ using random base (+ or x) \
  #nr[3] B measures photon with random base (+ or x) \
  A and B exchange information on used bases over authentic channel to
  know which photons B measured correctly\ $=>$
  common bit-string. Eavesdropping error rate $approx$ 25%

= IPsec

Protocols that allow secure communication over IP networks.
#hg[Confidentiality] and/or #hd[authenticity & integrity] of IP packets.

#let defborder = (y: .5pt, x: .5pt)
#let topb = defborder + (top: (paint: colors.darkblue, thickness: 2pt))
#let topbbotg = (
  defborder
    + (
      top: (paint: colors.darkblue, thickness: 2pt),
      bottom: (paint: colors.green, thickness: 2pt),
    )
)

/ Replay Window: Packet rejected if same seq received or if \ $"received_seq" < "last_largest_seq" - "window_size" + 1$
/ ICV: #hd[Integrity] Check Value (optional)
/ Authentication Header (AH):
  #hd[integrity/authenticity] of payload and header (+ replay protection)
  #sbx(
    stroke: defborder
      + (top: (paint: colors.darkblue, thickness: 2pt, dash: "dashed")),
  )[IP Hdr]#psbx(stroke: topb)[AH]#sbx(stroke: topb)[Data]
/ Encapsulating Security Payload (ESP):
  #hg[confidentiality] + #hd[integrity/authenticity] (ICV) of payload (+
  replay protection) #sbx[IP Hdr]#psbx(stroke: topb)[ESP-Hdr]#sbx(stroke: topbbotg)[Data]#psbx(stroke: topbbotg)[ESP-Trailer]#psbx(stroke: topb)[ESP-ICV]
/ Transport mode: Protects IP packets directly.
  - The IP traffic is intended for the IPsec endpoints
  - End-to-end security, but transparent for applications
/ Tunnel mode: IP packets packed into new IP packet as payload which is
  protected #sbx(stroke: defborder + (top: (paint: colors.darkblue, thickness: 2pt, dash: "dashed")))[New IP]#psbx(stroke: topb)[AH]#sbx(stroke: topb)[IP Hdr]#sbx(stroke: topb)[Data] \
  #sbx[New IP]#psbx(stroke: topb)[ESP-Hdr]#sbx(stroke: topbbotg)[IP
    Hdr]#sbx(stroke: topbbotg)[Data]#psbx(stroke: topbbotg)[ESP-Trailer]#psbx(
    stroke: topb,
  )[ESP-ICV]

#todo[difficulties transport/tunnel mode]

=== ESP Tunnel Mode

/ Site-to-Site VPN: Tunnel between two IPsec gateways
  - Transparent for endpoints. Independent of application
  - Internal IP addresses remain confidential
/ Client-to-Site VPN: Tunnel between client and gateway
  - Internal IP addresses remain confidential
/ Security Association (SA): For IPsec communication the peers need to share
  information on Cipher Suite, Protocol, etc. which is stored in a SA, identified by a
  _Security Parameters Index (SPI)_.
  Separate SAs for each communication direction, separate SAs for AH and ESP.
/ Security Policy Database (SPD): decides how to handle an IP packet
  (#tr[Discard], #tg[Bypass], #to[Protect]).
  Based on selectors: IP addresses, Next Layer Protocol, ...
/ Security Association Database (SAD): holds all the SAs
  - Incoming: SPI and possibly IP address point to SAD entry
  - Outgoing: SPD entry points to SA

#[
  #set par(justify: false)
  #set text(.75em)
  === Handling of outbound packets

  #let (start, end, decide, desc, next, yes, no) = fletcher-state-diag-elems(
    height: 3em,
    width: 9em,
    estroke: .6pt,
  )
  #let decide = (p, d) => decide(p, box(width: 6em, d), width: 7em)
  #align(center, diagram(
    spacing: (4em, 1.75em),
    start((0, 0), [Outbound IP packet]),
    next(),
    decide((1, 0), [Match found in SPD?]),
    no((0, 1), label-side: left),
    yes(bend: 45deg, label-side: left),
    decide((1, 1), [Determine Policy]),
    no(label: tr[DISCARD], bend: 25deg, label-side: right),
    next(
      (2, 1),
      stroke: colors.orange + .6pt,
      label: to[PROTECT],
      bend: -25deg,
      label-side: left,
    ),
    yes((1, 2), label: tg[BYPASS], bend: 45deg, label-side: left),
    end((0, 1), [Discard Packet]),
    decide((2, 1), [Match found in SAD?]),
    no(bend: 45deg, label-side: left),
    yes((2, 2), bend: 45deg, label-side: left),
    desc((2, 0), [Internet key exchange]),
    next((2, 1), bend: 45deg),
    desc((2, 2), [Process (AH/ESP)]),
    next(),
    end((1, 2), [Forward packet via IP]),
  ))

  === Handling of inbound packets

  #align(center, diagram(
    spacing: (4em, 1.75em),
    start((0, -1), [Inbound IP packet]),
    next(bend: 45deg),
    decide((0, 0), [Packet type?]),
    next(label: [IP], label-side: left),
    next((1, 1), label: [IPsec], label-side: right),
    decide((1, -1), [BYPASS in SPD?]),
    no((1, 0), label-side: left, bend: 45deg),
    yes((2, 0), label-side: left),
    decide((1, 1), [Match in SAD?]),
    no(label-side: right, bend: -45deg),
    yes((2, 1), label-side: left),
    end((1, 0), [Discard packet]),
    desc((2, 1), [Process (AH/ESP)]),
    next(),
    end((2, 0), [Send packet one layer up]),
  ))
]

== Internet Key Exchange v2 (IKEv2)

$
  underbrace("INIT" -> #hd[AUTH], "Initial Exchanges") -> #hg[Child SA Exchange] ->
  #hg[Child SA Ex..]
$

// #todo[summary S22,23 diagram]

- Protocol for key exchange. Creates SA for IKE transport (IKE-SA) and ESP or AH
  traffic (CHILD-SA), per Initiator and Responder. Transmitted over UDP:500.
- IKEv2 uses PRF to derive key material (depends on cipher suite, e.g.
  AES-CMAC). PRF inputs comes from Existing key material, Nonce, DH
  key exchange (ephemeral key).

/ IKE_SA_INIT: Negotiate security params + DH key exchange
/ IKE_AUTH: Verifies identities, establishes first CHILD_SA
  - ID of peers verified through Signatures or
    Symmetric MAC if using a pre-shared-key
  - #hd[Authenticity] of the IKE_INIT messages is verified as well
  - Instead of AUTH one can use Extensible Auth (EAP)
    - Initiator omits AUTH field, usually used to authenticate an initiator, uses additional exchange IKE_AUTH msgs
/ INFORMATIONAL: Ctrl msgs, event notify, SA deletion
/ CREATE_CHILD_SA: On new Child-SA/rekeying of Child-SA/IKE-SA.
  Based on existing keys, optional DH rekeying
/ PRF: Pseudo Random Function
/ KDF: Key Derivation Function

== NAT

AH is incompatible as IP addresses are #hd[authenticated]
/ ESP (transport mode):
  / PAT: #hg[Encrypted] payload UDP/TCP $=>$ #tr[NAT cannot change it]
  / 1to1 NAT: TCP/IPv6 UDP checksums #tr[break on IP swap]
/ IKE: Using IP addresses as identifier (IKEv1) causes issues.
  Responder needs to accept packets from non 500 port.

=== NAT-T and IPsec

/ UDP-Encapsulation of IPsec ESP Packets:
  UDP-Header between IP-Header and ESP-Header.
  src+dest port: 4500 \
  #sbx[IP Hdr]#csbx[UDP Hdr]#psbx[ESP Hdr]#sbx[Payload]#psbx[ESP Trailer]#psbx[ICV]
/ IKEv2 can (optional):
  Detect NAT, Negotiate UDP-Encapsulation (IKE+ESP),
  src+dst port: 4500, reply to arbitrary port \
  #sbx[IP Hdr]#csbx[UDP Hdr]#psbx[Non-ESP Marker]#psbx[IKE]

#todo[strongswan?]

= Wireguard

Fast, Modern, Secure, Free, Open Source VPN Tunnel.
/ Symmetric:
  *ChaCha20* (#hg[encryption]), *Poly1305* (#hd[auth]), using AEAD,
  *BLAKE2s* (hashing + keyed hashing)
  *SipHash24* (hashtable keys)
  *HKDF* (key derivation)
/ Asymmetric: *Curve25519* (ECDH), pub+priv keys are for DH
$ "Handshake" -> "Data Exchange" ... "Rekeying" -> "Data Ex..." $
+ Both parties generate DH key pair
+ Exchange pubkeys with each other (manually)
+ Each p's config maps other p's pubkey to
  AllowedIPs
+ On connection $->$ exchange handshake to verify others ID

== Connection establishment

WireGuard uses the Noise_IK
handshake pattern
/ I (Immediate): Initiator's static pubkey transmitted
  in Msg 1 $=>$ responder learns initiator's ID
  during handshake
/ K (Known): Initiator already knows responder's static pubkey
  before handshake (configured out-of-band in setup)

== First Handshake Message

Initiator sends a message to the responder with:
/ Ephemeral (pubkey): Initiator's one-time session key,
  plain
/ Encrypted Static (pubkey): Initiator’s long-term static pubkey,
  #hg[encrypted] under combination of initiator's ephemeral key +
  responder's pre-known static public key
/ Encrypted Timestamp (TAI64N): 12 Byte, replay protection

== Second Handshake Message

/ Ephemeral (pubk): Responder one-time session key, plain
/ Encrypted Empty (payload): Proof of key possession

== Key Derivation

Conceptually DH + KDF as in IKE, but overall design
simpler
- Long-term keys are used for #hd[authentication]
- Ephemeral keys provide forward secrecy
/ Encryption: One key for each direction of communication
/ Post-quantum: Add pre-shared key into the mix

== Comparison to IKEv2/IPsec

#table(
  columns: 3,
  table-header([Aspect], [IKEv2/IPsec], [WireGuard]),
  [Connectivity],
  [Connection-oriented],

  [Connectionless], [On Top Of], [IP (alt. UPD)],
  [UDP], [Config Complexity], [Medium],
  [Low (static keys)], [Config Possibilities], [Wide],
  [Limited], [Speed], [Fast],
  [Generally faster], [Quantum Resistant], [Yes (Right Config)],
  [Yes (if PSK enabled)],
  [Which one to pick?],
  [Mobile Roaming, Enterprise/Legacy Hardware, Regulatory Compliance],

  [High-Perf Streaming/Gaming, Resource-Constrained Hardware],
)

= DNS Security Extensions (DNSSEC)

E2E protection through digital signatures created by responding zone
administrators, verified by recipient's resolver software.
Avoids the need to trust intermediate NS and resolvers
/ RRset: Group records by *type* and *name* into a _resource
  record set_. RRset gets signed (no individual DNS records).
/ ZSK: Per zone in DNSSEC. Privkey signs RRsets (RRSIG),
  pubkey verifies sig. Zone operator creates RRSIG, makes public ZSK
  available by adding DNSKEY record to NS.
/ KSK: Key-signing key, validates DNSKEY
  records (like ZSK secures RRsets). NS
  publishes pub KSK in DNSKEY rec
/ DS: Delegation Signer, transfers trust from parent to child
  zone. Hash DNSKEY record containing public KSK, publish as DS
  to parent zone. Check child pub KSK by hashing it and
  comparing to DS record from parent
  $->$ Chain of trust
/ DNS Public Key (DNSKEY): Signs RRsets of a zone
  #{
    show raw: set text(.75em)
    show "256": highlight.with(fill: colors-l.darkblue)
    show "257": highlight.with(fill: colors-l.purple)
    show "13": highlight.with(fill: colors-l.green)
    ```
    switch.ch.		23248	IN	DNSKEY	256 3 13
                  vreNQh37pLNpR2wlV+yrsLcpbM7qYQ==
    switch.ch.		23248	IN	DNSKEY	257 3 13
                  +8h0j8+TPmfwGD2CLvqnMQCsjyvmwQ==
    ```
  }

  #table(
    columns: 2,
    [Flags field], [Algorithm field],
    [
      - #hd[256] $->$ ZSK
      - #hp[257] $->$ KSK with secure
        entry point (SEP) flag set
    ],
    [
      - 5 $->$ SHA-1 + RSA
      - 8 $->$ SHA-256 + RSA
      - 10 $->$ SHA-512 + RSA
      - #hg[13] $->$ SHA-256 + ECDSA
      - 14 $->$ SHA-384 + ECDSA
    ],
  )
/ Resource Record Signature (RRSIG): RRset signature
  #{
    show raw: set text(.75em)
    show "20261107122148": hd
    show "20260922112148": hp
    show "26104": hg
    ```
    switch.ch.		22738	IN	RRSIG	DNSKEY 13 2 86400
                  20261107122148 20260922112148 26104 switch.ch.
                  EaV/x682PtXs8eIih9nNxTqXNjnRwY1U6Cv2s+T8NWkQ==
    ```
  }
#todo[
  ch.
  86400
  IN
  RRSIG
  // DS 8 1 86400 20241031050000 20241018040000 61050 .
  // sv51Y6S9bWVwHqC/T+UYd0xE5N9KpJFSd4bdny7T1TmKJkwuABjb2e8m
  // k5JHBt+RNIDDoMydOJqMIjVtmdbzTKer06Dt5n74vVYdNpJjXvwxfagC
  // kLHQ8kV0EXxOY+QC0nroMb03KdZPxnYweiZpSaH0q18Jvd2RyVnSTZsq
  // xOVgW48BotF1sdC2OvOtC0ZXiGEt5oRGm+mBpTsJj6IYUSxenbh5Y/1A
  // xM+qD32WAvHYZdgzE+7+gqikYL9lhex3Y6o0EdsCRE0n1ZE51k6im4K9
  // hzBNPQtsJgnw6VX+ONtp8pJX2V3f2SkRXA1Om/TM37HLB+F5CheAF+Pd PPW9rw==

  Which record in the output
  does this signature protect, and which zone created it? Explain the meaning of the numbers
  8, 61050, and 20241031050000.
]
#table(
  columns: 2,
  [Sig Expiration and Inception], [Key Tag Field],

  [Sig is not valid before #hd[Inception]/after #hp[Expiration] date],
  [Contains the #hg[key tag] of the key which signed the RRset],
)
/ Denial of existence: #hd[Authenticate] non-existent domain resp.
/ Next Owner Name (NSEC): #tr[Allows enumerating zone data]
  #[
    #show raw: set text(.75em)
    #show "nsec3.switch.ch": hg
    #show "25876": hd
    #show "ns2.switch.ch": hd
    ```
    ns2.switch.ch. 179 IN NSEC  nsec3.switch.ch.
                   A PTR AAAA RRSIG NSEC
    ns2.switch.ch. 179 IN RRSIG NSEC 13 3 180
                   20161112201311 20161021040550 25876 switch.ch.
                   2KONRTGz6/24+v0qB0PMrKsaQVtK26LorRcIByLrglzQ==
    ```

    No name between ns2.switch.ch. and nsec3.switch.ch.
  ]
/ NSEC in Hashed Order (NSEC3):
  #tg[Prevents enumeration]
  #[
    #show raw: set text(.75em)
    #show "h9p7u7tr2u91d0v0ljs9l1gidnp90u3h.org": highlight.with(
      fill: colors-l.darkblue,
    )
    #show "h9rsfb7fpf2l8hg35cmpc765tdk23rp6": highlight.with(
      fill: colors-l.green,
    )
    #show "???.org": highlight.with(fill: colors-l.green)
    ```
    h9p7u7tr2u91d0v0ljs9l1gidnp90u3h.org. 691 IN NSEC3
                   1 1 1 d399eaab
    h9rsfb7fpf2l8hg35cmpc765tdk23rp6
                   NS SOA RRSIG DNSKEY NSEC3PARAM ; flags: optout
    h9p7u7tr2u91d0v0ljs9l1gidnp90u3h.org. 691 IN RRSIG NSEC3 7 2
                   86400 20091202211702 20091118201702 5273 org.
                   5ar5ar5arJ1oldDAHcnxgLqdAMW6wnK1FNrslfJblJlmU=
    ```
    No name between #highlight(fill: colors-l.darkblue, [org]). and ???.org.
  ]
/ DANE: DNS-Based Auth of Named Entities. Browser checks TLSA
  record for public fingerprint of a cert that user marked as safe.
  Allows X.509 certs to be bound to DNS names using DNSSEC
  to auth TLS client and server without CA. \
  `_<port>._<protocol>.<domain>`
/ Root zone signing key: Root Signing Ceremony, root keys safeguarded at two
  locations
// #todo[summary S27,28 diagram?]
// #todo[summary S30..32]

= Network Access Control (NAC)

Provides #hd[authentic] channel on data link layer. Auth doesn't happen at
authenticator (enforcement point) but at server.
#hd[Authenticates] users, determines what data they
can access/actions they can perform,
health of device is checked.

== Port-Based NAC - IEEE 802.1X

/ EAP: Extensible Authentication Protocol
/ EAPOL: EAP over LAN
/ #tp[MSK]: EAP Master Session Key.
  Established between supplicant and authenticator after successful
  #tg[authentication]
/ PAE: Port Access Entity, 802.1X Supplicants + Authenticators
/ Authentication Server [AS]: The device that handles #hd[authentication], authorization,
  and accounting (AAA) services on a network. User accounts are created and
  stored, privileges and policies are applied
/ Authenticator [A]: Network device that is attempted to be accessed, e.g.
  AP/switch. It takes the unmodified EAP frame, encapsulates it within the RADIUS
  packet sent to the [AS], authorizes the port if the [AS] tells it to.
/ Supplicant [S]: The client device, such as a smartphone or laptop computer, that
  wants to access the network.

$
  limits("[S]")_(tg("User credentials"), tp("MSK")) stretch(<->)^"EAPOL" limits("[A]")_(tp("MSK"))
  stretch(<->)^"EAP RADIUS" limits("[AS]")_(tg("User credentials"))
$
Actual EAP identity exchange and #hd[authentication] is occurring between
[S] and [AS], can be initiated by either [A] or [S]:
/ Authenticator [A]: If the link state changes from down to up or periodically as
  long as the port remains up and unauthenticated. The switch sends an
  EAP-request/identity frame to the endpoint to request its identity
/ Supplicant [S]: Triggers [A] to request an identity by sending an
  `EAPoL_Start` message at any time.

== Extensible Authentication Protocol (EAP)

EAP provides protocol to encapsulate different auth methods
#grid(
  columns: (1fr, 1fr),
  align: (left + bottom, right),
  gutter: .25em,
  emph[Native mode], emph[Tunneled mode],
  diagram(
    spacing: (0pt, 0pt),

    node(
      enclose: ((1.1, -1), (1.9, -1)),
      fill: colors-l.red,
      stroke: none,
      height: 1.5em,
      inset: 0pt,
    ),
    node(
      enclose: ((0, -1), (2, -1)),
      [EAP Authentication],
      fill: colors-l.green,
      stroke: none,
      height: 1em,
      inset: 0pt,
    ),
    node((1.5, -2), tr[RADIUS], stroke: none, inset: 0pt),
    node((0, 0), "[S]", stroke: none, inset: 0pt),
    edge("<->", stroke: .5pt),
    node((1, 0), "[A]", stroke: none, inset: 0pt),
    edge("<->", stroke: .5pt),
    node((2, 0), "[AS]", stroke: none, inset: 0pt),
  ),
  diagram(
    spacing: (0pt, 0pt),
    node(
      enclose: ((1.1, -1), (1.9, -1)),
      fill: colors-l.red,
      stroke: none,
      height: 2em,
      inset: 0pt,
    ),
    node(
      enclose: ((0.1, -1), (1.9, -1)),
      fill: colors.purple,
      stroke: none,
      height: 1.5em,
      inset: 0pt,
    ),
    node(
      enclose: ((0, -1), (2, -1)),
      [EAP Authentication],
      fill: colors-l.green,
      stroke: none,
      height: 1em,
      inset: 0pt,
    ),
    node((.5, -2), tp[TLS outer tunnel], stroke: none, inset: 0pt),
    node((0, 0), "[S]", stroke: none, inset: 0pt),
    edge("<->", stroke: .5pt),
    node((1, 0), "[A]", stroke: none, inset: 0pt),
    edge("<->", stroke: .5pt),
    node((2, 0), "[AS]", stroke: none, inset: 0pt),
  ),
)

=== Native mode

/ EAP-MD5: Uses MD5 to hide the credentials in a
  hash. No mechanism for mutual authentication.
  Server validates the client, but client does not authenticate server.
/ EAP-TLS: Uses TLS for secure ID transaction through X.509
  certificates, strong authentication, no intervention by user

=== Tunneled mode

Form #hg[encrypted] tunnel, within transmit creds via
native EAP
/ Inner identity: User's actual credentials sent with
  native EAP
/ Outer identity: Typically set to "anonymous", the identity that is
  used between [S] and [AS] for initial TLS tunnel setup
/ Protected EAP (PEAP):
  After the tunnel has been formed using the X.509
  certificate on the server, PEAP uses one of
  the following as inner method for #hd[authenticating] client
  / MSCHAPv2: Most common, allows for simple
    transmission of username and password to the RADIUS server
  / PEAP: Capable of using EAP-TLS, rarely used
/ Flexible Authentication via Secure Tunneling (EAP-FAST):
  Faster re-auth and wireless roaming. Forms TLS outer
  tunnel, transmits client credentials within. Ability to use Protected Access
  Credentials (PACs), a secure "cookie", stored locally on host as "proof" of successful
  auth
  / EAP-MSCHAPv2: most common
  / EAP-TLS: For EAP-Chaining (Auth Computer + User)

== Secure Device Identity - IEEE 802.1AR-2018

A DevID is cryptographically bound to a device and supports #hd[authentication] of
the device's identity. An IDevID provided by the supplier of a device can be
supplemented by LDevIDs facilitating enrollment by local network administrators.
/ DevID: Secure Device Identifier
/ IDevID: Initial DevId. Created in manufacturing, unmodifiable
/ LDevID: Local DevId. One or more created by network admin
/ DevID Module: Hardware module storing DevID secrets, credentials and
  credential chain up to root cert. Contains a strong
  RNG, implements asymmetric algorithms (2048 bit RSA and/or 256 bit ECDSA)
  and SHA-256 Hash Function.

=== Use of DevIDs

/ EAP-TLS Auth: Device auth can be based on its DevID cert
/ Consumer Devices: Similar but more secure than MAC
  address list (can be spoofed). Router can
  allow access based on registered commonName (CN), serialNumber (SN) or
  subjectAltName contained in DevID cert
/ Enterprise Devices: Similar to consumer device use case but DevID is usually registered
  with central AAA server
/ DevID Module based on TPM:
  TPMs have unique non-erasable Endorsement Key (EK) to which DevID secrets
  and credentials can be bound

== Media Acccess Layer Security - IEEE 802.1AE

Operates at MAC layer,
defines connectionless data #hg[confidentiality] + #hd[integrity] for media access
independent protocols
/ CA: Connectivity Association, "in group" allowed to read msgs
/ SecY: MAC Security Entity
/ CAK: CA Key, shared between MAC Security Entities in a CA
/ SC: Secure Channel, from one party to all the others. $n$ entities=$n$
  channels
/ SA: Secure Association, like in IPSec IKE
Each SC comprises a succession of SAs each with a different SAK (SA Key) (for
rekeying).

// #todo[summary S33 diagrams + todos]

=== SC and SA Identifiers

$
  underbrace(overbrace(#sbx[System Identifier]#sbx[Port Identifier], "SAI")#sbx[Association Number], "SCI")
$

Association Number (2bit) allows overlapping rekeying of the Secure
Association during which two different SAKs co-exist.
/ SAI: Secure Association Identifier
/ SCI: Secure Channel Identifier
/ System Identifier: MAC address of sender
/ Port Identifier: Allows for multiple channels


=== Frame Format

$
  overbrace(#dsbx[DA]#dsbx[SA], "MAC Addr")overbrace(#dsbx[SecTag]#gsbx[Secure Data]#dsbx[ICV], "MPDU")#sbx[FCS]
$
/ MSDU: MAC Service Data Unit
/ MPDU: MACsec Protocol Data Unit
/ ICV: Integrity Check Value

#todo[summary S37..41]

= Firewalls

A Firewall is a host that mediates access to a network:
+ All traffic, inside $<->$ outside, must pass through it
+ Allows only authorized traffic defined by security policy
+ The firewall itself is immune to penetration #comment[\*rawr\*]
/ Service control (original use): e.g. https
/ Direction control: e.g. ftps inbound only
/ User control: e.g. rdp only in corporate net for internal users
/ Behaviour control: e.g. SPAM filtered out of email protocols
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
/ Bastion host: Critical hardened server, for application/circuit level gateways
/ Single Bastion Inline: Firewall between internal and external
  router, stateful filters/application proxies
/ Single Bastion T: Has additional network interface (DMZ)
/ Double Bastion Inline: DMZ between 2 bastion firewalls
/ Firewall-on-a-Stick: One interface with VLAN trunk
/ Personal FW / Host-Resident FW: Firewall is on machine
#table(
  columns: 3,
  [Name], [Description], [Countermeasure],
  emph[IP address\ spoofing],
  [Spoof internal source IP address from outside],
  [Discard if the packet arrives on an external interface],

  emph[Source\ routing\ attacks],
  [Specify route for packet to take across internet to bypass security measures],
  [Discard all packets that use this option],

  emph[Tiny\ fragment\ attacks],
  [Use IP fragmentation option to create small
    fragments and split TCP header],
  [Enforce that first fragment must contain predefined min amount of TCP header],
)

First match wins. Add default drop all rule in last place.
/ ICMPv6 is essential: Neighbor discovery, router adverts
/ Stateful Inspection FW: Check that packets have right order
/ Application Level GW: Relay of application-level
  traffic. More "secure" than packet filter, but has overhead.
  Does not permit an end-to-end TCP connection.
/ Circuit Level Gateway:
  Specialized function performed by application-level
  GW for some applications.
  Relays segments without examining contents. The
  security function determines which connections are allowed.
  For setups in which sysadmin trusts internal
  users.
/ Next Generation Firewall: In-depth inspection at protocol, port, and
  application levels.
/ Web Application Firewall (WAF):
  Inspects HTTP requests and responses, decides on Signatures, anomaly scoring,
  allow-lists of valid input, rate limiting.

#{
  set par(justify: false)
  table(
    columns: (1.5fr, 1fr, 1.16fr, .9fr, 1.2fr),
    [], [L3 IP Hdr], [L4 TCP Hdr], [TLS rec.], [L7 Enc data],
    [Packet filter],
    table.cell(colspan: 2)[addresses, ports, protocol (per packet)],
    table.cell(colspan: 2, fill: colors.comment)[],
    [Stateful insp],
    table.cell(colspan: 2)[\+ flags, sequence nr. $->$ state],
    table.cell(colspan: 2, fill: colors.comment)[],
    [Circuit-level gateway],
    table.cell(colspan: 2)[session set-up, payload unchecked],
    table.cell(colspan: 2, fill: colors.comment)[],
    [NGFW, no TLS inspection],
    table.cell(colspan: 3)[\+ TLS metadata: SNI, certificate, fingerprint],
    table.cell(fill: colors.comment)[],
    [NGFW+TLS ins, app proxy, WAF],
    table.cell(colspan: 4)[decrypts $->$ sees the data (e.g. SQL injection)],
  )
}

= Intrusion Detection

#align(
  center,
)[#sbx[*Agent:* log]$->$#sbx[*Director:* analyze]$->$#sbx[*Notifier:* take action]]

#let TP = math.op("TP")
#let TN = math.op("TN")
#let FP = math.op("FP")
#let FN = math.op("FN")
/ Sensor: Component that monitors system or network activity
/ Event: Generated by sensor on noteworthy activity detection
/ Alert: Raised when event requires intervention
/ Database & correlation engine: Central host that collects events from sensors, correlates them and generates alerts
/ Management console: Used by admin for config, reports etc.
/ Accuracy: Share of all events classified correctly\ $(TP + TN) / (TP + TN + FP
  + FN)$
/ Detection rate: Share of real attacks that are reported\
  $TP / (TP + FN)$
/ False alarm rate: Share of normal events reported as attacks\
  $FP / (FP + TN)$
/ Denning's general model:
  Exploiting vulnerabilities requires abnormal use of commands or
  instructions.
  #v(-.75em)
  #grid(
    columns: 3,
    gutter: .25em,
    [Deviation from usual actions], $->$, [anomaly detection],
    [Actions leading to break-ins], $->$, [misuse detection],
    [Act inconsistent w/ program spec], $->$, [spec-based detection],
  )

== Intruders

/ Masquerader: Not authorized, exploits legit user's account
/ Misfeasor: Legit user access resources without authorization
/ Clandestine user: Seizes supervisory control to evade auditing and access
  controls or to suppress audit collection

== Intrusion Detection System (IDS)

=== Why we need an IDS

A firewall cannot see
Allowed traffic that passes without inspection,
Users importing malware, or
Attacks that never cross the firewall.
IDS continuously monitor network and system activity to detect malware and intrusion
attempts.

=== Host-based IDS (HIDS) vs. Network IDS (NIDS)

#table(
  columns: (auto, 1fr, 1fr),
  [], [Host-based IDS], [Network IDS],
  tg[Pros],
  [
    - Effects of attack clearly visible (e.g. file modifications)
    - No problems with encrypted network data
    - Few false positives
  ],
  [
    - Broad view of all activity in the segment
    - No additional load on hosts
    - Sensors well protected (passive, no IP address needed)
  ],

  tr[Cons],
  [
    - Limited view on one host
    - Additional load on the monitored system
    - Not easily hidden - attackable
    - Untrustworthy after attack
  ],
  [
    - Hard to see result of attempts
    - Additional hardware required
    - Large traffic volumes
    - Hard to see all traffic in switched networks
  ],
)

/ Hybrid IDS: Combining host-based and network sensors

== IDS Models

#{
  set par(justify: false)
  table(
    columns: 5,
    [Model], [Knows], [Detects], [Strength], [Limitation],
    emph[Anomaly],
    [normal behavior],
    [deviations from normal],
    [unknown attacks],
    [false positives],

    emph[Misuse],
    [known attacks],
    [signature matches],
    [few false positives],
    [unknown attacks],

    emph[Specifi-\ cation-\ based],
    [correct behavior of programs],
    [violations of the specification],
    [unknown attacks on these apps],
    [specification is needed per program],
  )
}

=== Anomaly Detection

Analyzes characteristics of system, compares
with expected
/ Threshold Metrics: Anomalous if Nr. of events outside range
/ Statistical methods: Anomalous if mean/stddev outside expected interval.
  Adaptable over time $->$ aging
/ Protocol Anomaly: Protocols are small and standardized $->$ few false positives and negatives
/ System Call Tracing: Observe normal run, tracing the process, Build the database, Compare a later trace
/ Supervised learning: Starts with classified data
/ Unsupervised learning: No pre-classified data -- learns on real data.
  Assumes that anomalous data is a small part of it
/ Signature-Based Detection: Signature Database (Rule sets) $->$ Match.
  Challenges: too specific, too generic, Hard to evade: Encoding, fragmentation

== IDS Responses

- Do nothing (only reasonable if IDS is used for forensics)
- Manual intervention (slow)
- Automated intervention: Close conn, adapt firewall rules
- Prevent bad traffic from reaching systems: IPS

=== Reactive responses

/ Too late: Some packets get through before resp. takes effect
/ One packet: Single-packet attacks always get through
/ Repeatable: Same attack can be repeated
/ DoS abuse: Blocking with firewall rules can be abused

=== Intrusion Prevention System (IPS)

An IPS is an IDS with active interception capabilities
- If sensor generates an event, traffic is blocked temporarily
- If no alert is generated, traffic is forwarded
- If event results in alert, traffic is blocked, logged, discarded

=== Considerations

An IPS checks every packet -- it must be fast and precise
#procontra[
  - No attack traffic reaches target: suspicious packets are held and forwarded only if no alert is raised
  - Protects against single-packet attacks
][
  - Packets can only be held briefly
  - Resource-intensive
  - Limited correlation with other events and sensors
  - False positives lock out users
]

== IDS Evasion

Idea: Make sure IDS sees data differently than target system
/ Fragmentation: Split attack across IP fragments or packets
/ Reordering: Send packets or fragments out of sequence
/ Encoding: Represent the payload in unexpected encoding
/ Chaff: Insert junk data that target ignores but IDS analyzes

=== Fragmentation

/ Simple fragmentation: IDS sees only harmless pieces
/ Out of sequence: Fragments arrive in any order
/ Overlapping fragments: May resolve overlaps differently
/ Countering: Reassemble packets or analyze whole session

=== Encoding

There are thousands of combinations, hard to pattern match
/ Countermeasure: normalize first

// #todo[summary S51..53]
#todo[summary S53]

= IoT Security

/ IT: Information technology (PCs, srv).
  bougth by Enterprise IT
/ OT: Operational technology.
  bougth by Enterprise OT
/ PT: Personal technology (+wireless).
  bougth by Consumers
/ IoT: Sensor/actuator technology (Single-purpose+wireless).
  bougth by Consumers, IT and OT

== What is an IoT System

/ Sensor: Detects environment events/changes
/ Actuator: Moves or controls a mechanism/system
/ Software: Controls the sensors and actuators
/ Network: Channel through which the devices communicate

=== Layered Architecture

$ #sbx[Cloud] <-> #sbx[Gateway] <-> #sbx[Devices] $
Gateway structures the traffic, becomes a high-value target
/ Scale: Lots of devices, servers cannot handle all connections
/ Energy: Talking to the cloud directly would "kill" battery
/ Reach: Long-haul communication is costly
/ Security: TLS required, not all devices w/ full crypto support

// #todo[summary S54..56]

== Threat Analysis

/ Areas to secure: Systems (auth, AC), Application,
  Communication / network, Cloud, Gateway, Device
/ Threat analysis: e.g., STRIDE, MITRE ATT&CK
/ Security recommendations: Implement NIST/IETF ... guide
/ Learn from attacks: What went wrong elsewhere?
/ Design patterns: Follow proven architectures

=== Threat Modeling

- Analysis of system's vulns from the POV of an attacker
- *Identify* the risks $->$ *Quantify* likelihood and potential severity $->$
  *Prioritize* mitigation and prevention

== Security Architecture

=== Security Design Principles

/ Open design: Publishing security design must not weaken it
/ Economy of mechanism: The simpler, the better for security
/ Fail-safe defaults: Default deny instead of default accept
/ Separation of privilege: Elevated privileges require two independent conditions (e.g., two keys).
/ Complete mediation: Check every access, every time -- never cache access decisions (avoid TOCTOU gaps).
/ Least privilege: Give a program only the minimum privileges
/ Least common mechanism: Minimize mechanisms shared between users and processes
/ Defense in depth: Layers of independent defenses
/ Trust noone: Create root of trust, verify everything back to it
/ Secure the weakest link: Attackers have finite resources too

#todo[summary S57..58]
#todo[summary S59..71 diagrams]

#todo[shorten from here]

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

== Secure Boot

Secure boot is the defense against malicious firmware.
#align(
  center,
)[#sbx[Boot ROM]$->$#sbx[Bootloader]$->$#sbx[OS kernel]$->$#sbx[Application]]
/ Root of trust: ROM is immutable and holds the key,
  everything else is checked against it
/ If a check fails: Refuse to boot/fall back to recovery image
/ Limitation: proves what was loaded, not that it runs correctly

== Roots of trust in hardware

#table(
  columns: (2fr, 3fr, 3fr),
  [Type], [What it is], [Typical use],
  [#strong[T]rusted #strong[P]latform #strong[M]odule],
  [std chip; measures boot, stores keys],
  [Gateways, industrial PCs],

  [Secure element],
  [Non-tamper chip, stores keys, runs crypto],
  [Smart cards, payment, small IoT devices],

  [#strong[T]rusted #strong[E]xecution #strong[E]nv],
  [Isolated "secure world" on main CPU],
  [Phones, gateways, set-top boxes],

  [#strong[P]hysical #strong[U]ncloneable #strong[F]n],
  [Key derived from assembly differences of chip],
  [Low-cost device identity],
)

=== Remote Attestation

- $"[V]"->"[D]"$ Nonce prevents replaying an old "good" answer
- $"[D]"->"[V]"$erifier learns which software booted (Proves state)
- The guiding Standard is
  IETF RATS architecture.
- IoT platforms admit only successfully attested $"[D]"$evices

=== Secure Firmware Updates

*Vendor signs* image+manifest $->$ *Distributes* through cloud \
*Device verifies* sig+version $->$ *Installs to slot B*, A keeps
running $->$ *Reboot and check* then commit or roll back to A

/ Signed manifest: Describes image and its conditions
/ Anti-rollback: Monotonic ver ctr, no downgrade to vuln ver
/ A/B partitions: Failed update never bricks the device.
/ Staged rollout: First 1%, then everyone, stop if devices fail

== Secure Connections

=== Protection of small devices

Due to few resources: protection through gateways/net
infra
/ Turn off unneeded ports: No SNMP or Telnet
/ Fuzz test: All open ports.
/ Static code analysis: Before every release.
/ Reboot often: And use a secure boot mechanism.
/ Update securely: Everything, signed and verified updates.
/ Authenticate first: Everything before sending payload.
/ Gather tiny devices: Behind a firewall.

=== Protection of bigger devices

Bigger devices protect themselves as well.
/ Firewalls everywhere: Device, gateway, cloud interface
/ Filter + host IDS: Filter incoming traffic for known attacks
/ Allow-list: A secured list of trusted endpoints
/ Secure channel: Confidentiality, integrity, authenticity
/ Hardware protection: Use what the device offers

=== Crypto for constrained devices

#table(
  columns: (1fr, 1fr, 2fr),

  [Need], [Standard], [In one line],
  [Secure channel],
  [DTLS 1.3],
  [TLS for UDP - handshake and records for lossy links],

  [End-to-end messages],
  [OSCORE],
  [protects CoAP messages across proxies and gateways],

  [Key exchange], [EDHOC], [compact authenticated key exchange for OSCORE],

  [Lightweight cipher],
  [Ascon],
  [authenticated encryption and hashing for small microcontrollers],

  [Credentials], [PSK, raw pubkeys, certs], [from cheapest to most manageable],
)

== Network Design & Detection

IoT is an untrusted zone $=>$ DMZ/separate Zone
/ Admin from one place: Management only from mgmt zone

=== Why Endpoint Security Fails on IoT

/ No agent: Cannot install EDR/antivirus on a camera or a PLC.
/ No logs: Also closed firmware you cannot inspect.
/ No owner: "shadow IoT" bought by facilities or users.
/ No quick patch: Updates take months or never come.

=== Detecting Compromised IoT Devices

+ Discover: find every device
+ Profile: what is it? (fingerprint)
+ Baseline: learn normal traffic
+ Detect: flag deviations
+ Respond: isolate, patch, replace

/ New destinations: a camera talking to new countries or hosts
/ Volume spikes: sudden outbound floods: DDoS participation
/ Scanning: connection attempts to Telnet/SSH: bot spreading
/ Odd DNS: queries to random/newly registered domains

IoT behavior is narrow+predictable: anomaly-based detection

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

/ SBOM: Software Bill of Materials. A machine-readable inventory of the components in a product

== Radio Frequency (RF)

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

=== Wired vs Wireless

/ Encrypt every frame: Eavesdropping is passive and invisible.
/ Authenticate every frame: Not just once at login – any frame could be injected.
/ Availability = Problem: Jamming and (without PMF) deauth.

== Wi-Fi

/ STA / Supplicant: Station = client device,
/ AP: Access Point (authenticator),
/ PMK: Pairwise Master Key – long-term key (from PSK or from 802.1X),
/ PMF: Protected Management Frames -- IEEE 802.11w, encrypts certain Wi‑Fi management frames to prevent attacks like deauthentication and disassociation spoofing,
/ PTK: Pairwise Transient Key – session key for unicast traffic,
/ GTK: Group Temporal Key – shared key for broadcast/multicast traffic,
/ MIC: Message Integrity Code (= MAC in crypto terms),
/ ANonce / SNonce: Random nonces of authenticator / supplicant,
/ RSNE: Robust Security Network Element – announces supported ciphers and AKMs,
/ Key RSC: Key Receive Sequence Counter – current group-key packet number (replay protection),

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

=== SAE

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








= Privacy

#todo[differential privacy, output privacy]

/ Hard Privacy: Subject provides as little data as possible
/ Soft Privacy: Trusted controller responsible for protection

== Soft Privacy

/ Privacy policy statement: Describes the intended use of the data – the policy the company (claims it) will adhere to.
/ P3P: Privacy Preferences Project is an obsolete protocol allowing websites to declare their intended use of information they collect about web browser users.
  - Standardized XML-based format for privacy policies
  - Enables tool support, e.g., deciding whether to accept a cookie
  - E-P3P: enforces the policy by attaching it to the data within an enterprise
/ Issues: Policies can be ambiguous, No definition of how a policy should be interpreted and
  no enforcement
/ Alternatives to P3P: Global Privacy Control (GPC) – legally binding in about 12 US states; private browsing
/ Do Not Track: voluntary and mostly ignored – removed from Safari (2019) and Firefox 135 (2025)

#todo[summary S74]

= Anonymity

Being not identifiable within a set of subjects (anonymity set).
/ Unlinkability of action and identity: For example, a sender and their email are no more related after observing the communication than they were before
/ Unobservability: Any item of interest (message, event, action) is indistinguishable from any other item of interest

== Mixers

Adversary knows all senders and all receivers, but cannot link a sent
message with a received message.
/ High-Latency Anonymizers: Cascade of mixes, Large message re-sorting buffers
/ Low-Latency: No re-sorting buffers, allows interactive services e.g. SSH,
  vulnerable to global observer, anonymity drops during low traffic volume
/ Mixnet: Sequence of mixers. Even if some are exploited, one good mix
  guarantees anonymity
Chaum originally proposed textbook RSA
- Problem: Textbook RSA is deterministic (for a given public key).
  Same message → same ciphertext
- Solution: Add random string to encryption
Encryption of message $M$ under public key of $B$: ${M}_("pk"(B))$ \
Randomness for indistinguishability: ${r_0, M}_("pk"(B))$ \

#todo[summary S76..]


== Tor

- Anonymizes bidirectional TCP streams over the Internet
- Perfect forward secrecy thanks to Diffie-Hellman KEX
- Trusted directory authorities list the current onion routers
- Exit policies define hosts/ports an exit node will connect to
- Leaky-pipe circuit topology and in-band signaling: traffic can leave at any intermediate node
- Rendezvous points allow for hidden (onion) services

=== 1st vs 2nd Generation

#todo[diagrams]

#table(
  columns: 3,
  [], [1st generation], [2nd generation],

  [Request],
  [Alice picks k1–k3 and sends them in one onion],
  [Alice runs one DH handshake per hop, extending the
    circuit step by step],

  [Who makes\ the keys?],
  [Alice alone – keys travel inside the onion],
  [Alice and each relay together (DH) – keys are never sent],

  [Relay’s long-\ term key],
  [#hg[encrypts] the circuit keys],
  [only
    #hd[authenticates] the relay],

  [Relay key\ stolen later],
  [✗recorded traffic can be decrypted],
  [✓old traffic stays safe: forward secrecy],

  [Replay\ protection],
  [relays must store every onion],
  [not needed – fresh keys every time],

  [Setup cost], [one pass, no replies], [one round trip per hop],
)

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
  {
    set text(.75em)
    align(center, diagram(
      spacing: (1.5em, .25em),
      node((0.5, 0), width: 4em, height: 2em, cbx(colors.darkblue, cbx(
        colors.orange,
        cbx(colors.purple),
      ))),
      node((1.5, 0), width: 4em, height: 2em, cbx(colors.orange, cbx(
        colors.purple,
      ))),
      node((2.5, 0), width: 4em, height: 2em, cbx(colors.purple)),
      node((3.5, 0), width: 4em, height: 2em, cbx(white.transparentize(100%))),
      node((0, 1), fill: colors-l.black, [*You*\ Tor Browser]),
      edge("-|>"),
      node((1, 1), fill: colors-l.darkblue, [*Guard*\ removes $K_1$]),
      edge("-|>"),
      node((2, 1), fill: colors-l.orange, [*Middle*\ removes $K_2$]),
      edge("-|>"),
      node((3, 1), fill: colors-l.purple, [*Exit*\ removes $K_3$]),
      edge("-|>"),
      node((4, 1), fill: colors-l.comment, [*Website*]),
    ))
  }
  grid(
    columns: range(5).map(_ => 1fr),
    gutter: 0pt,
    [
      *Your ISP*
      - #tr[u use Tor]
      - #tr[ur guard]
      - #tg[what u do]
    ],
    [
      *Guard*
      - #tr[your IP]
      - #tg[dest]
      - #tg[content]
    ],
    [
      *Middle*
      - #tr[guard]
      - #tr[exit]
      - #tg[you]
      - #tg[dest]
    ],
    [
      *Exit*
      - #tr[dest]
      - #tr[content]
      - #tg[IP]
    ],
    [
      *Website*
      - #tr[exit's IP]
      - #tg[IP (unless browser leaks it)]
    ],
  )
}

#tr[red] = is known to, #tg[green] = hidden

=== Tor Management

/ Shared circuits: Many applications can share one circuit. Multiple TCP streams over one anonymous connection
/ Volunteer relays: A Tor relay does not need root privileges
/ Directory servers: Maintain lists of active onion routers, locations, current
  public keys, etc. Control how new routers join the network. Their keys ship with the Tor code

Sybil attack: An attacker creates a large number of routers – directory servers control who may join.

=== Identifiable Browser metadata

Even behind a new exit IP, three things can still identify you:
/ Cookies and cache: Survive a new circuit – a new exit IP does not help
/ Browser fingerprint: Fonts, screen size, time zone, canvas
/ JavaScript: Reads most fingerprint attributes for the website

Tor Browser: make every user look alike
- Same config for all users; letterboxing rounds window size
- Security level “Safest” disables JavaScript
- “New Identity” clears cookies+cache, builds new circuits

= Messaging

#table(
  columns: (auto, 1fr),
  [Challenges], [Desired properties],
  [
    - Offline parties (Async messaging)
    - Group chats
    - Usability
  ],
  [
    - Secure Channel
    - Perfect Forward Secrecy
    - Post-compromise security
    - Maybe: Plausible deniability
  ],
)

== Messaging Layer Security (MLS) Protocol

#todo[]

#pagebreak()

#todo[
  = Exam questions
  == 1
  - What is a use case / problem where one needs more than TLS?
  - A TLS connection uses the following cipher suite TLS_DHE_RSA_EXPORT_WITH_DES40_CBC_SHA.
    1. Explain the type of algorithms used.
    2. Is this a good choice of cipher suite?
  == 2
  - Alice encrypts a message using AES in ECB mode. The adversary sees the same ciphertext block twice. What does that mean for the message? Is there a better AES mode?
  - Do we need authentic channels in Diffie-Hellman?
  == 3
  - Why is it important to have authentic channels for the BB84 key exchange protocol?
  == 4
  - For IPSec solution you need to config the IKEv2 cipher suites. For DH the following groups are selectable:
    - Integer groups:  modp1024, modp4096
    - Elliptic curve: curve25519 (256 bits)
    - Which of the three options provide enough security? Justify your answer.
  == 5
  - W5S3
  == 6
  - What is the role of an authenticator in IEEE 802.1X and why is the name a bit misleading?
  == 7
  - Consider a state-less packet-filtering firewall protecting a DMZ. A web-sever inside the DMZ is allowed to get HTTP traffic from the outside.
    - Can this firewall prevent an SQL injection attack via HTTP GET?
  == 8
  - W8S3
  == 9
  - You are tasked with protecting an IoT system. What is your first step?
  == 10
  - A hospital installs 500 connected infusion pumps. All pumps ship with the same admin password, and Telnet is enabled for maintenance.
    - Name two threats to these pumps (asset → threat → impact). Why is a Mirai-style attack  realistic?
  == 11
  - A company uses WPA2-Personal. An attacker sits in the parking lot and does not know the passphrase.
    - What can she do to learn the passphrase – and why does WPA3-SAE prevent it?
  - In WPA2-Enterprise, where does the PMK come from, and which component from \#6 NAC delivers it to the access point?

  == 12
  - Is it better to have a small or large anonymity set? Explain.
    - Large. The anonymity set contains all parties that
      could have done a certain action (e.g., sending a
      message).
  - A message is sent through a cascade of three mixes.
    The attacker controls the first and the last mix, but not
    the middle one.
    Q) Can the attacker link sender and recipient?
    Explain.
  == 13
  - We have seen that TLS is a great protocol to establish secure
    communication channels.
    Q: Why is it a bad idea to use TLS for secure messaging?
    - TLS requires all involved parties to be online at the same time. \
      Also: TLS is two-party (no efficient groups) and, client–server,
      ends at the server – in-transit, not end-to-end encryption.

  == 14
  - Can MACsec help against wiretapping? Justify your answer. (2 pts)
    - Yes, MACsec can provide #hd[authenticity] and #hg[confidentiality] for layer 2 traffic
      between devices. (It does not hide the MAC addresses.)
]

#todo[summary slides

  - long-term keys mostly certificates (proving identity)
  - traffic key ephemeral

  == Secure Channel

  #table(
    columns: 5,
    [Protocol],
    [Layer],
    [Who is #hd[authenticated]],
    [How the key is established],
    [Protection of traffic],

    [TLS 1.3 ],
    [Transport / application],
    [Server via certificate (client optional)],
    [Ephemeral DH (ECDHE) in the handshake],
    [AEAD only],

    [IPsec ESP ],
    [Network (L3)],
    [Both peers: certificate, PSK or EAP],
    [IKEv2: DH in IKE_SA_INIT, identities in IKE_AUTH],
    [ESP, e.g. AES-GCM],

    [WireGuard ],
    [Network (L3) over UDP],
    [Both peers: static Curve25519 keys],
    [Two-message handshake, periodic rekeying],
    [ChaCha20-Poly1305],

    [MACsec ],
    [Data link (L2), hop by hop],
    [Device / user via 802.1X / EAP],
    [MSK → CAK, MKA distributes the SAK],
    [GCM-AES],

    [WPA2 / WPA3 ],
    [Data link (L2), radio],
    [Passphrase / SAE, or 802.1X (Enterprise)],
    [PMK → 4-way handshake → PTK, GTK],
    [CCMP / GCMP],

    [LoRaWAN ],
    [LPWAN link],
    [Device via per-device root key],
    [OTAA join → NwkSKey, AppSKey],
    [AES],

    [Tor ],
    [Overlay, per relay],
    [Relays only – the client stays anonymous],
    [Telescoping DH, one hop at a time (ntor)],
    [Layered (onion) encryption],

    [MLS / Signal ],
    [Application, end to end],
    [Users via identity keys / credentials],
    [KEM / DH plus ratchets, new key per epoch],
    [AEAD per message],
  )

  Partly: DNSSEC  gives only an #hd[authentic] channel – signed data, no confidentiality. IoT (#9/10) chains channels hop by hop (BLE / Zigbee to the gateway, TLS to the
  cloud) – or protects end to end with object security (OSCORE).

  Takeaway  Same recipe everywhere : #hd[authentic] channel → key exchange →
  #hd[authenticated] #hg[encryption]. QKD  only replaces the key
  exchange.

  == Key Hierarchies
  #table(
    columns: 4,
    [Long-term credential], [Session / root key], [Traffic keys], [TLS ],
    [Server certificate], [(Pre)master secret], [Session keys], [MACsec ],
    [EAP credential], [CAK (from MSK)], [SAK, rotated per SA], [WPA2/3-Ent. ],
    [EAP credential],
    [PMK (= MSK)],
    [PTK + GTK (4-way handshake)],
    [WPA2-Personal ],

    [Passphrase], [PMK], [PTK + GTK], [IKEv2 ],
    [Certificate / PSK], [IKE SA], [CHILD SAs (AH / ESP)], [LoRaWAN ],
    [AppKey / NwkKey], [Join (OTAA)], [NwkSKey, AppSKey], [DNSSEC ],
    [KSK (2–5 years)], [ZSK (≈ 90 days)], [RRSIG on each RRset], [Tor ],
    [Relay onion key],
    [Per-hop key (ntor DH)],
    [One encryption layer per hop],
    [MLS ],

    [Identity key], [Epoch secret], [Message keys (ratchet)],
  )

  Takeaway  Why: limit what one key exposes, rekey cheaply, and get forward secrecy (ephemeral DH) – ratchets (#13) add post-
  compromise security.


]

#todo[exercises]
#todo[conclusions]
