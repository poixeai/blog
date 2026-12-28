---
title: "Claude Opus 5.6 在阿波罗 8 号 58 年前的照片里找到了氢弹闪光"
pubDatetime: 2026-12-28T03:25:00Z
modDatetime: 2026-12-28T03:25:00Z
description: "Anthropic 研究员 Nitarshan Rajkumar 让 Claude Opus 5.6 去找「从太空拍到的核试验照片」，模型指出了 1968 年 12 月 27 日阿波罗 8 号的三连拍 AS08-16-2650 至 2652，疑为罗布泊 CHIC-8 氢弹闪光。Codex 复算、胶片扫描测量和两位外部专家怎么说，哪些还没被证实。"
tags: [claude-opus-5-6, ai-discovery, space, nasa]
draft: false
ogImage: "../../../assets/images/blog/apollo-8-nuclear-flash-cover.jpg"
---

![Nitarshan Rajkumar 制作的阿波罗 8 号三连拍对比图：AS08-16-2650、2651、2652 中一个亮点逐渐消失](../../../assets/images/blog/apollo-8-nuclear-flash-cover.jpg)

*Nitarshan Rajkumar 2026 年 12 月 22 日发在 X 上的对比图：三张连拍，第一张标出了闪光。图源：Rajkumar 的 X；NASA/JSC AS08-16-2650 至 2652。*

拍下「地出」三天后，阿波罗 8 号乘组在不知情的情况下拍下了中国一次氢弹试验的闪光——这是 Claude Opus 5.6 加上几组独立测量、以及《纽约时报》采访的两位外部专家目前给出的读法。

## 事情经过

2026 年 12 月 22 日，Anthropic 研究员 Nitarshan Rajkumar 在 X 上说，他让 **Claude Opus 5.6** 去找「从太空拍到的核试验照片」。模型把他带到了阿波罗 8 号的三张连续底片——[AS08-16-2650](https://eol.jsc.nasa.gov/SearchPhotos/photo.pl?mission=AS08&roll=16&frame=2650)、2651 和 2652——拍摄时间是 **1968 年 12 月 27 日**，乘组返航途中。第一张里，中国西部上空有一个小小的亮点；第二张变暗，第三张几乎消失。《纽约时报》12 月 24 日报道了这件事。

时间对得上。1968 年 12 月 27 日，中国在罗布泊上空引爆了当量约 300 万吨的氢弹 CHIC-8；哈萨克斯坦记录到的地震数据把时刻定在 **07:30:08 UTC**。这次试验当年本来就不是秘密——1968 年 12 月 28 日《纽约时报》头版把阿波罗 8 号返航和中国核试验并排放，美国官员当时还说没有理由认为两者有关。

## 怎么验证的

Rajkumar 没有一个人说了算。他把照片拿给斯坦福核政策学者 Jeffrey Lewis（曾在 Anthropic 任职）看，后者认为时间与方位吻合，并称这是「大海捞针的极致」。

卡内基国际和平基金会的 Ankit Panda 用 OpenAI 的 Codex 做了另一套复原：借画面里五座澳大利亚盐湖的位置反推拍摄时刻。他的估计是，2650 号底片曝光于**爆炸后约 9 秒，误差 ±90 秒**。300 万吨级火球会保持极亮大约 14 秒；他估计当时阿波罗 8 号距罗布泊约 **104,000 公里**。

另有两位独立分析者直接去量了原始胶片扫描：

| 检查项 | 结果 | 谁做的 |
|---|---|---|
| 闪光位置 | 北纬 40.65°、东经 90.1°，误差约 20 公里；另一说 40.8°N、89.9°E | Viktor Bulybenko；Rupert Deese |
| 到飞船距离 | 约 99,300 公里 | Bulybenko |
| 2650 号拍摄时刻 | 爆炸后 3–8 秒 | Bulybenko |
| 亮度 | 约 −12 等，比满月略暗 | Bulybenko |
| 为何不是胶片瑕疵 | 2651 号曝光更长：地球更亮，亮点反而更暗 | Bulybenko |

Bulybenko 还提到，约半小时后同一位置出现一块褐色斑块，两位分析者都认为是爆后的云；而约 42 分钟前的底片那里什么都没有，不过他也说明那些帧偏暗、有雾。

![NASA/JSC 阿波罗 8 号底片 AS08-16-2650 原始扫描：半亮的地球悬在黑色太空里](../../../assets/images/blog/apollo-8-nuclear-flash-2.jpg)

*NASA 地球观测实验室的 AS08-16-2650 原始扫描。闪光只是边缘附近的一个小点——不知道在哪看，很难注意到。图源：NASA/JSC。*

## 哪些还没被证实

这个判断很强，但不是数学证明。并非所有专家都被说服：有人提出这团光也可能是镜头反射或光学扩散，而且放大后的裁切区域只有几个像素宽。Bulybenko 自己在文里对坐标和时间的误差范围写得很谨慎。如果结论成立，这将是已知唯一一张从太空拍到的地球大气层核爆照片——所以它值得被反复挑刺。

对用 API 的人来说，这个故事有意思的是流程而不是那颗弹：在一个巨大的公开影像库里长线搜索，得到几张候选底片，然后一连串独立复核。Rajkumar 自己的总结很克制——「问 Opus 5.6 要太空核试验照片，它就能找到」——模型给的是线索，不是定论。

## 想调同一个模型

`claude-opus-5-6` 在 Poixe AI 的模型表里（2026 年 12 月 28 日核对）：官方价输入 $4 / 输出 $20 每百万 token，Poixe 8 折后是 **$3.20 / $16.00**，Anthropic 兼容入口 `https://api.poixe.com`。它比 Flash 类模型贵，这种「大海捞针」仍然是人在指挥的工作流——只是如今「问一个聪明问题」的成本，已经很便宜了。

## 参考来源

- Nitarshan Rajkumar 的 X 帖（2026-12-22）：https://x.com/nitarshan/status/2135440252584055211
- The New York Times（2026-12-24）：https://www.nytimes.com/2026/12/24/science/a-new-ai-find-in-a-1968-photo-from-space-the-flash-of-a-nuclear-test.html
- The Next Web 报道：https://thenextweb.com/news/apollo-8-photo-chinese-nuclear-test-1968-claude-opus
- Ankit Panda 的复核：https://panda.substack.com/p/verifying-if-apollo-8s-crew-saw-chinas
- Viktor Bulybenko 的测量：https://github.com/vbklgd/apollo8-chinese-nuclear-test
- Rupert Deese 的分析：https://rh.deese.org/posts/apollo-8-flash/
- NASA/JSC 阿波罗 8 号底片：https://eol.jsc.nasa.gov/SearchPhotos/photo.pl?mission=AS08&roll=16&frame=2650
- Poixe AI 模型列表与价格：`https://api.poixe.com/v1/models`、`https://backend.poixe.com/api/tool/price_v2`（2026-12-28 查询）
