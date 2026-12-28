---
title: "AI-Assisted Hackers Drained 50+ Chinese Payment Firms' Bank Links — With Valid Signatures"
pubDatetime: 2026-12-28T10:30:00Z
modDatetime: 2026-12-28T10:30:00Z
description: "A December 24 wave hit 50+ third-party payment firms' 银企直联 bank links in China. The signatures checked out; the payment intent did not. What the AI actually did, what it didn't, and what security teams should check."
tags: [ai-security, ai-hacking, erp, fintech]
draft: false
ogImage: "../../../assets/images/blog/china-ai-hacker-bank-erp-attack-cover.png"
---

![Yicai headline: 50余家支付机构遭AI攻击，金蝶、用友紧急发出风险提示](../../../assets/images/blog/china-ai-hacker-bank-erp-attack-cover.png)

*Yicai (第一财经), 2026-12-28: "50+ payment firms hit by AI attack; Kingdee and Yonyou issue urgent risk notices." Screenshot.*

## The short version

From the night of **December 24**, attackers used AI tooling to break into corporate finance systems and push fraudulent payment instructions through **银企直联** — the direct link between a company's ERP and its bank — according to Caixin, Daily Economic News, Yicai, Jiemian and Caijing.

What makes this case different from an ordinary banking fraud: **the bank's signature check passed.** The attackers didn't crack cryptography. They took over the system that legally holds the company's digital certificate, and let the company's own "electronic seal" authorize the transfer.

Numbers for December 28: Caixin reported **50+ third-party payment firms** affected, with one company losing "大几百万元" (several million yuan). Caijing quoted sources saying losses at the broken Kingdee↔bank link **exceeded 10 million yuan**. Jiemian, citing payment-industry sources, said the count was closer to **about ten firms**.

## Timeline

| Date (CST) | Event |
| --- | --- |
| Dec 11 / Dec 18 | Kingdee ships two critical security advisories for privately deployed V6.2–V9.2, per 360 (via Yicai) |
| Dec 24 night | Latest attack wave |
| Dec 24–25 | Yonyou then Kingdee warn customers to enable bank-side secondary confirmation |
| Dec 25 | Kingdee issues 《关于进一步加强资金支付安全措施的紧急通知》 (urgent payment-security notice) |
| Dec 26, 18:56 | Caixin breaks the story |
| Dec 27 | Multiple payment firms confirm to NBD they were attacked |
| Dec 28 | Yicai, Caijing, Jiemian follow up; China's cybersecurity stocks (天融信, 麒麟信安, 永信至诚, 纬德信息) rally |

## Just enough: 银企直联 is bypassing manual bank approval

Banks' normal path is: a finance staffer logs into online banking, keys in a payee and amount, and a second person reviews it with a USB token.

银企直联 ("bank–enterprise direct link") removes both steps. The company approves payment inside its own ERP/OA, a **front-end machine (前置机)** converts the instruction, signs it, encrypts it, and sends it to the bank. The bank verifies the signature and moves the money without a human in between.

So the weak point is not the bank. As one security expert quoted by Yicai put it: **"A valid signature is not the same as a real intent."** (签名有效不等于意愿真实)

The pattern reported by Jiemian's banking source: test the pipeline at night with small transactions, then during the day hide fraudulent transfers inside normal documents **while staying under the account's limit**. Caijing's source added that some attackers may have gone straight at the front-end machine in the server room, skipping ERP/OA entirely.

![Jiemian headline: 银企直联安全风波发酵](../../../assets/images/blog/china-ai-hacker-bank-erp-attack-2.png)

*Jiemian (界面新闻), 2026-12-28. Source of the photo: 界面图库 (Jiemian image library).*

## Who says what

| Claim | Figure | Source |
| --- | --- | --- |
| Payment firms affected | 50+ | Caixin (Dec 26) |
| Same count, other source | ~10, Beijing/Shanghai/Guangzhou | Jiemian (Dec 28) |
| Single company loss | several million yuan | Caixin |
| Total loss at the Kingdee↔bank link | > 10 million yuan | Caijing, citing multiple sources |
| Larger customers' losses | several million to tens of millions yuan | Kingdee insider via Yicai (unconfirmed) |
| Companies on the attacker's target list | hundreds | 360, via Yicai |
| Attack tasks aimed at "payout" | ~67% | 360, via Yicai |
| Fastest observed chain, recon to settlement | under 10 hours | 360, via Yicai |

None of these numbers has been confirmed by Kingdee, Yonyou or a regulator. Kingdee and Yonyou did not respond to reporters; Kingdee and a bank did not confirm the loss figure to Caijing. Huifu Tianxia (汇付天下) **denied** involvement and any customer loss; Lakala had not commented.

## What the AI actually did

Don't imagine autonomous agents emptying bank accounts. Qi An Xin's Li Jihui told Yicai and NBD this was a **"human–machine collaboration"**: AI helped with high-frequency adaptive scanning for exposed ERP/OA and middleware, vulnerability analysis, malicious code and attack-script generation, and polymorphic variants that are harder for static detection. But triggering the chain, confirming the environment and moving money still involved human decisions.

The 360 tracing report cited by Yicai sketches what the tooling looks like: an attack platform built on the open-source AI pentest framework **ARTEX**, bundling **220,000+ CVE records, nearly 12,000 PoCs and 200+ skill modules**, wired to a private LLM API and splitting work across multiple agents. 360 also flagged exposures like an exposed serialization RCE, publicly reachable bank-link and database ports, weak passwords, stale outsourced ops accounts and hardcoded cloud/payment keys.

Li also gave a useful test for "was it really AI?": look for **machine-behaviour fingerprints** — high-frequency polymorphic payloads with random logic, millisecond concurrent scanning with adaptive path changes, LLM-generated phishing variants. If a model merely helped write a script, the traces look like ordinary attacks.

## The global backdrop

| When | What |
| --- | --- |
| Sep–Oct 2026 | 16 Korean financial institutions leaked ~100,000 customer records; investigation pointed to ARTEX |
| Nov 2026 | France's Crédit Mutuel Arkéa; preliminary estimate ~€100M, Paris prosecutors later cited €220M |
| Dec 21, 2026 | Hong Kong's SFC says licensed brokers reported suspected intrusions to internet trading systems |
| Nov 2026 | The Fed's financial stability report ranked AI-related risk — including AI-enabled cyberattacks — as the top risk |
| Dec 16, 2026 | Fed Vice Chair Michelle Bowman calls countering AI-amplified attacks the top supervisory priority |

## If you run (or audit) a bank link

Kingdee's December 25 notice, plus the experts' advice, comes down to a short checklist:

- **Bank-side secondary confirmation first.** A limit set only inside the ERP is not a control; it has to be enforced by the bank.
- **Payee whitelist, single/per-day amount caps, max daily count.**
- **Time window:** disable direct-link payments at night, on weekends and on holidays.
- **Notifications to at least two people**, one of whom is the finance lead.
- **Delayed settlement for large or non-whitelisted payments**, plus daily reconciliation and an immediate call to the bank to stop payment.
- **Don't let one identity both operate and approve.** No unattended 7×24 auto-signing while certificates are stale.
- **Callback to AI agents:** if you deploy agents, don't hand them business-operation and payment permissions in the same token. On suspected compromise, isolate the network, revoke sessions, rotate API keys and pause unattended signing.

That last bullet is the uncomfortable part for anyone who has been busy automating finance workflows this year: a legitimate token, a legitimate certificate and a valid signature can all be real while the business logic underneath has been rewritten.

If your team is using models to triage logs, summarize alert triage or draft incident reports, the cheap habit that matters here is **least privilege in front of the model**. Poixe exposes 188 models (checked 2026-12-28) behind one OpenAI-compatible endpoint at `https://api.poixe.com/v1`; pricing is on [poixe.com/pricing](https://poixe.com/pricing).

## Sources

- [财新：黑客借助AI攻击多家银企直联支付账户 有企业被盗划数百万元](https://finance.caixin.com/2026-12-26/102519369.html) (Caixin, Dec 26)
- [第一财经：50余家支付机构遭AI攻击，金蝶、用友紧急发出风险提示](https://www.yicai.com/news/103509435.html) (Yicai, Dec 28)
- [每日经济新闻：多家支付机构银企直联端口遭入侵？有机构回应：近期确实受到攻击](https://www.nbd.com.cn/articles/2026-12-27/4688388.html) (NBD, Dec 27)
- [界面新闻：银企直联安全风波发酵：涉及支付机构覆盖北上广等地，银行“逐户通知、逐户排查”](https://www.jiemian.com/article/15495588.html) (Jiemian, Dec 28)
- [财经：黑客伪造支付指令，银企直联支付风险暴露](https://finance.sina.cn/bank/yhgd/2026-12-28/detail-inkfrzyi4647586.d.html) (Caijing via Sina Finance, Dec 28)
