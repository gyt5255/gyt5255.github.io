# 博客部署指南

你的博客已用 Hexo + Fluid 主题搭建完成，代码位于 `/workspace/myblog`，并已启用 **GitHub Actions 自动部署**。

## 当前状态

| 项目 | 状态 |
|------|------|
| 主站地址 | **https://gyt5255.github.io** |
| 国内加速镜像 | **https://gyt5255-blog.netlify.app**（推荐国内访问） |
| 沙箱预览 | https://a7aa71da350610379.app.workbuddy.host/?sharecode=ZQEWMWID7X |
| 部署方式 | GitHub Actions（Token 存于 GitHub Secrets，本地无明文） |
| 源码分支 | `source` |
| 部署分支 | `main`（GitHub Pages 源） |
| 自动同步 | 推送源码后，GitHub Pages 与 Netlify 镜像同时自动更新 |

> 💡 **访问建议**：两个地址内容完全一致。国内网络访问 GitHub Pages 时快时慢，若遇到打不开或很慢，改用 Netlify 镜像地址即可。

---

## 一、日常写文章与发布（最常用）

### 1. 新建文章

```bash
cd /workspace/myblog
hexo new "文章标题"
```

编辑 `source/_posts/文章标题.md`，用 Markdown 写作。

### 2. 一键发布

```bash
bash deploy.sh "本次更新说明"
```

脚本会自动：提交源码改动 → 推送到 `source` 分支 → 触发 GitHub Actions 自动构建并部署到 `main`。

> 现在**本地不需要任何 Token**，Token 只存在于 GitHub Secrets 中。

### 3. 查看部署进度

https://github.com/gyt5255/gyt5255.github.io/actions

通常 1-2 分钟完成，部署完成后刷新 https://gyt5255.github.io 即可看到更新。

---

## 二、工作原理（了解即可）

```
你写文章 → git push 到 source 分支
              ↓
GitHub Actions 自动触发
  ├─ 检出 source 分支源码
  ├─ 安装 Node.js + npm ci
  ├─ hexo generate 生成静态文件
  └─ 推送 public/ 到 main 分支
              ↓
GitHub Pages 从 main 分支提供服务
```

工作流配置在 `.github/workflows/deploy.yml`。

---

## 三、安全保障说明

- ✅ Token 存于 GitHub 仓库的 **Secrets**（`GH_TOKEN`），只在 Actions 运行时注入，不会暴露在代码或日志中
- ✅ 本地 `_config.yml`、`deploy.sh` 中**无任何明文 Token**
- ✅ Token 已勾选 `repo` + `workflow` 权限，仅用于本仓库的部署

如需更换 Token：GitHub 仓库 → Settings → Secrets and variables → Actions → 更新 `GH_TOKEN`。

---

## 四、常用命令速查

| 操作 | 命令 |
|------|------|
| 新建文章 | `hexo new "标题"` |
| 本地预览 | `hexo s`（访问 http://localhost:4000） |
| 生成静态文件 | `hexo g` |
| 清理缓存 | `hexo clean` |
| 一键发布 | `bash deploy.sh "说明"` |

---

## 五、主题与配置

- **站点配置**：`_config.yml`（标题、描述、作者、URL 等）
- **主题配置**：`_config.fluid.yml`（导航、横幅、颜色、评论等）
- **主题文档**：https://hexo.fluid-dev.com/docs/guide/
- **文章目录**：`source/_posts/`
- **关于页面**：`source/about/index.md`

---

## 六、国内访问优化

GitHub Pages 在国内访问速度不稳定。如需加速，可以把 `public/` 目录的内容也上传到：

- **EdgeOne Pages**（腾讯云）：https://pages.edgeone.ai —— 支持拖拽上传，国内速度快，免费
- **Gitee Pages**：码云提供的 Pages 服务（可能需要实名认证）

这样两边都保留，国内走 EdgeOne，国外走 GitHub Pages。
