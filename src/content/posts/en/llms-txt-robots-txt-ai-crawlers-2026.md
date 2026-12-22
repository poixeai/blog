---
title: "llms.txt in 2026: what it does, what Google ignores, and the robots.txt rules for GPTBot, ClaudeBot and Google-Extended"
pubDatetime: 2026-12-22T15:25:00Z
modDatetime: 2026-12-22T15:25:00Z
description: "Google Cloud recommended llms.txt and Markdown copies in a post it then deleted; Google Search's own docs say it ignores llms.txt. Both can be true. Here is what the llms.txt spec actually says in v2.1, which robots.txt token controls which crawler (OAI-SearchBot, GPTBot, ClaudeBot, Claude-SearchBot, Google-Extended, CCBot), a copy-paste file that lets search in and keeps training out, and the traps: JavaScript shells, optional robots rules and 277 KB auto-generated indexes."
tags: [llms-txt, robots-txt, ai-crawlers, seo, gptbot]
draft: false
ogImage: "../../../assets/images/blog/llms-txt-ai-crawlers-2026-cover.png"
---

![The llms.txt specification page at llmstxt.org, version 2.1, published September 3, 2024 by Jeremy Howard](../../../assets/images/blog/llms-txt-ai-crawlers-2026-cover.png)

*llmstxt.org, the specification page, version 2.1 (screenshot, 22 December 2026).*

Two Google teams said opposite things about `llms.txt` within a week. On 15 December the Google Cloud blog told site owners to publish Markdown versions of their pages plus an `llms.txt`; the post was deleted on 21 December. Google Search's own documentation, updated in June 2026, says the opposite: you don't need AI text files or Markdown to appear in Search, and Google "ignores them".

Both statements can be true at once, because they are about different consumers. Here is what the file is, what it isn't, and how to control AI crawlers properly.

## What an llms.txt is

`llms.txt` is a proposal by Jeremy Howard, first published in September 2024 and now at [version 2.1](https://llmstxt.org/). The idea is a Markdown index at a site's root — or at any path, covering the pages under that path — that gives an agent a curated list of what matters, instead of making it guess from navigation, ads and JavaScript.

The conventional structure is a top-level heading with the site name, a blockquote summary, then `##` sections of links with one-line descriptions. The spec also suggests shipping a clean Markdown copy of pages an agent might need: for `/docs/page.html`, either `/docs/page.html.md` or `/docs/page.md`.

It is not a replacement for `robots.txt`. The spec is explicit about the split: `robots.txt` says what access is acceptable, `llms.txt` gives a curated overview. A `sitemap.xml` lists every page for search engines; an `llms.txt` is for machine readers that want the short version.

Adoption is real but uneven. The v2.1 page reports "thousands of sites" publishing one, documentation platforms generating them automatically, and Chrome's Lighthouse auditing sites for one as part of its agentic browsing checks. OpenAI publishes one for its developer docs, as do Anthropic and Google's Gemini API docs.

## Does it help you in Google Search? No.

Google's June 2026 documentation update is unambiguous, and Search Engine Land quoted it at the time:

> "You don't need to create new machine readable files, AI text files, markup, or Markdown to appear in Google Search (including its generative AI capabilities), as Google Search itself doesn't use them."
>
> "It's completely fine if you decide to create and maintain LLMS.txt files (or other similar files) for other services or systems that use these files. Doing so won't harm (nor help) your visibility or rankings in Google Search, as Google Search ignores them."

Even the deleted Google Cloud post admitted the evidence problem: "adoption is still early, and there's little public evidence yet that it changes how AI systems treat a site, but it costs almost nothing to publish."

So treat `llms.txt` as a documentation convenience for coding agents and doc tools — cheap, worth doing if you already ship Markdown docs — not as an SEO lever. Google's official advice for its generative AI features is unchanged: strong content, crawlable structure, and now the Search Console generative AI performance report.

## robots.txt: which token controls what

![OpenAI's "Overview of OpenAI Crawlers" documentation page showing the OAI-SearchBot row and robots.txt guidance](../../../assets/images/blog/llms-txt-ai-crawlers-2026-2.png)

*OpenAI's crawler documentation lists a separate token per job: search, training, user-triggered fetches (screenshot, 22 December 2026).*

This is the part that actually changes behaviour, and it is per-crawler. Each vendor documents separate tokens for search, training and user-triggered fetches.

| Token | Owner | What it is for | If you block it |
|---|---|---|---|
| `OAI-SearchBot` | OpenAI | Surfacing sites in ChatGPT search | Your site won't be shown in ChatGPT search answers (navigational links may still appear) |
| `GPTBot` | OpenAI | Crawling content for model training | Signals your content should not be used in training OpenAI models |
| `ChatGPT-User` | OpenAI | User-triggered fetches when someone asks ChatGPT or a GPT a question | User-initiated visits only; OpenAI notes robots.txt rules may not apply to these |
| `Claude-SearchBot` | Anthropic | Indexing for Claude search quality | Reduced visibility and accuracy in user search results |
| `ClaudeBot` | Anthropic | Collecting content that may feed model training | Signals your future material should be excluded from training datasets |
| `Claude-User` | Anthropic | Claude fetching a page on a user's behalf | Prevents Claude from retrieving your content for user queries |
| `Googlebot` | Google | Google Search, Images, Discover, News | You disappear from Google Search — the one you probably want to keep |
| `Google-Extended` | Google | Use of your content for training Gemini and other Google AI products | Does not affect your inclusion in Google Search |
| `CCBot` | Common Crawl | The public web corpus many open models train on | An indirect opt-out for a wide range of models |

Two notes from Google's crawler reference: the `User-agent` string in a request can be spoofed, so verify by IP range or reverse DNS if it matters; and Google intends to support a shared machine-readable training preference signal (`user-agent: __usage_ai-training`) in early 2027.

## A robots.txt that lets search in and keeps training out

```txt
# Search and answers — keep these allowed
User-agent: OAI-SearchBot
Allow: /
User-agent: Claude-SearchBot
Allow: /

# Training crawlers — keep these out
User-agent: GPTBot
Disallow: /
User-agent: ClaudeBot
Disallow: /
User-agent: Google-Extended
Disallow: /
User-agent: CCBot
Disallow: /
```

Leave `ChatGPT-User` out of the block list if you want AI assistants to read a page when a user pastes your URL. And check your edits against a live request, because `User-agent: *` rules still apply to anything you forget to name.

## Check what a crawler actually sees

Most of the failures Google Cloud described were never about files like `llms.txt` — they were about pages that render to nothing without JavaScript. The post's own debugging tip is the right one:

```bash
curl -s -H 'User-Agent: Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)' \
  https://your-domain.com/your-most-important-page | head -50
```

If the shell you get back is empty, fix rendering before you argue about Markdown. If it works, the same post's comparison is worth running: it used a template-heavy product page at about 150 KB of HTML versus roughly 2 KB of clean Markdown — their example, not a universal ratio.

## Where it goes wrong

1. **Denying `Google-Extended` by mistake.** It is a training control, separate from `Googlebot`. Blocking the first leaves Search untouched; blocking the second removes you from it.
2. **`robots.txt` is a request, not a firewall.** OpenAI says robots rules may not apply to `ChatGPT-User`; Anthropic says its bots honour robots.txt and won't bypass CAPTCHAs — both are voluntary statements. For hard blocking you need server-side rules.
3. **Auto-generated `llms.txt` files get fat.** We checked our own on 22 December 2026: the blog's `/llms.txt`, generated at build time with every post listed, is **277 KB** — fine as a machine index, poor as the "curated overview" the spec describes. `docs.poixe.com/llms.txt`, which links per-page Markdown files, is **7.9 KB**. If you publish one, keep the hand-written sections short.
4. **Expecting citation lift.** No vendor's answer engine has published docs saying it reads `llms.txt`, and Google says it ignores the file. Publish it for agents, not for rankings.
5. **Forgetting the sitemap.** Our robots file is one line of policy plus the sitemap pointer. `llms.txt` doesn't replace that.

## What we do at Poixe

Poixe AI ships Markdown-first documentation: `docs.poixe.com/llms.txt` lists the docs as `.md` links, and the blog generates its `llms.txt` at build time from the posts collection, newest first — 277 KB of it. It's the pattern the deleted post described, minus any claim that it lifts rankings. If you are building the answer side rather than the crawled side, one API key for OpenAI, Anthropic and Gemini-protocol models is what [Poixe AI](https://poixe.com/pricing) provides.

## Sources

- llmstxt.org, "The /llms.txt file, v2.1" (Jeremy Howard, first published 3 Sep 2024): https://llmstxt.org/
- Google Search Central, "Optimizing your website for generative AI features on Google Search" (updated 2 Dec 2026): https://developers.google.com/search/docs/appearance/ai-features
- Search Engine Land, "Google says llms.txt files won't harm or help your search rankings" (15 Jun 2026): https://searchengineland.com/google-says-llms-txt-files-wont-harm-or-help-your-search-rankings-480264
- Google Cloud Blog, "Is your website AI-crawler ready?" (15 Dec 2026, archived): https://web.archive.org/web/20261221010113/https://cloud.google.com/blog/products/networking/make-your-website-ai-crawler-ready-with-cloud-cdn
- OpenAI, "Overview of OpenAI Crawlers": https://platform.openai.com/docs/bots
- Anthropic, "Does Anthropic crawl data from the web, and how can site owners block the crawler?" https://support.claude.com/en/articles/8896518-does-anthropic-crawl-data-from-the-web
- Google for Developers, "List of Google's common crawlers and user agents": https://developers.google.com/crawling/docs/crawlers-fetchers/google-common-crawlers
- Common Crawl, "CCBot": https://commoncrawl.org/ccbot
- Poixe files measured 22 Dec 2026: https://poixeai.github.io/blog/llms.txt (277,595 bytes) · https://poixeai.github.io/blog/robots.txt · https://docs.poixe.com/llms.txt (7,930 bytes) · https://poixe.com/pricing
