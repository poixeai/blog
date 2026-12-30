---
title: "LiteLLM 网关被两拨人搬空 AI 供应商密钥：一张 100 万美元的虚拟 key，和一份一个字符一个字符读出来的 251 位密文（2026 年 12 月）"
pubDatetime: 2026-12-30T12:35:00Z
modDatetime: 2026-12-30T12:35:00Z
description: "Lupovis 公布了两拨互不相干的攻击者的工作文件：一拨借 Next.js 漏洞进集群、偷走 master key 后自己开了一张 100 万美元预算的虚拟 key；另一拨用 4 月就修好的 SQL 注入，从 LiteLLM_CredentialsTable 里一个字符一个字符地抠出供应商凭据。附 12 月 18 日那 5 个公告，今晚该查的 SQL 和日志，以及用托管网关时到底什么在保护你的 key。"
tags: [litellm, security, api-keys, ai-gateway]
draft: false
ogImage: "../../../assets/images/blog/litellm-gateway-key-theft-cover.png"
---

![GitHub 上 BerriAI/litellm 的安全公告页，2026 年 12 月 30 日：前五条就是 12 月 18 日那一批，两条 Critical、三条 High，都没有 CVE 编号](../../../assets/images/blog/litellm-gateway-key-theft-cover.png)

*2026 年 12 月 30 日截的 GitHub 安全公告列表。最上面五行是 12 月 18 日那一批：两条 Critical、三条 High，都没有 CVE 编号。*

LiteLLM 是很多团队塞在自家应用和模型厂商之间的开源代理。它卖的就是一件事：应用不该拿着真 key，应用只拿代理发的「虚拟 key」，真正的 OpenAI、Anthropic、Gemini、Bedrock key 放在代理里。

**12 月 30 日**，The Hacker News 和 iThome 跟进了一份 Lupovis 12 月 21 日发布的报告，而这份报告几乎是给上面那句承诺的一记正面回答：两拨互不相干的攻击者，工作文件里存的都是把 LiteLLM 网关里它本该守住的东西搬空的记录。入口不同，两条路最后落在同一张表上。

## 两拨人，同一张表

| | 第一拨（`172.86.86[.]97`） | 第二拨（`15.235.119[.]50`） |
|---|---|---|
| 怎么进 | React2Shell（CVE-2025-55182）打一家土耳其公司的 Next.js 前端 | 公网可访问的网关，走 CVE-2026-42208 |
| 路径 | Next.js 远程代码执行 → Kubernetes 集群 → Node 进程环境里的 `LITELLM_MASTER_KEY` | 代理校验 key 时的盲注 SQL |
| 拿到了什么 | 9 把能用的供应商 key：Anthropic、OpenAI、Gemini、Replicate 各 2，ElevenLabs 1 | `LiteLLM_CredentialsTable` 里的加密凭据，一个字符一个字符抠 |
| 留后手 | 一张名为 `<victim>-audit` 的虚拟 key，`max_budget` 100 万、`duration` 30 天、不限模型 | 没看到；没有 salt key，密文没用 |
| 规模 | 53 个编号载荷阶段；全部阶段在 11 月 16 日前已放上服务器，Lupovis 当天拿到 | 目标名单 79 个域名；Lupovis 12 月 20–21 日拿到工作区 |

第一拨人根本没打 LiteLLM。他们从旁边那个站点拿到集群里的代码执行，把 master key 从应用环境变量里拽出来，然后用管理员身份去问网关的 API。当 `/model/info` 把供应商 key 打了码——Lupovis 的原话是「网关尽到了它的职责」——他们绕开 API：拿到 Postgres 密码，连上 `litellm` 库，直接查凭据表。之后是同集群里的 Infisical 密钥管理器，再往财务库去。它把 9 把供应商 key 逐个拿去真接口验证（`Reply with exactly: CL_OK`、`say OK` 配 `max_tokens` 8），继续往下，第 51 个阶段的名字叫 `money`。

第二拨反过来：把八个月前一个 SQL 注入的修复 commit 翻出来，对着没打补丁的网关做盲注。日志里先读出凭据名（`VolcEngine|BytePlus`，19 个字符），再读一个 251 字符的值，每 10 个字符报一次进度。存下来的是 LiteLLM 默认的 XSalsa20-Poly1305 密文——76 字节里 24 字节 nonce、16 字节 tag，剩 36 字节是明文，正好是一把供应商 key 的长度。两条里有一条读串了一位，因为公网盲注就是这样。

## 八个月没打上的那个洞

那个 SQL 注入是 **CVE-2026-42208**，GHSA-r75f-5x8p-qvmc，**Critical 9.3**：「代理校验 API key 时的数据库查询把调用方传来的 key 值拼进了查询文本，而不是当独立参数传」。不需要认证——在任意 LLM 路由（例如 `POST /chat/completions`）带一个构造好的 `Authorization` 头，就能从错误处理路径走到这条查询。影响 `>=1.81.16, <1.83.7`，修复版本 `1.83.7`，临时缓解是 `general_settings` 下开 `disable_error_logs: true`。发现方是腾讯云鼎实验室。The Hacker News 提到，4 月公开后约 36 小时就被野外利用。

![GHSA-r75f-5x8p-qvmc：Critical 9.3，受影响版本 >=1.81.16 <1.83.7，1.83.7 修复，CVE-2026-42208](../../../assets/images/blog/litellm-gateway-key-theft-2.png)

*4 月那个 SQL 注入的公告页，2026 年 12 月 30 日截图。*

## 还有 12 月 18 日那五个

同一时间，LiteLLM 在 12 月 18 日发了 5 个公告：两条 Critical（9.9 与 9.8）、三条 High（8.8、8.2、7.5），**全都没有 CVE 编号**：

- **9.9**（GHSA-6g5v-v6mm-qqfv）：`Content-Type` 写成大小写混排的表单头，认证环节看到空 body，路由处理环节又把同一个 body 当 JSON 读，于是本来会拦字段的检查等于空跑。任意一把虚拟 key（哪怕只允许调一个模型）都能把供应商请求指到自己选的地址，拿到那个模型配置的供应商 API key，还能读到环境变量里的 master key 和数据库地址。
- **9.8**（GHSA-pr9m-xfj5-j534）：未认证也能通过失败认证的 spend-log 查询注入，直接拿到 `proxy_admin`。
- **8.8**（GHSA-w3rf-r5cc-8jcg）：crafted 的 spend-log 字段造出 `proxy_admin`，再用 `custom_code` guardrail 逃出沙箱进容器。
- **8.2**（GHSA-9wxp-g93x-vmcv）：失败请求也能往账本里写虚假消费；配了 `litellm_settings.max_budget` 的代理可以被刷到所有 key 全部停摆。
- **7.5**（GHSA-p8hg-wgxh-3m7x）：MCP 服务器的 OAuth 端点取自它自己的 discovery 文档，未认证调用者能把代理当 SSRF 中继用。

修复版本是 1.108.33、1.112.9、1.113.7 和 1.114.1。注意 1.114.0 本身也在受影响区间里；更早的 1.108.21 和 1.111.1 只堵住了「不需要 key」那条路。Vero Security 当天发了把 9.9 那条链到编码 Agent 上执行命令的 PoC（10 月 7 日就报了，没有野外利用的证据）。

## 今晚就能在自己网关上跑的排查

Lupovis 给的排查清单短得可以直接跑：

- **野生的虚拟 key**：查 `LiteLLM_VerificationToken` 最近 120 天创建的、`max_budget` ≥ 10000 或没有模型列表、或者别名带 `audit` 的 key。
- **Postgres 日志里的注入痕迹**：`string_agg`、`information_schema`、`pg_sleep`、`credential_values::text`、`litellm_params::text`。
- **访问日志里的请求形状**：外网来的 `GET /model/info`、不是管理网段发来的 `POST /key/generate`、带 `"transport":"stdio"` 的 `POST /mcp-rest/test/connection`（就是 CVE-2026-42271 那个命令注入形状，12 月 21 日有人在 Lupovis 传感器上试过）。
- **消费日志里的测试 prompt**：`Reply with exactly: CL_OK`、`say OK`、`max_tokens` 8 或 64，同一把 key 连着试好几个模型。
- **去厂商那边吊销，不要只在 LiteLLM 里轮换**。Anthropic、OpenAI、Google 都按 key 记用量；在 LiteLLM 里换了 key，被偷走的那份照样活着。

修法都是机械活：升级；给 `LITELLM_SALT_KEY` 一个自己的随机值，别让它回落到 master key；别把 master key 放进应用 pod 和镜像读得到的 `.env`；发给应用的是有预算的虚拟 key，不是管理员 key；`/ui`、`/key/*`、`/config/*`、`/mcp-rest/*` 别挂在公网上。

为什么有人盯着这里看规模就知道：12 月 21 日 Shodan 上页面标题带「LiteLLM」的公网主机有 **7,795 台**——美国 1,891、中国 1,118、德国 597、新加坡 386。另外 Broadcom 的蜜罐活动（他们叫 Mooncrack）在 10 月 10–16 日间往 LiteLLM 与 MCP 端点打了 267 次请求，试的是云元数据 SSRF、MCP 代码注入和通过 `Authorization` 头的 SQL 注入。这些都不需要模型本身有 bug。

## 如果你不自建网关

用托管网关的话，上面两条路跟你无关：没有数据库、没有 master key、没有 pod 环境变量可摸。但第三条成立——泄漏出去的 key 就是别人拿你的余额跑推理，和这份报告是同一个形状，只是少了几步。

在 Poixe AI，每个令牌可以单独设过期时间、美元消费上限、速率限制和模型白名单，请求按令牌名记日志（日志滚动保留 3 天）。按客户端或按任务各建一个令牌，额度设成丢了也不心疼的数，活干完就删。12 月 30 日 Poixe 有 188 个模型 ID，按官方价 8.0 折，$5 起充；一个 OpenAI 兼容入口 `https://api.poixe.com/v1`（Anthropic Messages 是 `https://api.poixe.com`，没有 `/v1`）。

Lupovis 报告里那句最不动听的话值得记下来：一个网关有多安全，取决于旁边那个握着它 master key 的应用有多暴露。

## 参考来源

- [Two crews, one table: how attackers are emptying LiteLLM gateways of AI provider keys — Lupovis，2026 年 12 月 21 日](https://www.lupovis.io/blog/litellm-gateways-ai-provider-keys-two-crews)
- [React2Shell Attacker Steals LiteLLM Master Key, Creates Virtual Key With $1 Million Budget — The Hacker News，2026 年 12 月 30 日](https://thehackernews.com/2026/12/react2shell-attacker-steals-litellm.html)
- [Critical LiteLLM Proxy Flaws Enable Admin Takeover and AI Provider API Key Theft — The Hacker News，2026 年 12 月 18 日](https://thehackernews.com/2026/12/critical-litellm-proxy-flaws-enable.html)
- [GHSA-r75f-5x8p-qvmc：SQL injection in Proxy API key verification（CVE-2026-42208）— GitHub](https://github.com/BerriAI/litellm/security/advisories/GHSA-r75f-5x8p-qvmc) · [公告列表](https://github.com/BerriAI/litellm/security/advisories)
- [LiteLLM API key to RCE on every coding agent — Vero Security](https://www.vero.security/blog/litellm-api-key-to-rce-on-every-coding-agent)
- [Mooncrack: AI gateway credential theft — Symantec / Broadcom Threat Intelligence](https://www.security.com/threat-intelligence/mooncrack-ai-gateway-credential-theft)
- [创建令牌（过期时间、授权额度、速率/模型限制）— Poixe AI 文档](https://docs.poixe.com/cn/docs/dashboard/create-tokens) · [查看日志（保留 3 天）](https://docs.poixe.com/cn/docs/dashboard/logs) · [Poixe AI pricing](https://poixe.com/pricing)
