---
title: "Codex CLI skills 放哪里：.agents/skills 还是 ~/.codex/skills？codex-cli 0.180.0 实测八个路径"
pubDatetime: 2026-12-27T10:16:00Z
modDatetime: 2026-12-27T10:16:00Z
description: "Codex CLI 0.180.0 到底从哪些目录加载 skills：官方文档表（.agents/skills、/etc/codex/skills）、老教程里还在写的 ~/.codex/skills、.claude/skills 不生效，还有 0.176 起默认隐藏 description 的变化和一条不用发请求的自查命令。"
tags: [codex, coding-agents, skills, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-skills-cover.jpg"
---

![OpenAI 文档：Codex 从哪里加载本地 skills](../../../assets/images/blog/codex-cli-skills-cover.jpg)

*官方文档现在给的路径表已经从 `.agents/skills` 开始。图片：learn.chatgpt.com/docs/build-skills，2026-12-27 截图。*

一个 Codex skill 就是一个文件夹里放一份 `SKILL.md`，两分钟能写一个。麻烦的是：三套资料告诉你三个不同的存放位置，其中一个已经过时，另一个不在官方表里却照样生效。

所以我装了一版 `codex-cli 0.180.0`，在没有发任何付费请求的情况下，直接问 Codex 它自己到底在看哪些目录。

## 一条命令，看 Codex 真正看到什么

`codex debug prompt-input` 会把「模型可见的 prompt」以 JSON 打出来。在任意目录跑：

```bash
codex debug prompt-input "hello"
```

输出里有一段 `<skills_instructions>`。下面是在 Linux 上、往 `~/.codex/skills` 和 `~/.agents/skills` 各放一个测试 skill 后打印的内容：

```text
### Skill roots
- `r0` = `/home/leon/.codex/skills`
- `r1` = `/home/leon/.agents/skills`
- `r2` = `/home/leon/.codex/skills/.system`
### Available skills
- imagegen: (file: r2/imagegen/SKILL.md)
- openai-docs: (file: r2/openai-docs/SKILL.md)
- skill-creator: (file: r2/skill-creator/SKILL.md)
- skill-installer: (file: r2/skill-installer/SKILL.md)
- newscope-skill: (file: r1/poixe-test-new/SKILL.md)
- oldscope-skill: (file: r0/poixe-test-old/SKILL.md)
```

两点值得注意。自带系统 skill 放在 `~/.codex/skills/.system`，0.180.0 一共四个：`imagegen`、`openai-docs`、`skill-creator`、`skill-installer`。另外每个条目长这样：`名字: (file: r1/.../SKILL.md)`，冒号后面是空的——那个位置原本放 description，0.180.0 默认不放了。

## 八个路径，逐个实测

| SKILL.md 放在 | 0.180.0 是否加载 |
|---|---|
| `<仓库>/.codex/skills/<name>/` | 是 |
| `<仓库>/.agents/skills/<name>/` | 是 |
| `~/.codex/skills/<name>/` | 是 |
| `~/.agents/skills/<name>/` | 是 |
| `~/.agents/skills/sub/deep/SKILL.md` | 是（递归扫描） |
| `~/.agents/skills/.hidden/h/SKILL.md` | 否（隐藏目录跳过） |
| `<仓库>/.claude/skills/<name>/` | 否 |
| 没有 `description` 字段的 SKILL.md | 否（不报错，直接跳过） |

官方表格（`learn.chatgpt.com/docs/build-skills`）列的是 `$CWD/.agents/skills`、`$CWD/../.agents/skills`、`$REPO_ROOT/.agents/skills`、`$HOME/.agents/skills`、`/etc/codex/skills` 和系统自带。它**没写** `~/.codex/skills`，而这正是大多数博客和老版本仓库文档推荐的位置。0.180.0 里两个都能用：照老教程放能成功，照文档表放也能成功，原因就在这里。

不生效的是 `.claude/skills`。就算两个目录在同一个仓库里并排摆着，Codex 也不会去读 Claude Code 的 skill 文件夹。两边都要维护的话只能放两份或做软链接——文档说 Codex 会跟随软链接目录。

## 0.176 那次变化：description 被悄悄藏起来了

0.175.0 之前，初始的 skill 列表会把名字、路径**和 description** 一起给模型。从 0.176.0 起，默认只给名字和路径，理由是压缩首轮 prompt、避免无关描述误触发。0.180.0 上 `codex features list` 能确认：`omit_skill_descriptions` 为 `stable`，值为 `true`。

如果你的 skill 只靠 description 里的词触发，现在两个办法：把名字起成任务本身（`write-release-notes` 而不是 `release`），或者把描述放回来：

```toml
# ~/.codex/config.toml
[features]
omit_skill_descriptions = false
```

加上之后，同一行会变成：

```text
- newscope-skill: Test skill placed in ~/.agents/skills. Use when testing new scope. (file: r1/poixe-test-new/SKILL.md)
```

文档提醒改完要重启 Codex。描述也占额度：所有名字+路径合计不超过模型上下文窗口的 2%；窗口大小未知时上限 8,000 字符；想调高用 `skills.max_context_tokens`（最高 10,000 token）。

## 不删文件也能关掉某个 skill

在 `~/.codex/config.toml` 里可以单独关。我拿刚建的测试 skill 试了一次：写进配置后，它从 `debug prompt-input` 的输出里消失；删掉配置后又回来了。

```toml
[[skills.config]]
path = "/home/leon/.codex/skills/poixe-test-old/SKILL.md"
enabled = false
```

每条只能用一个选择器：绝对路径 `path` 匹配单个 `SKILL.md`，`name` 匹配所有同名 skill，多条命中时最后一条生效。想在某个项目里一次性关掉所有自带系统 skill，文档给的是在该项目受信任的 `.codex/config.toml` 里写 `[skills.bundled]` + `enabled = false`。

## 装现成的 skill，以及那个已经归档的仓库

两个内置 skill 负责杂活：`$skill-creator` 会问你几个问题然后帮你写文件夹，`$skill-installer` 用来装官方精选，文档里的例子是 `$skill-installer linear`。CLI 里用 `/skills` 或 `$名字` 显式调用，模型也会按名字隐式触发。

![GitHub：openai/skills 仓库](../../../assets/images/blog/codex-cli-skills-2.jpg)

*30.8k star 的 `openai/skills`，README 已标 deprecated。图片：github.com/openai/skills，2026-12-27 截图。*

最常见的找 skill 的地方 `github.com/openai/skills` 现在自己在 README 里挂了「This repository is deprecated」：要最新的 Codex skill 和 plugin 示例，请看 OpenAI Plugins 仓库。这个仓库还挂着 30.8k star、2.2k fork，但最后一次提交是大约六个月前；现在官方分发的路子是 `codex plugin add` / `codex plugin marketplace`。只写自己用的工作流，一个文件夹加一份 `SKILL.md` 仍然够。

## 接中转 Key 的时候

skills 是本地 Markdown，跟模型供应商是两件事。Codex 接 Poixe 时，存 `[[skills.config]]` 的那个 `~/.codex/config.toml` 里同样放 provider 块：`base_url = "https://api.poixe.com/v1"`、`wire_api = "responses"`，再加一个 `env_key` 指向你的 Key——完整写法见[Codex CLI 接 Poixe AI](/blog/posts/zh/codex-cli-poixe-ai-setup/)。

## 参考来源

- OpenAI 文档《Build skills》（learn.chatgpt.com/docs/build-skills），2026-12-27 读取 — https://learn.chatgpt.com/docs/build-skills
- Codex CLI 旧文档 `docs/skills.md`（写 `~/.codex/skills/**/SKILL.md` 的那版）— https://github.com/openai/codex/blob/100a8bb4cc6e9c9376606d0aeab8aa3daeef0e6c/docs/skills.md
- `openai/skills` 仓库与其 deprecated 提示 — https://github.com/openai/skills
- 本机测试：Linux 上的 `codex-cli 0.180.0`，2026-12-27（`codex debug prompt-input`、`codex features list`、`[[skills.config]]` 开关）
- Poixe API base 与模型列表 — https://api.poixe.com/v1/models · https://docs.poixe.com
