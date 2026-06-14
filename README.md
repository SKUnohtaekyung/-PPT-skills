<div align="center">

# 🎯 PPT 디자인 비서
### *PPT Design Assistant — a Claude Code skill system*

**PPT를 대신 만들지 않습니다. 제작에 쓰는 설계도·재료를 만들어주는 "최고의 디자인 비서"입니다.**

`레이아웃` · `이미지 프롬프트` · `발표 멘트` · `디자인 시스템`

![Claude Code](https://img.shields.io/badge/Claude%20Code-Skills-1B2A6B) ![Skills](https://img.shields.io/badge/skills-5-FC4818) ![Lang](https://img.shields.io/badge/lang-한국어-002A6C) ![Output](https://img.shields.io/badge/build-Figma%20Slides-3A56A0)

</div>

---

## ✨ 왜 만들었나

기존 AI 슬라이드 제작의 3대 불만을 정면으로 푼다.

| 불만 | 이 시스템의 해법 |
|---|---|
| 레이아웃이 늘 **정적·획일·단순 나열** | **의미 우선 발산** — 슬라이드의 단 하나의 의미에서 형태를 연역, 서로 먼 3안 |
| 이미지 스타일이 **매번 다름** | **고정 스타일 토큰(SSB)** + GPT Image 레퍼런스 인덱싱으로 덱 전체 일관 |
| 결과가 **너무 심플·빈약** | **빈약 금지 게이트** — 압축은 텍스트에만, 시각은 꽉 채운 고밀도·완성도 |

> 완성 `.pptx`를 대신 만들지 않는다. 최종 조립(Figma Slides)은 사용자가 한다. 우리는 **설계도와 재료**를 만든다.

---

## 🧠 핵심 철학 — "의미 우선 발산 (form follows meaning)"

1. **창의성 = 새로움 × 적합성.** 새로움은 항상 슬라이드의 *의미*에서 연역한다. 무작위 기괴함은 새로움이 아니다.
2. **가독성은 마지노선.** 어떤 창의성도 가독성을 깨면 폐기.
3. **항상 3안.** 정답 1개가 아니라, 같은 의미를 푸는 *서로 가장 먼* 3가지 가설.
4. **심플하되 한 끗 강하게.** 강조는 슬라이드당 1개, 강조:차상위 ≥ 4:1.
5. **심플하되 고밀도·완성도.** 미니멀리즘이 '비어 보임'으로 빠지지 않게 한다.
6. **획일도 무작위도 둘 다 거부.** 고정 스타일 메뉴를 입력 제약으로 박지 않는다.

이 원칙들은 학술 근거 위에 서 있다 → [근거](#-근거) 참고.

---

## 📦 무엇을 만들어주나

```
① 정보 레이아웃 (와이어프레임 3안 · HTML/SVG 미리보기)
② 이미지·아이콘 프롬프트 (GPT Image · 스타일 일관)
③ 발표 멘트 3안 (논리형 / 스토리형 / 질문형)
④ 디자인 시스템 (불변 토큰 + 가변 변주 축)
```

---

## 🛠 5개 스킬

| 스킬 | 역할 |
|---|---|
| 🎬 **`ppt-design-director`** | **오케스트레이터** — 전체 흐름 지휘, 단일 진입점 (광의 PPT 요청은 항상 먼저 호출) |
| 🎨 `ppt-design-system` | 덱 디자인 시스템 구축 — *불변(통일감)* / *가변(창의 변주)* 분리 |
| 📐 `ppt-layout` | 의미 게이트 → 창의적이되 가독성 높은 레이아웃 **3안** + 빈약 금지 |
| 🖼 `ppt-image-prompt` | **GPT Image** 이미지·아이콘 프롬프트 (덱 스타일 일관성) |
| 🎤 `ppt-script` | 슬라이드 톤에 맞춘 발표 멘트 **3안** |

각 스킬의 깊은 지식은 `*/references/`에 담겨 있다 (의미→형태 사전, 레이아웃 50선, 발산 메커니즘, Figma 빌드 명세 등).

---

## 🔄 작동 흐름

```mermaid
flowchart LR
    A["📥 입력 분석·톤"] --> B["🎨 디자인 시스템<br/>불변 · 가변"]
    B --> C(["슬라이드마다"])
    C --> D["🎯 의미 게이트<br/>Meaning-Brief"]
    D --> E["🌱 3안 발산<br/>Verbalized Sampling"]
    E --> F["⚖️ 심사<br/>밀도·가독성·발산거리"]
    F --> G["📤 출력<br/>레이아웃 · GPT Image 프롬프트 · 멘트 3안"]
    G --> H["🗂 아카이브·취향 갱신"]
```

**핵심 순서:** 스타일을 먼저 고르지 않는다 → 슬라이드가 일으켜야 할 **단 하나의 인지적 사건(the_one_thing)**을 먼저 읽고 → 그 의미가 허용하는 행동공간의 *전형성 꼬리*에서 서로 가장 먼 3안을 길어올린다.

---

## 🔒 "항상 스킬 사용" 강제 — 3중 레버

CLAUDE.md만으로는 100% 강제가 안 된다(공식: *"no guarantee of strict compliance"*). 그래서 세 겹으로 묶는다.

1. **CLAUDE.md 게이트** — PPT 작업 시 `ppt-*` 스킬 강제·프리핸드 금지 규칙.
2. **directive 스킬 description** — `ALWAYS invoke … Do NOT freehand` (자동 트리거의 1차 레버).
3. **UserPromptSubmit 훅** — PPT 키워드 감지 시 스킬 사용 리마인더를 매 턴 결정론적으로 주입 (`.claude/hooks/ppt-reminder.ps1`).

> 어떤 훅도 스킬을 *대신 호출*하진 못한다 — 리마인더 주입까지가 결정론, 호출 결정은 모델 몫.

---

## 📁 디렉터리 구조

```
PPT 디자인/
├─ CLAUDE.md                     # 프로젝트 규칙 (스킬 강제 게이트 · 불변 원칙)
├─ .claude/
│  ├─ settings.json              # UserPromptSubmit 훅 설정
│  ├─ hooks/ppt-reminder.ps1     # PPT 키워드 → 스킬 리마인더 (PowerShell)
│  └─ skills/
│     ├─ ppt-design-director/    # 🎬 오케스트레이터 (+ divergence-mechanics)
│     ├─ ppt-design-system/      # 🎨 디자인 시스템 빌더
│     ├─ ppt-layout/             # 📐 의미→형태 사전 · 레이아웃 50선 · Figma 명세
│     ├─ ppt-image-prompt/       # 🖼 GPT Image 프롬프트 가이드
│     └─ ppt-script/             # 🎤 발표 멘트 작법
└─ .ppt-design/                  # 런타임 산출물(디자인 시스템·아카이브·페이지) — .gitignore (개인 덱 내용 비공개)
```

---

## 🚀 사용법

1. 이 저장소를 **Claude Code 프로젝트 폴더**에 둔다 (`.claude/skills/`가 자동 인식됨).
2. Claude Code를 **재시작**한다 (스킬·CLAUDE.md·훅은 세션 시작 시 로드). 훅 변경 시 **trust 다이얼로그** 승인.
3. PPT 작업을 요청한다:

```
"이 내용으로 발표자료 레이아웃 만들어줘"
"이 슬라이드들 다듬어줘"   →  ppt-design-director 가 흐름을 지휘
```

4. 슬라이드별 **3안**을 받아 고르고, 고른 안을 하이파이(이미지 프롬프트·멘트)로 완성 → **Figma Slides에서 조립.**

> 최종 도구: **Figma Slides** · 이미지: **GPT Image** · 분야: **범용**

---

## 📚 근거

이 시스템의 반동질화·발산 설계는 다음 연구에 기반한다.

- **Verbalized Sampling** — mode collapse는 typicality bias라 온도로 못 고친다 ([arXiv:2510.01171](https://arxiv.org/abs/2510.01171))
- **The Price of Format** — 공유 포맷이 다양성을 붕괴시킨다 ([arXiv:2505.18949](https://arxiv.org/abs/2505.18949))
- **Design Fixation & GenAI** — 예시 노출은 독창성을 떨어뜨린다 (CHI 2024, [arXiv:2403.11164](https://arxiv.org/abs/2403.11164))
- **MAP-Elites / Quality-Diversity** — 행동공간을 비추어 다양성과 품질을 동시에
- **form follows meaning** — Tversky(congruence), Lakoff(image schema), Gestalt 그룹화
- **GPT Image 프롬프트** — [OpenAI Cookbook](https://developers.openai.com/cookbook/examples/multimodal/image-gen-models-prompting-guide)

---

<div align="center">

*Claude Code 스킬로 구축 · 의미 우선 발산 아키텍처*

</div>
