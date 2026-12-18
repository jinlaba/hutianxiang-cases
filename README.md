# 胡天祥 · 财务管理与业财融合精选案例合集（脱敏版）

> 在线交互式脱敏作品集：支持桌面端、手机端（微信 / Boss直聘打开）、视角切换（全景 / 财务经理 / 财务BP·经营BP）以及一键导出 A4 精排 PDF。

- **线上访问地址（推送启用 Pages 后）**：`https://jinlaba.github.io/hutianxiang-cases/`
- **关联在线简历**：`https://jinlaba.github.io/hutianxiang-resume/`
- **关联在线看板 Demo**：
  - 食品电商盈利分析看板：`https://jinlaba.github.io/Baotao-Profit-Demo/`
  - 房产租赁经营分析看板：`https://jinlaba.github.io/dingding-house-demo/`

## 一键发布到 GitHub Pages

```bash
GH_TOKEN=ghp_你的新Token bash publish.sh
```

脚本会自动：
1. 探测本机 Clash 代理 `http://127.0.0.1:7897`（无则直连）；
2. 检查 GitHub 仓库 `jinlaba/hutianxiang-cases` 是否存在，不存在则自动创建（公开仓库，用于 GitHub Pages）；
3. 推送 `main` 分支并自动开启 GitHub Pages（`main` 分支根目录）；
4. 整个过程 `GH_TOKEN` 仅在内存中用于本次请求，不写入磁盘、不进 `.git/config`。
