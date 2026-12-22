---
title: "Claude 3D Builds 测试版上线：一句话生成可 3D 打印的模型，支持 STL / 3MF / STEP 导出，仅 Pro、Max、Ultra 可用（2026 年 12 月）"
pubDatetime: 2026-12-22T09:20:00Z
modDatetime: 2026-12-22T09:20:00Z
description: "Anthropic 于 2026 年 12 月 21 日开放 Claude 3D Builds 测试版：用一句话、照片、草图或 CAD 文件生成可编辑的 3D 模型，聊天里改、跑压力测试估算、导出 STL/3MF/STEP。仅 Claude Pro、Max、Ultra 订阅可用，计入套餐用量上限，没有独立 API，需要开启云端代码执行与文件创建。"
tags: [claude, anthropic, claude-3d-builds, 3d-printing, product-launch]
draft: false
ogImage: "../../../assets/images/blog/claude-3d-builds-beta-cover.jpg"
---

![Claude 3D Builds 中的壁挂 LED 显示屏：编辑器、爆炸视图与压力测试三种视图](../../../assets/images/blog/claude-3d-builds-beta-cover.jpg)

*Anthropic 官方配图：同一个壁挂 LED 显示屏在 Claude 3D Builds 里的编辑器、拆解视图与压力测试（claude.com，2026 年 12 月 21 日）。*

Anthropic 在 2026 年 12 月 21 日开放了 **Claude 3D Builds** 测试版 —— 一种新的 artifact 类型，把文字描述、照片、草图或 CAD 文件变成可编辑的 3D 模型，可以在 Claude 里直接模拟、做压力测试，再导出打印或拿去别的 CAD 软件。它向 **Pro、Max、Ultra** 订阅用户开放，官方把它定位成同日发布的 **Claude Opus 5.6 与 Sonnet 5.6** 在视觉推理和空间感知上进步的展示。

注意「新的 artifact 类型」这个说法：它不是一个 API 功能，只在 Claude 应用里跑，而且每个设计都计入你套餐的用量上限。

## 具体能做什么

官方把流程分成三步：**Design it、Try it、Build it**。

| 阶段 | 你能得到什么 |
|---|---|
| Design it | 从文字、照片、草图或上传的 CAD 文件开始。在对话里提修改要求，用 Change 圈出位置改，在 Parts 里填精确尺寸，也能手动画、测量、剖切或爆炸视图，还能回退到之前的版本 |
| Try it | Try it 在带物理模拟的场景里试运行；**压力测试**会估算某个零件在负载下可能在哪里弯折或断裂 |
| Build it | 给出零件清单和组装步骤、打印床视图，并支持导出 **STL**、**3MF**（含颜色与打印设置）或给 CAD 软件用的 **STEP** |

官方示例从「窗下 48×28 英寸的两层矮书架，附购物清单和组装步骤」到「会走会扇翅膀、露出齿轮的独角兽」都有。上面的截图是一块显示时间、天气和下一班列车的壁挂 LED 显示屏。

## 怎么开始

![claude.com 上的 Claude 3D Builds 公告页，2026 年 12 月 21 日发布](../../../assets/images/blog/claude-3d-builds-beta-2.png)

*claude.com 上的 Claude 3D Builds 公告页（2026 年 12 月 21 日）。*

1. 在 **Settings → Capabilities** 里打开**云端代码执行**和**文件创建**（帮助中心里这一项叫「Create and edit files」）。不开的话 Claude 建不了模型。
2. 在对话里让 Claude 用 3D Builds，或者把鼠标移到侧栏的 **Your library** / **Artifacts** 上，点 **+** 选 **3D Builds**。
3. 说清楚这个东西做什么用、必须满足哪些尺寸、你打算怎么做。有照片或草图就附上，Claude 可能会问你有哪台打印机或什么工具。

帮助中心的可用性说明：网页版和 Claude Desktop 体验最好，iOS 和 Android 也能用，但在 iPhone、iPad 和 Safari 上需要 **iOS 或 Safari 26.2 及以上**。按钮和菜单目前只有英文，但可以用其他语言对话。第一个设计「通常要几分钟」，复杂的更久。

## 导入与导出格式

| 格式 | 用途 | 注意 |
|---|---|---|
| STL | 多数 3D 软件（只有形状） | 不带颜色和打印设置 |
| 3MF | 3D 打印，带颜色和打印设置 | — |
| STEP | 拿到其他 CAD 软件里打开 | 只有形状、**没有特征历史**；扫描、雕塑这类网格不能导出 STEP |

打印流程是 **Build it → View bed → 选打印机 → Download 3MF → 打开切片软件 → 需要的话开支撑**。也可以把 STEP、STL、3MF、OBJ 文件拖到打开的设计上继续改，或在对话里附 DXF、SVG；STEP 最大支持 **400 MB**（大文件会慢）。其他 CAD 格式不支持，先用你的 CAD 软件导出 STEP。

## 用之前要知道的限制

- **用量。** 3D Builds 计入套餐用量上限，官方明说「每个设计比普通对话用得多」。反复迭代比文本任务更吃 Pro 套餐的额度。（Anthropic 的付费档年末 2 倍用量活动是 12 月 21 日到 1 月 3 日，时间上正好搭上。）
- **压力测试只是估算。** 官方自己的提醒是：压力测试一次只检查**一个零件**，不考虑连接处、倾覆和突然冲击，也未必完整模拟打印填充率。任何承重或影响安全的部件，都要在现实里测试并由有资质的人复核。
- **内容拒绝。** Claude 被设计为拒绝武器或武器零件（包括复制品、道具和等比例模型），也拒绝受版权保护的角色。
- **删掉的零件可能残留在 STEP 里。** Anthropic 说 STEP 导出可能保留一点已删除零件的数据；涉密的话改分享 STL 或 3MF。
- **分享不等于能导出。** 只读链接或公开链接无法导出设计，但有 3D Builds 权限的人可能可以复制一份再导出。
- **大设计会慢，甚至打不开**，手机上尤其明显。

## 有没有 API 或单独定价？

发布当天没有。Anthropic 的 changelog、产品文章和帮助中心都说 3D Builds 是 **Pro、Max、Ultra 套餐**在 Claude 应用里的功能；没有独立端点、没有按模型计费、也没有额度包，API 文档里查不到它。换句话说，通过 API 调 Claude（Anthropic 直连，或 Poixe AI 这类网关）拿到的是模型本身（Opus 5.6 与 Sonnet 5.6 已上 Poixe，按官方价 8 折计费），不含 3D Builds 这个 artifact。

## 第三方怎么看

TechCrunch 的报道（TechOrange 转述）提到它能编辑、分享和导出模型，并指出严格来说这「算不上一项全新能力」，实际效果能否和在专业 CAD 软件里比还不好说。这个评价算中肯：Anthropic 自己的压力测试免责声明和「一次只测一个零件」的限制说明，它是给可打印物件用的消费级 CAD 助手，不是 CAD 工作站或认证有限元分析的替代品。

但对一个想打印「卡在 25 mm 桌沿上的耳机挂钩」或做书架纸模的 Pro 订阅者来说，描述 → 调整 → 导出这条闭环的实用之处在于：设计就在你本来就在用的对话里。

## 常见问题

**谁能用 Claude 3D Builds？** Pro、Max、Ultra 订阅用户，测试版，网页、桌面端、iOS 和 Android 都能用（苹果设备需要 iOS/Safari 26.2 以上）。

**能用 API 调 Claude 3D Builds 吗？** 不能 —— 截至 2026 年 12 月 22 日没有公开 API 端点和价格。它是 Claude 应用里的 artifact，计入套餐用量。

**能导出什么文件？** STL、3MF 和 STEP。STEP 只导出形状、不带特征历史；扫描和雕塑类网格不能导出 STEP。

**压力测试能当工程验证吗？** 不能。Anthropic 说这是早期估算，一次一个零件，不含连接处、倾覆、冲击和填充细节。

## 参考来源

- [Claude Changelog：Introducing Claude 3D Builds, now in beta](https://claude.com/changelog/design-3d-parts-in-claude)（2026 年 12 月 21 日）
- [Claude：Turn ideas into physical objects with Claude 3D Builds](https://claude.com/resources/articles/claude-3d-builds)（2026 年 12 月 21 日）
- [Claude Help Center：Get started with Claude 3D Builds](https://support.claude.com/en/articles/19151300)（2026 年 12 月 21 日更新）
- [TechOrange：Claude Opus 5.6、Sonnet 5.6 登場（2026 年 12 月 22 日）](https://techorange.com/2026/12/22/claude-opus-sonnet-5-6-launch)，转述 TechCrunch 的保留意见
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（188 个 ID，2026 年 12 月 22 日）与 [价格页](https://poixe.com/pricing)
- 站内相关：[Claude Opus 5.6 API 价格](/blog/posts/zh/claude-opus-5-6-api-pricing/)、[Claude 2 倍用量活动](/blog/posts/zh/claude-holiday-2x-usage-2026/)
