---
title: "Claude Code 中转站怎么选：充值前先测这 6 项（2026）"
pubDatetime: 2026-12-16T19:10:00Z
modDatetime: 2026-12-16T19:10:00Z
description: "中转站推荐看什么？倍率只是幌子。协议是否原生、提示缓存能不能命中、120 秒超时、中断请求怎么计费——选 Claude Code 中转站之前先查这 6 项。"
tags: [claude-code, api-gateway, pricing, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-relay-cover.png"
---

![status.poixe.com 展示 5 个 API 节点与 90 天可用率](../../../assets/images/blog/claude-code-relay-cover.png)

*截图：status.poixe.com（2026-12-17），5 个 API 节点，各自带 90 天可用率条。*

搜「Claude Code 中转站」会跳出一堆站点和榜单帖，几乎全在比一个数字：倍率。这个数字对你跑一个月的 Claude Code 到底花多少钱，其实说明不了多少。下面这 6 项才是最后会出现在账单上的东西，充值之前先查一遍。

## 1. 协议是不是原生 Anthropic Messages

Claude Code 不走 OpenAI 的 Chat Completions，它把 Anthropic Messages 请求发到 `ANTHROPIC_BASE_URL`，这个 Base URL **不带 `/v1`**。有些站会把 Messages 收下来再转成别的协议发给上游，工具调用、思考块、`cache_control` 这些字段恰恰是最容易在转换里丢掉的东西。

先看文档里有没有协议列表。Poixe AI 的文档写的是四种协议并列——Chat Completions、Responses、Anthropic Messages、Gemini Content——之间不做格式转换，Claude 模型收到的就是真正的 Anthropic 请求体。一条 curl 就能验：

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $KEY" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-4-6","max_tokens":16,
       "messages":[{"role":"user","content":"hi"}]}'
```

能返回标准的 Anthropic message 对象，Claude Code 就没问题。如果模型名和厂商官方写法不一样，也要警惕——正常做法是沿用上游原名，Poixe 只是额外加了可选的 `provider/` 前缀和 `:free` 后缀。

## 2. 提示词缓存在负载均衡下还命中吗

这是最大的一块隐性成本。厂商对缓存命中的输入只收大约十分之一的价格，但**缓存属于某个具体的上游渠道**，不跨渠道共享。中转站如果把请求轮流打到不同渠道，每一轮缓存都失效，同样 2.5 万 token 的上下文你每轮都按全价付。

Poixe 的做法写在它的提示词缓存文档里：把 **用户 + 模型** 绑定到同一个渠道，有效期 **5 分钟或 100 次请求**，渠道报错立即解绑。文档给的例子：Claude Code 一轮带 25,648 个缓存命中 token，费用从 **$0.1335** 降到 **$0.01849**，省 86%。所以问清三件事：有没有缓存亲和、绑多久、缓存命中 token 按不按官方的缓存价计费。

## 3. 60 秒、120 秒的时候会发生什么

Agent 的长回合能连续流式输出好几分钟。Poixe 的主节点 `https://api.poixe.com/` 在 Cloudflare 后面，CDN 有 **120 秒硬超时**——撞上就返回一个 HTML 错误页而不是 JSON，看起来像客户端坏了，其实是 CDN 掐的。文档里另列了不经过 CDN 的裸金属备节点（约 600 秒理论上限）和两个备用域名 `de-fsn-std.api-px.com`、`nl-ams-cn.api-px.com`，同一个 token、同一套协议。

值得付费的站会公开多个节点和一个状态页。上面的截图就是：5 个节点各带 90 天可用率，抓取时主节点显示 99.995%。实时数据在 status.poixe.com。

## 4. 连接断了，会重复扣费吗

这个场景价格页从来不提：你发了一个非流式请求，连接断了（电脑休眠、CDN 超时、Wi-Fi 抖一下）。客户端记了条报错，但上游可能已经跑完并且计费了。这时候无脑重试，就是付两次钱。

Poixe 用 recoveries 扩展接口处理这事：平台把请求和响应暂存成一条记录，你从日志里拿到 `request_id`，再 `GET /v1/recoveries/{request_id}` 取回完整结果；也可以用 `lookup` 拿原始请求反查。这是实打实的差异点。没有同类机制的中转，在不稳定网络下每次出错都得预算重复扣费。

## 5. 价格：官方价折扣，还是倍率

倍率通常定义为「每 $1 官方用量你要付多少人民币」（充值比例 × 分组倍率，OpenPrice 的定义），把币种和充值档位混在一起，所以两家都写 0.6x 实际可能不一样，而且最低那档往往是覆盖不全的活动分组。

Poixe 走的是另一条：每次请求按厂商官方价算出官方成本，再扣 **8.0 折（便宜 20%）**，也就是官方美元价 × 0.8，**$5 起充**。2026-12-17 核对，平台上架 **186 个模型**，其中 **106 个免费可调**，同一把 Key 通用。注意同名模型可能由多家厂商提供、标准价不同：`default` 路由会自动均衡，写死 `provider/model` 就固定走那一家。

## 6. 能不能小额试，出错有没有凭证

用最低额度（$5）充一次，跑一个真实的 Claude Code 任务，再看日志。靠谱的网关报错会告诉你这是谁的锅：Poixe 对 400（多个鉴权头冲突）、403（令牌被锁定）、503（模型过载）都给了格式化错误体和 `Poixe-Error-Source`、`Poixe-Request-Id`，这两个值就是找客服时对方要先看的。返回 HTML 则是第 3 条的 CDN 超时，不是 Key 错了。

| 检查项 | 要问的问题 | 不查的代价 |
|---|---|---|
| 协议 | 原生 Anthropic Messages，不转换？ | 工具调用异常、思考块丢失 |
| 缓存 | 有无缓存亲和、缓存命中怎么计价？ | 每轮按全价付输入 |
| 超时 | 有没有不带 120 秒限制的第二节点？ | 长回合中途断掉 |
| 失败计费 | 请求中断了能不能找回？ | 重试就重复扣费 |
| 定价 | 官方价折扣还是倍率？ | 活动分组一周后到期 |
| 透明度 | 状态页、请求 ID、错误文档？ | 出问题只能盲猜 |

最便宜的倍率，很少等于最便宜的一周。一个把你的缓存命中全丢掉、或者让你重跑半小时回合的站，成本可能比 0.2x 的倍率差还高——而唯一的验证方式，就是用平台允许的最小额度实测一次。

## 参考来源

- Poixe 文档 — 提示词缓存（缓存亲和性路由）：https://docs.poixe.com/cn/api-reference/introduction/prompt-caching
- Poixe 文档 — 接口地址（Base URL、节点与超时）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 模型命名：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe 文档 — 错误类型概览：https://docs.poixe.com/cn/api-reference/introduction/errors/overview
- Poixe 文档 — 响应找回（Recoveries）：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/overview
- Poixe 文档 — 账单充值：https://docs.poixe.com/cn/docs/dashboard/top-up
- Poixe AI 价格：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
- Poixe 状态页：https://status.poixe.com/
- OpenPrice 公开数据（倍率定义）：https://openprice.club/open-data/relay.json
- 模型列表：https://api.poixe.com/v1/models（2026-12-17 核对）
