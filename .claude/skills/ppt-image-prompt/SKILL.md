---
name: ppt-image-prompt
description: >-
  Use this skill for ANY slide image/icon prompt — invoked by ppt-design-director, or directly (이미지 프롬프트,
  아이콘 프롬프트, GPT Image/지피티 이미지/DALL·E, 비주얼, 일러스트, "이 슬라이드에 어울리는 이미지"). Produce GPT Image (gpt-image) prompts that
  reinforce the slide message and keep ONE consistent style across the whole deck via a fixed style-token block
  (해결: 매번 그림 스타일이 달라지는 문제). 아이콘은 SVG 친화 프롬프트, 사진·일러스트는 구도·조명·색까지 지정.
  Do NOT write image prompts freehand — use this skill so the deck style stays consistent.
---

# PPT 이미지·아이콘 프롬프트 (GPT Image)

이미지도 장식이 아니라 **슬라이드의 메시지(the_one_thing)를 강화**해야 한다. 그리고 한 덱 전체가 **한 사람이 디자인한 것처럼 일관**돼야 한다.

## 1. 먼저: 무엇을, 왜
이미지를 만들기 전에 확인: 이 비주얼이 슬라이드의 `the_one_thing`을 어떻게 강화하는가? 단순 채우기용이면 만들지 말 것(여백이 더 강할 수 있음). 역할 구분: **아이콘**(개념 기호) / **사진**(현실감·감정) / **일러스트**(설명·추상) / **배경 텍스처**.

## 2. 스타일 일관성이 1순위

`references/image-prompt-guide.md`의 **스타일 토큰 블록** 전략을 따른다. 덱을 시작할 때 *고정 스타일 명세*(매체·색·조명·질감·관점·테두리·배경 처리)를 한 번 정의하고, 모든 프롬프트에 **그 블록을 그대로 붙인다**. 이것이 "매번 다른 그림" 문제의 핵심 해법.

- 아이콘 세트: 동일 stroke·코너·그리드·관점·채움 규칙을 토큰으로 고정.
- 사진/일러스트: 동일 색팔레트·조명·앵글·후처리(필름/그레인 등)를 고정.
- 배경 투명/여백 규칙(아이콘은 transparent 또는 단색 배경) 명시.

## 3. 프롬프트 구조 (GPT Image)

`references/image-prompt-guide.md`의 라벨 세그먼트 골격을 쓴다 — OpenAI 쿡북 권장 순서:
**USE(용도/의미) → MEDIUM/STYLE(+SSB) → SUBJECT → COMPOSITION → LIGHT/MOOD → COLOR(HEX) → BACKGROUND → CONSTRAINTS(no…) → OUTPUT(size/quality/bg)**. 한 문단보다 라벨 세그먼트가 안정적("structure beats cleverness"). USE·CONSTRAINTS·OUTPUT은 항상 명시, SUBJECT~COLOR는 의미에 따라 발산.

**GPT Image 특이점(반드시 반영):**
- **텍스트:** 기본은 이미지에 글자 금지(텍스트는 Figma에서). *의도적으로* 넣을 땐 GPT Image가 정확히 렌더하므로 `"문구"`를 따옴표로 + 위치·서체 지정 + `render verbatim, no extra/duplicate text`, 작은 글자는 `quality=high`.
- **레퍼런스로 일관성:** 입력 이미지를 줄 땐 인덱스 라벨(`Image 1: 피사체 / Image 2: 스타일 레퍼런스`) + "무엇을 전이하고 무엇을 불변으로 둘지" 명시.
- **사이즈:** 16:9 = `1536x1024`, 세로 = `1024x1536`, 정사각 = `1024x1024`, 고밀도·텍스트는 `2560x1440`+`quality=high`.

## 4. 디자인 시스템과 정렬
색은 디자인 시스템의 색 역할(accent/neutral)과 맞춘다. 강조 이미지는 슬라이드 강조 1개 규칙과 충돌하지 않게(이미지가 hero면 텍스트는 절제).

## 5. 출력
- 각 이미지마다: 최종 프롬프트(복붙용) + 한 줄 의도 + 사이즈(16:9 → `1536x1024`) + (아이콘이면) SVG 대체 가능 여부.
- 같은 덱의 후속 이미지는 **SSB(스타일 토큰 블록)를 글자 그대로 재사용**하고, 확정 1안을 **레퍼런스 이미지로 인덱싱**해 "스타일 동일·피사체만 변경"으로 전개한다(SSB를 프로젝트 메모에 기록).

## 참고 자료
- `references/image-prompt-guide.md` — 프롬프트 구조·스타일 일관성 전략·템플릿
