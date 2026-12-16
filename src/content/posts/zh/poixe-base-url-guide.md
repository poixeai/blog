---
title: "Poixe AI 的 Base URL 怎么选：主接口、副接口、备用接口与 120 秒超时"
pubDatetime: 2026-12-16T14:06:09Z
modDatetime: 2026-12-16T14:06:09Z
description: "主接口走 Cloudflare CDN 但有 120 秒强制超时；副接口裸机直连约 600 秒；备用域名为受运营商限制的地区准备。一份接口地址选择指南。"
tags: [api-gateway, api-tips, troubleshooting]
draft: false
---

Poixe AI 提供**主接口、副接口、备用接口**三类模型 Base URL，另外还有一个独立的系统接口用于账户管理（比如查余额）。它们用同一套 API 令牌、同一套协议，区别在于是否走 CDN、超时上限、是否高可用以及线路质量。

下面是按官方「接口地址（Base URL）」文档整理的速查表（2026-12-16 核对）。

## 各类接口

| 类别 | Base URL | 是否 CDN | 超时 | 高可用 / 说明 |
|---|---|---|---|---|
| 主接口（推荐） | `https://api.poixe.com/` | Cloudflare CDN | **120 秒强制超时**（Cloudflare 产生） | 高可用，面向生产 |
| 副接口 | `https://api-eu-central-1-dc8.poixe.com` / `https://api-eu-central-1-dc15.poixe.com` | 否（裸机直连） | 无 120 秒限制，理论上限约 600 秒 | 单点，dc8 / dc15 需客户端自行切换 |
| 备用接口 | `https://de-fsn-std.api-px.com`（DE 高吞吐） / `https://nl-ams-cn.api-px.com`（NL 线路优化） | 否 | 无 120 秒限制 | 主域名被运营商限制时用；各为单节点 |
| 系统接口 | `https://sys.poixe.com` | — | — | 账户管理（查余额等）用**系统令牌**，不用于模型调用 |

## 怎么选

| 场景 | 推荐接口 |
|---|---|
| 默认使用、生产环境 | 主接口 |
| 长连接、深度思考、慢工具链、可能超过 120 秒的请求 | 副接口（在客户端做 dc8 / dc15 互备） |
| 所在网络访问主域名不稳定 | 备用接口（`api-px.com`） |
| 高并发、批量请求 | 备用接口 DE |
| 更看重线路质量 | 备用接口 NL |

官方建议很直接：默认用主接口；明确遇到 120 秒超时或需要更长时长，就换副接口并做互备；主域名在你的网络环境里不稳定，就优先备用接口。各节点实时可用性看 [status.poixe.com](https://status.poixe.com/)。

## 到底带不带 `/v1`？

域名选择和协议无关——所有协议都能用这些域名。变的是路径和鉴权头：

- **OpenAI 兼容 / Responses 客户端**（OpenAI SDK、Codex CLI、OpenCode）：`https://api.poixe.com/v1`，带 `/v1`。
- **Anthropic Messages 客户端**（Claude Code）：`https://api.poixe.com`，**不要**带 `/v1`。
- 令牌全程同一把。换成副接口或备用接口时，只替换域名，其余路径与鉴权逻辑不变。

## 常见坑

1. **长会话刚好卡在 120 秒失败**：这是主接口的 Cloudflare 强制超时，不是模型报错。把 Base URL 换成副接口即可。
2. **把副接口当成高可用**：dc8、dc15 都是单点，一个不通时客户端要能切到另一个。
3. **拿 `sys.poixe.com` 调模型**（或反过来用 `api.poixe.com` 查账户）：两者的令牌与用途不同。
4. **所有场景都用备用域名**：备用接口是给主域名被限制的地区准备的，正常情况下主接口才是推荐默认。

## 参考来源

- 接口地址文档（主接口 / 副接口 / 备用接口 / 系统接口）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- 服务状态：https://status.poixe.com/
- Claude Code 接入：https://docs.poixe.com/cn/use-cases/code/claude-code
- Codex CLI 接入：https://docs.poixe.com/cn/use-cases/code/codex
