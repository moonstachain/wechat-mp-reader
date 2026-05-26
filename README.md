# wechat-mp-reader

> 微信公众号文章读取/爬取的薄壳 router skill —— 四路按场景路由，**不重写**任何后端，只做选路 + 起服务指针 + 失真护栏。

Claude Code / Claude Agent SDK skill。安装到 `~/.claude/skills/wechat-mp-reader/` 后自动触发。

## 四路决策表

| 场景 | 后端 | 验真 |
|---|---|---|
| 单篇 URL 读全文，要 publish_time / cover | `exa.web_fetch_exa`（mcporter） | N=1 ✅ |
| 单篇 URL 读全文，要结构化字段 / 内部跳转链接 | `mcp__wexin-read-mcp__read_weixin_article` | N=1 ✅ ⚠️ publish_time 缺 |
| 跨号主题搜索 | `exa.web_search_exa` | N=1 ⚠️（不能按号过滤） |
| 某号全量历史导出 | [wechat-article/wechat-article-exporter](https://github.com/wechat-article/wechat-article-exporter) `:3000` | N=1 ✅（service-up） |
| 公众号 → RSS 订阅 | [cooderl/wewe-rss](https://github.com/cooderl/wewe-rss) docker | schema ✅，N=2 待 |

## 为什么是 router 不是单体

- mp.weixin 反爬强，单点解决方案易碎；多路 fallback 比单路鲁棒
- 单篇 / 主题 / 全量 / 订阅 四种诉求差异大，强行融合是过度抽象
- 与已有本地工具（`wechat-article-exporter` 本地 repo、`wexin-read-mcp` MCP、Exa MCP）协作，不重复造轮

## 何时不触发

- 写公众号文章 → `wechat-writer`
- 微信群聊情报 → `wechat-radar-dashboard`
- 一般网页 → `agent-reach` web / Jina Reader
- 微博 / 小红书 / 抖音 → `agent-reach` social

## 失真护栏

四条 N=1 验证暴露的失真已写进 [`references/dry-run-evidence.md`](references/dry-run-evidence.md)：

1. `wexin-read-mcp` `publish_time` 经常缺 → 双路 fallback
2. 旧 agent-reach 文档把 `web_fetch_exa` 错写成 `crawling_exa` → 已纠正
3. Exa 不支持按公众号名过滤 → 路 2 重新定位为"主题召回"
4. `wexin-read-mcp` 隐式依赖 `url-md` binary → `scripts/install-url-md.sh` 一键装
5. macOS 无 `timeout` 命令 → 用 `nohup ... &`
6. yarn1 install ~35min 不要管道包裹

## 安装

```bash
# 本地（Claude Code 个人）
git clone https://github.com/moonstachain/wechat-mp-reader.git ~/.claude/skills/wechat-mp-reader
```

依赖（按用到的路装）：

- 路 1a：`scripts/install-url-md.sh` 装 url-md binary + 配 `mcp__wexin-read-mcp__*` MCP server
- 路 1b / 2：`mcporter` + `exa` MCP server（详见 [Exa MCP](https://exa.ai/mcp)）
- 路 3：`~/Documents/wechat-article-exporter/`（[github.com/wechat-article/wechat-article-exporter](https://github.com/wechat-article/wechat-article-exporter)）+ Node 20+
- 路 4：Docker + 微信读书账号

## License

MIT
