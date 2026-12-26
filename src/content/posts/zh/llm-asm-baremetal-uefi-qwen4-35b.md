---
title: "llm.asm 实测：不装 Linux、不装 CUDA，一张 RTX 3090 跑 Qwen4-35B-A3B 跑到 149 tok/s（2026 年 12 月）"
pubDatetime: 2026-12-26T00:10:00Z
modDatetime: 2026-12-26T00:10:00Z
description: "一个 GitHub 项目从 UEFI 直接进 Ring 0，不装 Linux 内核、不装 CUDA、不装 NVIDIA 驱动，就用一张 RTX 3090 跑 35B MoE 模型。实测数字、装机要多少内存、那份禁止 Anthropic 使用的许可证，以及几个必须先看的坑。"
tags: [local-llm, qwen, bare-metal, gpu, open-source]
draft: false
ogImage: "../../../assets/images/blog/llm-asm-baremetal-cover.png"
---

![llm.asm 在 1280x800 UEFI 帧缓冲里跑 Qwen4-35B-A3B，右侧是 nvtop 风格 GPU HUD，显示 149.0 tok/s](../../../assets/images/blog/llm-asm-baremetal-cover.png)

*llm.asm 官方截图：左边聊天，右边是 nvtop 风格 GPU 仪表，显存占用 22,398 / 24,576 MiB，速度 149.0 tok/s。来源：[github.com/alesha-pro/llm.asm](https://github.com/alesha-pro/llm.asm)。*

大多数本地模型的启动流程是 Python + PyTorch + CUDA runtime + 内核驱动，然后才吐出第一个 token。**llm.asm** 把这一整摞全删了：它从 UEFI 直接进 x86-64 Ring 0，自己初始化 RTX 3090 的页表和固件握手，然后在 1280×800 的帧缓冲里跑 **Qwen4-35B-A3B** —— 没有 Linux、没有 `nvidia.ko`、没有 CUDA、也没有 `libc`。

仓库是 `alesha-pro/llm.asm`，作者 Alexey Fateev。GitHub API 在 **2026-12-26** 显示 **9,547 star**、1,414 fork、74 个 open issue，仓库建于 2026-11-25，最后一次推送是 2026-12-25。XERJ 在 12 月 24 日报道过它，当时是 9,482 star。

## 它到底启动了什么

- **引导器**：纯 NASM 写的 UEFI Ring-0 loader（`loader.asm`），手工建私有页表、PCIe BAR0、VBIOS `FWSEC-FRTS`、SEC2、R610 GSP-RM 固件、Ampere `GMMU v2`，以及 `0xC7C0` 计算通道 / `0xC7B5` DMA 通道。
- **内核**：**26,641** 条手写的 128 位 SM86 SASS 指令槽，仓库自称调度器违规为 **0**，涵盖 DP4A 量化 GEMV、HMMA/IMMA Tensor Core prefill、split-K attention、Gated DeltaNet 递推和 MoE 路由。
- **模型**：`Qwen4-35B-A3B` 用 `UD-IQ4_XS`，外加一张 **11 GiB 的 PLE n-gram 表**（通过 `EFI_BLOCK_IO_PROTOCOL` 流式读取）、MTP 头 `blk.40`，还有 **65,536 token 的 FP16 KV cache**，全部塞在 **22,398 / 24,576 MiB** 显存里。

## 它报出来的数字

以下都来自项目 README（单张 RTX 3090，24 GB），是作者自报，没有第三方复现。

| 指标（Qwen4-35B-A3B，64K FP16 KV） | 结果 |
|---|---|
| 短上下文解码 | 145–150 tok/s（README 峰值 153.5 tok/s） |
| 截图里的 HUD | 149.0 tok/s，PEAK 150.6 |
| 长上下文（12.2K ctx）解码 | 134.8 tok/s |
| Prompt prefill（`pp512`） | 3,093 tok/s |
| 64K 上下文时显存 | 22,398 / 24,576 MiB |

仓库同时放了同样内核的 Linux 静态 ELF 版本做对比：在 `Qwen3.5-35B-A3B` `Q4_K_M` 上，它声称比 `llama.cpp` CUDA **解码快 46.3%、prefill 快 9.8%**（`tg64` 224.55 tok/s，prefill 5,609.5 tok/s）。小模型 `Qwen3-0.6B` `Q8_0` 裸机跑 711.3 tok/s。

## 想跑起来需要什么

- **显卡**：RTX 3090（24 GB，Ampere SM86）。仓库里带了 Ada `SM89` 的移植说明，再新的架构没覆盖。
- **系统内存**：Qwen4-35B-A3B 镜像要在内存里放一份 **19.1 GiB 的 GGUF** 加一份 **10.7 GiB 的 PLE 分片**，大约要 **30.4 GiB（31,100 MiB）**——32 GB 的机器只有在固件留够余量时才跑得动，48 GB 才稳。走单 GGUF 的 `Qwen3.5-35B-A3B`（20.5 GiB）则 32 GB 够用。
- **编译机**：不需要 `gcc`、`clang`、`libc` 或 CUDA toolkit。

## 不只是个演示：内嵌 Tiny C 和热重载

Ring 0 里还塞了一个 **Tiny C 编译器**，不到 1 毫秒就能把 Standard-C 子集编成带边界检查的字节码，跑在 **32 KiB 代码 / 32 KiB 数据**的沙箱里，带 50 万步上限；另有一个 16 槽的 RAM 文件系统，提供 `app_write`、`app_read`、`app_list`、`app_run`。模型用这些工具边生成 token 边写应用、**热重载**，编译失败也不会覆盖正在跑的程序。

界面是约 22 Hz 的分屏：左边聊天，右边切 `nvtop` 仪表（F1）、应用启动器（F2）或运行中的应用（F3）。`/effort off|low|high|xhigh` 可以开关可见推理过程而不清 KV cache；纯 NASM 的 TCP/IPv4 协议栈挂在 e1000 上，在 8080 端口提供 **OpenAI 兼容的 HTTP/SSE API 和网页 UI**。

![同一台 llm.asm 机器在 Ring 0 里热重载一个 3D 线框应用，138.8 tok/s](../../../assets/images/blog/llm-asm-baremetal-2.png)

*同一套环境 138.8 tok/s：模型调用 `app_write("cube3d")`，右侧面板热重载了一个编好的 C 应用。来源：[github.com/alesha-pro/llm.asm](https://github.com/alesha-pro/llm.asm)。*

## 几个必须先看的坑

- **Ring 0 直接联网，风险是真实的。** 这里没有操作系统沙箱：8080 端口对外一开，就是和固件级加载器同一权限的东西在接请求。当玩具玩可以，别映射到公网。
- **只支持 Ampere，而且是手写。** 手写 SASS 换一代显卡就得重来一遍。
- **性能数字目前只有作者一方。** 到 2026-12-26 没有看到第三方复现。
- **自动化之前先看许可证。** 许可证是 **MITNC-1.0**——MIT 加一条「No Claude」排除条款。第 2 条把 Anthropic PBC 及其关联方列为 Excluded Party，明确点名 Claude、Claude Code、ClaudeBot 和 Anthropic 拥有或运营的「任何自动化系统」，保留全部权利并禁止转给他们。GitHub API 因为这不是 SPDX 标准许可证而显示 `NOASSERTION`。如果你的仓库在 CI 里用 Claude Code 做总结，这条要先读。

## 电费 vs 按 token 付

按 149 tok/s 算，一百万输出 token 要 **1.86 小时**（6,711 秒）。HUD 上显示的是 350 W 的 boost 状态，也就是约 **0.65 度电**——按 0.10–0.15 美元/度算，**0.07–0.10 美元**，没算显卡本身、散热和你自己的时间。

对比一下 Poixe AI 在 2026-12-26 的价格（官方标价 × 平台 0.8 折扣），同量级的模型：

| 模型 | 输入 $/百万 token | 输出 $/百万 token |
|---|---:|---:|
| `qwen3-30b-a3b` | 0.080 | 0.328 |
| `gpt-oss-120b` | 0.120 | 0.480 |
| `qwen3-235b-a22b` | 0.216 | 0.880 |
| `deepseek-v4-flash` | 0.239 | 0.955 |
| `gemini-3.8-flash` | 0.600 | 3.000 |

重点不是「本地便宜 3–5 倍」，而是按 API 的重度用量算，一个月也省不出一张显卡。如果只是要 token，[Poixe AI](https://poixe.com/pricing) 在 2026-12-26 的 `/v1/models` 返回 **188 个模型 id**，免费页写了约 **106 个免费模型**（覆盖率「57%+」），按官方价 0.8 计费（八折），**5 美元起充**，OpenAI 兼容入口是 `https://api.poixe.com/v1`（Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`）。裸机玩具值得玩，干活还是按 token 买。

## 参考来源

- alesha-pro/llm.asm（README、性能表、启动与构建说明）：https://github.com/alesha-pro/llm.asm
- 仓库元数据（9,547 star、1,414 fork、74 个 open issue，2026-11-25 创建，2026-12-25 最后推送），2026-12-26 查询：https://api.github.com/repos/alesha-pro/llm.asm
- llm.asm 许可证 MITNC-1.0 第 2 条「No Claude Exclusion」：https://github.com/alesha-pro/llm.asm/blob/main/LICENSE
- XERJ《llm.asm: bare-metal UEFI Ring-0 AI OS》（2026-12-24）：https://xerj.org/science/llm-asm-bare-metal-ai-os
- Poixe AI 模型列表（2026-12-26 `/v1/models` 共 188 个）与价格数据（`backend.poixe.com/api/tool/price_v2`，0.8 档）：https://api.poixe.com/v1/models · https://poixe.com/pricing
- Poixe AI 免费模型页（57%+ 免费）：https://poixe.com/products/free
