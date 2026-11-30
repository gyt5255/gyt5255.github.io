#!/bin/bash
# Hexo 博客一键发布脚本（GitHub Actions 方案）
#
# 原理：把源码提交并推送到 source 分支 → GitHub Actions 自动构建 → 部署到 main 分支
# Token 只存于 GitHub Secrets 中，本地无需任何 Token
#
# 用法：
#   bash deploy.sh                      # 自动提交所有改动并发布
#   bash deploy.sh "提交说明"           # 带自定义提交说明

set -e

cd "$(dirname "$0")"

MESSAGE="${1:-更新博客 $(date '+%Y-%m-%d %H:%M')}"
REMOTE_URL="${GITHUB_REMOTE:-https://github.com/gyt5255/gyt5255.github.io.git}"

echo "🚀 开始发布博客..."

# 检查是否有改动
if [ -z "$(git status --porcelain)" ]; then
  echo "ℹ️  没有需要提交的改动，直接触发重新部署..."
else
  git add -A
  git -c user.name="gyt5255" -c user.email="gyt5255@users.noreply.github.com" commit -m "$MESSAGE"
  echo "✅ 源码已提交"
fi

# 推送到 source 分支（会触发 GitHub Actions）
echo "📤 推送源码到 source 分支..."
if git remote get-url origin >/dev/null 2>&1; then
  git push origin source
else
  # 没有配置 remote（不带 Token，公开仓库推送时需本地已配置 Git 凭据）
  git push "$REMOTE_URL" source
fi

echo ""
echo "🎉 已推送！GitHub Actions 正在自动构建并部署..."
echo "🌐 稍等 1-2 分钟后访问：https://gyt5255.github.io"
echo "📊 部署进度：https://github.com/gyt5255/gyt5255.github.io/actions"
