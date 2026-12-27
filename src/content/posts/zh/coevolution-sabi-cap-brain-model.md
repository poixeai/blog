---
title: "Coevolution：硅谷的「人机共进化」运动、一顶 5,000 万美元的读心帽，和一个不提读脑的 27B 开源模型（2026）"
pubDatetime: 2026-12-27T08:35:00Z
modDatetime: 2026-12-27T08:35:00Z
description: "《大西洋月刊》12 月一篇写「人类把决策权交给 AI」的报道，把硅谷的 Coevolution 一派推上时间线：前 OpenAI 研究员 Vie McCoy 主张用神经技术给人类升级，Sabi 的 5,000 万美元读心帽是门面。Sabi 到底公开了什么（没有准确率、没有价格）、它的开源模型 Sabi-Noema 1.5 是什么（Qwen3.8-27B 微调，模型卡零次提到脑信号），以及怎么跑起来。"
tags: [coevolution, bci, neurotech, open-weights, sabi]
draft: false
ogImage: "../../../assets/images/blog/sabi-coevolution-bci-cover.jpg"
---

![Sabi 官网横幅：一名戴米色针织帽的男子，画面叠着 'Sabi' 和 'Just think.' 字样](../../../assets/images/blog/sabi-coevolution-bci-cover.jpg)

*Sabi 官网首页横幅（sabi.com）：一顶帽子，一句 "Just think."——产品目前还只有等待名单。*

12 月 27 日，@kimmonismus 一条 416 赞的帖子把一个新词推到时间线上：**Coevolution**（共进化）。《大西洋月刊》12 月的专题报道《Silicon Valley Is Debating Whether AI Should Rule Us》描写了这样一派：他们不接受「the handover」，也就是 OpenAI 战略前景负责人 Dean Ball 概括的那句「人类在世界事务中的主导权终将交出」，主张与其投降，不如给人类本身升级。

报道里的招牌公司是帕洛阿尔托的 **Sabi**，做一顶能读脑的帽子。官网写的是 "Just think."；而他们开源的模型卡里，一个「思考」都没提。这两件事的反差，值得分别看一眼。

## Coevolution 是什么

名字来自 12 月 4—6 日在旧金山办的第一届 Coevolution Conference。联合发起人 **Vie McCoy** 12 月 4 日宣布离开 OpenAI 的一个研究岗位，辞职帖写「I suspect we are on track for permanent human disempowerment」，还造了个对照：不是 p(doom)，是「p(zoo)」——人类像动物园里的倭黑猩猩那样被养着。Inside BCI 报道说会议门票售罄，而对这场会议的兴趣「是让我决定离开 OpenAI 的原因之一」。

《大西洋月刊》引 McCoy 的说法：「如果我们要推进前沿模型智能，就该同时推进人类智能。」会议三条线里有一条讲神经技术，题目是「神经技术能否让人类认知留在前沿」，讲者来自 Merge Labs、Neuralink、Sabi、Conduit、Alljoined 和 Nectome。

也是最该先写下的限定：Inside BCI 自己加了一句，McCoy「目前没有拿出任何证据说明神经技术能让健康人变聪明」。

## Sabi 真正公开了什么

| 说法 | 出处 | 独立核对 |
|---|---|---|
| 5,000 万美元种子轮，Khosla Ventures 领投；Accel、DST Global、Initialized、Collaborative Fund、Ascend 与 Kevin Weil 参投 | Sabi 新闻稿，2026-10-09 | Forbes 引「知情人士」称投后估值 **6 亿美元** |
| 帽子里最多 10 万个传感器，每个 1—5 毫米，自研 EEG 芯片隔空透过头发读数（间距最多 5 毫米） | Sabi 新闻稿 + Forbes | 公司口径；「比 TI ADS1299 省电 50 倍以上」是**内部**基准 |
| 超 10 万小时标注脑电数据，「同类公开数据里最大」 | Sabi 新闻稿 | 仍是公司口径；Frontier Files 估算，若按 4 月报道里约 100 名志愿者算，人均约 1,000 小时 |
| 实验室原型转写想法准确率最高 77%（有线头盔、受试者训练超两周、看了 1 万张图） | CEO Rahul Chhabra 对 Forbes，2026-10 | 没有复现；没公开词错率、校准时间或价格 |
| 首个速度目标约 30 词/分钟 | WIRED/eWeek 2026-04，多家转述 | Frontier Files：大约是 2023 年植入式语音脑机的一半、正常人说话的五分之一 |
| 早期原型将在 CES 2027 亮相 | 新闻稿（10-09、12-11 与 AMD、12-15 与高通 Snapdragon AR1+） | 没有发货时间；今天打开 sabi.com 仍是传感器介绍 + 等待名单 |

质疑声音就写在报道里：芝加哥大学神经学教授 Nicholas Hatsopoulos 对 Forbes 说，隔着颅骨和头皮收集的信号质量更低，靠这个解码想法「看起来是很大的跨越」（seems like a long stretch）。Frontier Files 把「非侵入式 EEG 能把想象语音解到日常打字可用的准确度」这一条评为 **未证实**，并指出种子轮两个月后官网仍只有等待名单，没有词错率、校准时间、价格或发货日期。

![Sabi 帽子产品图：一顶柔软的针织帽开口朝外，内衬带上一排排金色传感器触点](../../../assets/images/blog/sabi-noema-cap-sensors.jpg)

*Sabi 官网的帽子图：内衬是一格一格的传感器触点。公司说那是 1—5 毫米的 EEG 传感器，能穿过头发读数；产品尚未发货。*

## 开源模型：27B、Apache-2.0，零次提到脑

12 月 11 日 Sabi 与 AMD 的新闻稿说，团队同时发布开源 27B 模型 **Sabi-Noema 1.5**，「设计成可用脑信号操控」，并介绍了名为 reinforcement learning with neural feedback 的方法。模型是真的公开的：[`sabicap/sabi-noema-1.5`](https://huggingface.co/sabicap/sabi-noema-1.5)，Apache 2.0 许可，2026-11-20 上传；12 月 27 日核对时主仓 418 likes、3,053 次下载，GGUF 仓 53,429 次下载。

可翻开模型卡，脑信号的故事就不见了。它是 **Qwen3.8-27B** 的微调版，中间层多跑一遍（LoopRes，R=2），定位写成「token 省、事实性强、可引导，适合复杂 agent 和编程任务」。在卡里搜 brain、neural、EEG，结果是零。它摆出来的成绩都是编程和工具调用：

| 基准 | Sabi-Noema 1.5 | Qwen3.8-27B | GPT-6 Luna | Claude Haiku 5.5 |
|---|---|---|---|---|
| Terminal-Bench 2.1 | 78.7 | 73.0 | 71.9 | 70.8 |
| DeepSWE | 50.4 | 42.5 | **62.0** | 51.3 |
| SWE-bench Multilingual | 77.3 | 70.0 | 70.7 | 79.0 |
| GPQA-Diamond | **90.9** | 90.4 | 89.4 | 89.4 |
| τ²-bench | **92.1** | 83.8 | 73.0 | 86.0 |
| MCPMark（55 个本地任务） | 76.4 | 74.1 | 72.7 | 67.3 |
| Nous「宣传」评测，被判为宣传的 % ↓ | 0.07 | 20.6 | 0.02 | 0.00 |

所以「脑电可操控」和实际开出来的东西是两件事：开源的是一个底模换得挺有意思的小号编程模型，和读脑的关联目前只停在研究方向上，模型卡没有记录。

## 想跑起来的话

- BF16 权重 55 GB；GGUF Q4_K_M 16 GB、Q8_0 27 GB，两个仓都自带安装脚本。
- **坑在这里**：原版 vLLM、SGLang、llama.cpp 每层只跑一遍，会**悄悄跳过** LoopRes 的第二遍。模型卡要求装它的 `vllm-loopres` 插件或打 SGLang/llama.cpp 补丁，并且把 `loopres_adapter/` 和权重放一起——不然你测的是半个模型。
- 可选的 DFlash2 投机解码：模型卡报告单卡 B200（BF16、7 个 draft token）下单请求解码快 2.95 倍，并发 16 时吞吐 2.10 倍；AMD Strix Halo 上原生 12—13 tok/s，配 DFlash2 36—40 tok/s。

如果你只是想在 agent 里用个 27B 级的开源模型、不想改推理框架，走托管网关更快：12 月 27 日查 Poixe 的 `https://api.poixe.com/v1/models` 有 188 个模型 ID，价格是标价 × 0.8、$5 起充，OpenAI 兼容端点在 `/v1/chat/completions`。

## 还没证实的部分

- 帽子的独立解码准确率、词错率、校准时间和价格，一个都没有。
- Sabi 自己材料之外的公开演示还没有；明年 1 月 CES 是第一个承诺的原型亮相。
- 「脑信号可操控」能不能过真实评测：目前这句话只在新闻稿里，不在模型卡里，我们也没找到对应论文。

## 参考来源

- [The Atlantic，2026-12：《Silicon Valley Is Debating Whether AI Should Rule Us》](https://www.theatlantic.com/technology/2026/12/ai-handover-coevolution/689797/)
- [OpenAI：《The Silent Consensus》（Dean Ball）](https://openai.com/index/the-silent-consensus/)
- [Inside BCI，2026-12-09：OpenAI researcher Vie McCoy quits to make humans smarter with neurotechnology](https://insidebci.com/news/2026-12-09-vie-mccoy-quits-openai-coevolution-neurotech-human-uplift-coevcon)
- [Sabi 新闻稿（GlobeNewswire），2026-10-09：$50 Million Seed Round Led by Khosla Ventures](https://www.globenewswire.com/news-release/2026/10/09/3378310/0/en/sabi-raises-50-million-seed-round-led-by-khosla-ventures-to-put-a-brain-ai-interface-inside-a-baseball-cap.html)
- [Forbes，2026-10-09：Vinod Khosla Backs An AI Startup Building A Mind-Reading Baseball Cap](https://www.forbes.com/sites/rashishrivastava/2026/10/09/vinod-khosla-backs-an-ai-startup-building-a-mind-reading-baseball-cap/)
- [GlobeNewswire，2026-12-11：Sabi 与 AMD 的端侧 Brain-AI 接口、Sabi-Noema 1.5](https://finance.yahoo.com/technology/ai/articles/sabi-builds-device-ai-models-163000819.html)
- [GlobeNewswire，2026-12-15：Sabi 与高通 Snapdragon START](https://globenewswire.com/news-release/2026/12/15/3422214/0/en/sabi-is-building-consumer-bci-in-a-cap-leveraging-qualcomm-s-snapdragon-start.html)
- [Frontier Files，File 014「Sabi, the record」（2026-12-11 修订）](https://thefrontierfiles.com/files/014-sabi/record)
- [Hugging Face：sabicap/sabi-noema-1.5 模型卡](https://huggingface.co/sabicap/sabi-noema-1.5)
- [sabi.com](https://sabi.com/) 与 `https://api.poixe.com/v1/models`，均于 2026-12-27 核对
