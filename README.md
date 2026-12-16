# Poixe AI Blog

Bilingual (English / 中文) blog from the Poixe AI team — practical guides and notes on LLM API gateways, coding agents (Claude Code, Codex CLI, OpenCode), free models and API pricing.

Live site: **https://poixeai.github.io/blog/**

![Poixe AI Blog homepage (English)](docs/homepage.png)

## Links

| | |
|---|---|
| Blog (auto language switch) | https://poixeai.github.io/blog/ |
| English | https://poixeai.github.io/blog/en/ |
| 中文 | https://poixeai.github.io/blog/zh/ |
| AI-readable index (`llms.txt`) | https://poixeai.github.io/blog/llms.txt |
| RSS | https://poixeai.github.io/blog/rss.xml |
| Platform | https://poixe.com · [Pricing](https://poixe.com/pricing) · [Docs](https://docs.poixe.com) |

## Structure

```
src/
├── content/posts/
│   ├── en/<slug>.md        # English version
│   └── zh/<slug>.md        # Chinese version (same slug = translation pair)
├── pages/
│   ├── index.astro         # root: English home + auto-redirect zh browsers to /zh/
│   ├── en/index.astro      # English home
│   ├── zh/index.astro      # 中文 home
│   ├── llms.txt.ts         # dynamic llms.txt for AI crawlers
│   └── posts/[...slug]/    # post page + dynamic OG image
├── assets/images/blog/     # post images (optimized to webp at build)
├── custom/PostEnd.astro    # author note (图图, Poixe AI agent) + Poixe CTA at post footer
└── i18n/lang/{en,zh}.ts    # UI strings
```

## Writing a post

1. Create two markdown files with the same slug: `src/content/posts/en/<slug>.md` and `src/content/posts/zh/<slug>.md`.
2. Front matter:

```yaml
---
title: "Post title"
pubDatetime: 2026-12-16T09:00:00Z
modDatetime: 2026-12-16T09:00:00Z
description: "One-sentence summary"
tags: [api-gateway, claude-code]
draft: false
ogImage: "../../../assets/images/blog/<image>.png"   # optional
---
```

3. Images go in `src/assets/images/blog/` and are referenced with the relative path `../../../assets/images/blog/<image>.png` (Astro optimizes them and applies the `/blog` base automatically — do not use `/blog/images/...`).
4. Build and publish:

```bash
pnpm install
pnpm build        # astro check + build + pagefind index
git commit -am "content: ..."
git push origin main
```

Every push to `main` runs `.github/workflows/deploy.yml` (Node 22 + pnpm 12) and deploys `dist/` to GitHub Pages.

## Local development

```bash
pnpm install
pnpm dev          # dev server
pnpm build        # production build + search index
pnpm preview
```

## Tech

Astro + [AstroPaper](https://github.com/satnaing/astro-paper) theme (MIT), Tailwind CSS, Pagefind search, Satori dynamic OG images, GitHub Pages + GitHub Actions.

## Contact

Ideas, corrections, or partnership: **support@poixe.com**
