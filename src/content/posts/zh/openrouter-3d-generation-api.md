---
title: "OpenRouter 上线 3D 生成 API（alpha）：一句话或一张图，$1.40 出一个 .glb 模型（2026 年 12 月）"
pubDatetime: 2026-12-26T09:20:00Z
modDatetime: 2026-12-26T09:20:00Z
description: "2026 年 12 月 24 日 OpenRouter 开放 alpha 版 3D 生成 API：POST /api/alpha/3d，首个模型是腾讯 HY 3D 3.6（tencent/hy-3d-3.6）。单次价格、提交-轮询-下载流程、真实等待时间，以及 alpha 标签带来的限制。"
tags: [openrouter, 3d, api-gateway, tencent]
draft: false
ogImage: "../../../assets/images/blog/openrouter-3d-generation-api-cover.png"
---

![OpenRouter 文档里的 3D Generation（Alpha）卡片](../../../assets/images/blog/openrouter-3d-generation-api-cover.png)

*OpenRouter 文档里 3D 端点的标题卡。图：OpenRouter*

以前 OpenRouter 的模型目录到文本、图片、音频、视频就为止了。2026 年 12 月 24 日，它多了一类产物：3D。**3D Generation API** 以 alpha 形式上线，地址是 `https://openrouter.ai/api/alpha/3d`，首发只有一个模型——腾讯的 **HY 3D 3.6**（`tencent/hy-3d-3.6`），按次计价：文生 3D **$1.40** 一次，图生 3D **$1.30** 一次。

卖点是省事：你平时调对话和生图的那个 Key、那个账单账户，现在能直接拿到带贴图的 `.glb` 网格模型。但要留意两点：alpha 接口的承诺都有星号，而且一次生成是按分钟算的，不是按秒。

![OpenRouter 文档：3D 模型表格与 HY 3D 3.6 的输入规格](../../../assets/images/blog/openrouter-3d-generation-api-2.png)

*目前只有一个模型：文档里的 3D 模型表与 HY 3D 3.6 的参数限制（2026-12-26 截图）。图：OpenRouter*

## 送进去什么，拿回来什么

| 项目 | 取值 |
|---|---|
| 端点 | `POST https://openrouter.ai/api/alpha/3d` |
| 文本输入 | `prompt`，最多 1,024 字符 |
| 图片输入 | PNG 或 JPEG，公网 HTTPS 链接或 base64，单张 ≤4 MB，边长 128–5,000 px |
| 额外视角 | 可用 `image_url` 之外最多三个（`back_view`、`left_view`、`right_view`） |
| 可调参数 | `enable_pbr: true` 生成 PBR 材质；`face_count` 3,000–1,500,000 |
| 输出 | `.glb`（默认；模型元数据里还有 `obj`） |
| 默认精度 | OpenRouter 描述 HY 3D 3.6 默认目标 200 万面、4K 贴图 |
| 价格 | 文生 3D $1.40、图生 3D $1.30 每次 |

腾讯自己的材料写的是 HY 3D 3.6 面数提到 200 万、贴图到 8K，除了 OpenRouter，也在腾讯云 TokenHub 和腾讯自家的设计工具里提供。在 OpenRouter 这边，本质是通过腾讯云按次租用。

## 一次任务怎么跑

3D 生成是异步的：提交、轮询、下载。官方建议每 5 到 10 秒轮询一次，并明确写着一次生成**通常要 4 到 8 分钟**。上游忙的时候，任务会在 `queued`（`queued_at_provider`）停好几分钟才开始跑。

最小可跑的命令：

```bash
JOB=$(curl -fsS -X POST https://openrouter.ai/api/alpha/3d \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"tencent/hy-3d-3.6","prompt":"A low-poly ceramic teacup on a wooden saucer","output_format":"glb"}')

POLL_URL=$(echo "$JOB" | jq -er '.polling_url')
curl -fsS "$POLL_URL" -H "Authorization: Bearer $OPENROUTER_API_KEY"
```

状态变成 `completed` 后，响应里会带 `unsigned_urls`、`expires_at` 和 `usage.cost`。带着 Key 请求这个地址会拿到 302，跳到一条短时效签名链接；下载签名链接时**不要**再带 `Authorization` 头。生成的文件保留 24 小时，过期后请求返回 `410`。

| 状态 | 含义 |
|---|---|
| `queued` | 已受理，在 OpenRouter 或上游排队 |
| `in_progress` | 正在生成，或在存储产物 |
| `completed` | 产物就绪，返回下载地址 |
| `failed` | 终止失败；文档说明未完成的任务不扣费 |
| `expired` | 保留期已过，无法下载 |

每个任务有 30 分钟上限，超时记为 `failed`，按文档说法不收费。

## alpha 这两个字意味着什么

- **只有一个模型。** 发布时说会有更多，但没点名；也没有公开的质量评测。
- **只跑 Global 数据区域。** 限制在其他区域的 Key 会收到 403。
- **企业功能暂缺。** alpha 期间不支持 BYOK、Zero Data Retention、HIPAA 和额度池。
- **接口可能改。** 路径、参数、模型、价格都可能不另行通知就调整。
- **没有跨供应商重试。** 任务发出去在哪儿跑就在哪儿跑，上游失败返回 502。

算账很简单：10 个模型 $14，100 个 $140，1,000 个 $1,400——这还没算多视角之类的附加费，附加费要通过模型发现接口单独查。

## 说点实话

如果一周只做一张落地页的主视觉道具，$1.40 加六分钟等待挺值；如果做的是要实时响应的流水线，那这就是批处理任务：队列按分钟设计，`.glb` 要缓存，别每次现生成。

另外，如果你的流程主要是文本和图片、偶尔来一次 3D，那就得再多带一个 Key。2026 年 12 月 26 日查 Poixe 的 `/v1/models` 共 188 个文本与图像模型，没有能出网格模型的——今天想要 3D 资产得走 OpenRouter（或直接找腾讯云），而对话、写代码、生图仍然可以留在同一个平台上。

## 参考来源

- [OpenRouter 文档：3D Generation (Alpha)](https://openrouter.ai/docs/guides/overview/multimodal/3d-generation) — 端点、输入、参数、轮询、错误与 alpha 限制（2026-12-26 抓取）
- [OpenRouter 模型页：Tencent HY 3D 3.6](https://openrouter.ai/tencent/hy-3d-3.6) — $1.40 每次生成，tencent/hy-3d-3.6
- [OpenRouter 在 X 的发布，2026-12-24](https://x.com/OpenRouter/status/2136135092003361019)
- [腾讯：Hy3D 3.6 发布](https://www.tencent.com/tencent-launches-hy3d-3-6-to-advance-professional-3d-asset-generation/) — 面数与贴图规格
- `https://api.poixe.com/v1/models` — 查询于 2026-12-26：188 个模型，无 3D 生成类
