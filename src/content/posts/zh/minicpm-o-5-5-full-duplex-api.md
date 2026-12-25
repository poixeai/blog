---
title: "面壁 MiniCPM-o 5.5 发布：35B-A3B 边看边听边说边调工具，WebSocket 协议、基准表，以及官方没公布的三个数字（2026）"
pubDatetime: 2026-12-25T04:05:00Z
modDatetime: 2026-12-25T04:05:00Z
description: "面壁智能和 OpenBMB 于 2026 年 12 月 23 日发布 MiniCPM-o 5.5：35B-A3B 的 MoE，能在全双工音视频对话的同时思考、调工具。API 当天上线，只有一个 WebSocket 端点；权重「后续开源」，价格没公布。附官方评测表（含它输掉的那一行）、开一个会话要发的 JSON，以及现在还缺的三样东西。"
tags: [minicpm, modelbest, omnimodal, realtime-api]
draft: false
ogImage: "../../../assets/images/blog/minicpm-o-5-5-api-cover.png"
---

![MiniCPM-o 5.5 官方横幅：首个原生全双工全模态智能体](../../../assets/images/blog/minicpm-o-5-5-api-cover.png)

*面壁智能与 OpenBMB 的 MiniCPM-o 5.5 发布横幅（2026 年 12 月）。图片来源：OpenBMB/MiniCPM-o 仓库。*

2026 年 12 月 23 日，面壁智能和 OpenBMB 在北京 TechDay 上发布 **MiniCPM-o 5.5**，官方叫它「全球首个原生全双工全模态智能体模型」。API 当天上线，权重没有。仓库里那个状态图现在写的还是「模型权重、代码和部署指南即将上线」。

API 先走、开源在后——这个顺序是你做方案时要考虑的第一件事。今天想试这个模型，你要写的是一个 WebSocket 客户端，而不是往 OpenAI 兼容的 base URL 里加一个模型 ID。

## 这个模型是什么

MiniCPM-o 5.5 是 35B-A3B 的混合专家模型：总参数量约 350 亿，每个 token 激活约 30 亿。上一代 MiniCPM-o 4.5 是 9B，已经能边看、边听、边说。5.5 在这条流上加了两个东西：**实时思考**，以及**在对话中间发生的工具调用**。

README 归功的机制叫 OmniAgent-Flow，是此前 Omni-Flow 设计的延伸。它保留了时分复用，所以变长的推理和工具调用可以插进音频帧之间，不打断对话。实际体感是：你继续说，模型继续看摄像头画面，一个函数调用可以在同一轮里以「语音回答 + 工具请求」的形式返回。

有两个端侧数字值得复述，因为它们解释了这玩意为什么能跑在手机上。Lookahead Expert Scheduling（LES）2.0 这次把专家调度从解码扩展到了 prefill，README 说内存从 42.4 GiB 降到 7.58 GiB，帧级决策延迟 P95 从 2.28 秒降到 0.88 秒。两个都是面壁自测。

## API：一个 WebSocket，两种会话

这里没有 `/v1/chat/completions`。整个模型只通过一个 WebSocket 端点暴露：

```
wss://api.modelbest.ai/v1/realtime?model=MiniCPM-o-5.5&mode=audio
```

`mode=audio` 是纯音频，`mode=omni`（不填时的默认值）额外带视频帧。会话类型在第一条消息里单独决定：默认是普通双工；带思考、工具调用和外部事件的 **FC 双工**，必须显式发 `fc_duplex: true` 才开。连上以后，mode 和会话类型都不能改。

```json
{
  "type": "session.init",
  "payload": {
    "fc_duplex": true,
    "system": {
      "segments": [
        { "kind": "text", "text": "You are a voice assistant." }
      ]
    },
    "generate_audio": true
  }
}
```

输入用 `input.append` 发送，一个 **Unit** 一条。Unit 的定义很严格：1 秒 16 kHz 单声道音频，16,000 个采样点的无头 float32 小端 PCM，base64 编码——不带 WAV 头，也没有 `sample_rate` 字段。客户端按每秒一条连续发送，用户不说话时发静音。omni 模式下每个 Unit 还必须带恰好一帧 JPEG（不带 data URL 前缀），整个会话固定分辨率；少一帧或多一帧，连接会以 `input_mode_error` 关闭。输出音频是 24 kHz float32 PCM。

鉴权有两种：非浏览器客户端在握手请求头里带 `Authorization: Bearer YOUR_API_KEY`；浏览器走 WebSocket 子协议 `['map.realtime', 'map-api-key.YOUR_API_KEY']`。升级为 WebSocket 之前的错误用普通 HTTP 状态码：401 鉴权失败、402 余额不足、429 限流、403 模型未对账号开放。

## 官方评测表，包括它输的那一行

下面这些数字来自仓库自己的对比表，2026-12-25 抓取。面壁之外还没有人复现过。

| 基准 | MiniCPM-o 5.5 | Doubao-Seed-Realtime-1.0 | Gemini 4 Live | Qwen3.8-Omni-Flash-Realtime |
|---|---:|---:|---:|---:|
| Omni-StreamingEval | **75.1** | 61.5 | 48.9 | 38.4 |
| OmniPro | **37.0** | 11.1 | 7.3 | 33.7 |
| OmniInteract | 52.9 | **65.2** | 46.9 | 29.8 |
| FDB v1.5（音频双工） | **88.3** | 61.3 | 49.3 | 39.3 |
| FDB v3 | **60.0** | 56.0 | 59.0 | 56.0 |
| OmniLiveAct | **37.0** | 3.7 | 6.3 | 2.3 |

GPT-Live-1 也在同一张表里，但只有两个分：FDB v1.5 是 80.1、FDB v3 是 45.0，其余全是 N/A。脚注写的是：FDB v1.5 取四个任务均值，FDB v3 和 OmniLiveAct 用 pass@1，Gemini 4 Live 按默认思考强度评。

看清楚一点：除了 **OmniInteract**，MiniCPM-o 5.5 其余都是第一；那一行是 Doubao-Seed-Realtime-1.0 的 65.2 对 52.9。最后一行它也大比分领先——但那一行是 **OmniLiveAct**，面壁在这次发布里一同推出的新基准，仓库里写它是「全双工全模态智能体的评测」。在自家刚定义的基准上拿第一，说明的是它选择测量的那个问题，不是独立结论。

![MiniCPM-o 5.5 官方全双工评测表](../../../assets/images/blog/minicpm-o-5-5-api-2.png)

*官方全双工评测表，2026 年 12 月。图片来源：OpenBMB/MiniCPM-o 仓库。*

## 这次发布缺的三个数字

1. **没有价格。** 平台「模型与价格」页最后更新于 2026 年 11 月 12 日，上面还只有上一代 `MiniCPM-o-4.5-Realtime` 的 3 credits 输入 / 9 credits 输出（每百万 token）。表里没有 MiniCPM-o 5.5。发布材料里也没有费率、按分钟计费的说明或免费额度——对一个按时长烧钱的产品来说，这个缺口很别扭。
2. **权重还没开源。** README 写的是「即将上线」，没给日期也没给协议。目前只有 API 一条路。如果你的需求是跑在自己的机器上——那 82% 的内存下降本来就是为了讲这个——那还得等。
3. **没有第三方评测。** OmniLiveAct 是他们自己的基准，数据是他们自己的 harness 跑的，还没有第三方榜单收录这个模型。

还有一条限制来自 12 月 25 日的查询：Poixe AI 的模型列表有 188 个 ID，里面没有任何 MiniCPM 系列，所以这不是那种换一下 base URL 就能从 OpenAI 兼容网关调到的模型。在有人上架之前，你得直接连面壁的 WebSocket。

## 它能用在哪儿

如果你在做实时语音或摄像头类产品，值得看的是它的组合方式。团队还放了 CPM-o Desktop，README 说可以把 Codex、Claude Code 这类 Agent harness 挂在后台处理复杂任务，同时你和模型保持实时语音对话。这个架构说得通：前端的小模型管耳朵、眼睛和嘴，后面的编程 Agent 干真正的活。如果那个 Agent 是走网关的 Claude Code，整条栈都能留在自己的 Key 上——只是到今天为止，这栈的前半段仍然没有公布价格，也没有可下载的权重。

## 参考来源

- OpenBMB/MiniCPM-o 仓库 README 与 News（公告日期 2026-12-23、权重「即将上线」、LES 2.0 数据、CPM-o Desktop）：https://github.com/OpenBMB/MiniCPM-o
- 面壁智能开放平台文档「MiniCPM-o 5.5 协议」（WebSocket 地址、mode、`fc_duplex`、Unit 定义、错误码；2026-12-24 更新）：https://platform.modelbest.ai/console/docs/api/o5_5
- 面壁智能开放平台文档「模型与价格」（2026-11-12 更新；MiniCPM-o-4.5-Realtime 为 3/9 credits，无 5.5）：https://platform.modelbest.ai/console/docs/models
- 官方评测表与雷达图，图片在 MiniCPM-o 仓库中：https://github.com/OpenBMB/MiniCPM-o/blob/main/assets/minicpmo5dot5/duplex_table.png
- IT 之家《面壁智能发布 MiniCPM-o 5.5 全模态智能体，后续开源》（2026-12-23，35B MoE / 约 30 亿激活，TechDay）：https://www.ithome.com/1/046/442.htm
- Poixe AI `/v1/models`（188 个 ID，无 MiniCPM），2026-12-25 核对：https://api.poixe.com/v1/models
- GitHub API，OpenBMB/MiniCPM-o 仓库数据（2026-12-25 为 27,375 stars）：https://api.github.com/repos/OpenBMB/MiniCPM-o
