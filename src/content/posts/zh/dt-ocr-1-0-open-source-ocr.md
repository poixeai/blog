---
title: "DT-OCR-1.0 开源：蚂蚁 0.8B 文档 OCR 登顶 OmniDocBench，单卡 A800 每秒 4 页"
pubDatetime: 2026-12-29T06:15:00Z
modDatetime: 2026-12-29T06:15:00Z
description: "蚂蚁数字科技 12 月 28 日开源 DT-OCR-1.0：Qwen3.5 微调的 0.8B 文档 OCR 模型，Apache 2.0，OmniDocBench v1.6 拿到 97.83 分第一，单张 A800 并发 160 时每秒 4.09 页。含跑法、显存、vLLM 命令、自评估水分和它做不了的事。"
tags: [ocr, 开源模型, 蚂蚁, 文档解析, 基准测试]
draft: false
ogImage: "../../../assets/images/blog/dt-ocr-1-0-open-source-ocr-cover.png"
---

![DT-OCR-1.0 模型卡里的吞吐量-精度散点图](../../../assets/images/blog/dt-ocr-1-0-open-source-ocr-cover.png)

*官方模型卡配图：横轴是并发 160 时的吞吐（页/秒），纵轴是 OmniDocBench v1.6 + Real5 两个基准的平均分。*

8 亿参数的 OCR 模型，把 OmniDocBench v1.6 的第一名拿走了。**DT-OCR-1.0** 出自蚂蚁数字科技（Hugging Face 组织名 InclusionAI），12 月 28 日同时上了 Hugging Face 和 GitHub，Apache 2.0 协议。它是 Qwen3.5 的微调版，能认印刷文字、把公式转成 LaTeX、还原表格结构，BF16 权重只有约 1.7 GiB。

下面是模型卡里到底写了什么、怎么跑起来、哪些数字要打折看。

## DT-OCR-1.0 是什么

- **底座**：Qwen3.5 视觉语言模型微调，0.8B（BF16），24 层语言层 + 12 层视觉层。
- **三种元素任务**：`text`（提取文字）、`table`（输出 OTSL 表格标记，不是 HTML，由 `dtocr` 工具转换）、`formula`（LaTeX）。
- **整页解析**：GitHub 仓库里配 **PP-DocLayoutV4** 做版面检测和阅读顺序，输出 **Markdown**（HTML 表格、LaTeX 公式）和带像素坐标、阅读顺序的结构化 **JSON**。
- **输入格式**：多页 PDF、PNG、JPEG、WebP、BMP、TIFF。
- **协议**：模型和流水线都是 Apache-2.0。

## 分数与它的脚注

| 指标 | OmniDocBench v1.6（1,651 页） | Real5-OmniDocBench |
|---|---|---|
| Overall | **97.83**（第 1） | **94.07**（18 家里第 2） |
| 文本 | 97.49（编辑距离 0.0251） | 96.18 |
| 公式 CDM | 98.90 | 91.20 |
| 表格 TEDS | 97.11 | 94.81 |
| 表格 TEDS-S | 98.75 | 97.14 |

引用之前先看小字：

1. **这是团队自测。** 技术报告写的是「即将发布」，外部还没人复现过 97.83。
2. **Real5 只重跑了两个模型**（DT-OCR-1.0 和 PaddleOCR-VL-1.8），其余 16 个分数直接抄自 PaddleOCR-VL-1.8 的模型卡，DT-OCR-1.0 在这张表里排第二。
3. **文本不是它最强的一列。** 官方对比图里，Uzhi-OCR Luma 3.1 和 Lingee-OCR 的文本分更高；DT-OCR 赢在公式（98.90），表格 TEDS 则是 Youtu-Parsing-Omni 以 97.13 对 97.11 险胜。
4. **通用旗舰模型差得不小。** 同一张图里 Claude Opus 5.5 综合 94.64、Gemini 4 Argon 94.49、GPT-6.1 Sol 94.04，比榜首的专用 OCR 模型低 3 分左右。

速度方面，模型卡说自己一张 A800 同步推理、并发 160 时 **4.09 页/秒**，两基准均分 95.95；换用 PaddleX 的 High Stability Serving（HPS）能到 **6.77 页/秒**，均分只掉 0.01（95.94）。

![DT-OCR-1.0 模型卡里的 OmniDocBench v1.6 对比图](../../../assets/images/blog/dt-ocr-1-0-open-source-ocr-2.png)

*OmniDocBench v1.6 综合分 + 文本 / 公式 / 表格三个分项前 6。来源：DT-OCR-1.0 模型卡，2026-12-29 读取。*

## 怎么跑

**Transformers 直接推理**（裁剪好的单个元素，测试环境 `transformers==5.9.0`、`torch==2.10.0`、`torchvision==0.25.0`）：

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

**vLLM** 是实际生产路线。安装要分两步，因为 `vllm==0.17.0` 锁了 `transformers<5`，而 Qwen3.5 要 5.x：

```bash
python -m pip install "vllm==0.17.0"
python -m pip install "transformers==5.9.0" "mistral_common==1.10.0"

vllm serve inclusionAI/DT-OCR-1.0 \
  --served-model-name dtocr-1.0 --port 8000 \
  --tensor-parallel-size 1 --kv-cache-memory-bytes 6442450944 \
  --trust-remote-code
```

6 GiB 的 KV cache 是给 16 GB 以上显卡配的（权重约 1.7 GiB）；显存更小就调低这个值或改用 `--gpu-memory-utilization 0.8`。服务是 OpenAI 兼容接口，用官方 `openai` SDK 指向 `http://127.0.0.1:8000/v1` 即可（`temperature: 0.0`、`top_p: 0.8`，再加 `chat_template_kwargs: {"enable_thinking": False}`）。模型卡提醒了一个坑：高并发突发时 vLLM 的异步 tokenizer 偶尔返回 HTTP 400 `RuntimeError: Already borrowed`，`dtocr` 客户端会自动重试，自己写客户端也要重试。

**整页解析**走 GitHub 流水线（PP-DocLayoutV4 版面检测 + 上面的 vLLM 服务）：

```bash
git clone https://github.com/ant-research/DT-OCR.git && cd DT-OCR
python -m pip install -e '.[all]'         # 装 GPU 版 PaddlePaddle，版面检测快约 10 倍
bash scripts/download_layout.sh assets/layout
DTOCR_VLLM_URL=http://127.0.0.1:8000/v1 DTOCR_MODEL=dtocr-1.0 DTOCR_LAYOUT_MODEL="$PWD/assets/layout" \
  dtocr parse document.pdf -o output --visualize
```

也可以 `dtocr serve --port 8080 --layout-model assets/layout`，然后 `POST /parse` 传文件，或 `/recognize` 配 `task=table` 认裁剪好的区域。

## 它做不了什么

模型卡的「Limitations」写得很直白：可能漏字、把数字拆开、看错公式、区域顺序排错；多页文件按页处理，**不支持跨页表格拼接，也不做图表问答**；扫描件的关键数字要对照原件核。训练数据和训练参数则完全没写。一句话：它是个很强的识别器，不是合规级的文档理解产品。

## 账本：100 万页要 68 个 GPU 小时

单张 A800 按 4.09 页/秒算是 **14,724 页/小时**，100 万页约 68 个 GPU 小时（按 HPS 的 6.77 页/秒是 41 小时）。对着托管 OCR 的标价算盈亏平衡：

- Mistral OCR 4.1 **$4 / 1,000 页**：自建的 GPU 时价低于 **$58.90** 就划算（HPS 口径 $97.49）；
- Google Document AI **$1.50 / 1,000 页**：平衡点降到 **$22.09 / 小时**（HPS 口径 $36.56）；
- 以 OCR 3 的 $2 / 1,000 页为基准，则是 **$29.45 / 小时**。

这些推算都建立在模型卡那张吞吐数字成立、并发 160、且版面检测开销已包含的前提下。

## 现在能让 Poixe 调 DT-OCR-1.0 吗？

不能，这点说清楚更好：Poixe 的 `/v1/models` 里 188 个模型（2026-12-29 查）没有专门的 OCR 模型。有的是通用视觉模型，按 token 计价，打 8 折后：`doubao-1.5-vision-lite-250315` 输入/输出 $0.20 / $0.60 每百万 token → $0.16 / $0.48；`doubao-1-5-vision-pro-32k-250115` → $0.32 / $0.96；`grok-2-vision-1212` → $1.60 / $8.00。一页按 1,500 图像 token + 800 输出 token 粗算（估算口径，不是厂商数字），Lite 大约 **$0.62 / 1,000 页**。价格很便宜，但通用视觉模型不是为 1,651 页的文档基准调出来的，表格和公式要自己测。

实际怎么选：只认文字、想要零运维，走网关调通用视觉模型够用；要表格和公式在大批量下稳定，目前天花板是这份开源的 0.8B 权重，自己部署。发稿时 GitHub 仓库 114 stars、7 forks，上线才一天，这个数字值得继续看。

## 参考来源

- DT-OCR-1.0 模型卡：https://huggingface.co/inclusionAI/DT-OCR-1.0（创建于 2026-12-28，2026-12-29 读取）
- GitHub 仓库 ant-research/DT-OCR（Apache-2.0；2026-12-29 查询 114 stars / 7 forks）
- Poixe 价格接口 `https://backend.poixe.com/api/tool/price_v2`（2026-12-29 读取）与模型列表 `https://api.poixe.com/v1/models`（188 个 ID）
- 盈亏平衡用到的官方标价：https://docs.mistral.ai/inference/pricing（OCR 4.1 $4、OCR 3 $2 每 1,000 页）、https://cloud.google.com/document-ai/pricing（Enterprise Document OCR 1,000–5,000,000 页 $1.50 每 1,000 页）
