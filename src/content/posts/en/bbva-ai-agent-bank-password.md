---
title: "BBVA bars AI agents from your bank password on 24 February 2027 — HSBC says never, US banks send you the bill"
pubDatetime: 2026-12-27T10:15:00Z
modDatetime: 2026-12-27T10:15:00Z
description: "BBVA's new contract terms make bank passwords personal and non-transferable — AI agents and bots included — from 24 February 2027. HSBC blocks third-party agents outright, Wells Fargo and JPMorgan make customers liable. And why an agent should get an API key, not your login."
tags: [ai-agents, api-keys, security, policy]
draft: false
ogImage: "../../../assets/images/blog/bbva-ai-agent-bank-password-cover.jpg"
---

![The Next Web: BBVA will bar customers from giving AI agents their bank passwords](../../../assets/images/blog/bbva-ai-agent-bank-password-cover.jpg)

*The Next Web's 25 December story on the BBVA contract change. Image: The Next Web / Jakub Żerdzicki on Unsplash.*

If you have let an AI agent log into your bank for you, banks are now writing the rules about who pays when it goes wrong. BBVA is changing its customer contract to say that banking passwords are personal and non-transferable — and that this covers AI agents and bots, not just other people. The terms take effect on 24 February 2027.

The bank is sending the notice to customers now; Spanish outlet Europa Press, via Forbes España, saw it first. The Next Web reported the details on 25 December.

## What BBVA's new clause actually says

- Passwords are **"personal and non-transferable"**. Sharing one with an AI agent counts as a transfer.
- BBVA "will not be responsible for the decisions, actions, or errors" of outside AI agents, according to the notice.
- The bank says it cannot control or supervise those tools, and warns they can make mistakes or misread instructions.
- Customers who share their login anyway will be bound by whatever transactions follow.
- Customers have two months from the notice to cancel the contract if they disagree. Under the notice, no reply means acceptance.
- Spanish law generally caps a customer's loss at €50 when a lost or stolen payment tool is misused, unless there is fraud or gross negligence, which the bank has to prove. Whether that cap still applies to a password you handed to an agent is not settled — judges haven't ruled on it.

BBVA is not banning AI. It is pushing the risk onto the person who shares the login. The bank is also testing the technology itself: in July it announced its first payment initiated by an AI agent, made with Visa.

## HSBC: third-party agents are simply not allowed

HSBC went a step further on 16 December with a public statement titled "Keep your online banking safe – do not share login details with third-party agents":

> "HSBC does not permit third-party AI agents to access our customers' accounts or transact within our digital banking platforms."

The statement lists the activities it is protecting: payments, deposits, custody and contract execution, unrestricted fund transfers, changes to security controls, personal information and delegated authority. HSBC says any change to that position would only be considered "once the associated risks can be safely managed." It also tells customers never to share a one-time passcode or a Secure Key code with a third party — "including third-party AI agents."

![HSBC media release, 16 December 2026: do not share login details with third-party agents](../../../assets/images/blog/bbva-ai-agent-bank-password-2.jpg)

*HSBC's 16 December 2026 statement. Image: hsbc.com screenshot.*

## US banks moved the liability too

HSBC published its rule, but several US banks got there earlier. Reuters reported on 7 December that Wells Fargo and JPMorgan Chase have added clauses holding customers liable for losses caused by agents they authorise, and that Citi's update tells customers they remain responsible. California's Department of Financial Protection and Innovation is looking at whether the biggest US banks are unfairly passing on a liability that belongs to the bank or the AI provider. Its head, Rohit Chopra, told Reuters: "Other states are going to look at this too."

## So how should an agent reach your account?

The banks' own answer is that it should not use your password at all. Google and Anthropic read bank data through the fintech Plaid on a read-only basis, according to the Associated Press. Anthropic's Personal Finance beta lets Claude see US accounts but not move money. In a UK pilot reported by The Next Web, a Papa John's AI agent took bank payments through TrueLayer within limits the customer set, without ever seeing a login.

Security researcher Alex Stamos was blunter in November, calling the practice of giving AI agents your financial logins "totally insane".

## The lesson for anything you build on an API

The pattern is the same outside banking. An agent should hold a credential that is scoped, revocable and auditable — which is what an API key is and what a password is not.

- **One key per project.** If a key leaks, you revoke that key and nothing else. A leaked password opens the whole account.
- **Never store a user's password in an agent's prompt or memory.** That is the exact behaviour banks are now writing out of their contracts.
- **Read your spend, don't guess it.** On Poixe, usage comes back in cents from the billing endpoint, so you can set your own alert or hard stop in code instead of eyeballing a dashboard. A key you can meter is a key you can cap.
- **Rotate after an incident.** If a key has been pasted somewhere, treat it as burned — revoke, reissue, and note what it could reach.

If you are building on Poixe, the key stays inside your server or your `~/.bashrc`-style env var, never in a profile the model can read back: the base URL is `https://api.poixe.com/v1`, Anthropic-style traffic goes to `https://api.poixe.com` without the `/v1`, and a `/v1/models` call today returns 188 model IDs. None of that is a bank login, and that is the point.

Related reading: [Claude's Saved Logins beta puts the same question to Anthropic](/blog/posts/en/claude-saved-logins/), and if a key does leak, [what to do in the first ten minutes](/blog/posts/en/claude-code-api-key-leaked-what-to-do/).

## Sources

- The Next Web, "BBVA will bar customers from giving AI agents their bank passwords", 25 December 2026 — https://thenextweb.com/news/bbva-ai-agents-bank-passwords-contract-clause
- Forbes España / Europa Press on the BBVA contract notice — https://forbes.es/ultima-hora/1093960/bbva-incluye-una-clausula-en-sus-contratos-para-blindarse-frente-al-mal-uso-de-agentes-de-ia-por-sus-clientes/
- HSBC, "Keep your online banking safe – do not share login details with third-party agents", 16 December 2026 — https://www.hsbc.com/news-and-views/news/media-releases/2026/keep-your-online-banking-safe-do-not-share-login-details-with-third-party-agents
- Reuters via Kitco, on US bank clauses and the California DFPI review, 7 December 2026 — https://www.kitco.com/news/off-the-wire/2026-12-07/us-banks-face-pushback-efforts-shift-liability-ai-agents-consumers
- Associated Press via PBS NewsHour, on Plaid read-only access and Anthropic Personal Finance — https://www.pbs.org/newshour/economy/ai-can-help-manage-your-finances-banks-have-concerns
- Poixe API and model list, checked 27 December 2026 — https://api.poixe.com/v1/models · https://poixe.com/pricing
