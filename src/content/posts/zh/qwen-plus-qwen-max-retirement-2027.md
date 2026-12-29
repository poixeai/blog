---
title: "qwen-plus、qwen-max 今天起停止新购，2027 年 3 月 1 日下线：官方替代模型对照表"
pubDatetime: 2026-12-29T19:12:00Z
modDatetime: 2026-12-29T19:12:00Z
description: "阿里云百炼 11 月 30 日公告（118917）：qwen-max、qwen-plus、qwen-flash、qwen-long 及全部日期快照，2026 年 12 月 30 日起停止新购，2027 年 3 月 1 日 10:00 下线。官方给的替代模型是 qwen4-max、qwen3.7-plus、qwen3.8-flash；已下线批次、Poixe 现价、以及迁移时三个容易踩的坑。"
tags: [qwen, model-deprecation, migration, llm-api]
draft: false
ogImage: "../../../assets/images/blog/qwen-plus-qwen-max-retirement-2027-cover.png"
---

![阿里云公告 118917：百炼部分历史老旧模型 2027 年 3 月 1 日下线，附推荐替换模型表](../../../assets/images/blog/qwen-plus-qwen-max-retirement-2027-cover.png)

*阿里云官网公告 118917，2026-11-30 18:02 发布、12-30 读取：影响时间 2027-03-01 10:00，下面是下线清单和推荐替换模型。*

如果你的代码里写的是 `model: "qwen-plus"` 或者 `model: "qwen-max"`，今天（12 月 30 日）就是停止新购的那一天。阿里云百炼 11 月 30 日的公告（编号 118917）把 **169 个模型 ID 定在 2027 年 3 月 1 日 10:00（UTC+8）全地域下线**；按平台《模型下线机制说明》的规则，**停止新购（EoM）是公告后 30 天，也就是 2026 年 12 月 30 日**。已经在按量付费的老客户还能用到下线日，新客户今天起不能再开通这几个模型的计费。

这份名单里包含教程里最常见的四个名字：**`qwen-max`、`qwen-plus`、`qwen-flash`、`qwen-long`**，以及它们的全部日期快照（`qwen-plus-latest`、`qwen-plus-2025-12-01` 等），还有 `qwen3.5-flash`、`qwen3.5-27b`、`qwen3.5-35b-a3b`、`qwen3.5-122b-a10b`、`qwen3-coder-flash`、`qwen3-vl-plus`、`qwen3-tts-flash`、`text-embedding-v1` / `v2`，另外拖着一长串 `wanx` 图像/视频模型、`sambert` 音色、`glm-5`、`kimi-k2.5`、`MiniMax-M2.5`、`llama-4`。

## 时间线

| 节点 | 时间（UTC+8） | 含义 |
|---|---|---|
| 启动下线（公告） | 2026-11-30 | 停止新用户接入，QPM/TPM 可能逐步下调 |
| 停止新购（EoM） | **2026-12-30** | 这些 ID 不能再买、不能再开通计费 |
| 停止服务（EoS） | **2027-03-01 10:00** | 调用失败，控制台和文档同步下线 |

两个常被忽略的点：

- **快照同一天下线。** 把模型钉在 `qwen-plus-2025-07-14` 并不能多活一天，它在同一批里。
- **Coding Plan / Token Plan 也算。** 公告明确写了订阅套餐里支持的对应型号同步下线，所以 IDE 订阅背后如果走的 qwen-plus，一样要迁。预付费资源包可以提交工单退未使用部分。

还有一批更早的：`qwen3.5-plus`、`qwen3.5-plus-2026-02-15`、`qwen3.5-plus-2026-04-20`、`qwen3.5-397b-a17b` 在 2026-11-18 已停止新购，**2027 年 1 月 19 日 10:00 下线**。今年上半年从 qwen-plus 迁到 qwen3.5-plus 的人，等于要迁两次。

## 官方替代模型对照表

公告对大部分行都给了推荐替换模型（全地域 169 行，另有 2 行只影响美东弗吉尼亚的美国部署模式）。和文本、代码、向量相关的主要是这些：

| 下线模型 | 官方推荐替换 |
|---|---|
| `qwen-max`、`qwen-long` | `qwen4-max` |
| `qwen-plus`、`qwen-plus-latest` 及全部 `qwen-plus-*` 快照 | `qwen3.7-plus` |
| `qwen-flash`、`qwen-flash-2025-07-28` | `qwen3.8-flash` |
| `qwen3.5-flash`、`qwen3.5-122b-a10b` | `qwen3.8-flash` |
| `qwen3-coder-flash` | `qwen3.8-flash` |
| `qwen3-vl-plus` | `qwen3.8-flash` |
| `qwen3.5-35b-a3b` | `qwen4-35b-a3b` |
| `qwen3.5-27b` | `qwen3.8-27b` |
| `text-embedding-v1`、`text-embedding-v2` | `qwen3.7-text-embedding` |
| `qwen3-tts-flash`、`qwen-tts-flash` | `qwen-audio-3.1-tts-flash` |
| `glm-5` | `glm-5.4` |
| `kimi-k2.5`、`MiniMax-M2.5` | `kimi-k3.1-pro` |

向量那个最麻烦：`text-embedding-v1` 换到 `qwen3.7-text-embedding` 是两个向量空间，老库不能只改配置，得新建集合并把整库重算一遍。

![替换模型表第 30–51 行：qwen-max → qwen4-max，qwen-plus 及快照 → qwen3.7-plus，qwen-flash → qwen3.8-flash](../../../assets/images/blog/qwen-plus-qwen-max-retirement-2027-2.png)

*公告 118917 的替换表第 30–51 行，12-30 截图：`qwen-max` → `qwen4-max`，`qwen-plus` 及所有快照 → `qwen3.7-plus`，`qwen-flash` → `qwen3.8-flash`。*

## 这些模型现在在 Poixe 什么价

在中转上，问题不只是「换哪个 ID」，还有「换过去多少钱」。下面是从 Poixe 价格接口（`backend.poixe.com/api/tool/price_v2`，12-30 读取）里挑出的、在本次下线清单上的 Qwen 模型。价格是折前官方价，Poixe 统一按 8.0 折计费：

| 模型 ID | 折前 输入 / 输出（美元/百万 token） | Poixe 8 折后 | 2027-03-01 状态 |
|---|---|---|---|
| `qwen-max` | 0.33 / 1.32 | 0.264 / 1.056 | 下线 |
| `qwen-plus` | 0.11 / 0.27 | 0.088 / 0.216 | 下线 |
| `qwen-long` | 0.068 / 0.27 | 0.0544 / 0.216 | 下线 |
| `qwen-turbo` | 0.04 / 0.08 | 0.032 / 0.064 | 2026-10-10 就已下线 |

price_v2 里 `qwen-max`、`qwen-plus` 的价格挂在 `qwen/aliyun` 通道，和阿里云官方价一字不差。注意 `qwen-turbo` 根本不在 3 月这批里——阿里云 2026-10-10 就把它下了，`qwen-turbo-latest` 是 2026-05-13 下的——但 Poixe 12 月 30 日仍然列着、也有价。官方给的替代模型 `qwen3.7-plus`、`qwen3.8-flash`、`qwen4-max`、`qwen4-35b-a3b` 都不在 Poixe 当天 `GET /v1/models` 的 188 个 ID 里，中转上暂时拿不到。目录里没在下线名单、可以现在顶上的：

| 目录内替代 | Poixe 8 折后 输入 / 输出 |
|---|---|
| `qwen3-235b-a22b-instruct-2507` | 0.216 / 0.88 |
| `qwen3-32b` | 0.216 / 0.88 |
| `qwen3-coder-480b-a35b-instruct` | 0.656 / 2.624 |
| `deepseek-v4-flash` | 0.2388 / 0.9552 |

OpenAI 兼容入口是 `https://api.poixe.com/v1`，Anthropic Messages 是 `https://api.poixe.com`（不带 `/v1`），$5 起充。

## 换之前三个坑

1. **中转的目录和厂商的下线日历不同步。** Poixe 12-30 的 `/v1/models` 里仍然有 `qwen-turbo`、`qwen-turbo-latest`、`qwen-max-latest`、`qwen-max-2025-01-25`。在阿里云官方表里，`qwen-turbo` 是 **2026-10-10** 下线的，另外三个是 **2026-05-13**。所以「厂商下线」和「中转不再路由」是两件事：别以为 3 月 1 日一过 ID 就从中转消失，也别以为它一定还能用，用之前先实测。
2. **钉快照不算保险。** 所有 `qwen-plus-*` 快照同在 2027-03-01 这一条线上。真正的对冲是配置里再放一个别的家族的模型。
3. **限流是从公告日就开始收的，不是下线日。** 官方说明写得很清楚：启动下线后默认 QPM/TPM 会逐步下调，之前申请过扩容的会先回落到默认值再缩。现在变慢是信号，不是 bug。

## 迁移清单

- 全局搜一遍 `qwen-max`、`qwen-plus`、`qwen-flash`、`qwen-long`、`qwen3.5-`、`qwen3-coder-flash`、`qwen3-vl-plus`、`text-embedding-v1/2`、`glm-5`、`kimi-k2.5`、`MiniMax-M2.5`，范围包括配置文件、`.env`、SDK 客户端和 IDE 设置。
- 先用测试 key 换模型 ID，再拿自己的提示词跑一轮；官方替代是新一代模型，不是改名。
- 客户端里留一个备用模型；用中转的话把两个 ID 放在自己的路由后面，不用改代码。
- 向量库迁移按「整库重算」排期，不要只改一行配置。
- 3 月 1 日前一周再拉一次 `GET /v1/models` 对一遍，目录每周都在动。

## 参考来源

- [阿里云公告 118917：部分历史老旧模型下线通知](https://www.aliyun.com/notice/118917)（2026-11-30 18:02 发布，影响时间 2027-03-01 10:00，含推荐替换模型表）
- [阿里云百炼：模型下线机制说明](https://help.aliyun.com/zh/model-studio/model-depreciation)（停止新购 = 公告后 30 天，停止服务 = 3 个月；2027-01-19 批次；2026-05-13 与 2026-10-10 已下线批次）
- [Poixe AI 价格页](https://poixe.com/pricing) 与 `backend.poixe.com/api/tool/price_v2` 12-30 快照
- [`api.poixe.com/v1/models`](https://docs.poixe.com/) 12-30 快照（188 个 ID）
