---
title: "Claude Code \"Error writing file\" and \"Error editing file\": causes and fixes (December 2026)"
pubDatetime: 2026-12-24T08:30:00Z
modDatetime: 2026-12-24T08:30:00Z
description: "Claude Code shows a one-line Error writing file or Error editing file in the conversation, but the real reason is in the transcript. Here are the five groups of causes (old relative-path false alarm, Read deny rules and blockWritesOutsideWorkingDirectories, symlink and network paths, non-UTF-8 files, and malformed tool input from third-party models behind a relay) with the exact fixes and version numbers."
tags: [claude-code, api-errors, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-error-writing-file-cover.png"
---

![GitHub issue 29841 in anthropics/claude-code: Write tool shows "Error writing file" with relative paths but files are written successfully](../../../assets/images/blog/claude-code-error-writing-file-cover.png)

*Issue [#29841](https://github.com/anthropics/claude-code/issues/29841) in Anthropic's claude-code repository, opened 1 March 2026 and closed as not planned: the Write tool reported "Error writing file" on every file in a batch, and every file was on disk with the right content.*

A Claude Code session that ends a turn with:

```text
● Write(app/Mcp/Tools/GetMyTasksTool.php)
  ⎿ Error writing file
```

is telling you one of two very different things: the write was blocked, or the write happened and the line is noise. Anthropic's own [error reference](https://code.claude.com/docs/en/errors#write-or-command-blocked-because-the-path-cannot-be-safely-resolved) admits the conversation view is not the full story — for a blocked file edit it shows **only a short `Error editing file` line**, and the full message appears in the transcript view you open with `Ctrl+O`. So the first fix is always the same: open the transcript, read the actual sentence, then act on it.

The five groups below cover what that sentence will be, roughly in order of how often each one is the answer.

## 1. The write succeeded and the error is cosmetic (old relative-path bug)

Issue #29841 is the clean example. An agent wrote three PHP files with relative paths, the UI printed red `Error writing file` for each one, and all three files landed on disk unchanged. The reporter asked for either no error or a real explanation; the issue was eventually closed as not planned after sitting idle, so do not assume the message means a failure. Check with `ls` or `cat` before you start changing permissions.

![GitHub issue 6690 in anthropics/claude-code: repeated Error writing file output while the model passes JSON content as an object](../../../assets/images/blog/claude-code-error-writing-file-2.png)

*Issue [#6690](https://github.com/anthropics/claude-code/issues/6690), opened 28 August 2025 on v1.0.94: every retry printed `Error writing file` again, because the model kept sending an object where the Write tool wanted a string.*

## 2. Permission rules that block writes

`Read` deny rules do double duty. Since **v2.1.228** the Write tool is refused on a path covered by a `Read` deny rule, not just Edit, and the message says so: `File is covered by a Read deny rule in your permission settings and cannot be edited.` (or `and cannot be written`). Check `/permissions` or the `permissions.deny` block in settings.

If the message instead reads `<path> is outside <dirs>; the permissions.blockWritesOutsideWorkingDirectories setting blocks writes outside the working directories`, someone has turned on [`permissions.blockWritesOutsideWorkingDirectories`](https://code.claude.com/docs/en/settings-reference#permissions-blockwritesoutsideworkingdirectories) (requires **v2.1.314** or later). That key refuses writes in every permission mode, including `bypassPermissions`. Fixes, in order: `/add-dir <directory>` in the session, `--add-dir` at launch, or add the folder to `permissions.additionalDirectories`. One exception is called out in the docs: if the path is one of Claude Code's own settings files such as `~/.claude/settings.json`, `/add-dir` does not help — edit that file yourself. The message wording was shortened in v2.1.347, so an older binary telling you to "remove that setting" is the same error.

## 3. Path problems: symlinks, network shares, null bytes

Claude Code's worktree-isolation guard refuses writes whose path it cannot resolve to one verifiable location. Since **v2.1.217** it resolves symlinks before checking the write, and the refusal is one of the cases where the conversation view shows only `Error editing file`. The full text names the path form it wants, for example:

```text
This write was blocked because the path is spelled in a form that cannot be safely resolved ... address it by its direct symlink-free path instead.
```

Three follow-on refusals come from the same hand: `Refusing to write through symlink`, `Refusing to write into symlinked directory`, and the network-shaped check that rejects UNC shares (`\\server\share`) and `/net/<host>` paths while the checkout is local. On Windows, pass a mapped drive letter with `--add-dir` rather than the UNC path. If you run Claude Code inside a Windows AppContainer or restricted-token sandbox and every file write is refused, update to **v2.1.265** or later.

## 4. The file is not UTF-8

A file saved as GBK, Shift-JIS or Windows-1252, or one with a single damaged byte, gets this tool result:

```text
File is not valid UTF-8: it uses a legacy encoding such as Windows-1252, Shift-JIS or GBK ...
```

Nothing is written. Since **v2.1.299** the Write tool refuses to replace such a file instead of silently saving it as UTF-8; before **v2.1.296** Edit and NotebookEdit wrote the undecodable bytes back as the replacement character `U+FFFD`, which quietly corrupts the file. Keep the file in its own encoding by letting Claude edit it through a shell command (`iconv`, or `Get-Content`/`Set-Content -Encoding` on Windows), or convert the file to UTF-8 first and let the Edit tool do the work.

## 5. The model sent invalid parameters (common behind a relay)

Two messages live here. `Invalid tool parameters` appears when a tool call's arguments fail Claude Code's own schema check — GitHub issue [#1236](https://github.com/anthropics/claude-code/issues/1236) shows the failure looping on the Write tool. And issue #6690 shows the underlying shape: `The parameter 'content' type is expected as string but provided as object`, printed as `InputValidationError` while the model kept retrying the same malformed call.

On a direct Anthropic connection this is rare. On a relay it is the usual suspect, for two documented reasons. First, Claude Code treats any `ANTHROPIC_BASE_URL` as an Anthropic-format endpoint and sends beta tool fields with matching `anthropic-beta` headers; a gateway that rewrites the body or drops those fields gets `400` errors rather than file errors, but a gateway that translates Anthropic Messages to a non-Anthropic model can also lose the arguments. LiteLLM issue [#25321](https://github.com/BerriAI/litellm/issues/25321) describes exactly that: the `/v1/messages` streaming adapter sent `content_block_start` with `input: {}` for a non-Anthropic model, and Claude Code then failed validation with `The required parameter command is missing`. Second, smaller non-Anthropic models are simply worse at emitting exact `old_string` edits and properly typed JSON strings; the Edit tool requires the string to match the file byte for byte, and requires it to be unique unless `replace_all` is set.

On Poixe, Claude Code should point at the Anthropic-format endpoint `https://api.poixe.com` (no `/v1`) and a Claude model ID: `GET https://api.poixe.com/v1/models` returned **188 IDs on 24 December 2026**, including `claude-opus-5-6`, `claude-sonnet-5-6`, `claude-sonnet-5-5` and `claude-haiku-5-5`. Pricing is official list price × 0.8 and top-ups start at $5. If edits fail only after you switch to a `deepseek-*`, `kimi-*` or `qwen*` ID behind an OpenAI-compatible route, the endpoint change is the first thing to undo; run `/status` to see which model the session actually resolved.

## The checklist

1. `ls` the file: if the change is on disk, the error was cosmetic (#29841) — stop here.
2. `Ctrl+O` for the transcript, or relaunch with `--debug-file claude-debug.log`, and read the full message.
3. `/status` to confirm the model and endpoint, then `claude update` (current release at the time of writing: v2.1.358).
4. `/permissions` for a `Read` deny rule, `blockWritesOutsideWorkingDirectories`, or a `PreToolUse` hook on Edit/Write; `/add-dir` the directory if it is outside the working directories.
5. `file -i <path>` for the encoding, and re-read the file if a formatter changed it after Claude's last read (`old_string` must still match exactly, and stay unique).
6. If the error came from a third-party model on a relay, switch back to a Claude ID on the Anthropic endpoint before debugging anything else.

## Sources

- Claude Code Docs, [Error reference](https://code.claude.com/docs/en/errors) — sections on Read deny rules, blockWritesOutsideWorkingDirectories, symlinks and network paths, and non-UTF-8 files (read 2026-12-24)
- Claude Code Docs, [Configure permissions](https://code.claude.com/docs/en/permissions), [Tools reference](https://code.claude.com/docs/en/tools-reference) and [LLM gateway protocol](https://code.claude.com/docs/en/llm-gateway-protocol) (read 2026-12-24)
- GitHub, anthropics/claude-code issues [#29841](https://github.com/anthropics/claude-code/issues/29841), [#6690](https://github.com/anthropics/claude-code/issues/6690), [#1236](https://github.com/anthropics/claude-code/issues/1236) and [#91783](https://github.com/anthropics/claude-code/issues/91783); LiteLLM issue [#25321](https://github.com/BerriAI/litellm/issues/25321) (states and dates via the GitHub API, 2026-12-24)
- Poixe AI, `GET https://api.poixe.com/v1/models` (188 IDs, checked 2026-12-24) and [Pricing](https://poixe.com/pricing)
- Related on this blog: [Claude Code API error 400/401/429/529](/blog/posts/en/claude-code-api-error-fix/) and [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/)
