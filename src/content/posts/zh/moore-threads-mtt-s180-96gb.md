---
title: "摩尔线程 MTT S180 发布：96GB 显存的“全功能显卡”，价格和功耗都没说"
pubDatetime: 2026-12-30T04:26:00Z
modDatetime: 2026-12-30T04:26:00Z
description: "摩尔线程 MDC 2026 发布 MTT S180：96GB 显存、920 GB/s 带宽、57.6 TFLOPS 渲染、920 TFLOPS 稠密 AI 算力，支持硬件光追和 llama.cpp/vLLM，但没公布价格。官方说的“7 倍”拆分看是预填充 7 倍、生成 2.2 倍；跑 DeepSeek-V4-Flash 还得借系统内存。"
tags: [moore-threads, gpu, local-llm, hardware, china-ai]
draft: false
ogImage: "../../../assets/images/blog/moore-threads-mtt-s180-96gb-cover.jpg"
---

![MDC 2026 舞台大屏上的 MTT S180：全功能显卡 天生强大，后面是三风扇显卡渲染图](../../../assets/images/blog/moore-threads-mtt-s180-96gb-cover.jpg)

*2026-12-29 MDC 2026 现场，MTT S180。图：IT之家（www.ithome.com）。*

12 月 29 日，摩尔线程在北京的 MUSA 开发者大会（MDC 2026）上发布了 **MTT S180**，一张 **96GB 显存**的消费级“全功能显卡”。上一张旗舰游戏卡 MTT S80 是 2022 年 11 月的，16GB，这一代直接拉到六倍。

发布会没公布价格，也没说功耗、频率和制程。

## 参数表

| 项目 | MTT S180 |
|---|---|
| 显存 | 96GB，带宽 920 GB/s |
| 渲染算力 | 57.6 TFLOPS |
| 稠密 AI 算力 | 920 TFLOPS |
| 精度 | FP4 到 FP64 |
| 图形 API | DirectX 12 Ultimate + DXR 1.1、Vulkan 1.4、OpenGL 4.6、OpenGL ES 3.2 |
| 光线追踪 | 硬件加速；MTAGR AI 超分与帧生成 |
| 推理框架 | llama.cpp、vLLM（官方口径） |
| 散热/结构 | VC + 多热管复合散热、一体式铝合金全框、约 3 槽 |
| 显示输出 | 1× HDMI，3× DisplayPort |
| 价格 | 未公布 |

![MDC 2026 现场的 MTT S180 规格页：57.6 TFLOPS 渲染、920 TFLOPS 稠密 AI 算力、96GB 显存、920 GB/s 带宽](../../../assets/images/blog/moore-threads-mtt-s180-96gb-2.jpg)

*发布会现场拍的规格页。图：IT之家。*

96GB 这个数字，英伟达序列里最接近的消费/工作站卡是 RTX PRO 6000 Blackwell，爱范儿说它国内报价接近 8 万元。摩尔线程不报价格，但显然希望大家拿这张卡去比。

## 96GB 装不下 DeepSeek-V4-Flash

这张卡最想让人跑的是“本地大模型”，创始人张建中现场举的例子是 DeepSeek-V4-Flash，结果一算就撞到墙：这个模型总参数 **2840 亿**，就算按 4bit 量化，光权重也要占约 **142GB**，96GB 放不下。他说在 S180 上跑这个模型，还得借用一部分电脑内存。

所以 96GB 的真实边界是：4bit 量化下大约 40–45B 参数的模型能舒舒服服待着，或者量化过的 MoE 模型靠内存卸载跑起来，而不是“跑得动 284B 旗舰”。发布会公布的性能数字也都写在“特定端侧推理任务”这个前提里。

## 官方说的“7 倍”，拆开看是两个数

摩尔线程最响的口号是端侧推理性能最高可达海外旗舰显卡的 **7 倍**，对比型号只用“5X80”代称。爱范儿的报道把两个数分开了：处理输入（预填充）最高 **7 倍**，生成 Token（解码）最高 **2.2 倍**。

这不是小事。预填充吃算力，解码吃显存带宽，920 GB/s 的卡在前一项占便宜的难度比后一项低得多。而且这些全是厂商自测，没有第三方复测，连价格都没有，还不能除以单价算性价比。IT之家文章底下的评论也基本都在说“先等实测和价格”。

## 同场还发了什么

- **MTT S6000**：新一代旗舰训推 GPU，AI 算力是 MTT S5000 的 3 倍，显存 1.8 倍、带宽 2.7 倍。16 颗装进 2.3TB 显存的 SGX6000H 服务器，256 颗组成液冷超节点 C256，夸娥 3.0 集群方案最多扩到 10 万卡。
- **MTT T1000**：192GB 数据中心推理卡，32 张一个 C32 超节点。
- **MTT X500**：192GB 高性能专业卡，面向 CAD/CAE/BIM 和端侧训推。
- **两台整机**：游戏向的 MTT Gaming Monster，和预装开源大模型的 Token Studio，官方话术叫“Token Free”。

## 上市公司公告里写的那部分

摩尔线程在科创板（688795），发新品要跟着发公告。公告 2026-048 写得很直白：这些产品还处“客户技术对接与订单需求沟通阶段”，**尚未形成销售收入**，十万卡级集群方案“尚待商业化验证落地”。京东在台上说正在测试 S6000、计划明年共建十万卡集群。

对买家来说，还缺的是价格、功耗和驱动。这三项恰恰是国产 GPU 每一代的老问题，发布会没有回答。

## 只想着“今天就要跑个大模型”

买 96GB 显存是一种办法，按 Token 付费是另一种。Poixe AI 的网关上一个 OpenAI 兼容接口挂着 188 个模型（2026-12-30 查 `/v1/models`），DeepSeek-V4-Flash 也在其中，价格页 8 折、$5 起充。模型清单看 [api.poixe.com/v1/models](https://api.poixe.com/v1/models)，价格看 [poixe.com/pricing](https://poixe.com/pricing)。真要攒本地机器，建议先等 S180 的价格和第三方实测都出来再算账。

## 参考来源

- [摩尔线程公告 2026-048（巨潮资讯，2026-12-29）](http://static.cninfo.com.cn/finalpage/2026-12-29/1225752532.PDF) — 公司正式披露：产品阶段、尚未有收入
- [IT之家：96GB 超大显存！摩尔线程 MTT S180 全功能显卡发布](https://m.ithome.com/html/1048936.htm) — 发布会参数与现场图
- [IT之家：摩尔线程 MTT S180 实物展出：约三槽宽度，4 路显示输出](https://m.ithome.com/html/1049012.htm)
- [爱范儿：96GB 显存！摩尔线程发布新游戏显卡，但瞄准的还是 AI](https://www.ifanr.com/1705261) — 7 倍预填充 / 2.2 倍解码的拆分、DeepSeek-V4-Flash 显存算法、RTX PRO 6000 报价
- [SEMI 大半导体产业网：摩尔线程重磅发布 10 余款新一代智算产品](https://www.semi.org.cn/news_details.html?id=10630)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) — 模型数 2026-12-30 实测
