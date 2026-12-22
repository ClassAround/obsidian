#!/bin/bash
# 다른 컴퓨터에 「역할 명령 + 일지」 체제를 깐다 (회사 맥미니와 같은 방식, 2026-10-27 이부장).
#   bash ~/Desktop/obs/공통/역할명령-설치.sh [워크스페이스 경로]      (기본 ~/Desktop/workspace)
# 설치 후: 새 대화 첫마디로 /이부장 /언니 /타이탄 /타이완 → 이름 붙이기 + 지난 일지 + 현황판(obs/<p>/지금.md)으로 시작.
# 다시 돌려도 안전하다(명령·스크립트는 덮어쓰고, CLAUDE.md 는 한 번만 덧붙인다).
set -u
WS="${1:-$HOME/Desktop/workspace}"; OBS="$HOME/Desktop/obs"
NODE="$(command -v node || true)"
[ -n "$NODE" ] || { echo "❌ node 가 없다. Node 22 를 먼저 설치" >&2; exit 1; }
command -v claude >/dev/null || { echo "❌ claude(Claude Code) 가 없다" >&2; exit 1; }
[ -d "$OBS/.git" ] || { echo "❌ $OBS 가 없다 (obs 를 ~/Desktop/obs 로 clone)" >&2; exit 1; }
for p in titan unniclass titan-taiwan; do [ -d "$WS/$p" ] || echo "⚠️  $WS/$p 가 없다 — 경로 확인 (계속 진행)"; done
C="$HOME/.claude"; mkdir -p "$C/roles" "$C/bin" "$C/commands" "$OBS/DAILY"
# 브라우저 = 에고라이트(ego lite) — 사장님 지시 2026-12-22. 설치 안 된 컴퓨터면 옛 방식(Chrome 확장) + 설치 안내.
if [ -d "/Applications/ego lite.app" ]; then
  BROWSER="모든 브라우저 작업은 에고라이트(ego lite) — 2026-12-22 사장님 지시. 시작 전에 \`ego-browser skill\` 을 실행해 안내대로(요약 뒤에도 다시). 로그인 서비스, 조작, 스크린샷, 검증 전부. 열어서 보여주기: \`open -a \"ego lite\" \"<url>\"\`. 사장님 탭 (user) 닫지 않기, 끝나면 task.finish. 비밀번호, 카드, 인증코드 입력 금지. claude-in-chrome, gstack, 숨은 Chrome 은 쓰지 않는다(예외: 준팍 앱과 June 봇의 Chrome for Testing). 에고라이트가 안 되면 멈추고 사장님께 말한다"
else
  echo "⚠️  에고라이트(ego lite)가 없다. 설치하고 다시 돌리면 브라우저 규칙이 에고라이트로 바뀐다"
  BROWSER="에고라이트가 이 컴퓨터에 없다(사장님께 설치 요청). 그동안은 사장님 Chrome 프로필에서 \`mcp__claude-in-chrome__*\` (새 탭, 사장님 탭 그대로). 열어서 보여주기: \`open \"<url>\"\`"
fi

printf '이부장\n타이탄\n언니\n타이완\n' > "$C/roles/ROLES.txt"

# ── daily-log
cat > "$C/bin/daily-log" <<'EOF'
#!/bin/bash
# 일지 한 줄 덧붙이기 — daily-log <역할> <내용…>. 「다음: …」=이어서 할 일 · 「대기: …」=사장 결정 대기. 덧붙이기(>>)만.
DIR="$HOME/Desktop/obs/DAILY"; ROLES="$HOME/.claude/roles/ROLES.txt"
role="$1"; shift
grep -qxF -- "$role" "$ROLES" 2>/dev/null || { echo "쓰는 법: daily-log <$(paste -sd'|' "$ROLES" 2>/dev/null)> <내용>" >&2; exit 2; }
[ -n "$*" ] || { echo "내용이 비었다" >&2; exit 2; }
mkdir -p "$DIR"; f="$DIR/$(date +%F).md"
[ -f "$f" ] || printf '# %s 일지\n\n> `- 시각 [역할] 내용` · 「다음:」=이어서 할 일 · 「대기:」=사장 결정 대기 · 7일 뒤 자동 삭제\n\n' "$(date +%F)" >> "$f"
printf -- '- %s [%s] %s\n' "$(date +%H:%M)" "$role" "$*" >> "$f"
echo "적음 → $f"
EOF

# ── role-start (JSON 은 node 로 — jq 가 없는 컴퓨터도 있다)
cat > "$C/bin/role-start" <<'EOF'
#!/bin/bash
# 역할 세션 시작 — 이름 붙이기 + 지난 일지. role-start <역할>
DIR="$HOME/Desktop/obs/DAILY"; ROLES="$HOME/.claude/roles/ROLES.txt"
role="$1"
grep -qxF -- "$role" "$ROLES" 2>/dev/null || { echo "쓰는 법: role-start <$(paste -sd'|' "$ROLES" 2>/dev/null)>" >&2; exit 2; }
boss=$(head -1 "$ROLES")
jget() { node -e 'try{const v=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))[process.argv[2]];if(v!=null)console.log(v)}catch{}' "$1" "$2"; }
p=$$; sid=""
for i in 1 2 3 4 5 6 7 8 9 10; do
  if [ -f "$HOME/.claude/sessions/$p.json" ]; then sid=$(jget "$HOME/.claude/sessions/$p.json" sessionId); break; fi
  p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' '); if [ -z "$p" ] || [ "$p" = 1 ]; then break; fi
done
if [ -n "$sid" ]; then
  t=$(ls "$HOME"/.claude/projects/*/"$sid".jsonl 2>/dev/null | head -1)
  if [ -n "$t" ]; then
    grep -q "\"customTitle\":\"$role\"" "$t" || printf '{"type":"custom-title","customTitle":"%s","sessionId":"%s"}\n' "$role" "$sid" >> "$t"
    echo "이름: $role (세션 ${sid:0:8})"
  else echo "⚠️ 대화 기록 파일을 못 찾음 — 이름은 /rename $role 로"; fi
  printf '{"role":"%s","sessionId":"%s","pid":%s,"startedAt":"%s"}\n' "$role" "$sid" "$p" "$(date '+%F %T')" > "$HOME/.claude/roles/$role.json"
else echo "⚠️ 이 세션을 못 찾음 — 이름은 /rename $role 로"; fi
today=$(date +%F)
prev=$(ls "$DIR"/20??-??-??.md 2>/dev/null | grep -v "/$today.md" | sort | tail -1)
show() { if [ "$role" = "$boss" ]; then grep '^- ' "$1"; else grep -F "[$role]" "$1"; fi; }
if [ -n "$prev" ]; then echo "=== 지난 일지 $(basename "$prev" .md)"; show "$prev" || echo "(내 줄 없음)"; else echo "=== 지난 일지 없음"; fi
[ -f "$DIR/$today.md" ] && { echo "=== 오늘 $today"; show "$DIR/$today.md" || echo "(아직 없음)"; }
exit 0
EOF

# ── daily-prune (launchd 의 bash 는 TCC 로 Desktop 을 못 본다 → node)
cat > "$C/bin/daily-prune.mjs" <<'EOF'
import { readdirSync, rmSync } from 'node:fs'; import { join } from 'node:path'; import { homedir } from 'node:os';
const dir = join(homedir(), 'Desktop/obs/DAILY');
const ymd = (d) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const cut = new Date(); cut.setDate(cut.getDate() - 7); const cutoff = ymd(cut);
let names; try { names = readdirSync(dir); } catch (e) { console.error(`❌ 폴더를 못 읽음 ${dir}: ${e.message}`); process.exit(1); }
const old = names.filter((n) => /^\d{4}-\d{2}-\d{2}\.md$/.test(n) && n.slice(0, 10) < cutoff);
for (const n of old) rmSync(join(dir, n));
console.log(`${ymd(new Date())} ${old.length}개 지움(${cutoff} 전) ${old.join(' ')}`);
EOF
chmod +x "$C/bin/daily-log" "$C/bin/role-start"

# ── 역할 명령
mk() { # mk 역할 설명 맡는일 금지
cat > "$C/commands/$1.md" <<EOF
---
description: $1 창으로 시작 — $2
---
이 세션은 **$1** 담당이다. 공통 규칙은 전역 CLAUDE.md 「역할 명령 체제」.

## 지금 바로
1. \`~/.claude/bin/role-start $1\` 실행 (이름 붙이기 · 지난 일지)
2. 아래 「맡는 일」의 **현황판만** 읽는다. 규칙 문서는 코드·DB·배포를 만질 때 해당 절만
3. 사장께 세 줄 이하로: 어디까지 했나 · 이어서 할 일 · 사장 결정 대기
4. 「추가 지시」가 있으면 그것을 한다. 없으면 기다린다. 캐시 절약: 큰 파일 통째 읽기·긴 출력 금지, 대화가 길어지면 현황판·일지에 남기고 새 대화로

## 맡는 일
$3

## 🔴 금지
$4

## 일이 끝날 때
- \`~/.claude/bin/daily-log $1 "<한 줄>"\` — 끝낼 때 「다음: …」·「대기: …」
- 현황판을 덮어써서 최신으로, "왜"는 작업이력에 덧붙이고 obs 를 커밋·push (다른 컴퓨터와 기록을 맞추는 유일한 길)

## 브라우저
- 사장께 보여줄 때 $BROWSER

## 추가 지시
\$ARGUMENTS
EOF
}
RULES="규칙: \`~/Desktop/obs/공통/메모리-이관-규칙.md\`(목차), \`~/Desktop/obs/공통/필수-규칙.md\`(해당 절만)"
mk 이부장 "총괄 · 사장 결정 대기 모으기" "- 여러 프로젝트에 걸친 일, 어느 역할에도 안 맞는 일
- 현황판 전부: obs/titan/지금.md · obs/unniclass/지금.md · obs/taiwan/지금.md
- 프로젝트 일은 해당 역할(/타이탄 등)로 새 창을 열라고 안내하거나, 직접 맡으면 서브에이전트에 넘기고 결과를 검증
- $RULES" "- 결제·법률문서·권한·DB 스키마·시크릿·외부 발송/배포는 사장 확인 후
- 커밋·푸시는 사장 요청 시에만 (obs 기록 커밋은 예외)"
mk 타이탄 "titanclass (titan admin 4001 · client 4000)" "- $WS/titan — 현황판: ~/Desktop/obs/titan/지금.md · 기록: ~/Desktop/obs/titan/개발/작업이력.md
- $RULES" "- main 브랜치만, **push = 운영 배포**. 브랜치 만들지 않기
- superadmin 비밀번호 임의 변경·seed-superadmin.mjs 재실행 금지
- 스키마는 admin·client 둘 다, 새 테이블 RLS on(정책 0, FORCE 금지) · 로컬도 운영 DB"
mk 언니 "언니클래스 (unniclass client 5001 · admin 5002)" "- $WS/unniclass — 현황판: ~/Desktop/obs/unniclass/지금.md · 기록: ~/Desktop/obs/unniclass/개발/작업이력.md
- $RULES" "- 로컬도 운영 DB — 테스트 데이터 만들면 반드시 지우기
- 광고 집행 중인 /landing 과 / 리다이렉트는 지시 없이 건드리지 않기 · 포트 5001 고정(AUTH_URL)
- 스토리지 원본 직링크·<video src=스토리지> 금지 · 커밋은 요청 시"
mk 타이완 "대만 (titan-taiwan client 6001 · admin 6002)" "- $WS/titan-taiwan (pnpm) — 현황판: ~/Desktop/obs/taiwan/지금.md · 기록: ~/Desktop/obs/taiwan/개발/작업이력.md
- $RULES" "- titan 과 별개 코드베이스, 섞지 않기
- 적용된 마이그레이션 수정 금지 · shadow DB 에 실제 DB 금지 · 커밋은 요청 시"

# ── 전역 CLAUDE.md 에 한 번만 덧붙이기 (백업 후)
G="$C/CLAUDE.md"; touch "$G"
if ! grep -q '역할 명령 체제' "$G"; then
  cp -p "$G" "$G.bak-$(date +%Y%m%d%H%M%S)"
  { cat <<EOF
# 🔴 역할 명령 체제 (2026-10-27, 회사 맥미니와 같은 방식)

새 대화 첫마디로 \`/이부장\` \`/타이탄\` \`/언니\` \`/타이완\` 중 하나를 친다. 명령이 이름 붙이기·지난 일지·현황판 읽기까지 한다.
- 워크스페이스: \`$WS\` · 기록: \`~/Desktop/obs\` (현황판 \`<프로젝트>/지금.md\`, 작업이력, \`공통/메모리-이관-규칙.md\`)
- **세션은 일회용.** 기억은 일지(\`~/Desktop/obs/DAILY\`, 이 컴퓨터 전용·7일)와 현황판. 일 하나 끝나면 \`~/.claude/bin/daily-log <역할> "<한 줄>"\`
- 현황판·작업이력을 고쳤으면 obs 를 커밋·push 한다. 회사 맥미니와 기록을 맞추는 유일한 길이다. 시작할 때는 \`git -C ~/Desktop/obs pull\` 먼저
- 캐시 절약: 큰 파일 통째 읽기·긴 출력 금지, 작업이력은 grep 만, 대화가 길어지면 새 대화로

---

EOF
  cat "$G"; } > "$G.new" && mv "$G.new" "$G"
  echo "✅ 전역 CLAUDE.md 맨 위에 덧붙임 (백업: $G.bak-*)"
else echo "ℹ️  전역 CLAUDE.md 에 이미 있음"; fi

# ── launchd: 매일 05:00 일지 정리 (시험용: ROLE_SETUP_NO_LAUNCHD=1 이면 건너뜀)
if [ -z "${ROLE_SETUP_NO_LAUNCHD:-}" ]; then
L="com.$(whoami).daily-prune"; P="$HOME/Library/LaunchAgents/$L.plist"; mkdir -p "$HOME/Library/LaunchAgents"
cat > "$P" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$L</string>
  <key>ProgramArguments</key><array><string>$NODE</string><string>$HOME/.claude/bin/daily-prune.mjs</string></array>
  <key>StartCalendarInterval</key><dict><key>Hour</key><integer>5</integer><key>Minute</key><integer>0</integer></dict>
  <key>StandardOutPath</key><string>$HOME/.claude/roles/daily-prune.log</string>
  <key>StandardErrorPath</key><string>$HOME/.claude/roles/daily-prune.log</string>
</dict></plist>
EOF
launchctl bootout "gui/$(id -u)/$L" 2>/dev/null; launchctl bootstrap "gui/$(id -u)" "$P" 2>/dev/null
fi

# ── 확인
echo "=== 확인"
"$C/bin/daily-log" 이부장 "역할 명령 체제 설치 ($WS)" >/dev/null && grep -q '\[이부장\] 역할 명령 체제 설치' "$OBS/DAILY/$(date +%F).md" && echo "✅ 일지 쓰기"
if [ -z "${ROLE_SETUP_NO_LAUNCHD:-}" ]; then echo "미끼" > "$OBS/DAILY/2000-01-01.md"; launchctl kickstart "gui/$(id -u)/$L" 2>/dev/null; sleep 4
[ ! -f "$OBS/DAILY/2000-01-01.md" ] && echo "✅ 자동 정리(launchd)" || { echo "❌ 자동 정리 실패 — $HOME/.claude/roles/daily-prune.log 확인"; rm -f "$OBS/DAILY/2000-01-01.md"; }; else echo "⏭  launchd 시험 건너뜀"; fi
ls "$HOME/.claude/sessions" >/dev/null 2>&1 && echo "✅ 세션 폴더 있음(이름 자동 붙이기 가능)" || echo "⚠️ ~/.claude/sessions 없음 — Claude Code 를 최신으로. 그 전까지는 /rename 으로"
echo "✅ 명령: $(ls "$C/commands" | grep -E '^(이부장|타이탄|언니|타이완)\.md$' | tr '\n' ' ')"
echo "다음: 새 대화를 열고 /이부장 을 쳐 본다"
