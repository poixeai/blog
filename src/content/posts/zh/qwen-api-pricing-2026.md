---
title: "通义千问 Qwen API 价格 2026：qwen3-coder、qwen-max、qwen-turbo 每百万 Token 多少钱"
pubDatetime: 2026-12-18T06:05:00Z
modDatetime: 2026-12-18T06:05:00Z
description: "阿里千问 Qwen 全系 API 价格换算成美元：qwen3-coder-480b、qwen-max、qwen3-235b、qwen-turbo、qwen-long 每百万 Token 输入输出单价，Poixe AI 官方价 8 折后的实价、可复制的调用示例、以及两条免费路线。"
tags: [qwen, api-pricing, api-gateway, open-weights]
draft: false
ogImage: "../../../assets/images/blog/qwen-api-pricing-2026-cover.png"
---

![Hugging Face 上的 Qwen3-Coder-480B-A35B-Instruct 模型卡横幅](../../../assets/images/blog/qwen-api-pricing-2026-cover.png)

*Qwen3-Coder-480B-A35B-Instruct 的 Hugging Face 页面，480B MoE 编程模型，Apache 2.0。图：Qwen / Hugging Face。*

千问（Qwen）是阿里的开源模型线，真正会被塞进编程 Agent 的是 `qwen3-coder-480b-a35b-instruct`：480B 参数、256K 原生上下文（YaRN 可扩到 1M）、Apache 2.0 权重。这篇只干一件事——把 Qwen 全系在 Poixe AI 上每百万 Token 的价格列清楚，说明数字从哪来、怎么调、以及哪里能白嫖。

先说单位。阿里云百炼按人民币计价，Poixe 价格页把官方价折成美元（大约是人民币价 ÷ 7.3），再在这个基础上打 **8.0 折**。下面表里「折前」就是 Poixe 列的官方价行，「8 折后」是你实际付的钱。

## Qwen 价格表（2026-12-18 快照）

美元 / 百万 Token，输入 / 输出。

| 模型 ID | 折前（官方价） | Poixe 8 折后 |
|---|---|---|
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | **$0.656 / $2.624** |
| `qwen3-235b-a22b` | $0.27 / $1.10 | $0.216 / $0.88 |
| `qwq-plus`（推理） | $0.22 / $0.55 | $0.176 / $0.44 |
| `qwen-max` | $0.33 / $1.32 | $0.264 / $1.056 |
| `qwen3-30b-a3b` | $0.10 / $0.41 | $0.08 / $0.328 |
| `qwen3-8b` | $0.08 / $0.27 | $0.064 / $0.216 |
| `qwen-long` | $0.068 / $0.27 | $0.0544 / $0.216 |
| `qwen-turbo` | $0.04 / $0.08 | $0.032 / $0.064 |

`qwen-max`、`qwen-plus`、`qwen-turbo`、`qwen-long` 是闭源 API 线，`qwen3-*` 和 `qwq-plus` 是开源权重。Qwen 这一页每行都是同一个 8.0 折角标，没有那种「这家 0.5 倍、那家 1.2 倍」的倍率套路。

## qwen3-coder 有个分档计费的坑

阿里对 Qwen3-Coder 是按上下文长度分档计价的（华北 2 北京，元 / 百万 Token，输入 / 输出）：

| 单次请求输入 | 官方价（人民币） |
|---|---|
| ≤ 32K | 6 / 24 |
| 32K–128K | 9 / 36 |
| 128K–200K | 15 / 60 |

Poixe 价格页对 `qwen3-coder-480b-a35b-instruct` 只列了一行 $0.82 / $3.28，对应的是 ≤32K 那一档。如果你习惯一次塞十万 Token 的长上下文进去，跑完记得对一下账单，别只信平铺的那一个数。另外：模型卡写的是 256K 原生、YaRN 扩到 1M，而百炼价格表只列到 200K，实际上游截断以服务端为准。

![Hugging Face Qwen3-Coder-480B-A35B-Instruct 模型卡](../../../assets/images/blog/qwen-api-pricing-2026-2.png)

*Qwen3-Coder 模型卡：480B 参数、BF16、`qwen3_moe`、Apache 2.0，上月下载 4.9 万。2026-12-18 截图。*

## 怎么调用

Poixe 的 Chat Completions 协议兼容 OpenAI，所以只有模型名是 Qwen 特有的：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3-coder-480b-a35b-instruct",
    "messages": [{"role": "user", "content": "写个 Python 脚本把嵌套 dict 拍平。"}]
  }'
```

同一笔余额还能走 Anthropic Messages 和 OpenAI Responses 两种协议，所以一把 key 就能覆盖 Claude Code、Codex CLI 和各路 OpenAI SDK，不用来回换账号。最低充值 $5，模型列表在 `https://api.poixe.com/v1/models`。

## 一次写代码会话大概多少钱

按 8 折价粗算：一个编程 Agent 单次任务读文件、读工具输出、读 diff，吃掉 2M 输入 Token，再写 200K 输出 Token：

- 输入：2 × $0.656 = $1.31
- 输出：0.2 × $2.624 = $0.52
- 合计：**约 $1.84**

这也是 Qwen3-Coder 老出现在「便宜编程模型」榜单里的原因：充 $5 大概能跑两次半这么大的任务。但要记住便宜模型的坑是一样的——真正烧钱的是上下文和输出量，不是标题上那个单价。

## 两条免费路线

两种「免费」要分开看：

- **百炼新人免费额度。** 百炼价格页给 `qwen3-coder-480b-a35b-instruct` 列了 100 万 Token 免费额度，开通起 90 天有效（北京地域）。一次性的、绑地域；国际/新加坡部署没有免费额度。
- **Poixe 免费模型。** 平台称 57% 以上的模型可以免费调用，按天限请求数，名单和额度在 `poixe.com/products/free`。适合充值前先把客户端跑通，不适合整天挂着 Agent。

## 充值前自己再核一遍

厂商调价和汇率都会动，这张表只是 **2026 年 12 月 18 日** 从 Poixe 价格数据里读出来的快照。真要定预算，先去 `poixe.com/pricing` 确认你要调的那个模型 ID 那一行；另外 `qwen3-coder-480b-a35b-instruct` 和 `qwen3-coder-plus` 不是一个东西（后者是阿里自营的托管档，≤32K 输入 4 元 / 输出 16 元，256K–1M 档到 20 元 / 200 元），Poixe 没上后者。

## 参考来源

- Poixe AI 价格数据（Qwen 分页，2026-12-18 快照）：https://poixe.com/pricing · https://backend.poixe.com/api/tool/price_v2
- Poixe AI 模型列表：https://api.poixe.com/v1/models
- Poixe AI 免费模型：https://poixe.com/products/free
- 阿里云百炼模型调用价格（qwen3-coder 分档、新人免费额度）：https://help.aliyun.com/zh/model-studio/model-pricing
- qwen3-coder-480b-a35b-instruct 模型页：https://help.aliyun.com/zh/model-studio/qwen3-coder-480b-a35b-instruct
- Qwen3-Coder-480B-A35B-Instruct Hugging Face 模型卡（规格、许可）：https://huggingface.co/Qwen/Qwen3-Coder-480B-A35B-Instruct
- Poixe AI 文档（协议与 Base URL）：https://docs.poixe.com
