---
title: "Claude API TLS handshake error: Anthropic's certificates move to P-384 keys — how to check your client or proxy (December 2026)"
pubDatetime: 2026-12-18T21:06:00Z
modDatetime: 2026-12-18T21:06:00Z
description: "Anthropic's December 18 release note says the TLS certificates for api.anthropic.com, platform.claude.com and claude.ai are changing to P-384 keys, and TLS 1.3 will be required later. Here is what changed, a copy-paste test that reproduces the 'wrong curve' error, which clients and proxies break, and how to fix it."
tags: [claude-api, tls, troubleshooting, api-relay]
draft: false
ogImage: "../../../assets/images/blog/claude-api-tls-p384-certificate-cover.png"
---

![Claude Platform release notes for December 18, 2026, showing the TLS P-384 certificate entry](../../../assets/images/blog/claude-api-tls-p384-certificate-cover.png)

*The December 18, 2026 entry in the Claude Platform release notes, checked December 19, 2026.*

If your Claude API client starts failing at the TLS layer before any HTTP status comes back — `wrong curve`, `handshake failure`, `no protocols available` — this is the change to look at. On **December 18, 2026**, Anthropic added this line to the Claude Platform release notes:

> The TLS certificates for the Claude API, Claude Console, and claude.ai are changing to P-384 keys. Most clients need no changes. If your client or proxy uses TLS 1.2 without P-384, enable TLS 1.3 (recommended) or P-384 now. The Claude API will require TLS 1.3 in the future. If you pin our certificates, check your pins.

The API errors page now has a dedicated **TLS handshake errors** section with the same wording plus a test: request `https://code.claude.com/docs`, which already uses P-384, with the same client, proxy and TLS settings you use for Claude.

![Anthropic's TLS handshake errors section: test for P-384 support using code.claude.com/docs](../../../assets/images/blog/claude-api-tls-p384-certificate-2.png)

*The new section on platform.claude.com/docs/en/api/errors. Source: Anthropic documentation.*

## Where the certificates stand today

Measured from the command line on **December 19, 2026** (05:00 CST):

| Host | Leaf key | Issuer / note |
|---|---|---|
| `api.anthropic.com` | ECDSA **P-256** | Google Trust Services WE1, valid Nov 19, 2026 – Feb 17, 2027 |
| `claude.com` | ECDSA **P-256** | Google Trust Services |
| `code.claude.com` | ECDSA **P-384** | Let's Encrypt YE2 — Anthropic's designated P-384 test host |

So the rollout is not finished as of this check: `api.anthropic.com` still presents a P-256 leaf. Treat the release note as advance notice, not as something that only matters next year — the test host is live now, and Anthropic says TLS 1.3 will eventually be mandatory.

## Who actually gets hit

Most people never see this. You are at risk if any hop between your code and Anthropic:

- Uses **TLS 1.2 with a curve list that does not include P-384** — old OpenSSL builds, embedded TLS stacks, older HTTP libraries pinned to a single curve.
- **Inspects TLS traffic** (corporate proxy, antivirus, an old Clash/Surge-style core, `mitmproxy`, an API gateway that terminates and re-originates TLS) and its own client is the one failing the handshake.
- **Pins Anthropic's leaf or intermediate certificate.** Rotating to a new key breaks every pin on the chain, including pins you did not realize your proxy had.
- Sits behind a **self-hosted reverse proxy** (nginx, Caddy, cloudflared) that talks upstream with an old TLS configuration.

If you call `api.anthropic.com` straight from current curl, Node, Python or Go, the handshake negotiates TLS 1.3 and nothing changes.

## Reproduce it on purpose

You can see exactly what a breakage looks like using the host Anthropic points at. On a modern OpenSSL (3.5.5 here, curl 8.18.0):

```bash
# Which key curve does the test host use? Expect NIST CURVE: P-384
openssl s_client -connect code.claude.com:443 -servername code.claude.com </dev/null 2>/dev/null \
  | openssl x509 -noout -text | grep -E 'Issuer:|NIST CURVE'

# Force TLS 1.2 + only P-256: this is the failure, verbatim
echo | openssl s_client -connect code.claude.com:443 -servername code.claude.com \
  -tls1_2 -curves prime256v1 2>&1 | grep -E 'wrong curve|Cipher is'

# TLS 1.2 with P-384 enabled: succeeds
echo | openssl s_client -connect code.claude.com:443 -servername code.claude.com \
  -tls1_2 -curves secp384r1 2>&1 | grep -E 'Cipher is|Protocol'
```

Results on December 19, 2026:

| Client test | Result |
|---|---|
| TLS 1.2, `prime256v1` only | `error:0A00017A:SSL routines:tls12_check_peer_sigalg:wrong curve` — handshake fails, `Cipher is (NONE)` |
| TLS 1.2, `secp384r1` | Handshake OK, `ECDHE-ECDSA-AES128-GCM-SHA256` |
| TLS 1.3 | Handshake OK |

If your client prints `wrong curve` in that second test, it will break on the real API once the certificate switches. If all three pass, you are fine.

## Check the client you actually call Claude with

Anthropic's instruction is to test `https://code.claude.com/docs` with the same client, proxy and TLS settings as Claude. In practice:

```bash
# Basic request: should return 200
curl -sS -o /dev/null -w '%{http_code} %{ssl_verify_result}\n' https://code.claude.com/docs

# Specifically test the TLS 1.2 path
curl --tls-max 1.2 -sS -o /dev/null -w '%{http_code}\n' https://code.claude.com/docs

# Which TLS stack is curl using?
curl -V
```

If you use Node, run `node -v` (Node 26 here ships OpenSSL 3.x and supports TLS 1.3). Behind a proxy, run the same commands with the same `HTTPS_PROXY` value your app uses — that is the setting that matters, not your interactive shell's defaults.

## How to fix it

1. **Enable TLS 1.3** — the recommended fix. Almost every runtime from the last several years supports it; the problem is usually an environment variable, an old binary, or an appliance in the middle.
2. **Or enable the `secp384r1` curve** in your TLS stack (OpenSSL `-curves secp384r1`, or the equivalent curve list in your library/proxy config).
3. **Upgrade the oldest hop**: curl/libcurl, OpenSSL, Node, the proxy core, the corporate TLS-inspection appliance. `curl -V` is the fastest way to spot a decade-old OpenSSL.
4. **Remove certificate pins** for `api.anthropic.com` — leaf and intermediate. Anthropic's wording: "check your pins".
5. **Re-test after every change** with the `code.claude.com/docs` request, since that host is already P-384.

## If you call Claude through a relay, the check moves

When your client talks to a relay or gateway instead of Anthropic, your TLS session ends at the gateway — the API's own certificate swap is not the hop your code negotiates. That is also how the error hides: you fix your client, and the gateway's upstream leg fails instead.

For reference, `api.poixe.com` (Poixe's gateway, which serves the Anthropic Messages protocol) completed a TLS 1.3 handshake and returned HTTP 200 on `/v1/models` on December 19, 2026. A client that can reach that normally is not affected by the Anthropic change at the edge; whatever terminates TLS inside your network still needs the checklist above. Poixe also prices Anthropic models at official list × 0.8 with a $5 minimum top-up, and listed 185 models (about 106 free) on `/v1/models` the same day.

## One-minute checklist

- [ ] `openssl s_client -connect code.claude.com:443 -tls1_2 -curves prime256v1` fails with `wrong curve`? If it passes, you have nothing to do.
- [ ] Same test with your app's proxy env vars set — not just your shell.
- [ ] TLS 1.3 enabled on every hop, or `secp384r1` added.
- [ ] No leaf/intermediate pins for `api.anthropic.com`.
- [ ] Plan for TLS 1.3 becoming mandatory — Anthropic has not published a date, only that it is coming.

## Sources

- [Claude Platform release notes — December 18, 2026](https://platform.claude.com/docs/en/release-notes/overview#december-18-2026) (TLS certificates changing to P-384 keys)
- [Claude Platform — Errors, "TLS handshake errors"](https://platform.claude.com/docs/en/api/errors#tls-handshake-errors) (test against `code.claude.com/docs`, `wrong curve`, `secp384r1`)
- Live certificate and handshake checks from this machine on 2026-12-19 (OpenSSL 3.5.5, curl 8.18.0): `api.anthropic.com`, `claude.com`, `code.claude.com`, `api.poixe.com`
- [Poixe models](https://api.poixe.com/v1/models), [Poixe pricing](https://poixe.com/pricing) (checked 2026-12-19)
- Related on this blog: [Claude API CORS error](/blog/posts/en/claude-api-cors-error/), [Poixe API errors and timeouts](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/)
