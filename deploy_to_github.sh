#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="${1:-diamond-sutra-study}"
GH_USER="${2:-felixwqp}"

echo "=== 正在通过本机已授权的 Git / GitHub 凭证发布《金刚经》交互研习网站 ==="

if [ ! -d .git ]; then
  git init -b main
fi

git add index.html manifest.json sw.js icon.svg .nojekyll netlify.toml vercel.json README.md .github/workflows/deploy-pages.yml 2>/dev/null || git add .
git diff --cached --quiet || git commit -m "feat: deploy interactive Diamond Sutra 32-chapter 192-sentence study site"

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  echo "检测到已登录 gh CLI，正在创建并推送公开仓库 ${GH_USER}/${REPO_NAME} ..."
  if ! gh repo view "${GH_USER}/${REPO_NAME}" >/dev/null 2>&1; then
    gh repo create "${GH_USER}/${REPO_NAME}" --public --source=. --remote=origin --push
  else
    git remote remove origin 2>/dev/null || true
    git remote add origin "https://github.com/${GH_USER}/${REPO_NAME}.git"
    git push -u origin main --force
  fi

  echo "正在自动开启 GitHub Pages (main 分支根目录) ..."
  gh api -X POST "repos/${GH_USER}/${REPO_NAME}/pages" \
    -f "source[branch]=main" -f "source[path]=/" 2>/dev/null || \
  gh api -X PUT "repos/${GH_USER}/${REPO_NAME}/pages" \
    -f "source[branch]=main" -f "source[path]=/" 2>/dev/null || true

  echo ""
  echo "✅ 发布成功！约 30-60 秒构建完成后，请访问你的永久公网地址："
  echo "👉 https://${GH_USER}.github.io/${REPO_NAME}/"
else
  echo "未检测到 gh CLI 登录，尝试通过本机 SSH 密钥推送至 git@github.com:${GH_USER}/${REPO_NAME}.git ..."
  echo "（请确保你已在 GitHub 网页新建名为 ${REPO_NAME} 的空公开仓库）"
  git remote remove origin 2>/dev/null || true
  git remote add origin "git@github.com:${GH_USER}/${REPO_NAME}.git"
  git push -u origin main --force
  echo "✅ 推送完成！请在 GitHub 仓库 Settings -> Pages 中选择 main 分支保存即可上线。"
fi
