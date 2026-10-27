# titan — 개발

**먼저 읽을 것**: `공통/필수-규칙.md`

## 무엇인가

TitanClass. **해외(영어권) 대상 숏폼 수익화 온라인 강의 판매 플랫폼.**
강의 판매 → 결제 → 수강(VOD) → 진도 관리까지 한 서비스에서 처리한다.

## 두 개의 앱, 하나의 DB

| 앱 | 경로 | 포트 | 도메인 |
|---|---|---|---|
| client | `titan/client` | 4000 | www.titanclass.ai |
| admin | `titan/admin` | 4001 | admin.titanclass.ai |

**같은 Supabase Postgres를 공유한다.** 각 앱에 `prisma/schema.prisma`가 따로 있고
서로의 부분집합이다 — 그래서 `db push`가 금지다 (`공통/필수-규칙.md` 3번).

```bash
cd titan/client && npm run dev   # 4000
cd titan/admin  && npm run dev   # 4001
```

`npm run build` = `prisma generate && next build`. **migrate는 돌지 않는다.**

> ⚠️ dev 서버가 켜진 상태로 `npm run build`를 돌리면 `.next`가 깨져 500이 난다.
> 같은 디렉터리를 쓰기 때문이다. 하나만 돌린다.

## 스택

- Next.js 15 App Router + TypeScript + Tailwind
- Prisma 5 (Postgres, Supabase 호스팅)
- NextAuth (이메일/비밀번호 + Google OAuth)
- PayPal (일시불 Orders API + 할부 Subscriptions API), Paddle(보조 경로)
- Klaviyo (이메일 플로우 트리거), WhatsApp Cloud API (리드 대응)
- Vimeo (강의 영상), Supabase Storage (이미지·파일)
- Vercel 배포. **main push = 프로덕션 배포**

## 배포

- `main` 브랜치 push → Vercel 프로덕션 자동 배포 (client·admin 각각의 프로젝트)
- 브랜치를 만들면 프리뷰 배포가 생긴다 → **만들지 않는다** (필수 규칙 6번)
- admin은 마지막 커밋에 admin 변경이 없으면 **배포가 스킵된다** (필수 규칙 7번)

## 코드 지도

```
client/
  app/
    courses/[courseId]/           강의 상세 = 결제 페이지 (핵심 화면)
      page.tsx                    껍데기: 썸네일 · 탭바 · 오른쪽 결제 카드
      CourseTabs.tsx              탭바만 (내용은 아래 레지스트리에서)
      tab-content/                탭 내용을 강의(랜딩)별로 갈아끼움 ← README 있음
    paddle/[courseId]/            Paddle 전용 결제 페이지 (같은 레이아웃)
    learn/[courseId]/             수강 화면 (Vimeo 플레이어 + 진도 기록)
    mypage/                       내 강의 · 주문 · 계정
    [slug]/                       CMS 페이지 · 랜딩 (3갈래 렌더 — 아래 참조)
    api/paypal/                   create-order · capture-order · webhook · subscription/activate
  lib/
    prisma.ts                     싱글턴 (connection_limit=10). 새로 만들지 말 것
    enrollment.ts                 수강 권한 부여·연장의 단일 출처
    error-log.ts                  logError() / swallow()
    subscription.ts               할부 회차 기록·상태 반영
    slack.ts                      에러 Slack 알림
    paypal.ts                     PayPal API 래퍼 (주문·구독·웹훅 검증)

admin/
  app/
    courses/                      강의 목록(하위 강의 들여쓰기) · 상세(기본정보·커리큘럼·수강생)
    purchases/                    구매 관리. 메인 강의로 합산, 하위 강의 접기
      [courseId]/                 탭: 구매 완료 · 정기결제 · 결제 시도 로그
    users/ leads/ instructors/    고객 · 리드 · 강사
    landing/ pages/ sections/     CMS
    errors/                       에러 로그 (운영)
    api/                          위 화면들의 백엔드
  lib/paypal.ts                   플랜 생성 등 관리자용 PayPal
  middleware.ts                   인증 + 경로별 역할 게이트
```

## 인증·권한

- **client**: NextAuth. 이메일/비밀번호 + Google. 비회원 결제 시 **계정 자동 발급**
  (임시 비밀번호를 영수증 메일에 실어 보내고 첫 로그인에서 변경 강제)
- **admin**: 자체 세션(`AdminUser`). 역할 `editor < admin < superadmin`
  - 화면 노출은 사이드바 `minRole`, **접근 차단은 `middleware.ts`의 `ROLE_GATES`**
  - 사이드바에서 숨기는 것만으로는 URL 직접 접근을 막지 못한다. 둘 다 넣어야 한다

## `/[slug]` 라우트의 3갈래

관리자에서 만든 페이지는 URL이 자동으로 생긴다. 무엇을 렌더할지는:

| 조건 | 렌더 | 디자인 출처 |
|---|---|---|
| `components/landings/registry.ts`에 slug 등록됨 | 하드코딩 랜딩 컴포넌트 | **코드** |
| `titan_home_content` 섹션 있음 | 공용 `Landing.tsx` | **DB** (문구·이미지만) |
| 그 외 | `SectionsRenderer` | **DB** (섹션 블록) |

강의 상세 OVERVIEW 탭은 **강의에 연결된 랜딩(`Course.landingPageId`)의 내용**을 쓴다.
완전히 다른 디자인이 필요하면 `client/app/courses/[courseId]/tab-content/`에 폴더를
추가하고 레지스트리에 등록한다 (그 폴더의 README 참조).

## 더 볼 문서

- `데이터모델.md` — 테이블과 관계, 각 필드가 왜 있는지
- `결제와수강권한.md` — 결제 → 권한 부여 흐름, 할부, 웹훅
- `수신거부와-리드퍼널.md` — 4채널 수신거부 기준, 리드→전화 퍼널 설계 (설계 단계)
- `작업이력.md` — 최근 작업과 미해결 사항
