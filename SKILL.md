---
name: wechat-mp-reader
description: 微信公众号文章读取/爬取的薄壳 router skill —— 四路（单篇阅读 + 主题搜索 + 某号全量历史导出 + RSS 订阅）按场景路由到不同后端。当用户提到「读公众号 / 爬公众号 / 公众号文章 / mp.weixin URL / 导出某公众号全量 / 公众号 RSS / 订阅公众号」时触发。与 wechat-writer（写作生产）、wechat-radar-dashboard（微信群聊情报）、agent-reach 的 web 子分类（旧版含失真）划边界。
---

# wechat-mp-reader

> 四路路由层，**不重写**任何后端工具，只做"按场景选路 + 起服务指针 + 失真护栏"。

## 何时触发

- 给出 `https://mp.weixin.qq.com/s/...` URL 让我读全文
- "把某公众号的所有历史文章批量下载"
- "搜某个主题在公众号里被怎么写"
- "我想订阅这个公众号的 RSS"
- "公众号爬虫"

## 何时不触发（边界）

| 关键词 | 应去 |
|---|---|
| "写一篇公众号文章 / 起稿 / 续写" | `wechat-writer` |
| "微信群聊摘要 / 群情报 / @我的消息" | `wechat-radar-dashboard` |
| 一般网页（非 mp.weixin） | `agent-reach` web 子分类 / Jina Reader |
| 微博 / 小红书 / 抖音 | `agent-reach` social 子分类 |

## 四路决策表

| 场景 | 路 | 后端 | 验真 |
|---|---|---|---|
| 单篇 URL 读全文，要 publish_time / cover | **路 1b** | `exa.web_fetch_exa`（mcporter） | dry-run ✅ |
| 单篇 URL 读全文，要内部跳转链接 / 结构化字段 | **路 1a** | `mcp__wexin-read-mcp__read_weixin_article` | dry-run ✅ ⚠️ publish_time 缺失 |
| 跨号主题搜索（"AI 折叠 怎么写"） | **路 2** | `exa.web_search_exa` + 主题关键词（**不要**只放公众号名） | dry-run ⚠️ |
| 某公众号全量历史导出（含阅读量/评论） | **路 3** | `wechat-article-exporter` 本地 :3000（用户扫码） | dry-run ✅ |
| 公众号→RSS/Atom/JSON Feed 持续订阅 | **路 4** | 自部署 `cooderl/wewe-rss` docker | schema 验真 ✅，扫码 + DB 待用户首次部署 |

详见 `references/{single-article,search,batch-export,rss-subscribe}.md`。

## N=1 dry-run evidence（2026-05-26）

测试 URL：`https://mp.weixin.qq.com/s/u1Dqxt9tarptqFpLn8JY4Q`  
真值：标题《今天比任何时候都更容易翻身：300 年现代财富史揭穿了一个时代错觉》/ 作者「不懂经也叔的Rust」/ 发布 2026-05-12 14:57

| 路 | 跑通 | 失真清单 |
|---|---|---|
| 1a wexin-read-mcp | ✅ 取到 title/author/正文/cover_url/内部链接 | ⚠️ `publish_time:"未知时间"`；首次报错 `url-md binary not found`（路 1a 须先装 url-md，见 `references/single-article.md`） |
| 1b exa.web_fetch_exa | ✅ 取到 title/author/published/正文 | agent-reach v0.x doc 错写成 `crawling_exa` —— 实际工具名是 `web_fetch_exa` |
| 2 exa.web_search_exa | ⚠️ "不懂经也叔的Rust 公众号" 被 "Rust" 关键词污染，召回到 rust-course 仓库 | **Exa 不支持按公众号名过滤**；只能按主题召回；author 字段也不指公众号作者 |
| 3 wechat-article-exporter | ✅ `:3000` 起 200，Nuxt SPA SSR 几乎空（login UI client-side） | macOS 无 `timeout` 命令（用 `nohup ... &`）；首次 `yarn install` 实测 ~35 分钟，**不要** `\| tail` 包裹会误判卡死 |
| 4 wewe-rss schema | ✅ docker 命令 + `/feeds/MP_WXS_xxx.(rss\|atom\|json)` endpoint | 需 mysql/sqlite + 微信**读书**账号扫码（非订阅号扫码）+ 别勾"24h 自动登出" |

## 安全与失真护栏

- **不发明 endpoint**：四路全部对应已验证的后端，不要在 skill 里编造 url-md 之外的二进制
- **不替用户扫码**：路 3/4 都需扫码授权，skill 只到"起服务 + 给出登录指针"为止
- **publish_time 双源**：路 1a 失败时回落到路 1b，反之亦然
- **Exa 失真补丁**：agent-reach 旧文档写 `crawling_exa` 错；本 skill 已更正为 `web_fetch_exa`
- **不破坏既有项目**：路 3 `~/Documents/wechat-article-exporter/` 已部署，**不要 `rm -rf` 重装**

## 与其他 skill 协作

```
用户给 mp.weixin URL
  └─> 本 skill 路 1（先 1b 后 1a fallback）
       └─> 抓回正文 → 喂给 wechat-writer 续写 / hv-deep-research 拆解 / qiqiao-linglong 追问意图
某号要长期跟读
  └─> 本 skill 路 4（wewe-rss → RSS）
       └─> Obsidian RSS / Reeder / Inoreader 订阅
某号要全量历史导出做语料
  └─> 本 skill 路 3（:3000 扫码导出 markdown）
       └─> 喂给 LLM-Wiki sources/ 做语料层
```

## 参考

- [references/single-article.md](references/single-article.md) — 路 1a/1b 单篇阅读详细命令
- [references/search.md](references/search.md) — 路 2 主题搜索的 query 写法（含 5 条失败模式）
- [references/batch-export.md](references/batch-export.md) — 路 3 wechat-article-exporter 起服务 + 导出
- [references/rss-subscribe.md](references/rss-subscribe.md) — 路 4 wewe-rss 自部署
- [references/dry-run-evidence.md](references/dry-run-evidence.md) — 2026-05-26 N=1 完整 evidence
