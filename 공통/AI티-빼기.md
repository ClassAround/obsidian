# AI 티 빼기 — 도구와 규칙 (2026-10-29 이부장, 집 맥)

밖에 나가는 글·화면은 AI 가 쓴/만든 티가 나지 않게 한다. 규칙 원문은 각 컴퓨터의 전역 설정에 있다.

## 규칙 (전역 `~/.claude/CLAUDE.md` · `~/.codex/AGENTS.md` 「AI 티 빼기」)
- 영문 글(랜딩·이메일·광고·상품 설명): 다 쓴 뒤 `humanizer` 로 다듬는다
- 한글 글: `humanize-korean` (진단만은 `humanize-scan`)
- 사이트·화면 디자인: 만들기 전 `design-taste-frontend`(taste-skill) 를 따르고, 끝나면 gstack `design-review`
- 숫자·고유명사·인용·뜻은 바꾸지 않는다. 코드·커밋 메시지·내부 메모에는 안 쓴다

## 설치 (Claude Code, user 범위 — 모든 프로젝트)
```
claude plugin marketplace add blader/humanizer      && claude plugin install humanizer@humanizer           # 영문 3.1.0
claude plugin marketplace add epoko77-ai/im-not-ai  && claude plugin install humanize-korean@im-not-ai     # 한글 2.3.2
claude plugin marketplace add Leonxlnx/taste-skill  && claude plugin install taste-skill@taste-skill       # 디자인 2.1.5
```
- Codex: 위 플러그인 캐시에서 `~/.codex/skills/` 로 **복사**(humanizer · humanize-korean 은 플러그인의 `codex/skills/` 판 · design-taste-frontend). 플러그인이 업데이트돼도 Codex 쪽은 그대로
- ~~Impeccable 설치 안 함~~ 2026-11-18 사장님 지시로 바뀜: impeccable·ui-ux-pro-max 도 설치(맥미니 Claude 플러그인 + `~/.codex/skills`). Emil Kowalski 는 여전히 안 함

## 산출물 주의
- taste-skill 은 프로젝트 안에 `.taste-skill/`(방향 JSON·검사 스크린샷)을 만든다 → **커밋하지 않는다**. 두 맥 모두 전역 git 제외(`core.excludesFile`)에 넣음 (2026-10-30). 새 컴퓨터도 같이

## 남은 것
- ✅ 회사 맥미니(titan-royal-mac-mini, strategy_titan)에도 설치 완료 2026-10-30 — 플러그인 3개 · `~/.codex/skills` 3개 · 전역 CLAUDE.md·AGENTS.md 규칙(백업 `*.bak-ai-20261030`)
- 매일 09시 자동 원고(writer.py)에 윤문 붙이기 — 원고당 claude 2~3회 추가, 사장 결정 대기

## 그 밖에 이 맥에 깐 것
- AI Token Monitor 0.24.6 (`/Applications`, 메뉴바 앱, Apple 공증 확인) — Claude Code·Codex 로그로 토큰·비용·한도 표시. 리더보드·웹훅·번역키·Claude 로그인 연동은 켜지 않음. 로그인 시 자동 실행 꺼둠
