AWS Certified Solutions Architect – Associate(SAA-C03) 준비용 로드맵. Spring Boot 백엔드 개발자가 AWS 인프라를 처음부터 공부한다는 가정으로 짰다.

**자료 구성**

| 자료 | 위치 | 쓰는 법 |
|---|---|---|
| 로드맵 (이 문서) | `aws/README.md` | 전체 지도와 주차별 계획. 막막할 때 여기로 돌아온다 |
| 장별 교재 | [`aws/guide/`](guide/) | 주교재. 장마다 개념을 처음부터 설명하고 비교·시험 포인트를 정리했다 |
| 장별 연습 문제 | `aws/guide/NN-*-quiz.md` | 장을 다 읽은 뒤 바로 푼다. 틀린 문제는 복습 앱에서 다시 본다 |
| 누적 문제 세트 | `aws/practice/YYYY-MM-DD.md` | 7일마다 자동 생성. 1장부터 지금 장까지 섞은 10문제 |
| 매일 노트 | `aws/YYYY-MM/YYYY-MM-DD.md` | 자동 생성. **지금 공부 중인 장**의 개념 2개 + 예상 문제. 장은 [`aws/PROGRESS`](PROGRESS) 숫자로 정한다 |
| 복습 앱 | [app](https://tychejin1218.github.io/daily-tech-digest/app/) | 교재·문제·노트가 모두 AWS 카드로 들어간다 |

## 시험 개요

공식 페이지에서 확인한 내용이다(2026-12 기준). 바뀔 수 있으니 접수 전에 [공식 시험 페이지](https://aws.amazon.com/certification/certified-solutions-architect-associate/)를 다시 확인한다.

| 항목 | 내용 |
|---|---|
| 시험 코드 | SAA-C03 |
| 문항 | 65문항 (점수에 반영되는 건 50문항, 나머지는 채점 안 하는 시범 문항) |
| 시간 | 130분 |
| 합격선 | 1,000점 만점에 720점 |
| 응시료 | 150 USD |
| 언어 | 한국어 가능 |
| 문제 유형 | 4지선다(정답 1개), 복수 응답(5개 이상 보기 중 2개 이상 선택). 틀려도 감점 없음 |

**출제 영역과 비율**

| 영역 | 비율 | 한 줄 요약 |
|---|---|---|
| 1. 보안 아키텍처 설계 | 30% | 누가 무엇에 접근하나, 데이터를 어떻게 지키나 |
| 2. 복원력 있는 아키텍처 설계 | 26% | 장애가 나도 서비스가 살아 있게 |
| 3. 고성능 아키텍처 설계 | 24% | 빠르고, 늘어나는 트래픽을 감당하게 |
| 4. 비용 최적화 아키텍처 설계 | 20% | 같은 요구사항을 더 싸게 |

**이 시험의 성격**

개념 암기 시험이 아니라 "이런 상황에서 가장 알맞은 설계는?"을 고르는 시험이다. 보기 4개가 다 동작은 하는 경우가 많고, 문제에 붙은 조건(가장 비용 효율적인, 운영 부담이 가장 적은, 가장 안전한)이 정답을 가른다. 그래서 공부할 때 서비스 하나하나보다 **비슷한 서비스끼리 언제 무엇을 고르는지**를 익히는 게 핵심이다.

## 전체 지도

시험 범위를 10개 장으로 묶었다. 1장부터 순서대로 본다. 진도([`aws/PROGRESS`](PROGRESS)의 숫자)는 아래 주차 계획에 맞춰 자동으로 다음 장으로 넘어간다. 두 장을 보는 주는 앞 3일이 첫 장, 뒤 4일이 둘째 장이다. 계획보다 빨리 끝냈으면 "N장 시작"이라고 말해 먼저 넘길 수 있고, 자동 변경은 진도를 뒤로 돌리지 않는다. 매일 노트가 그 장 범위에서 나온다.

| 장 | 주제 | 꼭 알아야 할 서비스 | 자주 나오는 비교 |
|---|---|---|---|
| [1](guide/01-security.md) | 보안·권한 | IAM, STS, Organizations(SCP), KMS, Secrets Manager, Cognito, WAF, Shield, GuardDuty | 사용자 vs 역할, SCP vs 권한 경계, Secrets Manager vs Parameter Store, WAF vs Shield |
| [2](guide/02-compute.md) | 컴퓨팅 | EC2, AMI, 배치 그룹, ELB(ALB·NLB·GWLB), Auto Scaling | 온디맨드 vs 예약 vs 스팟 vs Savings Plans, ALB vs NLB, 스케일링 정책 종류 |
| [3](guide/03-storage.md) | 스토리지 | EBS, 인스턴스 스토어, EFS, S3 | EBS vs EFS vs S3, gp3 vs io2, S3 스토리지 클래스, 버전 관리·복제·객체 잠금 |
| [4](guide/04-data-transfer.md) | 데이터 전송·하이브리드 | Storage Gateway, FSx, Transfer Family, DataSync, Snowball, AWS Backup | DataSync vs Storage Gateway vs Snowball, FSx 종류 |
| [5](guide/05-cdn-database.md) | 콘텐츠 전송·데이터베이스 | CloudFront, Global Accelerator, RDS, Aurora, ElastiCache, DynamoDB, DMS | CloudFront vs Global Accelerator, 다중 AZ vs 읽기 전용 복제본, RDS vs Aurora vs DynamoDB |
| [6](guide/06-analytics-integration.md) | 분석·애플리케이션 통합 | Athena, Redshift, EMR, Glue, Kinesis, SQS, SNS, Amazon MQ, API Gateway, Step Functions, EventBridge | SQS 표준 vs FIFO, SQS vs SNS vs EventBridge, SQS vs Kinesis, Athena vs Redshift |
| [7](guide/07-security-governance.md) | 보안 서비스·관리·거버넌스 | Directory Service, ACM, Firewall Manager, Organizations, CloudWatch, CloudTrail, Config, Systems Manager | CloudWatch vs CloudTrail vs Config, 보안 서비스 이름 구별(1장 복습) |
| [8](guide/08-network.md) | 네트워크 | Route 53, VPC, 서브넷, NAT Gateway, Security Group, NACL, 피어링, VPN, Direct Connect, Transit Gateway, VPC 엔드포인트 | Security Group vs NACL, 게이트웨이 vs 인터페이스 엔드포인트, VPN vs Direct Connect, Route 53 라우팅 정책 |
| [9](guide/09-automation-serverless.md) | 자동화·컨테이너·서버리스 | CloudFormation, ECS, EKS, Fargate, Lambda, Elastic Beanstalk, Batch | Lambda vs Fargate vs EC2, ECS vs EKS, Beanstalk vs CloudFormation |
| [10](guide/10-dr-cost.md) | 재해 복구·비용·ML 서비스 이름 | DR 4가지 전략, Cost Explorer, Budgets, Trusted Advisor, SageMaker·Rekognition 등 이름 | 백업·파일럿 라이트·웜 스탠바이·멀티 사이트, RTO/RPO |
| 실전 | 실전 문제 풀이 | 전 범위 | 틀린 문제는 해당 장으로 돌아가 다시 읽는다 |

장마다 교재(`NN-이름.md`)와 연습 문제 10개(`NN-이름-quiz.md`)가 있다. 교재는 전부 읽을 수 있지만, 복습 앱 카드는 `aws/PROGRESS`의 장까지만 열린다(아직 안 배운 장의 카드가 먼저 나오지 않게).

교재의 수치는 2026-12 기준 공식 문서 값이다. gp3 상한, S3 객체 최대 크기, SQS 메시지 크기처럼 최근에 바뀐 값은 예전 자료·기출과 다를 수 있고, 그런 곳에는 교재에 따로 표시해 두었다. Snowball Edge처럼 신규 고객 제공이 끝난 서비스도 시험에는 여전히 나올 수 있다.

## 기간과 주차별 계획

**기준**: 평일 하루 1시간, 주말 하루 2시간 → 주 약 9시간, **총 8주(약 70시간)**. 2026-12-28 시작이면 2027-02-21 전후 응시.

하루 2시간씩 쓸 수 있으면 5~6주까지 당길 수 있다. 바쁜 주가 끼면 1~2주 늘린다. 기간보다 중요한 건 7~8주차 실전 문제 풀이를 건너뛰지 않는 것이다.

| 주차 | 장 | 끝났다는 기준 |
|---|---|---|
| 1주 | 1장 | AWS 계정 생성(루트 MFA, 결제 알림), 1장 연습 문제 80% 이상 |
| 2주 | 2장 | EC2 웹서버 + ALB + Auto Scaling 실습을 한 번 따라 해 봄 |
| 3주 | 3·4장 | S3 스토리지 클래스와 데이터 전송 서비스를 고르는 기준을 설명할 수 있음 |
| 4주 | 5·6장 | RDS·Aurora·DynamoDB, SQS·SNS·EventBridge 선택 기준을 설명할 수 있음 |
| 5주 | 7·8장 | 퍼블릭/프라이빗 서브넷 VPC를 그림으로 그릴 수 있음. 가장 무거운 주라 주말을 넉넉히 잡는다 |
| 6주 | 9·10장 | 4가지 DR 전략을 RTO/RPO와 함께 설명할 수 있음. 남는 시간에 1~8장 연습 문제 다시 풀기 |
| 7주 | 실전 | 실전 문제를 시간 재고 풀기. 오답을 장별로 정리, 정답률 70% 이상 |
| 8주 | 실전 | 약한 장 다시 보기. 마지막 세트들 75~80% 이상이면 응시 |

**하루 1시간 쓰는 법**

1. 그날 분량의 교재 섹션 읽기 (30~40분). 실습은 직접 해 보되 끝나면 리소스를 지운다.
2. 복습 앱 AWS 카드 복습 (10~15분).
3. 그날 매일 노트의 예상 문제 풀기 (5~10분).

**실전 문제 풀이 단계에서 지킬 것**

- 실전 문제는 [AWS Skill Builder](https://skillbuilder.aws/)의 공식 연습 문제 세트, 장별 연습 문제, 누적 문제 세트를 쓴다.
- 해설을 보기 전에 문제를 먼저 직접 푼다. 해설부터 보면 아는 것 같은 착각만 남는다.
- 틀린 문제는 "왜 내 답이 틀렸고 정답의 어떤 키워드가 결정적이었나"를 한 줄로 남긴다. 맞혔어도 찍어서 맞힌 문제는 틀린 것으로 친다.
- 문제에 나온 조건 키워드(비용 최소, 운영 부담 최소, 가장 빠른 복구, 서버리스)를 표시하며 읽는 습관을 들인다.

## 실습 환경

- [AWS 프리 티어](https://aws.amazon.com/free/)로 계정을 만든다. 첫날 루트 사용자에 MFA를 걸고, 루트로는 로그인하지 않는다(1장에서 이유를 다룬다).
- Billing 콘솔에서 예산 알림(Budgets)을 먼저 걸어 둔다. NAT Gateway, 켜 둔 RDS·EC2처럼 잊고 두면 요금이 나오는 리소스가 있다.
- 실습은 "만들어 보고 바로 지운다"가 원칙이다. 깊게 할 필요는 없고, 콘솔 화면과 설정 항목을 눈으로 익히는 정도면 시험에는 충분하다.

## 공식 참조

| 자료 | 용도 |
|---|---|
| [공식 시험 페이지](https://aws.amazon.com/certification/certified-solutions-architect-associate/) | 응시료, 언어, 접수 |
| [공식 시험 가이드 (SAA-C03)](https://docs.aws.amazon.com/aws-certification/latest/solutions-architect-associate-03/solutions-architect-associate-03.html) | 출제 범위와 서비스 목록. 범위가 헷갈릴 때 기준 |
| [AWS Skill Builder](https://skillbuilder.aws/) | 공식 연습 문제 세트와 시험 준비 과정 |
| [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html) | 시험 4개 영역의 바탕이 되는 설계 원칙. 문제의 "가장 알맞은 설계" 판단 기준 |
| 서비스별 FAQ (예: [IAM FAQ](https://aws.amazon.com/iam/faqs/)) | 시험에 자주 나오는 세부 사항이 질문 형태로 정리돼 있다 |

장별 공식 문서 링크는 각 장 맨 위에 있다.
