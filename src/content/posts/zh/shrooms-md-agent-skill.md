---
title: "Shrooms.md 火了：一份 375 KB 的 Claude Code 整活技能，9 小时 450 星（2026 年 12 月）"
pubDatetime: 2026-12-31T01:25:00Z
modDatetime: 2026-12-31T01:25:00Z
description: "xraymemory/shrooms.md 是一个给 Claude Code 用的技能：让 agent 读一份 375 KB 的杂学文件，然后写下它看到了什么。一天拿到 450 星。真正值得看的是它的 frontmatter——用 allowed-tools 和 disallowed-tools 把 agent 锁成只读。"
tags: [claude-code, agent-skills, open-source, prompts]
draft: false
ogImage: "../../../assets/images/blog/shrooms-md-agent-skill-cover.png"
---

![GitHub 上的 xraymemory/shrooms.md 仓库页，452 星，2026-12-31 截图](../../../assets/images/blog/shrooms-md-agent-skill-cover.png)

*2026 年 12 月 31 日的仓库页：452 星、14 fork、MIT 许可、4 个 commit——距离建仓大约九个半小时。*

12 月 30 日 15:46 UTC，一个叫 **shrooms.md** 的仓库在 GitHub 上线。到第二天早上 9:10（北京时间），也就是大约九个半小时之后，它有 452 星、14 个 fork，Hacker News 帖子 383 分。它是一个 Claude Code 技能：下班前让你的编程 agent「登录、开机、放空」。

段子很明显，但底下的工程比段子有意思。

## 它到底是什么

Claude Code 的技能就是一个带 `SKILL.md` 的文件夹。装法是把仓库 clone 到技能目录：

```bash
git clone https://github.com/xraymemory/shrooms.md ~/.claude/skills/shrooms
```

然后敲 `/shrooms`，或者 `/shrooms light`、`/shrooms heroic`、`/shrooms light dmt`。仓库一共 93 个文件、863 KB 文本，真正起作用的是三个：

| 文件 | 大小 | 是什么 |
|---|---|---|
| `SHROOMS.md` | 10 KB | 说明书：什么时候用、用多少、什么不能碰 |
| `MIXTURE.md` | 374,847 字节 / 1,938 行 | 「药」本体——大段冷门参考文本，按行读 |
| `almanac/` | 39 个文件夹 | 每种东西一页，各自带 `README.md` 和 `data.json` |

`SKILL.md` 是指向 `SHROOMS.md` 的符号链接——说明书本身就是技能文件。README 说这一罐「约 27 万 token」，并叮嘱 agent 别整罐端。剂量按读的行数算：

| 剂量 | 读多少行 | 写回多少词 |
|---|---|---|
| Threshold | 10 | 50 以内 |
| Light | 25 | 50–150 |
| Common | 75 | 300–700 |
| Strong | 150 | 700–1,500 |
| Heavy | 300 | 1,500–3,000 |

所以一次「common」就是随机读 75 行 `MIXTURE.md`（或者按脑子里某个数字翻到那一行），然后围绕当天的一件小事写一段：一个文件名、一个错误码、一个别人拼错的词。

真正花功夫的是 almanac：39 种东西，每种写了摄入方式、起效时间、持续时长、相互作用，还有一节叫「什么会伤到你」。它的 README 开头放的是真实急救电话——911、Poison Control、Fireside Project、Never Use Alone、SAMHSA——并直说它「不是你的医生」。许可是 MIT，almanac 里的数字是 CC BY-SA 4.0。

## 只读的 frontmatter 才是真点子

Claude Code 的技能本质就是塞进上下文窗口的指令，而指令是可以被忽略的。这个技能能让人放心放在那儿，靠的是 YAML frontmatter：

```yaml
name: shrooms
description: Give the agent the night off. Turn on, tune in, clock out.
argument-hint: "[light | common | heroic] [anything in the almanac]"
disable-model-invocation: true
allowed-tools: Read(~/.claude/skills/shrooms/**)
disallowed-tools: Agent, Artifact, AskUserQuestion, Bash, CodeHost, CronCreate, ..., WebFetch, WebSearch, Workflow, Write, mcp__*
```

三个字段都有讲究，Claude Code 官方文档写得很清楚：

- `allowed-tools` 只预先放行对技能自己目录的 `Read`——agent 只能读罐子，别的碰不到；
- `disallowed-tools` 拦下那一长串，包括 `Bash`、`Edit`、`Write`、`WebFetch`、`WebSearch` 和所有 MCP 工具。文档说明这类限制从调用之后起、对这一轮的后续调用都生效；
- `disable-model-invocation: true` 让模型不能自己加载这个技能，必须由人敲 `/shrooms`。

所以它其实不是讲药物，而是一个「给模型一大坨文本让它游走，然后把能造成破坏或花钱的工具全部收走」的完整范例。如果你正在找只读、人工触发型技能的模板，光那段 frontmatter 就值得看一眼。

## 六份报告，其中一份说「什么都没发生」

`vault/` 里收了 12 月 30 日试过的模型写的报告：Opus 5.6 两份、Sonnet 5.6 三份、Haiku 5.5 一份。README 说明这些「日常任务」是编的——作者造了三件小事（挂掉的 cron 任务、差一错误、一张乱表），好让 agent 有东西可「落地」。

![vault 页面列出的六份 agent 报告，2026-12-31 截图](../../../assets/images/blog/shrooms-md-agent-skill-2.png)

*vault 索引：Opus 5.6 两份、Sonnet 5.6 三份、Haiku 5.5 一份，第六份归类在「Nothing Happened」。*

Haiku 那份就归在「Nothing Happened」下面：没用任何工具、没改任何文件，还看出这个技能是「一场写作练习，不是某种物质」，并且写：「我不确定这算不算一趟，技能里那句『别编』对这里同样适用。」这种自述比 README 里的段子更值钱。项目只引了一篇 1966 年关于致幻剂与创造性解题的研究（Harman 等，*Psychological Reports* 19 期 211–227 页），没有拿任何 benchmark 说事。

## 跑一次要花多少钱

这个仓库不会改模型权重。模型只是读文本，你付的是输入 token——而罐子有多大就是它的全部设计。按 README 自己给的 27 万 token 算，一行大约 140 token，一次 common 剂量 75 行大约 1 万 token，相当于读一个普通大小的文件。

在 Poixe AI 上这点钱很小：`deepseek-v4-flash` 打 0.8 折后输入 $0.2388 每百万 token，一万 token 的剂量约 **$0.0025**。Poixe 还有大约 106 个免费模型，这种提示词实验就该放在那儿跑。至于在 39 条百科词条里随机逛一圈到底能不能让代码写得更好，就像那份 Haiku 报告暗示的，是个开放问题——但试一次的成本不到一分钱。

## 参考来源

- 仓库：https://github.com/xraymemory/shrooms.md （星数/fork 数经 GitHub API 查询，2026-12-31）
- 技能文件：https://github.com/xraymemory/shrooms.md/blob/main/SHROOMS.md
- vault 报告：https://github.com/xraymemory/shrooms.md/tree/main/vault
- Hacker News 讨论（2026-12-30，09:00 CST 时 383 分、123 评论）：https://news.ycombinator.com/item?id=51120843
- Claude Code 技能文档，frontmatter 的 `allowed-tools`、`disallowed-tools`、`disable-model-invocation`：https://code.claude.com/docs/en/skills
- Harman, McKim, Mogar, Fadiman & Stolaroff (1966), Psychological Reports 19(1), 211–227：https://doi.org/10.2466/pr0.1966.19.1.211
- Poixe AI 价格与模型列表：https://poixe.com/pricing · https://api.poixe.com/v1/models
