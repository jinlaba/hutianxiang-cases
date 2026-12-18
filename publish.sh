#!/usr/bin/env bash
# 一键创建仓库并发布《胡天祥 · 财务管理与业财融合精选案例合集（脱敏版）》至 GitHub Pages
# token 仅在本次命令内使用，不写入磁盘、不进 .git/config
#
# 用法（二选一）：
#   GH_TOKEN=ghp_xxxxxxxx bash publish.sh
#   printf '%s' 'ghp_xxxxxxxx' > ~/.gh-token && chmod 600 ~/.gh-token && bash publish.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OWNER="jinlaba"
REPO_NAME="hutianxiang-cases"
HOME_DIR="${HOME:-/home/hu}"

if [ -z "${GH_TOKEN:-}" ] && [ -f "$HOME_DIR/.gh-token" ]; then
  GH_TOKEN="$(tr -d ' \t\r\n' < "$HOME_DIR/.gh-token")"
fi
if [ -z "${GH_TOKEN:-}" ]; then
  echo "[x] 缺少 GitHub PAT token。请执行："
  echo "    GH_TOKEN=ghp_xxxxxxxx bash publish.sh"
  echo "    或先保存 token：printf '%s' 'ghp_xxxxxxxx' > ~/.gh-token && chmod 600 ~/.gh-token"
  exit 1
fi

CURL_PROXY=()
GIT_PROXY=()
if timeout 1 bash -c "echo > /dev/tcp/127.0.0.1/7897" 2>/dev/null; then
  CURL_PROXY=(-x http://127.0.0.1:7897)
  GIT_PROXY=(-c http.proxy=http://127.0.0.1:7897 -c https.proxy=http://127.0.0.1:7897)
  echo "[i] 代理：http://127.0.0.1:7897"
else
  echo "[i] 代理：未探测到 7897，使用直连"
fi

cd "$REPO_DIR"

echo "[1/4] 检查/创建 GitHub 仓库 ${OWNER}/${REPO_NAME}"
HTTP_CODE="$(env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
  curl -sS -o /dev/null -w "%{http_code}" "${CURL_PROXY[@]}" \
  -H "Authorization: token ${GH_TOKEN}" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/${OWNER}/${REPO_NAME}")"

if [ "$HTTP_CODE" = "404" ]; then
  echo "      仓库不存在，正在创建..."
  CREATE_CODE="$(env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
    curl -sS -o /tmp/gh_create_resp.json -w "%{http_code}" "${CURL_PROXY[@]}" \
    -X POST \
    -H "Authorization: token ${GH_TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    "https://api.github.com/user/repos" \
    -d "{\"name\":\"${REPO_NAME}\",\"description\":\"胡天祥 · 财务管理与业财融合精选案例合集（脱敏版）\",\"private\":false,\"auto_init\":false}")"
  if [ "$CREATE_CODE" != "201" ]; then
    echo "[x] 创建仓库失败（HTTP ${CREATE_CODE}）："
    cat /tmp/gh_create_resp.json
    rm -f /tmp/gh_create_resp.json
    exit 1
  fi
  rm -f /tmp/gh_create_resp.json
  echo "      仓库创建成功。"
elif [ "$HTTP_CODE" != "200" ]; then
  echo "[x] GitHub API 鉴权失败（HTTP ${HTTP_CODE}），请确认 GH_TOKEN 有效且具备 repo 权限。"
  exit 1
else
  echo "      仓库已存在。"
fi

echo "[2/4] 提交最新改动"
git add index.html README.md publish.sh .gitignore
if git diff --cached --quiet; then
  echo "      (工作区无新改动，跳过 commit)"
else
  git -c user.name="jinlaba" -c user.email="894102027@qq.com" \
      commit -m "update cases portfolio: 脱敏精选案例合集（4大主案例+集团合并补证）"
fi

echo "[3/4] 推送到 GitHub main 分支"
PUSH_URL="https://x-access-token:${GH_TOKEN}@github.com/${OWNER}/${REPO_NAME}.git"
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
  git -c credential.helper= -c http.extraheader= "${GIT_PROXY[@]}" \
  push -u "$PUSH_URL" main

echo "[4/4] 开启 GitHub Pages (main / root)"
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
  curl -sS -o /dev/null "${CURL_PROXY[@]}" \
  -X POST \
  -H "Authorization: token ${GH_TOKEN}" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/${OWNER}/${REPO_NAME}/pages" \
  -d '{"source":{"branch":"main","path":"/"}}' || true

echo ""
echo "[✓] 发布完成！"
echo "    仓库地址：https://github.com/${OWNER}/${REPO_NAME}"
echo "    在线页面：https://${OWNER}.github.io/${REPO_NAME}/  （约 1 分钟后生效）"
