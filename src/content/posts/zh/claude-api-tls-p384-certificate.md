---
title: "Claude API TLS 握手报错 wrong curve 怎么办：Anthropic 证书改用 P-384 密钥，客户端和代理自查清单（2026 年 12 月）"
pubDatetime: 2026-12-18T21:06:00Z
modDatetime: 2026-12-18T21:06:00Z
description: "Anthropic 12 月 18 日更新日志：api.anthropic.com、platform.claude.com、claude.ai 的 TLS 证书正在改用 P-384 密钥，未来还会强制 TLS 1.3。本文整理了公告原文、实测证书现状、能复现 wrong curve 报错的命令、哪些客户端和代理会中招，以及修复步骤。"
tags: [claude-api, tls, troubleshooting, api-relay]
draft: false
ogImage: "../../../assets/images/blog/claude-api-tls-p384-certificate-cover.png"
---

![Claude Platform 2026 年 12 月 18 日更新日志中的 TLS P-384 证书条目](../../../assets/images/blog/claude-api-tls-p384-certificate-cover.png)

*Claude Platform 更新日志里 2026 年 12 月 18 日的条目（12 月 19 日查看）。*

如果你的 Claude API 客户端在拿到任何 HTTP 状态码之前就在 TLS 层失败——报 `wrong curve`、`handshake failure` 或 `no protocols available`——先看这条。**2026 年 12 月 18 日**，Anthropic 在 Claude Platform 更新日志里写道：

> The TLS certificates for the Claude API, Claude Console, and claude.ai are changing to P-384 keys. Most clients need no changes. If your client or proxy uses TLS 1.2 without P-384, enable TLS 1.3 (recommended) or P-384 now. The Claude API will require TLS 1.3 in the future. If you pin our certificates, check your pins.

API 错误文档同时新增了 **TLS handshake errors** 一节，除了同样的话，还给了一个自测方法：用你调用 Claude 时相同的客户端、代理和 TLS 设置去请求 `https://code.claude.com/docs`——这个域名已经在用 P-384。

![Anthropic 文档的 TLS handshake errors 小节：用 code.claude.com/docs 测试 P-384 支持](../../../assets/images/blog/claude-api-tls-p384-certificate-2.png)

*platform.claude.com/docs/en/api/errors 新增小节，来源：Anthropic 官方文档。*

## 现在的证书状态（实测）

2026 年 **12 月 19 日 05:00（北京时间）**在本机命令行实测：

| 域名 | 叶证书密钥 | 签发者 / 备注 |
|---|---|---|
| `api.anthropic.com` | ECDSA **P-256** | Google Trust Services WE1，有效期 2026-11-19 至 2027-02-17 |
| `claude.com` | ECDSA **P-256** | Google Trust Services |
| `code.claude.com` | ECDSA **P-384** | Let's Encrypt YE2，Anthropic 指定的 P-384 测试域名 |

也就是说，截至这次检查，切换还没做完：`api.anthropic.com` 的叶证书仍是 P-256。别把公告当成「明年再说」——测试域名已经在用 P-384，官方也说了以后会强制 TLS 1.3。

## 哪些人会中招

大多数人不会。风险出在你到 Anthropic 之间任何一跳：

- **只用 TLS 1.2、且支持的曲线列表里没有 P-384**——老版本 OpenSSL、嵌入式 TLS 库、写死单一曲线的老 HTTP 库。
- **做 TLS 流量解密/审查的中间层**（公司代理、杀毒软件、老内核的 Clash/Surge 类工具、`mitmproxy`、在网关处终止并重新发起 TLS 的 API 网关）：往往是它自己作为客户端握手失败。
- **固定（pin）了 Anthropic 的叶证书或中间证书**。换密钥会让链上所有 pin 失效，包括你没意识到存在的 pin。
- **自建反向代理**（nginx、Caddy、cloudflared）用的是旧 TLS 配置去连上游。

如果你是拿较新的 curl、Node、Python、Go 直连 `api.anthropic.com`，协商出来是 TLS 1.3，什么都不用改。

## 亲手复现这个报错

拿官方指定的测试域名，就能看到握手失败长什么样。本机是 OpenSSL 3.5.5、curl 8.18.0：

```bash
# 测试域名用的什么密钥曲线？应看到 NIST CURVE: P-384
openssl s_client -connect code.claude.com:443 -servername code.claude.com </dev/null 2>/dev/null \
  | openssl x509 -noout -text | grep -E 'Issuer:|NIST CURVE'

# 强制 TLS 1.2 且只允许 P-256：这就是失败现场
echo | openssl s_client -connect code.claude.com:443 -servername code.claude.com \
  -tls1_2 -curves prime256v1 2>&1 | grep -E 'wrong curve|Cipher is'

# TLS 1.2 带上 P-384：握手成功
echo | openssl s_client -connect code.claude.com:443 -servername code.claude.com \
  -tls1_2 -curves secp384r1 2>&1 | grep -E 'Cipher is|Protocol'
```

2026 年 12 月 19 日的实测结果：

| 客户端测试 | 结果 |
|---|---|
| TLS 1.2，仅 `prime256v1` | `error:0A00017A:SSL routines:tls12_check_peer_sigalg:wrong curve`，握手失败，`Cipher is (NONE)` |
| TLS 1.2，`secp384r1` | 握手成功，`ECDHE-ECDSA-AES128-GCM-SHA256` |
| TLS 1.3 | 握手成功 |

如果你在第二条里看到 `wrong curve`，那么证书切换后你的客户端就会挂；三条都过就没事。

## 检查你真正调用 Claude 的那个客户端

Anthropic 的要求是：用和 Claude 相同的客户端、代理、TLS 设置去请求 `https://code.claude.com/docs`。实操大概是这样：

```bash
# 基本请求：应返回 200
curl -sS -o /dev/null -w '%{http_code} %{ssl_verify_result}\n' https://code.claude.com/docs

# 专门测 TLS 1.2 路径
curl --tls-max 1.2 -sS -o /dev/null -w '%{http_code}\n' https://code.claude.com/docs

# curl 用的哪套 TLS 栈？
curl -V
```

用 Node 的话看 `node -v`（本机 Node 26 带 OpenSSL 3.x，支持 TLS 1.3）。走代理的环境，记得带上和程序相同的 `HTTPS_PROXY` 再跑一遍——起作用的是那个，不是你交互 shell 的默认值。

## 怎么修

1. **开启 TLS 1.3**（官方推荐）。近几年主流运行时都支持，问题多半来自环境变量、老二进制或中间设备。
2. **或者在 TLS 栈里启用 `secp384r1` 曲线**（OpenSSL 用 `-curves secp384r1`，库/代理配置里对应的曲线列表）。
3. **升级最老的那一跳**：curl/libcurl、OpenSSL、Node、代理内核、公司里的 TLS 审查设备。`curl -V` 最快能看出是不是十年前的 OpenSSL。
4. **删掉 `api.anthropic.com` 的证书 pin**——叶证书和中间证书都要。官方原话是「check your pins」。
5. **每次改完都重测** `code.claude.com/docs` 那个请求，因为它已经在用 P-384。

## 如果你是通过中转调 Claude，检查对象要换

客户端连的是中转网关而不是 Anthropic 时，TLS 会话终止在网关，Anthropic 换证书不是你的代码协商的那一跳。这个报错也因此更隐蔽：客户端修好了，结果网关上游那一跳挂了。

供参考：`api.poixe.com`（Poixe 网关，提供 Anthropic Messages 协议）在 2026 年 12 月 19 日实测完成 TLS 1.3 握手，`/v1/models` 返回 HTTP 200。能正常访问它的客户端不受 Anthropic 这边换证的影响；但你网络内部负责终止 TLS 的那一层，仍然要按上面的清单自查。顺带一提，Poixe 对 Anthropic 模型按官方价 0.8 倍计费、$5 起充，12 月 19 日 `/v1/models` 共 185 个模型（约 106 个免费）。

## 一分钟自查清单

- [ ] `openssl s_client -connect code.claude.com:443 -tls1_2 -curves prime256v1` 报 `wrong curve`？如果通过，你什么都不用做。
- [ ] 带上程序里的代理环境变量，再跑一遍——不能只测 shell。
- [ ] 每一跳都开了 TLS 1.3，或者加上 `secp384r1`。
- [ ] 没有给 `api.anthropic.com` 做叶证书 / 中间证书 pin。
- [ ] 为 TLS 1.3 变成强制要求做准备——官方没给日期，但明确说来会来。

## 参考来源

- [Claude Platform 更新日志 — 2026 年 12 月 18 日](https://platform.claude.com/docs/en/release-notes/overview#december-18-2026)（TLS 证书改用 P-384 密钥）
- [Claude Platform — Errors，「TLS handshake errors」](https://platform.claude.com/docs/en/api/errors#tls-handshake-errors)（用 `code.claude.com/docs` 测试、`wrong curve`、`secp384r1`）
- 2026-12-19 本机实测的证书与握手结果（OpenSSL 3.5.5、curl 8.18.0）：`api.anthropic.com`、`claude.com`、`code.claude.com`、`api.poixe.com`
- [Poixe 模型列表](https://api.poixe.com/v1/models)、[Poixe 价格页](https://poixe.com/pricing)（2026-12-19 查阅）
- 本站相关：[Claude API CORS 跨域报错怎么修](/blog/posts/zh/claude-api-cors-error/)、[Poixe API 报错与超时排查](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)
