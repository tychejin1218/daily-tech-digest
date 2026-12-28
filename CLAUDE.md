# Daily Tech Digest

매일 08:40 자동 실행되고 13:30에 누락분을 채우는 기술 학습 다이제스트. `generate.sh`가 Claude CLI를 호출해 7개 카테고리 파일(AWS는 2026-12-28부터)을 생성하고 GitHub에 자동 push한다.

## 금지 규칙

- **MD 파일 최상단에 `# 제목` 머리말 절대 금지** — `###`으로 바로 시작
- 같은 날 또는 최근에 다룬 주제 반복 금지 (카테고리별 최근 파일 확인 필수)
- 마지막 항목 뒤에 `---` 금지
- **제목은 한 줄, 40자 이내** — 번호(`1.`)·접두어(`Database Tip 1:`)·부제·대시(—)로 이어붙이기 금지
- 본문 안에 `###` 소제목 금지 — 소제목이 필요하면 `**굵은 글씨**`
- 가상의 장애 스토리·날짜·지어낸 수치 금지

## 콘텐츠 방향

독자는 Spring Boot + JPA로 일하는 백엔드 개발자(React·Kotlin·AWS는 입문자, 아키텍처는 AI 배경지식 없음). 어렵거나 지엽적인 주제보다 **실무에서 바로 쓰는 내용**을 쉽게 설명한다.

- 전문 용어는 처음 나올 때 괄호로 한 줄 풀이, 짧은 코드 예시 포함, 항목당 약 1,000자 이내 (아키텍처는 약 4,000자)
- 카테고리별 금지 주제:
  - **Java**: 잘 안 쓰는 단일 API 소개(HexFormat, Math.clamp 등), JEP 번호 나열, JVM 내부 구현
  - **Spring Boot**: 프레임워크 내부 구현, 어노테이션 하나의 극단적 엣지 케이스
  - **Database**: DB 엔진 내부 구현(Doublewrite Buffer, Change Buffer, Redo/Undo 로그, XID Wraparound, TOAST 등)
  - **Architecture**: AI·LLM 주제
  - **React**: 내부 구현(Fiber 등)·고급 최적화 위주 주제
  - **Kotlin**: 컴파일러 내부(바이트코드, CPS 변환), inline/crossinline/reified 같은 고급 주제
- **아키텍처 커리큘럼**: 아키텍처 파일 수로 일차를 계산해 Lv1 기초 → Lv2 도메인·계층 설계 → Lv3 분산 시스템 → Lv4 클라우드 네이티브·가용성 → Lv5 실전 시스템 설계를 10일 단위로 순환
- **AWS 커리큘럼**: Solutions Architect – Associate 시험 대비. [aws/README.md](aws/README.md) 로드맵이 10개 장과 8주 계획을 정한다. 매일 노트는 `aws/PROGRESS`의 숫자(지금 공부 중인 장, 0이면 실전 단계 전 범위)로 범위를 정한다 — 사용자가 "N장 시작"이라고 하면 이 숫자를 바꾼다. `generate.sh`도 `AWS_FROM`부터 센 주차에 맞춰 이 숫자를 자동으로 올린다(1주 1장, 2주 2장, 3주 3·4장, 4주 5·6장, 5주 7·8장, 6주 9·10장, 7주부터 0. 두 장인 주는 앞 3일·뒤 4일). 올리기만 하고 내리지 않으며 `AWS_AUTO_PROGRESS=0`으로 끈다. 장별 교재는 `aws/guide/NN-*.md`, 연습 문제는 `NN-*-quiz.md`(카드 앞면이 질문이 되도록 `### Q번호. 질문`). 항목마다 개념 설명 → `**시험 포인트**` → `**예상 문제**`(정답은 `<details>`로 접음) → 💡 순서. `AWS_FROM`(기본 2026-12-28) 이전 날짜는 생성·백필·누락 판정에서 제외. `README.md`는 복습 카드에서 제외. 교재(`aws/guide/`) 카드는 `aws/PROGRESS` 장까지만 `items.json`에 들어가므로(0이면 전부), 진도를 바꾸면 `node app/build-data.mjs`를 돌려 커밋한다. 마지막 세트(없으면 `AWS_FROM`) 이후 7일(`AWS_PRACTICE_EVERY`)이 지나면 오늘 실행에서 `aws/practice/YYYY-MM-DD.md` 누적 문제 10개(1장~지금 장)를 함께 만든다

## 명령어

```bash
bash generate.sh          # 수동 실행 (생성 → git add . → commit → push 자동 수행)
AWS_AUTO_PROGRESS=0 bash generate.sh         # AWS 진도 자동 변경 없이 실행
DATE=2026-11-29 SKIP_GIT=1 bash generate.sh  # 특정 날짜 백필 (커밋·푸시 생략)
bash regenerate-broken.sh --dry-run          # 손상·누락 날짜 확인 (실행하면 재생성 + push)
launchctl start com.tychejin1218.daily-tech-digest  # launchd 즉시 실행
cat generate.log          # 실행 로그 확인
```

## 디렉토리 구조

```
daily-tech-digest/
├── java/YYYY-MM/        # Java 팁 (2개 항목) — 월별 폴더
│   └── jpa/             # JPA 큐레이션 가이드(번호 파일) — 일일분 아님, 중복 방지 대상 제외
├── springboot/YYYY-MM/  # Spring Boot 팁 (2개 항목) — 월별 폴더
├── database/YYYY-MM/    # Database 팁 (2개 항목) — 월별 폴더
├── architecture/YYYY-MM/ # 아키텍처 (1개 항목, 일반 백엔드 아키텍처) — 월별 폴더
├── react/YYYY-MM/       # React 기초 (2개 항목) — 월별 폴더
├── kotlin/YYYY-MM/      # Kotlin 기초 (2개 항목) — 월별 폴더
├── aws/YYYY-MM/         # AWS SAA 자격증 대비 (2개 항목, 예상 문제 포함) — 월별 폴더
│   ├── README.md        # 로드맵 (시험 개요, 10개 장, 8주 계획)
│   ├── PROGRESS         # 지금 공부 중인 장 번호 (generate.sh가 주차에 맞춰 자동으로 올림)
│   ├── guide/           # 장별 교재·연습 문제 — 일일분 아님
│   └── practice/        # 7일마다 자동 생성되는 누적 문제 세트
├── app/                 # 복습 웹앱 (index.html + build-data.mjs → items.json. items.json은 자동 생성물이라 직접 수정 금지. 카드 ID가 `카테고리+제목` 해시라서 기존 `### 제목`을 고치면 그 카드의 학습 기록이 끊김)
├── paused-categories    # 일시 중지할 카테고리 목록 (한 줄에 하나). 적힌 카테고리는 생성·백필·누락 판정·실패 알림에서 제외
├── generate.sh          # 생성 스크립트
├── notify-telegram.sh   # 생성 결과(오늘 제목·실패 카테고리)를 Telegram으로 전송
└── regenerate-broken.sh # 손상 파일·누락 날짜(카테고리 하나만 빠진 날 포함) 백필 스크립트
```

2026-12-01에 기존 파일을 정리했다: IT 뉴스 카테고리 삭제, 각 카테고리에서 어렵거나 반복된 항목을 지우고 주제별로 한 번씩만 남김, 제목을 한 줄로 정리. 그래서 이전 날짜에는 파일이 없는 날이 많고, `regenerate-broken.sh`는 2026-12-01 이후만 누락으로 판단한다(`SCAN_FROM`으로 변경 가능).

파일 경로: `카테고리/YYYY-MM/YYYY-MM-DD.md` (일일분은 월 단위 폴더로 관리). 같은 날 재실행 시 `YYYY-MM-DD(2).md`, `(3).md` ...

## MD 파일 양식

```markdown
### 제목

설명 (2-3문장). 코드가 있으면 코드 블록 포함.

> 💡 **왜 중요한가**: 한 문장 요약

---

### 다음 항목 제목
```

항목 사이는 `---`로 구분, 마지막 항목 뒤에는 `---` 없음.

## 중복 방지

새 파일 작성 시 해당 카테고리의 월 폴더(`YYYY-MM`) 최근 파일을 읽고 `### 제목` 목록을 확인한 뒤 겹치는 주제를 피할 것. `generate.sh`는 월 폴더를 가로질러 카테고리별 모든 일일 파일의 제목을 자동 확인하며(`java/jpa/` 같은 비날짜 폴더는 제외), 같은 API·어노테이션을 다른 각도로 다시 다루는 것도 중복으로 본다. 수동 작성 시에도 동일하게 적용.

## 자동화

- **일시 중지**: 2026-12-29부터 AWS 시험 준비 기간 동안 java·springboot·database·architecture·react·kotlin 생성을 `paused-categories`로 멈춰 두었다. 다시 켤 때는 해당 줄을 지우고, 멈춘 기간이 백필되지 않도록 `generate.sh`의 `BACKFILL_FROM`과 `regenerate-broken.sh`의 `SCAN_FROM` 기본값을 재개일로 올린다

- **AWS 진도 자동 변경**: `DATE`를 지정하지 않은 실행에서 AWS 노트를 만들기 전에 `aws/PROGRESS`를 주차 계획에 맞춰 올린다. 바뀐 날은 같은 커밋에 `items.json`(새로 열린 교재 카드)이 함께 들어가고 Telegram 알림에 "📘 AWS 진도가 N장으로 넘어갔어요"가 붙는다. 오늘 파일이 이미 다 있어 건너뛴 실행에서는 바뀌지 않는다

- **스케줄**: 매일 08:40 (기본 실행) + 13:30 (catch-up — 08:40에 누락된 카테고리만 채움). launchd: `~/Library/LaunchAgents/com.tychejin1218.daily-tech-digest.plist`
- **로그**: `generate.log`
- **Telegram 알림**: 생성·push가 끝나면 `notify-telegram.sh`가 오늘 제목 목록, 실패한 카테고리, 복습 앱 링크를 보낸다. 봇 토큰과 chat id는 레포에 두지 않고 `~/.claude/channels/telegram/`(Telegram 플러그인 설정)에서 실행 시 읽는다. `TELEGRAM_NOTIFY=0`으로 끄고, `DRY_RUN=1 bash notify-telegram.sh`로 보낼 내용만 미리 본다. 이미 생성이 끝나 건너뛴 실행과 `DATE` 지정·`SKIP_GIT=1` 실행에서는 보내지 않는다
- **generate.sh 동작**: 오늘 카테고리 파일이 모두 존재하면 즉시 종료(catch-up guard). 누락분만 생성 → `node app/build-data.mjs`(복습 앱 데이터 갱신) → `git add .` → `git commit` → `git push origin main`. 각 카테고리 블록도 `[ ! -s "$DIR/${DATE}.md" ]` 가드로 보호되어 이미 완료된 카테고리는 건너뜀
- **실패 재시도**: Claude 호출이 실패하거나 응답이 검증을 통과하지 못하면 같은 카테고리를 최대 3회 시도(`CLAUDE_TRIES`, 대기 `CLAUDE_RETRY_SLEEP`초). 끝내 실패하면 파일을 만들지 않는다. 단 **인증 오류**(로그인 만료 등)는 재시도해도 풀리지 않으므로 첫 오류에서 바로 멈추고, 그 실행의 나머지 카테고리와 백필 날짜도 모두 건너뛴다. 이때 Telegram 알림 맨 위에 "🔑 Claude 로그인 만료"가 표시되며, 터미널에서 `claude` 실행 후 `/login` 하면 다음 실행 때 자동 백필로 채워진다
- **자동 백필**: 실행할 때마다 지난 3일(`BACKFILL_DAYS`, 0이면 끔) 중 빠진 카테고리가 있는 날을 먼저 채운 뒤 오늘분을 생성하고 한 번에 커밋한다. Mac이 꺼져 있던 주말이 다음 실행 때 메워진다. `DATE`를 직접 지정한 실행에서는 돌지 않고, `BACKFILL_FROM`(기본 2026-12-01) 이전 날짜는 건드리지 않는다. 3일보다 오래된 구멍은 `regenerate-broken.sh`로 채운다
