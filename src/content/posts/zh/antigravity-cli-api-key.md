---
title: "Antigravity CLI 怎么用自己的 API Key：agy 配置 modelProvider、GEMINI_API_KEY 与自定义 Base URL（2026）"
pubDatetime: 2026-12-18T21:05:00Z
modDatetime: 2026-12-18T21:05:00Z
description: "Antigravity CLI（agy）可以用 Google AI Studio 的 Gemini API Key 运行，不用 Google 账号登录：在 settings.json 里设 modelProvider 为 gemini，导出 GEMINI_API_KEY，还能用 GOOGLE_GEMINI_BASE_URL 指向 Gemini 兼容中转。附完整配置、常见报错、费用，以及桌面 App 的 API Key 行为差异。"
tags: [antigravity, gemini-cli, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/antigravity-cli-api-key-cover.png"
---

![Antigravity CLI 用 Gemini API Key 认证后，页头显示「Gemini API key」而不是账号邮箱](../../../assets/images/blog/antigravity-cli-api-key-cover.png)

*Antigravity 官方文档的截图：`agy` 用 Gemini API Key 运行时，页头原本显示账号邮箱的位置会变成 **Gemini API key**。*

搜「Antigravity CLI API Key」出来的教程，一大半还停留在 Gemini CLI 时代。2026 年 6 月 18 日 Gemini CLI 停止服务个人账号后，`agy` 接替了它的位置，认证方式也换了：默认沿用 Antigravity App、CLI、IDE 扩展共用的 Google 登录。不过从 2026 年底开始，Google 在文档里正式给了 CLI 一条 **API Key 模式**，还藏了一个把请求发到任意 Gemini 兼容网关的环境变量。下面这套配置按 Google Antigravity 官方文档核对（2026 年 12 月 19 日，CLI 版本 1.5.30，12 月 12 日发布）。

## API Key 模式是什么，不是什么

Google 的 Authenticate 文档写得很直接：「Run Antigravity CLI with your own Gemini API key instead of a signed-in Google account. Model requests go directly to the Gemini API, and the CLI never establishes an account session.」

适合三种情况：

- 无浏览器可完成 OAuth 的 headless 机器和 CI。
- SSH 远程环境，浏览器回调很别扭。
- 想让 Gemini API 在 Google AI Studio 按量计费，而不是消耗 Antigravity 套餐额度。

先说两个前提：这条路**只支持 Gemini 模型**（没有 Claude 等第三方模型），而且 CLI **只认环境变量**里的 Key，不读 `.env` 文件。

## 第一步：把 modelProvider 设为 gemini

新建或修改 `~/.gemini/antigravity-cli/settings.json`：

```json
{
  "modelProvider": "gemini"
}
```

这是最多人漏掉的一步。官方文档写明：**单独设置 `GEMINI_API_KEY` 没有任何效果**，CLI 会继续走账号登录。`gemini` 是唯一被接受的值，拼错会被忽略。

## 第二步：导出 GEMINI_API_KEY

```bash
export GEMINI_API_KEY="your-ai-studio-key"
```

Key 在 [Google AI Studio](https://aistudio.google.com/app/api-keys) 创建。要点：

- CLI 读的是 `GEMINI_API_KEY`，**不是** `GOOGLE_API_KEY`，也不会加载 `.env`。
- Windows PowerShell：`$env:GEMINI_API_KEY = "your-key"`，要持久化用 `setx GEMINI_API_KEY "your-key"`。

想新开终端还能用，把 export 写进 `~/.bashrc` 或 `~/.zshrc`。

## 第三步：启动 agy 看页头

```bash
agy
```

登录界面会直接跳过，页头不再是账号邮箱，而是 `Gemini API key`（见上图）。有个细节要知道：这个模式下 `/logout` 无效，因为没有可清除的账号会话。

以后想切回账号登录，把 `settings.json` 里的 `modelProvider` 删掉再启动即可。反过来要注意：**`modelProvider` 还是 `gemini`、却没设 Key 变量时，CLI 直接启动不了。**

## 指向自定义 Gemini 兼容端点

CLI 还读一个变量，文档的说法是「To send model requests to a different Gemini-compatible endpoint」：

```bash
export GOOGLE_GEMINI_BASE_URL="https://your-endpoint.example.com"
```

这是企业 LLM 代理 / 网关那条路，**只有 CLI 支持**。Antigravity 文档明确写了桌面 App 没有自定义端点，永远直连公开的 Gemini Developer API。

两个官方 CLI 文档没展开、但接网关时要知道的实现细节：只填主机名，**不要带 `/v1` 或 `/v1beta`**，`agy` 会自己拼 `/v1beta`；Key 通过 `X-Goog-Api-Key` 请求头发送。这跟 Gemini API 本身一致，也正因如此，Gemini 兼容中转才有机会接上。

## 接到 Poixe 这类中转上

2026 年 12 月 19 日的实测情况（测试机没有可用令牌，只验证了端点本身）：

- Poixe 的 Gemini Content 协议路径一致：`POST https://api.poixe.com/v1beta/models/gemini-4-hydrogen:generateContent`，请求头 `x-goog-api-key`。用故意写错的 Key 请求，返回 **HTTP 400「Incorrect API key provided.」**，且注明由 Poixe 系统层生成（不是上游厂商）——说明路径存在，认证走的是 Poixe 令牌。
- 流式同样是 `:streamGenerateContent?alt=sse`。
- 但是 `GET https://api.poixe.com/v1beta/models` 返回 **404 page not found**（12 月 19 日实测）。Google 官方 Gemini API 有模型列表接口，Poixe 这边没有。

所以值得试，但先有个心理准备：卡住的多半是模型列表，不是对话：

```bash
export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"
export GEMINI_API_KEY="sk-你的-Poixe-令牌"
```

如果 `agy` 在拉模型列表时报错，就换 Poixe 官方文档明确写的用法：

- **Gemini CLI**，变量一模一样 —— [Poixe 的 Gemini CLI 教程](https://docs.poixe.com/cn/use-cases/code/gemini-cli)就是 `GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"` 加 `GEMINI_API_KEY`，模型列表可以在本地约束。
- 或者 **Claude Code**、**Codex CLI** 接 Poixe 的 Anthropic / OpenAI 端点。Poixe 截至 12 月 19 日 `/v1/models` 共 185 个模型（约 106 个免费），官方价 8 折、$5 起充；Gemini 系在架的有 `gemini-4-hydrogen`、`gemini-4-neon`、`gemini-3.8-flash`、`gemini-2.5-flash` 等。

## 桌面 App 的 API Key 是另一套逻辑

Antigravity App `2.38.0+` 也有「Bring your own Gemini API key」：

1. 用**个人** Google 账号登录（Google Workspace、Gemini Enterprise 账号不支持）。
2. 打开 **Settings → Models → API Keys**（在 Model Quota 上方），粘贴 Google AI Studio 的 Key，回车保存。
3. 以后要删除：删掉 Key 再点 **Relaunch** 才生效。

![Antigravity App 设置 > Models > API Keys：已激活的脱敏 Gemini API Key 显示在额度卡片上方](../../../assets/images/blog/antigravity-cli-api-key-2.png)

*Antigravity App 的 API Keys 区域。Key 一旦激活就优先于套餐额度，没有开关，只能删除或替换后重启。*

容易踩的差异：App 里只有**本地对话和 commit message 生成**走你的 Key，云端对话、语音模式等仍走套餐；Key 激活期间，本地对话里的第三方模型（Claude、OpenAI）会直接消失，删掉 Key 重启才回来。而且**没有自动回退**——Key 额度用完或失效，请求就直接失败。

## CLI 常见报错对照

| 现象 | 原因 | 处理 |
|---|---|---|
| 启动即退出，提示 `GEMINI_API_KEY` 未设置 | `modelProvider` 是 `gemini` 但环境变量里没有 Key | 导出 `GEMINI_API_KEY`，或删掉 `modelProvider` |
| CLI 正常走账号登录，无视你的设置 | `modelProvider` 拼错或填了别的值 | 只有 `gemini` 生效，改对后重启 |
| 用 `GOOGLE_API_KEY` 或 `.env` 设的 Key 没反应 | CLI 只从环境变量读 `GEMINI_API_KEY` | 在 shell 或 profile 里导出 |
| 对话中途开始报通用模型错误 | Key 无效、被吊销，或没有该模型权限 | CLI 启动时只检查非空，问题在第一条消息才暴露 |

## 费用

API Key 模式不扣 Antigravity 套餐：Token 按 Google AI Studio 的 Gemini Developer API 价格计费，官方写明走 API Key 这条路 **$0 席位费**。要比较中转的话，Poixe 对同款 Gemini 模型按官方价 0.8 倍计费、$5 起充：`gemini-4-neon` 官方 $3.00 / $15.00、Poixe $2.40 / $12.00；`gemini-3.8-flash` 官方 $0.75 / $3.75、Poixe $0.60 / $3.00（2026 年 12 月 19 日查价）。

## 参考来源

- [Antigravity Docs — Authenticate（Antigravity CLI → Using a Gemini API key）](https://antigravity.google/docs/install?tab=cli#using-a-gemini-api-key)（2026-12-19 查阅）
- [Antigravity Docs — Gemini API（自定义 Gemini 兼容网关、`GOOGLE_GEMINI_BASE_URL`）](https://antigravity.google/docs/gemini-api)（2026-12-19 查阅）
- [Antigravity Docs — Choose a model（Bring your own Gemini API key、限制）](https://antigravity.google/docs/models#bring-your-own-gemini-api-key)（2026-12-19 查阅）
- [Antigravity Docs — Getting started（CLI 安装脚本）](https://antigravity.google/docs/getting-started?tab=cli)、[releases.json](https://antigravity.google/api/releases.json)（CLI 1.5.30，2026-12-12）
- [Antigravity pricing](https://antigravity.google/pricing)（API Key 标签页 $0 席位费）
- [Poixe 文档 — Google Gemini Content 协议](https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview)、[Poixe 文档 — Gemini CLI](https://docs.poixe.com/cn/use-cases/code/gemini-cli)、[Poixe 模型列表](https://api.poixe.com/v1/models)、[Poixe 价格页](https://poixe.com/pricing)（2026-12-19 查阅）
- 本站相关：[Gemini CLI 免费额度没了？](/blog/posts/zh/gemini-cli-free-tier-2026/)、[Gemini CLI 接入 Poixe AI 教程](/blog/posts/zh/gemini-cli-poixe-ai-setup/)
