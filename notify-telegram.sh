#!/bin/bash
# 그날 생성된 다이제스트 제목과 실패한 카테고리를 Telegram으로 보낸다.
# 사용법: bash notify-telegram.sh [DATE] [덧붙일 한 줄]
#
# 설정 (레포에는 아무 비밀값도 두지 않는다):
#   TELEGRAM_BOT_TOKEN  없으면 TELEGRAM_ENV_FILE(기본 ~/.claude/channels/telegram/.env)에서 읽음
#   TELEGRAM_CHAT_ID    없으면 TELEGRAM_ACCESS_FILE(기본 ~/.claude/channels/telegram/access.json)의 allowFrom 첫 번째 ID
#   TELEGRAM_NOTIFY=0   알림 끄기
#   DRY_RUN=1           보내지 않고 메시지만 출력
#   DIGEST_ALERT        메시지 맨 위에 강조해서 붙일 경고 (예: 로그인 만료)

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATE="${1:-$(date +%Y-%m-%d)}"
NOTE="${2:-}"
MONTH="${DATE:0:7}"
APP_URL="${DIGEST_APP_URL:-https://tychejin1218.github.io/daily-tech-digest/app/}"

[ "${TELEGRAM_NOTIFY:-1}" = "0" ] && exit 0

# 메시지 만들기
msg="📚 오늘의 다이제스트 ($DATE)"
[ -n "${DIGEST_ALERT:-}" ] && msg="$msg"$'\n\n'"$DIGEST_ALERT"
failed=""
while IFS='|' read -r dir label; do
  f="$BASE_DIR/$dir/$MONTH/${DATE}.md"
  # AWS는 AWS_FROM(기본 2026-12-28)부터 생성하므로 그 이전 날짜에는 실패로 표시하지 않는다
  [ "$dir" = "aws" ] && [[ "$DATE" < "${AWS_FROM:-2026-12-28}" ]] && continue
  # 일시 중지한 카테고리(paused-categories)는 실패로 표시하지 않는다
  grep -v '^[[:space:]]*#' "$BASE_DIR/paused-categories" 2>/dev/null | grep -qx "[[:space:]]*$dir[[:space:]]*" && continue
  if [ -s "$f" ]; then
    titles=$(grep '^### ' "$f" | sed 's/^### /• /')
    msg="$msg"$'\n\n'"$label"$'\n'"$titles"
  else
    failed="${failed:+$failed, }$label"
  fi
done <<'CATS'
java|Java
springboot|Spring Boot
database|Database
architecture|아키텍처
react|React
kotlin|Kotlin
aws|AWS
CATS

[ -n "$failed" ] && msg="$msg"$'\n\n'"⚠ 생성 실패: $failed"
# 오늘 AWS 누적 문제 세트가 만들어졌으면 알린다
if [ -s "$BASE_DIR/aws/practice/${DATE}.md" ]; then
  msg="$msg"$'\n\n'"📝 AWS 누적 문제 $(grep -c '^### ' "$BASE_DIR/aws/practice/${DATE}.md")개가 추가됐어요."
fi
[ -n "$NOTE" ] && msg="$msg"$'\n\n'"$NOTE"
msg="$msg"$'\n\n'"복습: $APP_URL"

if [ "${DRY_RUN:-0}" = "1" ]; then
  printf '%s\n' "$msg"
  exit 0
fi

# 설정 읽기
ENV_FILE="${TELEGRAM_ENV_FILE:-$HOME/.claude/channels/telegram/.env}"
ACCESS_FILE="${TELEGRAM_ACCESS_FILE:-$HOME/.claude/channels/telegram/access.json}"
if [ -z "${TELEGRAM_BOT_TOKEN:-}" ] && [ -f "$ENV_FILE" ]; then
  TELEGRAM_BOT_TOKEN=$(grep '^TELEGRAM_BOT_TOKEN=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d '"\r' | tr -d "'")
fi
if [ -z "${TELEGRAM_CHAT_ID:-}" ] && [ -f "$ACCESS_FILE" ]; then
  TELEGRAM_CHAT_ID=$(tr -d '\n ' < "$ACCESS_FILE" | grep -o '"allowFrom":\[[^]]*' | grep -o '[0-9]\{5,\}' | head -1)
fi
if [ -z "${TELEGRAM_BOT_TOKEN:-}" ] || [ -z "${TELEGRAM_CHAT_ID:-}" ]; then
  echo "[$DATE] ⚠ Telegram 알림 건너뜀 — 봇 토큰 또는 chat id를 찾지 못함"
  exit 0
fi

# 일시적인 네트워크 오류에 대비해 curl이 2번 더 시도한다
code=$(curl -sS -m 20 --retry 2 --retry-delay 3 --retry-all-errors -o /dev/null -w '%{http_code}' \
  "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
  --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
  --data-urlencode "text=${msg}" \
  --data-urlencode "disable_web_page_preview=true" 2>&1 | sed "s/${TELEGRAM_BOT_TOKEN}/<token>/g" | tail -1)

if [ "$code" = "200" ]; then
  echo "[$DATE] Telegram 알림 전송 완료"
else
  echo "[$DATE] ⚠ Telegram 알림 실패 (HTTP ${code:-응답 없음})"
fi
exit 0
