---
title: "Ideogram API 价格 2026：4.6 Layerize 每张 $0.04 + 每层 $0.03，30 层封顶 $0.94"
pubDatetime: 2026-12-23T04:15:00Z
modDatetime: 2026-12-23T04:15:00Z
description: "Ideogram 新上的 Layerize 接口按「一张图 + 每个前景图层」计费。1 层、3 层、8 层、30 层各要多少钱，层数由谁决定，老版 Layerize 接口什么价，什么时候其实该用普通图像模型——一次算清。"
tags: [ai-image, api-pricing, ideogram]
draft: false
ogImage: "../../../assets/images/blog/ideogram-layerize-api-pricing-cover.png"
---

![Ideogram 4.6 Layerize API 基准测试区：2K 图约 37 秒、8 个前景图层 $0.28、100% 请求返回图层](../../../assets/images/blog/ideogram-layerize-api-pricing-cover.png)

*Ideogram 官网 4.6 Layerize 模型页（2026-12-23 截图）。对比 Nano Banana 3、Seedream 5.5 的数字是 Ideogram 自己做的 75 张图测试。*

Ideogram 在 2026 年 12 月 22 日发布了 **4.6 Layerize**。它和文生图模型是两种东西：你上传一张已经压平的设计图（海报、商品广告、封面），它返回一张背景图，加上每个物体各自的透明图层，带位置和叠放顺序。打开 `editable_text`，标题字还会变成可编辑的 SVG 文字图层，保留字体、字号、颜色。

因为产出不是「一张图」而是「N 张图」，价格也就不是一个数。下面按 Ideogram 官方文档和价格页（2026-12-23 核对）把账算清楚。

## Layerize API 到底怎么收费

公开费率是：**每张图 $0.04（含背景层）+ 每个前景图层 $0.03**。计费在第 30 个前景层之后封顶，所以单次请求上限 $0.94。官方模型页写明 1K 和 2K 同价。

| 前景图层数 | 单张总价 | 算法/来源 |
| --- | --- | --- |
| 0（只有背景） | $0.04 | 基础价 |
| 1 | $0.07 | $0.04 + $0.03 |
| 3 | $0.13 | fal 文档示例 |
| 8 | $0.28 | Ideogram 主推示例；1000 张广告 = $280 |
| 30 | $0.94 | 计费上限 |
| 31 层以上 | $0.94 | 30 层后停止计费 |

接口是 `POST https://api.ideogram.ai/v2/design/layerize/ideogram-4-6`，multipart 表单，鉴权用 `Api-Key` 请求头。传 `image`（JPEG/PNG/WebP，最大 50 MB）和可选的 `prompt`；不写 prompt 就让模型自己挑图层。`editable_text=true` 打开文字可编辑。

## 图层数是谁说了算

是模型说了算，这也是做预算时最容易漏掉的一点。合作伙伴 Runware 的文档写得很直白：Layerize 自己决定返回多少层，**最多 130 层**，但**每个请求最多只计费 30 层**，而且同一张图跑两次，层数可能不一样。

也就是说，「一张广告 $0.28」这个预算只有在你能控制层数时才成立。Runware 的建议是在 prompt 里点名要拆哪些部分，其余留在背景里。文字方面，每行字返回一个独立 SVG 图层，但连续多行的一块文字按一个图层计费。

还有一个细节：图层坐标和边框是相对**返回的那张背景图**量的，背景图尺寸可能和你上传的不一样。要把图层贴回原图，得按两张图的宽度比例缩放。

## 同页还在卖的老接口价格

Ideogram 的 API 价格页（标注「价格截至 2026-12-22」）里还挂着几个旧版拆分接口，单价更便宜，因为做的活不同：

| 接口 | 功能 | 价格 |
| --- | --- | --- |
| `/v2/design/layerize/ideogram-4-6`（新） | 物体 + 背景 + 可选可编辑文字 | $0.04 + $0.03/层，$0.94 封顶 |
| Layerize text，`/v2/design/layerize/ideogram-3` | 只拆文字图层 | $0.09/张 |
| 旧版 v1 Layerize | 老的分层接口 | $0.09/张 |
| Generate + Layerize 3.0 Turbo / Default / Quality | 先生成再拆层 | $0.12 / $0.15 / $0.18 |
| 普通 Ideogram 4.6 生图 | 文生图 | 每张起价 $0.008 |

## API Key、限流，以及「免费额度」的真相

- **Key**：在 Ideogram 开发者后台创建，放在 `Api-Key` 请求头里，不是 `Authorization: Bearer`。
- **免费**：价格页写的是按量付费 **$10 起，1 美分 1 个 credit**，credit 有效期 365 天；并明确写「订阅计划不提供免费试用」。官方没有给 Layerize 公布任何免费 API 额度。
- **限流**：默认并发 10 个在途请求，量大有单独的企业报价。
- **异步**：传 `async=true` 或 `webhook_url`，然后用 `GET /v2/generations/{generation_id}` 轮询到 `completed`。
- **不扣钱的报价**：`dry_run=true` 会校验并算出价格，但不生成、不存储、不计费，4.6 的接口文档说这时返回的是一个 `PriceQuote` 对象。

最后这条比听上去重要：4.6 直连接口的参考页只写了 dry-run 报价，并没有在接口页上印一个固定单价；$0.04 + $0.03 这组数字来自模型页和合作伙伴页面（fal、Runware）。跑大批量之前先发一个 `dry_run`，把报价存下来。

## 几个不中听的地方

- **背景是猜出来的，不是找回来的。** 模型得补上每个物体遮住的部分。官方 FAQ 提醒上线前检查阴影和细节，尤其是一个物体遮住另一个物体大半的情况。
- **重建不了的文字会留在图里。** 可编辑文字是尽力而为，Ideogram 还原不了的字仍以像素形式保留。
- **不保证整张设计的 SVG。** 单个文字图层有 `svg_url`（链接会过期），整张设计的 `svg_url` 不保证有。
- **基准表是厂商口径。** 75 张 2K 图的测试里，Layerize 75 次全部返回图层（Nano Banana 3 是 72 次，Seedream 5.5 是 70 次），速度是不同时间点测的；官方脚注自己也说这些数字「不能当面对面的速度比」。

![Ideogram 4.6 Layerize API 参考页：POST /v2/design/layerize/ideogram-4-6 与请求示例](../../../assets/images/blog/ideogram-layerize-api-pricing-2.png)

*`POST /v2/design/layerize/ideogram-4-6` 的开发者文档（2026-12-23 截图）：multipart 上传、可选 prompt、`editable_text`，以及返回的图层文档结构。*

## 如果只是要生图，而不是拆层

Layerize 不负责生成广告，它负责把做好的广告拆开。Poixe AI（[poixe.com](https://poixe.com)）截至 2026-12-23 的 `/v1/models` 快照（188 个 ID）里没有 Ideogram 模型，但同一个 Key 可以调 Gemini 系列图像模型，兼容 OpenAI 或 Anthropic 协议，官方美元价 8 折：

| Poixe 模型 ID | 图像输出官方价（每百万 Token） | 8 折后 |
| --- | --- | --- |
| `gemini-2.5-flash-image` / `nano-banana` | $30 | $24 |
| `gemini-3.1-flash-image` / `nano-banana-2` | $60 | $48 |
| `gemini-3-pro-image` / `nano-banana-pro` | $120 | $96 |

注意这几个是按 Token 计费的图像模型，不是「一张图多少钱」的产品：请求按图像输出 Token 结算，单张成本取决于分辨率和返回的 Token 数。OpenAI 兼容的 base URL 是 `https://api.poixe.com/v1`，$5 起充，约 106 个模型有每日免费额度。具体数字以 `https://backend.poixe.com/api/tool/price_v2` 和 [poixe.com/pricing](https://poixe.com/pricing) 为准。

实际做法可以分开：先用你已经在付钱的模型生成或改好那张平图，只对真正需要分层的图调 Layerize，并在 prompt 里点名要拆哪几层。一层三分钱，写清楚比让模型自由发挥便宜。

## 参考来源

- Ideogram 4.6 Layerize 模型页：https://ideogram.ai/models/ideogram-4.6-layerize （2026-12-23 抓取）
- Ideogram API 参考文档：https://developer.ideogram.ai/api-reference/images/layerize/ideogram-4-6
- Ideogram API 价格页：https://ideogram.ai/pricing/api/ （页面标注价格截至 2026-12-22）
- Runware 文档：https://runware.ai/docs/models/ideogram-4-6-layerize
- fal.ai：https://fal.ai/models/ideogram/v4.6/layerize/api
- Poixe AI 模型列表与价格快照：https://api.poixe.com/v1/models 、https://backend.poixe.com/api/tool/price_v2 （2026-12-23）
