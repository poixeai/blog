---
title: "Anthropic 官方 Rust SDK 来了：anthropic crate 能做什么，怎么改一个环境变量接中转（2026）"
pubDatetime: 2026-12-18T05:25:00Z
modDatetime: 2026-12-18T05:25:00Z
description: "Anthropic 于 2026 年 12 月 16 日发布官方 Rust SDK 公测版：类型化的请求响应、流式、结构化输出、重试、OpenTelemetry 都已内置。这篇讲清 anthropic crate 覆盖什么，以及用 ANTHROPIC_BASE_URL 一行接上 Poixe 这类 Anthropic 兼容中转。"
tags: [claude, rust, sdk, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/anthropic-rust-sdk-claude-api-cover.png"
---

![Claude Platform Docs 的 Rust SDK 文档页](../../../assets/images/blog/anthropic-rust-sdk-claude-api-cover.png)

*Claude Platform Docs 的 Rust SDK 页面，2026-12-18 截图。SDK 处于公测，要求 Rust 1.94.1 及以上。*

Anthropic 在 **2026 年 12 月 16 日** 于 Claude changelog 发布了官方 **Rust SDK** 公测版。它不是对 Python 或 TypeScript 库的包装，而是一个全异步、每个请求和响应都有 Rust 类型的客户端，在 crates.io 上占用 `anthropic` 这个名字。如果你现在用 Rust 调 Claude，它就是社区 crate 的官方替代品；而如果你用 Anthropic 兼容中转，它还认 Claude Code 已经在用的那两个环境变量。

## 都有什么

changelog 列的是：类型化请求与响应、流式、结构化输出、重试、分页和 OpenTelemetry 追踪。文档和 README 里还有更多：

- **Rust 1.94.1+**、Tokio 运行时，`cargo add anthropic` 即可。
- **云平台客户端**按 Cargo feature 开关：Amazon Bedrock、Claude Platform on AWS、Google Cloud 上的 Claude 模型（Anthropic 托管与 Google 托管）、Microsoft Foundry。
- **工具调用**可以用 `schemars` 从 Rust 类型生成 schema，再用 `parse_input::<T>()` 拿到类型化入参。
- **结构化输出**：开 `schemars` 后，`client.messages().parse::<Order>(params)` 直接把回复解析成你的 struct。
- **错误也是类型**：`CallError::Api`（带 `ApiErrorKind::RateLimit` 等）和响应对不上类型时的 `CallError::Decode`。
- **测试与可观测性**：`test-util` 提供 mock client，`opentelemetry-0_33` 为每个请求发一个 span，还支持 middleware，用 `RUST_LOG=anthropic=debug` 看请求日志。

每个请求带的 API 版本是 `2026-10-21`。仓库在 `anthropics/anthropic-sdk-rust`，Apache 2.0 许可。

## 版本更新很快：0.1.0 和 0.2.0 是同一天发的

crates.io 记录显示：`0.1.0` 发布于 12 月 16 日 17:52 UTC，`0.2.0` 发布于当天 21:42 UTC，只隔了四小时。截至 2026-12-18 最新版本是 `0.2.0`。README 说明 0.0.x 系列此前是 Abdelhamid Bakhta 的社区实现，从 0.1.0 起由 Anthropic 维护，API 与 0.0.x 不兼容；老的 0.0.9 仍可显式锁版本继续用。

因为 SDK 尚未到 1.0，「小版本也可能带破坏性改动」，公测期间建议锁小版本：`anthropic = "0.2"`。

## 用 Rust 说一句 Hello, Claude

下面这段来自官方文档，只加了一行 `.base_url()` 指向中转：

```rust
use anthropic::types::messages::{MessageCreateParams, MessageParam};

#[tokio::main]
async fn main() -> anthropic::Result<()> {
    let client = anthropic::ClientBuilder::from_env()
        .base_url("https://api.poixe.com") // Anthropic Messages 协议，不带 /v1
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

## SDK 会读的环境变量

`Client::from_env()` 不只读 `ANTHROPIC_API_KEY`。从 SDK 的 `client/env.rs` 看：

| 环境变量 | 作用 |
|---|---|
| `ANTHROPIC_API_KEY` | API Key |
| `ANTHROPIC_AUTH_TOKEN` | Bearer 令牌 |
| `ANTHROPIC_BASE_URL` | `base_url`，客户端请求的地址 |
| `ANTHROPIC_CUSTOM_HEADERS` | 额外请求头，每行一条 `Name: value` |
| `ANTHROPIC_WEBHOOK_SIGNING_KEY` | Webhook 签名密钥 |

所以接中转不需要改任何代码：

```bash
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_BASE_URL=https://api.poixe.com
```

这跟 Claude Code 用的完全是同一对变量（见我们之前那篇[不用订阅跑 Claude Code](/blog/posts/zh/claude-code-without-subscription/)），CLI 和 Rust 客户端共用一份配置。注意别加 `/v1`：Anthropic 协议的客户端填纯域名，`/v1/messages` 由 SDK 自己拼——Poixe 文档里实际路径就是 `https://api.poixe.com/v1/messages`。

## 中转怎么计费

Poixe AI 目前列出 185 个模型（2026-12-18 实测 `/v1/models`），官方价 **8.0 折**，预充值计费、$5 起充。SDK 文档示例里用的几个 Claude 模型都在，ID 用连字符：

| 模型 | 官方价（输入 / 输出，每百万 Token） | Poixe 8.0 折 |
|---|---|---|
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| claude-opus-5-5 | $4 / $20 | $3.20 / $16 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-fable-5-2 | $8 / $40 | $6.40 / $32 |

Haiku 5.5 保留 Anthropic 长提示词规则：单次请求超过 100,000 输入 Token 按标准价的 5 倍计。

## 上线前要留意的两个中转坑

**默认会自动重试。** SDK 对连接错误、超时、408、409、429 和 5xx 默认最多重试两次（共三次），会遵循 `x-should-retry` 和 `retry-after`，默认请求超时 10 分钟。直连 Anthropic 这没问题；但走按量计费的中转时，上游已经跑完、客户端超时后重试，可能会重复扣一次费——要严格只发一次就 `.max_retries(0)`。

**注意 120 秒的 CDN 限制。** Poixe 主端点走 Cloudflare，强制 120 秒超时，而 SDK 默认超时比这长得多。长流式或重思考请求建议把 base_url 换成副端点（`https://api-eu-central-1-dc8.poixe.com` 或 `dc15`，裸机无 CDN 超时，理论约 600 秒）或备用域名，并配 `.timeout(Duration::from_secs(90))` 尽早失败。

![Anthropic changelog：Rust SDK for the Claude API is now available](../../../assets/images/blog/anthropic-rust-sdk-claude-api-2.png)

*Claude changelog 的 Rust SDK 公告，2026 年 12 月 16 日发布，2026-12-18 截图。*

## 参考来源

- Claude changelog：Rust SDK for the Claude API is now available（2026-12-16）：https://claude.com/changelog/rust-sdk-for-claude-api
- Rust SDK 文档：https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/rust
- SDK 仓库：https://github.com/anthropics/anthropic-sdk-rust
- crates.io `anthropic`（0.1.0 / 0.2.0 发布时间）：https://crates.io/crates/anthropic
- Poixe 文档：Base URL 与 Anthropic Messages 协议：https://docs.poixe.com/en/api-reference/introduction/base-url · https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview
- Poixe 价格与模型列表：https://poixe.com/pricing · https://api.poixe.com/v1/models（2026-12-18）
