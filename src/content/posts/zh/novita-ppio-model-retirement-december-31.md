---
title: "今天 18:00，Novita 和 PPIO 同时下线 25 个开源模型 ID：DeepSeek V4 Pro、Kimi K2 全系、GLM-4.6 都在名单里"
pubDatetime: 2026-12-31T00:20:00Z
modDatetime: 2026-12-31T00:20:00Z
description: "Novita 在 10:00 UTC、PPIO 在北京时间 18:00（同一时刻）退役模型：novita 16 个 ID、PPIO 20 个，去重后 25 个，包括 deepseek/deepseek-v4-pro、Kimi K2 全系和 8 个 GLM 条目。附完整迁移表、停服后的行为，以及这些 ID 在 Poixe AI 上今天还能不能查到。"
tags: [model-retirement, novita, ppio, api]
draft: false
ogImage: "../../../assets/images/blog/novita-ppio-model-retirement-december-31-cover.png"
---

![Novita changelog：2026 年 12 月 31 日开源模型下线公告](../../../assets/images/blog/novita-ppio-model-retirement-december-31-cover.png)

*Novita 的变更日志（2026 年 12 月 31 日）：10 个开源 LLM 和 embedding ID 在 10:00 UTC 退役，另一份公告里的 6 个 Kimi K2 ID 也在同一时刻下线。*

两家推理平台今天在同一分钟关掉了同一批开源模型。**Novita AI** 在 **2026 年 12 月 31 日 10:00 UTC** 退役 16 个模型 ID，**PPIO** 在 **18:00（北京时间）** 退役 20 个——这是同一个时刻。两份名单去重后共 **25 个 ID**，包括 `deepseek/deepseek-v4-pro`、Kimi K2 全系和 6 个 GLM 条目。

只要你的定时任务、Agent 或某个 `config.json` 里还写着这些 ID，今天就会开始报错。

| 平台 | 公告 | ID 数 | 截止时间 |
|---|---|---|---|
| Novita AI | 开源 LLM 公告（12-16）+ Kimi K2 公告（12-08） | 10 + 6 = 16 | 2026-12-31 10:00 UTC |
| PPIO | 关于部分 LLM 模型计划下线的通知（12-16） | 14 + 6 = 20 | 2026-12-31 18:00 北京时间 |

![PPIO 公告：LLM 模型将于 2026 年 12 月 31 日 18:00（北京时间）下线](../../../assets/images/blog/novita-ppio-model-retirement-december-31-2.png)

*PPIO 在 2026 年 12 月 16 日发布的公告：14 个模型 12 月 31 日 18:00 下线，Kimi K2 系列的 6 个 ID 在另一份名单里。*

## 迁移表

| 系列 | 下线的 ID | 官方替换 | 哪家在退 |
|---|---|---|---|
| DeepSeek | `deepseek/deepseek-v4-pro` | `deepseek/deepseek-v4-pro-0813` | Novita、PPIO |
| Kimi K2 | `moonshotai/kimi-k2-instruct`、`kimi-k2-0905`、`kimi-k2-thinking`、`kimi-k2.5`、`kimi-k2.6`、`kimi-k2.7-code` | `moonshotai/kimi-k3.1-pro` | Novita、PPIO |
| GLM | `zai-org/glm-4.6`、`glm-4.5-air` | `zai-org/glm-5.4` | Novita、PPIO |
| GLM（仅 PPIO） | `zai-org/glm-4.7-flash` → `glm-5.3-flash`；`glm-4.5v`、`glm-4.7`、`glm-4.6v` → `glm-5.4` | 见表 | PPIO |
| Qwen | `qwen/qwen3.7-max`、`qwen3.6-27b`、`qwen3.5-122b-a10b`、`qwen3.5-35b-a3b` | `qwen/qwen4-max` | PPIO |
| StepFun | `stepfun/step-5-preview`（两家）、`stepfun/step-3.7-flash`（Novita） | `stepfun/step-5` | Novita、PPIO |
| 腾讯 | `tencent/hy3` | `tencent/hy4` | Novita |
| 无替换 | `qwen/qwen-mt-plus`、`inclusionai/ling-3.0-flash-sante`、`ling-3.0-flash-fin`、`baai/bge-m3`、`zai-org/autoglm-phone-9b-multilingual` | — | Novita 和/或 PPIO |

## 到点之后会怎样

Novita 的公告写得很直接：过了退役时间，对这些模型的 API 请求会返回错误。PPIO 的说法一样——原 API 调用返回错误代码，业务可能中断，建议联系客户经理或提交工单。容易被忽略的是：**有替换模型不代表会自动切过去**，请求里的 ID 得你自己改，否则就是报错。

## 走 Poixe AI 的话，今天要不要动

Poixe 的目录不一样，Novita/PPIO 的时间线不会自动套过来。12 月 31 日查 `https://api.poixe.com/v1/models`，共 188 个 ID，受影响的名字里还能查到 `deepseek-v4-pro`、`kimi-k2.5`、`kimi-k2.6`，以及 `kimi-k2.7-code`、`kimi-k2.7-code-highspeed`；另外还有更新的 `kimi-k3`。

Poixe 上**完全没有**的是：任何 `glm-*`（没有 `glm-4.6`，也没有 `glm-5.4`）、`step-*`、`tencent/hy3`/`hy4`，以及 Qwen3.5/3.6/3.7-max 这一线。所以实际结论是：

- 在 Poixe 上，DeepSeek 和 Kimi K2 的 ID 今天没被下线，但还是建议排迁移——Kimi 侧的自然后继是 `kimi-k3`。
- 如果你是通过 Novita 或 PPIO 用 GLM-4.6、Step-5、Qwen3.x，那些替换模型 Poixe 上也没有，得另找平台。

## 为什么都挤在 12 月 31 日

两份公告都提前几周发了——Novita 的 Kimi 公告是 12 月 8 日、LLM 公告是 12 月 16 日，PPIO 的公告日期也是 2026 年 12 月 16 日。开源模型平台会同时挂很多代同名模型，年底是最省事的清理时点：老 ID 占着同样的接口、要维护路由，还容易让人在模型列表里选错。Novita 12 月 22 日 16:00 UTC 刚退过 `inclusionai/ling-3.0-flash-vl`，那次直接没给替换。

## 下次部署前，三分钟自查

```bash
grep -rnE "kimi-k2|glm-4\.|glm-4\.6|qwen3\.[567]|step-3\.7|step-5-preview|tencent/hy3|bge-m3" \
  ~/.config ~/projects --include="*.json" --include="*.yaml" --include="*.env" 2>/dev/null
```

命中的每一条：有替换的就改掉，没有替换的从模型选择器里删掉，别让人误选。最安静的是 `baai/bge-m3` 这个 embedding——它一般不和聊天模型放在同一个配置里，单独 grep 一下，不然最后坏的是 RAG 那条链路。

## 参考来源

- Novita AI changelog，Dec 31, 2026 Model Deprecation Notice（开源 LLM）：https://docs.novita.ai/changelog/16-12-26
- Novita AI changelog，Dec 31, 2026 Model Deprecation Notice（Kimi K2）：https://docs.novita.ai/changelog/08-12-26
- PPIO 官方公告，关于部分 LLM 模型计划下线的通知（2026-12-16）：https://ppio.com/docs/announcement/announcement
- Poixe AI 模型列表（188 个 ID，2026-12-31 查询）：https://api.poixe.com/v1/models
- Poixe AI 定价：https://poixe.com/pricing
