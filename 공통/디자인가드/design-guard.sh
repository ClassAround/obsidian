#!/bin/bash
# UserPromptSubmit: 디자인·사이트 작업 요청이면 AI 티 금지 규칙을 컨텍스트에 붙인다 (2026-11-03)
input=$(cat)
if printf '%s' "$input" | grep -qiE '디자인|사이트|홈페이지|랜딩|웹페이지|페이지 만들|화면 만들|UI|UX|레이아웃|히어로|landing|website|redesign|프론트'; then
  echo "[디자인 가드] 사이트·화면 작업이면 먼저 ~/.claude/docs/design-principles.md 의 '🔴 AI 티 나는 사이트 금지 체크리스트' 절을 읽고 따른다: 만들기 전 design-taste-frontend, 끝나면 /design-review + 모바일 390px 확인. 보라 그라데이션·네온 다크·Inter 헤드라인·카드 안 카드·가짜 숫자 띠(10K+/99.9%)·어색한 여백이 보이면 완료 아님."
fi
exit 0
