# Figma 이식 명세 (Implementability Contract)

> 이 모듈의 목적: HTML 로우파이 미리보기/와이어프레임에서 잡은 '한 끗'(겹침·블리드·회전)을 **Figma Slides에서 실제로 구현 가능한 형태**로 정확히 이식하기 위한 계약(contract). 디자이너의 창의성(겹침/블리드/회전 같은 강조)을 손실 없이 옮기되, Figma Slides의 실제 역량/한계 안에서만 명세를 발행한다. 발행되는 모든 와이어프레임 노드는 이 문서의 스키마와 규칙을 통과해야 한다.

---

## 0. 한눈 요약 (TL;DR)

| 항목 | 결론 | 근거 |
|---|---|---|
| 슬라이드 크기 | **1920×1080 고정, 리사이즈·회전·변형 불가** | Figma SlideNode 문서 |
| 슬라이드 루트 레이아웃 | **Auto Layout 없음** (`layoutMode` 속성 자체가 없음) → 루트는 사실상 `NONE`/절대좌표 | SlideNode 문서 |
| 겹침(overlap) | Auto Layout 프레임 내부에서만: ① 음수 `itemSpacing` + 스택 순서, 또는 ② 자식 `layoutPositioning='ABSOLUTE'` | Figma Forum / layoutPositioning 문서 |
| 블리드(bleed, 1920×1080 밖으로 흘러나감) | **반드시 ABSOLUTE** + `bleed` 표기. 좌표가 0 미만 또는 w/h가 프레임 경계를 넘어감 | layoutPositioning 문서 |
| 회전(rotation) | **반드시 ABSOLUTE** (Auto Layout 흐름 노드는 회전 무시됨) | layoutPositioning 문서 |
| 변수/디자인 토큰 | **Figma Slides는 Variables 미지원** → Slides에서는 토큰을 '리터럴 값으로 해석(resolve)'해서 주입. Variables 바인딩은 Figma Design 전용 | Working in Slides 문서 |
| SVG | 아이콘/도형 **에셋 전용** import. **텍스트는 절대 SVG 금지**(글자가 개별 벡터로 깨짐) → Figma 네이티브 TEXT 노드 | Figma Forum / SVG export 문서 |

---

## 1. Figma Slides의 Auto Layout 역량과 한계

### 1.1 슬라이드 루트의 본질
- 각 슬라이드(SlideNode)는 **1920×1080 고정 프레임**이며 "non-resizable, non-rotatable, cannot undergo any other transformations". 즉 캔버스 크기를 바꿀 수 없다(16:9 고정).
- **슬라이드 루트에는 `layoutMode`가 없다.** 슬라이드는 Auto Layout 컨테이너가 아니다. 따라서 슬라이드 직속 자식들의 배치는 본질적으로 **절대좌표(x/y)** 로 결정된다.
- 결론: 와이어프레임의 `root_frame.layout`은 Slides 타깃에서 **항상 의미상 `NONE`**이다. Auto Layout을 쓰고 싶다면 슬라이드 안에 별도의 **Auto Layout 프레임(섹션 컨테이너)** 을 만들어 그 안에서 운용한다(슬라이드 → AL 프레임 → 자식들).

### 1.2 Auto Layout이 잘하는 것 (안에 만든 AL 프레임 기준)
- 수직/수평 스택, 일정 간격(`itemSpacing`), 패딩(`paddingLeft/Right/Top/Bottom`), 정렬, 자동 리사이즈(hug/fill). 본문 리스트·카드 그리드·캡션 블록처럼 **반복·정렬 구조**에 강하다.
- 가독성 토큰(폰트 크기/행간/여백/간격)을 AL 속성에 일관되게 박아 **가독성 마지노선**을 기계적으로 보장한다.

### 1.3 Auto Layout의 한계 = '한 끗'을 못 담는 지점
1. **겹침(overlap)을 기본 흐름으로 표현 못 함.** 흐름 배치는 노드가 겹치지 않는다는 전제다.
   - 우회 ①: **음수 `itemSpacing`** — 항목들이 겹치며, advanced layout settings에서 **스택(쌓임) 순서**를 조정. 일정한 방향으로 겹치는 카드 스택 등에 적합.
   - 우회 ②: 겹쳐야 하는 노드만 **`layoutPositioning='ABSOLUTE'`** 로 흐름에서 빼고 x/y를 직접 지정(아래 1.5).
2. **회전(rotation)을 흐름 노드에 적용 못 함.** Auto Layout 흐름에 있는 자식은 회전이 무시된다 → 회전 노드는 ABSOLUTE 필수.
3. **블리드(프레임 밖으로 흘러나감) 불가.** 흐름 노드는 부모 경계 안에 정렬된다 → 경계를 넘는 배경 이미지/도형은 ABSOLUTE 필수.
4. **그리드 종속성·자동 절대화 부작용:** July 2023 Auto Layout 업데이트 이후, 프레임이 아닌 요소가 AL 적용 시 의도치 않게 자동으로 absolute 속성을 갖는 사례가 보고됨 → 빌드 후 레이어 패널에서 의도치 않은 absolute를 점검할 것. 권장 순서는 "**빈 프레임에 먼저 Auto Layout을 켜고, 그 다음 자식을 추가**".

### 1.4 절대좌표(ABSOLUTE)를 반드시 써야 하는 경우 (의무 트리거)
다음 중 하나라도 해당하면 그 노드는 **무조건 `position: ABSOLUTE`** 로 발행한다:

- [ ] **겹침**: 다른 노드와 바운딩 박스가 교차한다 (의도된 강조 겹침).
- [ ] **블리드**: x<0 또는 y<0 또는 x+w>1920 또는 y+h>1080 (프레임 밖으로 흘러나감).
- [ ] **회전**: `rotation ≠ 0`.
- [ ] **자유 배치**: 그리드/스택으로 설명되지 않는 임의 좌표의 포인트 강조(예: 한쪽 모서리에 살짝 걸친 배지).
- [ ] **슬라이드 직속 배경/장식 레이어**: 풀블리드 배경 이미지, 큰 도형 워시 등.

### 1.5 ABSOLUTE의 정확한 의미와 제약 (Plugin API 사실)
- `layoutPositioning`은 값이 `'AUTO'`(기본) 또는 `'ABSOLUTE'`. **Auto Layout 프레임의 '직속 자식'에만 적용된다.** (슬라이드 루트는 AL이 아니므로, 슬라이드 직속 자식은 그냥 x/y로 배치되며 이 속성과 무관하게 절대배치다.)
- `ABSOLUTE`로 두면 그 자식은 흐름에서 빠지지만 부모 안에 중첩된 채로 **x, y, width, height를 명시적으로 제어**할 수 있다.
- 주의: "Changing this property may cause the parent layer's size to change, since it will recalculate as if this child did not exist." → ABSOLUTE 자식은 부모의 hug 크기 계산에서 제외된다. 따라서 **블리드 배경을 AL 프레임 안에 ABSOLUTE로 넣으면 부모 크기에 영향 없이 흘러나가게** 만들 수 있다.
- `constraints`로 모서리에 고정 가능. 예: 우상단 배지 →
  ```js
  badge.layoutPositioning = 'ABSOLUTE'
  badge.x = 90; badge.y = -10
  badge.constraints = { horizontal: 'MAX', vertical: 'MIN' } // 우상단 고정
  ```
- 슬라이드 직속(루트 자식) 배치 예: `node.x = ...; node.y = ...` (슬라이드는 AL이 아니므로 바로 좌표 지정).

---

## 2. HTML 미리보기 → Figma 빌드 변환 규칙

### 2.1 와이어프레임 출력 스키마 (발행 계약)
모든 와이어프레임은 아래 JSON 스키마로 발행한다. 이 JSON이 곧 Figma 빌드 명세다.

```jsonc
{
  "slide": { "w": 1920, "h": 1080 },          // 항상 고정
  "root_frame": {
    "layout": "NONE",                          // Slides 루트는 항상 NONE (AL 아님)
    "children": [
      {
        "name": "string",                      // 레이어 이름(의미 기반: 'bg-bleed', 'headline', 'kpi-badge')
        "type": "FRAME | TEXT | VECTOR | IMAGE",
        "position": "AUTO | ABSOLUTE",          // AUTO는 'AL 프레임의 흐름 자식'일 때만 허용
        "x": 0, "y": 0, "w": 0, "h": 0,         // ABSOLUTE면 4값 필수. AUTO면 무시 가능(AL이 계산)
        "token": "string",                      // 디자인 토큰 키 (4장). 색/타이포/간격 등
        "blend": "NORMAL | MULTIPLY | OVERLAY | SCREEN | ...",  // 선택. 겹침 강조 시 의미
        "rotation": 0,                          // 선택. ≠0 이면 position=ABSOLUTE 강제
        "bleed": false                          // 프레임 밖으로 나가면 true (+ position=ABSOLUTE 강제)
      }
    ]
  }
}
```

#### 자식이 FRAME이고 그 안에서 Auto Layout을 쓸 때 (섹션 컨테이너)
```jsonc
{
  "name": "feature-list",
  "type": "FRAME",
  "position": "ABSOLUTE",     // 슬라이드 루트 자식이므로 좌표로 배치
  "x": 120, "y": 320, "w": 760, "h": 480,
  "layout": "AUTO",           // ← 이 프레임 '내부'는 Auto Layout
  "layout_props": {
    "direction": "VERTICAL",
    "itemSpacing": 24,         // 겹침 강조 시 음수 허용 (예: -40)
    "padding": [40, 40, 40, 40],
    "primaryAxisAlign": "MIN",
    "counterAxisAlign": "MIN",
    "stackOrder": "FIRST_ON_TOP"  // 음수 spacing 겹침일 때 쌓임 순서
  },
  "children": [
    { "name": "item-1", "type": "TEXT", "position": "AUTO", "token": "body.md" },
    { "name": "badge",  "type": "VECTOR", "position": "ABSOLUTE",
      "x": 700, "y": -16, "w": 64, "h": 64, "token": "accent.fill", "bleed": true }
  ]
}
```

### 2.2 변환 규칙 (HTML/CSS 의미 → Figma)

| HTML/CSS 미리보기 신호 | Figma 발행 규칙 |
|---|---|
| `position: absolute`, `transform: translate`, 음수 `margin/top/left`, `inset` 음수 | `position: ABSOLUTE`, x/y 절대값. 프레임 밖이면 `bleed:true` |
| 요소 박스가 서로 겹침(z-index 활용) | 겹침 노드를 ABSOLUTE 또는 음수 `itemSpacing`+`stackOrder`. `blend` 의도가 있으면 명시 |
| `transform: rotate(θ)` | `rotation: θ`, `position: ABSOLUTE` 강제 |
| 배경이 뷰포트 가득(`width:100vw`, 음수 inset, `object-fit:cover` full-bleed) | `type: IMAGE/FRAME`, `position: ABSOLUTE`, `bleed:true`, x/y가 0 미만 또는 1920/1080 초과 |
| `display:flex`/`grid`로 정렬된 반복 항목 | 컨테이너 FRAME `layout:AUTO` + 자식 `position:AUTO`. CSS `gap`→`itemSpacing`, `padding`→padding |
| `mix-blend-mode` | `blend` 필드에 그대로 매핑 (겹침 강조의 핵심) |
| 텍스트 | **항상 `type: TEXT`** (절대 VECTOR/IMAGE 아님). 3장 참조 |

### 2.3 의무 표기 규칙 (검증 게이트)
- **겹침/블리드/회전 노드는 `position: ABSOLUTE` + 좌표(x,y,w,h) 4값 + 해당 플래그(`bleed`/`rotation`/`blend`)를 반드시 명시.** 누락 시 발행 거부(빌드 단계에서 좌표를 모름 → 의미 손실).
- `position: AUTO`는 **부모가 `layout:AUTO`인 프레임의 직속 자식일 때만** 허용. 슬라이드 루트 직속 자식이 AUTO면 오류(루트는 AL 아님).
- `bleed:true`인데 좌표가 프레임 안에 머물면 모순 → 검증 실패.
- `rotation≠0`인데 `position:AUTO`면 모순(흐름 노드 회전 무시됨) → 검증 실패.

---

## 3. SVG / 텍스트 / 이미지 에셋 규칙

### 3.1 SVG는 '에셋 전용'
- **허용:** 아이콘, 단순 도형, 로고 마크, 장식 벡터. `figma.createNodeFromSvg(svgString)` 또는 import로 들여와 VECTOR/FRAME으로 사용.
- **금지(절대):** SVG 안에 **텍스트(`<text>`)를 넣어 import 금지.** Figma는 SVG 텍스트를 **글자별 개별 벡터(path)로 분해**해 깨뜨린다. 결과: 편집 불가, 폰트 미적용(서체 정보 손실, fallback), 가독성·검색·접근성 파괴, 레이어 폭증.

### 3.2 텍스트는 Figma 네이티브 TEXT 노드
- 모든 글자는 `figma.createText()`로 만든 **네이티브 TEXT 노드**. 폰트는 `await figma.loadFontAsync(...)` 후 `characters` 설정.
- 타이포 토큰(폰트/크기/행간/자간)을 TEXT 속성에 직접 주입해 가독성 마지노선 보장.
- SVG에서 디자인이 왔더라도 텍스트 부분은 분리해서 TEXT 노드로 재생성한다(SVG는 도형만).

### 3.3 이미지(DALL·E / GPT Image 산출물 등)
- `figma.createImageAsync(url)` 또는 바이트로 Image 핸들 생성 → `imageHash`를 fill에 설정. (Image는 노드가 아니라 핸들; PNG/JPEG/GIF만.)
- `scaleMode`: `FILL`(채움, 기본) / `FIT`(맞춤) / `CROP`(크롭, `imageTransform` 행렬로 위치) / `TILE`.
- **풀블리드 배경 이미지**: 슬라이드 루트에 IMAGE 노드를 ABSOLUTE로, x/y를 음수 또는 1920/1080 초과로 두고 `bleed:true`. `scaleMode:FILL` 권장.
- 텍스트가 박힌 이미지를 만들지 말 것(글자는 항상 TEXT 노드로 분리해 위에 얹는다 — 편집/가독성).

### 3.4 에셋 결정 표
| 콘텐츠 | 노드 타입 | 비고 |
|---|---|---|
| 본문/제목/캡션/숫자 | **TEXT** | 항상. SVG/이미지 금지 |
| 아이콘·로고 마크·장식 벡터 | **VECTOR**(SVG import) | 텍스트 없는 path만 |
| 사진·생성 이미지·배경 | **IMAGE**(`createImageAsync`) | PNG/JPEG/GIF, scaleMode 지정 |
| 카드/섹션 컨테이너 | **FRAME** | 내부 정렬은 `layout:AUTO` |
| 도형 워시·라인·구분선 | **VECTOR/FRAME** | 블리드면 ABSOLUTE |

---

## 4. 디자인 토큰 바인딩

### 4.1 핵심 제약: Figma Slides는 Variables 미지원
- Figma Slides 플러그인 컨텍스트에서는 **Components, Styles, Variables, Libraries가 지원되지 않는다.** 즉 슬라이드 노드에 `setBoundVariable`로 변수를 바인딩하는 방식은 Slides에서 동작을 기대할 수 없다(Variables는 Figma Design 전용).
- 따라서 **이 시스템(Figma Slides 타깃)의 토큰 전략은 '리터럴 해석(resolve-to-literal)'** 이다: 토큰 키 → 토큰 테이블에서 실제 값(색 RGB, px, 폰트)을 조회 → 노드 속성에 **직접 값으로** 주입한다.

### 4.2 토큰 테이블(예시) → 노드 속성 매핑
토큰 테이블은 단일 출처(JSON)로 관리하고, 빌드시 값을 펼쳐 넣는다.

| 토큰 키 | 값(예시) | Figma 노드 속성 |
|---|---|---|
| `color.bg` | `#0B0B0F` | `node.fills = [{type:'SOLID', color: hexToRgb('#0B0B0F')}]` |
| `color.accent` | `#FF5A36` | fill/stroke의 `color` |
| `type.headline.size` | `96` | TEXT `fontSize` |
| `type.headline.font` | `Inter / Bold` | `loadFontAsync` 후 `fontName` |
| `type.body.line` | `1.4` | `lineHeight = {unit:'PERCENT', value:140}` |
| `space.lg` | `40` | AL `itemSpacing` / padding |
| `radius.card` | `24` | `cornerRadius` |

```js
// Slides: 토큰을 '값'으로 해석해 직접 주입 (Variables 미사용)
const t = tokens['color.accent'];           // '#FF5A36'
node.fills = [{ type: 'SOLID', color: hexToRgb(t) }];

await figma.loadFontAsync({ family: 'Inter', style: 'Bold' });
text.fontName = { family: 'Inter', style: 'Bold' };
text.fontSize = tokens['type.headline.size']; // 96
text.lineHeight = { unit: 'PERCENT', value: tokens['type.headline.line']*100 };
```

### 4.3 (참고) Figma Design에서 Variables를 쓰는 경우
Slides가 아니라 일반 Figma Design 파일로 산출할 때만 변수 바인딩 사용 가능. 참고용 패턴:
```js
// 색 변수 → fill 바인딩
const fills = clone(node.fills);
fills[0] = figma.variables.setBoundVariableForPaint(fills[0], 'color', colorVar);
node.fills = fills;
// 단순 속성
node.setBoundVariable('itemSpacing', spacingVar);
text.setBoundVariable('fontFamily', fontVar);     // 타이포 변수
// 라이브러리 변수 가져오기
const v = await figma.variables.importVariableByKeyAsync(key);
```
지원 단순 필드: `width`, `height`, `cornerRadius`, `opacity`, `itemSpacing`, `paddingLeft` 등, 타이포(`fontFamily/fontStyle/fontWeight/lineHeight/letterSpacing/paragraphSpacing/paragraphIndent`). 복합(fills/strokes)은 `setBoundVariableForPaint` 사용. **단, 이 경로는 Slides에서 불가.**

### 4.4 토큰 적용 원칙
- **가독성 토큰(폰트 크기/행간/대비/최소 여백)은 절대 협상 대상 아님** — 모든 안에 기계적으로 박는다(마지노선).
- **'한 끗' 토큰(accent 색, blend, 회전 각, 블리드 양)은 안(案)마다 달라지는 발산 변수** — 와이어프레임 노드의 `token`/`blend`/`rotation`/`bleed`에 실어 3안 차이를 만든다.

---

## 5. 빌드 전 검증 체크리스트 (발행 게이트)

- [ ] 슬라이드 크기 1920×1080 고정 가정 — 어떤 노드도 슬라이드 자체를 리사이즈/회전하지 않는가.
- [ ] `root_frame.layout == NONE` (Slides 루트는 AL 아님). AL이 필요하면 내부 FRAME에 `layout:AUTO`.
- [ ] **겹침/블리드/회전 노드**는 모두 `position:ABSOLUTE` + x,y,w,h 4값 명시 + 해당 플래그(`bleed`/`rotation`/`blend`).
- [ ] `position:AUTO` 노드는 부모가 `layout:AUTO`인 FRAME의 직속 자식인가.
- [ ] `bleed:true` 노드의 좌표가 실제로 프레임 경계를 넘는가(x<0 / y<0 / x+w>1920 / y+h>1080).
- [ ] `rotation≠0` 노드가 AUTO가 아닌가(흐름 회전 금지).
- [ ] 모든 글자가 `type:TEXT`인가 — SVG/IMAGE에 텍스트가 섞이지 않았는가.
- [ ] SVG는 도형/아이콘만(텍스트 없음). 폰트 로드(`loadFontAsync`) 누락 없는가.
- [ ] 토큰은 Slides에서 **리터럴 값으로 해석**되어 주입되는가(Variables 바인딩에 의존하지 않는가).
- [ ] 가독성 토큰(크기/행간/대비/여백)이 3안 모두에 동일하게 박혀 있는가.
- [ ] 빌드 후 레이어 패널에서 **의도치 않은 자동 absolute**(July 2023 AL 부작용)가 없는지 점검했는가.

---

## 6. 출처
- Figma Developer Docs — Working in Slides: https://developers.figma.com/docs/plugins/working-in-slides/
- Figma Developer Docs — SlideNode (1920×1080 고정, non-resizable/non-rotatable, layoutMode 없음): https://developers.figma.com/docs/plugins/api/SlideNode/
- Figma Developer Docs — SlideGridNode: https://developers.figma.com/docs/plugins/api/SlideGridNode/
- Figma Developer Docs — layoutPositioning (AUTO/ABSOLUTE, 직속 자식 한정, 부모 크기 재계산, constraints 예시): https://developers.figma.com/docs/plugins/api/properties/nodes-layoutpositioning/
- Figma Developer Docs — layoutMode (NONE 기본, GRID/HORIZONTAL/VERTICAL): https://developers.figma.com/docs/plugins/api/properties/nodes-layoutmode/
- Figma Developer Docs — Working with Variables / setBoundVariable / setBoundVariableForPaint: https://developers.figma.com/docs/plugins/working-with-variables/
- Figma Developer Docs — createImageAsync (scaleMode FILL/FIT/CROP/TILE): https://www.figma.com/plugin-docs/api/properties/figma-createimageasync/
- Figma Forum — Absolute position in Auto Layout (음수 spacing 겹침/스택 순서, ignore auto layout): https://forum.figma.com/t/launched-absolute-position-in-auto-layout/398
- Figma Forum — 자동 absolute 부작용(July 2023 AL): https://forum.figma.com/ask-the-community-7/random-frames-defaulting-to-absolute-position-when-applying-auto-layout-12144
- Figma Forum — SVG text가 개별 벡터 글자로 깨지는 문제: https://forum.figma.com/suggest-a-feature-11/problem-with-svg-import-text-converted-to-individual-vector-letters-instead-of-editable-text-frames-42820
- Figma Slides 크기 1920×1080 고정(커뮤니티 확인): https://forum.figma.com/t/figma-slides-layout-dimensions/77028
- (반동질화 근거) Verbalized Sampling — typicality bias가 mode collapse의 데이터 원인, 온도와 직교: https://arxiv.org/abs/2510.01171
- (반동질화 근거) The Effects of Generative AI on Design Fixation and Divergent Thinking, CHI 2024 — 예시 노출이 fixation↑·다양성↓: https://dl.acm.org/doi/full/10.1145/3613904.3642919

---
## 출처(Sources)
- https://developers.figma.com/docs/plugins/working-in-slides/
- https://developers.figma.com/docs/plugins/api/SlideNode/
- https://developers.figma.com/docs/plugins/api/SlideGridNode/
- https://developers.figma.com/docs/plugins/api/properties/nodes-layoutpositioning/
- https://developers.figma.com/docs/plugins/api/properties/nodes-layoutmode/
- https://developers.figma.com/docs/plugins/working-with-variables/
- https://www.figma.com/plugin-docs/api/properties/figma-createimageasync/
- https://forum.figma.com/t/launched-absolute-position-in-auto-layout/398
- https://forum.figma.com/ask-the-community-7/random-frames-defaulting-to-absolute-position-when-applying-auto-layout-12144
- https://forum.figma.com/suggest-a-feature-11/problem-with-svg-import-text-converted-to-individual-vector-letters-instead-of-editable-text-frames-42820
- https://forum.figma.com/t/figma-slides-layout-dimensions/77028
- https://arxiv.org/abs/2510.01171
- https://dl.acm.org/doi/full/10.1145/3613904.3642919
