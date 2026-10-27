# unniclass (언니클래스) — 개발

**먼저 읽을 것**: `공통/필수-규칙.md`

## 무엇인가

언니클래스. **미국·대만 등 해외 고객 대상 K-뷰티 강의 판매 플랫폼.** 현재 한국 메이크업 아티스트 1인의 강의를 판매하며, 랜딩에서 무료 가이드 신청 이메일을 수집하고 오퍼에서 수강 플랜을 안내한다. (2026-09-17 사용자 확인)
강의 판매 → 결제 → 수강 → 진도 → **수료증 발급**까지 처리하고, **제휴(affiliate)** 로
판매를 확장한다.

> 폴더명은 2026-07-22에 `unni` → `unniclass` 로 바뀌었다. **구 `unni/` 경로를 참조하지 않는다.**

## 두 개의 앱, 하나의 Supabase

| 앱 | 경로 | 포트 |
|---|---|---|
| client | `unniclass/client` | 5001 |
| admin | `unniclass/admin` | 5002 |

```bash
cd unniclass/client && npm run dev   # 5001
cd unniclass/admin  && npm run dev   # 5002
```

## 스택 — titan과 다른 점이 중요하다

| | unniclass | titan |
|---|---|---|
| DB 접근 | **Supabase 클라이언트 (`@supabase/ssr`)** | Prisma |
| 스키마 관리 | **`supabase/migrations/*.sql`** (정식 마이그레이션) | 직접 SQL + `prisma generate` |
| 인증 | NextAuth + Google + 자체 비밀번호 | NextAuth + Google |
| 결제 | PayPal | PayPal + Paddle |

- Next.js App Router + TypeScript
- Supabase (Postgres + Storage `unni-course-files`)
- PayPal, Klaviyo
- 리전 `us-east-1`, 프로젝트 ref `iquctxdujhgehncodpsi` (기존 unniclass 프로젝트와 분리된 신규)

**RLS(Row Level Security)를 쓴다.** 마이그레이션에 `deny by default` 정책이 있고,
공개 읽기가 필요한 것만 policy로 열어준다 (예: `Public can read offers`).
서버 전용 작업은 `SUPABASE_SERVICE_ROLE_KEY`를 쓴다 — **이 키는 절대 클라이언트로 나가면
안 된다.**

## 코드 지도

```
client/app/
  landing/          리드 수집 랜딩 (하드코딩 템플릿 + DB config)
  offer/[id]/       오퍼(결제 유도) 페이지
  checkout/         결제
  course/           강의 상세·수강
  mypage/           내 강의·주문
  cert/             수료증 조회·다운로드
  affiliate/[id]    제휴 파트너 개별 페이지
  affiliates/       제휴 목록·안내
  account/ login/   계정
  api/
    orders/         주문 생성 (회원 · guest)
    checkout-events/ 결제 퍼널 이벤트 적재
client/lib/
  paypal.ts pricing.ts

admin/app/
  dashboard/ courses/ offers/ landings/ leads/
  orders/ enrollments/ users/
  affiliates/{new,bulk,badges,[id]}
  checkout-funnel/   퍼널 이탈 분석
  errors/            에러 로그
  admins/ login/
admin/db/migrations/  (일부 마이그레이션이 여기 따로 있다)
```

## 마이그레이션이 두 곳에 있다 ⚠️

- `supabase/migrations/` — 주 경로 (20개)
- `admin/db/migrations/` — 일부 (`2026-07-22_course_curriculum.sql`)

**새 마이그레이션은 `supabase/migrations/`에 만든다.** 그리고 **실제 DB에는 마이그레이션
파일에 없는 테이블도 있다** (`courses`, `orders`, `users`, `offers`, `affiliate_*` 등은
Supabase 콘솔에서 직접 만들어진 것으로 보인다).

**스키마를 확인할 때는 마이그레이션 파일이 아니라 실제 DB를 봐야 한다:**
```bash
cd unniclass/client
node --env-file=.env -e "const {Client}=require('pg');const c=new Client({connectionString:process.env.DIRECT_URL,ssl:{rejectUnauthorized:false}});c.connect().then(()=>c.query(\"select column_name,data_type from information_schema.columns where table_name='offers' order by ordinal_position\")).then(r=>{console.table(r.rows);process.exit(0)})"
```

## 더 볼 문서

- `데이터모델.md` — 25개 테이블과 역할
- `작업이력.md` — 최근 작업과 미해결
