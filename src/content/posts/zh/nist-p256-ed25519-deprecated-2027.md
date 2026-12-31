---
title: "NIST 把 P-256 和 Ed25519 标为弃用：2027 年底起不能再用于新签名，顺手测了 4 个 AI API 的 TLS 握手"
pubDatetime: 2026-12-31T04:35:00Z
modDatetime: 2026-12-31T04:35:00Z
description: "2026 年 12 月 30 日，美国五个机构公布了一份不点名的量子后密码学联合声明的后续版，这次点了名：DSA、老 Diffie-Hellman 组、配对密码学要立刻处置，P-256 和 Ed25519 等 384 位以下椭圆曲线立刻弃用、2027 年 12 月 31 日之后不得再用于新签名和新密钥。NIST 的新时间表把 RSA 和 P-384 放到 2028 年、2032 年全面禁用。OpenSSH 10.7 已把默认密钥类型改成 P-384。文末附 openssl 实测四个 AI API 端点的握手结果。"
tags: [nist, cryptography, post-quantum, tls, security]
draft: false
ogImage: "../../../assets/images/blog/nist-p256-ed25519-deprecated-cover.png"
---

![NIST 的 Cryptographic Algorithm Transitions 页面，2026 年 12 月 30 日更新](../../../assets/images/blog/nist-p256-ed25519-deprecated-cover.png)

*NIST 新上线的「Cryptographic Algorithm Transitions」页面，2026 年 12 月 30 日更新。截图于 12 月 31 日。*

12 月 2 日那份联合声明说 AI 实验室的数学发现「揭示了一些新结果」，但一个算法名都没写，密码学界猜了三周。**12 月 30 日**，同样的五个机构——ODNI、国家网络主管办公室、NSA、CISA、NIST——发了后续版，这次把算法名单列了出来。

一句话版本：**P-256 和 Ed25519 现在就是 deprecated（弃用）**。NIST 建议现在就开始从所有小于 384 位的椭圆曲线迁走，并且 **2027 年 12 月 31 日之后**不再允许用它们生成新签名、建立新密钥。距离现在一年。

## 声明点名的四类算法

| 类别 | 机构的说法 | 现在还在哪儿见到 |
|---|---|---|
| DSA（数字签名算法） | 最脆弱，立刻处置 | 老设备的 SSH 主机密钥（`ssh-dss`） |
| 已弃用的 Diffie-Hellman 组（IKE 22、23、24） | 最脆弱，立刻处置 | 站点到站点 VPN 配置 |
| 椭圆曲线配对密码学 | 最脆弱，立刻处置 | 部分零知识证明和区块链方案 |
| P-384、P-521 之外的素数域椭圆曲线，点名 EC DH P-256、EC DSA P-256、Ed25519 | 尽快迁移 | TLS 证书、密钥交换、代码签名、SSH 密钥 |

「立刻处置」= 换成已批准的算法、加补偿控制、或者先叠一层保护。「尽快迁移」对应的是下面这张 NIST 时间表，没有另外的截止日。

![NSA 新闻稿页面：USG Follow-Up Joint Statement on Post-Quantum Cryptography，2026 年 12 月 30 日](../../../assets/images/blog/nist-p256-ed25519-deprecated-2.png)

*NSA 新闻稿页面，2026 年 12 月 30 日发布，截图于 12 月 31 日。*

## NIST 新时间表

NIST 说明这页上的状态和日期**取代** SP 800-131A 和 NIST IR 8547 里的过渡指引，老文档当历史看就行。

| 生效时间 | 状态 |
|---|---|
| 现在 | 384 位以下的椭圆曲线（含 P-256、Ed25519）弃用；有限域 Diffie-Hellman 与 FIPS 186 型参数的 MQV 禁用。 |
| 2027 年 12 月 31 日之后 | 这些曲线禁用。例外：验证旧签名、为已保护的数据重算密钥。 |
| 2028 年 12 月 31 日之后 | 其他量子可破的公钥算法——RSA 和 P-384 及以上曲线——弃用。 |
| 2032 年 12 月 31 日之后 | 计划全面禁用所有量子可破的公钥算法。 |

AES、SHA-2 不在名单上，对称加密也不在。这份表说的是公钥算法，以及建在它们上面的签名和密钥交换。

## 声明没说的事

- 没点名是哪些实验室、哪篇论文、哪个发现，用词是「美国前沿 SI 实验室」。
- 没说有已部署系统被攻破；原话是「我们的评估没有改变」，指的仍是 12 月 2 日那份「不构成即时、广泛威胁」的判断。
- 官员没有说对手是否复现了这些结果（来自发布会的媒体报道）。
- **没说 P-256 或 Ed25519 被攻破**。deprecated 不等于 broken。NIST 同时表示对其后量子标准仍有信心：ML-KEM（FIPS 203）、ML-DSA（FIPS 204）、SLH-DSA（FIPS 205）。

那为什么改日期？NIST 给了两个理由：密码学相关量子计算机的持续进展，加上美国 AI 实验室公开的密码分析进展。两份文件都引用了 2026 年 6 月签署的第 14412 号行政令《Securing the Nation Against Advanced Cryptographic Attacks》。据 The Hacker News 对照，NIST 10 月的过渡报告原本计划 2030 年之后才弃用这些曲线、2035 年之后才禁用——新表把 2027 年的截点提前了八年。

英国 NCSC 没跟着改自己的日期，其负责人的表态是：美方这次更新「不改变 PQC 迁移的算计」。

## OpenSSH 早了两天

声明前两天，**OpenSSH 10.7**（2026-12-28 发布）已经动手。发布说明里称这是项目对「经典密码学日益增长的不确定性——尤其是有限域密码学和 256 位素数域椭圆曲线密码学——的初步回应」：

- `ssh-keygen` 新生成密钥的默认类型从 Ed25519 改成 **ECDSA P-384**；
- 默认签名偏好改为优先后量子混合算法：`ssh-mldsa44-ed25519` 和 `ssh-mldsa87-p384`；
- 新增 ES384 的 FIDO 安全密钥支持，定位是「暂时离开 ECDSA P-256 和 Ed25519 FIDO 凭证的短期迁移选项」。

也就是说，这周在 10.7 上生成 SSH 密钥，默认拿到的是 P-384，不会弹提示。

## 四个 AI API 端点现在的实测

这件事随手就能查。2026-12-31 在一台 Linux 机器上用 OpenSSL 的 `s_client` 走代理连了四个端点，都是 TLS 1.3，证书仍然全是 P-256 或 RSA：

| 端点 | TLS 1.3 密钥交换 | 证书公钥 | 签发者 |
|---|---|---|---|
| api.poixe.com | X25519MLKEM768（后量子混合） | ECDSA P-256 | Google Trust Services WE1 |
| api.anthropic.com | X25519MLKEM768（后量子混合） | ECDSA P-256 | Google Trust Services WE1 |
| api.openai.com | X25519MLKEM768（后量子混合） | ECDSA P-256 | Google Trust Services WE1 |
| api.deepseek.com | X25519（253 位，非混合） | RSA 2048 | TrustAsia DV TLS RSA CA 2025 |

两栏值得分开念。**密钥交换**这三家已经用上混合的 X25519MLKEM768（也是当前浏览器默认），这部分走得比标题快；**证书签名**则还是 ECDSA P-256，正好是声明里点名的「EC DSA P-256」——证书几个月就轮换一次，这一块靠 CA 改，调用方基本是继承。

自己复测的命令：

```bash
openssl s_client -connect api.poixe.com:443 -servername api.poixe.com </dev/null 2>/dev/null \
  | grep -E 'Negotiated TLS1.3 group|Peer signature'
openssl s_client -connect api.poixe.com:443 -servername api.poixe.com </dev/null 2>/dev/null \
  | openssl x509 -noout -text | grep -E 'NIST CURVE|ASN1 OID|Public-Key'
```

如果你的服务还在签 P-256 证书，或者 nginx 里还写着 `ecdh_curves=P-256`，这些现在都在 NIST 的弃用名单上。把边缘改到 P-384 加混合密钥交换，多数团队是一次配置改动——OpenSSH 就是这么处理自己的默认值的。

## 按顺序要做的事

1. **先找那三类「立刻处置」的**：老设备里的 DSA 签名、VPN 提议列表里的 IKE 组 22–24、你在用的零知识库里的配对方案。
2. **把「签名」和「验签」分开算**：只验证旧签名、为已保护数据重算密钥的系统，2027 年之后照样允许；用 P-256 或 Ed25519 生成新签名、建立新密钥的才有截止日。
3. **替换要对着用途**：密钥交换用 ML-KEM，签名用 ML-DSA 或 SLH-DSA，混合方案（如 X25519MLKEM768）是最现实的过渡。P-384 或 RSA-3072 只是撑到 2028 年底，不是终点。
4. **先盘点再买时间**：NIST 这页现在把过渡表提供的 JSON 和 CSV 直接下载，「算法 + 参数集 + 用途 → 日期」可以塞进脚本。

如果你只想确认自己在调用的网关是否已经上了混合密钥交换，上面那个一行命令一秒就能看出来——任何 OpenAI 兼容端点都适用，包括 Poixe AI 的网关 `api.poixe.com`（[文档](https://docs.poixe.com)）。

## 参考来源

官方：

- NSA，[USG Follow-Up Joint Statement on Post-Quantum Cryptography](https://www.nsa.gov/Press-Room/Press-Releases-Statements/Press-Release-View/Article/4687735/usg-follow-up-joint-statement-on-post-quantum-cryptography/)（2026-12-30）
- NIST，[USG Follow-Up Joint Statement on Post Quantum Cryptography](https://www.nist.gov/news-events/news/2026/12/usg-follow-joint-statement-post-quantum-cryptography)（2026-12-30）
- NIST CSRC，[Cryptographic Algorithm Transitions](https://csrc.nist.gov/projects/crypto-transitions)（2026-12-23 创建，2026-12-30 更新）
- NIST CSRC，[Accelerating Cryptographic Algorithm Transition Timelines](https://csrc.nist.gov/News/2026/accelerating-cryptographic-algorithm-transition)（2026-12-30）
- OpenSSH，[10.7 发布说明](https://www.openssh.com/txt/release-10.7)（2026-12-28 发布）
- 英国 NCSC，[NCSC statement on algorithms requiring post-quantum cryptography migration](https://www.ncsc.gov.uk/news/statement-on-algorithms-requiring-post-quantum-cryptography-migration)

第三方：

- The Hacker News，[NSA, CISA Urge Immediate Action on 3 Cryptographic Systems After AI Discoveries](https://thehackernews.com/2026/12/nsa-cisa-urge-immediate-action-on-3.html)（2026-12-31）——与 NIST 2026 年 10 月过渡报告的时间对比
- SiliconANGLE，[US agencies name the cryptographic algorithms most at risk from AI lab discoveries](https://siliconangle.com/2026/12/30/us-agencies-name-the-cryptographic-algorithms-most-at-risk-from-ai-lab-discoveries)（2026-12-30）
- TLS 握手实测：2026-12-31 于本站服务器用 `openssl s_client` 测得（OpenSSL 客户端，默认密码套件与曲线偏好，经 HTTP CONNECT 代理）
