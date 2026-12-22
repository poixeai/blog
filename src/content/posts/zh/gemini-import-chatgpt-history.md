---
title: "把 ChatGPT、Claude 聊天记录导入 Gemini 教程：5GB ZIP、每天 5 个文件，哪些东西导不进来（2026 年 12 月）"
pubDatetime: 2026-12-22T01:10:00Z
modDatetime: 2026-12-22T01:10:00Z
description: "Gemini 支持从 ChatGPT、Claude 导入记忆和完整聊天记录：导出 ZIP（单个 5GB、每天最多 5 个），在设置 → Import memory to Gemini 上传，处理最长一天。本文给出两家各自的导出点击路径、哪些人用不了（欧洲经济区、英国、瑞士、工作账号、未满 18 岁），以及导不进来的东西：图片、生成文件、项目文件，还有导入后数据会被存进活动记录并用于改进模型这件事。"
tags: [gemini, chatgpt, claude, 导入, 教程]
draft: false
ogImage: "../../../assets/images/blog/gemini-import-chatgpt-history-cover.png"
---

![Google 官方「Import memory to Gemini」功能配图](../../../assets/images/blog/gemini-import-chatgpt-history-cover.png)

*Google 官方「Import memory to Gemini」功能示意图。*

Google 的 Gemini 账号在 **2026 年 12 月 21 日**又推了一次「从别的 AI 应用迁移过来」的工具，转得挺多，因为它回答了一个很实际的问题：ChatGPT 或 Claude 的聊天记录能不能搬去 Gemini？能。记忆用一段提示词摘要搬，聊天记录用 **`.zip` 导出文件上传，单个最大 5GB、每天最多 5 个**。原始博客文章日期是 2026 年 11 月 19 日，现在最新的限制以官方帮助页为准。

## 到底能搬什么

| 数据 | 搬法 | 限制 |
|---|---|---|
| 记忆 / 偏好 | Gemini 给一段提示词 → 粘到 ChatGPT 或 Claude → 把回复粘回来 → **Add memory** | 一段文本，存成一个新对话 |
| 完整聊天记录 | 在对方应用导出 `.zip` → 在 Import chats 上传 | 单个 `.zip` 5GB，每天 5 个 |
| 图片、生成的文件 | 不导入 | 只搬对话文字 |
| 项目与附件 | 不导入 | 文件可以另外直接上传给 Gemini |

处理时间**最长一天**，取决于从哪个平台导出。如果导入中断，Google 会通知你，部分对话可能只进来一半——把那条导入记录删掉重来即可。同一个 `.zip` 重新上传，会补进新增对话并覆盖已导入的旧内容。

## 第一步：导入记忆（两分钟能完）

1. 打开 [gemini.google.com](https://gemini.google.com/) → 底部 **Settings** → **Import memory to Gemini**。
2. 复制 Gemini 给你的提示词。
3. 粘到另一个 AI 应用里发送。
4. 把它返回的总结复制回来，粘进 Gemini 输入框，点 **Add memory**。

记忆这一步最便宜，也最影响回答质量：搬的是你的语气偏好和长期指令，不是旧聊天流水账。

## 第二步：导出并上传聊天记录

**ChatGPT**：左下角用户名 → **Settings** → **Data controls** → 找到「Export data」点 **Export** → **Confirm Export**。文件准备好后会发邮件或短信，下载链接 **24 小时**过期。

**Claude**：左下角用户名 → **Settings** → **Privacy** → **Export data** → 选日期范围 → **Export**。会给你一个 JSON 文件的链接，打开后在 "conversations" 下找 `export_url`，下载那个 zip。Claude 的导出**不能在手机 App 里做**，得用网页版或 Claude Desktop。

![Gemini「Transfer your history to Gemini」页面截图](../../../assets/images/blog/gemini-import-chatgpt-history-2.png)

*Gemini「Transfer your history to Gemini」落地页（gemini.google/import-memory），2026 年 12 月 22 日截取。*

回到 Gemini：**Settings** → **Import memory to Gemini** → 在 **Import chats** 下点 **Add** → 选 `.zip`。导入的对话会出现在左侧 Chats 里，带一个小的已导入图标，可以像普通对话一样搜索，也能单条删除。

## 哪些人用不了

- 只能用个人 Google 账号——工作、学校、受监管账号都不行；如果你的 ChatGPT 或 Claude 是公司/学校账号，可能也不允许导出。
- 需满 18 岁，以及你在原来平台的个人订阅。
- **欧洲经济区、瑞士、英国不可用**；Gemini in Google Messages、Gemini in Chrome、Gemini on Android XR 里也没有。要用网页版 gemini.google.com 或 Gemini App。
- Claude 导出在手机 App 上不提供，用网页/桌面端。

## 大家容易跳过的部分：导进去的数据去哪了

Google 帮助页写得很直白：导入的以及之后继续的对话会**保存在你的活动记录（Activity）里**，这些数据会「用于改进我们的服务（包括训练生成式 AI 模型）」。如果你打算把好几年的聊天记录从别家搬过来，先看一眼 Gemini Apps Activity 的设置，或者把需要的内容提炼完就把那条导入删掉。删除一条导入记录，会删掉那个 `.zip` 进来的全部对话。

## 顺带说一句：真的要调 API 的话

这些跟 API 接入和计费没有关系：聊天记录导入是 gemini.google.com 里的消费端功能，不涉及 Gemini API Key。如果你要的是用 API 调 Gemini 模型，Poixe AI 上有 Gemini 全系（Gemini 原生入口 `https://api.poixe.com/v1beta/models/<id>:generateContent` 带 `x-goog-api-key`，或 OpenAI 兼容入口 `https://api.poixe.com/v1/chat/completions`），按官方价 ×0.8 计费，同一个 key 也能调 Claude 和 GPT。模型清单见 [Poixe 模型列表](https://api.poixe.com/v1/models)，价格见 [poixe.com/pricing](https://poixe.com/pricing)。

另外一个迁移途中常被忽略的点：这个工具只搬对话**文字**，旧对话里你上传的图片、模型生成的文件，在 Gemini 里引用会是空的。真要留的东西，在注销旧账号前自己先导出来。

## 参考来源

- [Google 帮助：Import from other AI platforms to Gemini Apps](https://support.google.com/gemini/answer/16868299?hl=en)
- [Gemini：Import your AI chat history & memories](https://gemini.google/import-memory/)（FAQ：`.zip` 上限 5GB、项目文件和生成图片不导入）
- [blog.google：Transfer your history from other AI apps into Gemini（2026-11-19）](https://blog.google/innovation-and-ai/products/gemini-app/switch-ai-assistants-transfer-history)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（2026-12-22 查询）、[Poixe 价格页](https://poixe.com/pricing)
