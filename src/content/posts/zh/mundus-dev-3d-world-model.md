---
title: "Speridlabs 开源 Mundus Dev：4 张手机照片在 24GB 显卡上生成能走进去的 3D 场景，快版不到 1 分钟（2026-12-30）"
pubDatetime: 2026-12-30T12:25:00Z
modDatetime: 2026-12-30T12:25:00Z
description: "Speridlabs 12 月 28 日放出 Mundus Dev：一个能在 RTX 4090 上本地跑的 3D 世界模型，输入文字、1–4 张手机照片或 360° 全景，输出高斯泼溅场景。fast 版约 1 分钟（首下 20GB），dev 版 11–15 分钟（64GB）。但许可不是开源：open weights，年营收 $500 万以下才能商用输出，且任何营收都不能拿去托管 API。"
tags: [ai-3d, open-weights, world-model, gaussian-splatting]
draft: false
ogImage: "../../../assets/images/blog/mundus-dev-3d-world-model-cover.png"
---

![Speridlabs 的 Mundus 项目页，2026-12-30 截图](../../../assets/images/blog/mundus-dev-3d-world-model-cover.png)

*Speridlabs 的 Mundus 项目页（2026 年 12 月 30 日截图）：同一句京都古街提示词，左边是 Mundus、右边是「Other model」的对比 demo，底部有 GitHub 和 Hugging Face 入口。*

2026 年 12 月 28 日，一个能在单张消费级显卡上跑的 3D 世界模型上了 Hugging Face。**Mundus Dev** 由 Speridlabs（Sperid Labs Corp.）发布，能从一句提示词、1–4 张手机照片、照片+提示词，或者一张 360° 等距柱状全景图，在本地生成一个可以走进去的 3D 场景——全程不调云端 API。模型卡自称「an open-source 3D world model」，但随仓库一起发布的是自定义协议；放进生产管线之前，先看后半段。

## 两个版本，两种时间预算

Mundus Dev 分 `fast` 和 `dev`，都要 24GB 显存，区别在于场景在你身后有没有被补全：

| | `fast` | `dev` |
|---|---|---|
| 生成范围 | 只生成起始视点看得到的部分 | 额外生成被遮挡的部分，可以走动 |
| 显存 | 24 GB | 24 GB，且显卡上不能有别的进程 |
| 首次运行下载 | 20 GB | 64 GB |
| RTX 4090（24GB） | 约 1 分钟 | 11–15 分钟 |
| RTX 5090（32GB） | 不到 1 分钟 | 6–14 分钟 |
| H100（80GB） | 25–45 秒 | 4–7 分钟 |

（时间是权重已加载后从提示词到成品的耗时，每个设置测了 2–5 个场景，来自模型卡。）环境要求：Linux x86-64、NVIDIA 驱动 580 或更新、`uv` 和 `gcc`；跑 `dev` 建议 64GB 内存，32GB 也能跑，大约慢 1.5 倍。

![官方模型卡：四张厨房手机照片重建为 3D 场景](../../../assets/images/blog/mundus-dev-3d-world-model-2.webp)

*官方模型卡示例：从不同位置拍的四张厨房手机照片，被重建为一个可探索的 3D 场景。*

## 怎么跑

整个流程是两个模型：`iris-360` 负责生成全景图（同样分 `fast`/`dev`，与 Mundus Dev 的变体配对），Mundus Dev 仓库里的权重再把全景图变成世界。首次运行两个都会下载；如果你自带全景图，就不会下 `iris-360`。

```bash
git clone https://github.com/speridlabs/mundus-dev.git
cd mundus-dev
uv sync
uv run python -m mundus.sample --variant fast --out lake/ \
  --prompt "a quiet alpine lake at dawn, a wooden pier" --seed 7
```

换成照片（最多 4 个 `--image`）或全景图：

```bash
uv run python -m mundus.sample --variant fast --out street/ --image street.jpg
uv run python -m mundus.sample --variant fast --out home/ --panorama living-room.jpg
```

输出是 `world.sog`（网页用的压缩格式，官方展示的场景 8–27MB）或 `world.ply`（50–190MB）。SuperSplat 及其 viewer 两种都能读；Unreal Engine 5.9 要用实验性的 Gaussian Splat 插件，Unity 有 UnityGaussianSplatting，Blender 5.3 免插件直接导入 PLY，three.js 用 Spark。场景没有碰撞体，要让角色站在里面得自己加地面和墙面的大方块。想先试再下 20GB，`fast` 版在 Hugging Face 上有在线 Space。

## 它做不到什么

模型卡在限制这一栏写得相当实在：

- `dev` 多数场景在**距起始点 0.5–1.5 米内**才站得住，再远会出现缺口和拉伸面。
- 被遮挡的区域是**生成出来的，不是测出来的**——别拿场景去量真实空间。
- 场景是静态的：水、烟和人都不动。

模型卡上也没有论文、没有 benchmark 表、没有参数量，Hugging Face 页面显示推理未部署（"This model isn't deployed"）。截至发稿，仓库在 Hugging Face 有 69 个赞，GitHub 106 star / 11 fork，关联 1 个 Space。

## 许可不是开源，是 open weights

**Mundus Dev Open Weights License Agreement** 对商用的人来说是关键：

| 用途 | 不额外签许可可以吗 |
|---|---|
| 安装、运行、修改、研究、非商业分享 | 可以 |
| 商用**输出**（图片、网格、高斯泼溅、场景） | 只有你及关联方上一财年合计营收**低于 500 万美元**、且模型跑在你自己控制的系统上才行 |
| 本财年内营收达到 500 万美元 | 不行，先拿许可 |
| 作为服务/API 托管、嵌入给别人的产品、商业分发模型本身 | **任何营收规模都不行** |
| 拿去训练或蒸馏一个替代模型 | 不行 |

Sperid 不主张你生成内容的版权（图片、网格、splat、场景都算 Outputs），但要求商用展示前做内容过滤与 AI 披露；许可也禁止军事、监控和生物识别用途。商业授权邮箱是 `contact@speridlabs.com`。

还有一个更强的 **Mundus Pro**，按 Sperid 的说法「架构完全不同」，只在 Speridlabs 平台提供，可免费试用。所以这次开源的并不是旗舰，是小号的兄弟。

## 值不值得下

如果你是有 24GB 显卡的爱好者或研究者，这是把自家照片变成可走动的高斯泼溅场景最省钱的路子：不用把照片交给云端 API，`fast` 一分钟一个场景，`dev` 一刻钟左右。对工作室来说，500 万美元营收线和「不能托管 API」那一条，比画质更早决定要不要用——内部评测的豁免也只给年营收 500 万美元以下的公司。

如果你的期望是「走聚合网关调用」：Poixe AI 的 `/v1/models` 在 2026 年 12 月 30 日返回 188 个模型 ID，里面没有任何 3D 或语音接口（8.0 折、$5 起充覆盖的是文本/图像类）。这类生成目前还是得跑在自己的显卡或厂商平台上。

## 参考来源

- Hugging Face，[speridlabs/mundus-dev 模型卡](https://huggingface.co/speridlabs/mundus-dev) 与 [LICENSE.md](https://huggingface.co/speridlabs/mundus-dev/blob/main/LICENSE.md)（2026-12-30 查，仓库创建于 2026-12-28）
- GitHub，[speridlabs/mundus-dev](https://github.com/speridlabs/mundus-dev)（2026-12-30：106 star、11 fork）
- Speridlabs，[Mundus 项目页](https://speridlabs.com/research/mundus)（2026-12-30 查）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [pricing](https://poixe.com/pricing)（2026-12-30 拉取，188 个 ID、8.0 折、$5 起充）
