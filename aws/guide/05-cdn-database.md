5장. 콘텐츠 전송·데이터베이스 — "빠르게 전달하기"와 "어디에 저장하나"를 묻는 영역으로, 고성능·복원력 문제의 단골이다. 읽은 뒤 [연습 문제](05-cdn-database-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [CloudFront란](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Introduction.html) · [캐시 만료(TTL) 관리](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Expiration.html) · [파일 무효화](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Invalidation.html)
- [S3 오리진 접근 제한(OAC)](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html) · [서명된 URL과 서명된 쿠키](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/PrivateContent.html) · [지리적 제한](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/georestrictions.html)
- [Global Accelerator란](https://docs.aws.amazon.com/global-accelerator/latest/dg/what-is-global-accelerator.html) · [Global Accelerator FAQ](https://aws.amazon.com/global-accelerator/faqs/)
- [RDS란](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Welcome.html) · [다중 AZ 배포](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZ.html) · [읽기 전용 복제본](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.html) · [자동 백업](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.html) · [RDS Proxy](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-proxy.html)
- [Aurora란](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/CHAP_AuroraOverview.html) · [Aurora Global Database](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-global-database.html) · [Aurora Serverless v2](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-serverless-v2.html)
- [ElastiCache란](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/WhatIs.html) · [캐싱 전략](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/Strategies.html)
- [DynamoDB란](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Introduction.html) · [보조 인덱스](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/SecondaryIndexes.html) · [DAX](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/DAX.html) · [DynamoDB FAQ](https://aws.amazon.com/dynamodb/faqs/)
- [DMS란](https://docs.aws.amazon.com/dms/latest/userguide/Welcome.html) · [Schema Conversion Tool](https://docs.aws.amazon.com/SchemaConversionTool/latest/userguide/CHAP_Welcome.html)

### CloudFront 기본: 오리진·캐시 동작·TTL·무효화

**CloudFront**는 AWS의 CDN(Content Delivery Network, 전 세계 여러 곳에 콘텐츠 사본을 두고 사용자와 가까운 곳에서 응답하는 서비스)이다. 사용자의 요청은 가장 가까운 **엣지 로케이션**(CloudFront의 캐시 서버가 있는 거점)으로 가고, 엣지에 사본이 있으면 바로 응답한다. 없을 때만 원본 서버까지 다녀온다. 서울 리전의 서버에 미국 사용자가 매번 오가는 대신 미국 엣지에서 끝나므로 빨라지고, 원본 서버 부하도 줄어든다.

| 용어 | 뜻 |
|---|---|
| 배포(Distribution) | CloudFront 설정 한 벌. `d111111abcdef8.cloudfront.net` 같은 도메인이 생긴다 |
| 오리진(Origin) | 원본 서버. S3 버킷, ALB, EC2, 또는 인터넷에서 접근 가능한 아무 HTTP 서버 |
| 캐시 동작(Cache Behavior) | 경로 패턴별 규칙. `/images/*`는 S3로, `/api/*`는 ALB로 보내고 캐시는 끄는 식 |
| 오리진 그룹 | 주 오리진이 실패하면 보조 오리진으로 넘기는 장애 조치 묶음 |

정적 파일(이미지·JS·CSS)은 S3 오리진, 동적 API는 ALB 오리진으로 나눠 한 배포에 붙이는 구성이 흔하다. 동적 응답은 캐시하지 않더라도 사용자와 엣지 사이 연결이 가까워지고 AWS 내부망을 타므로 이점이 있다.

**TTL과 캐시 키**

- **TTL**(Time To Live, 엣지가 사본을 보관하는 시간)은 캐시 정책의 최소·기본·최대 값과 오리진이 보낸 `Cache-Control` 헤더로 정해진다. 오리진이 헤더를 안 보내면 기본 TTL(기본값 24시간)을 쓴다.
- **캐시 키**는 "같은 응답으로 볼 기준"이다. 기본은 URL 경로이고, 쿼리 문자열·헤더·쿠키를 캐시 키에 넣을수록 캐시 적중률이 떨어진다. 꼭 필요한 값만 넣는다.

**무효화(Invalidation)**: TTL이 끝나기 전에 엣지의 사본을 지우는 기능이다.

```bash
aws cloudfront create-invalidation \
  --distribution-id E1EXAMPLE \
  --paths "/index.html" "/images/*"
```

매달 처음 1,000개 경로까지는 무료이고 그 뒤로는 경로당 요금이 붙는다. 그래서 자주 바뀌는 파일은 무효화보다 **파일 이름에 버전을 넣는 방식**(`app.3f2a1c.js`)이 권장된다. 프런트엔드 빌드 도구가 해시를 붙여 주는 것과 같은 원리다.

**그 밖에 알아 둘 것**

- **가격 등급**(Price Class): 비싼 지역의 엣지를 빼서 비용을 줄이는 설정
- **엣지 함수**: 엣지에서 요청·응답을 가공하는 코드. 헤더 조작·URL 재작성처럼 가벼운 일은 **CloudFront Functions**, 외부 호출이나 무거운 로직이 필요하면 **Lambda@Edge**
- HTTPS 인증서는 ACM에서 발급하되, CloudFront용은 **us-east-1(버지니아 북부) 리전**에서 발급해야 한다(7장에서 다시 다룬다)

> 💡 **정리**: CloudFront는 엣지에 사본을 두는 캐시이고, 경로별 캐시 동작으로 오리진을 나누며, 바뀐 파일은 무효화보다 파일 이름 버전 관리가 싸다.

### CloudFront 콘텐츠 보호: OAC·서명된 URL·지리적 제한

CloudFront를 앞에 뒀는데 S3 주소로 직접 들어올 수 있으면 캐시도 보안 규칙도 우회된다. "CloudFront를 통해서만 접근"을 만드는 방법이 시험에 자주 나온다.

**OAC(Origin Access Control, 오리진 액세스 제어)**: CloudFront가 S3에 요청할 때 서명을 붙이고, S3 버킷 정책은 그 배포에서 온 요청만 허용한다. 버킷은 퍼블릭 액세스를 전부 차단한 채로 둔다.

```json
{
  "Effect": "Allow",
  "Principal": { "Service": "cloudfront.amazonaws.com" },
  "Action": "s3:GetObject",
  "Resource": "arn:aws:s3:::static-files/*",
  "Condition": {
    "StringEquals": {
      "AWS:SourceArn": "arn:aws:cloudfront::111111111111:distribution/E1EXAMPLE"
    }
  }
}
```

옛 방식인 OAI(Origin Access Identity)도 보기에 나올 수 있는데, 지금 권장되는 건 OAC다. OAC는 S3 **정적 웹 사이트 엔드포인트**에는 쓸 수 없다(그 엔드포인트는 일반 HTTP 서버처럼 취급된다).

**서명된 URL과 서명된 쿠키**: 유료 회원처럼 **허가받은 사용자에게만** 콘텐츠를 주는 기능이다. 앱 서버가 만료 시간이 들어간 서명을 만들어 내려 주고, CloudFront가 서명을 검증한다.

| 방식 | 언제 쓰나 |
|---|---|
| 서명된 URL | 파일 **하나**에 대한 접근(다운로드 링크 하나). 쿠키를 못 쓰는 클라이언트 |
| 서명된 쿠키 | 파일 **여러 개**(회원 전용 영역 전체, HLS 동영상 조각들). URL을 바꾸고 싶지 않을 때 |
| S3 미리 서명된 URL | CloudFront를 거치지 않고 S3에 직접 업로드·다운로드를 잠깐 허용할 때 |

**지리적 제한**: 국가 단위 허용 목록 또는 차단 목록으로 접근을 막는다. 저작권 때문에 특정 국가에만 서비스하는 경우가 전형적인 문제다.

**그 밖의 보호 수단**

- 뷰어 프로토콜 정책으로 HTTP를 HTTPS로 리디렉션하거나 HTTPS만 허용
- **AWS WAF**를 배포에 연결해 SQL 인젝션·속도 제한 규칙 적용. DDoS는 Shield Standard가 기본 방어([1장](01-security.md)의 보안 서비스 구별 참고)
- ALB 오리진은 CloudFront만 아는 사용자 지정 헤더를 붙이고 ALB에서 그 헤더를 확인하거나, 보안 그룹에서 CloudFront 관리형 접두사 목록만 허용해 우회를 막는다

> 💡 **정리**: S3를 CloudFront로만 열려면 OAC + 버킷 정책, 허가된 사용자만 보게 하려면 서명된 URL(파일 하나)·서명된 쿠키(여러 파일), 국가 차단은 지리적 제한이다.

### Global Accelerator와 CloudFront 구별하기

**AWS Global Accelerator**는 사용자의 트래픽을 가까운 엣지에서 받아 **AWS 전용 글로벌 네트워크**로 리전의 엔드포인트(ALB, NLB, EC2, 탄력적 IP)까지 실어 나르는 서비스다. 공용 인터넷의 여러 구간을 거치는 대신 AWS 내부망을 타므로 지연과 흔들림이 줄어든다.

핵심 특징은 세 가지다.

1. **고정 애니캐스트 IP**(여러 지점이 같은 IP를 알리고, 가장 가까운 지점이 받는 방식)를 준다. IPv4 기준 2개이고, 뒤쪽 구성이 바뀌어도 이 IP는 그대로다.
2. **TCP와 UDP**를 모두 다룬다. HTTP가 아닌 게임·음성·IoT 프로토콜도 된다.
3. 엔드포인트 상태를 검사해 문제가 생기면 **다른 리전으로 빠르게 넘긴다**. DNS 캐시가 남아 있어도 IP가 같으므로 클라이언트가 바꿀 게 없다.

CloudFront와 둘 다 "엣지를 써서 빠르게"라서 헷갈리지만 하는 일이 다르다.

| 항목 | CloudFront | Global Accelerator |
|---|---|---|
| 하는 일 | 엣지에서 **캐시**해서 응답 | 캐시 없이 **경로를 최적화**해 리전까지 전달 |
| 프로토콜 | HTTP/HTTPS (WebSocket 포함) | TCP/UDP |
| 진입점 | 도메인 이름 (IP는 바뀔 수 있다) | 고정 IP 2개 |
| 맞는 경우 | 이미지·동영상·정적 파일, 캐시 가능한 API | 게임(UDP), VoIP, 고정 IP가 필요한 서비스, 여러 리전 간 빠른 장애 조치 |

문제에서 이런 말을 찾는다.

- "정적 콘텐츠", "캐시", "전 세계 사용자에게 이미지·동영상" → CloudFront
- "UDP", "고정 IP를 방화벽 허용 목록에 등록", "HTTP가 아닌 프로토콜", "리전 장애 시 즉시 전환" → Global Accelerator

Route 53의 지연 시간 기반 라우팅도 가까운 리전으로 보내 주지만, DNS 응답이 클라이언트에 캐시되는 동안에는 장애 조치가 늦어진다(Route 53은 8장에서 다룬다).

> 💡 **정리**: 캐시할 수 있는 HTTP 콘텐츠는 CloudFront, 캐시가 안 되거나 TCP/UDP·고정 IP·빠른 리전 장애 조치가 필요하면 Global Accelerator다.

### RDS 다중 AZ와 읽기 전용 복제본

**Amazon RDS**(Relational Database Service)는 관계형 DB를 대신 운영해 주는 관리형 서비스다. 프로비저닝, OS·DB 패치, 백업, 장애 조치를 AWS가 맡고, 나는 스키마와 쿼리에 집중한다. 지원 엔진은 MySQL, PostgreSQL, MariaDB, Oracle, SQL Server, Db2이고, Aurora는 뒤에서 따로 다룬다. EC2에 DB를 직접 설치하는 것과 달리 OS에 SSH로 들어갈 수 없다(OS 접근이 꼭 필요한 Oracle·SQL Server는 RDS Custom).

Spring Boot 입장에서는 `spring.datasource.url`의 호스트가 RDS 엔드포인트(DNS 이름)로 바뀔 뿐이다.

RDS 문제의 절반은 **다중 AZ**와 **읽기 전용 복제본**을 구별하는 문제다. 둘 다 "DB를 하나 더 둔다"지만 목적이 다르다.

| 항목 | 다중 AZ (Multi-AZ) | 읽기 전용 복제본 (Read Replica) |
|---|---|---|
| 목적 | **고가용성**(장애가 나도 서비스 유지) | **읽기 성능 확장** |
| 복제 방식 | 동기 복제 | 비동기 복제 (약간의 지연이 있다) |
| 대기 DB에서 읽기 | 불가 (다중 AZ 인스턴스 배포 기준) | 가능 |
| 엔드포인트 | 하나. 장애 조치 때 DNS가 대기 DB를 가리키게 바뀐다 | 복제본마다 따로 있다 |
| 장애 시 | **자동** 장애 조치 | 자동으로 넘어가지 않는다. 직접 승격해야 한다 |
| 다른 리전 | 같은 리전의 다른 AZ | 다른 리전에도 둘 수 있다 |

- **다중 AZ**: 다른 AZ(가용 영역, 리전 안의 분리된 데이터센터 묶음)에 대기 DB를 두고 동기 복제한다. 주 DB가 죽으면 같은 엔드포인트가 대기 DB를 가리키므로 **앱 설정을 바꾸지 않는다**. 대기 DB는 평소 트래픽을 받지 않아 성능은 늘지 않는다. 단일 AZ에서 다중 AZ로 바꿀 때 서비스 중단은 필요 없다.
- **읽기 전용 복제본**: 조회 쿼리를 복제본으로 돌려 주 DB의 부하를 던다. 통계·리포트 쿼리가 서비스 쿼리를 느리게 할 때가 전형적인 상황이다. 앱이 읽기 트래픽을 복제본 엔드포인트로 보내야 하므로, Spring에서는 `@Transactional(readOnly = true)`인 요청을 복제본 `DataSource`로 라우팅하는 구성이 필요하다. 복제본은 독립 DB로 **승격**할 수 있고, 다른 리전에 두면 재해 복구와 해외 사용자 읽기 지연 개선에 쓸 수 있다.

둘은 함께 쓸 수 있다. 참고로 **다중 AZ DB 클러스터** 배포는 쓰기 DB 1대와 읽기 가능한 대기 DB 2대를 서로 다른 AZ에 두는 방식으로, 대기 DB에서 읽기도 받는다.

> 💡 **정리**: 장애 대비·자동 장애 조치는 다중 AZ(동기), 읽기 부하 분산은 읽기 전용 복제본(비동기)이다.

### RDS 백업·암호화·RDS Proxy·스토리지 자동 조정

**백업과 복구**

| 종류 | 설명 |
|---|---|
| 자동 백업 | 매일 스냅샷 + 트랜잭션 로그를 보관한다. 보존 기간은 0~35일(0이면 끔). 보존 기간 안의 원하는 시각으로 되돌리는 **특정 시점 복구**(PITR, Point-In-Time Recovery)가 된다 |
| 수동 스냅샷 | 내가 찍는 스냅샷. **직접 지울 때까지 남는다**. 다른 리전으로 복사하거나 다른 계정과 공유할 수 있다 |

복구는 기존 DB를 덮어쓰지 않고 **새 DB 인스턴스**를 만든다. 엔드포인트가 달라지므로 앱이 새 주소를 보게 해야 한다. "35일보다 오래 보관"이라는 조건이면 수동 스냅샷이나 AWS Backup을 쓴다.

**암호화**

- 저장 데이터 암호화는 **DB를 만들 때** KMS 키로 켠다. 켜면 스토리지, 자동 백업, 스냅샷, 읽기 전용 복제본이 모두 암호화된다.
- 이미 만들어진 **암호화 안 된 DB는 그 자리에서 암호화할 수 없다**. 스냅샷 생성 → 스냅샷을 암호화 옵션으로 복사 → 그 스냅샷으로 새 DB 복원 순서로 옮긴다.
- 전송 중 암호화는 TLS로 한다. 비밀번호 대신 IAM 역할의 임시 토큰으로 접속하는 IAM 데이터베이스 인증도 있다. 비밀번호 자동 교체는 Secrets Manager([1장](01-security.md))의 몫이다.

**RDS Proxy**: 앱과 DB 사이에서 **커넥션 풀**을 대신 관리하는 프록시다. HikariCP를 앱 밖으로 꺼내 여러 앱이 공유하게 만든 것으로 보면 된다.

- Lambda처럼 인스턴스가 순식간에 수백 개로 늘어나며 각자 커넥션을 여는 환경에서 `too many connections`를 막는다
- 장애 조치 때 프록시가 연결을 붙들고 새 주 DB로 이어 주어 앱이 겪는 중단 시간이 줄어든다
- DB 자격 증명을 Secrets Manager에서 읽고, IAM 인증을 강제할 수 있다

**스토리지 자동 조정**(Storage Auto Scaling): 최대 스토리지 한도를 정해 두면 여유 공간이 부족해질 때 RDS가 스토리지를 자동으로 늘린다. "디스크가 가득 차 중단되는 일을 막고 싶다, 운영 부담은 최소로"라는 문제의 답이다.

> 💡 **정리**: 복구는 항상 새 인스턴스로 되고, 기존 DB 암호화는 스냅샷 복사를 거쳐야 하며, 커넥션 폭주는 RDS Proxy, 용량 부족은 스토리지 자동 조정으로 푼다.

### Aurora 클러스터와 Serverless·Global Database

**Amazon Aurora**는 AWS가 클라우드용으로 다시 만든 관계형 DB 엔진이다. MySQL·PostgreSQL과 호환되어 기존 드라이버와 JPA 설정을 거의 그대로 쓴다. RDS와 가장 큰 차이는 **컴퓨팅과 스토리지가 분리**돼 있다는 점이다.

**클러스터 구조**

- **클러스터 볼륨**: 모든 인스턴스가 함께 쓰는 공유 스토리지. 데이터를 3개 AZ에 걸쳐 6개 사본으로 저장하고, 용량은 쓰는 만큼 자동으로 늘어난다
- **라이터 인스턴스** 1대(쓰기) + **Aurora 복제본** 최대 15대(읽기). 복제본이 같은 스토리지를 보므로 복제 지연이 작다
- 라이터가 죽으면 복제본 하나가 자동으로 라이터로 승격된다. 즉 Aurora 복제본은 **읽기 확장과 장애 조치 대상을 겸한다**

| 엔드포인트 | 용도 |
|---|---|
| 클러스터(라이터) 엔드포인트 | 쓰기. 장애 조치 후에도 새 라이터를 가리킨다 |
| 리더 엔드포인트 | 읽기. 복제본들에 연결을 나눠 준다 |
| 사용자 지정 엔드포인트 | 복제본 일부만 묶어 분석용 등으로 분리 |

RDS 읽기 전용 복제본은 복제본마다 주소가 따로라 앱이 분산을 신경 써야 했지만, Aurora는 리더 엔드포인트 하나만 `readOnly` 쪽 `DataSource`에 넣으면 된다.

**Aurora Serverless v2**: 부하에 따라 DB 용량(ACU라는 단위)을 자동으로 늘리고 줄인다. 트래픽이 들쭉날쭉하거나 예측하기 어려운 서비스, 가끔만 쓰는 개발·테스트 DB에 맞는다. "관계형 DB가 필요한데 용량 계획을 하고 싶지 않다"는 문제의 답이다.

**Aurora Global Database**: 한 리전(주 리전)에서 쓰고, 최대 10개의 보조 리전으로 전용 인프라를 통해 복제한다. 복제 지연은 보통 1초 미만이다.

- 리전 전체 장애에 대비한 재해 복구: 보조 리전을 승격해 서비스를 이어 간다. RPO(복구 시점 목표, 잃어도 되는 데이터 양)와 RTO(복구 시간 목표)가 모두 작다
- 해외 사용자의 **읽기**를 가까운 리전에서 처리

**그 밖의 기능**

- **백트랙**(Aurora MySQL): 새 클러스터를 만들지 않고 기존 클러스터를 과거 시점으로 되감는다
- **클론**: 운영 데이터를 복사 없이 빠르게 복제해 테스트 환경을 만든다(변경분만 따로 저장)

> 💡 **정리**: Aurora는 3개 AZ·6개 사본의 공유 스토리지 위에 라이터 1대와 복제본 최대 15대를 두며, 용량 예측이 어려우면 Serverless v2, 리전 간 재해 복구는 Global Database다.

### ElastiCache: Redis와 Memcached, 캐싱 전략

**Amazon ElastiCache**는 관리형 인메모리(데이터를 메모리에 두어 매우 빠른) 캐시 서비스다. 지원 엔진은 Valkey, Redis OSS, Memcached다. Valkey는 Redis에서 갈라져 나온 오픈 소스 엔진으로 Redis와 호환되며, 시험 문제에는 아직 "Redis"로 나오는 경우가 많으니 같은 쪽으로 읽으면 된다.

| 항목 | Redis (Valkey 포함) | Memcached |
|---|---|---|
| 자료 구조 | 문자열, 해시, 리스트, 집합, 정렬된 집합 등 | 단순 키-값 |
| 복제·고가용성 | 복제본 + 다중 AZ 자동 장애 조치 | 없음 |
| 영속성·백업 | 스냅샷 백업·복원 지원 | 없음 (노드가 죽으면 데이터도 사라진다) |
| 그 밖 | Pub/Sub, 정렬된 집합으로 실시간 순위표 | 멀티스레드, 구조가 단순 |

문제에 "고가용성", "백업", "복제", "순위표(리더보드)", "Pub/Sub" 중 하나라도 나오면 Redis다. Memcached는 "가장 단순한 캐시", "멀티스레드" 정도일 때만 답이 된다.

**대표 용도**

- **DB 조회 결과 캐시**: 자주 읽고 잘 안 바뀌는 데이터를 캐시해 RDS 부하를 줄인다
- **세션 저장소**: 세션을 ElastiCache에 두면 앱 서버가 상태를 갖지 않게 되어 Auto Scaling으로 서버가 늘고 줄어도 로그인이 유지된다. Spring Session + Redis 구성 그대로다

**캐싱 전략**: Spring 캐시 추상화에 빗대면 쉽다.

| 전략 | 동작 | Spring 비유 | 장단점 |
|---|---|---|---|
| 지연 로딩(Lazy Loading, Cache-Aside) | 캐시를 먼저 보고, 없으면 DB에서 읽어 캐시에 넣는다 | `@Cacheable` | 요청된 데이터만 캐시된다. 첫 조회는 느리고, DB가 바뀌어도 캐시는 옛 값일 수 있다 |
| 라이트 스루(Write-Through) | DB에 쓸 때 캐시도 함께 갱신한다 | `@CachePut` | 캐시가 항상 최신이다. 안 읽히는 데이터도 캐시에 쌓이고 쓰기가 조금 느려진다 |
| TTL 추가 | 캐시 항목에 만료 시간을 둔다 | 캐시 설정의 만료 시간, `@CacheEvict` | 오래된 값과 메모리 낭비를 함께 줄인다. 위 두 전략과 같이 쓴다 |

```java
@Cacheable(value = "product", key = "#id")   // 지연 로딩
public Product find(Long id) { return repository.findById(id).orElseThrow(); }

@CachePut(value = "product", key = "#product.id")   // 라이트 스루
public Product update(Product product) { return repository.save(product); }
```

캐시를 쓰려면 **앱 코드가 캐시를 조회하고 채우는 로직을 가져야 한다**는 점이 시험 포인트다. "코드 변경 없이"라는 조건이 붙으면 ElastiCache는 답이 아닐 수 있다(DynamoDB라면 DAX, 읽기 부하라면 읽기 전용 복제본).

> 💡 **정리**: 복제·백업·자료 구조가 필요하면 Redis, 단순 캐시면 Memcached이고, 지연 로딩은 `@Cacheable`, 라이트 스루는 `@CachePut`으로 기억한다.

### DynamoDB 키 설계와 용량 모드

**Amazon DynamoDB**는 서버리스 NoSQL(키-값·문서) 데이터베이스다. 서버도 패치도 없고, 데이터는 리전 안 여러 AZ에 자동으로 복제되며, 데이터가 아무리 늘어도 한 자릿수 밀리초 응답을 유지하는 걸 목표로 한다. 대신 조인이 없고, **키로 조회하는 패턴이 미리 정해져 있어야** 한다. JPA로 엔티티 관계를 풀던 방식과는 설계 순서가 반대다(쿼리를 먼저 정하고 테이블을 만든다).

**기본 키**

| 구성 | 설명 | 예시 |
|---|---|---|
| 파티션 키만 | 값 하나로 항목을 찾는다. 이 키의 해시로 데이터가 저장될 파티션이 정해진다 | `userId` |
| 파티션 키 + 정렬 키 | 같은 파티션 키 안에서 정렬 키로 정렬·범위 조회한다 | `userId` + `orderDate` |

- 파티션 키는 값이 **고르게 퍼지는 것**(카디널리티가 높은 것)을 고른다. 특정 값에 요청이 몰리면 한 파티션만 바빠지는 핫 파티션이 생긴다
- **Query**는 파티션 키를 지정해 필요한 항목만 읽는다. **Scan**은 테이블 전체를 읽으므로 느리고 비싸다
- 항목(Item, RDB의 행에 해당) 하나의 최대 크기는 400KB다. 큰 파일은 S3에 두고 DynamoDB에는 경로만 저장한다
- 읽기는 기본이 **최종 일관성**(방금 쓴 값이 잠깐 안 보일 수 있다)이고, 요청할 때 **강력한 일관성**을 고를 수 있다

**용량 모드**

| 항목 | 온디맨드 | 프로비저닝 |
|---|---|---|
| 과금 | 요청한 만큼 | 미리 정한 읽기·쓰기 용량(RCU·WCU)만큼 |
| 용량 계획 | 필요 없다 | 필요하다. Auto Scaling으로 자동 조정 가능 |
| 맞는 경우 | 새 서비스, 트래픽이 들쭉날쭉하거나 예측 불가 | 트래픽이 꾸준하고 예측 가능 (같은 양이면 더 싸다) |

프로비저닝 모드에서 정한 용량을 넘으면 요청이 스로틀링(제한)된다. "트래픽을 예측할 수 없고 운영 부담을 최소로"면 온디맨드, "사용량이 일정하고 비용을 최소로"면 프로비저닝 + Auto Scaling이다.

**백업**: 온디맨드 백업과, 최근 35일 안의 원하는 시점으로 되돌리는 특정 시점 복구(PITR)를 지원한다.

> 💡 **정리**: DynamoDB는 키로 조회하는 서버리스 NoSQL이고, 예측 불가 트래픽은 온디맨드, 꾸준한 트래픽은 프로비저닝이 싸다.

### DynamoDB 인덱스·DAX·Streams·TTL·글로벌 테이블

**보조 인덱스**: 기본 키가 아닌 속성으로 Query하고 싶을 때 만든다.

| 항목 | GSI (글로벌 보조 인덱스) | LSI (로컬 보조 인덱스) |
|---|---|---|
| 키 | 파티션 키·정렬 키 **둘 다 다르게** 잡을 수 있다 | 파티션 키는 테이블과 **같고** 정렬 키만 다르다 |
| 만드는 시점 | 언제든 추가·삭제 가능 | **테이블을 만들 때만** |
| 일관성 | 최종 일관성만 | 강력한 일관성도 가능 |
| 용량 | 인덱스에 따로 설정한다 | 테이블의 용량을 같이 쓴다 |

"이미 운영 중인 테이블에 새 조회 조건 추가"는 GSI다. 예를 들어 `userId`가 파티션 키인 주문 테이블을 `status`로 조회하고 싶다면 `status`를 파티션 키로 하는 GSI를 만든다.

**DAX(DynamoDB Accelerator)**: DynamoDB 앞에 두는 전용 인메모리 캐시다. 응답 시간이 밀리초에서 마이크로초 단위로 줄어든다. DynamoDB API와 호환되므로 SDK 클라이언트만 DAX용으로 바꾸면 되고 **캐시 로직을 직접 짜지 않는다**. ElastiCache로도 캐시할 수 있지만 그쪽은 앱이 캐시 조회·갱신을 구현해야 한다.

**DynamoDB Streams**: 항목이 추가·수정·삭제될 때마다 변경 내역을 순서대로 기록한 로그다. 24시간 보관되고, 보통 **Lambda**를 연결해 "주문이 저장되면 알림 발송"처럼 변경에 반응하는 처리를 만든다. JPA의 `@EntityListeners`나 DB 트리거를 테이블 밖으로 꺼낸 것과 비슷하다.

**TTL(Time To Live)**: 항목에 만료 시각(유닉스 시간) 속성을 두면 그 시각이 지난 항목을 DynamoDB가 알아서 지운다. 삭제에 쓰기 용량을 쓰지 않는다. 세션, 임시 토큰, 보관 기한이 있는 로그에 쓴다.

**Global Tables**: 여러 리전에 같은 테이블을 두고 서로 복제한다. **어느 리전에서든 읽고 쓸 수 있다**(다중 활성). 전 세계 사용자가 가까운 리전에서 낮은 지연으로 읽고 쓰거나, 리전 장애에도 서비스를 이어 가야 할 때의 답이다. Aurora Global Database는 쓰기가 주 리전 한 곳이라는 점이 다르다.

| 요구 | 기능 |
|---|---|
| 키가 아닌 속성으로 조회 | GSI (테이블 생성 후에도 추가 가능) |
| 읽기를 마이크로초로, 코드 변경 최소 | DAX |
| 데이터 변경에 반응해 처리 | Streams + Lambda |
| 오래된 항목 자동 삭제 | TTL |
| 여러 리전에서 읽기·쓰기 | Global Tables |

> 💡 **정리**: 새 조회 조건은 GSI, 마이크로초 읽기는 DAX, 변경 이벤트는 Streams + Lambda, 자동 만료는 TTL, 여러 리전 쓰기는 Global Tables다.

### DMS와 SCT로 데이터베이스 옮기기

**AWS DMS**(Database Migration Service)는 데이터베이스를 AWS로(또는 AWS 안에서) 옮기는 서비스다. 핵심은 **옮기는 동안 원본 DB가 계속 서비스된다**는 점이다. 복제 인스턴스(또는 서버리스 구성)가 원본에서 읽어 대상에 쓴다.

**옮기는 방식**

| 방식 | 설명 |
|---|---|
| 전체 로드(Full Load) | 현재 데이터를 한 번에 복사 |
| CDC(Change Data Capture, 변경분 캡처) | 원본에서 바뀌는 내용을 계속 따라가며 반영 |
| 전체 로드 + CDC | 먼저 전부 복사한 뒤 변경분을 계속 반영. **다운타임을 최소로 하는 마이그레이션**의 표준 방식 |

전체 로드 + CDC로 원본과 대상을 맞춰 두고, 준비가 되면 앱의 접속 주소만 대상 DB로 바꾼다.

**동종과 이기종**

- **동종 마이그레이션**: 엔진이 같다(MySQL → RDS for MySQL, Oracle → RDS for Oracle). 스키마가 그대로 맞으므로 DMS만으로 된다
- **이기종 마이그레이션**: 엔진이 다르다(Oracle → Aurora PostgreSQL, SQL Server → MySQL). 데이터 타입, 프로시저, 함수가 서로 달라 **스키마를 먼저 변환**해야 한다

스키마 변환을 하는 도구가 **AWS SCT**(Schema Conversion Tool)다. 테이블 정의와 저장 프로시저·함수 같은 코드를 대상 엔진 문법으로 바꿔 주고, 자동으로 못 바꾸는 부분을 알려 준다. 이기종 마이그레이션은 **SCT로 스키마 변환 → DMS로 데이터 이동** 순서다(DMS 안에도 같은 역할의 스키마 변환 기능이 있다).

DMS의 대상은 관계형 DB만이 아니다. S3, DynamoDB, Redshift, Kinesis Data Streams, OpenSearch로도 보낼 수 있어서, 운영 DB의 변경분을 데이터 레이크나 분석용 저장소로 계속 흘려보내는 용도로도 쓴다.

> 💡 **정리**: 원본을 멈추지 않고 옮기려면 DMS(전체 로드 + CDC)이고, 엔진이 바뀌는 이기종 마이그레이션은 SCT로 스키마부터 변환한다.

### DB 고르기: RDS vs Aurora vs DynamoDB와 목적별 DB

시험은 요구사항을 주고 "어떤 데이터베이스가 맞나"를 묻는다. 먼저 큰 세 가지를 가른다.

| 항목 | RDS | Aurora | DynamoDB |
|---|---|---|---|
| 데이터 모델 | 관계형 (SQL, 조인, 트랜잭션) | 관계형 (MySQL·PostgreSQL 호환) | 키-값·문서 (NoSQL) |
| 엔진 | MySQL, PostgreSQL, MariaDB, Oracle, SQL Server, Db2 | Aurora MySQL, Aurora PostgreSQL | 전용 |
| 확장 | 인스턴스 크기 키우기 + 읽기 전용 복제본 | 복제본 최대 15대, 스토리지 자동 증가, Serverless v2 | 수평 확장이 기본. 용량 계획이 거의 없다 |
| 고가용성 | 다중 AZ를 켜야 한다 | 스토리지가 기본으로 3개 AZ에 복제된다 | 기본으로 여러 AZ에 복제된다 |
| 여러 리전 | 리전 간 읽기 전용 복제본 | Global Database (쓰기는 주 리전) | Global Tables (모든 리전에서 쓰기) |
| 운영 부담 | 중간 | 낮다 | 가장 낮다 (서버리스) |

**고르는 순서**

1. 조인·복잡한 SQL·기존 관계형 스키마가 있나? → 관계형(RDS 또는 Aurora)
2. 관계형 중에서 Oracle·SQL Server·Db2처럼 **특정 상용 엔진**이 필요하거나 단순·소규모인가? → RDS
3. MySQL·PostgreSQL 호환이면서 **높은 성능·가용성, 빠른 장애 조치, 많은 읽기 복제본, 리전 간 재해 복구**가 필요한가? → Aurora
4. 스키마가 유연하고 키로 조회하며 **대규모 트래픽·서버리스·한 자릿수 밀리초**가 조건인가? → DynamoDB

**목적별 데이터베이스 한 줄 구별표**: 보기에 낯선 이름이 섞여 나오므로 "무엇과 호환되고 어떤 데이터에 쓰나"만 외운다.

| 서비스 | 한 줄 설명 | 문제 키워드 |
|---|---|---|
| Amazon DocumentDB | MongoDB 호환 문서 DB | 기존 MongoDB 워크로드 이전, JSON 문서 |
| Amazon Neptune | 그래프 DB | 소셜 관계, 추천, 사기 탐지처럼 "관계를 따라가는" 조회 |
| Amazon Keyspaces | Apache Cassandra 호환 DB | 기존 Cassandra 워크로드 이전 |
| Amazon Timestream | 시계열 DB | IoT 센서 값, 시간순 지표 |
| Amazon MemoryDB | Redis 호환이면서 데이터가 내구성 있게 저장되는 인메모리 DB | 캐시가 아니라 주 DB로 쓰는 Redis |
| Amazon Redshift | 분석용 데이터 웨어하우스 (6장) | 대량 데이터 집계, BI |
| Amazon OpenSearch Service | 검색·로그 분석 (6장) | 전문 검색, 로그 대시보드 |

"기존 오픈 소스 DB를 코드 변경 최소로 이전"이라는 문제는 **호환되는 관리형 서비스**를 고르면 된다(MongoDB → DocumentDB, Cassandra → Keyspaces, MySQL·PostgreSQL → RDS 또는 Aurora).

> 💡 **정리**: 관계형이고 상용 엔진이면 RDS, MySQL·PostgreSQL 호환에 고성능·고가용성이면 Aurora, 키 기반 대규모 서버리스면 DynamoDB이고, 나머지는 호환 대상(MongoDB·그래프·Cassandra·시계열)으로 고른다.

### 5장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| 전 세계 사용자에게 정적 콘텐츠를 빠르게 | CloudFront + S3 오리진 |
| S3를 CloudFront를 통해서만 접근 | OAC + 버킷 정책 (버킷은 비공개) |
| 유료 회원에게만 콘텐츠 제공 | 서명된 URL(파일 하나) / 서명된 쿠키(여러 파일) |
| 특정 국가의 접근 차단 | CloudFront 지리적 제한 (또는 WAF 지역 규칙) |
| 배포 직후 옛 파일이 계속 보인다 | 무효화, 또는 파일 이름에 버전 넣기 |
| UDP·게임·고정 IP·리전 간 빠른 장애 조치 | Global Accelerator |
| DB 장애에도 자동 복구, 앱 변경 없음 | RDS 다중 AZ |
| 리포트·조회 쿼리 때문에 DB가 느리다 | 읽기 전용 복제본 (Aurora면 리더 엔드포인트) |
| 실수로 지운 데이터를 특정 시각으로 복구 | 자동 백업의 특정 시점 복구 (새 인스턴스로 복원) |
| 암호화 안 된 RDS를 암호화 | 스냅샷 → 암호화 복사 → 복원 |
| Lambda에서 DB 커넥션이 고갈된다 | RDS Proxy |
| RDS 디스크가 가득 차는 걸 자동으로 방지 | 스토리지 자동 조정 |
| MySQL·PostgreSQL 호환, 고성능·고가용성 | Aurora |
| 관계형인데 트래픽 예측 불가, 용량 관리 최소 | Aurora Serverless v2 |
| 관계형 DB의 리전 간 재해 복구, 낮은 RPO | Aurora Global Database |
| 세션 저장, 순위표, 복제·백업이 되는 캐시 | ElastiCache for Redis |
| 서버리스 NoSQL, 한 자릿수 밀리초, 대규모 | DynamoDB |
| DynamoDB 트래픽 예측 불가 / 꾸준함 | 온디맨드 / 프로비저닝 + Auto Scaling |
| DynamoDB 읽기를 마이크로초로 | DAX |
| DynamoDB 항목 변경 시 후속 처리 | Streams + Lambda |
| 오래된 항목 자동 삭제 | DynamoDB TTL |
| 여러 리전에서 읽기·쓰기 | DynamoDB Global Tables |
| 다운타임 최소로 DB 이전 | DMS (전체 로드 + CDC) |
| Oracle → Aurora PostgreSQL처럼 엔진 변경 | SCT로 스키마 변환 + DMS |
| MongoDB / 그래프 / Cassandra / 시계열 | DocumentDB / Neptune / Keyspaces / Timestream |

> 💡 **정리**: 전달 문제는 "캐시가 되나(CloudFront) 안 되나(Global Accelerator)", DB 문제는 "관계형인가 키-값인가"와 "가용성인가 읽기 확장인가"를 먼저 가른다.
