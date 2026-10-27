# unniclass (언니클래스) — 기획

## 제품

**언니클래스** — 해외 고객 대상 **K-뷰티 강의** 판매 플랫폼. 미국 사이트의 대상은 **미국 현지 영어 사용자**다 (2026-09-28 사용자 확인).
강의 판매 → 수강 → **수료증 발급**까지 하고, **제휴(affiliate)** 로 판매를 확장한다.

titan과의 차이: titan은 숏폼 교육 중심이고, unniclass는 **K-뷰티·플랜 구조·
수료증·제휴**가 축이다. 두 서비스 모두 미국 현지 영어 사용자를 대상으로 한다.

## 상품 구조 — 플랜(plan)

한 강의 안에 가격 등급을 둔다 (`course_plans`).

| 플랜 | 수강 기간 | 수료증 | 성격 |
|---|---|---|---|
| **starter** | **12개월** | ❌ | 입문·저가 |
| **all_access** | **무제한(평생)** | ✅ | 상위 상품 |

- `compare_at_price` 가 있으면 취소선 정가로 보여준다 (없으면 표시 안 함)
- 코드 값은 DB CHECK 제약으로 **이 두 개만** 허용된다. 세 번째 등급을 만들려면
  마이그레이션이 필요하다
- 수료증 발급 여부는 **플랜이 결정한다** (`certificate_enabled`)

> titan은 같은 목적을 "강의를 복제해 가격만 다르게"로 풀었고, unniclass는 "한 강의 안에
> 플랜 행"으로 풀었다. **두 방식을 섞지 않는다.**

## 퍼널

```
광고 → 랜딩(리드 수집) → 메시지 발송(WhatsApp/이메일/SMS)
  → 오퍼 페이지(offer) → 결제(PayPal)
  → 수강 → 진도 → 완주 → 수료증 PDF
```

기록되는 것:
- 리드 = `leads` + `lead_events`, 단축링크·UTM = `campaign_links`
- 발송 = `message_templates` / `message_logs`
- 결제 퍼널 이탈 = `checkout_events` → 관리자 **checkout-funnel** 화면
- 메타 픽셀 **Lead / Purchase** 이벤트 연동됨

## 오퍼(offer) 정책 — 중요

**오퍼 종료일은 "노출"이 아니라 "가격"이다.**
종료일이 지나도 페이지는 계속 보이고, 가격만 바뀐다
(`20260727120000_offer_end_is_pricing_not_visibility.sql`).

종료일이 지나면 페이지가 사라지는 것으로 오해하고 설계하면 안 된다.

## 결제·권한 정책

- **PayPal**. 기준 통화는 USD로 정리됨
- 비회원(guest) 주문 경로가 따로 있다 (`api/orders/guest`)
- **결제 기록(`orders`)과 수강 권한(`enrollments`)이 분리**돼 있다.
  주문을 지워도 권한은 남는다 — 마이그레이션 주석에 그 의도가 명시돼 있다
- 권한 부여 경로: `payment` / `manual` / **`gift`** / `admin`
  (선물 지급 개념이 스키마에 있다)
- 수강 기간은 플랜의 `access_months`로 계산. null이면 평생

## 수료증

- 완주 시 PDF 발급. Storage 버킷 `unni-course-files`에 저장
- `public_id` — 추측 불가한 외부 조회 키. 다운로드 링크에 쓴다
- `serial_no` · `student_name` · `course_title` · `completed_at` 을 함께 저장한다
  (강의명이 나중에 바뀌어도 발급 당시 이름이 남아야 하므로)
- **all_access 플랜만** 대상

## 제휴 (affiliate)

파트너가 소개로 판매를 일으키는 구조. `affiliate_products` / `affiliate_badges`.

관리자 기능:
- 개별 등록·수정 (`affiliates/[id]`), **일괄 등록** (`bulk`), **등급·뱃지** (`badges`)
- **챕터 단위 관리** — 챕터 삭제, 챕터명 일괄 수정, 챕터 안에서 브랜드(제품) 바로 추가,
  드래그로 순서 변경
- client 공개 페이지: `affiliate/[id]`, 목록 `affiliates/`

제휴는 최근 가장 활발하게 개선된 영역이다 (2026-07-24~28 커밋 다수).

## 법무·정책 문서

`client/app/terms` · `refund-policy` · `privacy` — 2026-07-27에 최신 초안 반영.
기존 문서의 국내 전용 서비스 전제는 사용자 확인과 달라 삭제했다. 대상 시장만으로 적용 법률을 단정하지 않는다. **정책 문구를 임의로 바꾸지 않는다.**

## 운영 화면 (관리자)

| 메뉴 | 용도 |
|---|---|
| dashboard | 요약 |
| courses | 강의·커리큘럼·플랜 |
| offers | 오퍼(결제 유도) 페이지 |
| landings | 랜딩 |
| leads | 리드 |
| orders / enrollments | 결제 기록 / 수강 권한 |
| users | 고객 |
| affiliates | 제휴 (신규·일괄·뱃지·개별) |
| checkout-funnel | 결제 퍼널 이탈 분석 |
| errors | 에러 로그 |
| admins | 관리자 계정 |

## 알아둘 제약

- 플랜 코드가 DB 제약으로 두 개(`starter`/`all_access`)로 고정돼 있다
- 전체 `npm run lint`가 기존 오류로 실패한다 — 통과를 전제로 릴리스 판단하지 않는다
- 미디어 egress 규칙 적용 여부가 미확인이다 (`공통/필수-규칙.md` 5번)
