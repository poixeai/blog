---
title: "Claude Code API Key 泄露了怎么办：先删 Key，再查这四处日志（2026）"
pubDatetime: 2026-12-26T06:20:00Z
modDatetime: 2026-12-26T06:20:00Z
description: "API Key 泄露首先是账单问题，其次才是安全问题。Anthropic、OpenAI、GitHub 和 Poixe AI 在 Key 泄露时会自动做什么（GitHub 密钥扫描、Poixe 的 403「Token locked」锁定），一分钟内去哪里吊销，值得看的四处日志，以及能把下次账单压住的按 Key 限额。"
tags: [api-key, security, claude-code, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-leaked-what-to-do-cover.png"
---

![Poixe 文档「令牌被锁定」页面：403 响应，message 为「Token locked due to a potential leak. Please generate a new token to continue.」](../../../assets/images/blog/claude-code-api-key-leaked-what-to-do-cover.png)

*Poixe 文档里的 403「令牌被锁定」：平台判定令牌有泄露风险时直接锁掉，不用等真的出现异常调用。截图：docs.poixe.com。*

`.env` 提交上去了。或者编程 Agent 把 Key 写进文件顺手 commit 了，或者你截图时把配置一起拍进去了。不管哪种，发现之后的第一小时是最便宜的一小时：账单跑在前面，安全审计在后面，而所有正经平台都有一个「立刻弄死它」的按钮，花的时间比读完这段还短。

很多人搞错的是顺序：先翻日志看有没有被盗用，确认完了才想到换 Key。应该反过来——先换。日志不会跑，但有些平台只保留三天。

## 哪些会自动处理，哪些不会

| 泄露位置 | 自动发生的事 | 还得你自己做的 |
| --- | --- | --- |
| 公开 GitHub 仓库里的 Anthropic Key | GitHub 密钥扫描通知 Anthropic，Anthropic 自动停用该 Key 并给你发邮件 | 删掉这把 Key（别重新启用），建新的、换上去、回看用量 |
| 公开 GitHub 仓库里的 OpenAI Key | GitHub 密钥扫描覆盖 OpenAI Key 格式，带推送保护与有效性检查 | 去 API Keys 页立刻轮换，删旧 Key，查花费 |
| Gist、CI 日志、聊天记录、截图、私有仓库、前端打包产物 | 什么都不会发生 | 今天之内自己吊销 |
| Poixe AI 的令牌 | 平台判定有泄露风险就直接锁：HTTP 403 `Token locked due to a potential leak`，令牌状态变 `compromised` | 新建令牌、替换、删掉被锁的，翻 3 天内的日志 |

[Anthropic 帮助中心](https://support.claude.com/en/articles/9767949-api-key-best-practices-keep-your-keys-safe-and-secure)（页面 2026 年 12 月 22 日更新）把和 GitHub 的合作写得很直白：GitHub 扫描公开仓库里的 Claude Key，通知 Anthropic，Anthropic **自动停用**暴露的 Key 并给账号发邮件。收到那封邮件后，官方建议是**删掉**这把 Key，而不是重新启用，然后新建一把、更新用它的应用。

GitHub 的[支持的密钥扫描规则表](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns)里，`anthropic_api_key` 和 `openai_api_key` 两行都开着推送保护和有效性检查。但有两个坑：公开仓库的扫描是自动且免费的，**私有仓库要开了 GitHub Secret Protection 才扫**；而合作方告警是直接发给厂商、不会进你仓库的告警列表——所以 Key 可能已经被停用，你在 GitHub 上却一条通知也没有。

## 第一步：先吊销，再调查

- **Anthropic：** 打开 `platform.claude.com/settings/keys`，点 Key 右边的三个点 → **Delete API key**。列表里找不到就去每个 Workspace 和其他 Console 组织里翻一遍。文档区分了 *Disable*（可撤销，能重新启用）和 *Delete*（永久）——确定泄露的 Key 直接删。
- **OpenAI：** `platform.openai.com/api-keys`，点 Key 旁边的垃圾桶。帮助中心说明已删除的 Key 无法再使用，依赖它的应用会停；怀疑泄露时官方措辞是「立刻去 API Keys 页轮换」。
- **Poixe：** `poixe.com/token` → 新建令牌 → 在应用里替换 → 删掉旧令牌。文档里[令牌被锁定](https://docs.poixe.com/cn/api-reference/introduction/errors/common/token-locked)写得很清楚：锁定只影响这一把令牌，账户、余额和其它令牌都正常。

## 第二步：看四处日志，不是一处

1. **Anthropic Console：** `platform.claude.com/logs` 的日志页和 Usage 页。官方建议定期看这两处，并给不同环境配不同的 Key，一把 Key 出事只对应一个用途。
2. **OpenAI 用量：** 核对各项目的花费，然后设一个开启硬性执行的月度花费上限。帮助中心的原话大意是：只发告警并不会挡住 API 流量。
3. **Poixe：** `poixe.com/log` **只保留最近 3 天**，滚动更新。每条有：时间、令牌名称、请求模型、实际处理模型、厂商、prompt/completion/缓存 token、理论消耗、实际花费、折扣系数、耗时、是否流式；详情里还有请求 ID 和来源 IP。用令牌名称筛一下，就能看出有没有你不认识的调用。超过 3 天的按令牌汇总，用**系统令牌**调系统接口（系统令牌不能调模型，API 令牌也调不了这个接口）：`GET https://sys.poixe.com/api/tokens?status=compromised`，返回 `key_mask`、`status`、`accessed_time` 和 `usage`（`used_cash`、`remain_cash`、`request_count`）。
4. **你自己的历史记录：** 泄露点通常在某个 commit、CI 日志、shell 历史或截图里。`git log -S "sk-" --all --oneline` 往往比任何扫描器都快就能定位到引入那行的那次提交。

![Anthropic 帮助中心「Anthropic's partnership with GitHub for API key protection」小节，列出扫描、通知、停用、邮件通知四步](../../../assets/images/blog/claude-code-api-key-leaked-what-to-do-2.png)

*Anthropic 自己对合作机制的描述，以及紧跟着的建议：被停用的 Key 要删掉，别重新启用。截图：support.claude.com。*

## 第三步：删掉 commit 不等于删掉 Key

改 commit、删分支，字符串仍然留在 Git 历史和每一个 clone、fork 里。GitHub 的扫描覆盖所有分支的完整历史，还包括 issue 和 PR 的文字，删掉最新那个 commit 一点用都没有。正确做法是先把 Key 当作已烧毁：吊销，再在公开仓库里用 `git filter-repo` 或 BFG 清理历史，然后加一道提交前的密钥扫描。Anthropic 的指南点名推荐 Gitleaks，并建议把密钥扫描放进 CI，让下一把 Key 永远进不了主分支。

## 第四步：让下一次泄露更便宜

| 控制手段 | 在哪有 |
| --- | --- |
| Key 过期时间 | OpenAI 项目 Key（过期后请求被拒）；Poixe 令牌的「过期时间」 |
| 按 Key 限额 | Poixe 的「授权额度 / Key 余额」，每把 Key 自己的美元预算 |
| 硬性花费上限 | OpenAI 组织、项目的月度花费上限 |
| 按 Key 限制模型 | Poixe 的「模型限制」，比如只开文本模型 |
| 按 Key 限速 | Poixe 的「速率限制」（每 N 秒最多 M 次） |
| IP 白名单 | OpenAI 的 IP allowlisting |
| 每个环境一把 Key，约 90 天轮换 | Anthropic 推荐的基本做法，放哪都成立 |

用 Poixe 的预算之前还有一个细节要清楚：请求同时受**账户余额**和 **Key 余额**约束。账户没钱了，Key 余额再足也会失败；反过来账户有钱但 Key 自己的额度用光，这把 Key 会被自动禁用。

## 说实话的边界

Poixe 的自动锁是防御性的——文档写明「即使该令牌没有任何异常调用」也可能被锁，所以「日志看着很干净」证明不了什么。日志窗口只有 3 天，第四天才发现的泄露，平台侧的请求级证据已经没了（按令牌汇总的数据还在令牌接口里）。而且没有任何平台会替你扫仓库，那是 GitHub 的事，或者你自己的事。

如果你本来就要把 Key 收拢到一处：截至 2026 年 12 月 26 日，Poixe AI 的 `/v1/models` 有 **188 个模型 ID**，按平台 **8.0 折**计费。Claude Code 指向 `https://api.poixe.com`（Anthropic Messages 协议，不带 `/v1`），Codex 和 OpenAI SDK 指向 `https://api.poixe.com/v1`，最低 $5 起充，每个令牌都能单独设预算、模型白名单和限速——这正是第四步的全部意义。

## 参考来源

- [Claude 帮助中心：API 密钥安全最佳实践](https://support.claude.com/en/articles/9767949-api-key-best-practices-keep-your-keys-safe-and-secure) — GitHub 合作、约 90 天轮换、按环境分 Key、Gitleaks
- [Claude 帮助中心：怀疑 API Key 已泄露怎么办](https://support.claude.com/en/articles/8384961-what-should-i-do-if-i-suspect-my-api-key-has-been-compromised) — `platform.claude.com/settings/keys` 删除路径、检查 Workspace 与组织
- [Claude 平台文档：Developer API keys](https://platform.claude.com/docs/en/manage-claude/api-keys) — Disable 可恢复、Delete 永久
- [OpenAI 帮助中心：API 密钥安全最佳实践](https://help.openai.com/en/articles/5112595-best-practices-for-api-key-safety) — 怀疑泄露立即轮换、硬性花费上限、IP 白名单
- [GitHub 文档：支持的密钥扫描规则](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns) — Anthropic 与 OpenAI 规则、推送保护、有效性检查、合作方告警
- [Poixe 文档：令牌被锁定（403）](https://docs.poixe.com/cn/api-reference/introduction/errors/common/token-locked)、[创建令牌](https://docs.poixe.com/cn/docs/dashboard/create-tokens)、[查看日志](https://docs.poixe.com/cn/docs/dashboard/logs) — 3 天保留、锁定机制、按令牌限额
- [Poixe 系统接口：令牌列表](https://docs.poixe.com/cn/api-reference/system-api/token/list) — `status=compromised`、`usage.used_cash`、`request_count`
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) — 2026 年 12 月 26 日 188 个 ID；[价格页](https://poixe.com/pricing)
