---
title: "自建 API 中转站选哪个：one-api、new API、LiteLLM 对比（2026 年 12 月实测数据）"
pubDatetime: 2026-12-22T11:10:00Z
modDatetime: 2026-12-22T11:10:00Z
description: "one-api、new-api、LiteLLM 三个开源 LLM 网关按 2026 年 12 月 22 日 GitHub 数据对比：星数、许可证（MIT / AGPL-3.0）、最后发布时间、支持的协议、Docker 启动命令、数据库相关的坑，以及什么时候直接买 Key 更划算。"
tags: [api-gateway, open-source, self-hosted, litellm, comparison]
draft: false
ogImage: "../../../assets/images/blog/self-host-relay-one-api-new-api-litellm-cover.png"
---

![QuantumNous/new-api 的 GitHub 页面：54k 星、AGPL-3.0、最新 release v1.0.0-rc.53](../../../assets/images/blog/self-host-relay-one-api-new-api-litellm-cover.png)

*2026 年 12 月 22 日的 github.com/QuantumNous/new-api：54.0k 星、AGPL-3.0、release v1.0.0-rc.53。*

「自己搭一个 API 中转站不就行了」——搜这句话，跳出来的永远是三个项目：**one-api**、**new-api**、**LiteLLM**。它们现在的状态差别很大。下面所有数字都在 **2026 年 12 月 22 日**从 GitHub API 核对。

## 三个项目摆一张表

| | one-api | new-api | LiteLLM |
|---|---|---|---|
| 仓库 | songquanpeng/one-api | QuantumNous/new-api | BerriAI/litellm |
| 星数 | 37.6k | 54.0k | 65.5k |
| 许可证 | MIT | AGPL-3.0 | MIT，但 `litellm/enterprise/` 另算 |
| 最后推送 | 2026-01-09 | 2026-12-22 | 2026-12-22 |
| 最新 release | v0.6.10（2025-02-02） | v1.0.0-rc.53（2026-12-17） | v1.114.2（2026-12-19） |
| 形态 | Go 单二进制 + 网页控制台 | Go + 网页控制台，one-api 的分支 | Rust 内核 + Python SDK，配置驱动 |
| README 写明的协议 | OpenAI、Claude、Gemini、DeepSeek、豆包、通义千问等 | Chat Completions、Responses、Anthropic Messages、Gemini、Realtime、图片/语音、embeddings/rerank | 100+ 服务商，OpenAI 格式或原生格式 |

## one-api：鼻祖，但已经停更一年

one-api 是让「一把 Key 调所有模型」控制台在中文开发者圈流行起来的那一个：MIT 许可、Go 单二进制、有 Docker 镜像，README 里几乎列全了主流厂商。但看日期——仓库最后一次推送是 **2026 年 1 月 9 日**，最新 release **v0.6.10** 停在 **2025 年 2 月**，未关闭队列 **1,039 条**（941 个 issue + 98 个 PR）。仓库页面上最新一次提交直接显示「last year」。

![songquanpeng/one-api 的 GitHub 页面：37.6k 星、MIT、最新提交显示 last year](../../../assets/images/blog/self-host-relay-one-api-new-api-litellm-2.png)

*同一天的 github.com/songquanpeng/one-api：37.6k 星、MIT，最新提交标注「last year」。*

如果你只需要 OpenAI 风格的转发、又看得懂 Go，one-api 还能跑。但 2027 年新部署，维护断档就是风险：新模型和新协议都是先在别家落地。

## new-api：活跃分支，但要留意 AGPL

new-api 在 README 里写明基于 one-api 开发，现在基本是想「带控制台」的人的首选：**54.0k 星**、6,796 次提交、4 天前刚发版本，截图那一刻最新提交是 9 分钟前。它的协议表是三家最全的——OpenAI Chat Completions 和 Responses、Anthropic `/v1/messages`、Gemini `generateContent`、Realtime/WebSocket、图片、语音、embeddings 和 rerank，外加模型映射、渠道优先级和权重、重试、额度与成本统计。

```bash
mkdir -p data
docker run --name new-api -d --restart unless-stopped \
  -p 127.0.0.1:3000:3000 \
  -e TZ=Asia/Shanghai \
  -v "$(pwd)/data:/data" \
  calciumion/new-api:latest
```

这样起的是单容器 + SQLite；打开 `http://localhost:3000` 走完安装向导，加一个上游渠道，再把客户端指到 `http://localhost:3000/v1`。仓库自带的 Compose 则是 new-api + PostgreSQL + Redis（另有 MySQL 和 ClickHouse 日志库示例）——README 提醒上线前改掉示例密码、设置 `SESSION_SECRET`。

两个坑。一是许可证是 **AGPL-3.0**：改了代码又通过网络对外提供服务，就要履行 AGPL 的源码公开义务，打算拿它做收费服务的话先看清楚。二是当前主版本还是 `v1.0.0-rc.53`，候选发布版。README 还写了一句很直白的警告：把它当公共生成式 AI 服务或 API 转售来运营，需要先完成所在地要求的备案、许可、内容安全、实名、日志留存和上游授权。

## LiteLLM：配置优先，数据库可选——但小字要看

LiteLLM 是三家里的异类：Rust 内核 + Python SDK，100 多个服务商适配，代理可以用一份 YAML 定义。许可证核心是 MIT，`litellm/enterprise/` 目录单独授权。

官方 Docker 快速开始会拉 `docker-compose.quickstart.yml`，起代理（**4000 端口**）+ PostgreSQL，并在 `.env` 里生成两个密钥：`LITELLM_MASTER_KEY`（管理 API 和后台密码）和 `LITELLM_SALT_KEY`（加密已存的上游 Key；不能原地轮换，改了之后所有已存凭证都要重新录入）。

也可以不接数据库：

```bash
docker run -v "$PWD/litellm_config.yaml:/app/config.yaml:ro" \
  -e OPENAI_API_KEY -e LITELLM_MASTER_KEY \
  -p 127.0.0.1:4000:4000 \
  docker.litellm.ai/berriai/litellm:latest --config /app/config.yaml
```

文档把没数据库的后果写得很清楚：`max_budget` 超了也照常服务、不会报错；虚拟 Key 直接报 `No connected db.`。要预算、按团队分 Key 或后台 UI，就得带 Postgres 跑。

## 这三个都解决不了的事

- **上游 Key。** 自建只是软件，不是供给。每个厂商的账号、支付方式和额度还得自己搞——那才是真正花钱的部分。
- **协议转换会丢字段。** 把 Anthropic Messages 转成别的格式，丢的往往正是 `tool_calls`、thinking 块和 `cache_control`。用 Claude Code 走网关，务必确认它原生支持 Messages。
- **运维。** 升级、数据库备份、TLS、限流、滥用处理全成了你自己的事，这也是托管中转存在的理由。
- **不运维不等于不花钱。** 服务器、数据库、监控和自己的时间，加起来并不便宜。

## 自建还是买 Key？

| | 自建（new-api / LiteLLM） | 托管中转（以 Poixe AI 为例） |
|---|---|---|
| 软件成本 | 免费（AGPL / MIT） | — |
| 上游 | 自己买、自己维护 Key | 已包含 |
| 时间成本 | 部署、升级、备份、TLS | 一个 base URL + 一把 Key |
| 计费 | 上游官方价 + 服务器 | 官方价 8.0 折，$5 起充 |
| 目录（12 月 22 日） | 接了什么有什么 | `/v1/models` 共 188 个 ID，约 106 个免费 |
| 适合 | 需要团队配额、路由和日志的团队 | 只想用模型的个人和小团队 |

Poixe AI 的入口：OpenAI 兼容客户端 `https://api.poixe.com/v1`，Anthropic Messages 用不带 `/v1` 的 `https://api.poixe.com`。同一天核对的价格：`claude-sonnet-5-6` 官方 $2/$10 → **$1.60/$8.00**；`claude-opus-5-6` $4/$20 → **$3.20/$16.00**；`deepseek-v4-flash` $0.2985/$1.194 → **$0.239/$0.955**（每百万输入/输出 Token）。只想要一把 Claude Code 的 Key，买比自建划算；要的是多租户配额和审计日志，就把 new-api 或 LiteLLM 挡在前面。

## 参考来源

- [GitHub：songquanpeng/one-api](https://github.com/songquanpeng/one-api) —— 仓库信息、release 与 issue 数来自 GitHub API，2026 年 12 月 22 日
- [GitHub：QuantumNous/new-api](https://github.com/QuantumNous/new-api) 及 [README](https://github.com/QuantumNous/new-api/blob/main/README.en.md) —— 协议表、快速开始、部署说明、AGPL-3.0
- [GitHub：BerriAI/litellm](https://github.com/BerriAI/litellm) 与 [LICENSE](https://github.com/BerriAI/litellm/blob/main/LICENSE)
- [LiteLLM 文档：Quickstart (Docker)](https://docs.litellm.ai/docs/proxy/docker_quick_start) —— Compose 栈、两个密钥的用途、`No connected db.` 行为
- [Poixe AI 价格页](https://poixe.com/pricing)、[模型列表](https://api.poixe.com/v1/models)与 `price_v2`，2026 年 12 月 22 日核对
- 站内相关：[LiteLLM config.yaml 接入 Poixe AI](/blog/posts/zh/litellm-proxy-openai-compatible-provider/)、[AI 网关和 API 中转有什么区别](/blog/posts/zh/ai-api-gateway-vs-relay/)、[API 中转站怎么测](/blog/posts/zh/api-relay-test-checklist/)
