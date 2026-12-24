---
title: "Claude Code 报错 Error writing file / Error editing file 怎么解决：权限、路径、编码和第三方模型四种原因（2026 年 12 月）"
pubDatetime: 2026-12-24T08:30:00Z
modDatetime: 2026-12-24T08:30:00Z
description: "Claude Code 会话里只显示一行 Error writing file 或 Error editing file，真正的原因在 transcript 里。本文按五类原因拆开：旧版相对路径误报、Read 拒绝规则和 blockWritesOutsideWorkingDirectories、符号链接和网络路径、非 UTF-8 文件、中转站背后的第三方模型返回非法工具参数，每类都给准确的修复方法和版本号。"
tags: [claude-code, api-errors, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-error-writing-file-cover.png"
---

![anthropics/claude-code 仓库的 issue 29841：Write 工具用相对路径时显示 Error writing file，但文件其实写入成功](../../../assets/images/blog/claude-code-error-writing-file-cover.png)

*Anthropic claude-code 仓库的 issue [#29841](https://github.com/anthropics/claude-code/issues/29841)，2026 年 3 月 1 日提交、最终以 not planned 关闭：一批文件每个都报了 `Error writing file`，实际上三个文件都完整写到了磁盘上。*

Claude Code 一轮对话结束，屏幕上只剩：

```text
● Write(app/Mcp/Tools/GetMyTasksTool.php)
  ⎿ Error writing file
```

这行字可能是「写入被拦了」，也可能是「写入成功了，只是界面在瞎报」。Anthropic 自己的[错误参考](https://code.claude.com/docs/en/errors#write-or-command-blocked-because-the-path-cannot-be-safely-resolved)就承认会话视图信息不全：被拦下的文件编辑**只显示一行短的 `Error editing file`**，完整的报错在 `Ctrl+O` 打开的 transcript 视图里。所以第一步永远是：打开 transcript，读完整的句子，再决定动什么。

下面按「最可能是哪个」排了五类原因。

## 1. 文件其实写成功了（旧版相对路径误报）

issue #29841 是最干净的样本：agent 用相对路径写三个 PHP 文件，界面逐个报红色的 `Error writing file`，磁盘上三个文件内容都对。提交者只是希望要么别报错、要么说清为什么，issue 放了太久后被以 not planned 关闭。所以别急着改权限，先 `ls`、`cat` 看一眼文件。

![anthropics/claude-code issue 6690：模型把 JSON 当对象传，Write 工具反复报 Error writing file](../../../assets/images/blog/claude-code-error-writing-file-2.png)

*issue [#6690](https://github.com/anthropics/claude-code/issues/6690)，2025 年 8 月 28 日提交（v1.0.94）：模型一直把对象当成字符串传给 Write 工具，所以每轮都再报一次 `Error writing file`。*

## 2. 被权限规则挡住

`Read` 拒绝规则现在管得比名字宽：从 **v2.1.228** 起，路径命中 `Read` deny 规则时 Write 工具也会被拒（不只是 Edit），报错原文是 `File is covered by a Read deny rule in your permission settings and cannot be edited.`（写文件时结尾是 `and cannot be written`）。去 `/permissions` 或设置里的 `permissions.deny` 看有没有这条。

如果报错是 `<path> is outside <dirs>; the permissions.blockWritesOutsideWorkingDirectories setting blocks writes outside the working directories`，说明打开了 [`permissions.blockWritesOutsideWorkingDirectories`](https://code.claude.com/docs/en/settings-reference#permissions-blockwritesoutsideworkingdirectories)（需要 **v2.1.314** 以上）。这个开关在任何权限模式下都拒写，包括 `bypassPermissions`。解决办法按顺序：会话里 `/add-dir <目录>`、启动时 `--add-dir`、或把目录写进 `permissions.additionalDirectories`。文档特别点了一个例外：如果路径是 Claude Code 自己的设置文件（比如 `~/.claude/settings.json`），`/add-dir` 没用，得你自己去改。v2.1.347 改过这句报错的措辞，老版本看到「remove that setting」是同一个错。

## 3. 路径问题：符号链接、网络路径、null 字节

Claude Code 的 worktree 隔离保护会拒绝那些「解析不出唯一确定位置」的写入。从 **v2.1.217** 起它会先解析 symlink 再做检查，而这种拒写正好属于会话视图里只显示一行 `Error editing file` 的情况，完整内容在 transcript 里，通常会告诉你它想要哪种路径写法：

```text
This write was blocked because the path is spelled in a form that cannot be safely resolved ... address it by its direct symlink-free path instead.
```

同类的还有 `Refusing to write through symlink`、`Refusing to write into symlinked directory`，以及检出目录在本地时拒绝 UNC 共享（`\\server\share`）和 `/net/<host>` 这类网络路径的检查。Windows 上建议先映射成盘符再用 `--add-dir`，不要直接传 UNC。如果你在 Windows 的 AppContainer 或受限令牌沙箱里跑 Claude Code，而且每个文件都写不进去，升到 **v2.1.265** 以上。

## 4. 文件不是 UTF-8

GBK、Shift-JIS、Windows-1252 存的文件，或者哪怕只有一个坏字节的文件，工具返回的是：

```text
File is not valid UTF-8: it uses a legacy encoding such as Windows-1252, Shift-JIS or GBK ...
```

此时什么都不会写入。从 **v2.1.299** 起 Write 工具拒绝覆盖这种文件（不再悄悄按 UTF-8 存一遍）；而在 **v2.1.296** 之前，Edit 和 NotebookEdit 会把解不出来的字节写成替换字符 `U+FFFD`，等于悄悄改坏文件。要么让 Claude 用 shell 命令在原编码下改（`iconv`，Windows 用 `Get-Content`/`Set-Content -Encoding`），要么先把文件转成 UTF-8 再让 Edit 工具改。

## 5. 模型给的参数不合法（中转站背后最常见）

这里有两个报错。`Invalid tool parameters` 是工具参数没过 Claude Code 自己的 schema 校验，GitHub issue [#1236](https://github.com/anthropics/claude-code/issues/1236) 里它就在 Write 工具上反复循环；issue #6690 则是底层的形状错误：`The parameter 'content' type is expected as string but provided as object`，以 `InputValidationError` 打出来，模型一直重试同一个坏参数。

直连 Anthropic 很少见，走中转就是头号嫌疑，原因有两个，文档都能对上。第一，Claude Code 把任何 `ANTHROPIC_BASE_URL` 当 Anthropic 格式端点，会带上 beta 工具字段和对应的 `anthropic-beta` 头；网关改写请求体或丢掉这些头会得到 `400`，而网关如果把 Anthropic Messages 翻译给非 Anthropic 模型，还可能把工具参数吃掉。LiteLLM 的 issue [#25321](https://github.com/BerriAI/litellm/issues/25321) 就是这种情况：`/v1/messages` 流式适配器给非 Anthropic 模型发 `content_block_start` 时 `input` 是空的 `{}`，Claude Code 随后校验失败，报 `The required parameter command is missing`。第二，小一点的非 Anthropic 模型本来就更容易写错 `old_string`、把 JSON 字符串发成对象；而 Edit 工具要求 `old_string` 逐字节匹配、且默认必须唯一（除非 `replace_all`）。

在 Poixe 上，Claude Code 应该指向 Anthropic 格式端点 `https://api.poixe.com`（不带 `/v1`）并用 Claude 模型 ID：`GET https://api.poixe.com/v1/models` 在 **2026 年 12 月 24 日实测返回 188 个 ID**，包括 `claude-opus-5-6`、`claude-sonnet-5-6`、`claude-sonnet-5-5`、`claude-haiku-5-5`。价格是官方价 × 0.8，$5 起充。如果只是换成了 `deepseek-*`、`kimi-*`、`qwen*` 这类 ID 之后编辑才出错，先把端点和模型换回去；用 `/status` 看当前会话实际用的是哪个模型。

## 排查清单

1. 先 `ls` 看文件：改动已经在磁盘上，就是旧版误报（#29841），到此为止。
2. `Ctrl+O` 看 transcript，或者用 `--debug-file claude-debug.log` 重启，读完整报错。
3. `/status` 确认模型和端点，然后 `claude update`（截至发稿最新版 v2.1.358）。
4. `/permissions` 查 `Read` deny 规则、`blockWritesOutsideWorkingDirectories`，以及 Edit/Write 上的 `PreToolUse` hook；目录在工作目录外就 `/add-dir`。
5. `file -i <文件>` 看编码；如果格式化工具在 Claude 上次读之后改过文件，让它重读（`old_string` 必须精确匹配且唯一）。
6. 报错来自中转站上的第三方模型时，先换回 Anthropic 端点上的 Claude ID，再排查别的。

## 参考来源

- Claude Code 文档，[Error reference](https://code.claude.com/docs/en/errors)（Read deny 规则、blockWritesOutsideWorkingDirectories、符号链接与网络路径、非 UTF-8 文件等小节，2026-12-24 读取）
- Claude Code 文档，[Configure permissions](https://code.claude.com/docs/en/permissions)、[Tools reference](https://code.claude.com/docs/en/tools-reference)、[LLM gateway protocol](https://code.claude.com/docs/en/llm-gateway-protocol)（2026-12-24 读取）
- GitHub：anthropics/claude-code [#29841](https://github.com/anthropics/claude-code/issues/29841)、[#6690](https://github.com/anthropics/claude-code/issues/6690)、[#1236](https://github.com/anthropics/claude-code/issues/1236)、[#91783](https://github.com/anthropics/claude-code/issues/91783)；LiteLLM [#25321](https://github.com/BerriAI/litellm/issues/25321)（状态与时间经 GitHub API 核对，2026-12-24）
- Poixe AI，`GET https://api.poixe.com/v1/models`（2026-12-24 实测 188 个 ID）与 [价格页](https://poixe.com/pricing)
- 站内相关：[Claude Code API 400/401/429/529 报错](/blog/posts/zh/claude-code-api-error-fix/)、[Anthropic 兼容端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)
