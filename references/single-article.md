# 路 1 — 单篇公众号文章阅读

两条互补路径，按需选一条；强场景**两条都跑**做交叉验真。

## 路 1a — wexin-read-mcp（结构化字段 + 内部链接）

**强项**：返回标准化 JSON（title / author / content / cover_url / 内部跳转 markdown 链接 全保留）  
**弱项**：`publish_time` 经常返回 `"未知时间"`

### 前置依赖（容易踩坑）

底层依赖 `url-md` binary 必须在 `$PATH`。MCP server 启动时如缺会报：

```
url-md binary not found in PATH.
Install:
  curl -fsSL https://raw.githubusercontent.com/Bwkyd/url-md/main/install.sh | bash
```

#### 我们采用的**离线**装法（不跑陌生 install.sh）

```bash
# arm64 mac
cd /tmp && curl -sL https://github.com/Bwkyd/url-md/releases/download/v0.2.0/url-md-aarch64-apple-darwin.tar.gz -o url-md.tgz
tar xzf url-md.tgz
sudo mv url-md /opt/homebrew/bin/url-md  # 或 ~/.local/bin/ 但 MCP 子进程未必继承
chmod +x /opt/homebrew/bin/url-md
url-md --version  # 应输出 0.2.0
```

x86_64 mac 换 `url-md-x86_64-apple-darwin.tar.gz`。

### 调用

```
mcp__wexin-read-mcp__read_weixin_article(url: "https://mp.weixin.qq.com/s/...")
```

返回结构：

```json
{
  "success": true,
  "title": "...",
  "author": "...",
  "publish_time": "未知时间",   // ⚠️ 经常缺
  "content": "...markdown...",
  "cover_url": "https://mmbiz.qpic.cn/...",
  "error": null
}
```

## 路 1b — exa.web_fetch_exa（带 published 时间）

**强项**：`Published:` 字段稳定；段落清晰  
**弱项**：内部 mp.weixin 跳转链接被剥离；只能给纯文本 markdown

### 前置依赖

`mcporter` 已安装、`exa` MCP server 已注册（运行 `mcporter list exa` 验真）。

### 调用

```bash
mcporter call 'exa.web_fetch_exa(urls: ["https://mp.weixin.qq.com/s/..."])'
```

> ⚠️ **失真修正**：旧版 `agent-reach/references/web.md` 把工具名写成 `crawling_exa`，实际是 `web_fetch_exa`。若看到 `Tool crawling_exa not found` 报错，按本文档纠正。

输出结构（纯文本）：

```
Title: ...
URL: ...
Author: ...
Published: 2026-05-12T14:57:14.000Z
...正文...
```

## 何时两条都跑

- 需要 publish_time + 内部链接同时存在
- 怀疑某一路 OCR/解析失真，做交叉验真
- 文章被删除前抢救（双备份）

## fallback 链

```
exa.web_fetch_exa
  └─ 失败 / publish_time 即可 → wexin-read-mcp
       └─ 仍失败 → 路 3（用户扫码后从 :3000 导出该篇）
            └─ 仍失败 → Camoufox `~/.agent-reach/tools/wechat-article-for-ai/main.py`（反爬最强但慢）
```

## ❌ 不可用路径

- Jina Reader（`r.jina.ai/<wechat-url>`）— **被 CAPTCHA 拦截**，agent-reach 文档已明确标注
- 直接 `curl mp.weixin.qq.com` — 95% 概率被 `environment_check` 风控页拦
- WebFetch tool — 内置 Claude WebFetch 对 mp.weixin 命中率低
