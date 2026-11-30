#!/bin/bash
# Hexo 博客一键部署到 GitHub Pages
# 用法：GITHUB_TOKEN=你的token bash deploy.sh 你的用户名

set -e

USERNAME="$1"
TOKEN="$GITHUB_TOKEN"

if [ -z "$USERNAME" ]; then
  echo "❌ 请提供 GitHub 用户名"
  echo "用法：GITHUB_TOKEN=你的token bash deploy.sh 你的用户名"
  exit 1
fi

if [ -z "$TOKEN" ]; then
  echo "❌ 请通过环境变量 GITHUB_TOKEN 提供 GitHub Personal Access Token"
  echo "用法：GITHUB_TOKEN=你的token bash deploy.sh 你的用户名"
  exit 1
fi

REPO="https://${TOKEN}@github.com/${USERNAME}/${USERNAME}.github.io.git"
CONFIG="_config.yml"

echo "🚀 开始配置部署到 https://${USERNAME}.github.io"

# 更新 _config.yml 中的 url 和 deploy 配置
python3 - "$REPO" "$USERNAME" <<'PYEOF'
import sys, re
repo, username = sys.argv[1], sys.argv[2]
path = "_config.yml"
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

# 更新 url
content = re.sub(r'^url: .*$', f'url: https://{username}.github.io', content, flags=re.MULTILINE)

# 更新 deploy 区块
new_deploy = f'''deploy:
  type: git
  repo: {repo}
  branch: main'''

# 匹配从 "deploy:" 到文件末尾（deploy 在文件最后）
content = re.sub(r'^deploy:\n(?:  .*\n?|\s*)*$', new_deploy + '\n', content, flags=re.MULTILINE)

with open(path, "w", encoding="utf-8") as f:
    f.write(content)
print("✅ 配置文件已更新")
PYEOF

echo ""
echo "📦 开始生成并部署..."
hexo clean
hexo generate
hexo deploy

echo ""
echo "🎉 部署完成！"
echo "🌐 你的博客地址：https://${USERNAME}.github.io"
echo ""
echo "⚠️  安全提示：deploy 配置中的 Token 是敏感信息。"
echo "   部署完成后建议改用 GitHub Actions 方案（见 DEPLOY.md），避免在配置文件中明文保存 Token。"
