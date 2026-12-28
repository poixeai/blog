---
title: "GitHub 12 月 26 日起默认拦截 Anthropic OAuth token：Claude Code 的登录凭证存在哪、被拦了怎么修（2026）"
pubDatetime: 2026-12-28T00:00:00Z
modDatetime: 2026-12-28T00:00:00Z
description: "2026 年 12 月 26 日 GitHub 把 Anthropic OAuth access token、refresh token、client secret 加入 secret scanning，push protection 默认拦截。Claude Code 的登录凭证在哪（~/.claude/.credentials.json、Keychain、CLAUDE_CONFIG_DIR）、为什么比 API Key 更难吊销，以及被拦后的处理顺序。"
tags: [claude-code, oauth, github, secret-scanning, security]
draft: false
ogImage: "../../../assets/images/blog/github-anthropic-oauth-push-protection-cover.png"
---

![GitHub 2026 年 12 月 26 日 changelog：Secret scanning adds Anthropic and Baseten detectors](../../../assets/images/blog/github-anthropic-oauth-push-protection-cover.png)

*GitHub 2026-12-26 的 changelog：Anthropic OAuth token 和客户端密钥被纳入 secret scanning，push protection 默认拦截。*

**2026 年 12 月 26 日**，GitHub 把 Anthropic 的 OAuth 凭证加进了 secret scanning：access token、refresh token、client secret，另外还有 Baseten API key 和两个小厂商的检测器。对用 Claude Code 的人来说，重点在第二条——只要仓库开了 push protection，**现在默认就会拦截 Anthropic OAuth token 和 client secret**。

这跟之前各种「Key 泄露怎么办」文章里讲的 `sk-ant-...` API Key 不是同一个东西。如果你是用 claude.ai 或 Console 账号登录 Claude Code，你机器上存的是 OAuth 登录凭证；在 Linux 上它就是一个明文 JSON 文件。下面按官方文档说清：变了什么、文件在哪、被拦了怎么办。

## 12 月 26 日到底改了什么

GitHub 的[支持的 secret scanning 规则列表](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns)里，原来的 API Key 之外多了三条 Anthropic OAuth 规则。比名字更重要的是几个标记：

| 检测规则 | secret 类型 | push protection | 有效性校验 |
|---|---|---|---|
| Anthropic OAuth Access Token | `anthropic_oauth_access_token` | 是（默认） | 否 |
| Anthropic OAuth Refresh Token | `anthropic_oauth_refresh_token` | 是（默认） | 否 |
| Anthropic OAuth Client Secret | `anthropic_oauth_client_secret` | 是（默认） | 否 |
| Anthropic API Key | `anthropic_api_key` | 是 | 是 |

两行要读两遍。第一，OAuth 的 push protection 是**「开了 push protection 就默认拦」**，不是新给你一个全局开关，没开保护还是拦不住。第二，三条 OAuth 规则都**没有有效性校验**，和 `anthropic_api_key` 不一样：GitHub 能认出这个字符串，但判断不了它是否还有效，文档里也没有像 API Key 那样「Anthropic 自动停用」的伙伴通知链路。所以被拦下的 OAuth token，在你亲手吊销之前都当成活的。

适用范围照旧：用户类 secret 在公开仓库免费扫；组织名下的私有/内部仓库要 GitHub Secret Protection（GHAS）。

## Claude Code 把凭证存在哪

出自 [Claude Code 认证文档的 Credential management](https://code.claude.com/docs/en/authentication#credential-management)（2026-12-28 读取）：

| 平台 | 存储方式 | 路径 / 说明 |
|---|---|---|
| macOS | 加密的 Keychain | Keychain 拒绝写入时（比如 SSH 下 Keychain 被锁）退回 `~/.claude/.credentials.json`，权限 `0600` |
| Linux | JSON 文件，权限 `0600` | `~/.claude/.credentials.json` |
| Windows | JSON 文件 | `%USERPROFILE%\.claude\.credentials.json`，继承用户目录 ACL |
| 设了 `CLAUDE_CONFIG_DIR` | 目录覆盖 | `.credentials.json`（以及 macOS 的 Keychain 项）改存到该目录下 |

所以现实中的泄露通常不是有人手打 Key，而是：dotfiles 仓库把 `~/.claude` 一起跟踪了；Dockerfile 里从家目录 `COPY . .`；CI 把跑完测试的缓存打包上传；或者备份 tar 推到了后来转公开的私有仓库。这个文件在 Linux 上是明文 JSON——`0600` 挡得住同机其他用户，挡不住 `git add -A`。

![Claude Code 文档 Credential management 一节：Linux 下 ~/.claude/.credentials.json 权限 0600](../../../assets/images/blog/github-anthropic-oauth-push-protection-2.png)

*code.claude.com/docs/en/authentication，截于 2026-12-28：三个平台的存储位置和 `CLAUDE_CONFIG_DIR` 覆盖说明。*

## 为什么 OAuth token 比 API Key 麻烦

API Key 在 `platform.claude.com/settings/keys` 有列表，点 Delete 就完事。OAuth 登录不在那个页面上：它绑的是你的 claude.ai 或 Console 登录，文档说生命周期由 `/login` 和 `/logout` 管理。文档也明确写了什么会吊销它：`/logout` 会「removes and revokes the credential this sign-in wrote」。如果是 `claude auth login` 生成的无 Key 登录，命令行里用 `claude auth logout`。

处理顺序因此很干脆：先 `/logout`（或 `claude auth logout`）吊销，再修仓库。

## push 刚被拦住怎么办

1. **别点「允许推送」（allow secret）。** 用了它，token 就留在提交里，也会留进每一个拉到它的克隆。
2. **从所有提交里删，不是只改最后一个。** amend 只对末尾那次提交有效。已经推到分支上的，用 `git filter-repo` 或 BFG 重写历史再强推，并且默认 fork 里还有。
3. **吊销登录。** 在 Claude Code 里执行 `/logout`——共用该 `CLAUDE_CONFIG_DIR` 的每个配置目录都要做，不只是默认那个——然后重新登录。如果你还用 `claude setup-token` 生成过长效 token，那条路也查一下，文档把它放在同一套登录限制下。
4. **检查其他副本。** 在仓库里 `git grep credentials.json`，看 gist、Docker 镜像层、CI 缓存，再搜自己其他仓库有没有像登录文件的 JSON 片段。
5. **最后才重新登录、重新推送。**

## 让下次推送干净

- 把 `.credentials.json` 写进仓库 `.gitignore` 和全局 gitignore（`core.excludesFile`）；别把跑 agent 的机器的家目录整个纳入版本管理。
- 上 pre-commit 密钥扫描，能在 push protection 之前拦住——而且在 GitLab、Gitee 的远端一样有效。
- 构建机、CI 只要模型调用的话，干脆不登录：API Key 加 `ANTHROPIC_BASE_URL` 永远不会写 `.credentials.json`。指向 Poixe AI 就是 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 端点不带 `/v1`），token 可以单独设额度、模型白名单、速率限制；平台对疑似泄露的 token 会直接锁掉并返回 403 `Token locked`。2026-12-28 口径：188 个模型 ID、8.0 折、$5 起充。
- 一个账号、一个用途各自一个 `CLAUDE_CONFIG_DIR`，这样单个目录泄露只对应单个登录。

## 说实话的边界

push protection 只拦新推送：已经推上去的历史它不改，非 GitHub 远端它也不管；私有仓库要有 Secret Protection 才有。而且这几条 OAuth 规则没有有效性校验，dashboard 上「没有告警」并不能证明 token 没被爬走。被拦之后唯一安全的理解是：这个 token 离公开只差一次推送。

## 参考来源

- [GitHub Changelog：Secret scanning adds Anthropic and Baseten detectors](https://blog.github.com/changelog/2026-12-26-secret-scanning-adds-anthropic-and-baseten-detectors/) — 2026-12-26，新增检测器与默认 push protection
- [GitHub Docs：Supported secret scanning patterns](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns) — `anthropic_oauth_access_token`、`anthropic_oauth_refresh_token`、`anthropic_oauth_client_secret` 的标记与公开/私有可用性（2026-12-28 读取）
- [Claude Code 文档：Authentication — Credential management](https://code.claude.com/docs/en/authentication#credential-management) — Keychain、`~/.claude/.credentials.json` 权限 0600、Windows 路径、`CLAUDE_CONFIG_DIR`、`/logout` 吊销（2026-12-28 读取）
- [Claude Code 文档：Authentication](https://code.claude.com/docs/en/authentication) — `claude auth login` / `claude auth logout`、`claude setup-token`
- [Poixe 文档：Token Locked（403）](https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked)、[Poixe AI 模型列表](https://api.poixe.com/v1/models)（2026-12-28 查询 188 个 ID）、[poixe.com/pricing](https://poixe.com/pricing)
