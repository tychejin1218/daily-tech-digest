# Daily Tech Digest

백엔드 개발자를 위한 일일 학습 노트.
매일 08:40에 Claude CLI가 자동으로 Java, Spring Boot, Database, 아키텍처, React, Kotlin 관련 지식과 AWS 자격증(Solutions Architect – Associate) 대비 노트를 정리하고 GitHub에 푸시합니다. 13:30에는 아침에 빠진 카테고리만 다시 채웁니다.

> 2026-12-29부터 AWS 자격증 준비 기간에는 AWS만 생성하고 나머지 카테고리는 잠시 멈춰 둡니다(`paused-categories`).

어렵거나 지엽적인 주제보다 **실무에서 바로 쓰는 내용**을 쉽게 설명하는 것이 목표입니다. 전문 용어에는 풀이를 붙이고, 짧은 코드 예시를 넣고, 제목은 한 줄로 씁니다.

## 학습 노트

매일 자동 생성되는 기술 콘텐츠입니다. 파일은 `카테고리/YYYY-MM/YYYY-MM-DD.md` 형식으로 월별 폴더에 쌓입니다.

| 카테고리 | 내용 | 항목 수 |
|----------|------|---------|
| [**java/**](java/) | 컬렉션·Stream·Optional, record·sealed, 예외 처리, 동시성, 자주 하는 실수 | 2개/일 |
| [**springboot/**](springboot/) | DI, 설정, REST·검증·예외 처리, @Transactional, Security, 테스트 | 2개/일 |
| [**database/**](database/) | 인덱스 설계, 실행 계획, 트랜잭션·락, JPA N+1, 페이징, 커넥션 풀 | 2개/일 |
| [**architecture/**](architecture/) | 레이어드·DDD·MSA·가용성·실전 시스템 설계 (10일 단위로 단계 순환) | 1개/일 |
| [**react/**](react/) | JSX, 컴포넌트, Hooks, 상태관리, Router (입문자 대상) | 2개/일 |
| [**kotlin/**](kotlin/) | 기본 문법, null safety, 스코프 함수, 코루틴 기초, Java와 비교 (입문자 대상) | 2개/일 |
| [**aws/**](aws/) ([로드맵](aws/README.md)) | SAA 시험 대비 — 로드맵·장별 교재·연습 문제, 매일 노트는 지금 공부 중인 장(`aws/PROGRESS`) 범위에서 개념 2개 + 예상 문제 (2026-12-28~) | 2개/일 |

> 2026-12-01에 기존 노트를 정리했습니다. IT 뉴스 카테고리를 없애고, 어렵거나 반복된 항목을 지워 주제별로 한 번씩만 남겼습니다. 그래서 그 이전 날짜에는 파일이 없는 날이 많습니다.

## 가이드

주제별로 기본 개념부터 실무 패턴까지 정리한 학습 자료입니다.

### [JPA 핵심 개념](java/jpa/)

| # | 파일 | 내용 |
|---|------|------|
| 01 | [jpa-basics](java/jpa/01-jpa-basics.md) | JPA vs Hibernate vs Spring Data JPA, Entity 매핑 |
| 02 | [entity-lifecycle](java/jpa/02-entity-lifecycle.md) | Entity 4가지 상태, 영속성 컨텍스트 |
| 03 | [dirty-checking](java/jpa/03-dirty-checking.md) | Dirty Checking, Flush |
| 04 | [transactional](java/jpa/04-transactional.md) | @Transactional, readOnly, 프로젝트 패턴 |
| 05 | [association-mapping](java/jpa/05-association-mapping.md) | 연관관계 매핑, 양방향 편의 메서드 |
| 06 | [cascade-orphan](java/jpa/06-cascade-orphan.md) | Cascade, orphanRemoval |
| 07 | [jpql-querydsl](java/jpa/07-jpql-querydsl.md) | JPQL, QueryDSL 동적 쿼리 |
| 08 | [dto-projection](java/jpa/08-dto-projection.md) | DTO Projection, Pageable 페이징 |
| 09 | [n-plus-one](java/jpa/09-n-plus-one.md) | N+1 문제, default_batch_fetch_size |
| 10 | [open-in-view](java/jpa/10-open-in-view.md) | OSIV 설정, LAZY vs EAGER 전략 |
| 11 | [bulk-performance](java/jpa/11-bulk-performance.md) | batch_size, in_clause_parameter_padding |
| 12 | [locking-bulk](java/jpa/12-locking-bulk.md) | @Version 낙관적 락, @Modifying 벌크 연산 |
| 13 | [entity-design](java/jpa/13-entity-design.md) | BaseEntity, AuditorAware, equals/hashCode |
| 14 | [debugging](java/jpa/14-debugging.md) | p6spy, Hibernate 로그 설정 |

## 복습 앱

**바로 열기: <https://tychejin1218.github.io/daily-tech-digest/app/>** (모바일에서도 열립니다)

`app/`은 md 항목을 카드로 복습하는 정적 웹앱입니다. Anki식 간격 반복(다시/어려움/보통/쉬움)으로 매일 복습할 카드를 정하고, 학습 기록은 브라우저 localStorage에 저장합니다(원하면 기기 간 동기화).

- 휴대폰 브라우저 메뉴에서 '홈 화면에 추가'를 누르면 앱처럼 설치되고, 한 번 연 뒤에는 오프라인에서도 열립니다.
- 설정의 '기기 간 동기화'에 gist 권한만 있는 GitHub 토큰을 기기마다 한 번 넣으면, 비공개 Gist를 거쳐 PC와 휴대폰의 학습 기록이 맞춰집니다. 토큰은 그 브라우저에만 저장됩니다.
- Architecture는 글이 길어 카드 복습에서는 기본으로 빠져 있고, 둘러보기에서 읽고 '읽음'으로 표시합니다(설정에서 바꿀 수 있음).
- 카드는 `카테고리 + 제목`으로 식별하므로, md의 `### 제목`을 고치면 그 카드의 학습 기록은 새 카드로 다시 시작합니다.

```bash
node app/build-data.mjs                 # md → app/items.json (generate.sh가 매일 자동 실행)
python3 -m http.server 8090 -d app      # http://localhost:8090 에서 열기
```

## 사용법

```bash
# 수동 실행 (생성 → git add → commit → push)
bash generate.sh

# launchd 즉시 실행
launchctl start com.tychejin1218.daily-tech-digest

# 특정 날짜 백필 (커밋·푸시 생략)
DATE=2026-11-29 SKIP_GIT=1 bash generate.sh

# 손상·누락 날짜 확인 (--dry-run 없이 실행하면 재생성 + push)
bash regenerate-broken.sh --dry-run

# Telegram 알림 내용 미리 보기 (보내지 않음)
DRY_RUN=1 bash notify-telegram.sh

# 실행 로그 확인
cat generate.log
```

## 구조

```
daily-tech-digest/
├── java/YYYY-MM/          # Java 팁 (2개/일)
│   └── jpa/               # JPA 핵심 개념 가이드 (14개)
├── springboot/YYYY-MM/    # Spring Boot 팁 (2개/일)
├── database/YYYY-MM/      # Database 팁 (2개/일)
├── architecture/YYYY-MM/  # 아키텍처 (1개/일)
├── react/YYYY-MM/         # React 기초 (2개/일)
├── kotlin/YYYY-MM/        # Kotlin 기초 (2개/일)
├── aws/YYYY-MM/           # AWS SAA 자격증 대비 (2개/일)
├── generate.sh            # 학습 노트 자동 생성 스크립트
└── regenerate-broken.sh   # 손상·누락 날짜 백필 스크립트
```
