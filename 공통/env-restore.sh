#!/bin/bash
# 다른 컴퓨터에서 .env 파일을 제자리에 넣는다. 값은 이 스크립트에 없다 — 사장님이 가져온 폴더에서 복사만 한다.
#
#   bash env-restore.sh <가져온-env-폴더> <워크스페이스-폴더>
#   예) bash ~/Desktop/obs/공통/env-restore.sh ~/Desktop/env-transfer-1027 ~/Desktop/my-workspace
#
# 하는 일 (파일마다):
#   1. 대상 저장소 폴더가 있는지 (없으면 건너뜀 — 먼저 git clone)
#   2. 이미 같은 파일이 있으면 내용이 다를 때만 <파일>.bak-<시각> 으로 백업 후 덮어씀
#   3. 권한 600
#   4. git 이 그 파일을 무시하는지 확인 (추적되면 경고 — 비밀값이 커밋될 수 있다)
#   5. env-목록.txt 의 키 이름과 비교 (빠진 키 경고)
set -u
SRC="${1:?가져온 env 폴더 경로를 주세요}"; WS="${2:?워크스페이스 폴더 경로를 주세요}"
LIST="$(cd "$(dirname "$0")" && pwd)/env-목록.txt"
[ -f "$LIST" ] || { echo "env-목록.txt 가 없다: $LIST" >&2; exit 1; }
ok=0; warn=0; skip=0
while IFS= read -r line; do
  [[ "$line" =~ ^\[([^]]+)\]\ (.*)$ ]] || continue
  rel="${BASH_REMATCH[1]}"; keys="${BASH_REMATCH[2]}"
  repo="${rel%%/*}"; from="$SRC/$rel"; to="$WS/$rel"
  if [ ! -d "$WS/$repo/.git" ]; then echo "⏭  $rel — $WS/$repo 가 아직 없음(git clone 먼저)"; skip=$((skip+1)); continue; fi
  if [ ! -f "$from" ]; then echo "⚠️  $rel — 가져온 폴더에 파일이 없음"; warn=$((warn+1)); continue; fi
  mkdir -p "$(dirname "$to")"
  if [ -f "$to" ] && ! cmp -s "$from" "$to"; then cp -p "$to" "$to.bak-$(date +%Y%m%d%H%M%S)"; echo "   (기존 $rel 백업함)"; fi
  cp "$from" "$to"; chmod 600 "$to"
  sub="${rel#*/}"
  if ! git -C "$WS/$repo" check-ignore -q "$sub"; then echo "🔴 $rel — git 이 이 파일을 무시하지 않는다! 커밋하지 말 것"; warn=$((warn+1)); fi
  missing=""; for k in $keys; do grep -qE "^$k=" "$to" || missing="$missing $k"; done
  if [ -n "$missing" ]; then echo "⚠️  $rel — 빠진 키:$missing"; warn=$((warn+1)); else echo "✅ $rel ($(echo $keys | wc -w | tr -d ' ')개 키)"; ok=$((ok+1)); fi
done < "$LIST"
echo "---"; echo "완료 $ok · 경고 $warn · 건너뜀 $skip"
[ $warn -eq 0 ] && echo "다음: 공통/새-컴퓨터-세팅.md 의 「설치·실행」 단계를 진행"
