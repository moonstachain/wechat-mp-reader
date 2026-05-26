# N=1 dry-run evidence — 2026-05-26

> 这份 evidence 是 skill v0.1 蒸馏前跑的 ground truth 验证。任何 v0.2+ 改路径都应在此追加 N=2 entry。

## 测试输入

```
URL: https://mp.weixin.qq.com/s/u1Dqxt9tarptqFpLn8JY4Q
```

## 真值（多源交叉确认）

| 字段 | 值 | 验真源 |
|---|---|---|
| 标题 | 今天比任何时候都更容易翻身：300 年现代财富史揭穿了一个时代错觉 | 路 1a + 路 1b 一致 |
| 公众号名 | 不懂经也叔的Rust | 路 1a 返回 + 文末「不懂经的经叔」自署 |
| 文章作者署名 | 经叔 / 不懂经 | 文末自述 |
| 发布时间 | 2026-05-12 14:57 | 路 1b（路 1a 缺） |
| 字数（粗估） | ~9500 中文字 | 路 1a content 长度 |
| 主题 | Joseph Moore《How to Get Rich in American History》读后感 + Fast/Slow Time + 悲叹工业 | 通读 |
| 关联号外链 | budongjing.com + 知识星球 | 文末 |

## 四路结果

### 路 1a — wexin-read-mcp

```
mcp__wexin-read-mcp__read_weixin_article(url=https://mp.weixin.qq.com/s/u1Dqxt9tarptqFpLn8JY4Q)
```

**首次报错**：

```json
{"success":false,"error":"url-md binary not found in PATH..."}
```

→ 装 `url-md v0.2.0`（aarch64 mac）到 `/opt/homebrew/bin/url-md` 后重试 → ✅

**返回字段**：

| 字段 | 状态 |
|---|---|
| `title` | ✅ 准确 |
| `author` | ✅ "不懂经也叔的Rust" |
| `publish_time` | ❌ "未知时间" |
| `content` | ✅ 完整 markdown ~28KB，保留内部 mp.weixin 跳转链接 |
| `cover_url` | ✅ |

### 路 1b — exa.web_fetch_exa

```bash
mcporter call 'exa.web_fetch_exa(urls: ["https://mp.weixin.qq.com/s/u1Dqxt9tarptqFpLn8JY4Q"])'
```

**首次报错**：`Tool crawling_exa not found` —— agent-reach v0.x 文档把工具名写错了。

**改为 `web_fetch_exa` 后** → ✅

**返回字段**：

| 字段 | 状态 |
|---|---|
| `Title` | ✅ |
| `URL` | ✅ |
| `Author` | ✅ "不懂经也叔的Rust" |
| `Published` | ✅ `2026-05-12T14:57:14.000Z` |
| 正文 | ✅ 段落清晰，但内部链接被压平 |

### 路 2 — exa.web_search_exa

**Query 1**: `"不懂经也叔的Rust 公众号"` numResults=5  
→ ❌ 全部召回到 [sunface/rust-course](https://github.com/sunface/rust-course) 等 rust 编程教程

**Query 2**: `"不懂经 经叔 财富 site:mp.weixin.qq.com"` numResults=5  
→ ⚠️ 召回了 5 篇 mp.weixin 文章（《家族财富应该向谁分配》《李嘉诚家族财富基金》等），**全都不是该号**

**Query 3**: `"经叔 budongjing 主权个人 纳瓦尔"` numResults=5  
→ ⚠️ 召回 xiaobot/腾讯新闻/PDF，**0 篇该号 mp.weixin 文章**

**结论**：Exa **不能按公众号过滤**。某号文章 = 走路 3。路 2 仅适合"全网主题召回"。

### 路 3 — wechat-article-exporter

```bash
cd ~/Documents/wechat-article-exporter
nohup yarn dev > /tmp/wae.log 2>&1 & disown
sleep 22
lsof -iTCP:3000 -sTCP:LISTEN
```

→ ✅ `node 4796 liming 14u IPv6 ... TCP localhost:hbci (LISTEN)`  
→ ✅ `curl -sI http://localhost:3000/` 返回 `HTTP/1.1 200`  
→ ✅ HTML 头部 `x-powered-by: Nuxt`（SPA SSR 内容为空属正常）

未做扫码登录 + 实际导出（需用户在浏览器扫码），本次 dry-run 只验"服务能起 + UI 可达"。

### 路 4 — wewe-rss schema

通过 [github.com/cooderl/wewe-rss](https://github.com/cooderl/wewe-rss) README 验真：

| 验真点 | 结果 |
|---|---|
| docker compose 命令 | ✅ mysql + sqlite 两版本 |
| RSS endpoint pattern | ✅ `/feeds/{all,MP_WXS_xxx}.{rss,atom,json}` |
| 授权方式 | ✅ **微信读书 App** 扫码（不是订阅号扫码） |
| 输出格式 | ✅ RSS + Atom + JSON Feed |
| 24h 自动登出陷阱 | ✅ 文档明确警告 |

未跑实际部署（需 docker daemon + 用户读书账号），留 N=2。

## 失真清单（写进 SKILL.md 护栏）

1. ⚠️ **wexin-read-mcp `publish_time` 经常 "未知时间"** → 默认双路 fallback
2. ⚠️ **agent-reach 旧文档把 `web_fetch_exa` 写成 `crawling_exa`** → skill 已纠正
3. ⚠️ **Exa 不支持按公众号名过滤** → 路 2 定位为"主题召回"非"号召回"
4. ⚠️ **wexin-read-mcp 隐式依赖 `url-md` binary** → SKILL.md / single-article.md 写明前置装法
5. ⚠️ **macOS 无 `timeout` 命令** → batch-export.md 写明用 `nohup ... &`
6. ⚠️ **yarn1 install ~35min 不要管道包裹** → memory 已记，batch-export.md 复述

## v0.2 升级 backlog

- [ ] N=2 实跑 wewe-rss docker 部署 + 真实扫码 + RSS feed 抓取一轮
- [ ] N=2 用第二个公众号验证路 1/2/3
- [ ] 路 1 增加 Camoufox fallback（agent-reach 已有 `~/.agent-reach/tools/wechat-article-for-ai/main.py`）
- [ ] 路 3 加 "导出后自动归档到 LLM-Wiki/sources/wechat-mp/" 脚本
