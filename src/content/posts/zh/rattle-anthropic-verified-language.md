---
title: "Anthropic 开源 Rattle：一门把证明做到机器码的类 Rust 语言，以及上线次日被挑出的 3 个 bug"
pubDatetime: 2026-12-19T06:10:00Z
modDatetime: 2026-12-19T06:10:00Z
description: "Anthropic 12 月 17 日开源 Rattle：类 Rust 的依赖类型系统语言，契约从源码一直证到 x86 机器码。目标包括 Debug 构建比 Rust 快 10 倍、验证版 zlib 比 libdeflate 快 1.5 倍、AnTT 重查 23 万条 Mathlib 定理；也写清了自己划的边界和上线次日被挑出的 3 个解析器 bug。"
tags: [anthropic, rattle, 形式化验证, rust, 编程语言]
draft: false
ogImage: "../../../assets/images/blog/rattle-cover.png"
---

![anthropics/rattle 的 GitHub 仓库页面截图（2026-12-19，11.8k 星）](../../../assets/images/blog/rattle-cover.png)

*anthropics/rattle 的 GitHub 仓库页面（2026-12-19 截取）：Apache 2.0、单次提交、约 1.18 万星。*

**2026 年 12 月 17 日**，Anthropic 在 GitHub 悄悄开源了 [Rattle](https://github.com/anthropics/rattle)（Apache 2.0）：一门类 Rust 的依赖类型系统语言。它卖的不是编译器速度，而是**从源码一直证到 CPU 上跑的每一个字节都正确的数学证明**。两天不到，仓库约 1.18 万星；一天之后，就有编译器开发者挑出了它「经过形式化验证」的解析器里的三个语法 bug。

## Rattle 是什么

README 写下的三个目标：

- **正确性**：对通用程序做端到端验证，一直做到可执行文件在目标处理器上的字节；默认内存安全，可扩展到大型系统的功能正确性证明。
- **编译快**：目标是 Debug 构建比 Rust 快 10 倍，增量构建从改代码到出二进制小于 100ms。注意原文措辞是 *aims for*——这是目标，不是测出来的成绩。
- **产物快**：经过完整验证的自举 O3 后端，官方说可与 LLVM O3 竞争。

仓库是三件套，互相咬合：

| 目录 | 是什么 |
|---|---|
| `rattle/` | 语言本体、自举编译器、程序逻辑与标准库 |
| `antt/` | 依赖类型证明助手 AnTT，契约和证明都写在里面（用 Rust 实现） |
| `x86-model/` | x86 处理器（x86-TSO）与 Linux 进程的形式化模型，Lean 与 AnTT 两版 |

函数用 `requires`/`ensures` 写契约。README 的例子是 `Vec` 的下标访问：调用方证明下标不越界，实现里的边界检查就能省掉。编译器前端（源码到 MIR）目前没有形式语义，因此被信任；被验证的后端把证明从 MIR 送到 x86 可执行文件。编译器本身用 Rattle 写、从 AnTT 自举——**12 核 32GB 需要 4–6 小时**，依赖 rustup 和 Bazel；改完编译器重新自举约 45 分钟。

## 已经跑通的东西

- 一个经端到端验证的小表达式语言→x86 编译器：Linux 加载并运行它产出的字节，打印的就是解释器返回的值。
- 一个**经验证的 zlib**：官方初步基准里，整文件解压比未验证的 libdeflate 快约 **1.5 倍**；三个实现满足同一份 500 行规格，连内联 AVX-512 汇编都被证明。
- 一个光线追踪器：从实数意义上的渲染方程，一路证到浮点、SIMD 和线程。
- **AnTT**：翻译并重查了 **23 万条以上** Lean Mathlib 定理；还把一篇现有的广义黎曼猜想 Lean 证明（基于 Levent Alpöge 与 Claude 的合作）转成 1.4 GB AnTT 证明项并通过校验——官方注明尚未同行评审。
- **x86 模型**：Lean 版可执行，能在 4 核上从复位把 Linux 启动到 shell，跑 GCC、Python、带 JIT 的 Java、nginx、Doom，甚至 Lean 自己。
- 仓库里的 `skills/` 文件夹：内置 Agent Skills，给 Claude 等模型直接调用工具链。

## 官方自己写下的限制

README 顶部就是一句：**Research preview. Not maintained and not accepting contributions**，以及未经安全审计的警告。threat model 文档写得更直白：

- **AnTT 内核和精化器是全新的，没有任何人逐行读过内核**；AnTT 目前未经验证。
- 已知漏洞：过期缓存曾让错误的契约通过；自定义公理可能被误读；构建过程中改文件可能验到旧文本。
- 前端是「尽力而为」，会静默错编译部分程序；AI agent 的审计在前端、FFI 和契约里找到数十个 bug，一些仍未列出。
- x86/Linux 模型是测试过、而非证明与真实硬件一致，运行时也不检查这些假设。
- 只支持无 glibc 的 x86-64 Linux；Bazel 单仓、没有包注册中心；发布的 `rattle` 可执行文件静态链接了 AnTT 和 musl，本身未被验证。

## 上线次日，验证过的解析器被挑出 3 个 bug

12 月 18–19 日，编译器开发者 Modestas Valauskas 发博客列出 Rattle 语法层的三个 bug，每个都配了一个只差几个 token 的对照程序：

- `match` 分支前的属性提示 `#[allow(unreachable_patterns)]` 后面跟字符字面量 `'a'` 会被拒，换成 `1` 就通过。
- `trait Shown: spec {}` 被拒，在 `spec` 后面加个 `Sized` 就通过。
- `impl Copy` 返回类型后跟目标条款 `for "x86-64-v3"` 被拒，同一位置换成 `ensures` 就通过。

他的总结才是重点：解析器被证明「符合规格」，但规格本身是一段程序，它表达的意思和作者本意略有出入。形式化验证能证明解析器按规格办事，证明不了规格写的就是你想要的东西。

## 为什么值得看

如果以后大部分代码由 LLM 写，人逐行 review 就跟不上了。Rattle 押的是反向契约：人只写那一小段 `requires`/`ensures`，证明交给一群 Agent 去补，证不过编译器就不让过。这种非黑即白的反馈，本身也是训练代码模型时稀缺的奖励信号。

今天它还是研究预览：10 倍和 100ms 是目标，自举要几小时，内核没人读完，解析器还有 bug。但方向很清楚——把证明当作构建产物、把证明助手做成给 Agent 用的工具，这是目前最具体的一次下注：下一代编程语言是给写代码的机器设计的，不是给读代码的人设计的。

## 参考来源

- GitHub `anthropics/rattle` 的 README 与 `rattle/docs/THREAT_MODEL.md`：https://github.com/anthropics/rattle （2026-12-19 访问）
- Modestas Valauskas, "Three bugs in Anthropic's verified Rattle parser"（2026-12-18/19）：https://modulovalue.com/blog/bugs-in-a-verified-parser/
- GitHub API 仓库元数据，查询于 2026-12-19
