---
title: "Claude Code 内存和 CPU 降 40%：Bun 1.5 AOT 编译到底改了什么（2026）"
pubDatetime: 2026-12-25T12:13:00Z
modDatetime: 2026-12-25T12:13:00Z
description: "Bun 1.5 于 2026 年 12 月 18 日发布，带来 AOT 编译器 bun compile。Claude Code 从 v2.1.339 起换成 AOT 二进制，内存降 40%、CPU 降 40%、启动快 20%、体积小 22%。各平台实测数字、工作原理、几个坑，以及它并不会改你的 API 账单。"
tags: [bun, claude-code, bun-compile, performance, aot]
draft: false
ogImage: "../../../assets/images/blog/claude-code-memory-bun-aot-cover.png"
---

![Bun 1.5 官方发布图：Compile TypeScript to machine code](../../../assets/images/blog/claude-code-memory-bun-aot-cover.png)

*Bun 1.5 官方发布图（bun.sh/blog/bun-v1.5，2026-12-18）。*

Claude Code 从 **v2.1.339** 起悄悄变轻了，官方解释在 **2026 年 12 月 18 日** 的 **Bun 1.5** 发布文里：Claude Code 不再跑在 Bun 的 JIT 上，改成发布**提前编译（AOT）的二进制**。

![Bun 博客原图：AOT 编译让 Claude Code 内存和 CPU 降 40%](../../../assets/images/blog/claude-code-memory-bun-aot-2.png)

*Bun 官方图表：Claude Code 在 v2.1.339 前后的内存与 CPU（p50，19 小时内的交互会话，对比 2.1.337）。*

## Bun 公布的数字

- **内存 −40%、CPU −40%、启动快 20%、二进制小 22%**（交互会话口径）。
- 分平台：Linux 254 MiB（−41%）、Windows 239 MiB（−40%）、macOS 135 MiB（−59%）。
- CPU（按 API 调用之间平均）：Windows 单核 3.0%（−40%）、Linux 2.6%（−44%）、macOS 2.3%（−43%）。
- 口径：每个版本最忙的那天、19 小时内的会话；内存 macOS 记 footprint、其他系记 RSS。

这是**本地客户端**的优化。如果你觉得长会话里终端没那么卡了，原因在这。查版本用 `claude --version`：**低于 2.1.339 就还没有 AOT**；2026-12-25 查 npm 最新是 **2.1.358**。升级用 `npm install -g @anthropic-ai/claude-code@latest`，或者你原来用哪种安装方式就照它升级。

## bun compile 怎么工作

Bun 1.5 的主打功能是整个语言的提前编译器：

```bash
bun compile ./server.ts
./server
```

或者用 API：

```js
await Bun.build({
  entrypoints: ["./server.ts"],
  compile: { aot: true, outfile: "./server" },
});
```

JS 程序每次启动都要解析、解释、再把热路径 JIT 编译一遍，进程退出全丢掉；`bun compile` 把这件事挪到构建时做一次。npm 包、CommonJS、proxy 和 `any` 照常可用，TypeScript 类型会被检查并用来生成更快的代码。

Bun 自己测的数字：编译后的 Express 服务器启动 **22 ms**（Bun JIT 78 ms、Node.js 26 是 112 ms），内存少 39%；把 TypeScript 6 的 `tsc` 编译后比 JIT 快 3.4 倍（5.2 秒 vs 17.9 秒）。另外 Bun 现在自带类型检查、lint 和格式化（`bun check`、`bun lint`、`bun fmt`），`bun test` 能直接跑 Vitest 的测试文件。

## 上手前要知道的三个坑

1. **预热之后 AOT 不一定更快**：Bun 自己的基准写得很诚实——跑热之后 AOT 吞吐比 JIT **低 11%**。AOT 赢在冷启动、内存、CPU 和分发体积，不是长驻服务的免费提速。
2. **Bun 1.5 有破坏性变更**：`Bun.serve()` 和 `bun build` 默认变 production；`bun test` 里的异步断言要加 `await`。Windows 上 libuv 换成 IOCP，依赖更多 libuv 能力的原生插件（zeromq 6、deasync）在 Windows 上不再可用。
3. **图是单版本对比**：默认只展示 p50，基线是 2.1.337；macOS 内存数字好看，部分原因是那边用的是 footprint 口径而不是 RSS。

## 会影响 Claude Code 的账单吗

不会。内存和 CPU 是本地成本，token 花费没变。把 Claude Code 接到 **Poixe AI**（`ANTHROPIC_BASE_URL=https://api.poixe.com`、`ANTHROPIC_AUTH_TOKEN`，Anthropic 协议不带 `/v1`）依然按官方价 8.0 折计费：`claude-sonnet-5-6` 每百万 token $1.60 / $8.00，`claude-opus-5-6` 是 $3.20 / $16.00；2026-12-25 实测 `/v1/models` 共 **188 个 ID**，$5 起充。运行时省下来的好处，是同一台笔记本能多开一个会话——而这恰好是账单里更好解决的那一半。

## TL;DR

- Bun 1.5（2026-12-18）新增 AOT 编译器 `bun compile`；Claude Code 自 **v2.1.339** 起是 AOT 二进制（当前 2.1.358，2026-12-25）。
- 数字：内存 −40%、CPU −40%、启动快 20%、体积小 22%；macOS 内存 −59%、Linux −41%、Windows −40%。
- 坑：预热后吞吐低 11%；Bun 1.5 有破坏性默认值；Windows 去掉 libuv。
- 账单不变：Poixe 的 8.0 折管的是 token，不是本地运行时。

## 参考来源

- [Bun 1.5](https://bun.sh/blog/bun-v1.5)（2026-12-18：`bun compile`、Claude Code AOT 数据、启动/内存/CPU 表、破坏性变更）
- `https://registry.npmjs.org/bun` — bun 1.5.0 发布于 2026-12-18T22:12:44Z，latest 1.5.0（2026-12-25 读取）
- `https://registry.npmjs.org/@anthropic-ai/claude-code` — latest 2.1.358（2026-12-25 读取）
- [Bun 文档 · AOT 编译器](https://bun.sh/docs/compiler/aot)
- `https://api.poixe.com/v1/models`（188 个 ID，2026-12-25 读取）与 [Poixe AI 文档 · 模型计费](https://docs.poixe.com/cn/docs/models-pricing/pricing)
