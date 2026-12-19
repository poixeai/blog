---
title: "Claude Code's self-hosted Agent Proxy is now in beta: what it does and how setup works (December 2026)"
pubDatetime: 2026-12-19T10:16:00Z
modDatetime: 2026-12-19T10:16:00Z
description: "Anthropic launched the self-hosted Agent Proxy for Claude Code in beta on December 18, 2026. It sits between self-hosted runners and your internal APIs, checks every request with Anthropic, and injects credentials so sessions never hold them."
tags: [claude-code, anthropic, self-hosted, news]
draft: false
ogImage: "../../../assets/images/blog/claude-code-self-hosted-agent-proxy-cover.jpg"
---

![Self-hosted Agent Proxy architecture: a Claude Code session, the proxy and internal APIs inside your network, checked by Anthropic's servers](../../../assets/images/blog/claude-code-self-hosted-agent-proxy-cover.jpg)

*Anthropic's official illustration for the self-hosted Agent Proxy: sessions stay in your network, the proxy adds credentials, and Anthropic's servers perform request checks.*

On December 18, 2026, Anthropic added the **self-hosted Agent Proxy for Claude Code** to its changelog in beta. It is a Linux program you run inside your own network, between Claude Code sessions on self-hosted runners and the services those sessions call. The pitch: sessions can use your internal APIs and tools without ever being handed your services' credentials.

The proxy is aimed at organizations that already run Claude Code on self-hosted runners through Claude Tag. Here is what it actually does, how setup works, and the limits Anthropic spells out in its docs.

## What problem it solves

Self-hosted Claude Code runners execute model-driven sessions on machines you control. The moment a session needs an internal API, database or SaaS tool, you face an ugly choice: put credentials on every runner, or block the tool. The Agent Proxy adds a fourth component to the environment — next to environments, runners and sessions — that holds the credentials instead.

Every request a session makes is routed through the proxy, including Anthropic API calls. The proxy decrypts it with an interception CA, optionally lets a request hook block or answer it, then asks Anthropic whether the request is allowed. If Anthropic allows it, the proxy attaches the credential saved for that host and forwards the request from your network.

## Where credentials come from

| Source | How it works |
|---|---|
| Secrets file | A YAML file on the proxy machine; each entry names allowed hosts and where to read the secret |
| Cloud identity | On AWS or Google Cloud, the proxy signs requests or gets tokens as the VM/pod identity |
| Organization settings | Credentials saved in a Claude Tag bundle on claude.ai, which the proxy receives when a request needs one |

Sessions can use whatever a saved credential can reach — so Anthropic recommends narrow, short-lived tokens, and keeping `api.anthropic.com` out of allowed domains and credentials (including wildcards like `*.anthropic.com`), otherwise requests can fail with repeated 401s.

## How the request path works

![Claude Code docs: Self-hosted Agent Proxy overview page, captured 2026-12-19](../../../assets/images/blog/claude-code-self-hosted-agent-proxy-2.png)

*The Claude Code docs page for the self-hosted Agent Proxy, captured 2026-12-19.*

The proxy runs on its own Linux VM (x86-64 or 64-bit Arm) or Kubernetes pod, separate from every runner, as a non-root account. In Anthropic's example it listens on port 8443, with a health listener on `127.0.0.1:8081` (`/readyz` answers 200 when ready).

For each request:

1. The proxy decrypts HTTPS using its interception CA, which sessions trust.
2. A request hook, if installed, can block or answer the request first.
3. The proxy sends Anthropic a check describing the request; Anthropic replies with what to do.
4. Allowed requests get the host's credential attached and are forwarded to the host from your network.

A session can reach whatever its runner's egress rule allows, so the docs are emphatic: limit that rule to the proxy. Without it, sessions can still connect to other hosts directly.

## Setup in six steps

The official setup sequence is long because the security details matter. The main beats:

1. **Update all runners first** to Claude Code v2.1.352 or later — before issuing the environment's first Agent Proxy key. Once the environment has a key, sessions on outdated runners can fail with `Required update to continue`.
2. **Create a dedicated `agent-proxy` account** on its own VM, install Claude Code v2.1.352+ for that account, and disable its auto-updater (`DISABLE_AUTOUPDATER=1`).
3. **Create two CAs and a listener certificate** with the docs' script: an interception CA and a serving CA, each valid for five years. The interception CA key and TLS key stay on the proxy VM.
4. **Install the systemd unit** that runs `claude self-hosted-agent-proxy run` with `SELF_HOSTED_AGENT_PROXY_KEY_FILE`, `..._CA_FILE`, `..._TLS_CERT_FILE`, `..._TLS_KEY_FILE`, `..._LISTEN_ADDR=:8443` and `..._HEALTH_ADDR=127.0.0.1:8081`.
5. **Issue the Agent Proxy key** at Organization settings > Cloud environments, open the self-hosted environment, Configuration tab > Agent proxy keys. The key is shown once and written to a file on the proxy VM by the docs' helper script. Then download the proxy as the proxy account: `claude self-hosted-agent-proxy download --key-file ...`.
6. **Verify and point runners at it.** `/readyz` should return 200, `claude self-hosted-agent-proxy doctor --key-file ...` should pass, and the listener certificate should verify from the runners' network only. Set `--agent-proxy-url https://<proxy-host>:8443` on each runner (or `SELF_HOSTED_RUNNER_AGENT_PROXY_URL`), add both CAs to the runner image (`NODE_EXTRA_CA_CERTS`, `SSL_CERT_FILE`, `REQUESTS_CA_BUNDLE`), and tighten the runner egress rule to the proxy.

## What still reaches Anthropic

This is the part to read carefully before deploying. The proxy runs in your network, but some data still goes to Anthropic:

| Data | Detail |
|---|---|
| Request checks | Method, scheme, host, port, path, content length; by default the whole query string and header values — including cookies and API keys in headers other than `Authorization` |
| Bodies | Request and response bodies are not in checks today; they pass directly between proxy and host, except relayed GitHub traffic |
| API calls | Model calls, connector calls, token redemption, and the session transcript |
| Relayed GitHub traffic | Sent whole, headers, cookies and body included; Anthropic can keep up to the first 4 KB of request and response bodies |

Redaction and request hooks can limit some of this, but redaction doesn't change what a forwarded request contains, and it doesn't apply to request paths or relayed GitHub traffic.

## Limits worth knowing

- **Who can use it**: beta for eligible Team and Enterprise organizations running Claude Code on self-hosted runners, with Claude Tag set up. It's available in Anthropic's supported regions.
- **Compliance**: not available with HIPAA, customer-managed encryption keys (CMEK), or FERPA settings (Claude for Teachers); ZDR, BAA and CMEK agreements don't cover it. Requests fail with 403 or 503 if your compliance settings block it.
- **Protocols**: git over SSH and GitHub's GraphQL API don't work through the proxy; WebSockets to hosts other than the Anthropic API fail; gRPC clients fail (use REST transports; set `OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf` for telemetry).
- **Networking**: forwarded session traffic and OAuth token requests ignore `HTTPS_PROXY`, so the proxy VM needs a direct route to the Anthropic API and the hosts sessions call. On IPv6-only networks using NAT64, IPv4-only hosts won't work.
- **Bundles**: once a bundle's **Everywhere** switch is on, you can't restrict it to one self-hosted environment.

## Is this relevant if you use an API relay?

The self-hosted Agent Proxy is built for organizations running Claude Code on self-hosted runners with Claude Tag bundles and Anthropic-hosted credentials. It is not a replacement for pointing Claude Code at an API relay such as Poixe AI via `ANTHROPIC_BASE_URL` — individual developers and small teams using a relay don't need this component at all. If your runners do use Claude Code in a self-hosted setup with Claude Tag, the beta is worth testing in a staging environment, given the runner upgrade and CA requirements.

## Sources

- Anthropic changelog: The self-hosted Agent Proxy for Claude Code is now available in beta (Dec 18, 2026) — https://claude.com/changelog/proxy-for-self-hosted-claude-code
- Claude Code docs: Self-hosted Agent Proxy — https://code.claude.com/docs/en/self-hosted-agent-proxy
- Claude Code docs: Set up the self-hosted Agent Proxy — https://code.claude.com/docs/en/self-hosted-agent-proxy-setup
- Claude Code docs: What the self-hosted Agent Proxy sends to Anthropic — https://code.claude.com/docs/en/self-hosted-agent-proxy-data
- Poixe AI (for the relay comparison) — https://poixe.com/pricing
