---
title: "Claude Code 自托管 Agent Proxy 公测：会话不拿凭据也能调内部 API（2026 年 12 月）"
pubDatetime: 2026-12-19T10:16:00Z
modDatetime: 2026-12-19T10:16:00Z
description: "Anthropic 12 月 18 日为 Claude Code 推出自托管 Agent Proxy 公测：部署在自托管 runner 与内部服务之间，每个请求先向 Anthropic 校验、再由代理由添加凭据，会话本身不持有凭据。附架构、六步部署与限制。"
tags: [claude-code, anthropic, self-hosted, news]
draft: false
ogImage: "../../../assets/images/blog/claude-code-self-hosted-agent-proxy-cover.jpg"
---

![自托管 Agent Proxy 架构：Claude Code 会话、代理和内部 API 都在你的网络里，Anthropic 服务器负责请求校验](../../../assets/images/blog/claude-code-self-hosted-agent-proxy-cover.jpg)

*Anthropic 官方示意图：会话留在你自己的网络里，代理负责加凭据，Anthropic 服务器做请求校验。*

2026 年 12 月 18 日，Anthropic 在 changelog 里上线了 **Claude Code 自托管 Agent Proxy（self-hosted Agent Proxy）** 公测。它是一个跑在你自家网络里的 Linux 程序，位于自托管 runner 上的 Claude Code 会话和会话要调用的服务之间。卖点一句话：让会话能用你的内部 API 和工具，但不用把服务的凭据交给会话。

它面向的是已经在 Claude Tag 里用自托管 runner 跑 Claude Code 的团队。下面说清楚它到底做什么、怎么部署，以及官方文档明确列出的限制。

## 它解决什么问题

自托管 Claude Code runner 在你自己控制的机器上执行模型驱动的会话。一旦会话需要调用内部 API、数据库或 SaaS 工具，就只剩两难：把凭据放到每台 runner 上，或者干脆不让用。Agent Proxy 在环境里加了第四个组件（除了环境、runner、会话之外），凭据由它持有。

会话发出的每个请求都走代理，包括对 Anthropic API 的调用。代理先用拦截 CA（interception CA）解密请求，如果有 request hook 可以先拦下或直接应答，然后向 Anthropic 查询这个请求是否允许。允许的话，代理给请求附上为该主机保存的凭据，再从你的网络里转发出去。

## 凭据从哪来

| 来源 | 说明 |
|---|---|
| 密钥文件 | 代理机器上的 YAML 文件，每项写明允许发往哪些主机、从哪读取密钥 |
| 云身份 | 在 AWS 或 Google Cloud 上，代理以 VM/Pod 自身身份签发请求或获取 token |
| 组织设置 | 存在 claude.ai 的 Claude Tag bundle 里的凭据，请求需要时代理会拿到对应凭据 |

会话能用保存的凭据所能触达的一切，所以官方建议只存权限最小、生命周期短的 token，并且不要把 `api.anthropic.com` 放进 bundle 的允许域名或凭据里（包括 `*.anthropic.com` 这种通配），否则请求可能反复 401。

## 请求链路

![Claude Code 官方文档：Self-hosted Agent Proxy 页面（2026-12-19 截图）](../../../assets/images/blog/claude-code-self-hosted-agent-proxy-2.png)

*Claude Code 官方文档的 Self-hosted Agent Proxy 页面，2026-12-19 截图。*

代理单独跑在一台 Linux VM（x86-64 或 64 位 Arm）或 Kubernetes Pod 上，和每台 runner 分开，以非 root 账号运行。官方示例监听 8443 端口，健康检查监听 `127.0.0.1:8081`（就绪时 `/readyz` 返回 200）。

每个请求的流程：

1. 代理用会话信任的拦截 CA 解密 HTTPS。
2. 如果装了 request hook，可以先把请求拦下或直接返回。
3. 代理向 Anthropic 发一条描述该请求的检查（check），Anthropic 返回该怎么处理。
4. 允许的请求被附上对应主机的凭据，从你的网络转发到目标主机。

会话能访问的范围等于 runner 出口规则（egress rule）允许的范围，所以文档反复强调：把 runner 的出口规则限制到只允许代理。否则会话仍然可以直连其它主机。

## 部署六步

官方步骤比较长，因为安全细节多。主线是：

1. **先升级所有 runner** 到 Claude Code v2.1.352 或更高，再签发该环境的第一个 Agent Proxy key。环境一旦有了 key，旧版 runner 上的会话可能直接报 `Required update to continue`。
2. **建专用 `agent-proxy` 账号**：独立 VM、独立系统账号，给这个账号装 Claude Code v2.1.352+，并关掉自动更新（`DISABLE_AUTOUPDATER=1`）。
3. **生成两套 CA 和监听证书**：用文档脚本生成拦截 CA 和签发 CA，有效期都是五年。拦截 CA 的私钥和 TLS 私钥只留在代理 VM 上。
4. **写 systemd unit**：执行 `claude self-hosted-agent-proxy run`，配置 `SELF_HOSTED_AGENT_PROXY_KEY_FILE`、`..._CA_FILE`、`..._TLS_CERT_FILE`、`..._TLS_KEY_FILE`、`..._LISTEN_ADDR=:8443`、`..._HEALTH_ADDR=127.0.0.1:8081`。
5. **签发 Agent Proxy key**：Organization settings > Cloud environments > 自托管环境 > Configuration 标签的 Agent proxy keys，key 只显示一次，用文档脚本写入代理 VM 文件。再以代理账号执行 `claude self-hosted-agent-proxy download --key-file ...` 下载代理。
6. **验证并让 runner 指向代理**：`/readyz` 返回 200、`claude self-hosted-agent-proxy doctor --key-file ...` 通过、只有 runner 网段能验证监听证书；每台 runner 加 `--agent-proxy-url https://<proxy-host>:8443`（或环境变量 `SELF_HOSTED_RUNNER_AGENT_PROXY_URL`），runner 镜像里信任两套 CA（`NODE_EXTRA_CA_CERTS`、`SSL_CERT_FILE`、`REQUESTS_CA_BUNDLE`），出口规则收紧到只允许代理。

## 哪些数据仍会到 Anthropic

这点部署前要仔细看。代理跑在你网络里，但部分数据仍会发往 Anthropic：

| 数据 | 说明 |
|---|---|
| 请求检查 | 方法、协议、主机、端口、路径、内容长度；默认还包括完整查询串和所有未移除的请求头值——包括 cookie，以及 `Authorization` 以外请求头里的 API key |
| 请求/响应体 | 目前检查不含 body；除 GitHub 中继流量外，body 直接在代理和目标主机之间传输 |
| API 调用 | 模型调用、connector 调用、token 兑换，以及会话 transcript |
| GitHub 中继流量 | 整体发送，含 headers、cookie 和 body；Anthropic 可按尽力而为保留请求与响应 body 的前 4 KB |

可以用脱敏（redaction）和 request hook 限制一部分，但脱敏不改变被转发请求里的真实值，也不作用于请求路径和中继的 GitHub 流量。

## 限制一览

- **适用对象**：面向在自托管 runner 上跑 Claude Code、且已配置 Claude Tag 的 Team / Enterprise 组织公测；只在 Anthropic 支持的地区可用。
- **合规**：开启 HIPAA、客户自管密钥（CMEK）或 FERPA（Claude for Teachers）的组织不可用；ZDR、BAA、CMEK 协议不覆盖它。合规设置拦截时请求会返回 403 或 503。
- **协议**：走代理时 git over SSH 和 GitHub GraphQL 不可用；除 Anthropic API 外 WebSocket 不通；gRPC 客户端不通（用 REST transport；遥测设 `OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf`）。
- **网络**：转发流量和 OAuth token 请求会忽略 `HTTPS_PROXY`，代理 VM 必须能直连 Anthropic API 和会话要访问的主机；纯 IPv6 + NAT64 网络访问不了只有 IPv4 的主机。
- **Bundle**：bundle 的 **Everywhere** 开关打开后，无法限制它只对某一个自托管环境生效。

## 用中转 API 的话需要它吗

自托管 Agent Proxy 面向的是用 Claude Tag bundle 和 Anthropic 托管凭据、在自托管 runner 上跑 Claude Code 的组织。它不是用 `ANTHROPIC_BASE_URL` 把 Claude Code 指向 Poixe AI 这类 API 中转的替代方案——个人开发者和小团队走中转不需要这个组件。如果你的 runner 确实是配合 Claude Tag 的自托管环境，考虑到 runner 升级和 CA 的前置要求，公测阶段建议先在测试环境验证。

## 参考来源

- Anthropic changelog：The self-hosted Agent Proxy for Claude Code is now available in beta（2026-12-18） — https://claude.com/changelog/proxy-for-self-hosted-claude-code
- Claude Code 文档：Self-hosted Agent Proxy — https://code.claude.com/docs/en/self-hosted-agent-proxy
- Claude Code 文档：Set up the self-hosted Agent Proxy — https://code.claude.com/docs/en/self-hosted-agent-proxy-setup
- Claude Code 文档：What the self-hosted Agent Proxy sends to Anthropic — https://code.claude.com/docs/en/self-hosted-agent-proxy-data
- Poixe AI（用于对比说明中转方案） — https://poixe.com/pricing
