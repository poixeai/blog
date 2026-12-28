---
title: "Claude Code 公司代理怎么配：HTTPS_PROXY、NO_PROXY、自签证书，以及 SOCKS 为什么不行"
pubDatetime: 2026-12-28T10:12:00Z
modDatetime: 2026-12-28T10:12:00Z
description: "Claude Code 认标准的 HTTPS_PROXY / NO_PROXY，但不支持 SOCKS。变量该放 shell 还是 settings.json、NODE_EXTRA_CA_CERTS 和系统证书库怎么生效、怎么用 /status 和 --debug 确认配置真的加载了。"
tags: [claude-code, networking, setup, enterprise]
draft: false
ogImage: "../../../assets/images/blog/claude-code-corporate-proxy-cover.png"
---

![Claude Code 官方文档「Enterprise network configuration」页面的 Proxy configuration 小节，列出 HTTPS_PROXY、HTTP_PROXY、NO_PROXY 示例](../../../assets/images/blog/claude-code-corporate-proxy-cover.png)

*Claude Code 文档里列出的代理变量。代码块下面一行写得很直接：不支持 SOCKS 代理。截图自 code.claude.com/docs/en/network-config，2026-12-28。*

公司网络里装 Claude Code，最常见的翻车现场长这样：终端里 `HTTPS_PROXY` 明明设了，`curl` 也通，Claude Code 仍然报连接失败或证书错误。多数时候变量本身没问题，是**放错了地方**——它在启动时读一次环境，小写拼写优先，而且在几个场景（云端会话、后台 agent、Claude Desktop）里压根不看你写的 settings 文件。

## 它真正读的几个变量

| 变量 | 作用 |
| --- | --- |
| `HTTPS_PROXY` / `HTTP_PROXY` | API 与登录流量走的代理，写完整 URL |
| `NO_PROXY` | 不走代理的域名，空格或逗号分隔，`*` 表示全部 |
| `NODE_EXTRA_CA_CERTS` | 自定义根证书 PEM 路径 |
| `CLAUDE_CODE_CERT_STORE` | `bundled`、`system` 或 `bundled,system`（默认） |
| `CLAUDE_CODE_CLIENT_CERT` / `_KEY` / `_KEY_PASSPHRASE` | mTLS 客户端证书 |
| `CLAUDE_CODE_PROXY_RESOLVES_HOSTS=1` | 让代理解析 DNS，而不是客户端 |

优先级是 `https_proxy` → `HTTPS_PROXY` → `http_proxy` → `HTTP_PROXY`，小写在前。本机回环（`localhost`、`::1`、`127.0.0.0/8`）的 WebSocket 流量永远不走代理，本地 MCP server 不用写进 `NO_PROXY`。SOCKS 完全不支持；遇到 NTLM / Kerberos 代理，文档给的办法是换用 LLM 网关。带基础认证的代理把账号密码写进 URL（`http://user:pass@proxy:8080`），文档同时提醒别在脚本里硬编码密码。

代理地址少了 `http://` 这种协议头，通常启动时就直接报错并指出变量名。有个例外：v2.1.327 之后，如果是 Claude Desktop、SDK 或 cron 在没有终端的情况下启动，它可能接受裸的 `host:port`。还是老老实实写完整 URL 比较稳。

## 放 shell 还是放 settings.json

shell 里的 export 只在启动时读一次，跑起来的会话不会感知后续修改。另一种写法是 `~/.claude/settings.json` 的 `env` 块（或企业托管配置文件）：

```json
{
  "env": {
    "HTTPS_PROXY": "http://proxy.example.com:8080",
    "HTTP_PROXY": "http://proxy.example.com:8080",
    "NO_PROXY": "localhost,127.0.0.1,::1,.local,api.poixe.com",
    "NODE_EXTRA_CA_CERTS": "/etc/ssl/certs/corp-ca.pem"
  }
}
```

一旦用上后台 agent，位置就不是可选项了。后台会话由按用户跑的 supervisor 托管，它活得比你的 shell 久，继承的是**最先冷启动它的那个 shell** 的环境——所以只在某个终端 export 代理，能不能传到后台 agent 全看运气。官方建议把变量写进 settings.json，保证每台机器每个会话都能拿到。

还有三处会让人踩坑：Anthropic 托管的云端会话会忽略 settings `env` 块里的代理变量（以及 `NODE_EXTRA_CA_CERTS`、`NODE_TLS_REJECT_UNAUTHORIZED` 和 mTLS 那几个键）；Claude Desktop 默认读系统或 PAC 代理，要覆盖得用托管设置或 `~/.claude/settings.json`；当应用自己接管第三方 provider 连接时，仓库级设置里的代理和 TLS 变量会被忽略。

## 证书、TLS 审计与 mTLS

Claude Code 默认同时信任内置的 Mozilla CA 和操作系统证书库。读系统库依赖运行时的 `tls.getCACertificates`：原生安装包一定有，npm 安装则要 Node 22.15 以上——旧 Node 只有内置集合和 `NODE_EXTRA_CA_CERTS` 生效。所以公司做 TLS 解密时，只要根证书装在系统信任库里、运行时读得到，就不需要额外配置。

装不进系统库的话，把 `NODE_EXTRA_CA_CERTS` 指向你的 PEM 文件。文件里有证书解析不了时，启动日志会给出警告并说明跳过了什么。`CLAUDE_CODE_CERT_STORE=bundled` 只信内置 CA，`=system` 只用系统库（系统库没有可用证书时回退到内置）。如果审计代理在压缩请求体上处理有问题，文档给的开关是 `CLAUDE_CODE_GZIP_REQUEST_BODIES=0`。

mTLS 要三个变量——`CLAUDE_CODE_CLIENT_CERT`、`CLAUDE_CODE_CLIENT_KEY`，以及可选的 `CLAUDE_CODE_CLIENT_KEY_PASSPHRASE`。连接失败时它会重新读文件，所以换证书不用重启；但如果换到一半证书和私钥对不上，它会保留旧的那对继续用。

## 先确认配置加载了，再怀疑代理

用 `claude --debug`，日志不在终端里，在 `~/.claude/debug/<session-id>.txt`。加载成功长这样：

```text
CA certs: Appended extra certificates from NODE_EXTRA_CA_CERTS (/etc/ssl/certs/corp-ca.pem)
mTLS: Loaded client certificate from CLAUDE_CODE_CLIENT_CERT
mTLS: Loaded client key from CLAUDE_CODE_CLIENT_KEY
```

会话里敲 `/status`，**Proxy** 一行显示当前代理地址（解析不了会标 invalid 并忽略），mTLS 证书和私钥加载成功才出现对应行，**Additional CA cert(s)** 显示 `NODE_EXTRA_CA_CERTS` 的路径——但这一行只是把路径念出来，不代表文件解析成功，得回 debug 日志确认。

## 代理把 api.anthropic.com 拦掉的时候

![Claude Code 文档 Network access requirements 表格，列出 api.anthropic.com、claude.ai、platform.claude.com 等必须放行的主机](../../../assets/images/blog/claude-code-corporate-proxy-2.png)

*同一页的放行清单：`api.anthropic.com` 负责 API 请求、WebFetch 域名检查、feature flag 和遥测；`claude.ai`、`platform.claude.com`、`sso.claude.com` 负责登录；插件还要 `downloads.claude.ai`、`registry.npmjs.org` 和 `github.com`。*

完整白名单比想象的长：浏览器登录还要 `hcaptcha.com` 和 `challenges.cloudflare.com`，claude.ai 的连接器走 `mcp-proxy.anthropic.com`，PR 评审状态查 `api.github.com`。有两个是接网关时特别容易忽略的：fast mode 的可用性检查永远走代理打 `api.anthropic.com`（不会打到网关）；WebFetch 的域名安全预检也会调 `api.anthropic.com`，除非你在设置里写 `skipWebFetchPreflight: true`。

如果公司代理就是不放 `api.anthropic.com`，用 Anthropic 兼容中转是现实解：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
claude
```

base URL 写裸域名，不带 `/v1`，因为 Claude Code 自己会拼 `/v1/messages`。Poixe 上列出的模型按 8 折计费（比厂商官方价低 20%），余额预充、$5 起充；2026-12-28 实测 `/v1/models` 返回 188 个 ID。这条线和本文相关的两点：主接口挂在 Cloudflare 后面，有 120 秒硬超时，长流式请求要换裸机直连接口（`api-eu-central-1-dc8.poixe.com`、`api-eu-central-1-dc15.poixe.com`）；另外当 `ANTHROPIC_BASE_URL` 指向自定义网关时，180 秒的 first-byte 死线不生效，但字节层看门狗（300 秒）、事件层看门狗（300 秒）和 5 分钟的 body idle 超时照旧。`API_TIMEOUT_MS`（默认 600000）限制的是等响应头的时间；`CLAUDE_STREAM_IDLE_TIMEOUT_MS` 低于 5 分钟会被抬到 5 分钟，上限 30 分钟。

如果 Poixe 接口能直连、只有其它流量需要走公司代理，把 `api.poixe.com` 加进 `NO_PROXY` 就行，别让 TLS 审计那一跳掺和。

## 参考来源

- Claude Code 文档 — Enterprise network configuration：https://code.claude.com/docs/en/network-config
- Claude Code 文档 — 环境变量参考：https://code.claude.com/docs/en/env-vars
- Claude Code 文档 — Settings：https://code.claude.com/docs/en/settings
- Poixe 文档 — 接口地址（主接口 / 直连接口与 120 秒超时）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 模型价格：https://poixe.com/pricing
