# taiwan (타이완 / 대만) — 개발

> **기준일: 2026-08-13** · 원본 레포 `system-nova/gig-school` 의 `main` (커밋 `03f8c64`) 을 근거로 작성.
> 이 프로젝트는 아직 **우리 손으로 고친 것이 없다.** 아래는 전부 "물려받은 코드가 이렇게 생겼다" 는 기록이다.

## 한 줄

**타이완(대만) 진출용 플랫폼.** 기존 titan(TitanClass)과 별개 코드베이스이며,
국내 서비스인 **긱스쿨(gig-school)** 코드를 통째로 본떠 출발했다.

## 호칭

사용자는 이 프로젝트를 **"타이완"** 또는 **"대만"** 이라고 부른다.
둘 다 이 프로젝트를 가리킨다. 영문 슬러그는 `taiwan`, 레포·폴더명은 `titan-taiwan`.

**titan 과 혼동하지 않는다.** 이름에 titan 이 들어가지만 다음이 전부 다르다.

| | titan (TitanClass) | taiwan (타이완) |
|---|---|---|
| 대상 | 해외(영어권) | 대만 |
| 앱 구성 | `admin` / `client` **두 개의 Next 앱** | 동일하게 **두 개** (pnpm workspace: `client` 6001 / `admin` 6002) |
| 결제 | PayPal | **Stripe** (2026-09 전환 완료, 장바구니는 임베디드 결제창) |
| 인증 | 자체 | **Better Auth** |
| API | 라우트 핸들러 | **tRPC** |
| 스키마 변경 | `db push` 금지, 수동 SQL | **prisma/migrations 정식 마이그레이션** |

## 출처와 리모트

- 원본: `https://github.com/system-nova/gig-school` — **우리 소유가 아니다**
- 우리 레포: `https://github.com/ClassAround/titan-taiwan` (private)
- 로컬: `~/Desktop/my-workspace/titan-taiwan` (my-workspace 에는 커밋되지 않음 — `.gitignore` 처리됨)

```
origin    → ClassAround/titan-taiwan   (우리 것. 여기에 push)
upstream  → system-nova/gig-school     (원본. fetch 전용)
```

원본 커밋 119개 + 브랜치 13개 + 태그를 그대로 옮겨왔다. 이력을 남긴 이유는
**"왜 이렇게 돼 있나" 를 나중에 원본 커밋에서 찾아야 하기 때문**이다. squash 하지 않았다.

## 스택

- **Next.js 16.0.7** (App Router) · React 19.2 · TypeScript · **pnpm** (workspace)
- **Tailwind v4** + shadcn/Radix · tiptap 에디터 · framer motion(`motion`)
- **Prisma 6.18** + Supabase Postgres — 모델 **73개**
- **tRPC 11** + TanStack Query 5 (`superjson`)
- **Better Auth 1.3** — 세션 캐싱 이슈 문서가 `docs/` 에 여러 건 쌓여 있다
- **Stripe** — Checkout 세션. 장바구니 결제는 `ui_mode: embedded_page` 로 사이트 안에서
  끝난다(외부 이동 없음). 단건·분할결제는 아직 호스티드. 토스 코드는 걷어냈다
- **Mux** / Vimeo / react-player — 영상
- **Supabase Edge Functions** 3종:
  `daily-fetch-toss-settlement` · `monthly-validation-and-settlement` · `send-email`
- 린트/포맷은 ESLint+Prettier 가 아니라 **Biome** (`pnpm lint`, `pnpm format`)
- husky + lint-staged 커밋 훅이 걸려 있다

`package.json` 의 `name` 은 아직 `251030-titanclass` 다 (원본 그대로).

## 구조

```
src/
  app/
    (front)/   (auth) (lesson) (public: home mypage pages payment product search support teacher)
    (admin)/   admin/  — 상품·주문·쿠폰·배너·강사·회원·세션·설정·대시보드
    (erp)/     erp/    — 정산·매출·인플루언서·MCN·강사/회원관리·직접계좌이체
    (seo)/  api/
  domains/     admin · erp · front · shared   ← 화면(app)과 짝을 이루는 도메인 로직
  trpc/  external-api/  track-events/  lib/  hooks/  constants/
prisma/        schema.prisma + migrations(0_baseline, 1_functions_grants, 2_relay_infra)
supabase/      config.toml + functions/
docs/          인수인계 문서 (한글) + Better Auth·ERP·Toss 관련 기술 메모
plans/         기능별 구현 계획서
```

**`(erp)` 가 이 코드베이스의 특징이다.** titan 에는 없는 영역으로, 정산·MCN·인플루언서
커미션까지 다룬다. 대만에서 이 부분을 다 쓸지는 **아직 정해지지 않았다.**

## 아직 정해지지 않은 것 (2026-08-13 기준)

작업을 시작하기 전에 사용자에게 확인해야 하는 것들이다. 추측으로 진행하지 않는다.

- **DB**: 어느 Supabase 프로젝트를 쓸 것인가. 원본 DB 를 그대로 볼 위험이 있으므로
  `.env` 의 `DATABASE_URL` 을 **가장 먼저** 확인한다 (→ 공통/필수-규칙 4번)
- ~~**결제**: 무엇으로 갈아탈지 미정~~ → **Stripe 로 확정·운영 중**
- **언어**: i18n 라이브러리는 안 쓴다. **번체를 코드에 직접 박는 방식**으로 전환 완료
  (2026-09-21, 화면 문구 353 + 서버 에러 89 + 알림 18건). 주석은 한국어 그대로
- **배포**: Vercel `titan-taiwan-client` / `titan-taiwan-admin` 두 프로젝트. **main 브랜치만**
  배포된다. 개발 서버는 client 6001 / admin 6002
- **ERP/MCN**: 대만에서 필요한 범위 미확정

## 지킬 것

`공통/필수-규칙.md` 는 여기에도 그대로 적용된다. 특히:

- **5번 (미디어 egress)** — 스토리지 원본 직접 링크 금지. 이 코드베이스는 아직
  검사하지 않았다. 미디어 렌더 코드를 손대게 되면 그때 함께 점검한다
- **4번 (로컬이 프로덕션 DB 직결)** — 위 "아직 정해지지 않은 것" 참고
- **10번 (커밋·푸시는 명시 요청 시에만)**

단, **6번(main 브랜치에서만 작업)은 titan 전용 규칙이다.** 타이완은 Vercel 이 아직
연결돼 있지 않고 원본이 `develop` + feature 브랜치 방식을 쓴다. 브랜치 전략은
배포가 붙는 시점에 다시 정한다.
