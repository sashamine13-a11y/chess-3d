#!/usr/bin/env bash
# Публикация «Королевские шахматы 3D» на GitHub Pages одной командой.
#
# Использование:
#   GITHUB_TOKEN=ghp_ваш_токен ./publish.sh <username> [имя-репозитория]
#
# Токен: https://github.com/settings/tokens → "Generate new token (classic)"
# с областью (scope) `repo` — он нужен только на время запуска и нигде не сохраняется.
set -euo pipefail

TOKEN="${GITHUB_TOKEN:?Нужен GITHUB_TOKEN (personal access token со scope repo)}"
USER_NAME="${1:?Использование: GITHUB_TOKEN=... ./publish.sh <username> [repo]}"
REPO="${2:-chess-3d}"
API="https://api.github.com"
AUTH="Authorization: Bearer $TOKEN"

# 1. Создать репозиторий, если его нет
code=$(curl -s -o /dev/null -w "%{http_code}" -H "$AUTH" "$API/repos/$USER_NAME/$REPO")
if [ "$code" = "404" ]; then
  curl -s -H "$AUTH" "$API/user/repos" -d "{\"name\":\"$REPO\",\"description\":\"Королевские шахматы 3D\",\"private\":false}" >/dev/null
  echo "✓ Репозиторий $USER_NAME/$REPO создан"
else
  echo "• Репозиторий $USER_NAME/$REPO уже существует"
fi

# 2. Запушить игру (index.html в корне)
git init -q -b main 2>/dev/null || git init -q
git add -A
git -c user.name="publish" -c user.email="publish@local" commit -qm "Королевские шахматы 3D" || echo "• Коммит уже существует"
git branch -M main
git remote remove origin 2>/dev/null || true
git remote add origin "https://x-access-token:$TOKEN@github.com/$USER_NAME/$REPO.git"
git push -q -u origin main --force
git remote remove origin   # не оставлять токен в .git/config
echo "✓ Код запушен в main"

# 3. Включить GitHub Pages из ветки main (корень)
code=$(curl -s -o /dev/null -w "%{http_code}" -X POST -H "$AUTH" \
  -H "Accept: application/vnd.github+json" \
  "$API/repos/$USER_NAME/$REPO/pages" \
  -d '{"source":{"branch":"main","path":"/"}}')
case "$code" in
  201) echo "✓ GitHub Pages включён" ;;
  409) echo "• GitHub Pages уже был включён" ;;
  *)   echo "! GitHub Pages ответил $code — включите вручную: Settings → Pages → Branch: main" ;;
esac

echo
echo "Сайт будет доступен через ~1 минуту:"
echo "  https://$USER_NAME.github.io/$REPO/"
