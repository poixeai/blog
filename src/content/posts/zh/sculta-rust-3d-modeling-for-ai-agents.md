---
title: "Sculta：1.7 MB 的纯 Rust 建模引擎，给 AI agent 用的「无头 Blender」替代品（2026）"
pubDatetime: 2026-12-21T14:20:00Z
modDatetime: 2026-12-21T14:20:00Z
description: "Sculta 是 GPL-3.0 协议的 Rust 3D 建模引擎，为 agent 设计：声明式 Sculta-Pipe 语言、流形 CSG 布尔、零 GPU 四视图渲染器，以及只有 4 个工具的 MCP 服务。19 天 3.49 万 star，自测比 Blender 5.3 无头模式少用 3.5 倍输出 Token——以及 README 没放在前面的几个坑。"
tags: [sculta, rust, 3d, mcp, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/sculta-rust-3d-modeling-for-ai-agents-cover.png"
---

![wrong-nebula/sculta 的 GitHub 仓库页](../../../assets/images/blog/sculta-rust-3d-modeling-for-ai-agents-cover.png)

*wrong-nebula/sculta 的 GitHub 仓库页，2026-12-21 截图：34.9k star、2.7k fork、最新版本 v0.4.7。*

让编程 agent 画一个零件，它第一件事是装 Blender。953 MB 的安装包，然后开始凭半生不熟的记忆写 `bpy` 脚本，一个顶点索引错一次。**Sculta** 就是冲这套流程来的：一个纯 Rust 的无头 3D 建模引擎，整个可执行文件只有一张大照片那么大。

它 **2026 年 12 月 2 日**才建仓库，到 12 月 21 日已经 **34,884 star**、2,669 fork、668 个 commit、324 个 open issue，发了第 7 个版本 v0.4.7（12 月 14 日），提供 Linux、macOS、Windows 二进制，npm 上是 WASM 版 `sculta-3d`。

## 它到底是什么

Sculta 用一套很小的声明式语言 **Sculta-Pipe** 代替 `bpy` 脚本。有语义选择器（`top_rim`、`vertical`、`sides`）而不用顶点索引；布尔运算默认「严格」、要求流形，出错自动回滚；内置细分、倒角、抽壳、放样、螺旋；还有一个零 GPU 工作室渲染器，约 3 毫秒出四视图 PNG。它同时能导入导出 20 种网格与 CAD 格式，包括 `.glb`、`.usdz`、`.stl`、`.step`、`.3mf`、`.dxf`。

![Sculta 四视图渲染，附语义选择器与几何统计](../../../assets/images/blog/sculta-rust-3d-modeling-for-ai-agents-2.png)

*Sculta 对示例法兰盘的四视图渲染：前视、右视、俯视和等轴，右侧是引擎返回的语义选择器与拓扑摘要。图源：Sculta 仓库。*

有个细节值得拎出来：GitHub 仓库简介写「1.2 MB」，而 README 自己表格里写的是**原生约 1.7–1.8 MB**、WASM 约 0.8–0.99 MB。不管差在哪，它卖的不是那点体积，而是交互形式变了。

## 六行代码建一个零件

```bash
npx -y sculta-3d eval --strict --out flange.glb --render flange.png --draw flange.svg <<'EOF'
flange = box(4, 2, 0.4)
  | mat("brushed_steel", color=(0.55, 0.68, 0.85), metallic=0.9, roughness=0.25)
  | cut(cyl(0.5, 1))
  | cut(cyl(0.25, 1), at=[(-1.4,-0.5,0), (-1.4,0.5,0), (1.4,-0.5,0), (1.4,0.5,0)])
section(flange, 0.0)
EOF
```

生成一块 4 × 2 × 0.4 的法兰板（中间一个大孔、四角各一个小孔），顺带导出 GLB、渲染 PNG、画一张带尺寸标注的 SVG 工程图。不用装环境、不用 Python、也没有 `.blend` 文件。

## 基准数字，以及要先说清的前提

作者用 12 个模型、9 家厂商在 6 个精确尺寸任务上和原版 Blender 5.3 无头模式对比，结果用 `trimesh` + `scipy` 校验（Chamfer 距离、体积 IoU、水密性与非流形检查）。README 的主表：

| 指标 | Blender 5.3（`bpy`） | Sculta | 声称提升 |
|---|---|---|---|
| Pass@1 / Pass@3（67 组配对） | 55.2% / 79.1% | **67.2% / 95.5%** | +12 / +16 个百分点 |
| 输出 Token（12 模型均值） | 294,661 | **84,551** | 少 3.49 倍 |
| 平均体积 IoU | 0.768 | **0.944** | +0.176 |
| 冷启动 + 导出 GLB | 1,306.8 ms | **15.3 ms** | 约 85 倍 |
| 安装体积 | 953 MB | **约 1.7–1.8 MB** | 约 530 倍小 |
| 峰值内存 | 223 MB | **6–14 MB** | 少 16–36 倍 |
| 12 任务套件代码 Token 中位数 | 644 | **115** | 短 5.6 倍 |

这些是**项目方自测的数字**，用自己的测试框架验证；我没有找到第三方独立复现。拆开看单模型表格其实比汇总更有意思：`qwen4-max` 和 `claude-haiku-5.5` 的 `bpy` 基线最差、提升最大；而 `glm-5.4` 在 Pass@1 上反而比 Blender 少过了一题（3/6 对 5/6），到 Pass@3 才追平。方向是可信的——agent 用领域语言写短程序比写 `bpy` 更稳、更省 Token；具体倍数在别人复现之前只能算作者的说法。

## 在 Claude Code、Codex、Cursor 里怎么用

Sculta 会说 MCP，所以现成的 agent 不用绕 shell 就能调它。文档给的配置：

```json
{
  "mcpServers": {
    "sculta": {
      "command": "npx",
      "args": ["-y", "-p", "sculta-3d", "sculta-mcp"]
    }
  }
}
```

MCP 服务只有 4 个工具——`eval`、`inspect`、`tx`、`export`，工具 schema 约 900 个 o200k Token。仓库里还有 `SKILL.md`、`llms.txt` 和一份 agent 安装手册（`docs/agent-setup.md`），可以让编程 agent 自己读了自己装。Sculta 本身不做推理、也不发模型请求，需要 key 的是外层的 agent。如果这个 agent 走中转，老规矩照旧：Poixe AI 的 OpenAI 兼容地址是 `https://api.poixe.com/v1`，而 Anthropic Messages 是 `https://api.poixe.com` 且**不带 `/v1`**，Claude Code 的 `ANTHROPIC_BASE_URL` 要按这个写。

## README 没放在前面的坑

- **协议是 GPL-3.0-or-later**，不是 MIT。自己本地当工具用没问题，想嵌进闭源产品就是实打实的限制。
- **不收 Pull Request。** README 写明只通过 GitHub Issue 接收贡献，由维护者动手改。代码风格统一了，但这不算常规的开源协作路径。
- **严格模式是故意「响亮地失败」。** 布尔结果若依赖移动刀具，严格评估会回滚、不写输出，CLI 以退出码 3 结束（`SCULTA_BOOLEAN_APPROXIMATE`）。agent 得学会去查看和重试，别当成崩溃。
- **改过一次名。** 提交记录里有「full rename from Forma to Sculta」，早期的 issue 和笔记里还叫 Forma。
- **它是建模器，不是万能 Blender 替代。** `.blend` 导入和 `.fbx` 导出要经本地 Blender 桥；动画、绑定、渲染留给了同作者的其他项目，不在这个二进制里。

## 结论

当 agent 要产出一个机械件——法兰、支架、可打印的螺母——交给它一个 1.7 MB 的二进制加一份 485 Token 的语言速查，比教它 Blender 划算得多。Sculta 还很年轻（三周），GPL 许可、基准自测，但 3.49 万 star 和能跑的 MCP 接口说明它盯的痛点是真的。想试的话：钉住 v0.4.7、保持严格模式，再拿你自己的零件在两条路上各跑一遍，再去信那个 3.4 倍 Token 的数字。

## 参考来源

- Sculta 仓库与 README（2026-12-21 查询）：https://github.com/wrong-nebula/sculta
- Sculta v0.4.7 发布（2026-12-14）：https://github.com/wrong-nebula/sculta/releases/tag/v0.4.7
- npm 包 `sculta-3d`（0.4.7）：https://www.npmjs.com/package/sculta-3d
- 2026-12-21 经 GitHub API 查询仓库数据：34,884 star、2,669 fork、324 open issue、668 commit
- Poixe 文档 — 接口地址与 Anthropic Messages 端点：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 定价页：https://poixe.com/pricing
