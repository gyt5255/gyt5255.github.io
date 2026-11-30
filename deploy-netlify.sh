#!/bin/bash
# Netlify 镜像部署脚本
# 用法: NETLIFY_TOKEN=xxxx bash deploy-netlify.sh
# 令牌只在本脚本运行时使用，不会写入任何仓库或配置文件

set -e
TOKEN="${NETLIFY_TOKEN:?请先设置 NETLIFY_TOKEN 环境变量}"
cd "$(dirname "$0")"

SITE_NAME="gyt5255-blog"

echo "🚀 开始部署 Netlify 镜像..."

# 1. 生成静态文件
echo "📦 生成静态文件..."
hexo clean >/dev/null 2>&1
hexo generate >/dev/null 2>&1

# 2. 创建或复用 Netlify 站点
if [ -f .netlify-site-id ]; then
  SITE_ID=$(cat .netlify-site-id)
  echo "♻️  复用已有站点 ID: $SITE_ID"
else
  echo "🆕 创建新站点..."
  RESP=$(curl -s -X POST "https://api.netlify.com/api/v1/sites" \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"$SITE_NAME\"}")
  SITE_ID=$(echo "$RESP" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('id',''))" 2>/dev/null || true)
  if [ -z "$SITE_ID" ]; then
    echo "❌ 创建站点失败: $RESP"
    exit 1
  fi
  echo "$SITE_ID" > .netlify-site-id
  echo "✅ 站点已创建: $SITE_ID"
fi

# 3. 上传静态文件
echo "📤 上传文件到 Netlify..."
npx netlify deploy --dir=public --prod --site="$SITE_ID" --auth="$TOKEN"

echo "✅ 部署完成！"
echo "🌐 访问地址: https://$SITE_NAME.netlify.app"
