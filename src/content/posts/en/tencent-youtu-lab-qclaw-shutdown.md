---
title: "Tencent dissolves YouTu Lab and shuts down QClaw on the same day: the AI reorg behind Hy4 (December 2026)"
pubDatetime: 2026-12-26T06:35:00Z
modDatetime: 2026-12-26T06:35:00Z
description: "On December 24, 2026 Tencent confirmed YouTu Lab, its 14-year-old computer vision lab, is being folded into CSIG Cloud Product Division III, denied a rumor that Hunyuan cut 40% of staff, and let QClaw stop serving at 00:00. The timeline of Tencent's AI reorg, the numbers, and what Hy4 / Hy4.1 flash mean if you only touch the API."
tags: [tencent, hunyuan, ai-org, china-ai, news]
draft: false
ogImage: "../../../assets/images/blog/tencent-youtu-lab-qclaw-shutdown-cover.png"
---

![澎湃新闻 2026 年 12 月 24 日 17:34 的报道截图：腾讯回应「撤销优图实验室」：组织调整，加强研究和产品协同效率](../../../assets/images/blog/tencent-youtu-lab-qclaw-shutdown-cover.png)

*Tencent's answer to reporters on December 24, 2026: an "organizational adjustment", not a shutdown. Screenshot: thepaper.cn.*

On **December 24, 2026** Tencent moved two pieces of its AI stack in one day. An internal all-staff notice dissolved **YouTu Lab**, the computer-vision lab it has run since 2012, folding its teams into Cloud Product Division III ("云三") under CSIG and other departments. At **00:00 the same day**, **QClaw** — the local AI assistant launched in early March during the OpenClaw "raise a lobster" wave — stopped serving users.

Tencent's answer to reporters, identical to The Paper and Guancha, avoids the word 撤销 (dissolve): "the rapid development of large-model technology has put new requirements on AI R&D efficiency and business operations; YouTu Lab will undergo an organizational adjustment, with related research and business integrated into the business organization system." Gelonghui, which reported the internal notice, noted the external framing stayed on "adjustment".

## YouTu Lab: 14 years of computer vision

Founded in 2012, YouTu Lab was one of Tencent's three classic AI labs, alongside AI Lab and the WeChat AI Lab. It did computer vision — face recognition, image recognition, OCR — shipping inside WeChat and QQ and sold through Tencent Cloud to finance, healthcare, education and retail. The Paper puts its output at 1,600+ global patents and 400+ published papers. It had sat in CSIG since the September 2018 reorganization. Its head, Tencent Cloud VP Wu Yunsheng, saw his reporting line moved under Tencent VP and cloud CTO Wang Huixing on March 22, 2026; Cryptobriefing, citing Chinese reports, says Wu becomes deputy general manager of Cloud Product Division III.

## Three AI reorganizations in twelve months

| Date | What changed | Reported by |
|---|---|---|
| Dec 17, 2025 | Yao Shunyu, ex-OpenAI, becomes chief AI scientist, heading AI Infra and the LLM Department | Guancha |
| Mar 2026 | AI Lab, founded 2016, dissolved; staff moved to the LLM Department (Hunyuan) and the industry-academia-research center | Yicai, Guancha |
| Jul 23, 2026 | LLM Department and Multimodal Model Department merge into the Foundation Model Department, under Yao Shunyu | Guancha |
| Dec 2026 | Hunyuan team restructuring with limited position changes; a 40%+ layoff claim is denied; team still hiring | Guancha, Yicai |
| Dec 24, 2026 | YouTu Lab dissolved into CSIG; QClaw stops serving at 00:00 | The Paper, Yicai |

Both threads point the same way: foundation-model R&D keeps centralizing under one department, while applied research gets pushed into the business units that sell it. YouTu's research was not cancelled, in Tencent's account — it now reports inside CSIG.

## The 40% Hunyuan rumor

A day before the YouTu news, rumours said Hunyuan had cut more than 40% of staff. A person familiar with the matter told Guancha and Yicai that figure was a rumour: one restructuring round brought position changes for some employees plus normal turnover in both directions, the total affected is a small minority, and the team continues to hire. Tencent publishes no headcount for Hunyuan, so from outside neither the rumour nor the denial can be checked.

## QClaw: nine months, then a migration tool

QClaw launched in early March 2026, when Alibaba, Tencent, Baidu, ByteDance, Meituan, JD and 360 all shipped "domestic lobsters". Pony Ma backed the bet publicly on WeChat Moments. Media reports said QClaw passed several million users within a week of launch; it never overtook WorkBuddy. On September 24 Tencent told reporters QClaw would stop at 00:00 on December 24, and the shutdown notice went up on time; migrating users got a **WorkBuddy migration tool** plus **1,000 credits**, whether or not they already had a WorkBuddy account. By April, OpenClaw's own traffic had halved to 14.2 million visits, down 50.67% month over month (The Paper) — the wave was already receding.

WorkBuddy's scale now: Analysys counted 20 mainstream AI-native office agent products in China at **773 million** combined multi-platform visits in November 2026, **WorkBuddy first at 194 million**.

![WorkBuddy 官网首页，2026 年 12 月 26 日：腾讯出品的全场景 AI 办公工作台](../../../assets/images/blog/tencent-youtu-lab-qclaw-shutdown-2.png)

*WorkBuddy's homepage on December 26, 2026 — the AI office agent that absorbs QClaw's users. Screenshot: workbuddy.cn.*

## The models are the other half

Hunyuan shipped **Hy4** in November 2026 with **770 billion** parameters; the team called it one of the strongest open-weight models at the time while still trailing leading closed models (Yicai). On **December 23–24** came **Hy4.1 flash** — 220B total, 12B active, 1M context, open weights, the same price as Hy4 flash. Yicai, citing OpenRouter, says Chinese models took 6 of the top 10 slots by call volume in the week of December 14–20, with Hy4 Flash 8th.

## If you only touch the API

Poixe AI's `/v1/models` returned **188 model IDs** on December 26, 2026, and none of them is a Hy4. The Chinese families on the list are Qwen (`qwen-max`, `qwen3-*`, `qwen-long`), Kimi (`kimi-k3`, `kimi-k2.5`–`k2.7`), DeepSeek (`deepseek-flash`, `deepseek-v4-flash`, `deepseek-v4-pro`) and Doubao.

Same key, one field to change: base URL `https://api.poixe.com/v1` (OpenAI-compatible), 8.0 折 on list price, $5 minimum top-up, 120-second request timeout. When a Hy4 ID does show up, copy it from `/v1/models` rather than the Hugging Face repo name — Hy4.1 flash is the case where the two do not match.

## Sources

- 澎湃新闻：[腾讯回应"撤销优图实验室"：组织调整，加强研究和产品协同效率](https://www.thepaper.cn/newsDetail_forward_34778175)（2026-12-24）；[腾讯"龙虾"QClaw正式停运，今年3月初上线](https://www.thepaper.cn/newsDetail_forward_34780465)（2026-12-24）
- 观察者网：[After Pony Ma's "Get on Board and Fight" Call, Tencent Reshuffles AI Organization](https://chinaonchina.com/article/after-pony-mas-get-on-board-and-fight-call-tencent-reshuffles-ai-organization)（2026-12-24）
- 第一财经：[Tencent AI Restructuring Continues: YouTu Lab Dissolved, Hunyuan Reshuffled, QClaw Shut Down](https://chinaonchina.com/article/tencent-ai-restructuring-continues-youtu-lab-dissolved-hunyuan-reshuffled-qclaw)（2026-12-24）
- 格隆汇：[团队划入腾讯云，年内已连撤两大AI实验室](https://www.aastocks.com/sc/mobile/news.aspx?newsid=GLH2828673L&newssource=GLH)（2026-12-25）；财联社：[腾讯确认优图实验室将进行组织调整](https://www.cls.cn/detail/2571870)（2026-12-24）
- South China Morning Post：[Tencent restructures Hunyuan AI team amid 'life and death' race](https://scmp.com/tech/big-tech/article/3379278/tencent-restructures-hunyuan-ai-team-amid-life-and-death-race-source)（2026-12-24）
- EqualOcean：[Tencent Restructures 14-Year-Old YouTu Lab as QClaw AI Assistant Ceases Operations](https://equalocean.com/news/2026122522500)（2026-12-25）
- Cryptobriefing：[Tencent folds YouTu Lab into its cloud business](https://cryptobriefing.com/tencent-folds-youtu-lab-into-cloud)
- GitHub：[Tencent-Hunyuan/Hy4.1-flash](https://github.com/Tencent-Hunyuan/Hy4.1-flash)；Poixe AI model list: `GET https://api.poixe.com/v1/models`（2026-12-26，188 个 ID）
