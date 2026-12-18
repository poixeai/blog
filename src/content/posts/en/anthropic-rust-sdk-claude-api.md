---
title: "Anthropic's official Rust SDK is out: what the anthropic crate covers, and how to point it at a relay (2026)"
pubDatetime: 2026-12-18T05:25:00Z
modDatetime: 2026-12-18T05:25:00Z
description: "Anthropic shipped its first-party Rust SDK in public beta on December 16, 2026. What the anthropic crate gives you — typed messages, streaming, structured outputs, retries, OpenTelemetry — and the one environment variable that points it at an Anthropic-compatible relay such as Poixe AI."
tags: [claude, rust, sdk, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/anthropic-rust-sdk-claude-api-cover.png"
---

![Claude Platform Docs — Rust SDK page](../../../assets/images/blog/anthropic-rust-sdk-claude-api-cover.png)

*Claude Platform Docs' Rust SDK page, captured 2026-12-18. The SDK is in public beta and requires Rust 1.94.1 or later.*

Anthropic published its first-party **Rust SDK** on **December 16, 2026**, in public beta, on the Claude changelog. It is not a wrapper around the Python or TypeScript libraries: it is an async client where every request and response is a Rust type, published on crates.io as `anthropic`. If you call Claude from Rust today, this replaces the community crate — and for anyone billing through an Anthropic-compatible relay, it also reads the same two environment variables Claude Code already uses.

## What you get

The changelog lists typed requests and responses, streaming, structured outputs, retries, pagination and OpenTelemetry tracing. The documentation and README add the rest:

- **Rust 1.94.1+**, Tokio runtime, `cargo add anthropic`.
- **Platform clients** behind Cargo features: Amazon Bedrock, Claude Platform on AWS, Claude Models on Google Cloud (Anthropic-managed and Google-managed), and Microsoft Foundry.
- **Tool use** with schemas generated from Rust types via `schemars`, and `parse_input::<T>()` to get a typed tool call back.
- **Structured outputs** with the `schemars` feature: `client.messages().parse::<Order>(params)` returns your struct.
- **Errors as types**: `CallError::Api` (with `ApiErrorKind::RateLimit` and friends) or `CallError::Decode` if a response doesn't match its type.
- **Testing and telemetry**: a mock client behind `test-util`, per-request OpenTelemetry spans behind `opentelemetry-0_33`, middleware, and `tracing` logs via `RUST_LOG=anthropic=debug`.

Each request sends API version `2026-10-21`. The repo is `anthropics/anthropic-sdk-rust` under Apache 2.0.

## Versions moved fast: 0.1.0 and 0.2.0 shipped the same day

Per crates.io, `0.1.0` was published at 17:52 UTC on December 16 and `0.2.0` at 21:42 UTC — four hours later. As of 2026-12-18, `0.2.0` is the newest version. The README says the 0.0.x line was a community-built SDK by Abdelhamid Bakhta; Anthropic now maintains the `anthropic` name from 0.1.0 onward with a different API, and the old 0.0.9 crate still works if you pin it.

Because the SDK is pre-1.0 and "minor releases may include breaking changes", pin the minor version while you build: `anthropic = "0.2"`.

## Hello, Claude in Rust

The example straight from the docs, pointed at a relay through one builder call:

```rust
use anthropic::types::messages::{MessageCreateParams, MessageParam};

#[tokio::main]
async fn main() -> anthropic::Result<()> {
    let client = anthropic::ClientBuilder::from_env()
        .base_url("https://api.poixe.com") // Anthropic Messages, no /v1
        .build()?;

    let params = MessageCreateParams::new(
        "claude-sonnet-5-5",
        [MessageParam::user("Say hi in five words")],
        256, // max_tokens
    );
    let message = client.messages().create(params).await?;
    println!("{}", message.text());
    Ok(())
}
```

## The environment variables the SDK reads

`Client::from_env()` does more than read `ANTHROPIC_API_KEY`. From the SDK's `client/env.rs`:

| Variable | What it sets |
|---|---|
| `ANTHROPIC_API_KEY` | API key |
| `ANTHROPIC_AUTH_TOKEN` | Bearer auth token |
| `ANTHROPIC_BASE_URL` | `base_url` — the endpoint the client talks to |
| `ANTHROPIC_CUSTOM_HEADERS` | Extra headers, one `Name: value` per line |
| `ANTHROPIC_WEBHOOK_SIGNING_KEY` | Webhook signing key |

So a relay needs no code changes at all:

```bash
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_BASE_URL=https://api.poixe.com
```

That is the same pair Claude Code already uses, as our [Claude Code without a subscription](/blog/posts/en/claude-code-without-subscription/) guide lays out — one config for both the CLI and the Rust client. Just leave out the `/v1` suffix: for Anthropic-protocol clients, Poixe's base URL is the bare host, with `/v1/messages` added by the SDK.

## What the relay bills

Poixe AI lists 185 models at the time of writing (checked 2026-12-18 via `/v1/models`), bills at 8.0 折 — 20% off official list — against a prepaid balance with a $5 minimum top-up. The Claude models the SDK's own examples use are all there under hyphenated IDs:

| Model | Official list (in / out per 1M) | Poixe at 8.0 折 |
|---|---|---|
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| claude-opus-5-5 | $4 / $20 | $3.20 / $16 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-fable-5-2 | $8 / $40 | $6.40 / $32 |

Haiku 5.5 keeps Anthropic's long-prompt rule: requests above 100,000 input tokens are billed at five times the standard rate.

## Two relay gotchas before you ship

**Retries are on by default.** The SDK retries connection errors, timeouts, 408, 409, 429 and 5xx up to two times (three attempts total), honours `x-should-retry` and `retry-after`, and defaults to a 10-minute request timeout. That is sensible against Anthropic directly. Against a metered relay, a timeout that fires after the upstream call already ran can mean a retry bills you twice; if you want strict one-shot behaviour, `.max_retries(0)`.

**Mind the 120-second CDN limit.** Poixe's main endpoint sits behind Cloudflare with a forced 120-second timeout, and the SDK's default timeout is much longer than that. For long streams or thinking-heavy requests, switch the base URL to a secondary endpoint (`https://api-eu-central-1-dc8.poixe.com` or `dc15`, bare-metal, no CDN timeout, theoretical ~600s) or one of the backup domains, and set `.timeout(Duration::from_secs(90))` to fail fast.

![Anthropic changelog: Rust SDK for the Claude API is now available](../../../assets/images/blog/anthropic-rust-sdk-claude-api-2.png)

*The Claude changelog entry for the Rust SDK, published December 16, 2026. Screenshot 2026-12-18.*

## Sources

- Claude changelog — Rust SDK for the Claude API is now available (Dec 16, 2026): https://claude.com/changelog/rust-sdk-for-claude-api
- Rust SDK documentation: https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/rust
- SDK repository: https://github.com/anthropics/anthropic-sdk-rust
- crates.io `anthropic` (versions 0.1.0 / 0.2.0 timestamps): https://crates.io/crates/anthropic
- Poixe AI docs — Base URL and Anthropic Messages protocol: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing and model list: https://poixe.com/pricing · https://api.poixe.com/v1/models (2026-12-18)
