---
title: "Wet Pixels 火了：一个 10.7 KB 的 Claude Code 像素画技能，9 小时 2.1k 星（2026 年 12 月）"
pubDatetime: 2026-12-31T02:20:00Z
modDatetime: 2026-12-31T02:20:00Z
description: "DeadInternetStudios 在 2026-12-30 发布 wet-pixels：一个 agent 技能 + Python 工具包（Python 3.10+、Pillow 10+），可导入像素素材、导出精灵表和帧数据，还能在 Godot 4.8 里给 2D 像素打 3D 光照。不到 9 小时 2,110 颗星，MIT，v0.2.0-alpha.1——怎么装、命令干什么、跑起来要花多少 token。"
tags: [agent-skill, pixel-art, godot, 开源, claude-code]
draft: false
ogImage: "../../../assets/images/blog/wet-pixels-pixel-art-skill-cover.png"
---

![Wet Pixels 演示作品 Spin Cycle：雨夜霓虹洗衣店门口的三花猫像素画](../../../assets/images/blog/wet-pixels-pixel-art-skill-cover.png)

2026 年 12 月 30 日 17:21 UTC，GitHub 账号 DeadInternetStudios 为仓库 `wet-pixels` 推了第一个 commit。到本文写作时（约 9 小时后），仓库已经 2,110 星、194 fork，只有 2 个 commit、0 个 issue。作者在 README 里署名「numbers」，定位写得很具体：**像素画，解决了，还带动态光照**。

它同时是两样东西：一个 AI agent 技能，加一个 Python 工具包。技能是钩子——装进项目后，在 Claude Code 里敲 `/pixel`、在 Codex 里敲 `$pixel`，agent 就会调用自带的命令行程序，导入素材、检查动画时序、把一处改色同步到所有帧，再导出别的引擎能读的精灵表。

## 仓库里到底有什么

- `skills/pixel/SKILL.md`：技能文件本身，10,773 字节（约 2.7k token）
- Python 包，安装名 `wet-pixels`，命令行同时提供 `pixel` 和 `wet-pixels`
- `tools/install_skill.py`：把技能装进游戏项目
- `docs/`：安装、命令、游戏、修正、光照、天气、深度、alpha 说明
- `launch/`：演示图和视频（Moon Gate、Light at three sizes、Spin Cycle、Bigger Fish）

许可证 MIT（美术素材与第三方致谢在 `NOTICE.md`），当前版本 `v0.2.0-alpha.1`。

![GitHub 上 DeadInternetStudios/wet-pixels 仓库页：2.1k 星、MIT 许可、agent-skills 等话题标签](../../../assets/images/blog/wet-pixels-pixel-art-skill-2.png)

## 安装：一句话，或者一条命令

官方推荐让 agent 自己去读 README 然后跑安装脚本：

```sh
python tools/install_skill.py --project ../MyGame --agent claude --dry-run
python tools/install_skill.py --project ../MyGame --agent claude
```

Claude Code 从 `.claude/skills/pixel` 加载 `/pixel`；Codex 从 `.agents/skills/pixel` 加载 `$pixel`（也是默认目标）。另一种方式是下载 Release 里的 `pixel.zip`，手动解压到 `.claude/skills/` 或 `.agents/skills/`。安装器自称不覆盖已有技能、也不会改你的 shell 配置。

程序本身只要 Python 3.10+ 和 Pillow 10+：

```sh
python3 -m venv .venv && . .venv/bin/activate
python -m pip install .
pixel doctor
```

作者建议用 Astra 6.3、Opus 5.6 或 Sonnet 5.6 来跑这个技能。模型并不负责画画，它负责编排工具包的命令，所以「愿意仔细读工具输出」比参数量更重要。

## 几个命令在做什么

用技能里自带的幽灵示例，导出只要三条命令：

```sh
pixel import skills/pixel/scripts/wet_pixels/screen/ghost.png --clip ghost -o build/ghost
pixel proof build/ghost --scale 3 -o build/proof.png
pixel export build/ghost --no-godot -o build/sheets
```

`build/sheets` 里会得到 `ghost.png` 和一个 `actor.json`，记录每帧从哪里开始、每帧多久、支点在哪；可编辑的分层留在 `build/ghost`。此外还有 `pixel catalog pack.zip` 用来清点素材包，`pixel plan` 读取 Aseprite 的时序（或导出的 JSON）和格子尺寸，`pixel stage` 不开引擎也能排版场景。`pixel import` 支持 PNG 序列、ZIP 和 Aseprite 导出。

`SKILL.md` 里有一句挺少见的话值得引用：「No image or video generation models at any stage」——全程不用图像或视频生成模型。它不靠提示词凭空画图，只处理你已有的素材（或自带示例）：改色、对齐支点、修走路滑步、导出帧数据。

## 重头戏：在 Godot 里给 2D 像素打 3D 光照

真正让人点进来的是渲染部分。在 Godot 4.8 stable 里，Wet Pixels 导出的精灵在 3D 场景中被当作贴在平面片上的「智能对象」，于是引擎可以给它做法线贴图、投射和接收阴影、做反射，还能改天气和昼夜。README 的演示片 *Moon Gate* 有 32 秒，打斗到一半镜头会侧转，露出平整的场景、未受光的原画和法线贴图；*Light at three sizes* 把同一套机械画成 16、32、64 像素三种尺寸，在移动的蓝光和琥珀色灯下对比。

实时编辑器的按键很好记：**D** 正午、**N** 午夜、**S** 下雪、**C** 清天气，独立查看器里 **R** 下雨，湿地面会映出灯的反光。Stage API 把同样的控制暴露给 GDScript。

## 用 API Key 跑它要花多少钱

技能就是一个文本文件，token 成本小且可算：10,773 字节，等于一次会话首次载入约 2,700 个输入 token。按 Poixe 的 Anthropic 协议 8.0 折价格，Claude Sonnet 5.6（折后输入 $1.60/百万）约 **$0.004**，Claude Opus 5.6（$3.20/百万）约 **$0.009**。之后 agent 每跑一次 `pixel` 命令、读回的每段输出，都是正常 token 计费——一张 proof 图或一屏 `--help` 的文本，通常比技能文件本身还大。

Poixe 的 Anthropic 格式地址是 `https://api.poixe.com`（不带 `/v1`），同一把 Key 在 Claude Code（`ANTHROPIC_BASE_URL`）和 Codex（`config.toml` 的 `base_url`）里都能用。12 月 31 日 `/v1/models` 有 188 个模型 ID，$5 起充。

## 装之前要知道的几点

- **还是 alpha。** 版本号 `0.2.0-alpha.1`，文档里专门有一页 alpha notes 讲渲染器的限制和「实验性功能」。光照和天气这条链路需要 Godot 4.8 stable 和有图形设备；导入导出不开 Godot 也能跑。
- **仓库只有几小时大。** 第一天 2 个 commit、0 issue，意思是还没人踩过坑，不是稳定。
- **技能设计成只读。** `SKILL.md` 要求 agent 在你的项目里干活、不动技能目录；你改了副本，安装器也不会覆盖，但后续更新得自己盯。
- **不是画师的替代品。** 它解决的是你提供的素材里的一致性顽疾：像素尺寸不统一、走路滑步、描边闪烁、阴影不动。它不会从零画一个角色出来。

一个才上线 9 小时的项目，文档却相当完整：macOS、Linux、Windows 三种安装方式，`pixel doctor` 自检，写清会碰哪些文件的安全页，还有校验下载的验证指南。如果你本来就在用 API Key 跑编程 agent，试一次的总成本是几分钱。

## 参考来源

- 仓库、README、SKILL.md、docs/install.md：https://github.com/DeadInternetStudios/wet-pixels （Release：https://github.com/DeadInternetStudios/wet-pixels/releases/tag/v0.2.0-alpha.1）
- GitHub REST API 仓库元数据（星数、fork、创建时间、许可证），2026-12-31：https://api.github.com/repos/DeadInternetStudios/wet-pixels
- Poixe 价格接口，2026-12-31：https://backend.poixe.com/api/tool/price_v2 ；https://poixe.com/pricing
- Poixe 文档 Claude Code 一节：https://docs.poixe.com/cn/use-cases/code/claude-code
