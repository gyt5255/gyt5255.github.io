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

## 六、评论系统（Twikoo）

博客文章底部已启用 **Twikoo 评论**，访客**无需登录**，填昵称即可用中文评论，支持表情。（图片上传已关闭，见下）

| 项目 | 值 |
|------|------|
| 后端（云函数） | `https://xwc.netlify.app/.netlify/functions/twikoo` |
| 后端控制台 | https://app.netlify.com/projects/xwc |
| 数据库 | MongoDB Atlas 集群 `cluster0.ylxzcrh.mongodb.net`，用户 `token2026` |
| 前端版本 | Twikoo 2.0.18（jsDelivr CDN） |
| 前端配置位置 | `_config.fluid.yml` → `twikoo.envId` |

**工作原理**：评论数据存在 MongoDB Atlas → Netlify 云函数作为 API → 博客前端通过 `envId` 调用。

**图片上传**：已关闭（2026-12-01）。此前使用腾讯云 COS 图床，因账号注销计划已清理：数据库 `test.config` 中 `IMAGE_CDN` 置空、`SHOW_IMAGE` 设为字符串 `"false"`（注意必须是字符串，布尔 false 会被 Twikoo 的 `|| "true"` 回退）、所有 `S3_*` 密钥字段已删除。评论区不再显示图片上传按钮，文字评论不受影响。若日后要恢复图片上传，重新配置图床并设 `IMAGE_CDN` + `SHOW_IMAGE: "true"` 即可。

**维护要点**：
- MongoDB 密码 / Netlify token 只存在 Netlify 环境变量和数据库配置中，源码里没有明文密码
- 若数据库密码变更，需同步更新 Netlify 站点 `xwc` 的环境变量 `MONGODB_URI`，然后重新部署云函数
- MongoDB Atlas 的 Network Access 需保持 `0.0.0.0/0` 放行（云函数出口 IP 不固定）
- 管理评论：首次打开某篇文章的评论区，点右上角 ⚙ 图标可设置管理密码，之后即可审核/删除评论

---

## 七、国内访问优化

GitHub Pages 在国内访问速度不稳定。如需加速，可以把 `public/` 目录的内容也上传到：

- **EdgeOne Pages**（腾讯云）：https://pages.edgeone.ai —— 支持拖拽上传，国内速度快，免费
- **Gitee Pages**：码云提供的 Pages 服务（可能需要实名认证）

这样两边都保留，国内走 EdgeOne，国外走 GitHub Pages。
