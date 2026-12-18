---
title: "Sign in with Claude: Anthropic's 'Log in with Claude' button is now in beta (December 2026)"
pubDatetime: 2026-12-18T11:14:00Z
modDatetime: 2026-12-18T11:14:00Z
description: "On December 16, 2026 Anthropic put 'Sign in with Claude' into beta: Claude accounts become an OIDC login for plugins, apps and websites, with 22 plugins already supporting it. What the ID token carries, how developers register an OAuth app, and the Enterprise gotchas."
tags: [claude, oauth, news, developer-tools]
draft: false
ogImage: "../../../assets/images/blog/sign-in-with-claude-beta-cover.png"
---

![Grid of partner app logos from Anthropic's Sign in with Claude changelog](../../../assets/images/blog/sign-in-with-claude-beta-cover.png)

*Anthropic's changelog image for Sign in with Claude (December 16, 2026): the partner apps whose plugins accept a Claude account at sign-up. Source: claude.com/changelog/sign-in-with-claude-is-now-available.*

Anthropic quietly added a "Log in with Claude" button. On **December 16, 2026**, "Sign in with Claude" entered beta: Claude users can create an account or sign in to supported plugins, apps and websites with their Claude account instead of a new password.

The changelog lists 22 plugins that accept it at launch — Airtable, Apollo, Clerk, Consensus, Descript, Evernote, Harvest, HyperFrames, Lucid, monday.com, Netlify, Runway, Sentry, Supabase, Supermetrics, Vercel, vidIQ, Webflow, Wix, WordPress.com, Zapier and Zoho — with HubSpot and Plaud coming soon. It is available on Free, Pro, Max, Ultra and Team plans, and it is for **account creation and login only**: signing in does not lend your Claude plan, credits or usage to the app.

## How it works underneath: OIDC, not an API key

Claude acts as an OpenID Connect provider, and the flow is an OIDC authorization code flow with PKCE. Apps do not receive the user's Claude password or an Anthropic API key. From the developer docs:

- Discovery document: `https://identity.anthropic.com/users/.well-known/openid-configuration`, issuer `https://identity.anthropic.com/users`.
- Authorization endpoint `https://auth.claude.com/oauth/authorize`; token endpoint `https://auth.claude.com/v1/oauth/token`; signing keys at `https://identity.anthropic.com/users/jwks.json`.
- Scopes: `openid`, `email`, `profile`, `offline_access`. A new sign-in app starts with `openid`, `email` and `profile` turned on.
- ID tokens default to **ES256** (OpenID Connect's own default is RS256), and each ID token expires 10 minutes after issue. The access token lasts an hour but carries no profile — the ID token identifies the person.
- `sub` is **pairwise**: every app, including two apps you own, gets a different ID for the same account. The docs warn that each app therefore needs to be one production app for the life of the integration, or a user ends up with two accounts.

The claims worth checking: `email_verified` is either `true` or absent — never `false` — so treat an absent claim as unverified. `amr` says whether the person signed in with an emailed link/code (`otp`) or Google, Apple, Microsoft or SSO (`fed`). `prompt=login` and `max_age` do not force a fresh sign-in; `auth_time` is the only reliable proof of when the user last authenticated.

## What developers have to set up

From the Claude Platform docs and support article, the checklist is:

1. A Claude Console **organization** on the first-party API (`api.anthropic.com`). Organizations managed through a cloud provider cannot create the app. You need the **Admin** role.
2. In the Console's OAuth apps page, create an app and pick **Sign in with Claude for individuals** as what the app can do, accepting the Linked Identity Terms.
3. Pick a client type: a **confidential client** (client secret or a signed JWT from an identity provider like AWS, Google Cloud or Kubernetes) if you have a back end; a **public client** for a desktop, mobile or CLI app with no back end. A browser-only app should add a back end and use a confidential client — the token endpoint does not support CORS.
4. Add a sign-in button to your login page and exchange the returned code for an ID token.
5. Test with up to **10 test users**. A new app starts in testing; anyone else who tries gets `access_denied`.
6. Prove your domain with a DNS TXT record (can take up to 48 hours to resolve), then publish for review. Anthropic gives no fixed review time, but you can skip domain verification and review if your organization has invoiced billing or the app is limited to your own organization.

![Claude Help Center article: Let people sign in to your app with Claude](../../../assets/images/blog/sign-in-with-claude-beta-2.png)

*The help center overview: Claude is the OpenID provider, and the app gets a unique ID plus name and email — never chats, plan or billing. Source: support.claude.com, captured 2026-12-18.*

## What the app gets — and what it never sees

| The app receives | The app does not receive |
|---|---|
| A per-app user ID (`sub`), when and how the user last logged in (`auth_time`, `amr`) | Chats, projects, files or memory |
| Email address and verified flag (with `email` scope) | The user's Claude plan or credits |
| Full name (with `profile` scope) | Ability to call Claude on the user's behalf or bill the plan |

Emails can be Apple relay addresses on `privaterelay.appleid.com` or `private.icloud.com`, which may not deliver mail, so ask for a contact address. And this is **not** Linked billing — that is a separate Claude Platform feature for paying for Claude usage from a Console organization.

## The gotchas that will bite

- **Enterprise users are the messy edge.** They cannot sign up for an app while connecting it to Claude. Users who belong only to Claude Enterprise organizations that verified their email domain cannot approve any sign-in request, so every app should keep another login method.
- **Team admins cannot turn it off.** Owners cannot disable the feature or limit which apps members sign in to, and cannot see a list of those apps. SSO is not bypassed on the Claude side, but any SSO requirement on the third-party app lives in that app's admin settings.
- **Changing the homepage can lock everyone out temporarily.** A new homepage hostname limits sign-in to test users until Anthropic approves it. A hostname that contains or imitates `claude` or `anthropic` does the same, and a pending change unapproved for 14 days also leaves only test users able to sign in. Changing it back does not lift the limit.
- **You will not be notified about account changes.** Support says not to rely on Anthropic to tell you when someone unlinks an app or deletes a Claude account, and to give people who signed up with Claude a way to recover their account since they have no password with you. Users unlink apps at Settings → Account → "External apps you signed in to with Claude".

## If your product calls Claude through a relay

Sign in with Claude is a Claude Platform identity feature: the OAuth app lives in a Console organization and works regardless of how your product later calls Claude. If you call models through a relay such as Poixe AI — base URL `https://api.poixe.com`, billed at 8.0 折 of list prices, $5 minimum top-up, 185 models on 2026-12-18 — login still works, but Linked billing for your customers' Claude usage is tied to Claude Console organizations, not relay keys.

## Sources

- Claude changelog, Sign in to plugins with your Claude account (Dec 16, 2026, beta, plans, plugin list): https://claude.com/changelog/sign-in-with-claude-is-now-available
- Claude article, Let users sign up and connect to your plugin with their Claude account: https://claude.com/resources/articles/connect-plugins-with-claude-account
- Claude Platform docs, Let people sign in with Claude: https://platform.claude.com/docs/en/manage-claude/oauth-apps/sign-in-with-claude
- Claude Platform docs, Set up and publish your sign-in app: https://platform.claude.com/docs/en/manage-claude/oauth-apps/sign-in-with-claude-setup
- Claude Platform docs, Sign-in scopes, tokens, and claims: https://platform.claude.com/docs/en/manage-claude/oauth-apps/sign-in-with-claude-scopes-tokens-and-claims
- Claude Help Center, Let people sign in to your app with Claude: https://support.claude.com/en/articles/19079180-let-people-sign-in-to-your-app-with-claude
- Claude Help Center, Use your Claude account to sign in to other apps: https://support.claude.com/en/articles/19079089-use-your-claude-account-to-sign-in-to-other-apps
- Claude Help Center, Sign in to other apps with Claude on Team and Enterprise plans: https://support.claude.com/en/articles/19079163-sign-in-to-other-apps-with-claude-on-team-and-enterprise-plans
- Poixe AI models and pricing: https://poixe.com/pricing
