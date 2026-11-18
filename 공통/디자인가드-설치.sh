#!/bin/bash
# 「AI 티 나는 사이트 금지」 디자인 가드를 이 컴퓨터에 깐다 (2026-11-03 이부장. 11-18 사장님 지시로 맥미니 포함 모든 컴퓨터에 깐다).
#   bash ~/Desktop/obs/공통/디자인가드-설치.sh
# 깔리는 것: 스킬 플러그인 3개(taste-skill·ui-ux-pro-max·impeccable) + 디자인 규칙 문서 + 디자인 요청 자동 알림 훅.
# 다시 돌려도 안전하다.
set -u
command -v claude >/dev/null || { echo "❌ claude(Claude Code) 가 없다" >&2; exit 1; }
command -v python3 >/dev/null || { echo "❌ python3 가 없다" >&2; exit 1; }
SRC="$HOME/Desktop/obs/공통/디자인가드"; C="$HOME/.claude"
[ -f "$SRC/design-guard.sh" ] || { echo "❌ $SRC 가 없다 (git -C ~/Desktop/obs pull)" >&2; exit 1; }
mkdir -p "$C/docs" "$C/hooks"

# 1) 스킬 플러그인 (공식 저장소)
for m in Leonxlnx/taste-skill nextlevelbuilder/ui-ux-pro-max-skill pbakaus/impeccable; do
  claude plugin marketplace add "$m" >/dev/null 2>&1 || true
done
claude plugin install design-taste-frontend@taste-skill 2>/dev/null || claude plugin install taste-skill@taste-skill
claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill
claude plugin install impeccable@impeccable

# 2) 규칙 문서 + 훅
[ -f "$C/docs/design-principles.md" ] && cp "$C/docs/design-principles.md" "$C/docs/design-principles.md.bak-$(date +%m%d)"
cp "$SRC/design-principles.md" "$C/docs/design-principles.md"
cp "$SRC/design-guard.sh" "$C/hooks/design-guard.sh"; chmod +x "$C/hooks/design-guard.sh"

# 3) settings.json 에 UserPromptSubmit 훅 등록 (중복이면 건너뜀)
[ -f "$C/settings.json" ] || echo '{}' > "$C/settings.json"
cp "$C/settings.json" "$C/settings.json.bak-$(date +%m%d)"
python3 - "$C/settings.json" "$C/hooks/design-guard.sh" <<'PY'
import json,sys
p,cmd=sys.argv[1],sys.argv[2]
d=json.load(open(p))
ups=d.setdefault('hooks',{}).setdefault('UserPromptSubmit',[])
if not any(h.get('command')==cmd for e in ups for h in e.get('hooks',[])):
    ups.append({"matcher":"","hooks":[{"type":"command","command":cmd}]})
json.dump(d,open(p,'w'),indent=2,ensure_ascii=False)
PY

# 4) 전역 CLAUDE.md 에 한 줄 (한 번만)
touch "$C/CLAUDE.md"
grep -q "design-guard" "$C/CLAUDE.md" || printf '\n## 디자인 가드 (2026-11-03)\n- 사이트·화면 디자인(11/18): 스킬 3단계 `/ui-ux-pro-max` → `/design-taste-frontend` → `/impeccable critique·audit·polish`, 그다음 1440·390 스크린샷 직접 확인. 시키는 법 `obs/공통/디자인-시키는-법.md`. 금지 체크리스트는 `~/.claude/docs/design-principles.md` 맨 위, 훅 `hooks/design-guard.sh` 가 디자인 요청마다 알림.\n' >> "$C/CLAUDE.md"

echo '{"prompt":"랜딩 페이지 만들어줘"}' | "$C/hooks/design-guard.sh" | grep -q "디자인 가드" && echo "✅ 훅 동작 확인"
claude plugin list 2>/dev/null | grep -iE "taste|ui-ux|impeccable"
echo "✅ 끝. 새 Claude Code 세션부터 적용."
