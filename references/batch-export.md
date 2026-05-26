# 路 3 — 某公众号全量历史批量导出

复用本地 `~/Documents/wechat-article-exporter/`（GitHub: [wechat-article/wechat-article-exporter](https://github.com/wechat-article/wechat-article-exporter)）。**不要**在 skill 里重写这个 SPA。

## 起服务

```bash
cd ~/Documents/wechat-article-exporter
nohup yarn dev > /tmp/wae.log 2>&1 &
disown
sleep 20
lsof -iTCP:3000 -sTCP:LISTEN  # 验证端口起来
curl -sI http://localhost:3000/ | head -3  # 期望 HTTP/1.1 200
```

打开浏览器到 `http://localhost:3000/`。

### macOS 已知坑

- ❌ `timeout 25 yarn dev` — macOS 无 `timeout` 命令（要 `brew install coreutils` 用 `gtimeout`，或直接 `nohup ... &`）
- ❌ `yarn install | tail -20` — yarn1 install 实测 ~35 分钟，**管道包裹会误判卡死**（前置 memory 已记录）
- 端口冲突：8765 在 LLM-Wiki opc-dashboard 占着，本服务用 3000 安全

## 登录

1. 浏览器扫**微信扫码登录**（用任意一个有公众号订阅的微信账号）
2. 进入 dashboard，左侧搜索栏输入公众号名（如「不懂经也叔的Rust」）
3. 点击命中卡片 → 进入该号文章列表

## 导出格式（按需选）

工具支持 6 种格式：

| 格式 | 用途 |
|---|---|
| **html** | 100% 还原排版样式（含图片打包），归档首选 |
| **md** | 喂给 LLM 做语料，**推荐**给 `LLM-Wiki/sources/` |
| **docx** | 转交给非技术用户 / 飞书云文档 |
| **json** | 结构化二次加工 |
| **excel** | 含阅读量/评论数据时（需抓包 credentials，见上游文档） |
| **txt** | 纯文本最小依赖 |

## 高级过滤

- 按作者 / 标题 / 发布时间 / 原创标识 / 合集
- 合集下载
- 图文消息 / 视频分享消息

## 导出后归档建议

```
~/Documents/LLM-Wiki/sources/wechat-mp/<公众号名>/
  ├─ 2026-05-12_今天比任何时候都更容易翻身.md
  ├─ 2026-05-08_xxx.md
  └─ _index.md  # 手写本号简介
```

然后在 `~/Documents/LLM-Wiki/concepts/` 做综合页时 wikilink 进去。

## 失真护栏

- **不替用户扫码**：扫码必须用户在浏览器里完成
- **不上传 cookies**：导出工具 SPA 自动管 cookies，不要 grep 出来
- **首次安装别 panic**：`yarn install` 35 分钟正常，不要终止
- **关停**：`kill <pid>` 或 `lsof -iTCP:3000 -sTCP:LISTEN` 找 PID

## 关停服务

```bash
PID=$(lsof -iTCP:3000 -sTCP:LISTEN -t)
kill $PID
```

## 上游变动告警

- 项目域名 2026 年改了：下载站从 `wxdown.online` 迁到 `mptext.top`
- 文档站：[docs.mptext.top](https://docs.mptext.top)
- 仓库本身依然在 [github.com/wechat-article/wechat-article-exporter](https://github.com/wechat-article/wechat-article-exporter)
