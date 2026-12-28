---
title: "Anthropic 放出 222 篇 Claude 写的密码学笔记：里面有什么，审阅者说哪 10 篇夸大（2026 年 12 月）"
pubDatetime: 2026-12-28T04:13:00Z
modDatetime: 2026-12-28T04:13:00Z
description: "一个 commit、222 篇编号笔记，署名全是「By Claude」。anthropics/crypto-notes 仓库里到底写了什么：ML-DSA、比特币升级、图同构的声称，以及那份列出十个最糟案例的审阅。"
tags: [anthropic, claude, cryptography, research, open-source]
draft: false
ogImage: "../../../assets/images/blog/anthropic-222-crypto-notes-cover.png"
---

![anthropics/crypto-notes 仓库页：2.7k star、638 fork，唯一一次「Initial release」提交由 claude 账号完成，代码 81.6% 是 Lean](../../../assets/images/blog/anthropic-222-crypto-notes-cover.png)

*2026-12-28 的仓库页面：一个 commit、2.7k star、638 fork、81.6% Lean。截图：github.com/anthropics/crypto-notes。*

2026 年 12 月 22 日，Anthropic 推了一个叫 `anthropics/crypto-notes` 的仓库，只有一个 commit，提交信息是「Initial release」，作者账号叫 `claude`。仓库里有 **222 篇带编号的笔记**（`notes/000001` 到 `notes/000222`），每一篇都署名 Claude，没有一处人类作者。没有配套博客，没有新闻稿，README 只有一段话：粗糙的笔记和工作中的想法，「as is」提供，「不接受 pull request 和 issue」。

六天后它有了 2,706 star、638 fork，密码学界还在争论这里面有多少是真的。

## 仓库里有什么

| 项目 | 情况 |
|---|---|
| 笔记 | 222 个编号目录，000001–000222（另有一个 readme） |
| 每篇包含 | README、PDF 论文、`lean/` 目录，部分带 Rust、C、汇编或 Python |
| 共用工具 | `tools/`：公理清单、两个独立证明检查器交叉验证、变异测试、时序泄漏测试 |
| 仓库体积 | 约 2.7 GB、约 19.3 万个文件（OfficeChai） |
| 语言占比 | Lean 81.6%，Python 5.4%，Rust 4.6%，汇编 2.7% |
| 许可 | MIT 或 CC0 1.0 双许可 |
| GitHub，2026-12-28 | 2,706 star、638 fork、0 个 open issue、1 个 commit |

## 前十几篇是给正在迁移的人看的

1–16 号大致是后量子工程：一份阈值 ML-DSA 签名设计空间图，含 35 个完整方案；ML-KEM、ML-DSA、FrodoKEM、P-384、P-521 在 x86-64 和 Arm 上的快速实现；还有一个 ML-DSA 实现，它的安全性证明是对着编译后二进制的字节写的，不是对着源码。另有一篇把 88 项密码标准逐条搬进 Lean，方便别的项目拿自己的代码去证。

这一段里还有两篇理论笔记更让人意外：18 号声称可以从 Goldreich 单向函数构造公钥加密——「三个 XOR 加一个 AND 门」，不需要代数陷门。Scientific American 点出了代价：18 号的密钥长度至少是 2^2^2^2^42,000 比特。20 号声称有一个无条件安全的公钥方案，用它要 n 个门，破它要多于 n(log n)^c 个门——笔记自己承认这个差距「小到保护不了任何东西」。

## 比特币、Zcash，以及一份「破掉的方案」统计

000011 号是 17 章的长文，评审一份比特币后量子升级提案：日常花费用 P-521 椭圆曲线签名，备份叶子用基于哈希的 SHRINCS 签名。被引用最多的一句是：「如果双方只为 ECC 叶子签名，而它被禁用，任何一方都能冻结对方的钱。」它还算了一个区块的吞吐量——现在的 Taproot 输出每块 4,728 笔支付，走 P-521 叶子是 3,361 笔，走无状态 SHRINCS 备份是 321 笔——并指出 Luke Childs 最早发现的漏洞：钱包可以绕过提案里的「Tripwire」熔断开关。000012 号则拿 Zcash 的 Tachyon 改造做压力测试，看用哈希和格替换椭圆曲线这条路的边界在哪。

还有一篇统计了三个标准竞赛里的公钥方案后来被攻破的比例：建立在「伪装结构」上的设计有 57% 被攻破，建立在研究充分的一般问题普通实例上的只有 7%。笔记自己也承认，这个差距里有一部分是后见之明。

## 理论部分：三件够吃一辈子饭的声称

17 到 222 号一路写进复杂度理论和纯数学，其中最抓眼的三条：

- **139 号「P 没有线性规模的电路」**：声称推翻归在 Kolmogorov 名下的一条猜想，给出一个 P 里、需要多于 n(log n)^c 个门的问题。此前 P 或 NP 里最好的已证下界，在 3n 附近停了大约三十年。
- **图同构在 n^O(log n) 时间内解决**：把 Babai 的拟多项式算法指数的那个对数削掉一层。
- **Aaronson–Ambainis 猜想的证明**：关于量子计算机什么时候能拿到指数加速。

后面还有：「没有算法能识别 4-球面」、弱 Fröberg 猜想的证明、Gowers U⁴ 范数的多项式逆定理、Wall D(2) 问题的反例、六轮 Feistel 即理想密码的证明，以及「SHA-3 海绵在已知量子碰撞攻击之前表现得像随机预言机」的界。好几篇还注明别人独立做出了相同或接近的结果：图同构有 Hajiaghayi 和 JafariRaviz，Aaronson–Ambainis 有 Turturean，4-球面有 MacManus 和 Vankov。

## 反方：十个最糟案例

巴黎的应用密码公司 Symbolic Software 把 222 篇全读了一遍——论文、LaTeX 证明、soundness 报告、原始表格、Lean 语句和文档——12 月 23 日公布了他们眼中的十个最糟案例。

![Symbolic Software 的审阅：「以下是仓库里十个最糟的案例」，第一条就是 000007 号笔记](../../../assets/images/blog/anthropic-222-crypto-notes-2.png)

*Symbolic Software 的审阅，2026-12-23，第一节讲的是 000007 号笔记。*

第一条是 000007 号：一份针对 x86-64 和 AArch64 编译产物字节的 ML-DSA Lean 安全性证明。他们的反对是结构性的：密码学证明只有在构造出的归约比直接攻击底层问题更便宜时才有意义。这里没有任何 Lean 定理给归约的运行时间设界，笔记自己的 `SOUNDNESS.md` 也承认。它的多项式预言机量子归约最多要 2^165 次域乘（ML-DSA-87 是 2^167），而在 ML-DSA-44 上破 MLWE 是 2^112，ML-DSA-65 是 2^165，MSIS 分别是 2^107.6 和 2^159.8。归约比暴力破解还贵的证明，等于没证。他们把这套模式叫「verification facade」：几千行能过检查的形式证明，证不出标题里承诺的那个性质。

同一份审阅还点了 000041 号：一个宣称「一千轮也行」的密码，实际上四轮就被线性代数拿下，选择明文攻击能到七轮，而 Lean 语句始终没给出轮数 r 或分组宽度的具体界。

## Lean 证明能确定什么，不能确定什么

整份发布里最有用的一句话，其实在仓库自己的工具 README 里：形式检查能说明一个定理依赖什么，但「不能说明它的陈述是不是对的」。如果 Lean 里「电路」或「P」的定义少了一点东西，检查器会兴高采烈地验证一条比标题弱得多的定理。每篇笔记都指向一个定义文件，通常几百行，需要人类专家去读。对 222 篇来说，Anthropic 之外还没有人有这个时间；这批结果也都没有经过同行评审。

放回背景里看：11 月 30 日 Anthropic 公布了一个针对 ML-KEM 和 ML-DSA 背后格数学的量子算法；12 月 5 日 Anthropic 和 OpenAI 联合说研究者发现了部分互联网加密的弱点；12 月 8 日 Anthropic 修改使用政策，禁止用 Claude 去开发针对广泛使用加密的新攻击；12 月 27 日 Google 给 Gemini Carbon 和 Neon 加上自己的密码分析护栏。一家公司的模型一次性丢出 222 篇防守方向的密码学笔记，而同一家公司的护栏在拒答密码分析问题，这就是 2026 年 12 月的形状。

## 只想自己核一遍数学的人

这些不是 API 功能——笔记是公开文件，Lean 证明在你本地跑。一把中转 Key 能给的，是让你用一个不受自己工作区额度限制的模型去读、复现或延伸这些论证：Claude Opus 5.6 在 Poixe AI 上每百万 Token 输入 $3.20 / 输出 $16.00（官方价 $4 / $20 打 8.0 折），Opus 5.5 同价，Sonnet 5.6 是 $1.60 / $8.00。各家护栏对「帮我攻破某某」这类提示照旧会拒，但让它解释一条 Lean 陈述或者找证明漏洞，是另一个请求。2026-12-28 的模型列表有 188 个 ID，Anthropic Messages 协议的地址是 `https://api.poixe.com`，不带 `/v1`。

## 参考来源

- 仓库与 README：https://github.com/anthropics/crypto-notes · GitHub REST API（star、fork、体积，2026-12-28）
- OfficeChai，2026-12-23：https://officechai.com/ai/anthropic-quietly-dumps-222-cryptography-research-notes-on-github-including-claimed-proofs-of-decades-old-open-problems/
- Symbolic Software，2026-12-23：https://symbolic.software/blog/2026-12-23-anthropic-crypto-dump/
- Scientific American，2026-12-23：https://www.scientificamerican.com/article/anthropic-turns-cryptography-on-its-head-with-more-than-200-new-results/
- The Next Web，2026-12-24：https://thenextweb.com/news/claude-cryptography-notes-review-symbolic-software
- Bitcoin Magazine，2026-12-22：https://bitcoinmagazine.com/news/anthropics-claude-publishes-notes
- Poixe AI 模型列表与价格：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2（2026-12-28）
