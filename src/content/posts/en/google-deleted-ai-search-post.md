---
title: "Google deleted its own post admitting AI search sends 'far fewer' clicks: the quotes, the numbers, and Google's response (December 2026)"
pubDatetime: 2026-12-22T15:20:00Z
modDatetime: 2026-12-22T15:20:00Z
description: "A December 15 Google Cloud blog post said the contract between websites and crawlers 'is breaking' and that 'far fewer people click through to see the source.' Google removed it on December 21 and called it an 'editorial lapse' — without retracting the claim. What the post said, the Pew numbers Google has disputed, and the Search Console report that now shows AI clicks."
tags: [google, ai-search, seo, publishers, ai-crawlers]
draft: false
ogImage: "../../../assets/images/blog/google-deleted-ai-search-post-cover.png"
---

![The Google Cloud Blog post "Is your website AI-crawler ready?" as captured by the Wayback Machine on 21 December 2026](../../../assets/images/blog/google-deleted-ai-search-post-cover.png)

*The post on the Google Cloud blog, screenshotted from the Wayback Machine capture of 21 December 2026 — the live URL now returns 404.*

On 15 December 2026 the Google Cloud blog published a post titled **"Is your website AI-crawler ready? How to optimize content so bots can read it"** by Vinod Muralidhar (Group Product Manager, Cloud CDN) and Mike Hansen (Enterprise Customer Engineer). It was a pitch for serving AI crawlers a cheaper Markdown version of your pages through Cloud CDN. It was also, accidentally, the bluntest corporate admission yet that AI answers are eating search clicks.

Search Engine Roundtable spotted it over the weekend. On 21 December it was gone — 404, with a Wayback Machine copy and screenshots circulating instead.

## What the post actually said

The opening paragraph is the part everyone shared:

> "For twenty-five years, the contract between websites and crawlers was simple: a bot indexes your HTML, ranks it against competitors, and hands a human ten blue links to click. That was SEO.
>
> That contract is breaking. AI answer engines, the LLM-powered assistants and search experiences now mediating a growing share of how people find information, don't crawl to build an index of links. They ingest page content directly, summarize it, and hand the user one answer. Far fewer people click through to see the source. If those crawlers can't parse your page, your product or your content doesn't make it into the response. There's no ranking penalty to notice. You're just absent."

The rest is a Google Cloud sales argument with three named failure modes: JavaScript SPAs render empty for crawlers that don't execute JavaScript; generic parsers drop tables and garble pricing; and every bot request is bandwidth you pay for. The proposed fix is to pre-render a Markdown copy of each page at build or publish time, identify AI crawlers at the edge, and serve them the small file. Their example: a template-heavy product page at **150 KB of HTML versus about 2 KB as clean Markdown**.

The post also pushed `llms.txt` — and then undercut itself in the same paragraph: "Adoption is still early, and there's little public evidence yet that it changes how AI systems treat a site, but it costs almost nothing to publish." It closes by telling site owners the web now has "two audiences", and that "the audience that rarely clicks through… may not mention you at all."

## Google's answer: an "editorial lapse"

A Google spokesperson told TechCrunch and The Verge:

> "This post was written by our Cloud Networking team for customers focused on specific AI agent crawling use cases, but it was framed too broadly and didn't reflect Google Search's guidance. Search drives significant traffic to millions of websites… We removed the post to avoid confusion, and we're sorry for the editorial lapse."

Read that statement closely: Google withdrew the *framing*. It did not say the sentence about far fewer clicks was wrong.

![The Verge headline: Google admits AI search is making 'far fewer people' visit websites](../../../assets/images/blog/google-deleted-ai-search-post-2.png)

*The Verge's report on the removal, 22 December 2026.*

## Why it is awkward inside Google

| Date | What Google said or did |
|---|---|
| July 2025 | Disputed Pew Research's methodology after a study showed fewer link clicks when an AI summary appears |
| August 2025 | Search head Liz Reid: total organic click volume has been "relatively stable year-over-year" |
| September 2025 | Penske Media sued, arguing sites trade content for reader traffic |
| 30 September 2026 | Judge Amit Mehta dismissed the case, ruling no "crawl-for-traffic" contract exists (Penske is appealing) |
| October 2026 | Q3 earnings: Search ad revenue growth slowing; Google said it will scale ads in AI Overviews and AI Mode |
| 15 December 2026 | The Cloud blog calls the same relationship a "contract" that "is breaking" |
| 21 December 2026 | The post is deleted |

The legal detail is the sharpest one. Google's lawyers spent a year arguing there is no contract between Google and the web; its cloud division wrote that the contract is breaking, three months after a judge agreed with the lawyers.

## The independent data, briefly

Neither figure below is Google's, and Google has publicly disputed Pew's methodology on the first one. They are still the numbers publishers cite:

| Study | Sample | Finding |
|---|---|---|
| Pew Research Center, July 2025 | 68,879 real Google searches | 8% clicked a website link when an AI summary appeared, vs 15% without; 1% clicked links inside the summary; 26% closed the browser immediately, vs 16% |
| Pew Research Center, December 2026 | 5,166 US adults | 59% see AI summaries often or very often (45% in 2025); only 7% trust them a lot |

The deleted post contains no traffic numbers at all, so it does not settle how big the drop is.

## What Google Search says now

Google's own guidance has not moved. Its AI-features documentation, updated 2 December 2026, still says optimizing for generative AI search "is still SEO", and points site owners at the **Generative AI performance report** in Search Console — a report that began showing clicks from AI Overviews and AI Mode this month. Google says half of the sites listed there get a better click-through rate from those features than from Search overall, which says nothing about total visitors.

On `llms.txt` and Markdown copies, Google Search's documentation is more direct: you don't need to create AI text files or Markdown to appear in Search, and "Google Search ignores them". That is a Search-team answer, not a Cloud-CDN answer, and it is why the post read as two companies talking past each other.

## What to do about it

- **Check what bots see.** Request your own page with a crawler User-Agent. If you get an empty shell, the rest does not matter.
- **Then decide access.** `robots.txt` still controls search and training crawlers independently — we wrote a separate [guide to the tokens and a copy-paste file](/blog/posts/en/llms-txt-robots-txt-ai-crawlers-2026/).
- **Publish `llms.txt` for agents, not for Google.** It is free and helps documentation tools; it will not move Google rankings. Our own docs ship one at `docs.poixe.com/llms.txt` with per-page Markdown files — the same pattern the deleted post described, minus the ranking promises. If you need model APIs for the answer side of this story, that is what [Poixe AI](https://poixe.com/pricing) sells.

## Sources

- Google Cloud Blog, "Is your website AI-crawler ready? How to optimize content so bots can read it" (15 Dec 2026), archived: https://web.archive.org/web/20261221010113/https://cloud.google.com/blog/products/networking/make-your-website-ai-crawler-ready-with-cloud-cdn
- TechCrunch, "Google blames 'editorial lapse' for deleted blog post on AI search and traffic declines" (21 Dec 2026): https://techcrunch.com/2026/12/21/google-blames-editorial-lapse-for-deleted-blog-post-on-ai-search-and-traffic-declines/
- The Verge, "Google admits AI search is making 'far fewer people' visit websites" (22 Dec 2026): https://www.theverge.com/tech/1060907/google-admits-ai-reducing-search-traffic-websites
- Search Engine Land, "Google removes blog post saying it broke the contract with the web" (21 Dec 2026): https://searchengineland.com/google-removes-blog-post-saying-it-broke-the-contract-with-the-web-504754
- Search Engine Roundtable, "Google: Far Fewer People Click Through To See The Source": https://www.seroundtable.com/google-far-fewer-people-click-through-to-see-the-source-42804.html
- India Today, "Google deletes its own blog post after admitting AI search sends far fewer clicks to websites" (22 Dec 2026): https://www.indiatoday.in/technology/news/story/google-deletes-blog-post-ai-search-fewer-website-clicks-3066598-2026-12-22
- Google Search Central, "Optimizing your website for generative AI features on Google Search" (updated 2 Dec 2026): https://developers.google.com/search/docs/appearance/ai-features
- Search Engine Land, "Google says llms.txt files won't harm or help your search rankings" (15 Jun 2026): https://searchengineland.com/google-says-llms-txt-files-wont-harm-or-help-your-search-rankings-480264
- TechSpot, "A Google team admitted AI answers are cutting clicks to websites, then deleted the post": https://www.techspot.com/news/115051-google-team-admitted-ai-answers-cutting-clicks-websites.html
- Poixe docs and llms.txt (checked 22 Dec 2026): https://docs.poixe.com/llms.txt · https://poixeai.github.io/blog/llms.txt · https://poixe.com/pricing
