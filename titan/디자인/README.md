# titan — 디자인

**먼저 읽을 것**: `공통/필수-규칙.md` 5번 (미디어 서빙 — 위반하면 요금 사고가 난다)

## 무드

**검정 바탕 + 금색.** 고가($1,899) 상품의 권위와 희소성을 파는 톤이다.
해외(영어권) 대상이라 **카피는 영문**이며, 절제된 럭셔리 — 화려한 장식보다 여백과
금색 한 포인트로 무게를 만든다.

## 색

| 역할 | 값 | 비고 |
|---|---|---|
| **금색 (주인공)** | `#BF953F` | 코드에서 253회 사용. CTA·강조·활성 탭 밑줄 |
| 밝은 금 | `#FCF6BA` | 그라데이션 하이라이트, 뱃지 텍스트 |
| 금 변형 | `#D4AF37` `#D8B85A` `#D9B95F` | 그라데이션 중간값 |
| 배경 (본문) | `#000000` | 결제 페이지 본문 |
| 배경 (카드) | `#0A0A0A` | 한 단계 밝은 면 |
| 테두리 | `#1A1A1A` | 카드·구분선 |
| 텍스트 | `#FFFFFF` / `white/40~82` | 본문은 투명도로 위계를 만든다 |

금색은 **단색보다 그라데이션**으로 쓰는 경우가 많다. 전용 유틸리티가 있다:

```
.text-gradient      제목에 금색 그라데이션
.text-gold-gradient
.bg-gold-gradient
.btn-gold           금색 CTA 버튼
.gold-glow-btn      발광 효과 CTA
.shimmer            금색 반짝임 애니메이션
```

새로 만들지 말고 이 유틸을 먼저 찾는다 (`client/app/globals.css`).

## 타이포그래피

`client/app/layout.tsx`에서 CSS 변수로 주입한다.

| 변수 | 폰트 | 용도 |
|---|---|---|
| `--font-inter` | Inter | 본문 (영문) |
| `--font-noto-sans-kr` | Noto Sans KR | 한글 폴백 |
| `--font-archivo` | Archivo | 디스플레이·헤드라인 |

- 헤드라인은 `font-black`(900) + `tracking-tight` 로 꽉 조인다
- 라벨·킥커는 `uppercase` + `tracking-[0.18em]` 로 넓게 벌린다 — 대비를 만드는 장치
- 숫자는 `tabular-nums` (금액·회차가 흔들리지 않게)

## 결제 페이지 구조 (`/courses/[courseId]`)

이 서비스의 핵심 화면이고 **껍데기는 모든 강의가 공용**이다.

```
┌──────────────────────────────┬──────────────────┐
│ 썸네일 (16:9)                 │ 강의정보 카드     │
│                              │ (가치 브레이크다운) │
│ ── OVERVIEW│CURRICULUM│INSTRUCTOR ──            │
│ (탭바는 sticky, 활성 탭 밑줄 금색)│ 결제 카드        │
│                              │ · 가격            │
│  탭 내용                      │ · 일시불│할부 탭   │
│  ← 강의별로 갈아끼움           │ · 이름·전화·이메일 │
│                              │ · PayPal 버튼     │
└──────────────────────────────┴──────────────────┘
                            오른쪽은 PC에서 sticky
```

- 탭바 `top: var(--titan-nav-h, 4rem)` — 네비 높이에 붙는다
- 오른쪽 사이드바는 화면보다 길면 잘리지 않도록 `max-h` + 내부 스크롤 (`.sidebar-scroll`)
- **탭 내용을 강의별로 다르게 하려면** `client/app/courses/[courseId]/tab-content/` 의
  README를 읽는다. 껍데기는 건드리지 않는다

## 반응형

- 모바일 우선. 결제 카드는 모바일에서 본문 아래로 내려온다 (`lg:sticky`)
- 넓은 콘텐츠(표·코드)는 자체 `overflow-x` 컨테이너 안에서 스크롤시킨다.
  **본문이 좌우로 스크롤되면 안 된다**

## 이미지 (⚠️ 요금 사고 이력)

**스토리지 원본을 `<img src>`로 직접 쓰지 않는다.** 저장 92MB에 Egress 370GB가 나온 적 있다.

- `client/components/SafeImage.tsx` 를 쓴다 — 허용 호스트면 `next/image`로 최적화 CDN을
  태우고, 아니면 `<img>`로 폴백한다. CMS에서 임의 URL이 들어와도 페이지가 깨지지 않는다
- 허용 호스트는 `client/next.config.js` 의 `images.remotePatterns`
  (현재 `udhqfutdgsnaamuqlmyi.supabase.co`)
- **영상은 스토리지에서 스트리밍하지 않는다.** Vimeo 임베드를 쓴다

## AI 슬롭 금지 (전역 원칙)

- Inter·Roboto·Arial 같은 기본 폰트를 **디스플레이/헤드라인**에 그대로 쓰지 않는다
  (titan은 본문에만 Inter를 쓰고 헤드라인은 Archivo)
- 보라색 그라데이션, 어디서나 본 히어로+3카드+CTA 복붙 구조 금지
- 방향이 정해지지 않은 브리프면 **바로 만들지 말고 4가지 뚜렷한 방향을 먼저 제안**한다
  (각각 배경 hex / 강조 hex / 서체 + 한 줄 근거)

## 관리자(admin) 화면

client와 톤이 다르다 — **shadcn/ui 기반의 중립적인 관리 도구**다. 금색은 정기결제 진행률
같은 포인트에만 쓴다. 새 화면을 만들 때는 기존 `Card` / `Badge` / `Dialog` / `Select`
패턴을 그대로 따른다 (`admin/components/ui/`).
