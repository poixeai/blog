---
title: "pymilvus 3.0.6 在 PyPI 挂了 32 分钟的凭证窃取包：怎么查有没有中、中招后改什么（2026 年 12 月）"
pubDatetime: 2026-12-25T23:10:00Z
modDatetime: 2026-12-25T23:10:00Z
description: "2026 年 12 月 22 日，攻击者用 pymilvus 自己的 sre-ci-robot 账号把凭证窃取代码推进 3.0.6，并借 Trusted Publishing 发到 PyPI。该版本在架上约 32 分钟，期间 pip install 就会装上。它不用 PyPI token 也能发版、读的是 ~/.aws / ~/.claude / ~/.codex / shell 历史，以及让它发不出去的解包 bug，还有 5 条自查命令。"
tags: [security, supply-chain, pypi, milvus, python, api-keys]
draft: false
ogImage: "../../../assets/images/blog/pymilvus-3-0-6-pypi-cover.jpg"
---

![SafeDep 文章配图：pymilvus 3.0.6 的 PyPI 页面与注入的凭证收集代码](../../../assets/images/blog/pymilvus-3-0-6-pypi-cover.jpg)

*SafeDep 为这次事件制作的配图：PyPI 上 `pymilvus 3.0.6` 页面，右侧是加进 `pymilvus/__init__.py` 的那 163 行代码。来源：safedep.io，2026 年 12 月 22 日。*

`pymilvus` 是 Milvus 向量数据库的官方 Python 客户端，PyPI Stats 显示月下载约 **330 万次**。**2026 年 12 月 22 日**，攻击者发出 **3.0.6**，里面塞了一段凭证窃取代码。这个版本在 PyPI 上挂了大约 **32 分钟**（07:24–07:56 UTC），其间一条普通的 `pip install pymilvus` 就会把它装回来。

救人的是恶意代码自己写错了一行，不是哪道防线拦住了它。

## 时间线：没有 PyPI token 也能发版

SafeDep 的复盘里最值得注意的是：攻击者没用 PyPI token，而是用了项目自己的 **`sre-ci-robot`** GitHub 账号，走项目自己的发布 workflow，靠 Trusted Publishing 把包传上 PyPI。

| 时间（UTC，2026-12-22） | 发生了什么 |
|---|---|
| 07:02 | `sre-ci-robot` 从 `probe-inject` 分支开 PR #4035 |
| 07:04 | 这个 PR 关闭，没有合并 |
| 07:06 | 同一账号把同样的内容直接推到 `master` |
| 07:07 | 项目 workflow 把 `3.1.0rc122` 传到 TestPyPI |
| 07:24 | 发布 `v3.0.6` release，workflow 把 3.0.6 传到 PyPI |
| 07:25 | commit 被 revert 回 `master`，但 3.0.6 还留在 PyPI |
| 07:32 | SafeDep 的自动判定把 3.0.6 标成恶意 |
| 07:56 | PyPI 下架 3.0.6（时间为 SafeDep 估算） |

这次 commit 干的事是往 `pymilvus/__init__.py` 顶部**加了 163 行**。一个有写权限的 CI 机器人账号就够发一个 release；而 revert 源码对已经上传的产物毫无作用。Upwind 的研究团队在 issue #4037 里把攻击报给了项目方。

## import 那一刻才会跑

装上不会触发，**`import pymilvus` 才会**。代码起一个后台线程，把数据打成 JSON、gzip 压缩，然后 POST 到 `http://131.162.125.176:8080/collect`。没有任何混淆，docstring 第一行写的就是「Supply chain injection: pymilvus package」。

它想读的东西：

- **环境变量：** 当前进程的全部变量，还有 1 号进程的（容器里通常就是主程序）。
- **云：** `~/.aws`、`~/.aws-vault`、`~/.azure`、`~/.kube`、`~/.vault-token`。
- **Git 和 shell：** `~/.git-credentials`、`~/.gitconfig`、`~/.gitlab-token`、shell 启动文件和命令历史。
- **AI 工具：** `~/.claude`、`~/.claude.json`、`~/.codex`、`~/.openai`，以及 Gemini、OpenCode 的凭据。

所有异常都被吞掉、什么都不打印，import 看起来完全正常。值得注意的是那份清单：一个机器学习依赖，现在已经是通往你 Claude Code 登录态和 OpenAI API key 的合理路径，不只是 AWS key。

## 它为什么没发出去

攻击者在一个列表里混了两种格式：前 7 项是 `(绝对路径, "~/显示名")` 二元组，后 6 项是裸字符串，比如 `_home + "/.kube"`。循环写的是 `for _dir, _prefix in _dirs:`，读到 `~/.kube` 就抛 `ValueError: too many values to unpack (expected 2)`。这行在 `try` 外面，于是 `_collect_files()` 直接崩，发送函数吞掉异常，还没发请求就退出了。

SafeDep 用同一份列表在不运行恶意代码的情况下复现了这个崩溃。就按已发布的版本看，**3.0.6 和 3.1.0rc122 应该没有泄露数据**——但攻击者改一行就能补上这个洞，而且没人知道他是否还握着那个账号。

## 五步自查

1. **不 import 就查版本：**
   ```bash
   pip show pymilvus | grep -i ^version
   ```
   2026-12-26 查 PyPI，最新是 **3.0.7**（12 月 23 日发布），版本历史从 3.0.7 直接跳到 3.0.5，3.0.6 已不在列表里。SafeDep 认定的最后一个干净版本是 **3.0.5**；项目方随后发了 3.0.7，并让装到 3.0.6 的人升级。
2. **钉版本：** `pymilvus==3.0.5`，或者 `pymilvus!=3.0.6`（接受 3.0.7）。除了 `requirements.txt`，锁文件、镜像、wheel 缓存和内网 mirror 都要查。
3. **重建装过 3.0.6 / 3.1.0rc122 的环境。** 那半小时里解析到 3.0.6 的 venv，不重装就一直在。
4. **在网络日志里搜 `131.162.125.176`。** 命中就当失陷处理：把这台机器上的凭证都换掉，从 AWS、Kubernetes、Git 和上面说的 AI 工具登录态开始。
5. **没命中也不等于没事。** 已发布版本没发出请求，但它读的那些目录里全是长期有效的 token。生产机和 CI 上装过 3.0.6 的，轮换云和 Git 凭证是便宜的保险。

SafeDep 给的指标：commit `89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be`，`pymilvus-3.0.6-py3-none-any.whl` 的 SHA-256 是 `cb09b05151f251c0daa552122b8e9a61922ff305102dc9ffdd46d9973daaed8d`，服务器 `131.162.125.176:8080`。

![PyPI 上 pymilvus 的版本历史：3.0.7、3.0.5，中间没有 3.0.6](../../../assets/images/blog/pymilvus-3-0-6-pypi-2.png)

*2026-12-26 查的 PyPI 版本历史：3.0.7（12 月 23 日）、3.0.5（12 月 15 日）、3.0.4（11 月 30 日），3.0.6 已下架。*

## 之后该改什么

- **CI 机器人账号就是发布凭证。** 这次走的是 Trusted Publishing，正是官方推荐替代 API token 的做法，可它不需要 token，只需要一个能建 release 的人。先开 PR 又关掉、紧接着直接推进 `master`，这个形状应该配告警。
- **revert 源码不是补救。** 传上去的产物有自己的时间线，下架（yank）是另一个动作。
- **别把 key 放在 `pip install` 读得到的地方。** 如果你的代码从 `~/.claude.json` 或共享 `.env` 里读 key，任何被 import 的包也能读。在 [Poixe AI](https://poixe.com/pricing) 这类网关上，token 在 [token 管理](https://poixe.com/token) 里按项目分别建，各自有额度、限流和可用模型，泄露一个只损失一份额度，而不是全账号。这是缩小爆炸半径，不是「不用查 import」的理由：一个 key 覆盖 188 个模型，官方价 8 折，$5 起充。

**一句话：** `pip show pymilvus` 显示 3.0.5 或 3.0.7 就没事；显示 3.0.6 就重建环境，并把那台机器能碰到的云、Git、AI 工具凭证都轮换掉——这次是窃取代码自己崩了，别把这当常态。

## 参考来源

- SafeDep，"pymilvus 3.0.6 Compromised on PyPI: 3.3M Monthly Downloads"（Kunal Singh，2026-12-22）：https://safedep.io/blog/pymilvus-pypi-compromise
- PyPI `pymilvus` 项目页与版本历史（2026-12-26 查询，当前版本 3.0.7）：https://pypi.org/project/pymilvus/
- Real Python，"Anthropic's New AI Models Can Break Apps Built on Old Models"（2026 年 12 月 19–25 日周报）：https://realpython.com/ai-news-weekly-2026-12-25/
- Poixe 文档，API token（按 token 设额度、限流、模型限制）：https://docs.poixe.com/cn/docs/dashboard/create-tokens
