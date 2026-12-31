#import "../lib.typ": *
#import "./info.typ": info

#show: cheatsheet.with(..info)
#let hd = highlight.with(fill: colors-l.darkblue)
#let hg = highlight.with(fill: colors-l.green)
#let hp = highlight.with(fill: colors-l.purple)
#let hc = highlight.with(fill: colors-l.comment)

= TLS

#todo[CySec, summary]

#tr(box([Encryption]))\_#td(box([KEX]))\_#tg(box([Signature]))\_WITH\_#tp(box([Bulk
  encryption]))\_#ty(box([MAC]))

= Cyptography

#todo[CySec, summary]

== Quantum cryptography

- Quantum PC could #tr[break *asymmetric*] but
  #tg[not *symmetric*]
- QKD's security is based on physical properties of quantum systems instead of
  math problems.
/ Quantum Cryptography: Using quantum effects to do cryptography. Example: Quantum Key Exchange BB84
/ Post-Quantum Cryptography: Secure cryptography even if quantum computers
  exist. Example: ML-KEM
/ No cloning theorem: No photons duplication, prevents MitM
/ Simplified protocol: For $1..k$:
  + Alice selects random bit $b$
  + Alice sends $b$ using random base (+ or x)
  + Bob measures photon with random base (+ or x)
  Bob and Alice exchange information on used bases over authentic channel.
  They know which photons Bob measured correctly.
  They have a common bit-string.
  Without eavesdropping error rate $approx$ 0%, otherwise $approx$ 25%

#todo[diagrams?]

= IPsec

#todo[headers?]

Protocols that allow secure communication over IP networks.
Confidentiality and/or authenticity & integrity of IP packets.

/ ICV: Integrity Check Value
/ Authentication Header (AH): Protocol to protect the
  #hd[integrity/authenticity] of both payload and header data.
  Provides (optional) replay protection, no confidentiality.
/ Encapsulating Security Payload (ESP): Protocol to protect the
  #hg[confidentiality] and #hd[integrity/authenticity] (ICV) of payload data.
  Provides (optional) replay protection.
/ Transport mode: Protects IP packets directly.
  - The IP traffic is intended for the IPsec endpoints
  - End-to-end security, but transparent for applications
/ Tunnel mode: IP packets are packed into a new IP packet (as payload) which is
  then protected.
#todo[difficulties transport/tunnel mode, shorten this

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
]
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
  )
  #let decide = (p, d) => decide(p, box(width: 6em, d), width: 7em)
  #align(center, diagram(
    spacing: (4em, 3em),
    start((0, 0), [Outbound IP packet]),
    next(),
    decide((1, 0), [Match found in SPD?]),
    no((0, 1)),
    yes(),
    decide((1, 1), [Determine Policy]),
    next(stroke: colors.red, label: tr[DISCARD], bend: 45deg),
    next((2, 1), stroke: colors.orange, label: to[PROTECT], bend: -45deg),
    next((1, 2), stroke: colors.green, label: tg[BYPASS]),
    end((0, 1), [Discard Packet]),
    decide((2, 1), [Match found in SAD?]),
    no(bend: 20deg),
    yes((2, 2)),
    desc((2, 0), [Internet key exchange]),
    next((2, 1), bend: 20deg),
    desc((2, 2), [Process (AH/ESP)]),
    next(),
    end((1, 2), [Forward packet via IP]),
  ))

  === Handling of inbound packets

  #align(center, diagram(
    spacing: (4em, 3em),
    start((0, -1), [Inbound IP packet]),
    next(),
    decide((0, 0), [Packet type?]),
    next(label: [IP]),
    next((1, 1), label: [IPsec]),
    decide((1, -1), [BYPASS in SPD?]),
    no((1, 0)),
    yes((2, 0)),
    decide((1, 1), [Match in SAD?]),
    no(),
    yes((2, 1), bend: 20deg),
    end((1, 0), [Discard packet]),
    desc((2, 1), [Process (AH/ESP)]),
    next(),
    end((2, 0), [Send packet one layer up]),
  ))
]

== Internet Key Exchange v2 (IKEv2)

$
  underbrace("INIT" -> "AUTH", "Initial Exchanges") -> "Child SA Exchange" -> "Child SA Ex.."
$

#todo[summary S22,23 diagram]

- Protocol for key exchange. Creates SA for IKE transport (IKE-SA) and ESP or AH
  traffic (CHILD-SA), per Initiator and Responder. Transmitted over UDP:500.
- IKEv2 uses PRF to derive key material (depends on cipher suite, e.g.
  AES-CMAC). PRF inputs comes from Existing key material, Nonce, DH
  key exchange (ephemeral key).

/ IKE_SA_INIT: Negotiate security params + DH key exchange
/ IKE_AUTH: Verifies identities, establishes first CHILD_SA
  - ID of peers verified through Signatures or
    Symmetric MAC if using a pre-shared-key
  - Authenticity of the IKE_INIT messages is verified as well
  - Instead of AUTH one can use Extensible Auth (EAP)
    - Initiator omits AUTH field, usually used to authenticate an initiator, uses additional exchange IKE_AUTH msgs
/ INFORMATIONAL: Ctrl msgs, event notify, SA deletion
/ CREATE_CHILD_SA: On new Child-SA/rekeying of Child-SA/IKE-SA.
  Based on existing keys, optional DH rekeying
/ PRF: Pseudo Random Function
/ KDF: Key Derivation Function

== NAT

AH is incompatible as IP addr. are authenticated.
/ ESP:
  / PAT: Encrypted payload UDP/TCP $=>$ NAT cannot change it
  / 1to1 NAT: TCP/IPv6 UDP checksums break on IP swap
/ IKE: Using IP addresses as identifier (IKEv1) causes issues.
  Responder needs to accept packets from non 500 port.

=== NAT-T and IPsec

#let sbx = box.with(stroke: .5pt + colors.fg, inset: .25em)
#let csbx = sbx.with(fill: colors-l.comment)
#let psbx = sbx.with(fill: colors-l.purple)
#let gsbx = sbx.with(fill: colors-l.green)
#let dsbx = sbx.with(fill: colors-l.darkblue)

/ UDP-Encapsulation of IPsec ESP Packets:
  UDP-Header between IP-Header and ESP-Header.
  src+dest port: 4500 \
  #sbx[IP Hdr]#csbx[UDP Hdr]#psbx[ESP Hdr]#sbx[Payload]#psbx[ESP Trailer]#psbx[ICV]

/ IKEv2 can (optional):
  Detect NAT, Negotiate UDP-Encapsulation (IKE+ESP),
  src+dst port: 4500, reply to arbitrary port \
  #sbx[IP Hdr]#csbx[UDP Hdr]#psbx[Non-ESP Marker]#psbx[IKE]

= Wireguard

Fast, Modern, Secure, Free, Open Source VPN Tunnel.
/ Symmetric:
  *ChaCha20* (encryption), *Poly1305* (auth), using AEAD,
  *BLAKE2s* (hashing + keyed hashing)
  *SipHash24* (hashtable keys)
  *HKDF* (key derivation)
/ Asymmetric: *Curve25519* (ECDH), pub+priv keys are for DH
+ Both parties generate DH key pair
+ Exchange pubkeys with each other (manually)
+ Each p's config maps other p's pubkey to
  AllowedIPs
+ On connection $->$ exchange handshake to verify others ID
$ "Handshake" -> "Data Exchange" ... "Rekeying" -> "Data Exchange" $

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
  encrypted under combination of initiator's ephemeral key +
  responder's pre-known static public key
/ Encrypted Timestamp (TAI64N): 12 Byte, replay protection

== Second Handshake Message

/ Ephemeral (pubk): Responder one-time session key, plain
/ Encrypted Empty (payload): Proof of key possession

== Key Derivation

Conceptually DH + KDF as in IKE, but overall design
simpler
- Long-term keys are used for authentication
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
/ DANE: DNS-Based Auth of Named Entities. Browser checks TLSA
  record for public fingerprint of a cert that user marked as safe.
  Allows X.509 certs to be bound to DNS names using DNSSEC
  to auth TLS client and server without CA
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
      - #highlight(fill: colors-l.darkblue)[256] $->$ ZSK
      - #highlight(fill: colors-l.purple)[257] $->$ KSK with secure
        entry point (SEP) flag set
    ],
    [
      - 5 $->$ SHA-1 + RSA
      - 8 $->$ SHA-256 + RSA
      - 10 $->$ SHA-512 + RSA
      - #highlight(fill: colors-l.green)[13] $->$ SHA-256 + ECDSA
      - 14 $->$ SHA-384 + ECDSA
    ],
  )
/ Resource Record Signature (RRSIG): RRset signature
  #{
    show raw: set text(.75em)
    show "20261107122148": highlight.with(fill: colors-l.green)
    show "20260922112148": highlight.with(fill: colors-l.green)
    show "26104": highlight.with(fill: colors-l.darkblue)
    ```
    switch.ch.		22738	IN	RRSIG	DNSKEY 13 2 86400
                  20261107122148 20260922112148 26104 switch.ch.
                  EaV/x682PtXs8eIih9nNxTqXNjnRwY1U6Cv2s+T8NWkQ==
    ```
  }
  #table(
    columns: 2,
    highlight(fill: colors-l.green)[Sig Expiration and Inception],
    highlight(fill: colors-l.darkblue)[Key Tag Field],

    [Sig is not valid before Inception/after Expiration date],
    [Contains the key tag of the key which signed the RRset],
  )
/ Denial of existence: Authenticate non-existent domain resp.
/ Next Owner Name (NSEC): #tr[Allows enumerating zone data]
  #[
    #show raw: set text(.75em)
    #show "nsec3.switch.ch": highlight.with(fill: colors-l.green)
    #show "25876": highlight.with(fill: colors-l.darkblue)
    #show "ns2.switch.ch": highlight.with(fill: colors-l.darkblue)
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

#todo[summary S27,28 diagram?]
#todo[summary S30..32]

= Network Access Control (NAC)

Provides authentic channel on data link layer. Auth doesn't happen at
authenticator (enforcement point) but at server.
Authenticates users, determines what data they
can access/actions they can perform,
health of device is checked.

#todo[diagrams summary S29..32]

== Port-Based NAC - IEEE 802.1X

/ EAP: Extensible Authentication Protocol
/ EAPOL: EAP over LAN
/ #tp[MSK]: EAP Master Session Key.
  Established between supplicant and authenticator after successful
  #tg[authentication]
/ PAE: Port Access Entity. 802.1X Supplicants and Authenticators are PAEs
/ Authentication Server [AS]: The device that handles authentication, authorization,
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
The actual EAP identity exchange and authentication is occurring between
[S] and [AS]. The authentication can be initiated by either [A] or [S]:
/ Authenticator [A]: If the link state changes from down to up or periodically as
  long as the port remains up and unauthenticated. The switch sends an
  EAP-request/identity frame to the endpoint to request its identity
/ Supplicant [S]: Triggers [A] to request an identity by sending an
  `EAPoL_Start` message at any time.

== Extensible Authentication Protocol (EAP)

EAP provides protocol to encapsulate different auth methods

=== Native mode

/ EAP-MD5: Uses MD5 to hide the credentials in a
  hash. Does not have a mechanism for mutual authentication. The
  server validates the client, but the client does not authenticate the server.
/ EAP-TLS: Uses TLS to provide the secure identity transaction through X.509
  certificates#comment[, which provide strong authentication. It's an open IETF standard.
    Authentication occurs automatically, with no intervention by user, there's no
    dependency on user password. Autonomous enrollment benefits from this (IoT
    devices can each have their certificate instead of username/password)]

=== Tunneled mode

Form encrypted tunnel, then transmit credentials with
native EAP within.

/ Inner identity: User/device's actual credentials sent with
  native EAP
/ Outer identity: Typically set to "anonymous", the identity that is
  used between [S] and [AS] for initial TLS tunnel setup

#comment[
  Cisco ISE is able to read that outer identity and use it to help make identity
  store selection decisions. Most supplicants (except e.g. Android) will hide this
  option from the end user, and only administrators see the outer identity.
]

==== Protected EAP (PEAP)

Forms encrypted TLS tunnel between client and server, using the X.509
certificate on the server. After the tunnel has been formed, PEAP uses one of
the following EAP types as an inner method for authenticating the client using
EAP within the outer tunnel.
/ MSCHAPv2: Most common inner method, allows for simple
  transmission of username and password to the RADIUS server.
/ PEAP: Capable of using EAP-TLS as an inner method but it is rarely used

==== Flexible Authentication via Secure Tunneling (EAP-FAST)

Allows faster re-authentications, faster wireless roaming. It forms a TLS outer
tunnel, then transmits client credentials within. It has
the ability to use Protected Access Credentials (PACs). A PAC is
like a secure "cookie", stored locally on the host as "proof" of a successful
authentication.
/ EAP-MSCHAPv2: The most common inner method
/ EAP-TLS: Popular with EAP-Chaining (Authenticating Computer + User)

== Secure Device Identity (DevID) - IEEE 802.1AR-2018

A DevID is cryptographically bound to a device and supports authentication of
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

/ EAP-TLS Authentication: Device auth can be based on its DevID cert.
/ Consumer Devices: Similar but more secure than access control based on a MAC
  address list (can be spoofed). A switch, router or access point can
  allow access based on a registered commonName (CN), serialNumber (SN) or a
  subjectAltName contained in the DevID certificate.
/ Enterprise Devices: Similar to consumer device use case but DevID is usually registered
  with central AAA server
/ DevID Module based on TPM:
  TPMs have unique non-erasable Endorsement Key (EK) to which DevID secrets
  and credentials can be bound

== Media Acccess Layer Security (MACsec) - IEEE 802.1AE

Network security standard, operates at the medium access control layer,
defines connectionless data confidentiality and integrity for media access
independent protocols.

/ CA: Connectivity Association, "in group" allowed to read msgs
/ SecY: MAC Security Entity
/ CAK: CA Key, shared between MAC Security Entities in a CA
/ SC: Secure Channel, from one party to all the others. $n$ entities=$n$
  channels
/ SA: Secure Association, like in IPSec IKE

Each SC comprises a succession of SAs each with a different SAK (SA Key) (for
rekeying).

#todo[summary S33 diagrams + todos]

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
Techniques used to control authorized access:
/ Service control (original use): e.g. https
/ Direction control: e.g. ftps inbound only
/ User control: e.g. rdp only in corporate net for internal users
/ Behaviour control: e.g. SPAM filtered out of email protocols
Types of setups:
/ Bastion host: Critical hardened server, for application/circuit level gateways
/ Single Bastion Inline: Firewall between internal and external
  router, stateful filters/application proxies
/ Single Bastion T: Has additional network interface (DMZ)
/ Double Bastion Inline: DMZ between 2 bastion firewalls
/ Firewall-on-a-Stick: One interface with VLAN trunk
/ Personal FW / Host-Resident FW: Firewall is on machine
#todo[summary S37 diagrams]
Types of firewalls:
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

#table(
  columns: 3,
  [Name], [Description], [Countermeasure],
  emph[IP address\ spoofing],
  [Spoof internal source IP address when transmitting from outside],
  [Discard if the packet arrives on an external interface],

  emph[Source\ routing\ attacks],
  [Specify route for packet to take across internet to bypass security measures],
  [Discard all packets that use this option],

  emph[Tiny\ fragment\ attacks],
  [Use IP fragmentation option to create extremely small
    fragments and split TCP header],
  [Enforce that first fragment must contain predefined minimum amount of TCP header],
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
    columns: (1.75fr, 1fr, 1fr, 1fr, 1fr),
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
    [NGFW+TLS insp, app proxy, WAF],
    table.cell(colspan: 4)[decrypts $->$ sees the data (e.g. SQL injection)],
  )
}

= Intrusion Detection

#align(
  center,
)[#sbx[*Agent* log]$->$#sbx[*Director* analyze]$->$#sbx[*Notifier* take action]]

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

== Intruders

/ Masquerader: Not authorized, exploits legit user's account
/ Misfeasor: Legit user access resources without authorization
/ Clandestine user: Seizes supervisory control to evade auditing and access
  controls or to suppress audit collection

== Principles

/ Denning's general model:
  Exploiting vulnerabilities requires abnormal use of commands or
  instructions. \
  Deviation from usual actions #h(1fr) $->$ anomaly detection \
  Actions leading to break-ins #h(1fr) $->$ misuse detection  \
  Actions inconsistent with spec of privileged programs #h(1fr) $->$
  specification-based detection

== Intrusion Detection System (IDS)

=== Why we need an IDS

A firewall cannot see:
- Allowed traffic that passes without inspection
- Users importing malware
- Attacks that never cross the firewall
IDS continuously monitor network and system activity to detect malware and intrusion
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

/ Too late: Some packets always get through before response takes effect
/ One packet: Single-packet attacks always get through
/ Repeatable: Same attack can be repeated
/ DoS abuse: Blocking with firewall rules can be abused

=== Intrusion Prevention System (IPS)

An IPS is an IDS with active interception capabilities
- If sensor generates an event, traffic is blocked temporarily
- If no alert is generated, traffic is forwarded
- If event results in alert, traffic is blocked, logged, discarded

=== Considerations

#procontra[
  - If operated correctly, no attack traffic reaches the target: suspicious packets are held and forwarded only if no alert is raised
  - Protects against single-packet attacks
][
  - Packets can only be held very briefly, so legitimate communication is not noticeably delayed
  - Resource-intensive: analysis in near-real time
  - Limited correlation with other events and sensors
  - False positives lock out legitimate users (an IDS only registers them)
]

An IPS checks every packet -- it must be fast and precise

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

#todo[summary S51..53]

= IoT Security

/ IT: Information technology (PCs, servers -- wired).
  bougth by: Enterprise IT
/ OT: Operational technology (medical machinery -- wired).
  bougth by: Enterprise OT
/ PT: Personal technology (smartphones -- wireless).
  bougth by: Consumers (employees)
/ IoT: Sensor / actuator technology (Single-purpose device -- wireless).
  bougth by: Consumers, IT and OT

== What is an IoT System

/ Sensor: Detects environment events/changes
/ Actuator: Moves or controls a mechanism/system
/ Software: Controls the sensors and actuators
/ Network: Channel through which the devices communicate

=== Layered Architecture

$ #sbx[Cloud] <-> #sbx[Gateway] <-> #sbx[Devices] $
/ Scale: There are many times more devices than clients -- servers cannot handle that many connections
/ Energy: Talking to the cloud directly would "kill" battery-powered devices.
/ Reach: Long-haul communication is costly
/ Security: TLS is required, not all devices have full cryptographic support
Gateway structures the traffic -- and becomes a high-value target itself.

#todo[summary S54..56]

== Threat Analysis

#comment[
  === Where to start

  / Areas to secure: Systems (authentication, access control), Application,
    Communication / network, Cloud, Gateway, Device

  Approaches:

  / Threat analysis: e.g., STRIDE, MITRE ATT&CK
  / Security recommendations: Implement NIST, IETF, ... guidance
  / Learn from attacks: What went wrong elsewhere?
  / Design patterns: Follow proven architectures
]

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
/ Trust no one: Establish root of trust, verify everything back to it
/ Secure the weakest link: Attackers have finite resources too -- they go for the weakest link.

#todo[summary S57..72]

= Privacy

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
- Perfect forward secrecy thanks to Diffie-Hellman key exchanges
- Trusted directory authorities list the current onion routers
- Exit policies define the hosts and ports an exit node will connect to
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
  [encrypts the circuit keys],
  [only authenticates the relay],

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
    - Yes, MACsec can provide authenticity and confidentiality for layer 2 traffic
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
    [Who is authenticated],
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

  Partly: DNSSEC  gives only an authentic channel – signed data, no confidentiality. IoT (#9/10) chains channels hop by hop (BLE / Zigbee to the gateway, TLS to the
  cloud) – or protects end to end with object security (OSCORE).

  Takeaway  Same recipe everywhere : authentic channel → key exchange → authenticated encryption. QKD  only replaces the key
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
