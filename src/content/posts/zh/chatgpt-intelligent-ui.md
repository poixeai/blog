---
title: "ChatGPT 的 Intelligent UI 是什么：OpenAI 把 Markdown 换成了类 MDX 格式，让模型自己画界面（2026 年 12 月）"
pubDatetime: 2026-12-19T05:06:00Z
modDatetime: 2026-12-19T05:06:00Z
description: "OpenAI 12 月 18 日的工程博客讲清了 ChatGPT 的新回复系统 Intelligent UI：模型用类 MDX 的 JSX 格式写界面，服务端编译、沙箱运行、移动端原生渲染，还顺手把多出来的 CPU 开销压到个位数。"
tags: [openai, chatgpt, intelligent-ui, news]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-intelligent-ui-cover.png"
---

![How we built Intelligent UI in ChatGPT — OpenAI](../../../assets/images/blog/chatgpt-intelligent-ui-cover.png)

*OpenAI 官方工程博客的封面图（openai.com，2026-12-18）。*

从 2022 年起，ChatGPT 的回答基本就是 Markdown。12 月 18 日，OpenAI 发了一篇工程博客（作者 Andrew Chen、Ethan Kay），讲清楚了取代这个默认格式的新系统：Intelligent UI——模型可以为每一条回答现做一个界面，比如讲星空拖影时给一个曝光时间滑块，教拍手节奏时给分步演示，把菜谱从 3 个贝果缩放成 7 个，或者画一张时区重叠图。

OpenAI 说这是「ChatGPT 上线以来对回复系统最大的一次改动」。下面用大白话说清楚到底改了什么。

## Intelligent UI 到底做了什么

模型回复不再只是带标题和表格的文字，而是一种 **类 MDX 格式**，由三部分组成：

- **Markdown**：普通格式化文本照旧。
- **JSX**：用 OpenAI 自己的组件库搭布局。底层原语是 `box`、`text` 这类组件，对应 HTML 里的 `div` 和 `span`；上层有 `Heading`、复选框等组件，什么属性都不传也长得对。
- **JavaScript**：用大家熟悉的 React 概念——state、绑定、回调——让结果可以交互。

它不是一个网页，而是模型针对这一条回答设计的界面，直接长在聊天里。

## 为什么不直接让模型写 HTML？

OpenAI 说最直观的捷径它先试过了：让模型直接写内联 HTML，也上线过，但有两个问题。

- **生成太慢**。哪怕一个小交互，描述布局、样式和行为都要吃掉大量 Token，所以 HTML 只留给「你先去忙、回头来看结果」的任务。
- **移动端体验差**。HTML 得塞进 WebView 渲染，多开几个 App 甚至会崩；就算显示对了，也明显像聊天里嵌了个网页。

另一头的「预制答案卡片」则是另一种极端：天气、股价这类高频问题又快又漂亮，但问题稍微一变就不好使——卡片能显示两个城市的天气，却没法并排对比。每天几十亿条消息，OpenAI 不可能提前把每种界面都设计好。

Intelligent UI 想同时拿到三样：HTML 的表达力、原生卡片的精致度、普通聊天那么快的速度。

## 一条回答是怎么被渲染出来的

回复链路上多了三层：

1. **服务端编译器**：Token 一到，就把模型输出编译成 JavaScript 程序。JSX 起始标签一写完，编译器会自动补上结束标签，客户端就能在模型还在写子节点时先把组件画出来。在服务端编译也让异步工作能提前开始——模型想放一张埃菲尔铁塔的图，只要图片标签写完，图片搜索就已启动，结果回来再补进去。
2. **客户端运行时**：执行编译好的程序，维护这条回答的本地状态，处理点击和滑块。一个自研的 reconciler 会算出界面哪部分变了，只把变化发给渲染器。
3. **平台原生渲染器**：负责把结果画出来。移动端组件直接渲染成原生视图，所以能接上系统手势、地图和图片查看器，而不是套 WebView；组件库还能免更新热推，不用发新版本 App。

## 安全和成本

运行时执行的是模型自己写的代码，所以它跑在隔离沙箱里，而不是直接跑在 chatgpt.com 上——那等于把页面的权限都给了它。沙箱没有直接外网访问能力，只暴露有限的 API，安全的 UI 更新通过 host bridge 传出去。OpenAI 说用开启了 Daybreak 的模型对它做了大规模自动化红队测试，包括往蜜罐端点传合成数据的尝试，成功的攻击都被加固到最强模型也无法再复现。

性能上的代价也是实打实的。把编译器、运行时和渲染器塞进每条请求的关键路径后，早期压测里**服务器 CPU 翻了一倍多**。OpenAI 让多个 Codex agent 并行分析各段代码，工程师几天内落地了几十项优化（不少还很隐蔽），上线时新增的 CPU 开销降到了个位数百分比。格式覆盖不到的场景，比如 3D 小游戏或 Web Audio 和弦探索器，仍然可以写内联 HTML 兜底，样式直接复用 ChatGPT 自己的。

| | Markdown | 预制卡片 | 内联 HTML | Intelligent UI |
|---|---|---|---|---|
| 模型写什么 | 文本 | 卡片参数 | 完整 HTML/JS | Markdown + JSX + JS |
| 观感 | 纯文字 | 原生、精致 | 聊天里嵌网页 | 原生、专为这条回答设计 |
| 流式 | 支持 | 快 | 慢 | 支持，组件边写边出现 |
| 移动端 | 原生 | 原生 | WebView | 原生视图 |

## 用 LLM API 的开发者和它有什么关系

Intelligent UI 是 ChatGPT 产品侧的改动，博客讲的是 ChatGPT 的回复栈，并没有把这个类 MDX 格式说成公开的 API 格式；通过 API 调用，发的还是消息，拿到的还是文本或结构化输出。想在自己 App 里实现类似效果，API 侧的对应做法是结构化输出（structured outputs）和函数调用（function calling）：让模型返回有类型的 JSON，再用你自己的 UI 组件去画。

对开发者更有参考价值的是它的架构：流式编译、给模型生成的代码套隔离沙箱、组件用原生渲染器画。越来越多做 Agent 产品的团队想要「模型自己生成界面」时，用的都是这套分工，而不是在聊天里塞一个浏览器。

## 参考来源

- [OpenAI — How we built Intelligent UI in ChatGPT](https://openai.com/index/how-we-built-intelligent-ui)（2026-12-18）
- [OpenAI Daybreak](https://openai.com/daybreak)
- [Poixe AI 文档 — 结构化输出与函数调用](https://docs.poixe.com)
- [Poixe AI 价格页](https://poixe.com/pricing)
