---
title: "怎么查 Poixe API 用了多少钱：/dashboard/billing/usage 还能用，单位是美分（2026-12 实测）"
pubDatetime: 2026-12-27T04:15:00Z
modDatetime: 2026-12-27T04:15:00Z
description: "两个文档里没写的 OpenAI 老账单接口，在 api.poixe.com 上用普通 API Key 直接能调：GET /dashboard/billing/usage 返回累计消耗（美分），/dashboard/billing/subscription 返回一段占位字段。实测一笔 3026 输入 / 400 输出的 gpt-4.1 请求，增量与 8 折后的官方价相差 0.37%。"
tags: [api-billing, api-usage, poixe, openai-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/poixe-api-usage-billing-endpoint-cover.png"
---

![Poixe 文档系统接口 → 账户：GET https://sys.poixe.com/api/account 的 curl 示例与 JSON 响应](../../../assets/images/blog/poixe-api-usage-billing-endpoint-cover.png)

*截图：docs.poixe.com，系统接口 → 账户，2026-12-27 截。这是文档里查**余额**的正路——要系统令牌，域名是 `sys.poixe.com`；它不给「已经花了多少」。*

用中转站的人迟早会问同一句：我到底花了多少、还剩多少？Poixe 文档对前半个问题的答案是控制台日志页，而日志**只保留最近 3 天**。但还有一扇门一直开着，几乎没人提：OpenAI 老版 dashboard 的账单接口，在 `api.poixe.com` 上用普通 API Key、一条 `curl` 就能调。

**2026 年 12 月 27 日 12:02–12:05（北京时间）**，我用本博客的账号把这些接口逐个打了一遍，下面全是原始返回。

## 文档里没写的两个接口

```bash
curl https://api.poixe.com/dashboard/billing/usage \
  -H "Authorization: Bearer $POIXE_API_KEY"
# {"object":"list","total_usage":5942.096581045493}

curl https://api.poixe.com/dashboard/billing/subscription \
  -H "Authorization: Bearer $POIXE_API_KEY"
# {"object":"billing_subscription","has_payment_method":true,
#  "soft_limit_usd":100,"hard_limit_usd":100,"system_hard_limit_usd":100,
#  "access_until":0}
```

加 `/v1` 前缀（`/v1/dashboard/billing/usage`）同样可用，换到备用域名 `nl-ams-cn.api-px.com` 返回的也是同一个数。这两条路径在 `docs.poixe.com` 里搜不到。

| 探测 | 结果 |
| :--- | :--- |
| `GET /dashboard/billing/usage` | 200，`total_usage` 单位是美分 |
| `GET /v1/dashboard/billing/usage` | 200，数值相同 |
| `GET /dashboard/billing/subscription` | 200，一段占位对象 |
| `GET /dashboard/billing/credit_grants` | 404 `page not found` |
| `GET /dashboard/billing/credit_balance` | 404 |
| `GET /v1/credits`、`/v1/credits/balance`、`/v1/usage` | 404 |
| 带 `?start_date=2026-01-01&end_date=2026-01-02` | 200，**数值不变**（日期过滤被忽略） |
| 不带 key / 错 key | **400** `Incorrect API key provided.` |
| 用 `x-api-key` 或 `x-goog-api-key` 代替 Bearer | 200 |

单位是**美分**不是美元，而且是账号的**累计消耗**：测试账号当时读到 `5942.096581045493`，也就是一共花了 **$59.42**。`subscription` 那个对象是照着 OpenAI 老格式抄的装饰品——三个一模一样的 `100` 上限、`access_until: 0`——别把它当成你的充值上限。

## 这个数和价目表对得上吗？

对得上。我发了一笔 `gpt-4.1` 请求（让它列 1 到 300），前后各读一次 `total_usage`：

| 项目 | 数值 |
| :--- | ---: |
| 请求前 `total_usage` | 5936.89129255 |
| 请求后 `total_usage` | 5937.6341932 |
| 增量 | 0.74290065 美分 = **$0.0074290** |
| 响应里的 token 数 | 输入 3,026 / 输出 400 |
| 官方价 $2 入 / $8 出（每百万） | $0.009252 |
| 官方价 × 0.8（Poixe 折扣） | **$0.0074016** |

实测比 8 折价**高 0.37%**，用来对账够用。新数值在响应后第一次采样（0–5 秒内）就已经出现；同样形状的一笔 `gpt-4o-mini:free` 请求，计数器增量恰好是 `0`。

测量有个前提要注意：`total_usage` 是整个账号的一个数，同一时段我先空采 20 秒，没发任何请求它就涨了 0.16 美分——同账号上别的脚本也在往上加。一笔 15 token 的小请求只值约 0.0002 美分，完全淹没在这层噪声里，所以上面那笔测试我用了约 3,000 输入 token。

## 真正扣你钱的是哪个模型

响应头会告诉你背后的处理方：

```
poixe-balancer-model: gpt-4o-mini
poixe-balancer-provider: azure
poixe-processed-model: gpt-4o-mini-2024-07-18
poixe-request-id: 2026122712080299314545
```

这个 `azure` 就是公开价格源里的厂商段（`chatgpt/azure/gpt-4o-mini`），`poixe-processed-model` 是实际计费的模型。它不一定等于你填的别名：本轮测试里一笔 `gemini-2.5-flash` 请求，返回的 `poixe-processed-model` 是 `gemini-3.5-flash-lite`。

## 它做不到什么，余额又在哪

- **不能选时间段。** `start_date`、`end_date` 传了会被忽略，每次都返回全生命周期累计值。
- **没有拆分。** 不分模型、不分令牌、不分天；Poixe 也没有 OpenAI 那种 `GET /v1/organization/costs` 报表（那个还要 Admin Key）。
- **没有余额。** `credit_grants`、`credit_balance` 都是 404。

余额在另一个域名、另一种令牌：`GET https://sys.poixe.com/api/account`（系统令牌在 poixe.com/setting/system 建）返回 `{"id":…,"email":…,"level":…,"balance":42.750,"timestamp":…}`，`balance` 单位美元、保留三位小数，`level` 是折扣档位。系统令牌那一侧怎么用、以及按令牌拆分的消耗（`/api/tokens`），之前那篇 [Poixe API 用量监控：系统令牌、/api/account 与 /api/tokens](/blog/posts/zh/poixe-system-token-usage-monitor/) 讲过了。再重复一遍那个文档 bug：系统令牌页的卡片仍写着 `GET https://sys.poixe.com/api/account/balance`，实测是 `404 page not found`，要用 `/api/account`。

单笔明细看控制台日志 poixe.com/log（令牌名、请求模型 / 处理模型、理论消耗与实际花费、折扣系数），但这些行 3 天后滚掉，要留账只能自己落库。

![Poixe 文档「查看日志」页：保留策略——日志仅保留最近 3 天](../../../assets/images/blog/poixe-api-usage-billing-endpoint-2.png)

*截图：docs.poixe.com，控制台 → 查看日志 → 保留策略，2026-12-27 截。3 天，滚动更新。更早的只能从你自己的记录里来——或者靠上面那个累计计数器做差。*

## 一个小的花费记录脚本

```python
import os, requests

B = "https://api.poixe.com"
H = {"Authorization": "Bearer " + os.environ["POIXE_API_KEY"]}

def spent_usd():
    r = requests.get(B + "/dashboard/billing/usage", headers=H, timeout=30)
    return r.json()["total_usage"] / 100.0

start = spent_usd()
# ... 跑你的请求批次 ...
print(f"this run cost ${spent_usd() - start:.6f}")
```

因为计数器是全账号的，做差只有在账号安静、或者批次足够大的时候才准；否则还是把每个响应里的 `usage` 记下来自己算钱。

## 参考来源

- Poixe 文档，系统接口 → 账户（`GET https://sys.poixe.com/api/account`，余额美元）：https://docs.poixe.com/cn/api-reference/system-api/account/overview
- Poixe 文档，系统令牌页（卡片仍写着会 404 的 `/api/account/balance`）：https://docs.poixe.com/cn/docs/dashboard/system-tokens
- Poixe 文档，查看日志（只保留最近 3 天、费用字段）：https://docs.poixe.com/cn/docs/dashboard/logs
- 接口实测，2026-12-27 12:02–12:05 CST：api.poixe.com 与 nl-ams-cn.api-px.com 上的 `GET/POST /dashboard/billing/*`、`/v1/credits`、`/v1/usage`
- 价格：https://poixe.com/pricing 与公开价格源（gpt-4.1：$2 入 / $8 出 每百万，8 折）
- OpenAI API 参考，Usage → Costs（`GET /v1/organization/costs`，需 Admin Key）：https://developers.openai.com/api/reference/resources/admin/subresources/organization/subresources/usage/methods/costs/
