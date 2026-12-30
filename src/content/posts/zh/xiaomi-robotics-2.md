---
title: "小米发布 Xiaomi-Robotics-2：一套权重做 200+ 开放任务，工厂连折 3294 个料箱 20 小时；权重和 API 还没放出来（2026-12-30）"
pubDatetime: 2026-12-30T11:15:00Z
modDatetime: 2026-12-30T11:15:00Z
description: "小米机器人 12 月 30 日发布 Xiaomi-Robotics-2：不微调一个模型一套权重完成 200+ 开放任务，48 项评测平均进度 78.1%、成功率 54.2%，汽车工厂两台机器人连续 20 小时折了 3294 个料箱，RoboCasa365 拿 69.2%。但 GitHub 仓库只有 README 和 LICENSE，权重、论文、API 全是 Coming soon。"
tags: [xiaomi, robotics, embodied-ai, open-weights]
draft: false
ogImage: "../../../assets/images/blog/xiaomi-robotics-2-cover.png"
---

![Xiaomi-Robotics-2 官方页面头部：研究 · 2026.12.30，Report / Code / Hugging Face / ModelScope 四个按钮](../../../assets/images/blog/xiaomi-robotics-2-cover.png)

*robotics.xiaomi.com 上的 Xiaomi-Robotics-2 页面，发布于 2026-12-30。*

小米机器人 12 月 30 日发布了 **Xiaomi-Robotics-2**（简称 XR-2），卖点就一句：一个模型、一套权重、不微调，在没见过的房间里也能按自然语言干完 200 多个任务。官方说模型"将在不久的将来开源"并提供 API 服务——但截至今天，权重和 API 都还不存在。

## 先看数字

| 官方口径 | 数字 |
|---|---|
| 不额外微调完成的开放任务 | 200+ |
| 48 项开放任务评测：平均进度 / 成功率 | 78.1% / 54.2% |
| 六项复杂操作任务，每项不足 2 小时微调数据 | 平均成功率是 XR-1 和 π0.5 的 2 倍以上 |
| 同六项任务，数据量对齐到基线 5 倍（不足 10 小时） | 追平 XR-1 和 π0.5 |
| 小米汽车超级工厂折料箱工位 | 2 台机器人、连续 20 小时、3294 个料箱 |
| 家庭衣物送洗与收纳（取衣→洗衣机→取出→折叠/悬挂→入柜） | 超过 25 分钟，全程无人干预 |

![官方页面的三张数字卡片：200+ 开放任务、>2× 成功率、20 小时工厂连续作业](../../../assets/images/blog/xiaomi-robotics-2-2.png)

*官网首屏下方的三张数字卡，截于 2026-12-30。*

## "开箱即用"测的是什么

48 项评测覆盖六个维度：物体移位、位置对齐、姿态调整、关节机构操作、物体形状调整、工具使用。另外官方列了 7 个"训练数据里没有机器人做过这件事"的真实任务：从 3D 打印机里取成品、推手推车、开水龙头、给人梳头、用电热水壶、拖地、取快递。

"低成本适配"那组实验，挑了纸盒关闭、衣服翻面、手机装盒、电饭锅盛米、垃圾清理、工具箱装箱六项任务，把 XR-2 和基线都按全量数据（每项不足 10 小时）和 20% 数据（每项不足 2 小时）分别微调：20% 数据时 XR-2 平均成功率是 XR-1 和 π0.5 的两倍以上；全量数据时打平。

第三方榜单小米报了三个第一：RoboCasa365 69.2% 平均任务成功率（Non-agentic 榜），比 XR-1 高 11.8 个百分点——同一页注明 RoboCasa365 官方团队的评测里 GPT-6.2-Astra 是 59.0%、Claude Opus 5.5 是 28.0%；HumanoidDojo 30.8% 排第一（公寓、办公、零售、工业四类场景共 40 项任务）；Loco-Mani Arena 47.9% 排第一（234 项任务）。

## 模型怎么搭的

XR-2 用视觉语言模型（VLM）做主干、Diffusion Transformer 做动作解码头，流匹配生成连续动作块。三个设计点值得记：

- **多帧上下文**：模型能看到历史观测，用来区分视觉上相似的任务阶段，还能自己纠错——官方举的例子是机械臂伸得太短抓空了，下一轮会主动伸远一点。
- **语言动作预测**：平移旋转、抓取释放等动作写成结构化文本，直接对 VLM 主干做 next-token 监督，这样人类第一视角（Ego）、UMI、20 多种机器人硬件配置的数据才能进同一个表示。
- **异步预填充**：百亿参数模型带长历史，闭环控制根本来不及，所以历史上下文趁机器人执行上一段动作时预先编码进 KV Cache。

## 现在到底放出了什么

这里开始变薄：GitHub 仓库 `XiaomiRobotics/Xiaomi-Robotics-2` 是 Apache-2.0，但里面只有两个文件——`README.md` 和 `LICENSE`。README 顶部三个徽章写着 "Paper — Coming Soon"、"Hugging Face — Coming Soon"、"ModelScope — Coming Soon"，更新日志只有一条 12 月 30 日放技术博客。官网导航栏那个 "API ↗" 点开是占位链接（`href="#"`，提示 Coming soon）。

页面结尾写的是"我们将在不久的将来开源模型，并提供 API 服务"，合作邮箱 mi-robotics@xiaomi.com。12 月 30 日 19:06（CST）查的时候，这个仓库 18 star，没有任何权重下载入口。

另外 54.2% 这个成功率也值得直白地读一遍：48 项开放任务里大约每两项就有一项没做成。相比 XR-1 确实是台阶式提升（上一代这类开放任务基本做不了），但离"放家里随便用"还远；20 小时工厂作业是折料箱工位，窄而重复，不等于通用产线工人；家庭那段演示还要靠大语言模型做任务规划。

## 对买 API 的人有意义吗

暂时没有。2026 年 12 月 30 日 `GET https://api.poixe.com/v1/models` 返回 188 个模型 ID（Claude、GPT、Gemini、DeepSeek、Qwen、Kimi、Grok 和图像模型），没有任何小米或机器人模型——小米也确实还没公布端点、价格和模型卡。今天想试 XR-2，只能等 README 里那两个 Coming soon。等 API 真出来，要比较的不是每 token 多少钱，而是每个任务多少钱、成功率多少：这类模型按推理时长计费，小米自己在页面上也是用"每小时折多少个箱子"衡量价值。

## 参考来源

- 小米机器人技术博客（2026-12-30）：https://robotics.xiaomi.com/zh/xiaomi-robotics-2.html
- GitHub 仓库（Apache-2.0，只有 README 与 LICENSE）：https://github.com/XiaomiRobotics/Xiaomi-Robotics-2
- RoboCasa365 榜单：https://robocasa.ai/leaderboard.html
- HumanoidDojo 榜单：https://humanoiddojo.github.io/leaderboard/
- Loco-Mani Arena 榜单：https://locomanilab.github.io/leaderboard.html
- Poixe 模型列表与价格：https://api.poixe.com/v1/models 、https://poixe.com/pricing
