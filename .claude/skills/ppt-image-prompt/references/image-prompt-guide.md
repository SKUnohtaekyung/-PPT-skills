# PPT용 이미지·아이콘 프롬프트 작성법 (GPT Image)

> 이 모듈은 "PPT 제작을 돕는 디자인 비서" 스킬 묶음의 이미지프롬프트 서브스킬용 레퍼런스다. 도구는 **GPT Image (gpt-image · ChatGPT/API)**, 산출물은 **슬라이드에 얹는 이미지/아이콘**, 분야는 범용이다.
> 핵심 철학: **이미지는 장식이 아니라 슬라이드의 "단 하나의 인지적 사건(meaning)"을 강화하는 증거다.** 스타일을 먼저 고르지 않는다. 의미를 먼저 읽고, 그 의미가 허용하는 시각적 행동공간에서 발산한 뒤, **스타일 일관성은 토큰으로 못박는다.**

---

## 0. 이 문서를 쓰는 순서 (TL;DR)

1. **의미 추출** → 이 이미지가 청중 머릿속에 일으켜야 할 단 하나의 변화는?
2. **미디엄 결정** → 사진 / 일러스트 / 아이콘·픽토그램 중 무엇이 그 의미를 가장 정직하게 전달하나?
3. **스타일 명세 블록(SSB) 확정 또는 재사용** → 덱당 1개. 모든 이미지가 이 블록을 그대로 상속한다.
4. **프롬프트 7요소 순서로 조립** → 의미→미디엄→피사체→구도→조명→색→배경/여백→제약(네거티브).
5. **출력 사양 박기** → 사이즈·배경 투명도·품질·파일포맷.
6. **검수 체크리스트** 통과 → 슬라이드에 배치.

---

## 1. 왜 이렇게 하는가 (근거)

- **Mode collapse는 온도로 못 고친다.** 정렬(post-training)이 만든 "전형성 편향(typicality bias)" 때문에 모델은 익숙한 답으로 쏠린다. 해법은 온도가 아니라 **여러 후보를 분포로 명시 요청**(Verbalized Sampling)하는 것. → 이미지도 "안전한 한 장"이 아니라 **의미가 허용하는 서로 먼 3안**을 길어올린다. (Zhang et al., 2025, arXiv:2510.01171)
- **예시 노출은 다양성을 줄인다(design fixation).** AI 이미지 생성을 ideation에 쓴 집단은 아이디어 수·다양성·독창성이 모두 낮았다(N=60). 즉 **"이런 느낌으로" 레퍼런스 이미지를 먼저 던지면 거기에 고착**된다. → 발산 단계에서는 스타일 예시를 보여주지 말고 **의미·제약만** 준다. 일관성이 필요한 수렴 단계에서만 앵커를 쓴다. (Wadinambiarachchi et al., CHI 2024, 10.1145/3613904.3642919)
- **창의성 = novelty × appropriateness.** 새롭기만 하면 노이즈, 적절하기만 하면 클리셰. 두 축을 동시에 만족시키는 게 목표다. 가독성·일관성은 **마지노선(appropriateness)**, 한 끗·발산은 **novelty** 축이다.

**운영 결론:** 발산은 의미에서 출발해 풀로(품질 우선), 일관성은 토큰으로 강제, 레퍼런스 이미지는 "고착 위험"으로 취급해 수렴 단계에서만 의도적으로 사용.

---

## 2. 프롬프트 필수 구성요소와 순서 (7+2)

OpenAI 공식 가이드의 권장 골격은 **"배경/장면 → 피사체 → 핵심 디테일 → 제약"**, 그리고 **용도(use case)를 명시해 모델의 '모드'와 폴리시 수준을 잡는 것**이다. 여기에 PPT 맥락(의미·미디엄·여백·출력사양)을 더해 다음 순서로 고정한다.

| # | 요소 | 무엇을 쓰나 | PPT용 예시 구절 |
|---|------|-------------|-----------------|
| 0 | **용도/의미** | 무슨 슬라이드의 무슨 메시지를 위한 이미지인가 | `Hero image for a slide whose single message is "our onboarding is effortless"` |
| 1 | **미디엄/스타일** | 사진 vs 일러스트 vs 아이콘 + 스타일 명세 블록(SSB) | `flat vector illustration, 2px uniform stroke, no gradients` |
| 2 | **피사체** | 주체와 동작/상태 (의미의 시각적 번역) | `a single open door letting warm light into a dim room` |
| 3 | **구도/프레이밍** | 시점·앵글·배치·여백·블리드 의도 | `centered subject, off-center to the right third, generous negative space on the left for a headline` |
| 4 | **조명/분위기** | 광원·방향·콘트라스트·무드 | `soft directional light from the left, calm and optimistic` |
| 5 | **색/팔레트** | 브랜드 컬러 토큰 (HEX 또는 명명) | `palette limited to deep navy #0B1F3A, warm amber #F2A65A, off-white #F7F5F0` |
| 6 | **배경/여백** | 단색/투명/그러데이션 + 패딩 규칙 | `plain off-white background, centered with generous padding` |
| 7 | **제약(네거티브)** | 빼야 할 것·고정해야 할 것 | `no text, no watermark, no logos, no busy background, no drop shadow` |
| 8 | **출력사양** | 사이즈·배경투명·품질·포맷 | `size 1536x1024, high quality, PNG` |

**형식은 자유롭다.** OpenAI는 자연문 문단, JSON 유사 구조, 라벨 세그먼트, 태그 나열 모두 작동한다고 명시. 복잡할수록 **한 문단보다 라벨 세그먼트/줄바꿈**이 안정적이다("structure beats cleverness"). 자유도를 높이되 만족도를 지키는 방법 = **0·1·6·7·8은 항상 명시, 2~5는 의미에 따라 발산.**

### 라벨 세그먼트 골격(복붙용)
```
USE: [무슨 슬라이드의 무슨 메시지]
MEDIUM/STYLE: [사진|일러스트|아이콘 + SSB 전체]
SUBJECT: [피사체 + 동작/상태]
COMPOSITION: [시점/배치/여백/블리드]
LIGHT/MOOD: [광원/콘트라스트/무드]
COLOR: [HEX 팔레트 토큰]
BACKGROUND: [단색|투명|그러데이션 + 패딩]
CONSTRAINTS: [no ...; keep ...]
OUTPUT: [size / quality / format / background]
```

---

## 3. 핵심: 한 덱 안에서 "매번 스타일이 달라지는 문제" 해결

문제의 원인은 두 가지다. (a) 매 프롬프트마다 스타일 묘사가 미세하게 달라짐(드리프트), (b) 모델 자체가 호출마다 전형성으로 쏠림. 아래 5개 레버를 **함께** 쓴다.

### 3.1 레버 ① 스타일 명세 블록(Style Spec Block, SSB) — 가장 중요
**덱당 단 하나**의 SSB를 정의하고, 모든 이미지 프롬프트의 `MEDIUM/STYLE` 칸에 **글자 그대로 복사**한다. 매번 새로 묘사하지 않는다(드리프트 차단).

SSB가 못박아야 할 8축:
1. 미디엄 (photo / 3D render / flat vector / line icon / watercolor …)
2. 렌더링 디테일 (stroke weight, gradient 유무, grain, texture)
3. 팔레트 (HEX 3~5색, 사용 비율까지: 60/30/10)
4. 조명 규칙 (방향·콘트라스트 고정)
5. 원근/시점 (isometric / front-on / 3/4 view 중 하나로 고정)
6. 모서리/형태 언어 (rounded vs sharp, geometric vs organic)
7. 분위기 형용사 2~3개 (calm, confident, modern …)
8. 금지 목록 (no gradients, no photoreal faces, no stock-photo cliché …)

**SSB 예시 (재사용 단위):**
```
STYLE TOKEN "DECK-A":
flat vector illustration; geometric shapes with 2px uniform outline;
no gradients, no drop shadows; isometric 3/4 view;
palette EXACTLY: navy #12243B (60%), amber #F2A65A (30%), off-white #F7F5F0 (10%);
soft flat lighting, no cast shadows; rounded corners on all forms;
mood: modern, calm, trustworthy.
```
이후 모든 프롬프트는 `MEDIUM/STYLE: use STYLE TOKEN "DECK-A": <위 블록 전체 붙여넣기>`로 시작한다.

### 3.2 레버 ② 앵커 이미지 + 불변 목록(preserve list) 재진술
가장 마음에 드는 첫 이미지를 **앵커**로 확정 → 이후 이미지는 **edit/“same style as the reference, new subject”**로 생성하며, **불변 목록을 매번 다시 적는다**(restate invariants each iteration → 드리프트 감소). OpenAI 공식 권장 패턴.
```
Same visual style, palette, stroke weight, and lighting as the attached reference.
Change ONLY the subject to [새 피사체]. Keep everything else identical.
```
> 주의(고착 vs 일관성): 앵커/레퍼런스는 **수렴 단계 전용**이다. 발산(3안 뽑기) 단계에서 레퍼런스를 넣으면 design fixation으로 다양성이 죽는다. 3안을 먼저 의미만으로 뽑고 → 1안 확정 후 그 1안을 앵커로 나머지 슬라이드에 전개한다.

### 3.3 레버 ③ 시드/재현 전략
- **API:** 동일 `prompt` + 동일 `size`/`quality` + (지원 시) 동일 시드로 변동 최소화. 단, GPT Image는 시드만으로 완전 동일을 보장하지 않으므로 **SSB 텍스트 고정 + edit 기반 전개**가 1차 수단, 시드는 보조.
- **ChatGPT UI:** 한 대화 스레드 안에서 연속 생성하면 직전 이미지 맥락을 이어받아 일관성이 올라간다. "앞 이미지와 동일한 스타일로, 피사체만 X로" 식으로 체이닝.
- **세트 일괄 요청:** 아이콘 세트처럼 균질성이 핵심이면 **한 프롬프트에서 그리드로 한 번에 요청**("a set of 6 icons in one image, same style, evenly spaced on transparent background")해 동일 호출 안에서 스타일을 공유시킨다.

### 3.4 레버 ④ 미디엄 분리 규칙 (사진/일러스트/아이콘 섞지 않기)
한 덱에서 **미디엄을 섞으면 일관성이 즉시 깨진다.** 역할별로 미디엄을 1개씩 배정하고 고정한다.

| 미디엄 | 언제 쓰나 | 핵심 프롬프트 신호 | 배경 |
|--------|-----------|--------------------|------|
| **아이콘/픽토그램** | 개념·항목·단계 표시(불릿 대체) | `single line icon, 2px stroke, minimal, centered, 1:1` | **투명 PNG** 필수 |
| **일러스트** | 추상 개념·은유·히어로 | `flat vector illustration` + SSB | 단색/투명, 여백 확보 |
| **사진** | 실제 제품·인물·현장 증거 | `photorealistic, 35mm, natural light` | 블리드용 풀프레임 또는 누끼 |
| **3D/렌더** | 제품·데이터 오브젝트 강조 | `soft 3D render, studio lighting, matte material` | 단색 그러데이션 |

원칙: **덱 전체에서 아이콘은 아이콘끼리, 일러스트는 일러스트끼리** 같은 SSB로. 히어로(일러스트/사진) 1종 + 아이콘 1종, 최대 2미디엄을 권장.

### 3.5 레버 ⑤ 투명배경·여백(누끼·패딩) 규칙
- **아이콘/로고/오브젝트(슬라이드에 얹는 요소)** → 반드시 투명 또는 단색 + **여유 패딩**. 프롬프트에 `centered, generous padding, crisp silhouette, no halos/fringing`.
- **모델별 투명배경 현실(중요·버전 의존):**
  - `gpt-image-1`: `background: "transparent"` 지원 → 출력은 **PNG 또는 WebP**여야 함. **아이콘/누끼 자산은 이 경로 권장.**
  - `gpt-image-2`: **투명배경 미지원**. 단색 배경으로 생성 후 **다운스트림 배경제거(누끼) 단계** 필요. 프롬프트엔 `plain solid #FFFFFF background, centered product, crisp silhouette`로 분리하기 쉽게.
  - **ChatGPT UI**: "투명 배경 PNG로"라고 요청하면 대체로 투명 PNG를 준다(체커보드 확인).
- **히어로 이미지**: 슬라이드 가장자리까지 채우는 블리드면 **풀프레임 + 한쪽에 카피용 네거티브 스페이스**를 명시(`leave the left third empty for a headline`).

---

## 4. 의미-우선 발산을 이미지에 적용하기

### 4.1 의미 → 시각 번역 (스타일 먼저 고르지 않기)
1. 슬라이드의 **단 하나의 메시지**를 한 문장으로 쓴다. ("전환이 빠르다", "리스크가 누적된다", "선택은 단순하다")
2. 그 의미를 **시각적 은유 후보**로 분기한다. (빠름 = 화살표/잔상/문 열림/단축경로 / …)
3. **전형성 꼬리에서 서로 먼 3안**을 뽑는다(클리셰 1 + 탐험 2). 예: "성장"이면 막대그래프(클리셰)·새싹(중간)·계단 오르는 발자국 클로즈업(탐험).
4. **이 단계에서는 스타일 예시를 넣지 않는다**(fixation 회피). SSB의 미디엄만 상속.

### 4.2 3안 발산 프롬프트(Verbalized Sampling 응용)
한 번에 서로 다른 컨셉을 요청해 mode collapse를 우회:
```
Goal: one image that makes a slide audience instantly feel "[메시지]".
Give me 3 DISTINCT visual concepts that are far apart in idea space
(one conventional, two unexpected but still appropriate),
NOT three variations of the same idea.
For each: one-line concept + a ready-to-render prompt.
All must use STYLE TOKEN "DECK-A". Do not show me example styles to copy.
```
> 이미지 모델은 보통 1장씩 내므로, 위는 **컨셉 발산은 GPT(텍스트)로** 받고 → 고른 컨셉을 **이미지 프롬프트로 렌더**하는 2단 워크플로가 안정적이다.

### 4.3 가독성·한 끗 분리
- **가독성/일관성(마지노선)**: SSB·팔레트·투명배경·여백·텍스트 금지는 **토큰으로 못박음**(이미지에 글자를 넣지 말고 텍스트는 Figma에서). 슬라이드 위 텍스트 대비를 위해 이미지 한쪽을 비우거나 어둡게.
- **한 끗(novelty)**: 겹침·블리드·회전·과감한 크롭·스케일 점프는 **이미지가 아니라 Figma 배치**에서 만든다. 이미지 프롬프트는 "한 끗"을 받쳐줄 **깨끗한 소재**(여백 충분, 누끼 가능, 단순 배경)를 뽑는 데 집중.

---

## 5. 바로 쓰는 프롬프트 템플릿

### 템플릿 A — 히어로/컨셉 일러스트 (슬라이드 풀폭)
```
USE: Hero illustration for a slide whose single message is "[메시지]".
MEDIUM/STYLE: STYLE TOKEN "DECK-A":
  flat vector illustration; 2px uniform outline; no gradients; no drop shadows;
  isometric 3/4 view; palette EXACTLY navy #12243B (60%), amber #F2A65A (30%), off-white #F7F5F0 (10%);
  soft flat lighting; rounded corners; mood modern, calm, trustworthy.
SUBJECT: [의미를 번역한 피사체 + 동작/상태].
COMPOSITION: subject placed on the right third; LEFT third intentionally empty for a headline; clear focal hierarchy.
LIGHT/MOOD: soft even light, optimistic.
COLOR: stay strictly within the palette above.
BACKGROUND: plain off-white #F7F5F0, generous negative space.
CONSTRAINTS: no text, no letters, no watermark, no logos, no stock-photo cliché, no busy background.
OUTPUT: size 1536x1024, high quality, PNG.
```

### 템플릿 B — 아이콘/픽토그램 세트 (불릿 대체, 투명배경)
```
USE: A consistent icon set to replace bullet points on a deck.
MEDIUM/STYLE: line-icon system; single weight 2px stroke; rounded line caps; geometric; minimal;
  monochrome navy #12243B; no fills, no gradients, no shadows.
SUBJECT: a set of 6 icons in ONE image on a transparent background, evenly spaced 2x3 grid:
  1) [개념1]  2) [개념2]  3) [개념3]  4) [개념4]  5) [개념5]  6) [개념6].
COMPOSITION: each icon centered in its cell, equal size, generous padding, crisp silhouette.
CONSTRAINTS: identical stroke weight and visual style across all icons; no text labels; no halos/fringing; no background.
OUTPUT: size 1024x1024, transparent background, PNG, high quality.
# gpt-image-2 사용 시: 투명 미지원 → BACKGROUND를 "plain solid white #FFFFFF"로 바꾸고 생성 후 누끼.
```

### 템플릿 C — 제품/인물 사진 (현장 증거, 누끼 가능)
```
USE: Realistic product photo to serve as visual evidence for "[메시지]".
MEDIUM/STYLE: photorealistic, shot like a real photograph someone could take, 35mm, natural soft light,
  authentic materials, no heavy retouching, no glamorization.
SUBJECT: [제품/인물] in [상황], natural pose.
COMPOSITION: centered product with crisp silhouette OR full-frame scene with empty space on one side for a headline.
LIGHT/MOOD: soft directional daylight; realistic shadows.
COLOR: neutral, true-to-life.
BACKGROUND: plain solid light-gray #EDEDED for easy cutout (or full environment for a bleed image).
CONSTRAINTS: no text, no watermark, no logos/trademarks, no fake brand names; do not over-stylize.
OUTPUT: size 1536x1024, high quality, PNG.
```

### 템플릿 D — 일관성 전개(앵커 → 다음 슬라이드)
```
Same visual style, palette, stroke weight, lighting, and perspective as the attached reference image.
Change ONLY the subject to: [새 피사체].
Keep everything else identical (style, colors, mood, composition logic).
CONSTRAINTS: no text, no watermark. OUTPUT: same size/format as reference.
```

---

## 6. 출력 사양 빠른표 (GPT Image)

| 항목 | 값 | 메모 |
|------|----|------|
| 사이즈 | `1024x1024`(정사각), `1536x1024`(가로/와이드 슬라이드), `1024x1536`(세로) | 양 변 16의 배수, 장단비 ≤ 3:1, 최대변 < 3840px |
| 고해상 | `2560x1440`(권장 신뢰 상한), `3840x2160`(실험적) | 텍스트·정보 밀도 높을수록 high |
| 품질 | `low`(드래프트) / `medium` / `high` / `auto` | 작은 글자·아이콘·세밀 디테일은 medium+ |
| 포맷 | `png`(기본) / `webp` / `jpeg` | 투명 필요 시 png/webp만 |
| 배경 | gpt-image-1: `transparent`/`opaque`/`auto` · gpt-image-2: `opaque`/`auto`(**transparent 미지원**) | 아이콘은 image-1 transparent 또는 누끼 |

---

## 7. 검수 체크리스트 (슬라이드 배치 전)

- [ ] **의미 적중**: 이 이미지가 슬라이드의 단 하나의 메시지를 강화하는가? 장식이 아닌가?
- [ ] **SSB 일치**: 미디엄·스트로크·팔레트·시점이 덱의 STYLE TOKEN과 동일한가?
- [ ] **미디엄 분리**: 같은 역할 자산끼리 미디엄이 통일됐는가(사진/일러스트/아이콘 안 섞임)?
- [ ] **팔레트 준수**: 지정 HEX 밖의 색이 새지 않았는가?
- [ ] **여백/텍스트 공간**: 헤드라인 얹을 네거티브 스페이스가 있는가? 이미지에 글자 안 들어갔는가?
- [ ] **배경 처리**: 아이콘/오브젝트가 투명 또는 깔끔한 누끼 가능 상태인가(헤일로/프린징 없음)?
- [ ] **금지 위반 없음**: 워터마크·가짜 로고·스톡 클리셰·드롭섀도 등 없는가?
- [ ] **3안 발산 여부**: 첫 컷에 안주하지 않고 의미가 허용하는 먼 3안을 봤는가?
- [ ] **고착 회피**: 발산 단계에서 레퍼런스 이미지를 미리 보여주지 않았는가?

---

## 8. 자주 깨지는 지점(안티패턴 → 처방)

| 안티패턴 | 증상 | 처방 |
|----------|------|------|
| 매 프롬프트마다 스타일 새로 묘사 | 슬라이드마다 톤이 달라짐 | **SSB를 글자 그대로 복붙**(레버①) |
| 발산 단계에 레퍼런스 투입 | 다 비슷, 독창성 죽음 | 의미만으로 3안 → 확정 후 앵커(레버②, fixation) |
| 사진+일러스트+아이콘 혼용 | 덱이 산만 | 역할별 미디엄 1개 고정(레버④) |
| 이미지에 텍스트 렌더 | 오탈자·수정 불가·언어 고정 | 텍스트는 **Figma에서**, 이미지엔 `no text` |
| gpt-image-2에 transparent 요청 | 흰배경으로 나옴 | image-1 사용 또는 단색→누끼(레버⑤) |
| 팔레트 미지정 | 호출마다 색 달라짐 | HEX + 사용비율(60/30/10) 명시 |
| 온도/시드로 다양성 해결 시도 | 여전히 쏠림 | **Verbalized Sampling**(분포 명시 요청)으로 컨셉 발산 |

---

## 9. 출처

- OpenAI, "GPT Image Models Prompting Guide" (Cookbook): https://developers.openai.com/cookbook/examples/multimodal/image-gen-models-prompting-guide
- OpenAI, "Image generation" (API Docs, background/format/size/quality 파라미터): https://developers.openai.com/api/docs/guides/image-generation
- i-scoop, "Prompting gpt-image-2 like a pro" (사이즈·일관성·앵커 패턴 정리): https://www.i-scoop.eu/prompting-gpt-image-2-like-a-pro-guide/
- Zhang et al., "Verbalized Sampling: How to Mitigate Mode Collapse and Unlock LLM Diversity," arXiv:2510.01171 (2025): https://arxiv.org/abs/2510.01171
- Wadinambiarachchi, Kelly, Pareek, Zhou, Velloso, "The Effects of Generative AI on Design Fixation and Divergent Thinking," CHI 2024, doi:10.1145/3613904.3642919: https://dl.acm.org/doi/full/10.1145/3613904.3642919
- OpenAI Help Center, "Best practices for prompt engineering": https://help.openai.com/en/articles/6654000-best-practices-for-prompt-engineering-with-the-openai-api

---
## 출처(Sources)
- https://developers.openai.com/cookbook/examples/multimodal/image-gen-models-prompting-guide
- https://developers.openai.com/api/docs/guides/image-generation
- https://www.i-scoop.eu/prompting-gpt-image-2-like-a-pro-guide/
- https://arxiv.org/abs/2510.01171
- https://dl.acm.org/doi/full/10.1145/3613904.3642919
- https://help.openai.com/en/articles/6654000-best-practices-for-prompt-engineering-with-the-openai-api
