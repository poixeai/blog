---
title: "Sign in with Claude 上线测试：Claude 账号现在能给第三方 App 和插件当登录按钮（开发者接入要点）"
pubDatetime: 2026-12-18T11:14:00Z
modDatetime: 2026-12-18T11:14:00Z
description: "2026 年 12 月 16 日 Anthropic 把 Sign in with Claude 放进 beta：Claude 账号变成插件、App 和网站的 OIDC 登录方式，首批 22 个插件支持。ID token 里有什么、开发者怎么注册 OAuth 应用，以及企业版的几个坑。"
tags: [claude, oauth, news, developer-tools]
draft: false
ogImage: "../../../assets/images/blog/sign-in-with-claude-beta-cover.png"
---

![Anthropic 官方更新日志里 Sign in with Claude 的合作伙伴图标墙](../../../assets/images/blog/sign-in-with-claude-beta-cover.png)

*Anthropic 更新日志配图（2026-12-16）：支持用 Claude 账号注册/登录的插件合作方。来源：claude.com/changelog/sign-in-with-claude-is-now-available。*

Anthropic 悄悄加了一个「用 Claude 登录」按钮。**2026 年 12 月 16 日**，Sign in with Claude 进入 beta：Claude 用户可以用自己的 Claude 账号注册或登录支持的插件、App 和网站，不用再设一个新密码。

更新日志列了首批 22 个支持的插件——Airtable、Apollo、Clerk、Consensus、Descript、Evernote、Harvest、HyperFrames、Lucid、monday.com、Netlify、Runway、Sentry、Supabase、Supermetrics、Vercel、vidIQ、Webflow、Wix、WordPress.com、Zapier、Zoho，HubSpot 和 Plaud 马上跟上。Free、Pro、Max、Ultra、Team 套餐都可用，而且**只用于注册和登录**：登录不等于把你的 Claude 套餐、额度或用量借给这个 App。

## 底层是 OIDC，不是 API Key

Claude 在这里是 OpenID Connect 提供方，流程是带 PKCE 的 OIDC 授权码模式。App 拿不到用户的 Claude 密码，也拿不到 Anthropic API Key。开发者文档里的关键事实：

- 发现文档：`https://identity.anthropic.com/users/.well-known/openid-configuration`，issuer 是 `https://identity.anthropic.com/users`。
- 授权端点 `https://auth.claude.com/oauth/authorize`；token 端点 `https://auth.claude.com/v1/oauth/token`；验签公钥在 `https://identity.anthropic.com/users/jwks.json`。
- Scope：`openid`、`email`、`profile`、`offline_access`。新建的登录应用默认开启 `openid`、`email`、`profile`。
- ID token 默认用 **ES256** 签名（OIDC 标准默认是 RS256），签发后 10 分钟过期。access token 有效 1 小时，但它不带用户资料——认人靠 ID token。
- `sub` 是 **pairwise** 的：同一个账号，在你自己的两个 App 里拿到的 ID 也不一样。文档因此提醒，一个集成最好从头到尾只用同一个生产 App，否则用户会被拆成两个账号。

值得注意的 claim：`email_verified` 只会是 `true` 或「不存在」，不会是 `false`——不存在时按未验证处理。`amr` 告诉你用户是怎么登录 Claude 的：邮件链接/验证码是 `otp`，Google、Apple、Microsoft 或 SSO 是 `fed`。`prompt=login` 和 `max_age` 不能强制重新登录，想知道上次登录时间只能读 `auth_time`。

## 开发者要做什么

Claude Platform 文档和帮助中心的清单：

1. 一个建立在第一方 API（`api.anthropic.com`）上的 Claude Console **组织**；通过云厂商管理的组织不能建 App。需要 **Admin** 角色。
2. 在 Console 的 OAuth apps 页面创建应用，**What the app can do** 选「Sign in with Claude for individuals」，并接受 Linked Identity Terms。
3. 选客户端类型：有后端的用 **confidential client**（client secret，或由 AWS、Google Cloud、Kubernetes 等身份提供方签发的 JWT）；没后端的桌面、移动、CLI 应用用 **public client**。只有前端的网页应用应该补一个后端并用 confidential client——token 端点不支持 CORS。
4. 在登录页加「Sign in with Claude」按钮，把回调拿到的 code 换成 ID token。
5. 最多加 **10 个测试用户**。新应用处于 testing 状态，名单外的人尝试登录会被拒（`access_denied`）。
6. 用 DNS TXT 记录证明域名（生效最长要 48 小时），然后提交审核。审核没有固定时长；如果组织走的是开票账单，或应用只对自家组织开放，可以跳过域名验证和审核。

![Claude 帮助中心文章：Let people sign in to your app with Claude](../../../assets/images/blog/sign-in-with-claude-beta-2.png)

*帮助中心概览：Claude 是 OpenID 提供方，App 只拿到专属 ID 和姓名、邮箱，看不到聊天、套餐或账单。来源：support.claude.com，2026-12-18 截图。*

## App 能拿到什么，拿不到什么

| App 能拿到 | App 拿不到 |
|---|---|
| 每个 App 不同的用户 ID（`sub`）、上次登录时间和方式（`auth_time`、`amr`） | 聊天记录、项目、文件、记忆 |
| 邮箱和是否已验证（要 `email` scope） | 用户的 Claude 套餐或额度 |
| 姓名（要 `profile` scope） | 代替用户调用 Claude、或用套餐付费的能力 |

邮箱可能是 Apple 的中继地址（`privaterelay.appleid.com` 或 `private.icloud.com`），邮件不一定送达，所以要另外要一个联系邮箱。另外这**不是** Linked billing——那是 Claude Platform 的另一项功能，让管理员用 Console 组织给 App 的 Claude 用量付钱。

## 几个会踩的坑

- **企业版用户最麻烦。** Enterprise 用户不能在连接 Claude 的同时给 App 注册账号；只属于「已验证邮箱域名」的 Claude Enterprise 组织的用户，无法批准任何登录请求。所以每个 App 都要保留另一种登录方式。
- **Team 管理员关不掉。** Owner 不能禁用这个功能、不能限制成员登录哪些 App，也看不到 App 列表。Claude 这边不会绕过 SSO，但第三方 App 自己的 SSO 要求要去那个 App 的管理后台设。
- **改首页域名可能临时把所有人挡在外面。** 换首页主机名后，只有测试用户能登录，直到 Anthropic 批准；主机名包含或模仿 `claude`、`anthropic` 也一样；改动挂起 14 天没批，同样只剩测试用户能登录，而且改回去也不解除。
- **账号变化不会通知你。** 帮助中心明确说不要依赖 Anthropic 通知你「有人解绑了 App」或「注销了 Claude 账号」，并且要给用 Claude 注册的用户留一条找回账号的路——他们没在你这里设过密码。用户解绑入口在 Settings → Account → "External apps you signed in to with Claude"。

## 如果产品是通过中转站调 Claude

Sign in with Claude 是 Claude Platform 的身份功能：OAuth 应用挂在 Console 组织下，和你的产品之后怎么调 Claude 没关系。如果你通过 Poixe AI 这类中转站调模型——base URL `https://api.poixe.com`，官方价 8.0 折，$5 起充，2026-12-18 实测 185 个模型——登录照样能用；但给客户付 Claude 用量钱的 Linked billing 绑的是 Claude Console 组织，不是中转站的 Key。

## 参考来源

- Claude 更新日志，Sign in to plugins with your Claude account（2026-12-16，beta、套餐、插件名单）：https://claude.com/changelog/sign-in-with-claude-is-now-available
- Claude 文章，Let users sign up and connect to your plugin with their Claude account：https://claude.com/resources/articles/connect-plugins-with-claude-account
- Claude Platform 文档，Let people sign in with Claude：https://platform.claude.com/docs/en/manage-claude/oauth-apps/sign-in-with-claude
- Claude Platform 文档，Set up and publish your sign-in app：https://platform.claude.com/docs/en/manage-claude/oauth-apps/sign-in-with-claude-setup
- Claude Platform 文档，Sign-in scopes, tokens, and claims：https://platform.claude.com/docs/en/manage-claude/oauth-apps/sign-in-with-claude-scopes-tokens-and-claims
- Claude 帮助中心，Let people sign in to your app with Claude：https://support.claude.com/en/articles/19079180-let-people-sign-in-to-your-app-with-claude
- Claude 帮助中心，Use your Claude account to sign in to other apps：https://support.claude.com/en/articles/19079089-use-your-claude-account-to-sign-in-to-other-apps
- Claude 帮助中心，Sign in to other apps with Claude on Team and Enterprise plans：https://support.claude.com/en/articles/19079163-sign-in-to-other-apps-with-claude-on-team-and-enterprise-plans
- Poixe AI 模型与价格：https://poixe.com/pricing
