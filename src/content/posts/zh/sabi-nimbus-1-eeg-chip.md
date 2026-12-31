---
title: "Sabi Nimbus-1：隔着头发读脑电的非接触芯片，AI 把下一代芯片的设计周期从 9 个月压到 4 个月"
pubDatetime: 2026-12-31T08:30:00Z
modDatetime: 2026-12-31T08:30:00Z
description: "Sabi 公布 Nimbus-1 研究博客：一颗为非接触脑电设计的传感 ASIC，输入电容 0.5 pF（比 TI ADS1299 低 40 倍），噪声约 750 nVrms，Sabi 自己的模型里 1–5 mm 空气隙下可保留 71–93% 信号。第一代从规格到 GDS 用了 9 个月，靠 AI 工具加速，第二代约 4 个月。"
tags: [eeg, bci, ai-chip-design, sabi]
draft: false
ogImage: "../../../assets/images/blog/sabi-nimbus-1-eeg-chip-cover.jpg"
---

![Sabi Nimbus-1 研究博客封面：细线条勾勒的一张脸，背景是红蓝两色的柔和光晕，左上角是 sabi 标志](../../../assets/images/blog/sabi-nimbus-1-eeg-chip-cover.jpg)

*Sabi 为 Nimbus-1 研究博客配的封面图。图片来源：Sabi*

12 月 30 日（UTC），Sabi 发布了一篇很长的研究博客，讲的是它脑电帽子里的第一颗芯片 **Nimbus-1**。文章大半在讲工程上的推理：为什么把输入电容做到极低，「隔着头发读脑电」就从物理难题变成了可解的问题。最后一段说的是另一类事——第二代芯片花的不到第一代一半时间，其中很大一部分要归功于 AI 工具。

## 先说结论

- **Nimbus-1** 是一颗为电容式、非接触脑电（EEG）设计的传感 ASIC：不用涂凝胶、不贴头皮，隔着头发和几毫米空气拾取脑电信号。
- 关键数字：**输入电容 0.5 pF**（比德州仪器 2012 年那颗 ADS1299 的 20 pF 低 40 倍以上）；零间隙时整条信号链噪声约 **750 nVrms**（2–70 Hz）；中间隔 5 mm 空气时实测约 **5.5 µVrms**。
- 在 Sabi 的模型里，直径 3 cm 的极板离头皮 1–5 mm 时能保留 **71–93%** 的头皮信号；同样条件下换成 20 pF 输入的芯片只剩 **6–24%**。
- Sabi 说第一代从写规格到 GDS 版图用了 **9 个月**，第一次流片就拿到能工作的硅；第二代 **Nimbus-2 大约 4 个月**，正在送往流片。
- 目前还没有任何人头实测：没有隔着头发录到的真人脑电，也没有解码准确率。

## 为什么非要自己做一颗芯片

传统脑电要在头皮上涂导电凝胶，常常还得剃头发；消费级「干电极」头戴设备是把凸起的触点压过头发的缝隙，大部分用的还是 TI 在 2012 年发布的 ADS1299。Sabi 的说法是，瓶颈其实是一个电容：极板和头皮构成很小的一只串联电容，如果放大器输入端的电容比这只耦合电容大得多，大部分信号电压在进放大器之前就掉在空气隙上了。所以它把输入电容做到 0.5 pF，低于空气隙本身的耦合电容（1.3–6.3 pF），信号才留得住。

| | Nimbus-1 | TI ADS1299（2012） |
|---|---|---|
| 输入电容 | 0.5 pF | 20 pF |
| 1–5 mm 空气隙下保留的信号（3 cm 极板） | 71–93%（模型计算） | 20 pF 输入时 6–24%（同一模型） |
| 噪声 | 零间隙约 750 nVrms（2–70 Hz）；5 mm 空气隙实测约 5.5 µVrms | 输入短接 65 Hz 带宽下 0.14 µVrms，测试条件不同，不能直接比 |
| 接口 | SPI，最多菊花链 256 颗 | SPI，8 通道 |
| 带宽 | 可编程，70 Hz 起最高 8 kHz | 本文未列 |

表里要单独点一句：TI 的噪声数字是在输入短接、65 Hz 带宽下测的，跟 Sabi 的 2–70 Hz 不是同一套条件，不能并排当高下。Sabi 自己 5 mm 间隙的噪声大约是零间隙的 7 倍，隔着空气的代价写得很清楚。

![Sabi Nimbus-1 博客里的曲线图：纵轴是到达放大器的头皮信号比例，横轴是极板与头皮的空气隙（mm）；0.5 pF 输入在 1/3/5 mm 时保留 93%/81%/71%，20 pF 输入只有 24%/9%/6%](../../../assets/images/blog/sabi-nimbus-1-eeg-chip-2.png)

*Sabi 公布的原图：按空气平行板耦合的电容分压模型计算，输入电阻取很高。文中说空气是最坏情况，头发、汗和油脂的介电常数都比空气高，耦合会更好。图片来源：Sabi*

文章里还列了片上电路：集成主动反馈与缓冲模式的 DRL（右腿驱动）、病人保护与稳定电路，双 1.8 V / 3.3 V 供电，数字化带宽 70 Hz 到 8 kHz 可编程。公司说 Nimbus-1 是「商业上已知唯一一颗从零开始专为非接触传感设计的脑电采集 ASIC」——这句要当成公司自述看，不是第三方结论；它拿来对比的对手是一颗 2012 年的芯片。

## AI 在哪一步出力

模拟芯片设计慢，有结构性原因：调尺寸、在工艺/电压/温度各种角上重跑仿真、做版图、验证、提寄生参数，版图一改结果就回到原理图重来。Sabi 说 **AI 工具在这一圈里干了实事**——写和检查 RTL、把噪声与 corner 签核背后的仿真批量自动化、迭代 floorplan 和版图检查；规格和取舍仍然是工程师定的。公司没有说用的是哪几家工具。

两个数字最能说明问题：Nimbus-1 从规格到 GDS 用了 **9 个月**，团队很小、所有模块自研，第一次流片就成功；Nimbus-2 到同一个节点只用了 **大约 4 个月**。作为参照，Sabi 引了 2024 年 Wilson Research Group 的调研：只有 14% 的芯片项目第一次流片就成功。它给出的加速机制是复利式的——每次流片都会留下测试平台、脚本和实测硅片给下一代用，模型本身也在变好。

把「9 个月」和 AI 放在一起说的不只这一家：OpenAI 6 月说它的 Jalapeño 推理芯片从设计到量产也是 9 个月，还说是自家模型加速的。Nimbus-1 不一样的地方在领域——做的是亚微伏级的模拟前端，而不是逻辑占比高的大芯片——以及第二代比第一代确实更快。

## 还没坐实的部分

- **没有真人数据。** 71–93% 的保留率来自平行板模型的推算，不是从头皮上录出来的。Sabi 自己也说真正的数字必须来自实验。
- **Nimbus-2 在去流片的路上，不是回来的路上。** 目前只有 Nimbus-1 有能工作的硅片。
- **高密度还是路线图。** CES 2027（1 月）要展的是一台 19 个传感器、按标准 10–20 排布的原型；传感器多得多的内部数据采集版本排在 2027 年第一季度。7 万到 10 万个传感器的阵列属于 Nimbus-3 和一项文章没展开的新电路 IP。
- **解码是另一码事。** Sabi 官网说要靠「Brain Foundation Model」把脑信号映射成想法。这篇博客没有给出任何解码准确率、延迟或错误率。

## 接下来看什么

1 月的 CES 2027 是第一个公开演示节点，Nimbus-2 的实测硅片是下一个硬数字。在真正的真人头皮实测出来之前，Nimbus-1 更适合被读成一份论证扎实的模拟芯片设计成果——顺带把「AI 正在改变芯片团队的排期、不只是改人数」这件事说得挺清楚。

## 参考来源

- [Sabi Research：《Sabi's Nimbus-1 Chip》（2026 年 12 月）](https://sabi.com/blog/nimbus-1)
- [Sabi 官网产品页：Just Think（帽子、自研 ASIC 传感器、Brain Foundation Model）](https://sabi.com/)
- [Infer，2026-12-30：《Sabi says its Nimbus-1 chip can read brainwaves through hair without touching the scalp》](https://inferpress.com/p/sabi-nimbus-1)
- [Sulat，2026-12-31：《Sabi used AI to help design its brain-reading chips》](https://news.sulat.com/2026/12/31/sabi-nimbus-chip)
- [XenoSpectrum，2026 年 12 月：《Sabi Unveils Nimbus-1》（区分实测值与模型值）](https://xenospectrum.com/en/sabi-nimbus1-noncontact-eeg-chip)
- [Texas Instruments：ADS1299 数据手册](https://www.ti.com/lit/ds/symlink/ads1299.pdf)
- [Siemens Verification Horizons，2025：Why first-silicon success is getting harder for system companies（引用 2024 年 Wilson Research Group 调研）](https://blogs.sw.siemens.com/verificationhorizons/2025/09/03/why-first-silicon-success-is-getting-harder-for-system-companies)
- [Rahul Chhabra 在 X，2026-12-30：发布 Nimbus-1 研究博客](https://x.com/rahulchhabra07/status/2138334363813364153)
- [Poixe AI Blog，2026-12-29：OpenAI Jalapeño 芯片规格（用于 9 个月这一对比）](https://poixeai.github.io/blog/posts/zh/openai-jalapeno-chip-external-sales/)
