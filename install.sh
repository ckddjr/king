#!/usr/bin/env bash
# 네이버 블로그 자동화 키트 설치 (Mac/Linux)
# 사용법: bash install.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"

command -v node >/dev/null || { echo "Node.js가 필요합니다: https://nodejs.org 에서 LTS 버전을 설치하세요."; exit 1; }

echo "1) Playwright CLI 설치"
npm install -g @playwright/cli@latest

echo "2) 스킬을 ~/.claude/skills 에 복사 (다른 폴더에서도 쓰기 위함)"
mkdir -p "$HOME/.claude/skills"
for s in "$HERE"/.claude/skills/*/; do
  name="$(basename "$s")"
  rm -rf "$HOME/.claude/skills/$name"
  cp -R "$s" "$HOME/.claude/skills/$name"
  echo "   - $name"
done

mkdir -p "$HOME/.claude/naver-blog/drafts" "$HOME/.claude/naver-blog/samples"
echo
echo "완료! Claude를 다시 시작한 뒤 '네이버 블로그 글 써줘'라고 해보세요."
echo "처음 쓸 때 가게 정보를 물어보고, 브라우저 창이 뜨면 네이버에 한 번만 직접 로그인하면 됩니다."
