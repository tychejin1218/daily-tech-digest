AWS Certified Solutions Architect – Associate(SAA-C03) 준비용 로드맵. Spring Boot 백엔드 개발자가 AWS 인프라를 처음부터 공부한다는 가정으로 짰다.

**자료 구성**

| 자료 | 위치 | 쓰는 법 |
|---|---|---|
| 로드맵 (이 문서) | `aws/README.md` | 전체 지도와 주차별 계획. 막막할 때 여기로 돌아온다 |
| 장별 교재 | [`aws/guide/`](guide/) | 주교재. 한 장씩 처음부터 읽는다 |
| 장별 연습 문제 | `aws/guide/NN-*-quiz.md` | 장을 다 읽은 뒤 바로 푼다. 틀린 문제는 복습 앱에서 다시 본다 |
| 매일 노트 | `aws/YYYY-MM/YYYY-MM-DD.md` | 자동 생성. 개념 2개 + 예상 문제. 짧은 복습용 |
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

9개 장은 매일 노트가 도는 9개 영역과 같다. 장을 순서대로 읽고, 매일 노트는 복습용으로 본다.

| 장 | 주제 | 꼭 알아야 할 서비스 | 자주 나오는 비교 |
|---|---|---|---|
| [1](guide/01-security.md) | 보안·권한 | IAM, STS, Organizations(SCP), KMS, Secrets Manager, Cognito, WAF, Shield, GuardDuty | 사용자 vs 역할, SCP vs 권한 경계, Secrets Manager vs Parameter Store, WAF vs Shield |
| 2 | 네트워킹 | VPC, 서브넷, IGW, NAT Gateway, Security Group, NACL, VPC 엔드포인트, Transit Gateway | Security Group vs NACL, 게이트웨이 엔드포인트 vs 인터페이스 엔드포인트, 피어링 vs Transit Gateway |
| 3 | 컴퓨팅 | EC2, AMI, Auto Scaling, ELB(ALB·NLB) | 온디맨드 vs 예약 vs 스팟 vs Savings Plans, ALB vs NLB |
| 4 | 스토리지 | S3, EBS, EFS, FSx, 인스턴스 스토어 | S3 스토리지 클래스, EBS vs EFS vs S3, gp3 vs io2 |
| 5 | 데이터베이스 | RDS, Aurora, DynamoDB, ElastiCache | 다중 AZ vs 읽기 전용 복제본, RDS vs Aurora vs DynamoDB, Redis vs Memcached |
| 6 | 디커플링·메시징 | SQS, SNS, EventBridge, Kinesis | 표준 vs FIFO, SQS vs SNS vs EventBridge, SQS vs Kinesis |
| 7 | 서버리스·컨테이너 | Lambda, API Gateway, ECS, Fargate, EKS, Step Functions | Lambda vs Fargate vs EC2, ECS vs EKS |
| 8 | 고가용성·재해 복구 | 리전·AZ, Route 53, CloudFront, Global Accelerator, AWS Backup | 4가지 DR 전략, Route 53 라우팅 정책, CloudFront vs Global Accelerator |
| 9 | 모니터링·비용 | CloudWatch, CloudTrail, Config, Cost Explorer, Budgets, Trusted Advisor | CloudWatch vs CloudTrail vs Config |

장 링크가 없는 곳은 아직 작성 전이다.

## 기간과 주차별 계획

**기준**: 평일 하루 1시간, 주말 하루 2시간 → 주 약 9시간, **총 8주(약 70시간)**.

AWS를 실무에서 조금이라도 써 봤거나 하루 2시간씩 볼 수 있으면 5~6주로 줄어든다. 반대로 바쁜 주가 끼면 1~2주 늘려 잡는다. 기간보다 중요한 건 7~8주차의 문제 풀이를 건너뛰지 않는 것이다.

| 주차 | 할 일 | 끝났다는 기준 |
|---|---|---|
| 1주 | 1장 보안·권한. AWS 계정 만들기(루트 MFA, 관리자용 IAM 사용자 또는 Identity Center), 결제 알림 설정 | 1장 연습 문제 80% 이상 |
| 2주 | 2장 네트워킹. 콘솔에서 VPC·서브넷을 직접 만들어 본다 | 퍼블릭/프라이빗 서브넷 구성을 그림으로 그릴 수 있음 |
| 3주 | 3장 컴퓨팅, 4장 스토리지 | 각 장 연습 문제 80% 이상 |
| 4주 | 5장 데이터베이스 | RDS·Aurora·DynamoDB를 고르는 기준을 설명할 수 있음 |
| 5주 | 6장 메시징, 7장 서버리스·컨테이너 | 각 장 연습 문제 80% 이상 |
| 6주 | 8장 고가용성·DR, 9장 모니터링·비용 | 4가지 DR 전략을 RTO/RPO와 함께 설명할 수 있음 |
| 7주 | 공식 연습 문제 세트 + 모의고사 1~2회. 틀린 문제는 해당 장으로 돌아가 다시 읽기 | 모의고사 70% 이상 |
| 8주 | 모의고사 2~3회, 약한 장 다시 보기, 시험 응시 | 모의고사 연속 75~80% 이상이면 응시 |

**하루 1시간 쓰는 법**

1. 교재 한 섹션 읽기 (30~40분). 모르는 서비스는 콘솔에서 화면만이라도 열어 본다.
2. 복습 앱에서 AWS 카드 복습 (10분).
3. 그날 매일 노트의 예상 문제 풀기 (10분).

**모의고사 단계에서 지킬 것**

- 점수보다 오답 해설이 중요하다. 틀린 문제는 "왜 내 답이 틀렸고 정답의 어떤 키워드가 결정적이었나"를 한 줄로 남긴다.
- 맞혔어도 찍어서 맞힌 문제는 틀린 것으로 친다.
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
