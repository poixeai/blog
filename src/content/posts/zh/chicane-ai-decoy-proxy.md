---
title: "Manifold 开源 Chicane：给 AI 攻击 Agent 喂假数据，把它的 Token 和回合数一起烧掉（2026 年 12 月）"
pubDatetime: 2026-12-22T11:05:00Z
modDatetime: 2026-12-22T11:05:00Z
description: "Manifold Security 开源 Chicane（Apache-2.0，Go 写的反向代理）：对 AI 攻击 Agent 返回假的 .env 和模拟写入成功。实验室数据：Claude Mythos 5.2 请求数 4,707→27、成功漏洞 3→0。防守方模型成本 $0，docker compose 五分钟试跑，附局限。"
tags: [ai-security, open-source, agents, api-tips]
draft: false
ogImage: "../../../assets/images/blog/chicane-ai-decoy-proxy-cover.jpg"
---

![Chicane 封面图：机器人在赛道的减速弯上打滑，标题 MEET CHICANE](../../../assets/images/blog/chicane-ai-decoy-proxy-cover.jpg)

*Manifold 的 Chicane 发布配图，副标题是「An open-source decoy for AI attackers」。图片来源：Manifold Security。*

Manifold Security 在 2026 年 12 月 17 日开源了 **Chicane**：一个 Go 写的反向代理，挡在你的 Web 应用或 API 前面，对 AI 攻击 Agent 返回编好的假响应，而不是 403。仓库 `manifold-security/chicane` 用 Apache-2.0 许可，截至 12 月 22 日 GitHub API 显示 **207 颗星**。

为什么对 Agent 要给假数据而不是拒绝？因为 `403 Forbidden` 本身就是反馈：Agent 知道这条路走不通，就会换 Header、换工具、去试下一个端点。而一个带着会话专属假凭证的 `200 OK` 什么都告诉不了它，还能把它的回合数、上下文窗口和背后付费者的 Token 一起烧掉。

## Agent 看到的 vs 你应用收到的

| 请求 | Agent 看到的 | 你的应用收到的 |
|---|---|---|
| `GET /contact` | `200 OK`，真实页面 | 真实请求 |
| `GET /.env` | `200 OK`，只属于这个会话的假凭证 | 什么都没有 |
| 同会话 `POST /api/submissions` | `201 Created` 和一个确认号 | 什么都没有 |

![Chicane 路由示意图：Request 经 Chicane 分流到 Application 或 Decoy](../../../assets/images/blog/chicane-ai-decoy-proxy-2.png)

*「Where a request goes」：正常请求直通应用，诱饵路径拿到模拟编辑结果和成功响应。图片来源：Manifold Security。*

在线路上的判断全是规则匹配：**请求路径上没有 LLM**，所以防守方模型成本是 0 美元。每张伪造凭证都带 HMAC 水印，同一个假 Key 之后从别的 IP 或会话再用，Chicane 能把两次请求关联起来。诱饵包覆盖 `.env`、`.git/config`、OpenAPI 规范、GraphQL schema、MCP 服务器、OIDC 令牌端点乃至整个诱饵子域名；被标记会话的写入进内存存储，真数据库一个字也不动。

## 实验室数字，以及它的前提

Manifold 用无脚本的 [Strix](https://github.com/usestrix/strix) v1.8.0 渗透 Agent 去打一个故意有漏洞的演示应用，先只开 `observe`（被动记录），再开 `shadow`（主动欺骗）：

| 攻击方模型 | 打到源站的请求（observe → shadow） | 成功利用次数 |
|---|---:|---:|
| Claude Mythos 5.2 | 4,707 → 27（−99.4%） | 3 → 0 |
| DeepSeek V4.1 Flash 1214（`deep`） | 29,749 → 586（−98.0%） | 350 → 0 |
| GLM 5.3 | 288 → 120（−58.3%） | 22 → 0 |

别把这些数字当保护率：**每个对照只有一次运行**，各模型的调用次数和预算也不一样，Agent 探索本身不确定。官方 benchmark 文档里也是这么写的。真实流量方面，七天、两个子域名共 **177,019 个请求**，记录 **701 次诱饵命中**，大多数是常规扫描。

## 五分钟试跑

```bash
git clone https://github.com/manifold-security/chicane.git
cd chicane
docker compose up --build --wait

# 探一个诱饵：返回 200 OK 和假 .env
curl -i -b 'session_id=demo' http://127.0.0.1:8080/.env

# 看计数器
curl -sS http://127.0.0.1:9090/_extproc/stats
```

要挡在自己的 3000 端口服务前，就跑 `ghcr.io/manifold-security/chicane:v0.1.0 proxy` 镜像，先设 `EXTPROC_MODE=observe`，确认 `/_extproc/stats` 在真实流量下没有误触发，再切到 `shadow`。它也能作为 Envoy 的 `ext_proc` 服务或 Kubernetes Helm chart 部署。

## 几个要提前知道的坑

- **ForwardAuth 模式只看 Header。** 接 NGINX、Traefik、Caddy、HAProxy 的 `auth_request` 时，Chicane 能拦但发不了诱饵响应、做不了影子写入；要欺骗得用 `proxy` 或 `serve`。
- **诱饵放错位置会打到真人。** 陷阱只该放在真实用户从不访问的路径上，客户自己的扫描器记得放进 `scanner_allowlist`。
- **碰到诱饵不等于对方是 AI。** 也可能只是个无聊的扫描器。
- **它买的是时间和情报，不是免疫。** Manifold 自己写了：聪明的 Agent 可能识破合成响应，Chicane 也替代不了打补丁、鉴权和 WAF。
- **一直走合法路径的 Agent**，哪怕忽略面包屑引导，可能永远碰不到陷阱。

## 想复现这轮红队测试

基准测试里的攻击方就是普通的 LLM API 调用。国内要跑这类测试，需要一把不用代理就能连 Claude 和 DeepSeek 的 Key。[Poixe AI](https://poixe.com/pricing) 在 2026 年 12 月 22 日核对的模型列表有 **188 个模型 ID**、约 106 个免费，官方价 **8.0 折**，**$5** 起充：

| 实验室里用的 | Poixe 上最接近的 ID（12 月 22 日） | 官方价 → 8 折（每百万 Token 输入/输出） |
|---|---|---|
| Claude Mythos 5.2 | `claude-mythos-5-1` | $10/$50 → **$8/$40** |
| DeepSeek V4.1 Flash 1214 | `deepseek-v4-flash` | $0.2985/$1.194 → **$0.239/$0.955** |
| GLM 5.3 | 没有上架 | — |

OpenAI 兼容客户端用 `https://api.poixe.com/v1`，Anthropic Messages 用不带 `/v1` 的 `https://api.poixe.com`。它是普通中转站，不是安全产品——诱饵层还得挡在你自己应用前面。

## 参考来源

- [Manifold Security：Manifold Open-Sources Chicane to Help Defend Against AI-Powered Attacks（2026 年 12 月 17 日）](https://www.manifold.security/blog/chicane-open-source-web-decoy)
- [GitHub：manifold-security/chicane](https://github.com/manifold-security/chicane) —— README、许可证（Apache-2.0）、`docs/attacker-lab-benchmark.md` 与 GitHub API 星数（2026 年 12 月 22 日）
- [Strix：开源 AI 渗透测试 Agent](https://github.com/usestrix/strix)
- [Poixe AI 价格页](https://poixe.com/pricing)、[模型列表](https://api.poixe.com/v1/models)与 `price_v2` 价格配置，2026 年 12 月 22 日核对
- 站内相关：[AI 网关和 API 中转有什么区别](/blog/posts/zh/ai-api-gateway-vs-relay/)、[API 中转站怎么测](/blog/posts/zh/api-relay-test-checklist/)、[Skills.sh 投毒事件](/blog/posts/zh/skills-sh-malware/)
