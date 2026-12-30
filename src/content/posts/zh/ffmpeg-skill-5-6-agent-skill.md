---
title: "ffmpeg-skill 5.6 免费视频剪辑 Skill：Claude Code / Codex 一条命令装上，41 个 FFmpeg 工具、不用 API Key（2026-12）"
pubDatetime: 2026-12-30T16:20:00Z
modDatetime: 2026-12-30T16:20:00Z
description: "kajisho5/ffmpeg-skill 5.6.0 于 2026 年 12 月 29 日发布：把 19 个视频制作技能合并进一个本地 Rust + FFmpeg 程序，支持 Claude Code、Codex、Cursor、Gemini CLI、OpenCode 等 agent。41 个工具、MIT 协议、不上传云端、不要 API Key；用 npx ffmpeg-skill setup 安装，也能当 MCP 服务器跑。附安装命令、系统要求、限制，以及唯一不免费的那笔账。"
tags: [ffmpeg, claude-code, codex, agent-skill, mcp, video-editing]
draft: false
ogImage: "../../../assets/images/blog/ffmpeg-skill-5-6-agent-skill-cover.png"
---

![GitHub 上 kajisho5/ffmpeg-skill 仓库页面，显示 19.3k star 和 About 简介](../../../assets/images/blog/ffmpeg-skill-5-6-agent-skill-cover.png)

*GitHub 上的 `kajisho5/ffmpeg-skill` 仓库，截于 2026-12-31：19.3k star、1.5k fork、MIT 协议，最新提交已在 5.6.6 分支。*

如果你的编程 agent 会用 FFmpeg 剪视频、但老在滤镜语法上瞎猜，**ffmpeg-skill** 就是省事的那条路：它是一个 Agent Skill，教 Claude Code、Codex、Cursor、Gemini CLI、GitHub Copilot、OpenCode、Muse Code 走同一套流程（探测 → 尽量无损地剪 → 检查 → 验证），并把工具一起打包。**5.6.0 版在 2026 年 12 月 29 日发布**；截至 12 月 31 日仓库有 **19,289 star**、**1,509 fork**，npm 上最新版本已经是 **5.6.6**。

## ffmpeg-skill 到底是什么

它是三个东西合在一个 MIT 协议的包里（`kajisho5/ffmpeg-skill`，2026 年 9 月 3 日建仓）：

- **一个 skill 文件**（`SKILL.md`），放到各类 agent 默认找 skill 的目录里；
- **一个本地程序**，用 Rust 包了一层 FFmpeg——5.0 版把 41 个 Python 脚本换成了一个可执行文件；
- **一个 MCP 服务器**（`npx ffmpeg-skill mcp`），给没有 shell 的应用用，对外 4 个工具（`edit`、`make_short`、`look`、`tool`），工具清单不到 1,000 token。

整个过程不上传文件、不需要 API Key：它在你本机调 FFmpeg，剪完自己检查输出文件，只要求 **FFmpeg 6.1 或更新**——不需要 Python、不需要显卡，setup 之后也不需要联网。

## 5.6 更新了什么

5.6.0 把 **19 个独立的视频制作技能合并进同一个程序**（仓库不到四个月就积累到 374 个 tag、1,200 多次提交，这条线更新很快）。具体来说：

- **多机位 takes 流程用 Rust 重写。** `browser-use/video-use` 的多镜头剪辑流程变成本地命令组 `video-editing/takes`，拆成 `prepare`、`listen`、`pack`、`timeline`、`grades`、`plan`、`export`、`render` 八个可逐步核验的动作——开场从第 2 条 take 选、结尾从第 1 条选，最后在成片里逐个检查接缝。
- **41 个工具收口到一份契约。** `ffmpeg-skill contract --json` 能看到这个版本支持哪些操作。
- **从 19 个技能带过来的操作**包括机位色彩匹配、参考音频匹配、字幕排版、OTIO/EDL 工程交换、交付前检查、响度（EBU R128 两遍）、多机位、配音，以及 Remotion / HyperFrames 联动。外部模型和渲染器都是可选装的。
- **小版本 5.6.6**（12 月 31 日 npm 最新）补了校验元数据和时间码，并把 npm 二进制拆开。

## 安装和配置

![ffmpeg-skill 项目首页，标题旁写着 Say what should change，下面是前后对比示例](../../../assets/images/blog/ffmpeg-skill-5-6-agent-skill-2.png)

*项目主页（kajisho5.github.io/ffmpeg-skill），截于 2026-12-31：一句指令进去，一条成片出来——"绿色竖线左边是你有的素材，右边是你得到的结果"。*

```bash
# 1. 安装 skill（默认装到 Claude Code）
npx ffmpeg-skill setup

# 指定目标，或者全装
npx ffmpeg-skill --cursor
npx ffmpeg-skill --codex
npx ffmpeg-skill --all
npx ffmpeg-skill --project       # 只装到当前项目：./.claude/skills/ffmpeg-skill
npx ffmpeg-skill --uninstall

# 2. 检查机器：ffmpeg、ffprobe 和工具需要的各个组件
npx ffmpeg-skill doctor

# 3. 可选：装语音模型，不依赖 Python 就能做字幕、去口头禅（250 MB Whisper small）
npx ffmpeg-skill setup speech
```

当 Claude Code 插件装（不需要 Node，用 `claude plugin update` 更新）：

```bash
claude plugin install kajisho5/ffmpeg-skill
```

给没有 shell 的应用当 MCP 服务器：

```json
{"mcpServers": {"ffmpeg-skill": {
  "command": "npx", "args": ["-y", "ffmpeg-skill", "mcp"],
  "env": {"FFMPEG_SKILL_ROOTS": "/Users/me/Movies"}}}}
```

`FFMPEG_SKILL_ROOTS` 限定它能读写哪些文件夹（Unix 用冒号分隔，Windows 用分号），不写就放开全部。装好之后直接说人话："去掉停顿、改成竖屏、加字幕"，agent 会转成一条命令，例如 `ffmpeg-skill make short talk.mp4 --title "Say what should change"`。

## 41 个工具大致覆盖什么

| 分组 | 工具 |
|---|---|
| 查看 | `probe`、`look`（从视频抽一屏预览图）、`scenes`、`cropdetect`、`verify` |
| 剪辑与拼装 | `cut`、`join`、`silence`、`broll`、`insert`、`freeze`、`loop`、`render`（整份工程文件渲染） |
| 变形 | `fit`、`crop`、`pad`、`speedramp`、`reverse`、`stabilize`、`straighten`、`sphere` |
| 文字和图形 | `caption`、`graphics`（标题、字幕条、倒计时）、`overlay`、`grid`、`waveform` |
| 声音 | `audio`、`loudness`、`sync`、`multicam` |
| 调色与修复 | `color`（LUT、HDR→SDR）、`denoise`、`deinterlace`、`redact` |
| 交付 | `export`、`check`、`report`、`batch`、`proxy`、`metadata`、`sequence`、`background` |

README 里的例子也对应这些分组：从 SRT/ASS/语音生成字幕（烧进画面或单独音轨）、两遍 EBU R128 响度归一化、按平台要求的时长和画幅规格导出。

## 坑：免费的是工具，不是那笔模型账

skill 本身不花钱、也不会调任何付费 API，但 **决定怎么剪、调哪个工具的仍然是 agent**，token 花在模型上。这笔钱跟模型有关，跟你剪了几个片段无关。

如果 Claude Code 不是用订阅、而是按量走 API Key，用一个网关就能一把 Key 调到同批模型：[Poixe AI](https://poixe.com/pricing) 列了 **188 个模型 ID**（2026-12-31 核对），按 **8.0 折** 计费（比官方价低 20%），最低充值 **$5**。例如 `claude-opus-5-6` 官方价是每百万输入 / 缓存 / 输出 $4 / $0.20 / $20，在 Poixe 上是 $3.20 / $0.16 / $16.00；`deepseek-v4-flash` 也挂着，适合不需要前沿模型的规划步骤。让 Claude Code 指过去只需设 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic Messages 协议，不带 `/v1`），Key 在 Poixe 控制台拿。ffmpeg-skill 本身还是本地离线工具，走哪家模型都不影响它。

装之前有三点要留意：

1. **FFmpeg 6.1+ 是硬要求。** 旧版本会在 `doctor` 报错。有些 Homebrew 的 bottle 缺 `libass`、`libfreetype`、`libzimg`，`npx ffmpeg-skill doctor` 会直接告诉缺什么滤镜。
2. **语音功能要讲一句"监听器"。** 从音频生成字幕、删口头禅、说话人分离需要装可选的语音模型（250 MB），或自己配 whisper.cpp / faster-whisper / Parakeet。其它功能都不需要。
3. **它吃你的 CPU。** Rust 二进外加 FFmpeg 做剪切和代理很快，但 4K 渲染、两遍响度还是本地编码活，先拿一段短视频试。

**一句话结论：** ffmpeg-skill 5.6 是目前最实用的"让 agent 剪视频"方案——MIT、本地、不要 API Key、41 个工具，还给没有 shell 的客户端准备了 MCP 模式。要算的成本在 agent 背后的模型，不在视频工具。

## 参考来源

- GitHub, `kajisho5/ffmpeg-skill`（star、fork、协议、最新提交；API 查于 2026-12-31）：https://github.com/kajisho5/ffmpeg-skill
- ffmpeg-skill 5.6.0 README 与 `docs/changes-5.6.md`：https://github.com/kajisho5/ffmpeg-skill/blob/v5.6.0/README.md
- npm, `ffmpeg-skill`（5.6.0 发布于 2026-12-29，最新 5.6.6，截至 2026-12-29 一周下载 39,272 次）：https://www.npmjs.com/package/ffmpeg-skill
- 作者 x 帖，ffmpeg-skill 5.6.0（2026-12-29）：https://x.com/kebura_P/status/2137933338707124707
- 项目主页：https://kajisho5.github.io/ffmpeg-skill/
- Poixe AI 价格页与 `/v1/models`（188 个模型 ID、8.0 折、$5 起充，2026-12-31）：https://poixe.com/pricing
