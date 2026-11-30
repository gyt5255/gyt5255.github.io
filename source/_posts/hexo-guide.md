---
title: Hexo 常用命令速查
date: 2026-11-29 15:30:00
categories:
  - 技术
tags:
  - Hexo
  - 教程
---

记录一下 Hexo 日常使用中最常用的命令，方便随时查阅。

## 新建文章

```bash
hexo new "文章标题"
# 简写
hexo n "文章标题"
```

生成的 Markdown 文件位于 `source/_posts/` 目录。

## 本地预览

```bash
hexo server
# 简写
hexo s
```

浏览器访问 `http://localhost:4000` 即可预览。

## 生成与部署

```bash
# 生成静态文件
hexo generate   # 简写 hexo g

# 部署到 GitHub Pages
hexo deploy     # 简写 hexo d

# 一条龙：清理 + 生成 + 部署
hexo clean && hexo g && hexo d
```

## 常用组合

| 场景 | 命令 |
|------|------|
| 写完文章本地看效果 | `hexo s` |
| 发布到线上 | `hexo g -d` |
| 样式没更新 | `hexo clean && hexo g` |

> 💡 提示：生成的文件在 `public/` 目录，里面就是纯静态网页，可以部署到任何静态托管平台。
