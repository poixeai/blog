---
title: "Claude Code 权限怎么配：6 种权限模式、settings.json 的 allow/deny 规则，以及怎么关掉一路弹窗（2026 年 12 月）"
pubDatetime: 2026-12-28T09:15:00Z
modDatetime: 2026-12-28T09:15:00Z
description: "Claude Code 的权限是客户端执行的，不是模型自觉。6 种权限模式（default、acceptEdits、plan、auto、dontAsk、bypassPermissions）、deny → ask → allow 的判定顺序、Bash(npm run *) 这类通配规则怎么写，以及「不再询问」到底把规则存哪了。"
tags: [claude-code, configuration, security, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-permissions-guide-cover.png"
---

![Claude Code 文档：6 种权限模式](../../../assets/images/blog/claude-code-permissions-guide-cover.png)

*Claude Code 文档里的权限模式表，2026-12-28 截自 code.claude.com/docs/en/permissions。*

用 Claude Code 迟早会撞上同一面墙：每跑一条 `npm test`、每改一个文件、每抓一个网页都要点一次同意。十分钟还行，一整天就很烦，于是大家去搜“免询问”，结果发现五个听起来一样的开关。下面按 Claude Code 官方文档（2026 年 12 月 28 日核对）把这套机制理清楚。

先说一件文档里写得很直白的事：权限规则是 **Claude Code 客户端执行的，不是模型自觉**。你在提示词或 `CLAUDE.md` 里写什么，只影响 Claude 想做什么，不会改变什么能做。能改权限的只有 `/permissions`、规则、权限模式，或 `PreToolUse` 钩子。

## 默认会问你什么

手动模式（`default`）下的分档是这样的：

| 工具类型 | 例子 | 默认是否需要同意 |
|---|---|---|
| 只读 | 读文件、Grep | 不需要（限工作目录内） |
| Bash 命令 | 执行 shell | 需要，内置的只读命令除外 |
| 文件修改 | Edit/Write | 需要，Claude Code 自己的计划、auto memory 文件除外 |
| 抓网页 | WebFetch | 需要，预批准的文档域名除外 |
| 网页搜索 | WebSearch | 需要 |

**「Yes, and don't ask again」** 这行的行为每种工具都不一样，也是大部分人糊涂的起点。对 Bash 命令和 WebFetch 域名，同意会永久保存——写进 git 仓库根目录的 `.claude/settings.local.json`（通过 worktree 解析到主检出），之后在这个仓库的任何子目录、任何 worktree 里都生效。对文件修改，同意只持续到当前会话结束，压根不落盘。

## 六种权限模式

| 模式 | 作用 |
|---|---|
| `default` | 大多数编辑、shell 命令和网络请求都先问。CLI 里显示为 Manual；`manual` 是别名 |
| `acceptEdits` | 自动接受工作目录（或 `additionalDirectories`）内的文件编辑和 `mkdir`、`touch`、`mv`、`cp` 这类文件操作 |
| `plan` | 只读探索：Claude 可以读文件、按会话语权限跑 shell 命令 |
| `auto` | 日常操作不再弹窗，但 shell 命令和网络请求会先过一个后台分类器，判断是否符合你的要求 |
| `dontAsk` | 本该弹窗的调用直接拒绝；只有预先批准的工具和目录内读取能跑 |
| `bypassPermissions` | 跳过权限提示，除了一些任何模式都不会自动放行的动作 |

在设置文件里写 `defaultMode` 可以改默认模式，临时切换用 `claude --permission-mode plan`。`--dangerously-skip-permissions` 其实就是 `--permission-mode bypassPermissions` 的别名。

文档里有两个警告。`bypassPermissions` 连 `.git`、`.claude` 这些受保护路径的写入提示也一起跳过，所以只该在容器、虚拟机里用，别在有生产凭据的笔记本上开。`dontAsk` 即使你把 `AskUserQuestion` 加进了 `permissions.allow`，也照样拒绝它和另外几个调用。

团队要禁掉这两种模式，就把 `permissions.disableBypassPermissionsMode` 或 `permissions.disableAutoMode` 设为 `"disable"`——放在 managed settings 里就没法被覆盖。

## 规则：先 deny，而且「更具体」不加分

规则写成 `Tool` 或 `Tool(specifier)`，分 `allow`、`ask`、`deny` 三个列表，判定顺序固定是 **先 deny，再 ask，最后 allow**，第一个命中的决定结果。规则写得多具体都不改变这个顺序。

所以一条宽的 `Bash(aws *)` deny 会拦住所有 `aws` 开头的命令，哪怕 allow 里有一条更窄的 `Bash(aws s3 ls)`；allow 规则没法在 deny 规则上挖例外。ask 和 allow 之间也一样，ask 命中就先弹窗。

裸工具名的 deny 比带模式的更狠：`"deny": ["Bash"]` 会把这个工具从 Claude 的上下文里整个摘掉，模型根本看不到它——会话中途加上，也从下一次工具调用开始消失。而 `Bash(rm *)` 只是保留工具、拦住匹配的调用。

```json
{
  "permissions": {
    "allow": ["Bash(npm run *)", "Bash(git commit *)", "Read"],
    "deny": ["Bash(git push *)", "Read(./.env)", "mcp__*"]
  }
}
```

`/permissions` 会列出当前所有规则以及每条来自哪个设置文件，排查“为什么还在问我”“为什么突然不问了”最快的方式就是它。在这里改的规则从 Claude 下一次工具调用起生效，不用等这一轮结束。

## Bash 通配符的几个坑

`*` 匹配任意文本，包括空格；不带 `*` 的规则只匹配一条完全相同的命令。要注意 Claude Code 把第一个 `*` 之前的内容按字面匹配，所以前面的词决定了作用范围。

| 写法 | 匹配 | 不匹配 |
|---|---|---|
| `Bash(npm run build)` | `npm run build` | `npm run build --watch` |
| `Bash(npm run *)` | `npm run build`、`npm run test --watch` | `npm install` |
| `Bash(git log * main)` | `git log --oneline main` | `git log main`、`git push origin main` |
| `Bash(git * main)` | `git merge main`、**`git push origin main`**、`git -c … diff main` | `git log` |
| `Bash(ls *)` | `ls -la`、`ls` | `lsof` |
| `Bash(ls*)` | `ls -la`、`lsof` | — |

三行值得记住。`Bash(git * main)` 不是“跟 main 有关的 git 命令”，它把 `git push origin main` 也放进来了，所以 Claude Code 在启动时会对 `*` 写在子命令前面的 allow 规则报警告。末尾 `*` 前面的那个空格是规则的一部分：`Bash(ls *)` 不匹配 `lsof`，`Bash(ls*)` 就匹配。还有 `:*` 只是末尾 ` *` 的同义词：`Bash(ls:*)` 等于 `Bash(ls *)`，但 `Bash(git:* push)` 里的冒号会被当普通字符，什么都匹配不到。

![Claude Code 文档：通配符警告和 JSON 示例](../../../assets/images/blog/claude-code-permissions-guide-2.png)

*同一页的通配符一节，含「`*` 要写在子命令后面」的警告（code.claude.com/docs/en/permissions，2026-12-28）。*

## 工作目录与工作区信任

Claude 默认只能读启动目录里的文件，额外的目录靠 `--add-dir`、`/add-dir` 或 `permissions.additionalDirectories` 加，加进来后待遇和主目录一样。

团队协作有个坑：项目里的 `.claude/settings.json` 中 `permissions.allow` 和 `additionalDirectories` 要等你接受该文件夹的工作区信任对话框之后才生效；deny 和 ask 不受影响，因为它们只做限制。如果想让文件工具在**所有**模式（包括 `bypassPermissions`）下都拒绝工作目录之外的路径，把 `permissions.blockReadsOutsideWorkingDirectories` 设成 `true`。

## 钩子和沙箱是另外两层

`PreToolUse` 钩子可以在弹窗前决定拒绝、强制弹窗或放行，但它压不过规则：无论钩子返回什么，deny 和 ask 规则都照样评估。钩子以退出码 2 结束则在权限规则之前就拦下调用，所以它也能盖过 allow 规则。

沙箱又是另一回事——针对 Bash、PowerShell 命令的操作系统级文件与网络隔离。打开 `sandbox.autoAllowBashIfSandboxed` 后，沙箱里的 Bash 命令不再弹窗，即使有裸 `Bash` 的 ask 规则也一样；但 `Bash(git push *)` 这种带内容的 ask 规则照样弹。文档也明说沙箱不是安全边界。

## 无人值守，以及为什么中转不影响权限

写脚本、跑 CI 时：

```bash
claude --permission-mode dontAsk --allowedTools "Bash(npm test)" "Read"
```

`--allowedTools` 为本次运行预先批准指定规则。在用户级或 managed settings 里设 `permissions.denyInsteadOfPrompting: true`，所有本该等弹窗的调用直接拒绝，无人值守的会话就不会卡住。`--restricted` 更进一步：移除 WebFetch 和所有会执行命令或代码的内置工具，把文件工具限定在工作目录内。

这些跟模型请求发到哪里毫无关系。把 Claude Code 指到中转，权限、钩子、沙箱仍然在本地客户端跑，变的只是端点：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

Poixe AI 的 Anthropic Messages 协议入口是 `https://api.poixe.com`（不带 `/v1`），按官方价 0.8 折计费，$5 起充。设置文件的优先级规则也不变：写在仓库里 `.claude/settings.local.json` 的规则，不管这次走哪个网关都生效。

## 参考来源

- [Claude Code — Configure permissions](https://code.claude.com/docs/en/permissions)：分档表、权限模式、deny → ask → allow 顺序、通配符表、工作目录、钩子、沙箱（2026-12-28 核对）
- [Claude Code — Permission modes](https://code.claude.com/docs/en/permission-modes)：分类器、受保护路径、`dontAsk`、`bypassPermissions`
- [Claude Code — CLI reference](https://code.claude.com/docs/en/cli-reference)：`--permission-mode`、`--dangerously-skip-permissions`、`--allowedTools`、`--restricted`
- [Claude Code — Settings](https://code.claude.com/docs/en/settings)：`.claude/settings.local.json` 的位置与合并规则
- [Poixe AI — Claude Code 接入](https://docs.poixe.com/cn/use-cases/code/claude-code)、[Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)，2026-12-28 核对
