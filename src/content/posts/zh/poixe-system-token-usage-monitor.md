---
title: "Poixe API 余额与用量监控：系统令牌、/api/account、/api/tokens，附每 Key 花费脚本（2026）"
pubDatetime: 2026-12-20T08:00:00Z
modDatetime: 2026-12-20T08:00:00Z
description: "用一个系统令牌从代码里查 Poixe 余额、每个 API Key 的剩余额度、花费和请求数：/api/account、/api/tokens、lookup，给团队分 Key 和公司开发票的注意事项。"
tags: [poixe-ai, api-gateway, usage-monitoring, api-keys, billing]
draft: false
ogImage: "../../../assets/images/blog/poixe-system-token-usage-monitor-cover.png"
---

![Poixe 文档：系统令牌与业务令牌对比表（截图 2026-12-20）](../../../assets/images/blog/poixe-system-token-usage-monitor-cover.png)

*Poixe 文档「系统令牌」页（截图于 2026-12-20）：两种令牌、两个域名，不能互换。*

一个账号同时挂着副业项目、生产机器人和同事的 Claude Code，控制台只告诉你总余额——等发现时，钱已经被某一个 Key 烧完了。解决办法是**系统令牌**：这是另一种令牌，走 `sys.poixe.com` 而不是 `api.poixe.com`，可以用脚本读账户余额和每个 API Key 的剩余额度。

下面是 2026-12-20 实测可用的写法，包括一个文档里还写错的接口。

## 两种令牌，两个域名

Poixe 按用途把令牌拆成两类：业务令牌（`sk-...`，在 poixe.com/token 创建）用来调模型；系统令牌（poixe.com/setting/system）用来管账户，不能调模型。

| | 业务令牌（API 令牌） | 系统令牌 |
|---|---|---|
| 用途 | 调用模型 | 账户与系统操作 |
| 域名 | `api.poixe.com` | `sys.poixe.com` |
| 创建位置 | poixe.com/token | poixe.com/setting/system |
| 额度 | 可设授权额度、速率、模型限制 | 无额度概念，不能调模型 |
| 每账号上限 | — | 5 个 |

请求头统一用 `Authorization: Bearer $POIXE_SYSTEM_TOKEN`。业务令牌访问系统接口会被拒，系统令牌也调不了模型。

## System API 实际开放了什么

系统令牌文档页还写着「目前仅开放余额查询」，但 API 参考里 System APIs 已经有账户、令牌列表、令牌查询、渠道、供应商收益和流量主收益几组接口。不需要真令牌就能验证的只读接口：

- `GET https://sys.poixe.com/api/account` —— 返回 `id`、`email`、`level`、`balance`（USD，保留 3 位小数）、`timestamp`。不带令牌返回 **401**，说明路由存在。
- `GET https://sys.poixe.com/api/tokens?page=1&page_size=20&status=enabled` —— 分页令牌列表（`page_size` 最大 100），`status` 可筛 `enabled`、`disabled`、`expired`、`exhausted`、`compromised`。不带令牌同样 **401**。
- `POST https://sys.poixe.com/api/tokens/lookup` —— 请求体 `{"key": "sk-..."}`，返回令牌 `id`；不属于当前账号的 Key 返回 404。
- `GET https://sys.poixe.com/api/channels/pricing-options` —— 渠道可选价格档位（供应商侧用）。

**一个文档坑。** 系统令牌那页给的余额地址是 `/api/account/balance`，2026-12-20 实测返回 **404 page not found**；`/api/account` 不带令牌返回 **401**，是有响应的那个。请用 `/api/account`。

`/api/tokens` 每个条目里就有你真正想看的数字：

![Poixe 文档：令牌列表与详情，含 curl 示例与 JSON 响应（截图 2026-12-20）](../../../assets/images/blog/poixe-system-token-usage-monitor-2.png)

*令牌列表接口（截图于 2026-12-20）：每个 Key 的 `remain_cash`、`used_cash`、`used_quota`、`request_count`。*

| 字段 | 含义 |
|---|---|
| `name`、`key_mask` | 名称和脱敏后的 Key（`sk-...wxyz`） |
| `status`、`created_at`、`accessed_time` | 状态、创建时间、最后使用时间 |
| `unlimited_quota` | 是否不限额 |
| `usage.remain_cash` / `used_cash` | 剩余额度、已花金额（USD） |
| `usage.used_quota` / `request_count` | 计费用量与请求数 |

## 40 行做完余额和花费巡检

系统令牌放环境变量，不要进仓库：

```bash
export POIXE_SYSTEM_TOKEN="sys-..."
```

```python
import os, requests

BASE = "https://sys.poixe.com"
H = {"Authorization": f"Bearer {os.environ['POIXE_SYSTEM_TOKEN']}"}

acct = requests.get(f"{BASE}/api/account", headers=H, timeout=15).json()
print(f"balance: ${acct['balance']:.2f}")

rows, page = [], 1
while True:
    r = requests.get(f"{BASE}/api/tokens",
                     params={"page": page, "page_size": 100}, headers=H, timeout=15)
    r.raise_for_status()
    data = r.json()
    rows += data["items"]
    if len(rows) >= data["total"] or not data["items"]:
        break
    page += 1

for t in sorted(rows, key=lambda x: x["usage"]["used_cash"], reverse=True):
    u = t["usage"]
    print(f"{t['name']:<16} used ${u['used_cash']:>7.2f}  "
          f"left ${u['remain_cash']:>7.2f}  req {u['request_count']:>6}  {t['status']}")

low = [t["name"] for t in rows
       if not t["unlimited_quota"] and t["usage"]["remain_cash"] < 1.0]
if low:
    print("LOW:", ", ".join(low))  # 这里接微信 / Telegram / 邮件通知
```

丢进 cron 每 15 分钟跑一次，或者每天跑一次当花费日报。`page_size` 上限 100，Key 多的时候要翻页。`used_quota` 和美元现金是两套计量，看钱请用 `used_cash`。

## 一个账号分给一个团队

监控脚本的前提是 Key 本来就是分开的。在 poixe.com/token 建令牌时可以设置：

- **名称** —— `prod-backend`、`test-script`、`alice-claude-code`
- **过期时间** —— 临时测试设短一点
- **授权额度（USD）** —— 脚本盯的就是这个上限
- **速率限制** —— 每 N 秒最多 M 次，叠在账号级限速之上
- **模型限制** —— 测试 Key 不给高成本模型
- **生成数量** —— 一次建多个，多环境或多应用用

有人退出项目时用**禁用**而不是删除，历史花费还查得到；确定废了再删。

## 公司报销这一侧：发票、对公和合同

公司卡付的钱，财务流程是故意做成人工的，Poixe 计费文档写得很清楚：

- 开票门槛 **≥ 500 元**，且必须走**人工充值 / 人工下单**流程；网页自助下单不支持开票。
- 开票项目目前只有**「信息技术服务」**，不支持换开；下单前可以先找团队要发票样例。
- 对公汇款三步：说明充值金额和账号信息 → 团队确认订单给对公账户 → 汇款后回传凭证，核对后充值。
- 支持签**采购合同 / 框架协议**：提供公司主体信息、采购金额与周期、合规要求即可。

如果财务要求先票后款，至少预留一个工作日。

## 基线数字（2026-12-20）

- `GET https://api.poixe.com/v1/models` 今天返回 **186** 个模型 ID；免费页口径「57%+ 免费」。
- 付费模型官方价 **8 折**；**$5** 起充。
- OpenAI 兼容 base：`https://api.poixe.com/v1`；Anthropic Messages base：`https://api.poixe.com`（不带 `/v1`）。

## 参考来源

- Poixe 文档：[系统令牌](https://docs.poixe.com/cn/docs/dashboard/system-tokens)、[创建令牌](https://docs.poixe.com/cn/docs/dashboard/create-tokens)、[系统接口概览](https://docs.poixe.com/cn/api-reference/system-api/overview)、[账户](https://docs.poixe.com/cn/api-reference/system-api/account/overview)、[令牌列表与详情](https://docs.poixe.com/cn/api-reference/system-api/token/list)、[令牌查询](https://docs.poixe.com/cn/api-reference/system-api/token/lookup)、[发票与合同](https://docs.poixe.com/cn/docs/enterprise/invoicing)
- 2026-12-20 实测：`GET https://sys.poixe.com/api/account` → 401，`GET https://sys.poixe.com/api/tokens` → 401，`GET https://sys.poixe.com/api/account/balance` → 404，`GET https://api.poixe.com/v1/models` → 186 个 id
- Poixe AI：[价格页](https://poixe.com/pricing)、[文档](https://docs.poixe.com/)
