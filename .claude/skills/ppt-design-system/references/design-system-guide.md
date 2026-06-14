# 덱 디자인 시스템 빌더 (Deck Design System Builder)

> 이 모듈의 임무: 입력 자료(브랜드 자산·초안·기존 덱·내용)를 분석해 **그 덱만의 디자인 시스템**을 만든 뒤, 그것을 **불변층(통일감을 보장)**과 **가변층(슬라이드마다 창의적으로 변주)**으로 명확히 분리한다. 이렇게 해야 AI가 "획일적 복붙"도 "무작위 난잡"도 아닌, **통일감 있되 매 슬라이드 한 끗 다른** 덱을 만든다.

---

## 0. 왜 이 분리 모델인가 (설계 근거)

사용자는 **획일도 무작위도 둘 다 혐오**한다. 이 둘은 사실 같은 실패의 양극단이다.

- **획일(mode collapse)**: AI는 후처리 정렬 과정에서 생긴 **typicality bias** 때문에 가장 "전형적인" 출력 하나로 수렴한다. 이건 온도(temperature)를 올려도 안 고쳐진다 — 분포 자체가 한쪽으로 쏠려 있기 때문이다 (Verbalized Sampling, arXiv 2510.01171). 고정 스타일 메뉴나 예시를 보여주면 **design fixation**이 강해져 탐색 공간이 좁아지고 다양성이 오히려 줄어든다. 특히 **AI가 생성한 이미지 예시는 일반 이미지 검색보다 fixation을 더 강하게 유발**한다 (CHI 2024, "The Effects of Generative AI on Design Fixation and Divergent Thinking").
- **무작위(noise)**: 통일감 없이 슬라이드마다 폰트·색·간격이 흔들리면 가독성과 신뢰가 무너진다. 창의성은 novelty 단독이 아니라 **novelty × appropriateness**다 (창의성 연구 표준 정의). appropriateness가 0이면 곱도 0이다.

**해법 = 통제된 변주.** "무엇을 고정할지"와 "무엇을 풀지"를 시스템 차원에서 분리한다. 불변층이 appropriateness(통일감·가독성·브랜드 정합)를 책임지고, 가변층이 novelty(구도·강조·비대칭)를 책임진다. 이러면 자유도를 키워도 덱이 무너지지 않는다.

> **핵심 한 줄**: 불변층은 "이 덱은 한 사람이 만들었다"는 인상을, 가변층은 "이 사람은 매번 다르게 생각한다"는 인상을 만든다.

---

## 1. 입력 자료 분석 → 시스템 추출 절차 (5단계)

스타일을 먼저 고르지 않는다. **자료에서 시스템을 길어올린다.**

| 단계 | 하는 일 | 산출물 |
|---|---|---|
| **S1. 자산 인벤토리** | 로고, 기존 색, 사용 폰트, 사진/그래픽 톤, 업종, 청중, 격식 수준을 목록화. 자료가 빈약하면 "추출할 게 없음"을 명시하고 S2에서 합리적 기본값 생성 | 자산 표 (있는 것/없는 것 구분) |
| **S2. 제약 추론** | 자산에서 강제되는 제약을 뽑음. 예: 로고가 진한 남색→어두운 텍스트색 후보, 사진이 많음→텍스트는 오버레이/세이프존 필요, 격식 높음→대비 비율 낮춤 | 제약 리스트 |
| **S3. 불변층 확정** | 아래 §2의 5개 토큰 그룹을 **수치까지** 못박음. 이건 협상 불가 | 디자인 토큰 표 |
| **S4. 가변층 정의** | 아래 §3의 변주 축마다 **허용 범위**를 정의(자유롭게 풀되 경계는 명시) | 변주 축 + 범위 표 |
| **S5. 강조 규칙 적용** | §4의 강조 수치 규칙을 불변층에 편입. 슬라이드별로 "단 하나의 강조 대상"을 지정 | 강조 명세 |

**원칙: 불변은 적게, 정확하게. 가변은 넓게, 경계만.** 불변 토큰을 과하게 만들면 그 자체가 design fixation이 된다. EightShapes(Nathan Curtis)의 조언대로 "필요한 만큼만 풀고 컴포넌트가 요구할 때 확장"한다 — 처음부터 토큰을 과설계하지 말 것.

---

## 2. 불변층 (Invariant Layer) — 통일감을 만드는 5개 토큰 그룹

> 불변층은 **전 슬라이드 공통**. AI가 절대 바꾸면 안 되는 값. 가독성은 여기서 **마지노선으로 못박는다.**

### 2-1. 타입 스케일 (Type Scale)

모듈러 스케일을 쓴다. 기준 크기에 일정 **비율(ratio)**을 곱해 단계를 생성 — 음악 음계처럼 비례 조화를 만든다.

| 비율 이름 | 값 | 성격 | 덱 적합도 |
|---|---|---|---|
| Major Second | 1.125 | 매우 차분 | 데이터 빽빽한 대시보드형 |
| Minor Third | 1.200 | 차분 | 정보 밀도 높은 본문형 |
| **Major Third** | **1.250** | **균형(권장 기본)** | **범용 덱** |
| Perfect Fourth | 1.333 | 대비 강함 | 마케팅·키노트형 |
| Perfect Fifth | 1.500 | 매우 강함 | 표지·풀블리드 강조 |
| Golden | 1.618 | 극단 대비 | 한 끗 표지 전용 |

**권장 기본 램프 (Figma Slides, 1920×1080 기준, base 18pt, ratio 1.25):**

| 토큰명(intent 기반) | 크기(pt) | 용도 | weight | line-height |
|---|---|---|---|---|
| `display` | 약 55 | 표지·섹션 타이틀 | Bold/700 | 1.05 |
| `h1` | 약 44 | 슬라이드 제목 | Bold/700 | 1.1 |
| `h2` | 약 35 | 소제목 | Semibold/600 | 1.15 |
| `h3` | 약 28 | 항목 헤더 | Semibold/600 | 1.2 |
| `body-lg` | 약 22 | 강조 본문 | Regular/400 | 1.4 |
| `body` | **18 (base)** | 기본 본문 | Regular/400 | 1.5 |
| `caption` | 약 14 | 출처·각주 | Regular/400 | 1.4 |

규칙:
- **최소 본문 크기 절대 하한**: 발표 투사용 18pt, 인쇄/문서 배포용 최소 14pt. 이 아래로 내려가면 가독성 마지노선 위반 — 가변층이라도 불가.
- 위계는 **4~6 헤딩 레벨 + 약간의 특수 변형(caption/eyebrow)**이면 충분 (EightShapes). 더 만들면 위계가 흐려진다.
- line-height는 큰 글자일수록 좁게(1.0~1.15), 본문은 1.4~1.5. 본문 line-height가 1.3 미만이면 가독성 경고.
- weight 단계는 **2~3개로 제한**(예: Regular/Semibold/Bold). weight 남발은 위계를 죽인다.

### 2-2. 색 역할 / 팔레트 규칙 (Color Roles)

색을 "예쁜 색"이 아니라 **역할(intent)**로 정의한다. Hudl Uniform식 의도 기반 네이밍을 권장(추상적이라 fixation이 덜함).

| 역할 토큰 | 기능 | 개수 규칙 |
|---|---|---|
| `ink` (default text) | 기본 텍스트 | 1 |
| `ink-subtle` | 보조 텍스트·캡션 | 1 |
| `surface` | 배경면 | 1~2 (밝음/어둠) |
| `brand` | 정체성 색 | 1 |
| `accent` | **강조 1색** (한 끗 전용) | **딱 1** |
| `line` | 구분선·테두리 | 1 |

규칙:
- **60-30-10 비율**: 배경/중립 60%, 보조 30%, 강조(accent) 10%. accent를 10% 넘게 쓰면 강조가 사라진다.
- **accent는 단 하나의 색**. 슬라이드의 "단 하나의 강조"가 항상 같은 색이어야 덱 전체가 한 몸처럼 보인다.
- **대비비(가독성 마지노선)**: 본문 텍스트 대 배경 명도 대비 **WCAG AA 4.5:1 이상**, 큰 텍스트(약 24pt↑ 또는 18.66pt Bold↑)는 **3:1 이상**. 이건 절대 협상 불가.
- 색은 **5~6개를 넘기지 않는다**. 색 수가 늘면 통일감이 붕괴.

### 2-3. 간격 단위 — 8pt 그리드 (Spacing Unit)

모든 여백·패딩·요소 간격은 **8의 배수**로만 한다: 8 / 16 / 24 / 32 / 40 / 48 / 64 / 80 / 96.

| 토큰 | 값 | 용도 |
|---|---|---|
| `space-xs` | 8 | 아이콘-텍스트 간격 |
| `space-sm` | 16 | 요소 내부 패딩 |
| `space-md` | 24 | 요소 간 기본 간격 |
| `space-lg` | 40 | 블록 간 간격 |
| `space-xl` | 64 | 섹션 간격 |
| `space-2xl` | 96 | 슬라이드 외곽 마진 |

규칙:
- **미세 조정은 4pt 배수까지만** 허용(타입·라인하이트 정렬용). 그 외 임의 값(예: 13px, 27px) 금지.
- 8pt는 다양한 화면·배율에 깔끔히 나뉘어 리듬을 보장한다 (Material Design은 4px 베이스라인 + 8dp 컴포넌트 그리드 병행).
- **내부 간격 ≤ 외부 간격** 규칙: 그룹 안 요소 간격은 그룹 사이 간격보다 작아야 묶임이 보인다 (근접성/Gestalt).

### 2-4. 그리드 (Grid)

| 항목 | 권장값 (16:9, 1920×1080) |
|---|---|
| 컬럼 | 12컬럼 (2/3/4/6 분할 모두 떨어짐) |
| 거터(gutter) | 24px (space-md) |
| 외곽 마진 | 96px (space-2xl) |
| 세이프존 | 가장자리 64px 안쪽 — 투사 잘림·TV 오버스캔 대비 |
| 베이스라인 | 8px 그리드에 스냅 |

규칙: 그리드는 **불변(존재 자체)**이지만, **그 위에서 어떻게 배치하느냐는 가변**(§3-1). 그리드는 무대이고, 배치는 연기다.

### 2-5. 시그니처 요소 1개 (Signature Element)

덱 전체를 하나로 묶는 **반복되는 시각 모티프 단 1개**. 이게 통일감의 "지문"이다.

선택 예(딱 하나만 고른다):
- 모서리 굵은 accent 컬러 바(좌측 세로 8px)
- 제목 위 짧은 eyebrow 라벨 + 구분선
- 일관된 코너 라운딩(예: 16px) 또는 의도적 각짐(0px)
- 페이지 번호/섹션 마커의 고정 위치 + 스타일
- 이미지의 일관된 트리트먼트(예: 항상 duotone, 항상 brand색 오버레이)

규칙:
- **딱 1개**. 시그니처가 2개 이상이면 그건 시그니처가 아니라 장식 노이즈.
- 모든 슬라이드에 등장하되, **위치/크기는 가변층이 변주 가능**(예: accent 바가 어떤 슬라이드는 좌측, 어떤 슬라이드는 하단). "있다"는 불변, "어디에"는 가변.

---

## 3. 가변층 (Variable Layer) — 창의 변주를 만드는 4개 축

> 가변층은 **슬라이드마다 자유롭게 달라진다**. AI가 동일 디자인만 찍지 않게 만드는 엔진. 단, **불변층을 침범하지 않는 한** 자유.

### 3-1. 구도 (Composition)
같은 그리드 위에서 무게중심을 옮긴다.
- 좌측 텍스트 / 우측 텍스트 / 중앙 / 상단 / 하단 앵커
- 1/3 분할, 황금분할, 풀블리드 이미지 + 텍스트 박스
- 대각선 흐름 vs 수직 흐름
- **변주 규칙**: 연속된 슬라이드는 무게중심을 **다른 쪽**으로 둔다(좌→우→중앙처럼). 같은 구도 3연속 금지.

### 3-2. 강조 방식 (Emphasis Method)
"단 하나의 강조"를 **매번 다른 수단**으로 구현(§4 수치 규칙은 지키되 방법은 변주).
- 초대형 숫자/단어 / accent 컬러 블록 / 굵기 점프 / 여백으로 고립 / 크기 대비 / 한 단어만 색 반전
- **변주 규칙**: 직전 슬라이드와 **다른 강조 수단**을 우선 선택.

### 3-3. 비대칭 & 한 끗 (Asymmetry & Tension)
사용자가 선호하는 "심플하되 한 끗 강한" 긴장감.
- 의도적 비대칭 배치 / 요소 겹침(overlap) / 블리드(가장자리 잘림) / 미세 회전(1~3°) / 그리드 의도적 이탈 1요소
- **변주 규칙**: 한 끗은 **슬라이드당 1개만**(강조 1개 원칙과 동일 철학). 한 끗이 여러 개면 난잡해진다. 절대좌표 수동배치를 허용하되, 가독성 마지노선(세이프존·대비)은 유지.

### 3-4. 이미지 처리 (Image Treatment)
- 풀블리드 / 마스크된 도형 / duotone / 그라데이션 오버레이 / 콜라주 / 단일 오브제 + 여백
- **변주 규칙**: 시그니처 요소(§2-5)가 이미지 트리트먼트라면 그건 불변; 아니라면 슬라이드 목적(meaning)에 따라 자유.

### 가변 ↔ 불변 빠른 분리 표

| 항목 | 불변 (고정) | 가변 (변주) |
|---|---|---|
| 폰트 패밀리·크기 램프 | O | — |
| 색 역할·팔레트·대비비 | O | accent를 *어디에* 쓸지 |
| 8pt 간격 단위 | O | 어떤 배수를 쓸지(여백 양) |
| 그리드 구조 | O | 그 위 배치/무게중심 |
| 시그니처 요소 존재 | O | 위치·크기 |
| 강조 *수치* 규칙(§4) | O | 강조 *수단* |
| 구도·비대칭·한 끗 | — | O |

---

## 4. 강조 수치 규칙 (Emphasis Rules) — 불변층에 편입

> "everything emphasized = nothing emphasized." 강조는 양이 아니라 **희소성**으로 작동한다.

1. **한 슬라이드 강조 최대 1개.** 1차 포커스 1개(+선택적 2차 1개까지). 그 이상은 시각적 혼란 — squint test(눈 가늘게 떠서 가장 먼저 보이는 게 1개여야 함)로 검증.
2. **강조 : 차상위 크기비 ≥ 4:1.** 강조 요소의 시각적 무게(크기 또는 면적)가 그 다음 요소의 최소 4배. 예: 핵심 숫자 120pt vs 라벨 28pt(약 4.3:1). 대비가 약하면 강조가 강조로 안 읽힌다.
3. **강조 주변 여백 최대화.** 강조 요소 주위에 가장 많은 빈 공간을 둔다. 고립(isolation)이 가장 강력한 강조 수단 — 큰 글자보다 "혼자 있는 글자"가 더 눈에 띈다.
4. **강조 색은 accent 단 1색**(§2-2). 강조 색을 슬라이드마다 바꾸면 통일감이 깨진다.
5. **검증**: squint test 통과 + 3초 안에 "이 슬라이드의 한마디"가 읽혀야 함(glance test).

**SPECS 점검(강조 만들 때 쓸 수단):** Size(크기) / Position(위치) / Elements(요소 자체) / Color(색) / Strength(굵기). 강조 1개를 이 중 1~2개 수단으로 구현.

---

## 5. 출력 체크리스트 (시스템 빌드 완료 검증)

**불변층 완비**
- [ ] 타입 스케일: 비율 선택 + 4~6레벨 램프(pt·weight·line-height) 표로 확정
- [ ] 본문 ≥ 18pt(투사) / ≥ 14pt(문서), line-height ≥ 1.4
- [ ] 색 역할 6종 이내 + accent 딱 1색 + 60-30-10
- [ ] 본문 대비 ≥ 4.5:1, 큰 텍스트 ≥ 3:1 (WCAG AA)
- [ ] 8pt 간격 토큰(미세조정 4pt까지) 확정
- [ ] 12컬럼 그리드 + 거터 + 외곽마진 + 세이프존 명시
- [ ] 시그니처 요소 **정확히 1개** 정의

**가변층 정의**
- [ ] 구도/강조방식/비대칭·한끗/이미지처리 4축의 **허용 범위**가 적혀 있음
- [ ] "같은 구도 3연속 금지" 등 변주 강제 규칙 포함
- [ ] 한 끗은 슬라이드당 1개 제한

**강조 규칙**
- [ ] 슬라이드당 강조 1개 / 크기비 ≥4:1 / 여백 최대화 / accent 1색
- [ ] squint + glance test 통과 기준 명시

**반동질화**
- [ ] AI에게 스타일 예시 이미지를 노출하지 않음(fixation 방지) — 시스템은 *토큰과 규칙*으로 전달
- [ ] 가변 축마다 "직전과 다르게" 규칙이 있어 mode collapse 차단

---

## 6. 한 장 요약 (AI 빌드 명세 템플릿)

```
[불변층 토큰]
type: base 18pt, ratio 1.25 → display55/h1 44/h2 35/h3 28/body-lg 22/body 18/caption 14
       weights: 400/600/700, line-height 1.05~1.5
color: ink / ink-subtle / surface / brand / accent(1색) / line  | 60-30-10 | 본문대비 ≥4.5:1
space: 8pt 그리드 (8/16/24/40/64/96), 미세조정 4pt
grid: 12col, gutter 24, margin 96, safezone 64
signature: ____________ (딱 1개)

[강조 규칙]
슬라이드당 강조 1개 / 강조:차상위 ≥4:1 / 주변 여백 최대 / accent 1색 / squint·glance 통과

[가변층 — 슬라이드마다 변주, 직전과 다르게]
구도: 무게중심 이동 (좌/우/중/상/하, 분할)
강조수단: 초대형수치/컬러블록/굵기점프/여백고립/색반전 중 택1
한 끗: overlap/bleed/회전/그리드이탈 중 1개만
이미지: 풀블리드/마스크/duotone/오버레이/단일오브제

[금지]
- 본문 <18pt(투사), 임의 간격(8/4 배수 외), accent 2색 이상
- 강조 2개 이상, 한끗 2개 이상, 같은 구도 3연속
- AI에 스타일 예시 이미지 노출(design fixation)
```


---
## 출처(Sources)
- Verbalized Sampling: How to Mitigate Mode Collapse and Unlock LLM Diversity — https://arxiv.org/abs/2510.01171
- The Effects of Generative AI on Design Fixation and Divergent Thinking (CHI 2024) — https://dl.acm.org/doi/full/10.1145/3613904.3642919
- Generative AI enhances individual creativity but reduces the collective diversity of novel content (PMC) — https://pmc.ncbi.nlm.nih.gov/articles/PMC11244532/
- Nathan Curtis — Typography in Design Systems (EightShapes) — https://medium.com/eightshapes-llc/typography-in-design-systems-6ed771432f1e
- Modular scale — User Interface Typography (Imperavi) — https://imperavi.com/books/ui-typography/principles/modular-scale/
- What Is the 8-Point Grid System in UI Design? — https://wpdean.com/what-is-the-8-point-grid-system/
- Spacing, grids, and layouts — DesignSystems.com — https://www.designsystems.com/space-grids-and-layouts/
- 5 Principles of Visual Design in UX — Nielsen Norman Group — https://www.nngroup.com/articles/principles-visual-design/
- What is Visual Hierarchy? — Interaction Design Foundation — https://www.interaction-design.org/literature/topics/visual-hierarchy
- Fixing visual hierarchy: The Squint Test and SPECS Framework — https://slidely.ai/blog/fixing-visual-hierarchy-in-presentations-the-squint-test-and-specs-framework
- The Importance of Including Only One Point Per Slide — Ethos3 — https://ethos3.com/the-importance-of-including-only-one-point-per-slide/
- Material Design — spacing/baseline grid (4dp type / 8dp components) referenced via design-system spacing literature
