# 路 4 — 公众号 RSS 订阅（自部署 WeWe-RSS）

公众号本身不提供 RSS。路 4 用 [cooderl/wewe-rss](https://github.com/cooderl/wewe-rss) 自部署服务把公众号转 RSS / Atom / JSON Feed。

⚠️ **v0.1 状态**：schema 已验真（2026-05-26），实际部署待**首次使用时**走 N=1。当前本 skill 提供"起服务指针"，不做完整托管。

## 为什么不用 RSSHub 公共节点

公共 `rsshub.app` 节点对 `/wechat/mp` 路由限流/封号严重，不可靠。自部署 wewe-rss 是 2026 年公众号 RSS 唯一靠谱路径。

## 部署（docker）

### 选项 A：SQLite（推荐 N=1）

```bash
docker run -d \
  --name wewe-rss \
  -p 4000:4000 \
  -v ~/wewe-rss-data:/app/data \
  -e AUTH_CODE=<自定义6位密码> \
  cooderl/wewe-rss-sqlite:latest
```

### 选项 B：MySQL（生产）

```bash
docker network create wewe-rss
docker run -d --name wewe-rss-db --network wewe-rss \
  -e MYSQL_ROOT_PASSWORD=<dbpass> \
  -e MYSQL_DATABASE=wewe-rss \
  mysql:8

docker run -d --name wewe-rss -p 4000:4000 --network wewe-rss \
  -e DATABASE_URL='mysql://root:<dbpass>@wewe-rss-db:3306/wewe-rss?schema=public' \
  -e AUTH_CODE=<自定义6位密码> \
  cooderl/wewe-rss:latest
```

## 授权扫码（关键步骤）

⚠️ **是微信读书 app 扫码，不是公众号扫码**

1. 打开 `http://localhost:4000/dash/login`，输入 AUTH_CODE
2. 进入「账号管理」→「添加账号」
3. **手机微信读书 App** 扫页面上的二维码
4. **不要勾选**「24 小时自动登出」选项（勾了之后第二天就废）
5. 等账号状态变绿色 = 授权成功

## 订阅公众号

1. 在 wewe-rss dashboard「公众号源」→「添加公众号」
2. 搜索公众号名（如「不懂经也叔的Rust」）
3. 点订阅，系统自动开始抓取历史 + 监听新文章

## RSS endpoint

```
http://localhost:4000/feeds/all.rss             # 所有订阅聚合
http://localhost:4000/feeds/all.atom
http://localhost:4000/feeds/all.json

http://localhost:4000/feeds/MP_WXS_<id>.rss     # 单个公众号
http://localhost:4000/feeds/MP_WXS_<id>.atom
http://localhost:4000/feeds/MP_WXS_<id>.json
```

### 参数

| 参数 | 用法 |
|---|---|
| `limit=30` | 最近 N 篇 |
| `title_include=关键词` | 标题白名单过滤 |
| `title_exclude=关键词` | 标题黑名单过滤 |
| `update=true` | 强制立即抓取一次 |

## 喂给客户端

| 客户端 | 配置方法 |
|---|---|
| **Obsidian RSS 插件** | `http://localhost:4000/feeds/MP_WXS_xxx.rss` |
| **Reeder / NetNewsWire** | 同上 |
| **Inoreader / Feedly** | 需要 wewe-rss 暴露公网（**不推荐**，cookies 等于把账号送出去） |

## 失真护栏

- **不上云**：wewe-rss 必须**本机或可信内网**部署，暴露公网风险极大
- **不替用户扫码**：授权环节用户自己扫
- **不要重启 docker**：cookies 持久化在 volume 里，重启不丢；但删 container + 删 volume 就要重扫
- **AUTH_CODE 别用弱密码**：本地虽然安全，但要养成习惯
- **24h 自动登出**：✅ 关闭它，否则 cookie 一天就废

## 与路 3 的边界

| 需求 | 选 |
|---|---|
| 一次性导出某号历史全量 | 路 3 wechat-article-exporter |
| 长期跟读、新文章自动推 | 路 4 wewe-rss |
| 全文阅读 + 历史归档 | 路 3 + 路 4 并行 |

## 上游

- repo：[github.com/cooderl/wewe-rss](https://github.com/cooderl/wewe-rss)
- docker hub：`cooderl/wewe-rss`、`cooderl/wewe-rss-sqlite`
- 文档：见 repo README，作者维护活跃
