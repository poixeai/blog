---
title: "DT-OCR-1.0: Ant Digital's 0.8B open OCR model tops OmniDocBench v1.6 and runs 4 pages/sec on one A800"
pubDatetime: 2026-12-29T06:15:00Z
modDatetime: 2026-12-29T06:15:00Z
description: "Ant Digital's InclusionAI released DT-OCR-1.0 on December 28 under Apache 2.0: a 0.8B Qwen3.5 fine-tune scoring 97.83 on OmniDocBench v1.6, 4.09 pages/sec on a single A800, and a full PDF-to-Markdown pipeline on GitHub. Benchmarks, VRAM, vLLM setup and the limits nobody quotes."
tags: [ocr, open-weights, ant-group, document-ai, benchmark]
draft: false
ogImage: "../../../assets/images/blog/dt-ocr-1-0-open-source-ocr-cover.png"
---

![Throughput vs accuracy for open document-OCR models, chart published with the DT-OCR-1.0 model card](../../../assets/images/blog/dt-ocr-1-0-open-source-ocr-cover.png)

*The chart from the DT-OCR-1.0 model card: two-benchmark mean score (OmniDocBench v1.6 + Real5) against throughput at concurrency 160.*

A 0.8-billion-parameter model just took the top spot on OmniDocBench v1.6 — the document-parsing benchmark that Chinese labs have been treating as the scoreboard for OCR since 2024. **DT-OCR-1.0** comes from Ant Digital Technologies and was published on Hugging Face and GitHub on December 28, 2026, under Apache 2.0. It is a Qwen3.5 fine-tune that reads text, turns formulas into LaTeX and rebuilds table structure, and the whole thing fits in about 1.7 GiB of BF16 weights.

Here is what the model card actually claims, what you need to run it, and where the numbers have asterisks.

## What DT-OCR-1.0 is

- **Backbone:** Qwen3.5 vision-language model, fine-tuned; 0.8B parameters (BF16), 24 language layers and 12 vision layers.
- **Three element tasks:** `text` ("Extract the text in the image."), `table` (outputs OTSL markup, not HTML, which the `dtocr` toolkit converts), `formula` (LaTeX).
- **Full-page parsing:** the companion GitHub repo pairs this checkpoint with **PP-DocLayoutV4** for layout detection and reading order, then exports **Markdown** (HTML tables, LaTeX formulas) and structured **JSON** with pixel coordinates.
- **Inputs:** multi-page PDF, PNG, JPEG, WebP, BMP, TIFF.
- **Licence:** Apache-2.0 for the checkpoint and the pipeline.

## The benchmark table, with its footnotes

| Metric | OmniDocBench v1.6 (1,651 pages) | Real5-OmniDocBench |
|---|---|---|
| Overall | **97.83** (1st) | **94.07** (2nd of 18) |
| Text | 97.49 (edit distance 0.0251) | 96.18 |
| Formula (CDM) | 98.90 | 91.20 |
| Table (TEDS) | 97.11 | 94.81 |
| Table (TEDS-S) | 98.75 | 97.14 |

Read the small print before quoting this:

1. **It is the team's own evaluation.** The technical report is listed as "coming soon", so nobody outside Ant has reproduced the 97.83 on OmniDocBench v1.6.
2. **On Real5, only two models were re-run by Ant** (DT-OCR-1.0 and PaddleOCR-VL-1.8). The other 16 scores are lifted from PaddleOCR-VL-1.8's model card. DT-OCR-1.0 lands second there.
3. **Text is not its strongest column.** The official comparison chart puts Uzhi-OCR Luma 3.1 and Lingee-OCR ahead on the text sub-score; DT-OCR wins on formula (98.90) while Youtu-Parsing-Omni edges it on table TEDS (97.13 vs 97.11).
4. **General-purpose flagships are not close.** In the same chart, Claude Opus 5.5 scores 94.64 overall, Gemini 4 Argon 94.49 and GPT-6.1 Sol 94.04 — roughly three points behind the dedicated OCR specialists at the top of the list.

On speed, the card reports **4.09 pages/sec** at concurrency 160 on a single A800 (synchronous inference) at a 95.95 two-benchmark mean. With PaddleX's High Stability Serving (HPS) it climbs to **6.77 pages/sec** for 0.01 of score (95.94).

![OmniDocBench v1.6 comparison chart from the DT-OCR-1.0 model card](../../../assets/images/blog/dt-ocr-1-0-open-source-ocr-2.png)

*OmniDocBench v1.6 overall plus text / formula / table top-6. Source: DT-OCR-1.0 model card, retrieved 2026-12-29.*

## Running it

**Transformers**, for cropped elements (tested with `transformers==5.9.0`, `torch==2.10.0`, `torchvision==0.25.0`):

```python
from PIL import Image
from transformers import AutoModelForImageTextToText, AutoProcessor

model = AutoModelForImageTextToText.from_pretrained("inclusionAI/DT-OCR-1.0", dtype="auto").cuda().eval()
processor = AutoProcessor.from_pretrained("inclusionAI/DT-OCR-1.0")
image = Image.open("test.png").convert("RGB")
if max(image.size) > 2048:
    image.thumbnail((2048, 2048), Image.Resampling.LANCZOS)
messages = [{"role": "user", "content": [
    {"type": "text", "text": "Parse the table in the image into OTSL."},
    {"type": "image", "image": image}]}]
prompt = processor.apply_chat_template(messages, tokenize=False, add_generation_prompt=True, enable_thinking=False)
inputs = processor(text=[prompt], images=[image], return_tensors="pt").to("cuda")
out = model.generate(**inputs, max_new_tokens=16384, do_sample=False)
print(processor.batch_decode(out[:, inputs["input_ids"].shape[1]:], skip_special_tokens=True)[0].strip())
```

**vLLM**, the practical route. The install needs two steps because `vllm==0.17.0` pins `transformers<5` while Qwen3.5 needs 5.x:

```bash
python -m pip install "vllm==0.17.0"
python -m pip install "transformers==5.9.0" "mistral_common==1.10.0"

vllm serve inclusionAI/DT-OCR-1.0 \
  --served-model-name dtocr-1.0 --port 8000 \
  --tensor-parallel-size 1 --kv-cache-memory-bytes 6442450944 \
  --trust-remote-code
```

That 6 GiB KV-cache reservation is sized for a 16 GB+ GPU alongside the ~1.7 GiB of weights; smaller cards should lower it or switch to `--gpu-memory-utilization 0.8`. The server is OpenAI-compatible, so you call it with the standard `openai` SDK at `http://127.0.0.1:8000/v1` (`temperature: 0.0`, `top_p: 0.8`, and `chat_template_kwargs: {"enable_thinking": False}`). The card warns about one production paper cut: under high-concurrency bursts vLLM's async tokenizer can return HTTP 400 `RuntimeError: Already borrowed`; the `dtocr` client retries it automatically, your own client should too.

**Full pages** use the GitHub pipeline (a two-stage flow: PP-DocLayoutV4 layout + the vLLM server):

```bash
git clone https://github.com/ant-research/DT-OCR.git && cd DT-OCR
python -m pip install -e '.[all]'         # GPU PaddlePaddle makes layout detection ~10x faster
bash scripts/download_layout.sh assets/layout
DTOCR_VLLM_URL=http://127.0.0.1:8000/v1 DTOCR_MODEL=dtocr-1.0 DTOCR_LAYOUT_MODEL="$PWD/assets/layout" \
  dtocr parse document.pdf -o output --visualize
```

Or serve it: `dtocr serve --port 8080 --layout-model assets/layout …`, then `POST /parse` with a file, or `/recognize` with `task=table` for pre-cropped regions.

## What it does not do

The limitations section is short and honest: OCR may drop characters, split digits, misread formulas or put regions in the wrong reading order; multi-page files are processed page by page, so **cross-page table stitching and chart Q&A are not supported**; and scanned documents should be checked against the source. The card also does not describe training data or training hyperparameters. In other words: it is a very good recogniser, not a compliance-grade document-understanding product.

## The cost side: 68 GPU-hours per million pages

A single A800 doing 4.09 pages/sec moves **14,724 pages an hour**, or one million pages in about 68 GPU-hours (41 hours at the HPS figure of 6.77 pages/sec). Put that against the list prices of hosted OCR APIs:

- at Mistral OCR 4.1's **$4 per 1,000 pages**, self-hosting wins if a GPU-hour costs you less than **$58.90** (HPS: $97.49);
- at Google Document AI's **$1.50 per 1,000 pages**, the break-even drops to **$22.09** an hour ($36.56 with HPS);
- against an OCR 3 ($2 per 1,000 pages) baseline, **$29.45** an hour.

All of it assumes the card's throughput claim holds on your documents, at concurrency 160, with layout detection overhead included.

## Can you call DT-OCR-1.0 through Poixe today?

No — and it is worth being blunt about it. Poixe's `/v1/models` lists 188 models (checked December 29, 2026) and none of them is a dedicated OCR model. What you have instead are general vision models, priced per token and already discounted: `doubao-1.5-vision-lite-250315` at $0.20 / $0.60 per million input/output tokens ($0.16 / $0.48 after the 20% discount), `doubao-1-5-vision-pro-32k-250115` at $0.32 / $0.96, and `grok-2-vision-1212` at $1.60 / $8.00. If a page costs roughly 1,500 image tokens plus 800 output tokens — a rough estimate, not a vendor number — the Lite model lands near **$0.62 per 1,000 pages**. That is cheap, but general vision models are not tuned for 1,651-page document benchmarks, so test tables and formulas yourself.

The practical split: if you want a hosted, zero-ops pipeline and mostly text, a general vision model through a gateway is fine; if you need table and formula fidelity at volume, the current state of the art is an open 0.8B checkpoint you run yourself. As of December 29, the GitHub repo had 114 stars and 7 forks — three days after release week, that is the number to watch.

## Sources

- DT-OCR-1.0 model card, Hugging Face: https://huggingface.co/inclusionAI/DT-OCR-1.0 (created 2026-12-28, retrieved 2026-12-29)
- ant-research/DT-OCR on GitHub (Apache-2.0; 114 stars / 7 forks on 2026-12-29)
- Poixe price sheet, `https://backend.poixe.com/api/tool/price_v2` (retrieved 2026-12-29) and model list `https://api.poixe.com/v1/models` (188 IDs)
- Official price references used for the break-even math: https://docs.mistral.ai/inference/pricing (OCR 4.1 $4 / OCR 3 $2 per 1,000 pages) and https://cloud.google.com/document-ai/pricing (Enterprise Document OCR $1.50 per 1,000 pages from 1,000 to 5M)
