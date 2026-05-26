# 路 2 — 跨号主题搜索

**核心定位修正**：Exa **不支持**按公众号名/作者过滤，**只能按主题召回**。如果用户问"某号写过哪些 X 主题"，路 2 只能给"全网范围内 X 主题的公众号文章"，不能给"该号的 X 主题文章"。要做"某号全量"必须走路 3。

## 调用

```bash
mcporter call 'exa.web_search_exa(query: "<主题描述>", numResults: 5)'
```

或带 includeDomains（mcporter 透传到 Exa）：

```bash
mcporter call 'exa.web_search_exa(query: "<主题> site:mp.weixin.qq.com", numResults: 5)'
```

返回结构：

```
Title: ...
URL: https://mp.weixin.qq.com/s/...
Published: ...
Author: <文章里出现的 author 字段，未必是公众号名>
Highlights: ...
```

## Query 写法（5 条失败模式 + 修法）

| ❌ 失败 query | 失败原因 | ✅ 修法 |
|---|---|---|
| `"不懂经也叔的Rust 公众号"` | "Rust" 关键词被语言污染，召回 rust-course 仓库 | 用主题词替代号名：`"AI 折叠 K型分化"` |
| `"经叔"` | 中文短名歧义太大，命中"游戏进入叔系时代"等无关文 | 加 2-3 个该号常用术语：`"经叔 budongjing 主权个人"` |
| `"site:mp.weixin.qq.com"` 单独 | Exa 把它当全域，结果泛滥 | 必加主题词 |
| `"category:people 不懂经"` | category 是 Exa 专属语义不通用 | 别用 category，用自由文本 |
| `"author:..."` 字面 | Exa 不支持 author 过滤 DSL | 删除 author DSL，写文本 query |

## 验真原则

- query 含**至少 2 个领域术语**才能过滤掉同字面的无关结果
- 看 `URL` 是否 `mp.weixin.qq.com/s/...` 路径（其他是子页或非文章）
- `Author` 字段是文章里的 author，不一定是公众号本身的名字

## ❌ 不能做的事

- "把 XX 公众号的所有文章列出来" → 走**路 3**
- "按时间排序某号 2025 年的文章" → 走**路 3** + 在 exporter 里 filter
- "找出 XX 写过的所有 K 型分化文章" → 路 3 导出后用 grep 而不是路 2

## fallback 链

```
路 2（Exa 主题搜索）
  └─ 召回不够 / 想要"某号视角" → 路 3 + 用户先扫码授权 + 全量导出后过滤
       └─ 想做长期追踪 → 路 4 RSS 订阅 + 客户端搜索
```
