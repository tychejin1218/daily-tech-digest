6장. 분석·애플리케이션 통합 — 분석 서비스는 "언제 무엇을 고르나"를, 통합 서비스는 "서비스 사이를 어떻게 느슨하게 잇나(디커플링)"를 묻는다. 읽은 뒤 [연습 문제](06-analytics-integration-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [Athena란](https://docs.aws.amazon.com/athena/latest/ug/what-is.html) · [Athena 성능 튜닝](https://docs.aws.amazon.com/athena/latest/ug/performance-tuning.html) · [Redshift란](https://docs.aws.amazon.com/redshift/latest/mgmt/welcome.html) · [EMR이란](https://docs.aws.amazon.com/emr/latest/ManagementGuide/emr-what-is-emr.html)
- [Glue란](https://docs.aws.amazon.com/glue/latest/dg/what-is-glue.html) · [Lake Formation이란](https://docs.aws.amazon.com/lake-formation/latest/dg/what-is-lake-formation.html) · [OpenSearch Service란](https://docs.aws.amazon.com/opensearch-service/latest/developerguide/what-is.html)
- [Kinesis Data Streams란](https://docs.aws.amazon.com/streams/latest/dev/introduction.html) · [Amazon Data Firehose란](https://docs.aws.amazon.com/firehose/latest/dev/what-is-this-service.html)
- [SQS란](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/welcome.html) · [가시성 타임아웃](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-visibility-timeout.html) · [배달 못한 편지 대기열(DLQ)](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-dead-letter-queues.html) · [SQS 메시지 할당량](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/quotas-messages.html) · [SQS FAQ](https://aws.amazon.com/sqs/faqs/)
- [SNS란](https://docs.aws.amazon.com/sns/latest/dg/welcome.html) · [SNS 메시지 필터링](https://docs.aws.amazon.com/sns/latest/dg/sns-message-filtering.html) · [Amazon MQ란](https://docs.aws.amazon.com/amazon-mq/latest/developer-guide/welcome.html)
- [EventBridge란](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-what-is.html) · [API Gateway란](https://docs.aws.amazon.com/apigateway/latest/developerguide/welcome.html) · [REST API와 HTTP API 선택](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-vs-rest.html) · [Step Functions란](https://docs.aws.amazon.com/step-functions/latest/dg/welcome.html) · [AppFlow란](https://docs.aws.amazon.com/appflow/latest/userguide/what-is-appflow.html)

### 분석 서비스 구별표: 언제 무엇을 고르나

분석 영역은 서비스 내부를 깊이 묻지 않는다. 문제에 나온 상황에 **어느 서비스가 맞는지**만 고르면 된다. 먼저 전체 흐름을 잡는다. 데이터는 보통 "수집 → 저장(S3 데이터 레이크) → 가공(ETL) → 조회·분석 → 시각화" 순서로 흐른다. **데이터 레이크**는 원본 데이터를 형식 그대로 한곳(주로 S3)에 모아 두는 저장소이고, **ETL**(Extract·Transform·Load)은 데이터를 꺼내 가공해 다른 곳에 싣는 작업이다.

| 서비스 | 하는 일 | 서버 관리 | 문제 키워드 |
|---|---|---|---|
| **Amazon Athena** | S3에 있는 파일을 그 자리에서 표준 SQL로 조회 | 없음(서버리스) | S3 로그를 가끔 조회, 임시(ad-hoc) 쿼리, 인프라 관리 없이 |
| **Amazon Redshift** | 데이터 웨어하우스(분석용으로 정리한 대용량 관계형 저장소) | 클러스터 또는 서버리스 | 대량 정형 데이터의 복잡한 조인·집계, 정기 리포트, BI |
| **Amazon EMR** | Hadoop·Spark 같은 오픈 소스 빅데이터 프레임워크를 관리형 클러스터로 실행 | 클러스터 | 기존 Hadoop·Spark 작업 이전, 프레임워크를 직접 제어 |
| **AWS Glue** | 서버리스 ETL + 데이터 카탈로그(테이블 정의 모음) | 없음(서버리스) | 스키마 자동 탐지(크롤러), CSV를 Parquet로 변환, ETL 작업 |
| **AWS Lake Formation** | S3 데이터 레이크를 쉽게 구성하고 권한을 중앙에서 관리 | 없음 | 데이터 레이크의 열·행 단위 세밀한 접근 제어 |
| **Amazon QuickSight** | BI 대시보드·시각화 | 없음(서버리스) | 경영진용 대시보드, 차트 |
| **Amazon OpenSearch Service** | 검색·로그 분석 엔진(Elasticsearch 계열) | 도메인(클러스터) 또는 서버리스 | 전문(full-text) 검색, 로그 실시간 탐색·시각화 |
| **Amazon Kinesis Data Streams** | 실시간 스트리밍 데이터를 받아 보관, 여러 소비자가 읽음 | 샤드 용량 | 실시간 처리, 재처리, 순서 |
| **Amazon Data Firehose** | 스트리밍 데이터를 S3·Redshift·OpenSearch 등으로 자동 적재 | 없음 | 저장소로 전달만, 운영 부담 최소 |

QuickSight는 현재 AWS Quick이라는 제품군 안의 Quick Sight로 이름이 바뀌었지만, 시험 문제에는 QuickSight로 나올 수 있다.

헷갈리는 쌍은 이렇게 가른다.

- **Athena vs Redshift**: 데이터를 옮기지 않고 S3에서 바로, 가끔 조회하면 Athena. 데이터를 적재해 두고 무거운 조인·집계를 반복해서 빠르게 돌리면 Redshift.
- **Glue vs EMR**: 서버 없이 ETL만 하면 Glue. 기존 Hadoop·Spark 생태계를 그대로 옮기거나 클러스터를 세밀하게 제어하려면 EMR.
- **OpenSearch vs Athena**: 로그에서 키워드를 실시간으로 검색하고 대시보드로 보면 OpenSearch. 쌓인 로그 파일을 SQL로 집계하면 Athena.

> 💡 **정리**: S3를 SQL로 바로 조회하면 Athena, 대규모 웨어하우스는 Redshift, Hadoop·Spark는 EMR, 서버리스 ETL과 카탈로그는 Glue, 대시보드는 QuickSight, 검색은 OpenSearch다.

### Athena·Redshift·Glue로 S3 데이터 분석하기

세 서비스는 따로 나오기도 하지만 하나의 파이프라인으로 묶여 나오는 경우가 많다.

**Athena**: 테이블 정의(어느 S3 경로에 어떤 컬럼이 있는지)만 등록하면 SQL을 쓸 수 있다. 데이터를 불러오는 과정도, 켜 두는 서버도 없다.

```sql
SELECT status, count(*) AS cnt
FROM alb_logs
WHERE year = '2026' AND month = '12'   -- 파티션 컬럼으로 스캔 범위를 줄인다
GROUP BY status;
```

요금은 **쿼리가 스캔한 데이터 양**에 비례한다. 그래서 "Athena 비용을 줄이려면"이라는 문제의 답은 스캔량을 줄이는 방법 세 가지다.

1. **컬럼형 포맷**(Parquet, ORC)으로 저장한다. 필요한 컬럼만 읽는다
2. **파티션**(날짜·리전 같은 값으로 S3 경로를 나누는 것)을 나눈다. `WHERE` 조건에 맞는 경로만 읽는다
3. **압축**한다

ALB 액세스 로그, CloudTrail 로그, VPC 흐름 로그처럼 S3에 쌓이는 로그를 분석하는 데 가장 흔히 쓴다.

**Glue**: Athena가 읽을 테이블 정의를 만들어 주고 데이터를 가공한다.

- **크롤러**: S3나 DB를 훑어 스키마를 추론하고 **Glue 데이터 카탈로그**에 테이블로 등록한다. Athena, Redshift Spectrum, EMR이 이 카탈로그를 함께 쓴다
- **ETL 작업**: 서버리스 Spark로 데이터를 변환한다. CSV·JSON을 Parquet로 바꾸는 작업이 전형적이다
- **작업 북마크**: 이미 처리한 데이터를 기억해 다음 실행 때 새 데이터만 처리한다

**Redshift**: 컬럼형 저장과 병렬 처리로 대량 데이터의 집계를 빠르게 하는 데이터 웨어하우스다. 운영 DB(RDS)는 주문 한 건을 빠르게 읽고 쓰는 일(OLTP)에 맞고, Redshift는 몇 년 치 주문을 한꺼번에 집계하는 일(OLAP)에 맞는다. 운영 DB에 통계 쿼리를 돌려 서비스가 느려지는 상황을 분리하는 것이다.

- **Redshift Spectrum**: Redshift에 적재하지 않은 S3 데이터를 Redshift SQL로 함께 조회한다. 자주 쓰는 데이터는 Redshift에, 오래된 데이터는 S3에 두고 한 쿼리로 묶을 수 있다
- **Redshift Serverless**: 클러스터 크기를 정하지 않고 쓴 만큼 과금한다
- 스냅샷을 다른 리전으로 자동 복사하도록 설정해 재해 복구에 쓴다

**전형적인 파이프라인**: 원본 로그가 S3에 쌓인다 → Glue 크롤러가 카탈로그에 등록한다 → Glue ETL이 Parquet로 바꾸고 파티션을 나눈다 → Athena로 조회한다 → QuickSight로 시각화한다. 전 과정에 관리할 서버가 없다는 점이 "운영 부담이 가장 적은" 조건의 답이 되는 이유다.

> 💡 **정리**: Athena 비용은 스캔량이므로 Parquet·파티션·압축으로 줄이고, 스키마 등록과 변환은 Glue, 반복되는 무거운 집계는 Redshift로 보낸다.

### Kinesis Data Streams와 Data Firehose 구별하기

**스트리밍 데이터**는 클릭 로그, IoT 센서 값, 앱 이벤트처럼 끊임없이 흘러 들어오는 데이터다. 이름이 비슷한 두 서비스의 역할을 구별하는 문제가 자주 나온다.

**Kinesis Data Streams**: 스트림 데이터를 받아 일정 기간 **보관**하고, 소비자 애플리케이션이 읽어 가게 한다. Kafka를 써 봤다면 대응이 쉽다.

| Kinesis Data Streams | Kafka |
|---|---|
| 스트림 | 토픽 |
| 샤드(Shard) | 파티션 |
| 파티션 키 | 메시지 키 (같은 키는 같은 샤드로 가서 순서가 유지된다) |
| 보존 기간 (기본 24시간, 최대 365일) | 리텐션 |

- 읽어도 데이터가 지워지지 않는다. 여러 소비자가 같은 데이터를 각자 읽을 수 있고, 과거 시점부터 **다시 읽기(재처리)** 가 된다
- 용량은 샤드 수로 정하는 프로비저닝 모드와 자동으로 늘고 주는 온디맨드 모드가 있다
- 소비자(Lambda, EC2 앱 등)를 **직접 만들어야** 한다

**Amazon Data Firehose**(옛 이름 Kinesis Data Firehose): 스트림 데이터를 받아 **목적지로 실어 나르기만** 하는 완전관리형 서비스다. 소비자 코드를 짜지 않는다.

- 목적지: S3, Redshift, OpenSearch Service, Splunk, HTTP 엔드포인트 등
- 일정 크기나 시간만큼 모아서(버퍼링) 보내므로 **거의 실시간**(near real-time)이다
- 전달 전에 Lambda로 변환하거나 Parquet·ORC로 형식을 바꿀 수 있다
- 데이터를 보관하지 않으므로 재처리는 없다. 용량은 자동으로 조정된다

| 항목 | Kinesis Data Streams | Amazon Data Firehose |
|---|---|---|
| 역할 | 수집 + 보관, 소비자가 읽어 처리 | 목적지로 적재 |
| 지연 | 실시간 | 거의 실시간 (버퍼링) |
| 소비자 코드 | 필요 | 불필요 |
| 재처리 | 가능 (보존 기간 안) | 불가 |
| 용량 관리 | 샤드 (또는 온디맨드) | 자동 |

둘은 이어서 쓰기도 한다. Data Streams로 받아 실시간 처리를 하면서, 같은 스트림을 Firehose가 읽어 S3에 원본을 쌓는다.

함께 나오는 이름 두 개도 알아 둔다. **Amazon Managed Service for Apache Flink**(옛 이름 Kinesis Data Analytics)는 스트림 데이터를 실시간으로 집계·분석하고, **Amazon MSK**는 관리형 Apache Kafka라서 "기존 Kafka 애플리케이션을 그대로 옮긴다"는 조건의 답이다.

> 💡 **정리**: 실시간 처리·재처리·여러 소비자가 필요하면 Kinesis Data Streams, S3·Redshift·OpenSearch로 싣기만 하면 되고 운영을 줄이려면 Data Firehose다.

### 디커플링과 SQS 표준 큐·FIFO 큐

주문 서비스가 결제·재고·알림 서비스를 차례로 **동기 호출**하면, 뒤쪽 하나가 느려지거나 죽을 때 주문 전체가 실패한다. 트래픽이 몰리면 가장 느린 서비스가 전체 처리량을 정한다. **디커플링**(서비스 사이의 직접 의존을 끊는 것)은 중간에 큐를 두어 이 문제를 푼다. 보내는 쪽은 큐에 넣고 바로 응답하고, 받는 쪽은 자기 속도로 꺼내 처리한다.

Spring에서 `@Async`나 `ApplicationEventPublisher`로 처리를 뒤로 미루는 것과 같은 발상이다. 다만 그건 같은 JVM 메모리 안이라 서버가 죽으면 작업이 사라진다. 큐는 메시지를 서버 밖에 **내구성 있게 보관**하므로 소비자가 죽어도 메시지가 남고, 소비자 수를 늘려 처리량을 키울 수 있다.

**Amazon SQS**(Simple Queue Service)는 완전관리형 메시지 큐다. 생산자가 메시지를 넣고, 소비자가 **폴링**(가져가기 요청)으로 꺼내 처리한 뒤 **삭제**한다. `@KafkaListener`나 `@JmsListener`처럼 Spring Cloud AWS의 `@SqsListener`로 받는다.

```java
@SqsListener("order-created")
public void handle(OrderCreated event) {
    // 처리에 성공하면 메시지가 삭제된다. 예외가 나면 큐에 남아 다시 전달된다
}
```

- 메시지 보존 기간은 기본 4일, 최대 14일이다. 그 안에 처리되지 않으면 사라진다
- 메시지 하나의 최대 크기는 1MiB다. 더 큰 데이터는 S3에 두고 메시지에는 위치만 담는다
- 소비자가 EC2라면 큐에 쌓인 메시지 수(`ApproximateNumberOfMessagesVisible` 지표)를 기준으로 Auto Scaling을 건다. "큐 길이에 따라 워커 수 조정"이 정답 패턴이다
- Lambda를 소비자로 직접 연결할 수도 있다

**큐 종류**

| 항목 | 표준 큐 | FIFO 큐 |
|---|---|---|
| 순서 | 최선 노력(바뀔 수 있다) | **보장** (메시지 그룹 안에서) |
| 전달 | 최소 한 번 (중복될 수 있다) | 정확히 한 번 처리 (중복 제거) |
| 처리량 | 거의 무제한 | 제한이 있다 (기본 초당 300건의 API 호출, 배치로 묶으면 초당 3,000개 메시지. 높은 처리량 모드로 더 늘릴 수 있다) |
| 이름 | 자유 | `.fifo`로 끝나야 한다 |

- 표준 큐는 같은 메시지가 두 번 올 수 있으므로 소비자를 **멱등**(같은 요청을 여러 번 처리해도 결과가 같게)하게 만든다
- FIFO 큐는 **메시지 그룹 ID**가 같은 메시지끼리 순서를 지킨다. 주문 ID를 그룹 ID로 쓰면 주문별 순서는 지키면서 서로 다른 주문은 병렬로 처리된다. **중복 제거 ID**가 같은 메시지는 5분 안에 다시 보내도 한 번만 받아들인다

"순서 보장", "중복 없이 정확히 한 번"이 나오면 FIFO, "최대 처리량"이 조건이고 순서가 상관없으면 표준이다.

> 💡 **정리**: 큐는 생산자와 소비자의 속도·장애를 분리하고, 순서와 중복 제거가 필요하면 FIFO 큐, 처리량이 우선이면 표준 큐다.

### SQS 가시성 타임아웃·DLQ·롱 폴링·지연 큐

SQS의 세부 설정 네 가지는 증상과 짝지어 외운다.

**가시성 타임아웃(Visibility Timeout)**: 소비자가 메시지를 가져가면 그 메시지는 삭제되는 게 아니라 일정 시간 **다른 소비자에게 안 보이게** 숨겨진다. 소비자가 그 시간 안에 처리를 끝내고 삭제하면 끝이고, 삭제하지 못하면(소비자가 죽었거나 처리가 늦으면) 메시지가 다시 보이게 되어 다른 소비자가 가져간다.

- 기본 30초, 최대 12시간
- 처리 시간이 타임아웃보다 길면 **같은 메시지가 두 번 처리된다**. 해결책은 타임아웃을 처리 시간보다 길게 잡는 것
- 반대로 너무 길면 소비자가 죽었을 때 재처리가 그만큼 늦어진다

**DLQ(Dead-Letter Queue, 배달 못한 편지 대기열)**: 계속 실패하는 메시지를 따로 빼 두는 큐다. 원본 큐에 "최대 수신 횟수"를 정해 두면, 그 횟수만큼 받아 갔는데도 삭제되지 않은 메시지가 DLQ로 옮겨진다.

- 형식이 잘못된 메시지 하나가 무한히 재시도되며 큐를 막는 상황("독약 메시지")을 끊는다
- DLQ에 쌓인 메시지를 보고 원인을 분석한 뒤, 원본 큐로 다시 보낼 수 있다(리드라이브)
- FIFO 큐의 DLQ는 FIFO 큐, 표준 큐의 DLQ는 표준 큐여야 한다
- DLQ의 메시지 수에 CloudWatch 경보를 걸어 두면 실패를 바로 안다

**롱 폴링(Long Polling)**: 큐가 비어 있을 때 바로 빈 응답을 돌려주지 않고 메시지가 올 때까지 최대 20초 기다린다.

```bash
aws sqs receive-message --queue-url "$QUEUE_URL" --wait-time-seconds 20
```

빈 응답만 받는 API 호출이 줄어 **비용이 줄고** 메시지도 더 빨리 받는다. "SQS 호출 비용을 줄이려면", "빈 응답이 많다"는 문제의 답이다. 반대말은 기다리지 않는 쇼트 폴링이다.

**지연 큐(Delay Queue)**: 큐에 들어온 메시지를 정한 시간(최대 15분) 동안 소비자에게 보이지 않게 한다. 큐 전체가 아니라 메시지마다 다르게 주려면 메시지 타이머를 쓴다. "주문 후 몇 분 뒤에 처리 시작" 같은 요구에 쓴다.

| 증상·요구 | 설정 |
|---|---|
| 같은 메시지가 여러 번 처리된다 | 가시성 타임아웃을 처리 시간보다 길게 |
| 실패하는 메시지가 계속 재시도된다 | DLQ + 최대 수신 횟수 |
| 빈 응답이 많아 비용이 든다 | 롱 폴링 |
| 메시지를 일정 시간 뒤에 처리 | 지연 큐 / 메시지 타이머 |

> 💡 **정리**: 중복 처리는 가시성 타임아웃, 반복 실패는 DLQ, 빈 폴링 비용은 롱 폴링, 늦게 처리는 지연 큐로 푼다.

### SNS 팬아웃과 필터 정책

**Amazon SNS**(Simple Notification Service)는 발행/구독(pub/sub) 서비스다. 발행자가 **토픽**에 메시지를 한 번 보내면, 그 토픽을 구독한 모든 대상에게 SNS가 **밀어 넣어 준다**(푸시). SQS는 소비자 하나가 꺼내 가는 1:1 구조이고, SNS는 여러 구독자에게 퍼지는 1:N 구조다. Spring의 `ApplicationEventPublisher`에 리스너가 여러 개 붙은 모습을 서비스 밖으로 꺼낸 것이다.

구독자가 될 수 있는 대상은 SQS 큐, Lambda 함수, HTTP/HTTPS 엔드포인트, 이메일, SMS, 모바일 푸시, Data Firehose다. SNS는 메시지를 보관하지 않으므로, 구독자가 받지 못하면 재시도 후 사라진다.

**팬아웃(Fan-out) 패턴**: SNS 토픽 하나에 SQS 큐 여러 개를 구독시키는 구성이다. 시험에 가장 자주 나오는 통합 패턴이다.

```text
주문 서비스 ──> SNS 토픽(order-created) ──┬─> SQS 큐(재고)  ──> 재고 서비스
                                          ├─> SQS 큐(알림)  ──> 알림 서비스
                                          └─> SQS 큐(정산)  ──> 정산 서비스
```

- 주문 서비스는 토픽에 한 번만 발행한다. 새 소비자가 생겨도 큐 하나를 더 구독시키면 되고 주문 서비스 코드는 그대로다
- 각 서비스가 **자기 큐**를 가지므로, 한 서비스가 느리거나 죽어도 메시지가 그 큐에 남고 다른 서비스에 영향이 없다
- SNS에서 Lambda나 HTTP로 직접 보내는 것보다 중간에 SQS를 두는 쪽이 유실에 강하다
- S3 이벤트 알림처럼 한 이벤트를 여러 곳에서 처리해야 할 때도 SNS로 받아 팬아웃한다

**필터 정책**: 구독마다 "어떤 메시지만 받을지"를 JSON으로 적는다. 발행자가 구독자를 신경 쓰지 않고도 구독자별로 필요한 메시지만 간다.

```json
{
  "eventType": ["order_cancelled"],
  "amount": [{ "numeric": [">=", 100000] }]
}
```

위 정책이 붙은 구독은 취소된 주문 중 금액이 10만 이상인 메시지만 받는다. 필터가 없으면 토픽의 모든 메시지를 받는다.

**FIFO 토픽**: 순서 보장과 중복 제거가 필요한 팬아웃에 쓴다. SQS FIFO 큐와 묶어 "순서를 지키는 팬아웃"을 만든다.

> 💡 **정리**: 한 이벤트를 여러 서비스가 각자 처리하면 SNS 토픽 + 서비스별 SQS 큐(팬아웃)이고, 구독자별로 골라 받게 하려면 필터 정책이다.

### EventBridge 규칙·스케줄·이벤트 버스

**Amazon EventBridge**(옛 이름 CloudWatch Events)는 이벤트를 받아 **규칙**에 맞는 **대상**으로 보내는 서버리스 이벤트 라우터다. SNS와 닮았지만 이벤트의 출처와 필터링 능력이 다르다.

**이벤트 버스**: 이벤트가 들어오는 통로다.

| 버스 | 들어오는 이벤트 |
|---|---|
| 기본(default) 버스 | **AWS 서비스**가 내는 이벤트 (EC2 상태 변경, S3 객체 생성, CodePipeline 실패 등) |
| 사용자 지정 버스 | 내 애플리케이션이 보내는 이벤트 |
| 파트너 버스 | **SaaS 파트너**(Zendesk, Datadog 등)가 보내는 이벤트 |

리소스 기반 정책으로 다른 계정의 버스에 이벤트를 보낼 수 있어, 여러 계정의 이벤트를 한 계정으로 모으는 구성도 된다.

**규칙**: 두 종류다.

1. **이벤트 패턴 규칙**: 이벤트 JSON의 내용이 패턴과 맞으면 대상으로 보낸다

```json
{
  "source": ["aws.ec2"],
  "detail-type": ["EC2 Instance State-change Notification"],
  "detail": { "state": ["terminated"] }
}
```

2. **스케줄 규칙**: cron 또는 rate 식으로 정해진 시각·주기에 대상을 실행한다. 서버 없이 쓰는 `@Scheduled`다. "매일 새벽 2시에 Lambda 실행", "업무 시간 외에 개발 EC2 중지"가 전형적이다. 일회성 실행과 시간대 지정까지 되는 EventBridge Scheduler도 있다

**대상**: Lambda, SQS, SNS, Step Functions, ECS 태스크, Kinesis Data Streams, 다른 이벤트 버스 등. 규칙 하나에 대상을 여러 개 걸 수 있다.

**그 밖의 기능**

- **아카이브와 재생**: 지나간 이벤트를 보관했다가 다시 흘려보낸다
- **스키마 레지스트리**: 이벤트 구조를 찾아 코드 바인딩을 만들어 준다

문제에서 EventBridge를 고르는 신호는 "**AWS 리소스의 상태 변화에 반응**", "**SaaS 애플리케이션의 이벤트**", "**정해진 일정에 실행**", "**이벤트 내용에 따라 여러 대상으로 라우팅**"이다.

> 💡 **정리**: AWS 서비스·SaaS·내 앱의 이벤트를 내용 기반 규칙으로 라우팅하거나 cron 일정으로 무언가를 실행하면 EventBridge다.

### SQS vs SNS vs EventBridge vs Kinesis 고르기

네 서비스 모두 "서비스 사이에 메시지를 전달"하지만 모델이 다르다.

| 항목 | SQS | SNS | EventBridge | Kinesis Data Streams |
|---|---|---|---|---|
| 모델 | 큐 (소비자가 꺼내 감) | pub/sub (구독자에게 밀어 줌) | 이벤트 버스 + 규칙 라우팅 | 스트림 (로그처럼 이어 붙임) |
| 소비자 | 메시지 하나는 소비자 하나가 처리 | 모든 구독자 | 규칙에 맞는 대상 | 여러 소비자가 같은 데이터를 각자 |
| 보관 | 최대 14일, 처리하면 삭제 | 보관하지 않는다 | 보관하지 않는다 (아카이브는 선택) | 기본 24시간~최대 365일, 읽어도 남는다 |
| 재처리 | 삭제 후에는 불가 | 불가 | 아카이브 재생 | 가능 |
| 순서 | FIFO 큐에서 보장 | FIFO 토픽에서 보장 | 보장하지 않는다 | 샤드 안에서 보장 |
| 필터링 | 없다 | 구독 필터 정책 | 이벤트 본문 전체 기준의 패턴 | 없다 (소비자가 판단) |

**SQS vs SNS vs EventBridge**

- 작업을 **버퍼에 쌓아 두고** 워커가 자기 속도로 처리, 트래픽 급증 흡수 → **SQS**
- 한 메시지를 **여러 구독자에게 동시에** 전달, 이메일·SMS 알림 → **SNS** (유실 없이 하려면 SNS + SQS 팬아웃)
- **AWS 서비스 이벤트·SaaS 이벤트**, 이벤트 내용에 따른 세밀한 라우팅, **스케줄** → **EventBridge**

**SQS vs Kinesis Data Streams**

- SQS는 **작업 큐**다. 메시지 하나를 워커 하나가 처리하고 지운다. 용량 관리가 없고 단순하다
- Kinesis는 **이벤트 로그**다. 대량의 연속 데이터를 순서대로 쌓고, 여러 애플리케이션이 같은 데이터를 각자 읽으며, 과거 데이터를 다시 읽을 수 있다. 실시간 분석·집계에 맞는다
- Spring 경험으로는 SQS가 RabbitMQ·JMS 큐에, Kinesis가 Kafka 토픽에 가깝다

| 문제에 이런 말이 나오면 | 서비스 |
|---|---|
| 주문 처리를 비동기로, 워커 수를 큐 길이에 맞춰 조정 | SQS |
| 같은 이벤트를 재고·알림·정산이 각각 처리 | SNS + SQS 팬아웃 |
| 운영자에게 이메일·SMS 알림 | SNS |
| EC2 종료·S3 업로드 같은 AWS 이벤트에 반응, 일정 실행 | EventBridge |
| 초당 수만 건의 클릭 로그를 실시간 분석, 재처리 필요 | Kinesis Data Streams |

> 💡 **정리**: 버퍼링은 SQS, 동시 전파는 SNS, AWS·SaaS 이벤트 라우팅과 스케줄은 EventBridge, 대량 실시간 스트림과 재처리는 Kinesis다.

### Amazon MQ: 기존 JMS·AMQP 앱 옮기기

**Amazon MQ**는 오픈 소스 메시지 브로커인 **Apache ActiveMQ**와 **RabbitMQ**를 대신 운영해 주는 관리형 서비스다. SQS·SNS가 AWS 고유 API를 쓰는 클라우드 전용 서비스라면, Amazon MQ는 **업계 표준 프로토콜**을 그대로 지원한다는 점이 존재 이유다.

- 지원하는 표준: JMS(자바 메시징 API), AMQP, MQTT, STOMP, OpenWire 등
- 온프레미스에서 `JmsTemplate`·`@JmsListener`나 Spring AMQP(`RabbitTemplate`·`@RabbitListener`)로 브로커에 붙어 있던 앱은 **브로커 주소만 바꾸면** 된다. SQS로 옮기려면 메시지 송수신 코드를 SQS API에 맞게 다시 써야 한다
- 브로커 인스턴스 위에서 도는 서비스라 SQS·SNS처럼 사실상 무제한으로 확장되지는 않는다. 고가용성은 여러 AZ에 걸친 활성/대기 구성(ActiveMQ)이나 클러스터 구성(RabbitMQ)으로 얻는다

| 상황 | 선택 |
|---|---|
| 새로 만드는 클라우드 네이티브 애플리케이션 | SQS·SNS (서버리스, 확장 걱정 없음) |
| 기존 JMS·AMQP·MQTT 애플리케이션을 **코드 변경 최소로** 이전 | Amazon MQ |
| 기존 Apache Kafka 애플리케이션 이전 | Amazon MSK |

시험에서는 "기존 애플리케이션이 JMS(또는 AMQP, MQTT)를 사용한다", "코드를 다시 쓰고 싶지 않다", "ActiveMQ·RabbitMQ"라는 표현이 Amazon MQ의 신호다. 이런 조건이 없으면 SQS·SNS가 운영 부담이 더 적은 답이다.

> 💡 **정리**: 표준 프로토콜(JMS·AMQP·MQTT)을 쓰는 기존 앱을 그대로 옮기면 Amazon MQ, 새로 만들면 SQS·SNS다.

### API Gateway 유형·스로틀링·캐싱·인증

**Amazon API Gateway**는 API의 정문 역할을 하는 완전관리형 서비스다. 요청을 받아 인증, 요청 수 제한, 캐싱을 처리한 뒤 뒤쪽(Lambda, HTTP 서버, AWS 서비스)으로 넘긴다. Spring Cloud Gateway를 서버 없이 쓰는 것으로 보면 된다. **API Gateway + Lambda + DynamoDB**는 서버리스 API의 대표 조합이다.

**API 유형**

| 유형 | 특징 | 언제 쓰나 |
|---|---|---|
| REST API | 기능이 가장 많다(API 키·사용량 계획, 캐싱, 요청 검증, WAF 연결, 프라이빗 엔드포인트) | 세밀한 제어가 필요할 때 |
| HTTP API | 기능을 줄인 대신 **더 싸고 빠르다**. JWT 권한 부여자 내장 | Lambda·HTTP 백엔드 앞의 단순한 프록시, 비용 최소 |
| WebSocket API | 연결을 유지하는 **양방향** 통신 | 채팅, 실시간 알림 |

**엔드포인트 유형**(REST API): 전 세계 사용자를 위해 CloudFront 엣지를 거치는 **엣지 최적화**, 같은 리전 사용자를 위한 **리전**, VPC 안에서만 부르는 **프라이빗**이 있다.

**스로틀링**: 초당 요청 수와 버스트 한도를 넘는 요청은 `429 Too Many Requests`로 거절해 백엔드를 보호한다. 고객사별로 한도를 다르게 주려면 **사용량 계획 + API 키**를 쓴다(REST API). API 키는 호출자를 구별해 사용량을 세는 용도이지 인증 수단이 아니다.

**캐싱**(REST API): 스테이지(dev·prod 같은 배포 단위)에 캐시를 켜면 같은 요청에 대해 백엔드를 부르지 않고 캐시된 응답을 돌려준다. TTL 기본값은 300초, 최대 3,600초다. "자주 호출되고 잘 안 바뀌는 조회 API의 Lambda 호출·DB 부하를 줄이려면"의 답이다.

**인증 방식**

| 방식 | 설명 | 언제 쓰나 |
|---|---|---|
| IAM 권한 부여 | 호출자가 AWS 자격 증명으로 요청에 서명(SigV4)한다 | AWS 안의 서비스·다른 계정이 호출하는 내부 API |
| Cognito 사용자 풀 권한 부여자 | Cognito가 발급한 토큰을 검증한다 | 앱 사용자가 Cognito로 로그인하는 경우([1장](01-security.md)) |
| Lambda 권한 부여자 | 내가 짠 Lambda가 토큰·헤더를 검사해 허용 여부를 돌려준다 | 외부 IdP 토큰, 자체 인증 로직 |
| 리소스 정책 | 특정 IP·VPC·계정만 호출을 허용한다 | 호출 출처 제한 |

Spring Security 필터가 하던 토큰 검증을 게이트웨이로 올려, 인증되지 않은 요청이 Lambda까지 가지 않게 하는 것이다.

> 💡 **정리**: 기능이 필요하면 REST API, 싸고 단순하면 HTTP API, 양방향이면 WebSocket API이고, 고객별 한도는 사용량 계획, 반복 조회는 캐싱, 인증은 IAM·Cognito·Lambda 권한 부여자 중에서 고른다.

### Step Functions 워크플로와 AppFlow

**AWS Step Functions**는 여러 단계를 순서대로(또는 병렬로, 조건에 따라) 실행하는 흐름을 **상태 머신**으로 정의하고 실행해 주는 서버리스 오케스트레이션(여러 작업의 순서와 흐름을 조율하는 것) 서비스다.

주문 처리를 Lambda 세 개(결제 → 재고 차감 → 배송 요청)로 나눴다고 하자. Lambda가 다음 Lambda를 직접 호출하게 짜면 재시도, 실패 시 보상 처리, 어디까지 진행됐는지 추적하는 코드를 전부 직접 만들어야 한다. Step Functions는 이 흐름 제어를 코드 밖으로 꺼낸다.

```json
{
  "StartAt": "Pay",
  "States": {
    "Pay": {
      "Type": "Task",
      "Resource": "arn:aws:lambda:ap-northeast-2:111111111111:function:pay",
      "Retry": [{ "ErrorEquals": ["States.TaskFailed"], "MaxAttempts": 3 }],
      "Catch": [{ "ErrorEquals": ["States.ALL"], "Next": "CancelOrder" }],
      "Next": "ReserveStock"
    },
    "ReserveStock": { "Type": "Task", "Resource": "arn:aws:lambda:ap-northeast-2:111111111111:function:reserve", "End": true },
    "CancelOrder":  { "Type": "Task", "Resource": "arn:aws:lambda:ap-northeast-2:111111111111:function:cancel", "End": true }
  }
}
```

- 상태 종류: `Task`(작업 실행), `Choice`(분기), `Parallel`(병렬), `Map`(목록의 항목마다 반복), `Wait`(대기)
- 단계별 **재시도**(`Retry`)와 **오류 처리**(`Catch`)를 선언으로 적는다
- 실행 과정이 그림으로 보이고 단계별 입력·출력이 기록된다
- **사람의 승인을 기다리는** 단계를 넣을 수 있다. 승인 결과가 돌아올 때까지 실행이 멈춰 있다
- Lambda뿐 아니라 ECS 태스크, Glue 작업, SQS, SNS, DynamoDB 등 여러 서비스를 직접 호출한다

| 워크플로 유형 | 최대 실행 시간 | 맞는 경우 |
|---|---|---|
| 표준(Standard) | 1년 | 오래 걸리는 업무 흐름, 승인 대기, 실행 이력 감사 |
| 익스프레스(Express) | 5분 | 짧고 매우 자주 실행되는 이벤트 처리 |

Lambda는 한 번 실행에 15분까지만 돌 수 있으므로, "여러 단계에 걸쳐 오래 걸리는 처리"는 Lambda 하나로 해결하지 않고 Step Functions로 엮는다. 문제에서 "여러 Lambda의 실행 순서 조율", "실패 시 재시도와 분기", "사람의 승인", "워크플로 시각화"가 나오면 Step Functions다.

**Amazon AppFlow**: Salesforce, Slack, ServiceNow 같은 **SaaS 애플리케이션과 AWS 서비스(S3, Redshift 등) 사이에 데이터를 코드 없이 옮기는** 완전관리형 통합 서비스다. "Salesforce 데이터를 주기적으로 S3에 가져와 분석"이 나오면 AppFlow다.

> 💡 **정리**: 여러 단계의 순서·분기·재시도·승인 대기를 조율하면 Step Functions이고, SaaS와 AWS 사이의 데이터 전송은 AppFlow다.

### 6장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| S3의 로그를 서버 없이 SQL로 조회 | Athena |
| Athena 쿼리 비용 절감 | Parquet·ORC + 파티션 + 압축 |
| 대량 데이터의 복잡한 집계, 데이터 웨어하우스 | Redshift (S3 데이터까지 함께 조회하면 Redshift Spectrum) |
| 기존 Hadoop·Spark 작업 이전 | EMR |
| 서버리스 ETL, 스키마 자동 탐지, 데이터 카탈로그 | Glue (크롤러, 데이터 카탈로그) |
| 데이터 레이크의 열·행 단위 권한 | Lake Formation |
| 대시보드·시각화 | QuickSight |
| 전문 검색, 로그 실시간 탐색 | OpenSearch Service |
| 실시간 스트림 처리, 재처리, 여러 소비자 | Kinesis Data Streams |
| 스트림을 S3·Redshift·OpenSearch에 적재, 코드 없이 | Amazon Data Firehose |
| 기존 Kafka 애플리케이션 이전 | Amazon MSK |
| 서비스 간 디커플링, 트래픽 급증 흡수 | SQS (큐 길이 기준 Auto Scaling) |
| 순서 보장, 정확히 한 번 처리 | SQS FIFO 큐 |
| 같은 메시지가 중복 처리된다 | 가시성 타임아웃 늘리기 |
| 계속 실패하는 메시지 분리 | DLQ |
| 빈 폴링 줄여 비용 절감 | 롱 폴링 |
| 한 이벤트를 여러 서비스가 각자 처리 | SNS + SQS 팬아웃 |
| 구독자별로 필요한 메시지만 | SNS 필터 정책 |
| AWS 리소스 상태 변화·SaaS 이벤트에 반응, 일정 실행 | EventBridge |
| 기존 JMS·AMQP·MQTT 앱, ActiveMQ·RabbitMQ | Amazon MQ |
| 서버리스 API, 고객별 호출 한도 | API Gateway (사용량 계획 + API 키) |
| 채팅 같은 양방향 실시간 API | API Gateway WebSocket API |
| 여러 Lambda의 순서·분기·재시도·승인 | Step Functions |
| Salesforce 등 SaaS 데이터를 AWS로 | AppFlow |

> 💡 **정리**: 분석 문제는 "데이터가 어디에 있고(S3·스트림) 얼마나 자주 조회하나", 통합 문제는 "쌓아 두나(SQS)·퍼뜨리나(SNS)·라우팅하나(EventBridge)·흘려보내나(Kinesis)"로 가른다.
