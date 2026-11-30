# 博客部署指南

你的博客已经用 Hexo + Fluid 主题搭建完成，代码位于 `/workspace/myblog`。

当前已有两个访问方式：

| 方式 | 状态 | 地址 |
|------|------|------|
| 沙箱在线预览 | ✅ 已上线 | https://a7aa71da350610379.app.workbuddy.host/?sharecode=ZQEWMWID7X |
| GitHub Pages | ✅ 已上线 | **https://gyt5255.github.io** |

> ✅ GitHub Pages 已部署完成：仓库 `gyt5255/gyt5255.github.io`（已设为 Public），main 分支，Pages 已开启并验证可访问。

---

## 一、部署到 GitHub Pages

### 第 1 步：获取 GitHub Token

GitHub 从 2021 年起不再支持用账号密码推送代码，需要使用 **Personal Access Token（个人访问令牌）**。

1. 打开 https://github.com/settings/tokens
2. 点击 **Generate new token** → **Generate new token (classic)**
3. 填写：
   - **Note**：随便填，比如 `hexo-blog`
   - **Expiration**：选 `No expiration`（永不过期）或按需选择
   - **勾选权限**：只勾选 `repo`（仓库完整权限）这一项即可
4. 拉到最底部点 **Generate token**
5. **立刻复制**生成的 token（格式类似 `ghp_xxxxxxxxxxxx`，只显示一次）

### 第 2 步：在 GitHub 创建仓库

1. 打开 https://github.com/new
2. **Repository name**：填写 `你的用户名.github.io`（比如 `zhangsan.github.io`）
   - ⚠️ 必须和你的用户名完全一致，包括大小写
3. 选择 **Public**
4. **不要**勾选 "Add a README file"
5. 点击 **Create repository**

### 第 3 步：执行一键部署

把下面的 `你的用户名` 和 `你的token` 替换成你自己的：

```bash
cd /workspace/myblog
GITHUB_TOKEN=你的token bash deploy.sh 你的用户名
```

脚本会自动完成：
- 更新 `_config.yml` 中的站点地址和仓库地址
- 清理并生成静态文件
- 推送到你的 GitHub 仓库

### 第 4 步：开启 GitHub Pages

1. 打开 `https://github.com/你的用户名/你的用户名.github.io`
2. 进入 **Settings** → **Pages**
3. **Build and deployment** → **Source** 选择 **Deploy from a branch**
4. **Branch** 选择 `main`，文件夹选 `/ (root)`
5. 点击 **Save**

等待 1-2 分钟，访问 **https://你的用户名.github.io** 即可看到博客。

---

## 二、日常写文章

### 新建文章

```bash
cd /workspace/myblog
hexo new "文章标题"
```

编辑 `source/_posts/文章标题.md`，用 Markdown 写作。

### 发布更新

```bash
GITHUB_TOKEN=你的token bash deploy.sh 你的用户名
```

---

## 三、安全建议（重要）

`deploy.sh` 会把 Token 写进 `_config.yml`。如果这个文件被提交到公开仓库，Token 会泄露。

**更安全的方案：GitHub Actions 自动部署**（可选，推荐长期使用）

1. 在 GitHub 仓库 Settings → Secrets and variables → Actions 中，新建一个 Secret 名为 `GH_TOKEN`，值为你的 Token
2. 在本项目创建 `.github/workflows/deploy.yml`：

```yaml
name: Deploy Hexo
on:
  push:
    branches: [main]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm install
      - run: npx hexo generate
      - uses: peaceiris/actions-gh-pages@v4
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}
          publish_dir: ./public
```

3. 以后写完文章只需把源码推送到 GitHub，Actions 会自动构建并部署，无需在本地保存 Token。

---

## 四、主题与配置

- **站点配置**：`_config.yml`（标题、描述、作者、URL 等）
- **主题配置**：`_config.fluid.yml`（导航、横幅、颜色、评论等）
- **主题文档**：https://hexo.fluid-dev.com/docs/guide/
- **文章目录**：`source/_posts/`
- **关于页面**：`source/about/index.md`

---

## 五、国内访问优化

GitHub Pages 在国内访问速度不稳定。如需加速，可以把 `public/` 目录的内容也上传到：

- **EdgeOne Pages**（腾讯云）：https://pages.edgeone.ai —— 支持拖拽上传，国内速度快，免费
- **Gitee Pages**：码云提供的 Pages 服务（可能需要实名认证）

这样两边都保留，国内走 EdgeOne，国外走 GitHub Pages。
