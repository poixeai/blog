---
title: "NIST deprecates P-256 and Ed25519: new dates for 2027, 2028 and 2032, and what four AI API handshakes show today (December 2026)"
pubDatetime: 2026-12-31T04:35:00Z
modDatetime: 2026-12-31T04:35:00Z
description: "On December 30, 2026 five US agencies named four cryptographic families after math findings by US frontier AI labs, and NIST put new dates on its transition page: P-256 and Ed25519 are deprecated now and disallowed for new signatures and key establishment after December 31, 2027. RSA and P-384 follow in 2028, everything quantum-vulnerable in 2032. OpenSSH 10.7 already changed its default key type to P-384. Plus an openssl check of api.poixe.com, api.anthropic.com, api.openai.com and api.deepseek.com."
tags: [nist, cryptography, post-quantum, tls, security]
draft: false
ogImage: "../../../assets/images/blog/nist-p256-ed25519-deprecated-cover.png"
---

![NIST Cryptographic Algorithm Transitions page, updated December 30, 2026](../../../assets/images/blog/nist-p256-ed25519-deprecated-cover.png)

*NIST's new "Cryptographic Algorithm Transitions" page, updated December 30, 2026. Screenshot taken December 31, 2026.*

For three weeks the cryptography crowd had been reading tea leaves from a December 2 joint statement that warned about "novel findings" without naming a single algorithm. On **December 30, 2026** the same five agencies — ODNI, the Office of the National Cyber Director, NSA, CISA and NIST — published the follow-up, and this time they listed the algorithms.

The short version: **P-256 and Ed25519 are now deprecated.** NIST recommends moving off every elliptic curve smaller than 384 bits now, and disallows them for new signatures and new key establishment after **December 31, 2027**. That is a year from now.

## The four families the statement names

| Family | What the agencies say | Where you still see it |
|---|---|---|
| DSA (Digital Signature Algorithm) | Most vulnerable — mitigate immediately | old SSH host keys (`ssh-dss`), legacy devices |
| Deprecated Diffie-Hellman groups (IKE groups 22, 23, 24) | Most vulnerable — mitigate immediately | site-to-site VPN configs |
| Elliptic Curve Pairing-based cryptography | Most vulnerable — mitigate immediately | some ZK and blockchain schemes |
| Prime-field curves other than P-384 / P-521 — "such as EC DH P-256, EC DSA P-256, or Ed25519" | Transition quickly | TLS certificates, key exchange, code signing, SSH keys |

"Mitigated immediately" means moving to approved algorithms, adding compensating controls, or layering protection until the replacement is in place. "Transition quickly" comes with the NIST calendar below and no other deadline.

![NSA press release: USG Follow-Up Joint Statement on Post-Quantum Cryptography, December 30, 2026](../../../assets/images/blog/nist-p256-ed25519-deprecated-2.png)

*The NSA press release page for the December 30, 2026 statement, screenshot on December 31, 2026.*

## The NIST dates, in one table

NIST's new page says its statuses and dates **supersede** the transition guidance in SP 800-131A and NIST IR 8547, so treat the old documents as history.

| Effective | Status |
|---|---|
| Now | Elliptic curves under 384 bits, including P-256 and Ed25519, are deprecated. Finite-field Diffie-Hellman and MQV with FIPS 186-type parameters are disallowed. |
| After December 31, 2027 | Those curves are disallowed. Exception: verifying old signatures and recomputing keys for information that is already protected. |
| After December 31, 2028 | Other quantum-vulnerable public-key algorithms — RSA, and curves P-384 and larger — are deprecated. |
| After December 31, 2032 | Quantum-vulnerable public-key algorithms are planned to be generally disallowed. |

AES and SHA-2 are not on the list. Neither is anything that gets used for symmetric encryption. This is about public-key algorithms, and about the signatures and key exchanges built on them.

## What the statement does not say

- It does not name the labs, the papers, or the findings. The phrase used is "U.S. frontier SI labs".
- It does not document an attack on a deployed system, and says "our assessment has not changed" from December 2 — the earlier statement's line was that there is no immediate and widespread threat.
- Officials did not say whether adversaries have reproduced the results, per press reports from the briefing.
- It does not say P-256 or Ed25519 are broken. Deprecated is not the same word as broken, and NIST says it remains confident in its post-quantum standards: ML-KEM (FIPS 203), ML-DSA (FIPS 204) and SLH-DSA (FIPS 205).

Why the hurry then? NIST gives two reasons for the earlier dates: continued progress toward a cryptanalytically relevant quantum computer, plus the cryptanalytic advances the AI labs disclosed. Executive Order 14412, "Securing the Nation Against Advanced Cryptographic Attacks", signed in June 2026, is cited in both documents. The Hacker News notes that NIST's October transition report had planned to deprecate these curves only after 2030 and disallow them after 2035 — this schedule moves the 2027 cutoff eight years earlier.

The UK's NCSC did not move its own dates; its chief executive said the US update "does not change the calculus on PQC migration".

## OpenSSH got there first

Two days before the statement, **OpenSSH 10.7** (released 2026-12-28) shipped what its release notes call the project's "initial response to the growing uncertainty about classical cryptography, especially Finite Field cryptography and Elliptic Curve cryptography in 256-bit prime fields". The concrete changes:

- `ssh-keygen` now generates **ECDSA P-384** keys by default, instead of Ed25519.
- New default signature preference favours post-quantum hybrids: `ssh-mldsa44-ed25519` and `ssh-mldsa87-p384`.
- ES384 FIDO security keys are added as a "short-term migration option away from ECDSA NIST P-256 and Ed25519 FIDO credentials".

If you generate SSH keys this week on 10.7, you get P-384 without asking. If you were relying on Ed25519 being the default, your next key is a different type.

## What four AI API endpoints do right now

This is easy to check yourself. From one Linux box on 2026-12-31, using OpenSSL's `s_client` through a proxy, the four endpoints below all negotiate TLS 1.3, and all still present P-256 or RSA certificates:

| Endpoint | TLS 1.3 key exchange | Certificate key | Issuer |
|---|---|---|---|
| api.poixe.com | X25519MLKEM768 (hybrid PQ) | ECDSA P-256 | Google Trust Services WE1 |
| api.anthropic.com | X25519MLKEM768 (hybrid PQ) | ECDSA P-256 | Google Trust Services WE1 |
| api.openai.com | X25519MLKEM768 (hybrid PQ) | ECDSA P-256 | Google Trust Services WE1 |
| api.deepseek.com | X25519 (253 bits, not hybrid) | RSA 2048 | TrustAsia DV TLS RSA CA 2025 |

Two things to read out of that table. First, the **key exchange** for three of the four is already the hybrid X25519MLKEM768, the default in current browsers — that part of the migration is further along than the headlines suggest. Second, the **certificate signature** is still ECDSA P-256 on all three, which is exactly the "EC DSA P-256" example in the statement. Certificates rotate every few months, so that is the part a CA has to fix; you mostly inherit it.

The copy-paste check, for any HTTPS host:

```bash
openssl s_client -connect api.poixe.com:443 -servername api.poixe.com </dev/null 2>/dev/null \
  | grep -E 'Negotiated TLS1.3 group|Peer signature'
openssl s_client -connect api.poixe.com:443 -servername api.poixe.com </dev/null 2>/dev/null \
  | openssl x509 -noout -text | grep -E 'NIST CURVE|ASN1 OID|Public-Key'
```

If your own service still issues P-256 certificates or sets `ecdh_curves=P-256` in nginx, that line is now on NIST's deprecation list. Moving the *edge* to P-384 and hybrid key exchange is a config change most teams can finish before the 2027 cutoff, which is what OpenSSH just did in its own defaults.

## What to do, in order

1. **Find the three immediate ones first.** DSA signing in old devices, IKE groups 22–24 in VPN proposals, pairing-based schemes in any ZK library you ship.
2. **Separate "signs" from "verifies".** Systems that only verify existing signatures are allowed to keep doing so after 2027. Systems that create new signatures or set up new keys with P-256 or Ed25519 are the ones with a deadline.
3. **Match the replacement to the job.** ML-KEM for key establishment, ML-DSA or SLH-DSA for signatures. Hybrids such as X25519MLKEM768 are the practical interim step. P-384 or RSA-3072 buy time to the end of 2028, not a destination.
4. **Inventory first, then buy time.** NIST's page now ships its transition table as JSON and CSV, so the mapping from "algorithm + parameter set + use" to a date can go straight into a script.

If you just want to know whether the gateway you call is already on the hybrid key exchange, the one-liner above answers it in a second — the same command works for any OpenAI-compatible endpoint, including the Poixe AI gateway at `api.poixe.com` ([docs](https://docs.poixe.com)).

## Sources

Official:

- NSA, [USG Follow-Up Joint Statement on Post-Quantum Cryptography](https://www.nsa.gov/Press-Room/Press-Releases-Statements/Press-Release-View/Article/4687735/usg-follow-up-joint-statement-on-post-quantum-cryptography/) (December 30, 2026)
- NIST, [USG Follow-Up Joint Statement on Post Quantum Cryptography](https://www.nist.gov/news-events/news/2026/12/usg-follow-joint-statement-post-quantum-cryptography) (December 30, 2026)
- NIST CSRC, [Cryptographic Algorithm Transitions](https://csrc.nist.gov/projects/crypto-transitions) (created December 23, 2026; updated December 30, 2026)
- NIST CSRC, [Accelerating Cryptographic Algorithm Transition Timelines](https://csrc.nist.gov/News/2026/accelerating-cryptographic-algorithm-transition) (December 30, 2026)
- OpenSSH, [release notes for 10.7](https://www.openssh.com/txt/release-10.7) (released December 28, 2026)
- UK NCSC, [NCSC statement on algorithms requiring post-quantum cryptography migration](https://www.ncsc.gov.uk/news/statement-on-algorithms-requiring-post-quantum-cryptography-migration)

Third-party:

- The Hacker News, [NSA, CISA Urge Immediate Action on 3 Cryptographic Systems After AI Discoveries](https://thehackernews.com/2026/12/nsa-cisa-urge-immediate-action-on-3.html) (December 31, 2026) — the comparison with the October 2026 NIST transition report
- SiliconANGLE, [US agencies name the cryptographic algorithms most at risk from AI lab discoveries](https://siliconangle.com/2026/12/30/us-agencies-name-the-cryptographic-algorithms-most-at-risk-from-ai-lab-discoveries) (December 30, 2026)
- TLS handshake measurements: `openssl s_client` from this site's server on 2026-12-31 (OpenSSL client, default cipher and curve preferences, via HTTP CONNECT)
