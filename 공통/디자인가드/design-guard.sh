#!/bin/bash
# UserPromptSubmit: 디자인·사이트 작업 요청이면 AI 티 금지 규칙을 컨텍스트에 붙인다 (2026-11-03)
input=$(cat)
if printf '%s' "$input" | grep -qiE '디자인|사이트|홈페이지|랜딩|웹페이지|페이지 만들|화면 만들|UI|UX|레이아웃|히어로|landing|website|redesign|프론트'; then
  echo "[디자인 가드] 사이트·화면 작업이면 ~/.claude/docs/design-principles.md 의 금지 체크리스트와 순서 절을 먼저 읽는다. 새 화면은 스킬 3단계: /ui-ux-pro-max(방향) → /design-taste-frontend(만들기) → /impeccable critique·audit·polish(점검), 그다음 데스크톱 1440 + 모바일 390 스크린샷을 직접 보고 고친다. 작은 글자 수정은 3단계 생략. 보라 그라데이션·가운데 큰 제목+버튼 두 개·똑같은 카드 세 장·카드 안 카드·Inter·장식 아이콘·가짜 숫자 띠가 보이면 완료 아님."
fi
exit 0
