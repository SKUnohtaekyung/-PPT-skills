기존 코드를 변경하지 않았으므로 관련 파일 경로 없음. 본 산출물은 references/ 파일에 그대로 투입할 완결형 마크다운임.

# 반동질화 발산 메커니즘 (Anti-Homogenization Divergence)

> 이 문서는 "의미 우선 발산" 원칙을 **실행 가능한 프롬프트 패턴**으로 못박는 모듈이다.
> 적용 순서: ① 의미 1개 추출 → ② Verbalized Sampling으로 행동공간의 꼬리에서 후보 발산 → ③ 3안 계보 분기 + de-fixation으로 "서로 가장 먼 3안" 확보 → ④ 아트디렉터 심사관이 루브릭으로 채점·선별 → ⑤ novelty-archive에 7축 좌표로 적재 + 취향 학습(탐험 쿼터 보존).

---

## 0. 왜 이렇게 하는가 (근거 4줄)

| 근거 | 핵심 주장 | 우리 설계에 주는 함의 |
|---|---|---|
| **Verbalized Sampling** (arXiv 2510.01171) | mode collapse의 원인은 디코딩이 아니라 선호데이터의 **typicality bias**다. 인간 선호 보상은 `r = r_true + α·log π_ref(y\|x) + ε`로 모델링되며 HelpSteer에서 **α̂ = 0.57±0.07 (p<10⁻¹⁴)** — 즉 평가자가 "전형적인" 출력을 체계적으로 선호. 따라서 **온도로는 못 고친다**. 대신 모델에게 "응답 집합 + 각 응답의 확률"을 **말로 뱉게(verbalize)** 하면 사전학습 분포에 가까워져 다양성이 2~3배 회복된다. | 발산 단계에서 "5안 + 각 확률"을 요구하고 **확률 < 0.10인 꼬리**만 채택한다. 온도 튜닝에 의존하지 않는다. |
| **The Price of Format / Diversity Collapse** (arXiv 2505.18949) | 역할 마커·특수토큰 같은 **구조적 포맷 자체**가 출력 공간을 압축해 다양성을 무너뜨린다. **고온 샘플링에서도 collapse가 지속**된다. 포맷을 덜어내면(Simple Steer / Natural Instruction) 다양성이 회복. | 발산 단계 프롬프트에서는 무거운 템플릿·예시 슬롯을 최소화하고, **자연어 지시 + 분포 요청**만 둔다. 포맷은 "심사·이식" 단계에서만 강하게 건다. |
| **Design Fixation & GenAI** (CHI 2024, arXiv 2403.11164) | AI 생성 **이미지/예시에 노출되면 fixation이 올라가고 fluency·variety·originality가 떨어진다**. "fixation displacement"(고착 대상이 예시→AI 출력으로 옮겨감)도 발생. | **스타일 메뉴/레퍼런스 이미지를 발산 전에 보여주지 않는다.** de-fixation 카드는 "구체적 비주얼"이 아니라 **추상적 매체 렌즈**(건축·지도·악보…)로만 제공한다. |
| **MAP-Elites / Quality-Diversity** | 좋은 해 하나가 아니라 **행동공간(behavior space)을 격자로 비추어(illuminate)** 각 칸의 elite를 보존. 같은 칸이면 fitness 높은 것이 승. descriptor는 "도메인 의미가 있는 행동 특성"이어야. | novelty-archive를 **7축 행동기술자 격자**로 운영. 새 후보는 칸에 매핑 → 빈 칸이거나 더 높은 점수면 교체. 취향(fitness)과 다양성(coverage)을 동시 추구. |

**핵심 등식:** 창의성 = **novelty × appropriateness**. novelty는 VS·계보분기·de-fixation으로 끌어올리고, appropriateness(=meaning_fit + readability_floor)는 심사관이 하한선으로 못박는다. 둘 중 하나라도 0이면 곱이 0.

---

## 1. Verbalized Sampling 블록 (전형성 자백 + 꼬리 샘플링)

발산의 1차 엔진. **두 단계**로 쓴다: (1A) 전형성 자백으로 "뻔한 것"을 먼저 게워내 격리하고, (1B) 그 격리 목록을 회피 제약으로 넣어 꼬리에서 길어올린다.

### 1A. 전형성 자백(Typicality Confession) 프롬프트

> 목적: 모델이 가장 먼저 떠올리는 전형적 해를 **명시적으로 적게 해서**, 이후 발산에서 회피하도록 한다. (typicality bias를 끄는 게 아니라 "자백"시켜 우회.)

```
역할: 너는 발산 직전의 정찰병이다. 아직 디자인을 만들지 마라.

[슬라이드 의미 1개] {meaning_one_liner}
  예: "이 한 장은 '우리 비용 구조가 경쟁사보다 위험하다'는 단 하나의 인지적 사건을 일으켜야 한다."

다음을 출력하라.
1) typical_top5: 이 의미를 받았을 때 너(그리고 평균적 디자이너)가 가장 먼저, 가장 높은 확률로 떠올릴 레이아웃/은유 5개.
   각 항목에 네 추정 확률 p를 붙여라(합 ≈ 1).
2) why_typical: 각 항목이 왜 '전형'인지 1줄 (어떤 클리셰/관습에 기대는지).
3) ban_list: 위 5개에서 추출한 '금지 신호어' (예: "막대그래프", "좌텍스트-우이미지 2분할", "신호등 색", "상승 화살표").
```

`ban_list`를 다음 단계의 회피 제약으로 그대로 넘긴다. 이것이 "전형성 꼬리"로 가는 출발점이다.

### 1B. 꼬리 분포 샘플링(Tail Verbalized Sampling) 프롬프트

```
역할: 너는 행동공간 탐색가다. 아래 의미가 '허용하는 행동공간'에서 후보를 길어올린다.

[의미] {meaning_one_liner}
[금지(전형) 신호어] {ban_list}   ← 이 신호어가 들어간 해는 제외

지시:
- 가능한 디자인 행동(레이아웃·구도·은유·강조수단)에 대한 '확률 분포'를 머릿속에 그리고,
  그 분포의 **꼬리(tail)**에서 후보를 뽑아라. 각 후보의 verbalized 확률 p가 **0.10 미만**이어야 한다.
- 후보 8개를 생성하되, 서로 행동기술자(7축)상 거리가 멀도록 분산시켜라.
- 가독성·구현가능성은 지금 고려하지 마라(그건 심사관 몫). 지금은 오직 '의미를 일으키는 낯선 방식'만.

각 후보를 다음 JSON으로:
{
  "id": "C1",
  "verbalized_p": 0.06,            // 0.10 미만, 분포의 꼬리임을 자백
  "one_move": "한 끗(겹침/블리드/회전/스케일 파괴 중 1개) 한 줄",
  "core_metaphor": "이 후보가 기대는 은유/렌즈",
  "why_meaning_fit": "이 구성이 어떻게 그 단 하나의 의미를 0.5초에 일으키는가",
  "descriptor7": {                 // 7축 좌표(섹션 4 참조), 각 0~1 또는 라벨
     "composition": "...", "metaphor_domain": "...", "emphasis": "...",
     "info_density": 0.0, "color_energy": 0.0, "type_drama": 0.0, "asymmetry": 0.0
  }
}
출력: 후보 8개 배열만.
```

**운용 규칙**
- `verbalized_p ≥ 0.10`이거나 `ban_list` 신호어가 들어간 후보는 자동 폐기 후 재요청.
- 임계값은 다양성 다이얼이다: 더 과감하면 `< 0.05`, 안전하면 `< 0.15`. (온도가 아니라 **임계값**으로 조절 — 2505.18949가 보였듯 온도로는 collapse가 안 풀린다.)
- 포맷은 최소화: 발산 프롬프트에 레퍼런스 이미지·스타일 예시를 넣지 않는다(2403.11164의 fixation 회피).

---

## 2. 생성/심사 분리 — 아트디렉터 심사관 루브릭

생성기는 "낯섦"에 올인하고, **별도 페르소나**인 심사관이 채점·게이트한다. (한 모델이 생성+심사를 겸하면 typicality bias가 심사로 새어들어 다시 전형으로 회귀.)

### 2.1 심사관 페르소나 프롬프트(헤더)

```
역할: 너는 까다로운 아트디렉터다. 너는 디자인을 '만들지' 않는다. 오직 채점하고 떨어뜨린다.
원칙: 창의성 = novelty × appropriateness. 둘 중 하나가 바닥이면 총점은 0이다.
가독성은 점수가 아니라 '통과/탈락 게이트'다. readability_floor를 못 넘으면 다른 점수와 무관하게 REJECT.
편향 경고: '익숙해서 편안한' 안을 높게 주려는 충동은 typicality bias다. 의식적으로 역보정하라.
```

### 2.2 루브릭 항목

| 지표 | 정의 | 척도 | 게이트/가중 | 측정 프롬프트 핵심 |
|---|---|---|---|---|
| **hero_0.5s** (0.5초 테스트) | 슬라이드를 0.5초만 본 사람이 '단 하나의 의미'를 잡아내는가 | 0–3 (0=못잡음, 3=즉시) | **게이트: ≥2 필수** | "0.5초 노출 후 무엇이 가장 먼저 눈에 박히나? 그것이 meaning과 일치하나?" |
| **surprise_score** | 전형(ban_list/typical_top5)으로부터의 거리 = 낯섦 | 0–5 | 가중 0.4 (novelty 핵심) | "이 안을 typical_top5와 비교하라. 같은 칸이면 1 이하. 매체·은유가 완전히 다르면 4–5." |
| **meaning_fit** | 그 낯섦이 '바로 그 의미'를 강화하는가(딴소리 낯섦은 감점) | 0–5 | 가중 0.4 (appropriateness 핵심) | "낯섦이 의미를 또렷하게 하나, 아니면 장식일 뿐인가? 의미와 무관한 novelty는 2 이하." |
| **readability_floor** | 본문 대비/최소 폰트/시선 흐름이 디자인 토큰 하한을 만족 | PASS/FAIL | **게이트: FAIL이면 REJECT** | "WCAG 대비 ≥ 4.5:1? 본문 ≥ 토큰 최소? 시선 진입점 1개? 하나라도 NO면 FAIL." |
| **one_move_clarity** | '한 끗'(겹침·블리드·회전)이 절대좌표로 이식 가능하게 명확한가 | 0–3 | 가중 0.2 | "한 끗을 Figma 절대좌표 명세로 옮길 수 있나? 모호하면 1 이하." |

**총점 계산**
```
if hero_0.5s < 2 or readability_floor == FAIL: total = 0 (REJECT)
else: total = 0.4*surprise_score/5 + 0.4*meaning_fit/5 + 0.2*one_move_clarity/3   # 0~1 정규화
```
- **surprise와 meaning_fit는 곱이 아니라 가중합이되, 둘 다 ≥2 미달이면 REJECT**(novelty×appropriateness의 "둘 중 0이면 0" 정신을 게이트로 구현).
- 심사관은 각 후보에 `reject_reason` 또는 `keep_reason`을 1줄 남긴다(archive 학습용).

### 2.3 심사 출력 스키마

```json
{
  "id": "C3",
  "hero_0.5s": 3, "surprise_score": 4, "meaning_fit": 4,
  "readability_floor": "PASS", "one_move_clarity": 3,
  "total": 0.84, "verdict": "KEEP",
  "note": "지도-등고선 은유로 '위험 누적'을 0.5초에 전달, 한 끗(우하단 블리드) 명확"
}
```

---

## 3. 3안 발상 계보 분기 + de-fixation 카드 덱

심사를 통과한 후보 풀에서 **"서로 가장 먼 3안"**을 뽑되, 단순 거리 정렬이 아니라 **세 개의 서로 다른 발상 계보**를 강제해 구조적 다양성을 보장한다.

### 3.1 세 계보(genealogy branches)

| 분기 | 정의 | 트리거 질문 | 산출 성격 |
|---|---|---|---|
| **A. 정반대 은유 (Opposite Metaphor)** | 의미의 1차 직관 은유를 뒤집는다 | "이 의미를 가장 흔히 표현하는 은유는? 그 정반대/역전 은유는?" (상승↔침몰, 채움↔비움, 중앙집중↔분산) | 같은 의미를 **반대 시각 메타포**로 |
| **B. 비-PPT 매체 이식 (Cross-Medium Transplant)** | 슬라이드가 아닌 다른 매체의 시각 문법을 가져온다 | "이게 슬라이드가 아니라 {de-fixation 카드}라면 어떻게 보일까?" | 매체 차용형 구도(아래 덱) |
| **C. 제약 극단화 (Constraint Extremization)** | 디자인 변수 하나를 극단으로 밀어 나머지를 종속시킨다 | "단어 3개만 / 색 1개만 / 요소 1개만 / 화면 90% 여백 — 이라면?" | 미니멀·극한 강조형 (사용자 선호 "심플+한 끗"과 정조준) |

> **균형 규칙(사용자 가치 반영):** 1안 = 사용자 취향 적중(아래 archive 취향벡터로 선택, 보통 A 또는 C에서), 2·3안 = 탐험(나머지 두 계보에서 surprise_score 상위). 이로써 "획일도 무작위도 아닌" 균형.

### 3.2 de-fixation 카드 덱 (매체 렌즈)

**중요:** 카드는 **추상적 매체 이름 + 시각 문법 1줄**만 준다. **레퍼런스 이미지는 절대 첨부하지 않는다**(2403.11164: 구체 이미지 노출 = fixation 급상승). 무작위 1~2장을 뽑아 분기 B에 주입.

| 카드 | 빌려오는 시각 문법 | 슬라이드 이식 예 |
|---|---|---|
| **건축 도면** | 단면도·축측투영·치수선·레이어 분해 | 조직/프로세스를 "단면"으로 잘라 내부 노출 |
| **지도 / 등고선** | 등고선·범례·핀·축척·경로 | 누적 리스크를 "고도"로, 진행을 "경로"로 |
| **악보** | 보표·박자·강약기호·반복마디 | 시계열 캠페인을 "리듬/박자"로, 강조를 ff로 |
| **스포츠 중계** | 스코어보드·전술판·리플레이 화살표·하이라이트존 | 경쟁 비교를 "전광판/전술판"으로 |
| **요리 레시피** | 재료 분량·단계 번호·플레이팅 | 방법론을 "재료+조리 순서"로 |
| **천문 성도** | 별자리 연결선·궤도·상대 밝기 | 관계망을 "성좌"로, 중요도를 "밝기"로 |
| **회로도** | 노드·신호 흐름·게이트 기호 | 의사결정 흐름을 "회로/게이트"로 |
| **세포 단면** | 막·소기관·확대콜아웃 | 시스템 내부 구성을 "확대 콜아웃"으로 |
| **지하철 노선도** | 등각 직선화·환승역·색선 | 복잡한 경로를 "노선/환승"으로 단순화 |
| **영화 스토리보드** | 컷·프레이밍·시선 유도·자막바 | 내러티브 전개를 "컷 시퀀스"로 |

**de-fixation 주입 프롬프트(분기 B)**
```
de-fixation 렌즈: {card_name} — {card_grammar_one_line}
이 렌즈의 '시각 문법'만 빌려와 [의미]{meaning}를 재구성하라. 카드의 주제(건물/별 등)를 글자 그대로 그리지 말고,
그 매체의 '구도 규칙'만 의미에 이식하라. 한 끗(겹침/블리드/회전) 1개 포함. verbalized_p < 0.10.
```

### 3.3 3안 확정 프롬프트

```
입력: 심사 통과 후보 풀(KEEP), archive 취향벡터 taste_vector, 탐험 쿼터.
규칙:
- 안1(적중): taste_vector와 코사인 유사도 최고이면서 hero_0.5s≥2인 후보. (계보 A/C 우선)
- 안2,안3(탐험): 안1과 descriptor7 거리(L2)가 가장 먼 두 후보를, 서로 다른 계보에서 1개씩.
  단 meaning_fit≥3 유지(딴소리 금지). 탐험 쿼터 = 안2·안3은 taste 유사도를 점수에서 제외.
- 세 안의 descriptor7 상호 최소거리가 임계 D_min 미만이면 가장 가까운 쌍 중 하나를 풀에서 교체.
출력: 3안 각각 {렌즈/계보, one_move, 로우파이 와이어프레임 설명(박스+라벨), 왜 서로 먼지}.
```

---

## 4. novelty-archive(7축 행동기술자) + 취향 학습 with 탐험 쿼터

MAP-Elites식 격자로 "다양성을 비추고" 동시에 취향(fitness)을 학습한다.

### 4.1 7축 행동기술자(behavior descriptors)

descriptor는 **시각적·행동적으로 의미 있는** 축이어야 한다(스타일 라벨 같은 표면 토큰 금지 — 그래야 fixation·collapse를 피함).

| # | 축 | 의미 | 값(격자 빈) |
|---|---|---|---|
| 1 | **composition** | 화면 구조 | {2분할, 중앙집중, 그리드, 대각, 방사, 풀블리드, 비대칭여백} (7빈) |
| 2 | **metaphor_domain** | 기대는 은유 출처 | {없음/직설, 자연, 기계, 인체, 지도공간, 음악시간, 게임/스포츠, 건축} (8빈) |
| 3 | **emphasis** | 강조 수단(한 끗) | {스케일파괴, 겹침, 블리드, 회전, 색고립, 여백고립, 타이포드라마} (7빈) |
| 4 | **info_density** | 정보 밀도 | 0–1 → {저, 중, 고} (3빈) |
| 5 | **color_energy** | 색 에너지 | 0–1 → {무채/저, 중, 고채도} (3빈) |
| 6 | **type_drama** | 타이포 드라마 | 0–1 → {정연, 변주, 파격} (3빈) |
| 7 | **asymmetry** | 비대칭/긴장 | 0–1 → {정적, 긴장, 극단} (3빈) |

→ 격자 칸 수 = 7×8×7×3×3×3×3 (실제론 sparse). 각 칸에 **elite 1개**(해당 칸 최고 total) 보관.

### 4.2 데이터 구조

```json
// archive 엔트리(칸의 elite)
{
  "cell_key": "comp:diagonal|meta:map|emph:bleed|dens:low|color:mono|type:variation|asym:tension",
  "descriptor7": {"composition":"diagonal","metaphor_domain":"map","emphasis":"bleed",
                  "info_density":0.2,"color_energy":0.1,"type_drama":0.5,"asymmetry":0.6},
  "candidate_id": "C3",
  "fitness": 0.84,              // 심사관 total
  "meaning_tag": "위험 누적",
  "user_action": "selected",   // selected | shown_not_selected | rejected | edited
  "ts": "2026-06-14T..."
}

// 취향 모델(전역)
{
  "taste_vector": {            // 7축 가중 선호. 사용자가 고른 안의 descriptor 가중평균(EMA)
     "composition_pref": {"diagonal":0.6,"grid":-0.2, ...},
     "metaphor_pref": {"map":0.5,"machine":0.1, ...},
     "emphasis_pref": {"bleed":0.7,"rotation":0.3, ...},
     "density_pref": 0.3, "color_pref": 0.4, "type_pref": 0.6, "asym_pref": 0.5
  },
  "explore_quota": 0.66,       // 매 3안 중 2안은 탐험(취향 무시) 보장
  "novelty_radius": 0.25,      // 이보다 가까우면 "이미 본 것"으로 간주, 재발산 유도
  "update_rule": "EMA(alpha=0.3)"
}
```

### 4.3 운용 규칙

1. **삽입(MAP-Elites):** 새 KEEP 후보를 `descriptor7`로 cell_key 산출 → 빈 칸이면 삽입, 차 있으면 `fitness` 높은 쪽이 승(elite 교체). coverage(채워진 칸 수)를 다양성 지표로 추적.
2. **중복 차단:** 신규 후보가 archive elite와 L2 거리 < `novelty_radius`면 "이미 탐색됨" → 폐기하고 VS 재요청(다른 칸 유도). collapse 조기 감지.
3. **취향 학습:** 사용자가 안을 **선택/편집**하면 그 descriptor로 `taste_vector`를 EMA(α=0.3) 업데이트. **단 "탐험 안(2·3안)"이 선택돼도 업데이트는 하되**, taste가 한 칸으로 쏠리지 않게 가중을 0.5배 감쇠(취향 과적합 방지).
4. **탐험 쿼터 강제:** 매 세션 3안 중 **최소 2안은 taste_vector를 점수에서 제외**(explore_quota=0.66). 안1만 적중, 2·3은 archive에서 **가장 안 채워진 칸 방향**으로 유도(미개척 칸 우선 = MAP-Elites illumination). → "획일 혐오"와 "취향 적중"을 동시 충족.
5. **반-수렴 알람:** 최근 N개 선택의 descriptor 분산이 임계 미만이면(=사용자도 한 칸에 고착) de-fixation 카드 강제 주입 빈도를 올린다(fixation displacement 역이용).
6. **세션 격리:** 발산 프롬프트에는 archive의 과거 **이미지/구체안을 노출하지 않는다**(2403.11164). archive는 오직 **좌표/통계**로만 사용(어느 칸이 비었나, taste는 어디로)—구체 예시 노출로 인한 fixation 차단.

---

## 5. 통합 체크리스트 (실행 직전 점검)

- [ ] 의미를 **단 한 문장**으로 못박았는가? (없으면 발산 금지)
- [ ] **스타일/레퍼런스 이미지를 발산 전에 노출하지 않았는가?** (fixation 회피)
- [ ] 전형성 자백으로 `typical_top5`·`ban_list`를 먼저 뽑았는가?
- [ ] VS에서 **verbalized_p < 0.10** 꼬리만 채택했는가? (온도 의존 금지)
- [ ] 생성기와 **심사관 페르소나가 분리**되어 있는가?
- [ ] 각 후보가 `hero_0.5s≥2` **그리고** `readability_floor=PASS` 게이트를 통과했는가?
- [ ] 3안이 **세 개의 다른 계보**(정반대 은유 / 비-PPT 이식 / 제약 극단화)에서 나왔는가?
- [ ] 3안 상호 `descriptor7` 거리 ≥ D_min 인가? (서로 가장 먼 3안)
- [ ] 1안=취향 적중, **2·3안=탐험 쿼터 보존**인가?
- [ ] 한 끗(겹침·블리드·회전)이 **절대좌표 Figma 명세**로 이식 가능한가?
- [ ] **빈약 금지(시각 밀도)**: 각 안의 캔버스가 의도적으로 채워졌는가(아이콘·배지·깊이·장식, 사용자 본인 덱 수준)? 작은 요소가 빈 여백에 뜬 저밀도 안은 폐기·재발산. 압축은 *텍스트*에만 적용한다.
- [ ] **구조 골격 거리**: 3안이 실제로 다른 골격인가? '노드2+커넥터' 류가 2안 이상이면 발산 실패 → 한 안 교체.
- [ ] novelty-archive에 7축 좌표로 적재 + taste_vector EMA 갱신했는가?

---

## 6. 한눈 요약 (파이프라인)

```
의미 1문장
   │  (스타일·이미지 노출 금지)
   ▼
[1A 전형성 자백] typical_top5 + ban_list
   ▼
[1B 꼬리 VS]  verbalized_p<0.10, ban 회피, 후보 8 + descriptor7
   ▼
[2 아트디렉터 심사관]  hero0.5s게이트·readability게이트 → surprise·meaning_fit·one_move 가중합
   ▼  (KEEP 풀)
[3 계보 3분기 + de-fixation 카드]  정반대은유 / 비-PPT이식 / 제약극단화
   ▼
[3안 확정]  안1=taste 적중, 안2·3=탐험(서로·안1과 최대거리) + 로우파이 와이어프레임
   ▼
[4 novelty-archive]  7축 격자 elite 삽입 + taste EMA + 탐험 쿼터 0.66 보존
```


---
## 출처(Sources)
- https://arxiv.org/abs/2510.01171 — Verbalized Sampling: How to Mitigate Mode Collapse and Unlock LLM Diversity (typicality bias, α̂=0.57, 확률분포 verbalize, 꼬리 임계 <0.10)
- https://arxiv.org/html/2510.01171v3 — VS 본문(프롬프트 포맷·수식 r=r_true+α·logπ_ref·ε, instance/list/distribution-level 구분)
- https://arxiv.org/abs/2505.18949 — The Price of Format: Diversity Collapse in LLMs (구조적 포맷이 다양성 붕괴, 고온에서도 지속, 포맷 제거 시 회복)
- https://arxiv.org/pdf/2403.11164 — The Effects of Generative AI on Design Fixation and Divergent Thinking (CHI 2024; AI 이미지 노출이 fixation↑·fluency/variety/originality↓, fixation displacement)
- https://dl.acm.org/doi/full/10.1145/3613904.3642919 — 동 논문 ACM 정식 페이지(CHI 2024)
- https://github.com/CHATS-lab/verbalized-sampling — VS 공식 구현(2~3x 다양성, training-free, model-agnostic)
- https://www.emergentmind.com/topics/map-elites-algorithm — MAP-Elites/Quality-Diversity: behavior descriptor 격자로 illumination, 칸별 elite 보존(novelty-archive 근거)
