---
title: "请求超时了还被扣费？Poixe Recoveries API 帮你把中断的响应捞回来"
pubDatetime: 2026-12-16T16:33:00Z
modDatetime: 2026-12-16T16:33:00Z
description: "非流式 LLM 请求超时，不代表上游没跑完：响应可能已经生成并扣费。Poixe 的 Recoveries API 免费提供查询、反查和取回接口，3 天内可凭 request_id 拿回完整结果，附 cURL 示例、匹配规则和超时设置。"
tags: [api-gateway, api-development, recoveries, error-handling]
draft: false
ogImage: "../../../assets/images/blog/recoveries-api-cover.png"
---

![Poixe 文档「中断响应找回」页面，展示 /v1/recoveries 接口地址](../../../assets/images/blog/recoveries-api-cover.png)

*Poixe 文档的「中断响应找回（Interrupted Response Recovery）」页面。图片来源：Poixe 文档页面截图。*

非流式（`stream: false`）请求发出去，连接断了，客户端报超时。很多人的第一反应是立刻重试——于是同一个问题付了两次钱，因为上游其实很可能已经把结果生成完了、也照样计费了。Poixe 的 Recoveries API 就是补这个洞的：网关会临时保存被中断请求的响应，几天内可以凭 `request_id` 取回，不用重新生成。

这套接口的地址是 `https://api.poixe.com/v1/recoveries`，文档写得很直接：**接口免费，且只有请求真的被中断时才会产生一条记录**。

## 记录是怎么产生的

Recoveries 针对的是**非流式请求**（`stream: false`）。流程是这样的：

1. 你正常调用 Chat Completions、Responses 等协议的接口。
2. 连接中断——客户端网络抖动、代理或 CDN 强制超时、服务端短暂波动，或者你自己设的客户端超时先到了。
3. 上游可能已经完成并正常扣费，只是结果没送到你手里。Poixe 会把这次请求和响应内容自动存成一条恢复记录，不需要你提前做任何设置。
4. 你拿到 `request_id`，把存下来的响应完整取回。

对成本控制来说，关键就是这个顺序：长请求超时后，**先查 Recoveries，再决定要不要重试**，比直接重发便宜得多。

## 五个接口

| 方法 | 路径 | 用途 |
|---|---|---|
| `GET` | `/v1/recoveries` | 列出当前账号的暂存记录（只有 id 等摘要，不含响应体） |
| `GET` | `/v1/recoveries/{request_id}` | 取回原始请求和完整响应体 |
| `POST` | `/v1/recoveries/lookup` | 拿原始请求 JSON 反查候选记录 |
| `DELETE` | `/v1/recoveries/{request_id}` | 删除单条记录 |
| `DELETE` | `/v1/recoveries?all=true` | 删除全部记录，支持 `dry_run=true` 预览 |

请求头和普通调用一致：`Authorization: Bearer $POIXE_API_KEY` 加 `Content-Type: application/json`。

## 三步把结果拿回来

第一步，看看存了什么：

```bash
curl https://api.poixe.com/v1/recoveries \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json"
```

```json
{
  "count": 2,
  "items": [
    {
      "request_id": "2026012915290514121203",
      "created_at": 1769671758,
      "interrupted_reason": "context canceled",
      "request_body_hash": "6ded87ad1c72779a"
    }
  ]
}
```

第二步，按 `request_id` 取详情：

```bash
curl https://api.poixe.com/v1/recoveries/2026012919284634345521 \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json"
```

返回里有 `request.body_raw`（原始请求 JSON 字符串）、`response.body_raw`（完整的上游响应，和当时正常返回的内容一致）以及 `response_body_size`。把 `response.body_raw` 解析成 JSON 就能当普通返回用——token 当时已经计过费，不会再扣一次。

如果你手里还留着当时发出的请求体，可以跳过列表，直接反查：

```bash
curl https://api.poixe.com/v1/recoveries/lookup \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-4o-mini","messages":[{"role":"user","content":"Prove Fermat'"'"'s Last Theorem."}],"stream":false}'
```

![Poixe 文档 lookup 接口页面，展示 cURL 请求体和返回示例](../../../assets/images/blog/recoveries-api-lookup.png)

*lookup 接口文档页：提交原始请求 JSON，返回候选记录。图片来源：Poixe 文档页面截图。*

## lookup 是怎么匹配上的

lookup 不做模糊比对。系统会解析你的 JSON，按**键名排序**重新序列化，算 SHA-256，取**前 8 字节（16 位十六进制）**当作 `request_body_hash`。所以：

- 不受影响：空格、缩进、换行，以及对象字段顺序。
- 会改变哈希：任何字段值有差异、多一个或少一个字段、数组内元素顺序变了（比如 `messages` 的顺序）。`content` 里多打一个空格就匹配不上了。

建议把发出去的请求体原样落日志，而不是事后再手敲一遍。

## 保留期、体积限制和数据安全

- 记录默认保留 **3 天**，到期自动删除。想提前清理可以调删除接口；`dry_run=true` 只返回 `would_delete` 数量，不会真删。
- 原始请求体超过 **20 MB** 时不保存请求内容，`request.body_raw` 会返回 `__OMITTED_TOO_LARGE__`，但不影响取回响应。
- 记录按账号隔离，文档说明只有当前用户能访问自己的数据，且不会用于任何其他用途。

## 超时的另一半问题

取回是兜底，预防才是根本——而预防的关键是换接口地址。主接口 `https://api.poixe.com` 走 Cloudflare CDN，有 **120 秒强制超时**。长推理链、大段输出、复杂工具链很容易踩线。这种情况官方文档给了不走 CDN 的裸金属直连副接口，理论上限约 600 秒：

```text
https://api-eu-central-1-dc8.poixe.com
https://api-eu-central-1-dc15.poixe.com
```

两个都是单点节点，不是高可用架构，推荐在客户端里做 dc8 / dc15 的自动故障切换。另外还有两个备用域名 `de-fsn-std.api-px.com`（高吞吐）和 `nl-ams-cn.api-px.com`（线路优化），主域名被运营商限速时可用。密钥和协议都不变，只换域名。

两个一起用：长耗时、非流式任务发到直连副接口；万一还是失败了，先查 `/v1/recoveries`，再决定要不要花第二份钱。

## 参考来源

- Poixe 文档 — 中断响应找回：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/overview（2026-12-16 核对）
- Poixe 文档 — 列出暂存响应：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/list
- Poixe 文档 — lookup 反查：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/lookup
- Poixe 文档 — 获取暂存响应详情：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/get
- Poixe 文档 — 删除所有暂存响应：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/delete-all
- Poixe 文档 — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
