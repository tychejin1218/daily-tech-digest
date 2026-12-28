#!/bin/bash
# DATE/MONTH은 환경변수로 override 가능 (regenerate-broken.sh에서 백필용으로 사용)
# DATE를 직접 지정한 실행(백필)에서는 "최근 누락 자동 백필"을 돌리지 않는다
[ -n "${DATE:-}" ] && DATE_OVERRIDDEN=1 || DATE_OVERRIDDEN=0
DATE=${DATE:-$(date +%Y-%m-%d)}
MONTH=${MONTH:-${DATE:0:7}}
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 인증 오류 플래그: Claude 로그인 만료 같은 인증 오류가 한 번이라도 나면 이 파일을 만들고,
# 그 뒤의 모든 Claude 호출(백필 하위 실행 포함)을 재시도 없이 건너뛴다. 최상위 실행이 만들고 지운다
if [ -z "${AUTH_FAIL_FLAG:-}" ]; then
  export AUTH_FAIL_FLAG="${TMPDIR:-/tmp}/daily-digest-auth-failed.$$"
  OWN_AUTH_FLAG=1
  rm -f "$AUTH_FAIL_FLAG"
else
  OWN_AUTH_FLAG=0
fi

# 월별 폴더 (카테고리/YYYY-MM/)
JAVA_DIR="$BASE_DIR/java/$MONTH"
SPRING_DIR="$BASE_DIR/springboot/$MONTH"
DB_DIR="$BASE_DIR/database/$MONTH"
ARCH_DIR="$BASE_DIR/architecture/$MONTH"
REACT_DIR="$BASE_DIR/react/$MONTH"
KOTLIN_DIR="$BASE_DIR/kotlin/$MONTH"
AWS_DIR="$BASE_DIR/aws/$MONTH"
mkdir -p "$JAVA_DIR" "$SPRING_DIR" "$DB_DIR" "$ARCH_DIR" "$REACT_DIR" "$KOTLIN_DIR" "$AWS_DIR"

# AWS(Solutions Architect Associate 준비) 카테고리는 AWS_FROM부터 생성한다. 그 이전 날짜는 생성·백필·누락 판정에서 제외
AWS_FROM="${AWS_FROM:-2026-12-28}"
aws_active() { [[ ! "$1" < "$AWS_FROM" ]]; }

# 일시 중지: paused-categories 파일에 적힌 카테고리(한 줄에 하나, #은 주석)는 생성·백필·누락 판정에서 건너뛴다.
# 다시 켤 때는 그 줄을 지우고, 멈춰 있던 기간이 백필되지 않게 BACKFILL_FROM·SCAN_FROM 기본값을 재개일로 올린다
PAUSED_CATS=" $(grep -v '^[[:space:]]*#' "$BASE_DIR/paused-categories" 2>/dev/null | tr -s '[:space:]' ' ') "
is_paused() { [[ "$PAUSED_CATS" == *" $1 "* ]]; }

# 최근 누락 자동 백필: 지난 BACKFILL_DAYS일(기본 3일) 중 빠진 카테고리가 있는 날을 먼저 채운다.
# Mac이 꺼져 있던 주말이나, 재시도까지 실패해 비어 있던 카테고리가 다음 실행 때 메워진다.
# BACKFILL_FROM 이전 날짜는 정리로 비어 있는 날이 많아 대상에서 제외 (BACKFILL_DAYS=0이면 끔)
BACKFILLED=0
if [ "$DATE_OVERRIDDEN" = "0" ]; then
  BACKFILL_FROM="${BACKFILL_FROM:-2026-12-01}"
  i="${BACKFILL_DAYS:-3}"
  while [ "$i" -ge 1 ]; do
    d=$(date -v-"${i}"d +%Y-%m-%d)
    i=$((i - 1))
    [[ "$d" < "$BACKFILL_FROM" ]] && continue
    missing=0
    for cat in java springboot database architecture react kotlin aws; do
      [ "$cat" = "aws" ] && ! aws_active "$d" && continue
      is_paused "$cat" && continue
      [ -s "$BASE_DIR/$cat/${d:0:7}/${d}.md" ] || missing=$((missing + 1))
    done
    [ "$missing" -eq 0 ] && continue
    echo "[$DATE] ↺ $d 누락 ${missing}개 카테고리 백필"
    DATE="$d" MONTH="${d:0:7}" SKIP_GIT=1 bash "${BASH_SOURCE[0]}"
    BACKFILLED=1
    [ -f "$AUTH_FAIL_FLAG" ] && break   # 인증 오류면 나머지 날짜 백필도 멈춘다
  done
fi

# Catch-up 가드: 오늘 카테고리 파일이 모두 존재하고 비어있지 않으면 종료 (launchd RunAtLoad 중복 실행 방지)
# 단, 방금 백필한 파일이 있으면 종료하지 않고 아래 커밋 단계까지 진행한다
if [ "$BACKFILLED" = "0" ] && \
   { is_paused java || [ -s "$JAVA_DIR/${DATE}.md" ]; } && \
   { is_paused springboot || [ -s "$SPRING_DIR/${DATE}.md" ]; } && \
   { is_paused database || [ -s "$DB_DIR/${DATE}.md" ]; } && \
   { is_paused architecture || [ -s "$ARCH_DIR/${DATE}.md" ]; } && \
   { is_paused react || [ -s "$REACT_DIR/${DATE}.md" ]; } && \
   { is_paused kotlin || [ -s "$KOTLIN_DIR/${DATE}.md" ]; } && \
   { ! aws_active "$DATE" || [ -s "$AWS_DIR/${DATE}.md" ]; }; then
  echo "[$DATE] 이미 생성 완료 — 건너뜀"
  exit 0
fi

# claude 호출 결과를 임시 파일에 받아 검증 후 통과분만 최종 파일로 이동
# 사용법: run_claude <target_path> <label> [claude 추가옵션...] <<PROMPT ... PROMPT
# 실패하면 CLAUDE_TRIES회(기본 3회)까지 다시 시도한다. 끝내 실패하면 최종 파일을 만들지 않으므로
# 13:30 catch-up 실행과 다음 날의 자동 백필이 다시 채운다
run_claude() {
  local target="$1"; shift
  local label="$1"; shift
  local prompt tries attempt rc
  prompt=$(cat)   # heredoc은 한 번만 읽을 수 있으므로 재시도를 위해 변수에 보관
  if [ -f "$AUTH_FAIL_FLAG" ]; then
    echo "⊘ $label 건너뜀 (Claude 인증 오류)" >&2
    return 1
  fi
  tries="${CLAUDE_TRIES:-3}"
  attempt=1
  while [ "$attempt" -le "$tries" ]; do
    run_claude_once "$target" "$label" "$prompt" "$@"
    rc=$?
    [ "$rc" -eq 0 ] && return 0
    if [ "$rc" -eq 2 ]; then
      # 인증 오류는 다시 시도해도 풀리지 않으므로 바로 멈추고, 이후 호출도 모두 건너뛰게 표시한다
      : > "$AUTH_FAIL_FLAG"
      echo "🔑 Claude 인증 오류 — 재시도 없이 생성을 멈춤 (터미널에서 claude 실행 후 /login 필요)" >&2
      return 1
    fi
    if [ "$attempt" -lt "$tries" ]; then
      echo "  ↻ $label 재시도 ($((attempt + 1))/$tries)" >&2
      sleep "${CLAUDE_RETRY_SLEEP:-20}"
    fi
    attempt=$((attempt + 1))
  done
  return 1
}

run_claude_once() {
  local target="$1"; shift
  local label="$1"; shift
  local prompt="$1"; shift
  local tmp err rc first_line size
  tmp=$(mktemp)
  err=$(mktemp)

  printf '%s\n' "$prompt" | claude -p "$@" > "$tmp" 2> "$err"
  rc=$?

  # 인증 오류(로그인 만료·잘못된 키)면 2를 돌려 재시도하지 않게 한다
  if grep -qiE "Failed to authenticate|OAuth access token|authentication_error|Not logged in|Invalid API key|Please run /login|API Error: 401" "$tmp" "$err" 2>/dev/null; then
    echo "✗ $label 실패 (인증 오류): $(cat "$tmp" "$err" 2>/dev/null | tr '\n' ' ' | head -c 160)" >&2
    rm -f "$tmp" "$err"
    return 2
  fi

  if [ "$rc" -ne 0 ]; then
    echo "✗ $label 실패 (exit=$rc) — stderr: $(head -c 300 "$err")" >&2
    [ -s "$tmp" ] && echo "   stdout 시작: $(head -c 200 "$tmp")" >&2
    rm -f "$tmp" "$err"
    return 1
  fi
  if [ ! -s "$tmp" ]; then
    echo "✗ $label 실패 (빈 응답)" >&2
    rm -f "$tmp" "$err"
    return 1
  fi
  first_line=$(head -c 80 "$tmp")
  case "$first_line" in
    "API Error"*|"Failed to authenticate"*|"Request timed out"*|"Error:"*|"Warning:"*)
      echo "✗ $label 실패 (에러 응답): $first_line" >&2
      rm -f "$tmp" "$err"
      return 1
      ;;
  esac
  size=$(wc -c < "$tmp" | tr -d ' ')
  if [ "$size" -lt 500 ] && ! grep -q '^###' "$tmp"; then
    echo "✗ $label 실패 (### 헤딩 없음, ${size}바이트 — 대화형 응답 의심): $(head -c 200 "$tmp")" >&2
    rm -f "$tmp" "$err"
    return 1
  fi

  mv "$tmp" "$target"
  rm -f "$err"
  echo "✓ $label 완료 → $(basename "$target")"
  return 0
}

# 오늘 날짜 파일이 몇 번째인지 계산 (빈 파일은 이전 실행 실패로 간주하여 덮어쓰기)
get_filename() {
  local dir="$1"
  if [ ! -f "$dir/${DATE}.md" ] || [ ! -s "$dir/${DATE}.md" ]; then
    echo "${DATE}.md"
    return
  fi
  local num=2
  while [ -f "$dir/${DATE}($num).md" ]; do
    num=$((num + 1))
  done
  echo "${DATE}($num).md"
}

# 최근 파일들에서 다룬 주제 제목 추출 (중복 방지용)
# 월 폴더(YYYY-MM)만 대상으로 하여 java/jpa 같은 비날짜 폴더는 자동 제외, 월 경계에서도 직전 달 주제까지 참조
get_recent_topics() {
  local cat_dir="$1"   # 카테고리 루트 (예: $BASE_DIR/java)
  local n="${2:-10}"   # 참조할 최근 파일 수
  ls -t "$cat_dir"/[0-9][0-9][0-9][0-9]-[0-9][0-9]/*.md 2>/dev/null | head -"$n" | xargs grep "^### " 2>/dev/null | sed 's/.*### /- /' | sort -u
}

JAVA_FILE=$(get_filename "$JAVA_DIR")
SPRING_FILE=$(get_filename "$SPRING_DIR")
DB_FILE=$(get_filename "$DB_DIR")
ARCH_FILE=$(get_filename "$ARCH_DIR")
REACT_FILE=$(get_filename "$REACT_DIR")
KOTLIN_FILE=$(get_filename "$KOTLIN_DIR")
AWS_FILE=$(get_filename "$AWS_DIR")

RECENT_JAVA=$(get_recent_topics "$BASE_DIR/java" 400)
RECENT_SPRING=$(get_recent_topics "$BASE_DIR/springboot" 400)
RECENT_DB=$(get_recent_topics "$BASE_DIR/database" 400)  # 같은 주제 반복이 잦아 범위를 넓힘
RECENT_ARCH=$(get_recent_topics "$BASE_DIR/architecture" 400)  # 10일 단위로 단계가 순환하므로 직전 순환분까지 확인
RECENT_REACT=$(get_recent_topics "$BASE_DIR/react" 400)
RECENT_KOTLIN=$(get_recent_topics "$BASE_DIR/kotlin" 400)
RECENT_AWS=$(get_recent_topics "$BASE_DIR/aws" 400)  # 시험 범위를 빠짐없이 돌도록 전체 기간을 확인

# 아키텍처 커리큘럼 단계 자동 결정 — 메인 일일 파일(YYYY-MM-DD.md)만 카운트하여 오늘이 몇 일차인지 계산
ARCH_COUNT=$(ls "$BASE_DIR/architecture"/[0-9][0-9][0-9][0-9]-[0-9][0-9]/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].md 2>/dev/null | wc -l | tr -d ' ')
# 오늘 파일이 이미 있으면 그 번째 그대로, 없으면 오늘이 새로 추가될 번째
if [ -s "$ARCH_DIR/${DATE}.md" ]; then
  ARCH_DAY=$ARCH_COUNT
else
  ARCH_DAY=$((ARCH_COUNT + 1))
fi

# 10일 단위로 5개 단계를 순환 (Lv1→Lv5→Lv1…). AI 주제는 제외하고 일반 백엔드 아키텍처만 다룸
ARCH_LV=$(( ((ARCH_DAY - 1) / 10) % 5 + 1 ))
case "$ARCH_LV" in
  1) ARCH_LEVEL="Lv1 기초 (Day $ARCH_DAY)"
     ARCH_SCOPE="단일 서버·모놀리스 기본 패턴 — 레이어드 아키텍처(Controller-Service-Repository), 3-tier, REST API 설계 원칙, DTO/Entity/VO 분리, DI/IoC, 의존성 역전(DIP), 트랜잭션 경계 설계, 세션 vs JWT 인증 구조, 로깅·모니터링 기초, 단일 DB 구조의 장단점" ;;
  2) ARCH_LEVEL="Lv2 도메인·계층 설계 (Day $ARCH_DAY)"
     ARCH_SCOPE="DDD(Bounded Context, Aggregate, Entity/VO), Clean Architecture 4계층, Hexagonal/Ports & Adapters, Onion, 도메인 이벤트, CQRS 기본(R/W 분리), 캐싱 전략(Cache-Aside, Write-Through, Write-Behind), API Gateway, BFF(Backend for Frontend), 모듈러 모놀리스" ;;
  3) ARCH_LEVEL="Lv3 분산 시스템 (Day $ARCH_DAY)"
     ARCH_SCOPE="모놀리스→MSA 전환(Strangler Fig), 동기 통신(REST/gRPC) vs 비동기(Kafka/RabbitMQ), 이벤트 드리븐 아키텍처, Saga(Choreography vs Orchestration), Event Sourcing, CQRS+ES 조합, Outbox 패턴, 분산 트랜잭션 한계(2PC), API Composition, Idempotency 설계" ;;
  4) ARCH_LEVEL="Lv4 클라우드 네이티브·가용성 (Day $ARCH_DAY)"
     ARCH_SCOPE="12-factor app, Kubernetes 기반 배포 패턴, Service Mesh(Istio/Linkerd), Circuit Breaker(Resilience4j), Rate Limiting, Bulkhead, Service Discovery, Load Balancing 전략, Auto Scaling, Multi-region/Active-Active, Observability(Tracing/Metrics/Logging)" ;;
  5) ARCH_LEVEL="Lv5 실전 시스템 설계 (Day $ARCH_DAY)"
     ARCH_SCOPE="대용량 트래픽 대응, DB 레플리케이션·샤딩, 분산 락(Redis/DB), 메시지 큐 기반 비동기 처리, 대기열(선착순·티켓팅) 시스템, 알림/푸시 시스템, 결제 시스템(정합성·중복 결제 방지), 피드/타임라인, 채팅 시스템, URL 단축기, 대용량 배치·정산, 파일 업로드·CDN, 검색 시스템(Elasticsearch), 무중단 배포(Blue-Green/Canary), DB 마이그레이션 전략" ;;
esac

echo "[$DATE] 다이제스트 생성 시작... ($JAVA_FILE) [아키텍처: $ARCH_LEVEL]"

# [중요] 모든 카테고리 공통: 응답은 stdout으로 캡처되어 파일에 저장됨.
# Claude가 "파일에 작성 완료했습니다" 같은 대화형 요약을 뱉으면 run_claude가 걸러내고 파일이 안 만들어짐.
PREAMBLE=$'[중요 출력 형식 규칙]\n- 이 응답의 stdout이 그대로 마크다운 파일로 저장됩니다. 도구 사용, 파일 생성/저장 시도, 리드 문장, 진행 요약, 완료 안내를 절대 하지 마세요.\n- 응답 첫 문자는 반드시 `#` 세 개(### 제목) 로 시작해야 합니다. 리드 인사나 메타 설명 금지.\n- 요청한 콘텐츠 마크다운 그 자체만 출력하세요.\n\n'

# Java
if is_paused java; then
echo "⏸ Java 일시 중지 — 건너뜀"
elif [ ! -s "$JAVA_DIR/${DATE}.md" ]; then
run_claude "$JAVA_DIR/$JAVA_FILE" "Java" <<EOF
${PREAMBLE}오늘($DATE) Java 실무 팁 2개를 한국어 마크다운으로 작성해주세요.

독자: Spring Boot로 서비스를 개발하는 백엔드 개발자.
주제 범위: 실무 코드에서 자주 쓰는 것 — 컬렉션·Stream·Optional 활용, equals/hashCode, 불변 객체, record·sealed·switch 패턴 매칭, 예외 처리 설계, 제네릭 기초, 동시성(ExecutorService, CompletableFuture, Virtual Thread, 동기화), 날짜/시간 API, 문자열 처리, JVM 메모리·GC 기초, 자주 하는 실수와 함정 등.
금지: 거의 쓰이지 않는 단일 API 메서드 소개(예: HexFormat, Math.clamp, Duration.toMillisPart), JEP 번호 나열, JVM 내부 구현 세부사항.

작성 가이드:
- 처음 보는 사람도 이해할 수 있게 쉽게 설명. 전문 용어는 처음 나올 때 괄호로 한 줄 풀이.
- 짧은 코드 예시 포함.
- 항목당 약 1,000자 이내.

최근에 이미 다룬 주제이므로 반드시 제외해주세요 (같은 API·어노테이션을 다른 각도로 다시 다루는 것도 중복으로 간주):
${RECENT_JAVA:-없음}

형식:
### 제목 (한 줄, 40자 이내. 번호·접두어·부제·대시 금지)
설명 (2-3문장, 코드 블록 포함)

> 💡 **왜 중요한가**: 한 문장
EOF
else
echo "⊙ Java 이미 존재 — 건너뜀"
fi

# Spring Boot
if is_paused springboot; then
echo "⏸ Spring Boot 일시 중지 — 건너뜀"
elif [ ! -s "$SPRING_DIR/${DATE}.md" ]; then
run_claude "$SPRING_DIR/$SPRING_FILE" "Spring Boot" <<EOF
${PREAMBLE}오늘($DATE) Spring Boot 실무 팁 2개를 한국어 마크다운으로 작성해주세요.

독자: Spring Boot로 REST API를 개발하는 백엔드 개발자.
주제 범위: 실무에서 매일 쓰는 것 — DI와 빈 생명주기, 설정(application.yml, 프로필, @ConfigurationProperties), REST 컨트롤러·검증(@Valid)·예외 처리, @Transactional 기본, AOP, Spring Security 기초, 테스트(@SpringBootTest, @WebMvcTest, MockMvc), 캐시, 스케줄링·비동기, HTTP 클라이언트, Actuator·로깅, 자주 하는 실수와 함정 등.
금지: 프레임워크 내부 구현 세부사항, 한 어노테이션의 극단적 엣지 케이스.

작성 가이드:
- 처음 보는 사람도 이해할 수 있게 쉽게 설명. 전문 용어는 처음 나올 때 괄호로 한 줄 풀이.
- 짧은 코드 예시 포함.
- 항목당 약 1,000자 이내.

최근에 이미 다룬 주제이므로 반드시 제외해주세요 (같은 API·어노테이션을 다른 각도로 다시 다루는 것도 중복으로 간주):
${RECENT_SPRING:-없음}

형식:
### 제목 (한 줄, 40자 이내. 번호·접두어·부제·대시 금지)
설명 (2-3문장, 코드 블록 포함)

> 💡 **왜 중요한가**: 한 문장
EOF
else
echo "⊙ Spring Boot 이미 존재 — 건너뜀"
fi

# Database
if is_paused database; then
echo "⏸ Database 일시 중지 — 건너뜀"
elif [ ! -s "$DB_DIR/${DATE}.md" ]; then
run_claude "$DB_DIR/$DB_FILE" "Database" <<EOF
${PREAMBLE}오늘($DATE) Database 관련 실무 팁 2개를 한국어 마크다운으로 작성해주세요.

독자: Spring Boot + JPA로 MySQL/PostgreSQL을 쓰는 백엔드 개발자 (DBA 아님).
주제 범위: 실무에서 직접 마주치는 것 — 인덱스 설계(단일·복합·커버링), EXPLAIN 실행 계획 읽기, 쿼리 튜닝, JOIN·서브쿼리, 페이징(OFFSET vs 커서), 트랜잭션과 격리 수준, 락과 데드락, 낙관적/비관적 락, JPA N+1·fetch 전략·영속성 컨텍스트, 벌크 연산, 커넥션 풀, 정규화/반정규화, 스키마 설계, 마이그레이션, Redis 캐싱 기초 등.
금지: DB 엔진 내부 구현 위주 주제(예: InnoDB Doublewrite Buffer, Change Buffer, Redo/Undo 로그 구조, XID Wraparound, TOAST, 페이지 저장 구조). 특정 DB 버전에만 있는 지엽적 기능도 피할 것.

작성 가이드:
- 처음 보는 사람도 이해할 수 있게 쉽게 설명. 전문 용어는 처음 나올 때 괄호로 한 줄 풀이.
- 가능하면 짧은 SQL 또는 JPA 코드 예시 포함.
- 항목당 약 1,000자 이내.

최근에 이미 다룬 주제이므로 반드시 제외해주세요:
${RECENT_DB:-없음}

형식:
### 제목 (한 줄, 40자 이내. "Database Tip 1:" 같은 접두어·번호·부제·대시 금지)
설명 (2-3문장, 필요하면 코드 블록)

> 💡 **왜 중요한가**: 한 문장
EOF
else
echo "⊙ Database 이미 존재 — 건너뜀"
fi

# 아키텍처 — 커리큘럼 단계에 따라 난이도를 점진적으로 올림
if is_paused architecture; then
echo "⏸ 아키텍처 일시 중지 — 건너뜀"
elif [ ! -s "$ARCH_DIR/${DATE}.md" ]; then
run_claude "$ARCH_DIR/$ARCH_FILE" "아키텍처 ($ARCH_LEVEL)" <<EOF
${PREAMBLE}오늘($DATE)은 백엔드 개발자 아키텍처 학습의 **$ARCH_LEVEL** 단계입니다. 아래 범위 내에서 아직 다루지 않은 주제 1개를 골라 한국어 마크다운으로 깊이 있게 작성해주세요.

이번 단계 학습 범위:
$ARCH_SCOPE

지금까지 누적으로 이미 다룬 주제이므로 반드시 제외해주세요(중복 금지):
${RECENT_ARCH:-없음}

독자: Java/Spring 백엔드 실무 경험이 있는 주니어~미들 개발자. AI·LLM 관련 주제는 다루지 말 것.

작성 가이드:
- 처음 보는 사람도 이해할 수 있게 쉽게 설명. 전문 용어(예: 멱등성, 샤딩, 레플리카, 서킷 브레이커)는 처음 나올 때 괄호로 한 줄 풀이를 붙일 것.
- 먼저 "이게 무엇이고 어떤 문제를 푸는지"를 Spring 실무에서 겪는 상황이나 익숙한 개념에 빗대어 설명한 뒤 구조로 넘어갈 것.
- 다이어그램(ASCII 또는 Mermaid) 1개 포함
- 트레이드오프와 "언제 쓰고 언제 쓰면 안 되는지" 정리
- 가상의 장애 스토리·특정 날짜/시각·지어낸 수치 금지. 실제 사례는 확실히 알려진 것만.
- 분량은 약 4,000자 이내.

형식:
### 제목 (한 줄, 40자 이내. 부제·대시·쉼표로 이어붙이기 금지)

본문 (본문 안에서 ### 헤딩 사용 금지 — 소제목이 필요하면 **굵은 글씨**만 사용)

> 💡 **왜 중요한가**: 한 문장
EOF
else
echo "⊙ 아키텍처 이미 존재 — 건너뜀"
fi

# React 기초
if is_paused react; then
echo "⏸ React 일시 중지 — 건너뜀"
elif [ ! -s "$REACT_DIR/${DATE}.md" ]; then
run_claude "$REACT_DIR/$REACT_FILE" "React" <<EOF
${PREAMBLE}오늘($DATE) React 기초 지식/팁 2개를 한국어 마크다운으로 작성해주세요.

독자: 백엔드 개발자로 React는 입문 단계.
주제 범위: JSX, 컴포넌트(함수형), Props, State, Hooks(useState, useEffect, useRef, useMemo, useCallback, useContext), 이벤트 처리, 조건부 렌더링, 리스트 렌더링, 폼 처리, React Router, Context API, 상태관리(Redux/Zustand), 커스텀 Hook, 데이터 fetching, React 18+ 신기능 등.
금지: React 내부 구현(Fiber, 재조정 알고리즘 세부)과 고급 최적화 위주 주제.

작성 가이드:
- 처음 보는 사람도 이해할 수 있게 쉽게 설명. 전문 용어는 처음 나올 때 괄호로 한 줄 풀이.
- 짧은 코드 예시 포함.
- 항목당 약 1,000자 이내.

최근에 이미 다룬 주제이므로 반드시 제외해주세요 (같은 API·어노테이션을 다른 각도로 다시 다루는 것도 중복으로 간주):
${RECENT_REACT:-없음}

형식:
### 제목 (한 줄, 40자 이내. 번호·접두어·부제·대시 금지)
설명 (2-3문장, 코드 블록 포함)

> 💡 **왜 중요한가**: 한 문장
EOF
else
echo "⊙ React 이미 존재 — 건너뜀"
fi

# Kotlin 기초
if is_paused kotlin; then
echo "⏸ Kotlin 일시 중지 — 건너뜀"
elif [ ! -s "$KOTLIN_DIR/${DATE}.md" ]; then
run_claude "$KOTLIN_DIR/$KOTLIN_FILE" "Kotlin" <<EOF
${PREAMBLE}오늘($DATE) Kotlin 기초 지식/팁 2개를 한국어 마크다운으로 작성해주세요.

독자: Java 백엔드 개발자로 Kotlin은 입문 단계.
주제 범위: 기본 문법(val/var, 타입 추론), null safety(?., ?:, !!), 데이터 클래스, sealed class, object/companion object, 확장 함수, 람다/고차 함수, 컬렉션 함수, 스코프 함수(let, run, apply, also, with), 코루틴 기초(suspend, launch, async/await), Spring Boot + Kotlin 연동, Java와의 차이점 등. Java 코드와 나란히 비교하면 좋음.
금지: 컴파일러 내부 동작(바이트코드, CPS 변환, Continuation 구조 등)과 inline/crossinline/reified 같은 고급 주제 위주.

작성 가이드:
- 처음 보는 사람도 이해할 수 있게 쉽게 설명. 전문 용어는 처음 나올 때 괄호로 한 줄 풀이.
- 짧은 코드 예시 포함.
- 항목당 약 1,000자 이내.

최근에 이미 다룬 주제이므로 반드시 제외해주세요 (같은 API·어노테이션을 다른 각도로 다시 다루는 것도 중복으로 간주):
${RECENT_KOTLIN:-없음}

형식:
### 제목 (한 줄, 40자 이내. 번호·접두어·부제·대시 금지)
설명 (2-3문장, 코드 블록 포함)

> 💡 **왜 중요한가**: 한 문장
EOF
else
echo "⊙ Kotlin 이미 존재 — 건너뜀"
fi

# 장 번호 → 범위 설명 (aws/README.md 로드맵의 10개 장, 그 밖의 값은 실전 단계)
aws_area() {
  case "$1" in
  1) echo "1장 보안·권한 — IAM 사용자·그룹·역할·정책, 정책 평가, STS·AssumeRole, 권한 경계, 리소스 기반 정책, 루트 계정 보호, 결제·글로벌 인프라 기초" ;;
  2) echo "2장 컴퓨팅 — EC2 인스턴스 유형·구매 옵션(온디맨드·예약·스팟·Savings Plans), AMI, 탄력적 IP, 배치 그룹, ELB(ALB·NLB·GWLB)와 대상 그룹, Auto Scaling 정책" ;;
  3) echo "3장 스토리지 — EBS 볼륨 유형·스냅샷, 인스턴스 스토어, EFS, S3 스토리지 클래스·수명 주기·버전 관리·복제·객체 잠금·암호화·액세스 관리·정적 호스팅·전송 가속" ;;
  4) echo "4장 데이터 전송·하이브리드 — Storage Gateway, FSx(Windows·Lustre 등), Transfer Family, DataSync, Snowball, AWS Backup" ;;
  5) echo "5장 콘텐츠 전송·데이터베이스 — CloudFront(캐싱·보안), Global Accelerator, RDS 다중 AZ·읽기 전용 복제본, Aurora, ElastiCache, DynamoDB, DMS" ;;
  6) echo "6장 분석·애플리케이션 통합 — Athena, Redshift, EMR, Glue, Kinesis, SQS(표준·FIFO·DLQ), SNS 팬아웃, Amazon MQ, API Gateway, Step Functions, EventBridge" ;;
  7) echo "7장 보안 서비스·관리·거버넌스 — Cognito, IAM Identity Center, Directory Service, KMS, Secrets Manager, ACM, WAF·Shield·Firewall Manager, GuardDuty·Macie·Inspector, Organizations, CloudWatch, CloudTrail, Config, Systems Manager" ;;
  8) echo "8장 네트워크 — Route 53 라우팅 정책, VPC·서브넷·라우팅, NAT Gateway, Security Group vs NACL, VPC 피어링, VPN·Direct Connect, Transit Gateway, VPC 엔드포인트(게이트웨이·인터페이스), 데이터 전송 비용" ;;
  9) echo "9장 자동화·컨테이너·서버리스 — CloudFormation, ECS, EKS, Fargate, Lambda, Elastic Beanstalk, AWS Batch" ;;
  10) echo "10장 재해 복구·비용 — DR 전략(백업·복원, 파일럿 라이트, 웜 스탠바이, 멀티 사이트)과 RTO/RPO, 비용 최적화 도구(Cost Explorer, Budgets, Trusted Advisor), 주요 ML 서비스 이름과 용도" ;;
  *) echo "실전 — 1~10장 전 범위. 여러 서비스를 함께 고르는 복합 상황형 문제 위주" ;;
  esac
}

# AWS 자격증 (Solutions Architect – Associate 준비)
# 지금 공부 중인 장(aws/PROGRESS의 숫자, aws/README.md 로드맵 기준 1~10)의 범위에서 만든다. 0이면 실전 단계 — 전 범위 섞어서
# 진도 자동 변경: AWS_FROM부터 센 주차에 맞춰 aws/PROGRESS를 올린다 (aws/README.md 8주 계획).
# 1주 1장, 2주 2장, 3주 3·4장, 4주 5·6장, 5주 7·8장, 6주 9·10장, 7주부터 실전(0).
# 두 장을 보는 주는 앞 3일이 첫 장, 뒤 4일이 둘째 장. 올리기만 하고 내리지는 않으므로
# "N장 시작"으로 먼저 넘겨 둔 진도는 유지된다. AWS_AUTO_PROGRESS=0으로 끈다.
aws_scheduled_chapter() {
  local days=$(( ( $(date -j -f "%Y-%m-%d" "$1" +%s) - $(date -j -f "%Y-%m-%d" "$AWS_FROM" +%s) ) / 86400 ))
  local week=$(( days / 7 + 1 )) late=0
  [ $(( days % 7 )) -ge 3 ] && late=1
  case $week in
    1) echo 1 ;;
    2) echo 2 ;;
    3|4|5|6) echo $(( (week - 3) * 2 + 3 + late )) ;;
    *) echo 0 ;;
  esac
}
aws_rank() { [ "$1" = "0" ] && echo 11 || echo "$1"; }
AWS_PROGRESS_NOTE=""
if aws_active "$DATE" && [ "$DATE_OVERRIDDEN" = "0" ] && [ "${AWS_AUTO_PROGRESS:-1}" != "0" ]; then
  cur_ch=$(tr -dc '0-9' < "$BASE_DIR/aws/PROGRESS" 2>/dev/null); cur_ch="${cur_ch:-1}"
  { [ "$cur_ch" -ge 0 ] && [ "$cur_ch" -le 10 ]; } 2>/dev/null || cur_ch=1
  sched_ch=$(aws_scheduled_chapter "$DATE")
  if [ "$(aws_rank "$sched_ch")" -gt "$(aws_rank "$cur_ch")" ]; then
    echo "$sched_ch" > "$BASE_DIR/aws/PROGRESS"
    if [ "$sched_ch" = "0" ]; then
      AWS_PROGRESS_NOTE="📘 AWS 진도가 실전 단계로 넘어갔어요. 전 범위 카드가 열렸어요."
    else
      AWS_PROGRESS_NOTE="📘 AWS 진도가 ${sched_ch}장으로 넘어갔어요. ${sched_ch}장 교재 카드가 열렸어요."
    fi
    echo "[$DATE] AWS 진도 자동 변경: $cur_ch → $sched_ch"
  fi
fi

if aws_active "$DATE" && [ ! -s "$AWS_DIR/${DATE}.md" ]; then
AWS_CH=$(tr -dc '0-9' < "$BASE_DIR/aws/PROGRESS" 2>/dev/null)
AWS_CH="${AWS_CH:-1}"
AWS_AREA=$(aws_area "$AWS_CH")
echo "  AWS 범위: ${AWS_AREA%% —*}"
# 지금 장의 교재 섹션 제목 — 매일 노트가 교재 설명을 그대로 반복하지 않게 한다
AWS_GUIDE_TITLES=$(grep -h '^### ' "$BASE_DIR/aws/guide/$(printf '%02d' "$AWS_CH" 2>/dev/null)"-*.md 2>/dev/null | grep -v '^### Q[0-9]' | sed 's/^### /- /')
run_claude "$AWS_DIR/$AWS_FILE" "AWS" <<EOF
${PREAMBLE}오늘($DATE) AWS Certified Solutions Architect – Associate 시험 대비 학습 노트 2개를 한국어 마크다운으로 작성해주세요.

독자: Spring Boot 백엔드 개발자. 애플리케이션 개발은 익숙하지만 AWS 인프라는 입문~초급이고, 이 자격증을 준비 중.
지금 공부 중인 범위: $AWS_AREA
이 범위 안에서 시험에 자주 나오는 개념 2개를 고르세요. 특히 "A와 B 중 무엇을 고르나"처럼 헷갈리기 쉬운 비교를 우선합니다.

작성 가이드:
- 쉽게 설명. AWS 용어는 처음 나올 때 괄호로 한 줄 풀이하고, 가능하면 온프레미스나 Spring 개념에 빗대어 설명.
- 필요하면 짧은 표·다이어그램·AWS CLI/설정 예시를 넣되, 콘솔 클릭 순서 안내는 금지.
- 수치(한도, 기간, 가격 등)는 확실한 공식 값만 쓰고, 불확실하면 쓰지 말 것. 지어낸 사례·수치 금지.
- 항목당 약 1,200자 이내.
- 본문 안에 ### 소제목 금지 (소제목이 필요하면 **굵은 글씨**).

최근에 이미 다룬 주제이므로 반드시 제외해주세요 (같은 서비스의 같은 개념을 다른 각도로 다시 다루는 것도 중복으로 간주):
${RECENT_AWS:-없음}

아래는 독자가 읽는 교재에 이미 있는 섹션입니다. 같은 설명을 반복하지 말고, 교재가 다루지 않은 세부 비교·함정·구체적 상황을 골라 주세요:
${AWS_GUIDE_TITLES:-없음}

형식 (항목 사이는 --- 로 구분, 마지막 항목 뒤에는 --- 없음):
### 제목 (한 줄, 40자 이내. 번호·접두어·부제·대시 금지)
개념 설명 (예시 포함)

**시험 포인트**
- 시험에서 정답을 가르는 핵심 사실 2~4개

**예상 문제**
시험과 비슷한 상황형 문제 1개와 보기 A~D

<details><summary>정답 보기</summary>

정답: X — 한두 문장 해설 (오답이 왜 틀렸는지 포함)

</details>

> 💡 **왜 중요한가**: 한 문장
EOF
elif aws_active "$DATE"; then
echo "⊙ AWS 이미 존재 — 건너뜀"
fi

# AWS 누적 문제 세트: 마지막 세트(없으면 AWS_FROM) 이후 7일이 지났으면 1장~지금 장 범위에서 10문제를 만든다.
# 요일이 아니라 간격으로 판단해서 Mac이 꺼져 있던 날이 끼어도 다음 실행 때 만들어진다. 오늘 실행에서만 (백필 실행 제외)
if aws_active "$DATE" && [ "$DATE_OVERRIDDEN" = "0" ] && [ ! -f "$AUTH_FAIL_FLAG" ]; then
  AWS_PRACTICE_DIR="$BASE_DIR/aws/practice"
  last_practice=$(ls "$AWS_PRACTICE_DIR"/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].md 2>/dev/null | tail -1 | xargs -I{} basename {} .md)
  practice_due=$(date -j -f "%Y-%m-%d" -v+"${AWS_PRACTICE_EVERY:-7}"d "${last_practice:-$AWS_FROM}" +%Y-%m-%d)
  if [[ ! "$DATE" < "$practice_due" ]]; then
    P_CH=$(tr -dc '0-9' < "$BASE_DIR/aws/PROGRESS" 2>/dev/null); P_CH="${P_CH:-1}"
    if [ "$P_CH" -ge 1 ] && [ "$P_CH" -le 10 ]; then P_RANGE="1장~${P_CH}장"; P_MAX="$P_CH"; else P_RANGE="1장~10장 전 범위"; P_MAX=10; fi
    # 범위에 드는 장의 주제와, 이미 낸 문제 제목(장별 연습 문제 + 지난 세트)
    P_TOPICS=$(for n in $(seq 1 "$P_MAX"); do echo "- $(aws_area "$n")"; done)
    P_ASKED=$( { for n in $(seq 1 "$P_MAX"); do grep -h '^### ' "$BASE_DIR/aws/guide/$(printf '%02d' "$n")"-*-quiz.md 2>/dev/null; done; grep -h '^### ' "$AWS_PRACTICE_DIR"/*.md 2>/dev/null; } | sed 's/^### \(Q[0-9]*\. \)\{0,1\}/- /')
    mkdir -p "$AWS_PRACTICE_DIR"
    echo "  AWS 누적 문제 세트: $P_RANGE"
    run_claude "$AWS_PRACTICE_DIR/${DATE}.md" "AWS 누적 문제" <<EOF
${PREAMBLE}AWS Certified Solutions Architect – Associate 시험 대비 누적 복습 문제 10개를 한국어 마크다운으로 작성해주세요.

독자: Spring Boot 백엔드 개발자, AWS 입문~초급. 아래 범위까지 공부했습니다.
출제 범위 ($P_RANGE):
${P_TOPICS:-$P_RANGE}

출제 가이드:
- 실제 시험처럼 상황을 주고 보기 A~D 중 하나를 고르는 문제. 문제마다 정답을 가르는 조건 키워드(가장 비용 효율적인 / 운영 부담이 가장 적은 / 가장 안전한 / 가장 빠르게 복구)를 넣을 것.
- 범위 안의 장을 고르게 섞고, 가능하면 두 장 이상의 서비스가 함께 나오는 복합 상황을 포함.
- 범위 밖 서비스가 정답이 되는 문제는 금지. 정답은 조건에 대해 하나로 명확해야 함.
- 수치(한도, 기간, 가격)는 확실한 공식 값만. 불확실하면 쓰지 말 것.

이미 낸 문제이므로 같은 상황·같은 판단 포인트를 반복하지 마세요:
${P_ASKED:-없음}

형식 (문제 사이는 --- 로 구분, 마지막 문제 뒤에는 --- 없음):
### 문제를 한 줄로 요약한 질문 (40자 이내, 번호 금지, 물음표로 끝남)
상황 설명 2~4문장

- A. 보기
- B. 보기
- C. 보기
- D. 보기

<details><summary>정답 보기</summary>

정답: X — 왜 정답인지와 오답이 틀린 이유 (2~3문장)

</details>

> 💡 **핵심**: 한 문장
EOF
  fi
fi

echo "[$DATE] 다이제스트 생성 완료!"

# 학습 앱 데이터(app/items.json) 갱신 — 실패해도 다이제스트 커밋은 진행
node "$BASE_DIR/app/build-data.mjs" || echo "[$DATE] ⚠ app/items.json 갱신 실패"

# Git commit & push (SKIP_GIT=1이면 스킵 — regenerate-broken.sh에서 배치 처리용)
if [ "${SKIP_GIT:-0}" != "1" ]; then
  cd "$BASE_DIR"
  git add .
  git commit -m "Daily tech digest - $DATE ($JAVA_FILE)"
  git push origin main
  echo "[$DATE] GitHub push 완료!"
else
  echo "[$DATE] SKIP_GIT=1 — 커밋/푸시 스킵"
fi

# Telegram 알림: 오늘 제목 목록과 실패한 카테고리를 보낸다 (백필 실행·SKIP_GIT 실행에서는 보내지 않음)
if [ "$DATE_OVERRIDDEN" = "0" ] && [ "${SKIP_GIT:-0}" != "1" ]; then
  NOTE=""
  ALERT=""
  if [ "$BACKFILLED" = "1" ] && [ ! -f "$AUTH_FAIL_FLAG" ]; then
    NOTE="↺ 지난 며칠의 누락분도 함께 채웠어요."
  fi
  [ -f "$AUTH_FAIL_FLAG" ] && ALERT="🔑 Claude 로그인이 만료돼 생성을 멈췄어요. 터미널에서 claude 실행 후 /login 하면 다음 실행 때 자동으로 채워집니다."
  if [ -n "$AWS_PROGRESS_NOTE" ]; then
    [ -n "$NOTE" ] && NOTE="$NOTE"$'\n\n'"$AWS_PROGRESS_NOTE" || NOTE="$AWS_PROGRESS_NOTE"
  fi
  DIGEST_ALERT="$ALERT" bash "$BASE_DIR/notify-telegram.sh" "$DATE" "$NOTE"
fi

[ "$OWN_AUTH_FLAG" = "1" ] && rm -f "$AUTH_FAIL_FLAG"
