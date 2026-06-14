---
name: ppt-layout
description: >-
  Use this skill to design slide information layouts the meaning-first way — invoked by ppt-design-director, or
  directly for layout-only requests (슬라이드 레이아웃, 정보 배치, 와이어프레임, layout, wireframe, "이 내용 어떻게 배치",
  "레이아웃 3안"). Confirm the slide's meaning (Meaning-Brief) FIRST, then diverge into 3 creative-but-readable layout
  drafts as HTML 와이어프레임 + Figma 빌드명세. Do NOT freehand a layout or fall back to 제목+불릿·균등 카드 3분할 —
  run this skill's meaning gate + divergence engine, keep readability, emphasize one 한 끗 strongly.
---

# PPT 레이아웃 — 의미 우선 발산 엔진

진부하고 획일적인 슬라이드("제목+불릿", "회색 카드 3분할")를 거부한다. 그러나 무작위 기괴함도 거부한다. **슬라이드의 의미에서 형태가 자라나게** 하고, 그 위에서 발산한다.

> **⚠️ 빈약 금지 (시각 밀도·완성도 게이트):** 압축은 *텍스트·메시지*에만 적용한다. **시각적 밀도·디테일·완성도는 절대 낮추지 않는다.** 캔버스를 의도적으로 채운다 — 아이콘·배지·칩·고스트 숫자·깊이(그림자/그라데)·장식 그래픽·보조 구조로(사용자 본인 덱 수준). 작은 요소 2~3개가 거대한 빈 컨테이너에 떠 있으면 = **빈약·미완성 → 폐기 후 채워서 재발산.** 여백을 '주인공'으로 쓸 때조차 *의도적으로 구성된* 여백이어야 한다(요소를 줄여 생긴 빈 공간 ≠ 디자인된 여백). 모토: **"심플하되 고밀도·완성도."**

## 1. 의미 게이트 (먼저, 항상)

레이아웃을 그리기 **전에** Meaning-Brief를 확정한다. 비면 진행 금지.

```json
{
  "message_type": "대조 | 급변·임팩트 | 분해·구성 | 1:다분기 | 시간·인과 | 위계·순위 | 매트릭스 | 단일선언 | 데이터표(정적허용) | 프로세스루프",
  "the_one_thing": "단 하나의 인지적 사건",
  "tension": "무엇 vs 무엇",
  "hero_element": "0.5초에 닿을 단 하나",
  "image_schema": "container | path | force | link | scale | center-periphery",
  "directionality": "none | temporal | magnitude",
  "rhythm_role": "빌드업 | 임팩트 | 숨고르기"
}
```

## 2. 의미 → 형태 매핑

`references/semantic-layout-map.md`를 로드한다. `message_type`별로 **허용/강추 공간사상 · 화이트리스트 변형연산 · 블랙리스트(가독성·의미 파괴) · 강조 후크**가 정의돼 있다. 후보 레이아웃은 반드시 이 표의 허용 범위 안에서만 고른다.

예: `시간·인과`는 단방향 경사축·점증을 강추하고 대칭배치·축역전·균등칼럼을 **금지**. `대조`는 비대칭 분할을 강추하고 3분할 균등카드를 금지.

## 3. 아키타입은 '출발점'

`references/layout-archetypes.md`(52선)에서 `적합(의미)`이 `message_type`과 맞는 후보를 가져온다. **절대 그대로 쓰지 말 것.** 반드시:
- 각 항목의 `한 끗` 변형을 적용하거나,
- 변형 연산(분해·비율극단화·축회전·요소과장·네거티브스페이스반전)을 의미 화이트리스트 내에서 적용하거나,
- 둘 이상을 합성/해체/재조합한다.

## 4. 3안 발산

`../ppt-design-director/references/divergence-mechanics.md`의 절차를 따른다.

**(a) Verbalized Sampling** — 바로 3안을 그리지 말고, 먼저 "이 슬라이드의 가능한 시각 해법 분포"를 5~7개 나열하고 각 **전형성(0~1)**을 스스로 매긴다. 전형성 상위 30%는 금지 후보로 빼고, 꼬리(전형성 0.05~0.2)에서 가독성·의미적합을 통과하는 것 중 **행동공간에서 서로 가장 먼 3개**를 고른다.

**(b) 계보 분기**(스타일 3종 아님):
- **안 A** — 의미의 *정반대 은유*에서 연역, 또는 요소 1개 극단 과장(scale-break)
- **안 B** — *비-PPT 매체*(영화 타이틀 시퀀스·잡지 표지·지도·악보·스포츠 중계 그래픽)의 시각문법 1회 강제 이식 (de-fixation 카드)
- **안 C** — 제약 1개 극단화(예: 여백 70%만으로 위계 전달), 또는 네거티브 스페이스를 주인공으로

**(c) 균형** — 안 A는 사용자 taste 적중(아카이브 학습), 안 B·C는 컴포트존 밖 탐험.

## 5. 행동좌표 기록 (동질화 방어)

각 안의 7축 좌표를 기록한다: `{그리드규칙성, 타이포대비율, 여백점유율, 비대칭모멘트, 강조채널수, 정보밀도, 시그니처일탈도}`. `./.ppt-design/novelty_archive.jsonl`의 기존 좌표와 **최소 행동거리**를 확보(너무 닮으면 재생성). 상세는 divergence-mechanics.md.

## 6. 자기 심사 (출력 전)

- `readability_floor`: fail이면 폐기.
- **빈약/완성도**: 캔버스가 의도적으로 채워졌는가? 작은 요소가 빈 여백에 떠 있으면 = 빈약 → 채워서 재발산. 아이콘·배지·칩·깊이·장식 등 시각 디테일이 본인 덱 수준인가? 평면·저밀도면 보강.
- `the_one_thing`이 2개 이상 → 경고(분산). `강조비 < 4:1` → 경고.
- message_type과 구조 불일치(예: 대조인데 대칭) → 경고.
- 3안이 서로 충분히 먼가(행동거리) → 가까우면 1개 재생성. 특히 **'노드 2개 + 커넥터' 류 골격이 2안 이상 반복**되면 한 안을 다른 구조로 교체.

## 7. 출력 형식 (안마다 기본 블록)

1. **HTML/SVG 미리보기** — 실제 비율·색·여백·강조를 보이는, **의도적으로 꽉 채운** 시안(빈약 금지). 디자인 시스템 토큰(색·타입·간격) 사용.
2. **ASSET_SPEC** — 아이콘/도형은 SVG(편집 가능 벡터, 텍스트 절대 포함 금지), 사진/일러스트는 `ppt-image-prompt`로 **GPT Image 프롬프트** 생성.
3. **DESIGN_TOKENS** — 이 안에서 쓴 토큰 표.
4. **why_this_shape** — 의미→형태 정당화 한 줄.

> **FIGMA_BUILD 명세는 기본 출력에서 제외**한다(사용자 요청). 사용자가 "Figma 빌드명세 줘"라고 **명시 요청할 때만** `references/figma-build-spec.md` 스키마(레이어 트리·Auto Layout/절대좌표·토큰 바인딩, 겹침·블리드·회전 노드는 `position:ABSOLUTE`+`bleed` 표기)로 제공한다.

## 8. 안티-동질화 & 빈약 체크
- 3안 중 **겹침/블리드 없이 100% Auto Layout으로만 구성된 안이 2개를 넘으면** "평범 회귀"로 보고 한 안을 더 과감하게 재발산한다.
- 3안 중 **저밀도·빈약(작은 요소가 빈 여백에 뜬)** 안이 1개라도 있으면 폐기하고 채워서 재발산한다.
- 3안의 **구조 골격이 서로 충분히 달라야** 한다 — 2안 이상이 같은 골격(예: 노드 2개+커넥터)이면 발산 실패로 보고 한 안 교체.

## 참고 자료
- `references/semantic-layout-map.md` — 의미→형태 사전(심장)
- `references/layout-archetypes.md` — 52선 (출발점)
- `references/figma-build-spec.md` — Figma 이식 명세
- `../ppt-design-director/references/divergence-mechanics.md` — 발산·심사 메커니즘
