10장. 재해 복구·비용·ML 서비스 이름 — 앞의 아홉 장에서 배운 서비스를 "얼마나 빨리 복구하나"와 "얼마나 싸게 운영하나"라는 두 기준으로 다시 묶는 장이다. 새로 외울 서비스는 적고, 마지막 섹션은 시험 직전에 다시 본다. 읽은 뒤 [연습 문제](10-dr-cost-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [클라우드의 재해 복구 옵션(백서)](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/disaster-recovery-options-in-the-cloud.html) · [RTO와 RPO(백서)](https://docs.aws.amazon.com/whitepapers/latest/disaster-recovery-workloads-on-aws/business-continuity-plan-bcp.html) · [Well-Architected 안정성 원칙](https://docs.aws.amazon.com/wellarchitected/latest/reliability-pillar/welcome.html)
- [Elastic Disaster Recovery](https://docs.aws.amazon.com/drs/latest/userguide/what-is-drs.html) · [AWS Backup](https://docs.aws.amazon.com/aws-backup/latest/devguide/whatisbackup.html) · [AWS Backup 교차 리전 복사](https://docs.aws.amazon.com/aws-backup/latest/devguide/cross-region-backup.html)
- [S3 복제](https://docs.aws.amazon.com/AmazonS3/latest/userguide/replication.html) · [RDS 교차 리전 읽기 전용 복제본](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.XRgn.html) · [Aurora Global Database](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-global-database.html) · [DynamoDB 글로벌 테이블](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/GlobalTables.html)
- [Well-Architected 비용 최적화 원칙](https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/welcome.html) · [Savings Plans](https://docs.aws.amazon.com/savingsplans/latest/userguide/what-is-savings-plans.html) · [스팟 인스턴스](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-spot-instances.html) · [Compute Optimizer](https://docs.aws.amazon.com/compute-optimizer/latest/ug/what-is-compute-optimizer.html)
- [Cost Explorer](https://docs.aws.amazon.com/cost-management/latest/userguide/ce-what-is.html) · [Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-managing-costs.html) · [Cost and Usage Report](https://docs.aws.amazon.com/cur/latest/userguide/what-is-cur.html) · [Trusted Advisor](https://docs.aws.amazon.com/awssupport/latest/user/trusted-advisor.html) · [비용 할당 태그](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/cost-alloc-tags.html) · [Cost Anomaly Detection](https://docs.aws.amazon.com/cost-management/latest/userguide/manage-ad.html)
- [AWS AI 서비스 목록](https://aws.amazon.com/ai/services/) · [SageMaker AI](https://docs.aws.amazon.com/sagemaker/latest/dg/whatis.html) · [Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/what-is-bedrock.html)

### RTO와 RPO

재해 복구(DR, Disaster Recovery) 문제는 두 숫자로 시작한다. 둘 다 "얼마까지 참을 수 있나"를 나타내는 **목표값**이다.

| 지표 | 뜻 | 질문 | 무엇이 결정하나 |
|---|---|---|---|
| **RPO** (Recovery Point Objective, 복구 시점 목표) | 잃어도 되는 **데이터의 양**을 시간으로 나타낸 것 | "장애 직전 몇 분(시간)치 데이터까지 잃어도 되나?" | 백업·복제 **주기**. 하루 한 번 백업이면 RPO는 최대 24시간 |
| **RTO** (Recovery Time Objective, 복구 시간 목표) | 서비스가 **멈춰 있어도 되는 시간** | "장애 후 몇 분(시간) 안에 다시 열어야 하나?" | 복구 **절차**. 대기 환경이 얼마나 준비돼 있나 |

```
        데이터 손실 구간                서비스 중단 구간
   ├──────── RPO ────────┤├──────────── RTO ────────────┤
───●─────────────────────✕──────────────────────────────●───→ 시간
 마지막 백업·복제 시점   장애 발생                      서비스 복구
```

장애 시점을 기준으로 RPO는 **뒤쪽(과거)**, RTO는 **앞쪽(미래)** 을 본다. Point는 "어느 시점의 데이터로 돌아가나", Time은 "돌아오는 데 걸리는 시간"으로 외우면 안 헷갈린다.

두 값이 작을수록 비용이 올라간다. RPO를 0에 가깝게 하려면 실시간 복제가, RTO를 0에 가깝게 하려면 항상 켜져 있는 대기 환경이 필요하다. 그래서 시험은 "RPO 1시간, RTO 4시간을 만족하는 **가장 비용 효율적인** 방법"처럼 목표를 **겨우 만족하는 가장 싼 전략**을 묻는다.

> 💡 **정리**: RPO는 잃어도 되는 데이터(백업·복제 주기), RTO는 멈춰도 되는 시간(복구 절차)이고, 둘 다 줄일수록 비싸진다.

### DR 전략 4가지: 백업 및 복원부터 멀티 사이트까지

AWS는 DR 전략을 네 단계로 나눈다. 아래로 갈수록 복구가 빠르고 비용이 높다.

| 전략 | 평소 DR 리전의 상태 | 장애 시 할 일 | RPO / RTO | 비용 |
|---|---|---|---|---|
| **백업 및 복원**(Backup and Restore) | 백업 데이터만 있다(스냅샷, S3 복제본) | 인프라를 새로 만들고 백업에서 복원 | 시간 단위 | 가장 낮다 |
| **파일럿 라이트**(Pilot Light) | **데이터는 실시간 복제**되고 DB 같은 핵심만 켜져 있다. 앱 서버는 꺼져 있거나 없다 | 앱 서버를 띄우고 규모를 키운 뒤 트래픽 전환 | 수십 분 | 낮다 |
| **웜 스탠바이**(Warm Standby) | **축소된 규모로 전체 시스템이 켜져** 있다. 지금 당장 요청을 처리할 수 있다 | 운영 규모로 키우고 트래픽 전환 | 분 단위 | 중간 |
| **멀티 사이트 액티브-액티브**(Multi-Site Active/Active) | 두 리전 모두 **운영 규모로 켜져** 실제 트래픽을 받는다 | 죽은 리전의 트래픽을 남은 리전이 받는다 | 거의 0 | 가장 높다 |

**파일럿 라이트 vs 웜 스탠바이**가 가장 헷갈린다. 구별 기준은 "DR 리전이 **추가 조치 없이 지금 요청을 처리할 수 있나**"이다.

- 파일럿 라이트: 못 한다. 보일러의 점화용 불씨만 켜 둔 상태다. 데이터는 최신이지만 앱 서버를 먼저 띄워야 한다.
- 웜 스탠바이: 할 수 있다(용량은 작다). 작게나마 전체가 돌고 있어서 규모만 키우면 된다.

같은 구분에서 **핫 스탠바이**(운영 규모로 켜 두되 평소엔 트래픽을 받지 않는 액티브-패시브)라는 말도 나온다. 멀티 사이트와 같은 비용대에 속한다.

**전략별로 쓰는 서비스**

| 전략 | 대표 구성 |
|---|---|
| 백업 및 복원 | AWS Backup 교차 리전 복사, EBS·RDS 스냅샷 복사, S3 교차 리전 복제, AMI 복사, CloudFormation으로 인프라 재생성 |
| 파일럿 라이트 | RDS 교차 리전 읽기 전용 복제본 또는 Aurora Global Database(데이터만 상시 복제) + 꺼 둔 앱 계층(AMI, 최소 용량 0인 Auto Scaling 그룹) |
| 웜 스탠바이 | 위 구성 + 최소 대수로 켜 둔 Auto Scaling 그룹과 ALB, Route 53 장애 조치 라우팅 |
| 멀티 사이트 | DynamoDB 글로벌 테이블·Aurora Global Database + 양쪽 리전의 전체 스택 + Route 53 지연 시간·가중치 라우팅 또는 Global Accelerator |

어느 전략이든 인프라를 CloudFormation([9장](09-automation-serverless.md)) 템플릿으로 관리하면 DR 리전에 같은 환경을 빠르고 정확하게 만들 수 있다.

> 💡 **정리**: 백업 및 복원 → 파일럿 라이트 → 웜 스탠바이 → 멀티 사이트 순으로 빠르고 비싸지며, 파일럿 라이트는 데이터만 살아 있고 웜 스탠바이는 작게 전체가 돌고 있다.

### 서비스별 DR 수단 정리

"이 서비스의 데이터를 다른 리전에서도 살리려면?"에 대한 답을 서비스별로 묶었다. 각 서비스의 자세한 내용은 해당 장에 있다.

| 대상 | DR 수단 | 특징 |
|---|---|---|
| S3 ([3장](03-storage.md)) | **교차 리전 복제**(CRR) | 양쪽 버킷에 버전 관리가 켜져 있어야 한다. 비동기 복제. 정해진 시간 안의 복제가 필요하면 S3 Replication Time Control(새 객체 대부분을 15분 안에 복제) |
| RDS ([5장](05-cdn-database.md)) | **교차 리전 읽기 전용 복제본** | 비동기 복제. 장애 시 복제본을 **승격**해 독립 DB로 만든다. 평소엔 읽기 분산에도 쓴다 |
| RDS | 자동 백업·스냅샷의 **교차 리전 복사** | 가장 싸다. 복원에 시간이 걸린다(백업 및 복원 전략) |
| Aurora | **Aurora Global Database** | 기본 리전 하나에서 쓰고 보조 리전들로 복제한다. 복제 지연이 보통 1초 미만이고, 보조 리전을 빠르게 승격할 수 있다. 관계형 DB에서 RPO·RTO가 가장 짧은 선택지 |
| DynamoDB | **글로벌 테이블** | 여러 리전에서 **모두 읽고 쓸 수 있는** 다중 활성 복제. 멀티 사이트 액티브-액티브의 단골 |
| EBS·EC2 ([2장](02-compute.md)) | 스냅샷·AMI를 다른 리전으로 복사 | Data Lifecycle Manager나 AWS Backup으로 자동화 |
| 여러 서비스의 백업 통합 ([4장](04-data-transfer.md)) | **AWS Backup** | 백업 계획 하나로 EBS·RDS·DynamoDB·EFS 등을 중앙 관리하고, **다른 리전·다른 계정으로 복사**한다. 볼트 잠금으로 백업 삭제를 막을 수 있다 |
| 서버 통째(온프레미스 또는 EC2) | **AWS Elastic Disaster Recovery** | 원본 서버의 디스크를 블록 단위로 **계속 복제**해 두고, 장애 시 AWS에 복구 인스턴스를 띄운다. 평소엔 저렴한 스테이징 리소스만 쓴다 |
| 트래픽 전환 ([8장](08-network.md)) | **Route 53 장애 조치 라우팅** + 상태 확인 | DNS 수준에서 DR 리전으로 넘긴다. 고정 IP와 빠른 전환이 필요하면 Global Accelerator |
| 인프라 정의 | CloudFormation | DR 리전에 같은 환경 재생성 |

**자주 틀리는 구분**: RDS **다중 AZ**는 같은 리전 안의 고가용성 수단이지 리전 장애에 대한 DR이 아니다. 리전이 통째로 죽는 상황에는 교차 리전 읽기 전용 복제본이나 Aurora Global Database가 필요하다.

**Elastic Disaster Recovery vs AWS Backup**: 둘 다 "복구"지만 목표가 다르다. Backup은 정해진 주기로 **백업본**을 만들어 보관한다(RPO가 백업 주기만큼). Elastic Disaster Recovery는 **지속 복제**라 RPO가 초 단위이고 분 단위로 서버를 다시 띄운다. "온프레미스 서버의 DR 사이트를 AWS에 두고 평소 비용은 최소로"가 Elastic Disaster Recovery의 키워드다.

> 💡 **정리**: S3는 교차 리전 복제, RDS는 교차 리전 읽기 전용 복제본, Aurora는 Global Database, DynamoDB는 글로벌 테이블, 백업 통합은 AWS Backup, 서버 통째 복제는 Elastic Disaster Recovery다.

### 고가용성 vs 내결함성 vs 재해 복구

세 단어는 비슷하게 들리지만 시험에서 요구 수준이 다르다.

| 개념 | 목표 | 장애 시 사용자가 겪는 것 | 대표 구성 | 비용 |
|---|---|---|---|---|
| **고가용성**(High Availability) | 중단 시간을 **최소로** | 짧은 끊김이나 성능 저하는 있을 수 있다 | 다중 AZ + Auto Scaling + ELB, RDS 다중 AZ(장애 조치에 잠깐 걸린다) | 중간 |
| **내결함성**(Fault Tolerance) | 부품이 죽어도 **중단이 전혀 없게** | 아무것도 느끼지 못한다 | 한 AZ가 죽어도 남은 용량만으로 100% 처리하도록 미리 여유분을 켜 둔다. S3, DynamoDB처럼 설계부터 다중 AZ인 서비스 | 높다 |
| **재해 복구**(Disaster Recovery) | 큰 재해(리전 장애, 데이터 손상) 뒤에 **복구** | RTO만큼 멈추고 RPO만큼 잃는다 | 앞 섹션의 네 가지 전략, 다른 리전 | 전략에 따라 다르다 |

**내결함성 계산 문제**: "AZ 하나가 죽어도 인스턴스 6대의 처리량을 유지해야 한다"는 식으로 나온다. AZ 2개를 쓰면 AZ마다 6대씩 12대가 필요하고, AZ 3개를 쓰면 AZ마다 3대씩 9대면 된다(하나가 죽어도 6대가 남는다). AZ를 많이 쓸수록 여유분이 줄어 비용 효율적이다.

**백업은 고가용성이 아니다**: 백업은 데이터를 지켜 주지만 서비스를 계속 돌려 주지는 않는다. 반대로 다중 AZ 복제는 서비스를 계속 돌려 주지만, 실수로 지운 데이터까지 그대로 복제하므로 백업을 대신하지 못한다. 실수로 인한 삭제·손상에는 백업, 스냅샷, S3 버전 관리, 특정 시점 복구(PITR)가 답이다.

> 💡 **정리**: 고가용성은 짧은 끊김을 허용하는 다중 AZ, 내결함성은 끊김이 전혀 없게 여유분을 켜 두는 것, 재해 복구는 리전 수준 재해 뒤의 복구이고, 복제는 백업을 대신하지 못한다.

### 비용 최적화 ①: EC2 구매 옵션 요약과 스팟

비용 최적화 영역(출제 비중 20%)의 첫 번째 축은 "같은 컴퓨팅을 어떤 요금제로 사느냐"다. 자세한 내용은 [2장](02-compute.md)에 있고, 여기서는 고르는 기준만 요약한다.

| 구매 옵션 | 약정 | 맞는 워크로드 |
|---|---|---|
| 온디맨드 | 없음 | 짧게 쓰거나 예측할 수 없는 부하, 중단되면 안 되는 단기 작업 |
| 예약 인스턴스(RI) | 1년 또는 3년, 특정 인스턴스 유형 | 꾸준히 켜 두는 서버. 표준(할인 큼, 변경 제한)과 컨버터블(유형 교환 가능, 할인 작음) |
| Savings Plans | 1년 또는 3년, **시간당 사용 금액** | 꾸준히 쓰되 인스턴스 유형이 바뀔 수 있는 경우. 온디맨드 대비 최대 72% 절감 |
| **스팟 인스턴스** | 없음 | **중단되어도 괜찮은** 작업. 온디맨드 대비 최대 90% 저렴. AWS가 용량을 회수할 때 2분 전에 알린다 |
| 전용 호스트 | 온디맨드 또는 예약 | 물리 서버 단위로 묶인 **소프트웨어 라이선스**(소켓·코어 기준), 규정상 물리적 격리 |
| 용량 예약 | 없음(할인도 없음) | 특정 AZ에 **용량을 확실히 확보**해야 할 때 |

**Savings Plans 종류**

| 종류 | 적용 범위 | 유연성 |
|---|---|---|
| Compute Savings Plans | EC2(인스턴스 패밀리·크기·OS·리전 무관), **Fargate, Lambda** | 가장 높다 |
| EC2 Instance Savings Plans | 한 리전의 특정 인스턴스 패밀리 | 낮다. 대신 할인이 가장 크다 |
| SageMaker AI Savings Plans | SageMaker AI 사용량 | — |

"EC2를 쓰다가 Fargate나 Lambda로 옮길 수도 있다", "인스턴스 패밀리를 바꿀 예정"이면 Compute Savings Plans다.

**스팟이 맞는 워크로드와 안 맞는 워크로드**

| 맞는다 | 안 맞는다 |
|---|---|
| 배치 처리, 빅데이터 분석(EMR), CI/CD 빌드, 이미지·영상 렌더링 | 데이터베이스 |
| 상태를 저장하지 않는(stateless) 웹 서버의 **일부** | 중단되면 안 되는 단일 서버 |
| 중간 저장(체크포인트)이 되는 계산 작업, 큐에서 작업을 꺼내 처리하는 워커 | 정해진 시간 안에 반드시 끝나야 하는 한 번짜리 작업 |

전형적인 정답 조합은 "**기본 부하는 예약 인스턴스·Savings Plans, 급증분은 온디맨드, 중단돼도 되는 부분은 스팟**"이다. Auto Scaling 그룹 하나에 온디맨드와 스팟을 섞어 쓸 수 있다. Organizations의 통합 결제를 쓰면 예약 인스턴스·Savings Plans 할인이 조직 내 계정들에 공유된다.

> 💡 **정리**: 꾸준한 부하는 예약 인스턴스·Savings Plans, 중단돼도 되는 작업은 스팟, 예측 불가한 단기 부하는 온디맨드이고, Fargate·Lambda까지 덮는 약정은 Compute Savings Plans다.

### 비용 최적화 ②: 적정 크기 조정, 스토리지, 서버리스 전환

두 번째 축은 "애초에 덜 쓰는 것"이다.

**적정 크기 조정**(Right Sizing)은 실제 사용량에 맞게 리소스 크기를 줄이거나 바꾸는 일이다. CPU 사용률이 늘 한 자릿수인 큰 인스턴스를 작은 것으로 내리는 식이다. 약정 할인을 사기 **전에** 먼저 한다. 과하게 큰 인스턴스에 3년 약정을 걸면 낭비가 고정된다.

**AWS Compute Optimizer**는 CloudWatch 지표를 분석해 리소스가 과하게 큰지(over-provisioned) 모자란지(under-provisioned) 판단하고 알맞은 사양을 추천한다. EC2 인스턴스, Auto Scaling 그룹, EBS 볼륨, Lambda 함수 등을 지원한다. "과다 프로비저닝된 인스턴스 찾기", "알맞은 인스턴스 유형 추천"이 키워드다.

**쓰지 않는 리소스 정리**: 연결되지 않은 EBS 볼륨, 쓰지 않는 Elastic IP, 오래된 스냅샷, 유휴 로드 밸런서. 개발·테스트 환경은 업무 시간에만 켠다(EventBridge 스케줄, Auto Scaling 예약 조정).

**스토리지**([3장](03-storage.md))

- S3는 접근 빈도에 맞는 스토리지 클래스를 고르고, **수명 주기 정책**으로 오래된 객체를 더 싼 클래스로 옮기거나 지운다.
- 접근 패턴을 모르면 S3 Intelligent-Tiering이 자동으로 옮겨 준다.
- EBS는 gp2보다 gp3가 같은 성능에 더 저렴한 경우가 많고, 크기와 성능(IOPS)을 따로 정할 수 있다.

**데이터 전송**([8장](08-network.md)): 같은 AZ의 프라이빗 IP 통신, S3·DynamoDB 게이트웨이 엔드포인트, CloudFront 활용. 원칙은 8장의 "데이터 전송 비용 원칙"에 있다.

**서버리스·관리형으로 전환**([9장](09-automation-serverless.md))

| 지금 구성 | 사용 패턴 | 바꿀 곳 |
|---|---|---|
| 항상 켜 둔 EC2에서 가끔 도는 작업 | 하루 몇 번, 짧게 | Lambda |
| 트래픽이 들쭉날쭉한 API 서버 | 밤에는 거의 0 | API Gateway + Lambda, 또는 Fargate + Auto Scaling |
| 사용량 예측이 어려운 DB | 가끔 몰림 | Aurora Serverless, DynamoDB 온디맨드 모드 |
| 직접 운영하는 메시지 브로커·검색 엔진 | — | SQS·SNS, OpenSearch Service 같은 관리형 서비스 |

단, 서버리스가 항상 싼 것은 아니다. **24시간 꾸준히 높은 부하**라면 예약 인스턴스·Savings Plans를 건 EC2가 더 쌀 수 있다. 문제의 사용 패턴(간헐적인가, 꾸준한가)을 먼저 본다.

> 💡 **정리**: 약정을 사기 전에 Compute Optimizer로 크기부터 맞추고, 스토리지는 수명 주기로 내리고, 간헐적인 부하는 서버리스로 옮기되 꾸준한 부하는 약정 할인이 더 쌀 수 있다.

### 비용 도구 구별: Cost Explorer·Budgets·CUR·Trusted Advisor

비용 도구는 이름이 비슷해서 "무엇을 하는 도구인가"로 구별한다. 가장 흔한 함정은 **보는 도구**와 **알리는 도구**를 섞는 것이다.

| 도구 | 하는 일 | 시험 키워드 |
|---|---|---|
| **AWS Cost Explorer** | 지난 비용과 사용량을 그래프로 **분석**하고 앞으로의 비용을 **예측**한다. 서비스·계정·태그별로 나눠 본다. 예약 인스턴스·Savings Plans 구매 추천도 준다 | 비용 추세 시각화, 어디서 비용이 늘었나, 다음 달 예상 비용 |
| **AWS Budgets** | 예산(비용·사용량·약정 활용률)을 정해 두고 실제 또는 **예상** 값이 임계치를 넘으면 **알림**을 보낸다. 예산 작업으로 IAM 정책·SCP 적용이나 인스턴스 중지까지 자동화할 수 있다 | 예산의 80%에 도달하면 알림, 초과가 예상되면 미리 알림 |
| **AWS Cost and Usage Report**(CUR) | **가장 상세한** 비용·사용량 데이터를 S3로 내보낸다. 시간·리소스 단위 항목이 들어 있다 | 가장 세밀한 청구 데이터, Athena·QuickSight로 직접 분석 |
| **AWS Trusted Advisor** | 계정을 점검해 **모범 사례 권장 사항**을 준다. 비용 최적화, 성능, 보안, 내결함성, 서비스 한도 등의 범주가 있다. 기본 지원 플랜은 일부 점검만 쓸 수 있고 전체 점검은 상위 지원 플랜이 필요하다 | 유휴 리소스 찾기, 서비스 한도 임박 확인, 열려 있는 Security Group 포트 점검 |
| **비용 할당 태그** | 리소스에 붙인 태그(`team=order`, `env=prod`)를 **활성화**하면 Cost Explorer와 CUR에서 태그별로 비용을 나눠 볼 수 있다 | 팀·프로젝트·환경별 비용 추적 |
| **AWS Cost Anomaly Detection** | 머신러닝으로 평소와 다른 **비정상 지출**을 찾아 알린다 | 예상 못 한 비용 급증 탐지 |
| **AWS Pricing Calculator** | 아직 만들지 않은 아키텍처의 **예상 비용**을 계산한다 | 마이그레이션 전 비용 견적 |
| **AWS Compute Optimizer** | 리소스 사양 추천(앞 섹션) | 적정 크기 조정 |

**헷갈리는 쌍**

- **Cost Explorer vs Budgets**: Cost Explorer는 들여다보는 화면이고, Budgets는 넘으면 울리는 경보다. "알림"이 있으면 Budgets.
- **Cost Explorer vs CUR**: 둘 다 분석용이지만 Cost Explorer는 바로 보는 그래프, CUR은 직접 쿼리하는 원본 데이터다. "가장 상세한", "SQL로 분석"이면 CUR.
- **Trusted Advisor vs Compute Optimizer**: Trusted Advisor는 비용·보안·한도를 두루 보는 종합 점검이고, Compute Optimizer는 지표를 분석해 사양을 구체적으로 추천한다.
- **비용 할당 태그**는 태그를 붙이는 것만으로는 안 되고 **결제 콘솔에서 활성화**해야 비용 보고서에 나타난다.

> 💡 **정리**: 분석과 예측은 Cost Explorer, 임계치 알림은 Budgets, 가장 상세한 원본 데이터는 CUR, 모범 사례 점검은 Trusted Advisor, 팀별 비용 나누기는 비용 할당 태그다.

### ML 서비스 이름 구별표

SAA 시험은 머신러닝을 깊게 묻지 않는다. "이런 일을 하려면 어떤 서비스?"에 이름을 맞히는 수준이다. **입력과 출력**으로 외우면 빠르다.

| 서비스 | 입력 → 출력 | 시험 키워드 |
|---|---|---|
| **Amazon Rekognition** | 이미지·영상 → 객체, 얼굴, 텍스트, 부적절한 콘텐츠 판정 | 사진에서 얼굴 인식, 유해 이미지 걸러 내기 |
| **Amazon Textract** | 스캔한 문서·PDF → 텍스트, **표와 양식의 구조** | 청구서·신청서에서 항목 추출 |
| **Amazon Comprehend** | 텍스트 → 감정, 핵심 문구, 개체(인명·지명), 개인정보 | 고객 리뷰 감정 분석, 문서 분류 |
| **Amazon Transcribe** | **음성 → 텍스트** | 콜센터 통화 녹음을 글로, 자막 생성 |
| **Amazon Polly** | **텍스트 → 음성** | 글을 읽어 주는 기능 |
| **Amazon Translate** | 텍스트 → 다른 언어의 텍스트 | 다국어 번역 |
| **Amazon Lex** | 음성·텍스트 대화 → 의도 파악과 응답 | 챗봇, 음성 봇 |
| **Amazon Kendra** | 사내 문서들 + 자연어 질문 → 답과 관련 문서 | 지능형 문서 검색 |
| **Amazon Personalize** | 사용자 행동 데이터 → 개인화 추천 | 상품 추천 |
| **Amazon SageMaker AI** | 내 데이터 → **내가 만든 맞춤 모델**(구축·학습·배포 전 과정) | 데이터 과학자가 직접 모델 개발 |
| **Amazon Bedrock** | 프롬프트 → 파운데이션 모델(대규모 생성형 AI 모델)의 응답. API로 호출하고 서버를 관리하지 않는다 | 생성형 AI 애플리케이션 |

**헷갈리는 쌍**

- **Transcribe vs Polly**: 방향이 반대다. Transcribe는 받아 적고(음성 → 글), Polly는 읽어 준다(글 → 음성).
- **Rekognition vs Textract**: 둘 다 이미지를 받지만 Rekognition은 **무엇이 찍혔나**, Textract는 **무엇이 적혀 있나**(특히 표·양식)를 본다.
- **Comprehend vs Lex**: Comprehend는 글을 **분석**하고, Lex는 사용자와 **대화**한다.
- **SageMaker AI vs 나머지**: 나머지는 이미 학습된 모델을 API로 쓰는 서비스라 ML 지식이 필요 없다. "ML 전문 지식 없이", "운영 부담 최소"면 위 표의 전용 서비스이고, "맞춤 모델을 직접 학습"이면 SageMaker AI다.

조합 문제도 나온다. 예를 들어 "콜센터 통화 녹음에서 고객 감정을 분석"은 Transcribe(음성 → 글) → Comprehend(감정 분석)다.

서비스 상태도 알아 둔다. SageMaker는 SageMaker AI로 이름이 바뀌었다. 공식 문서 기준으로 Amazon Kendra와 시계열 예측 서비스인 Amazon Forecast는 현재 신규 고객을 받지 않는다. 기존 문제에는 이름이 그대로 나올 수 있으므로 용도만 기억한다.

> 💡 **정리**: 이미지는 Rekognition, 문서 추출은 Textract, 글 분석은 Comprehend, 음성→글은 Transcribe, 글→음성은 Polly, 챗봇은 Lex, 맞춤 모델은 SageMaker AI, 생성형 AI는 Bedrock이다.

### 10장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| 잃어도 되는 데이터의 양 / 멈춰도 되는 시간 | RPO / RTO |
| RTO·RPO가 시간 단위여도 됨, 비용 최소 | 백업 및 복원 |
| 데이터는 상시 복제, 앱 서버는 꺼 둠 | 파일럿 라이트 |
| 축소된 전체 환경이 항상 켜져 있음, 분 단위 복구 | 웜 스탠바이 |
| 중단 시간·데이터 손실 거의 0, 두 리전에서 동시 서비스 | 멀티 사이트 액티브-액티브 |
| 관계형 DB의 리전 간 DR, 복제 지연 최소 | Aurora Global Database |
| 여러 리전에서 읽고 쓰는 NoSQL | DynamoDB 글로벌 테이블 |
| 온프레미스 서버의 DR 사이트를 AWS에, 평소 비용 최소 | Elastic Disaster Recovery |
| 여러 서비스 백업을 중앙에서 정책으로 관리, 다른 리전 복사 | AWS Backup |
| 리전 장애에도 살아남아야 하는데 보기에 다중 AZ만 있음 | 오답. 교차 리전 구성을 찾는다 |
| 실수로 지운 데이터 복구 | 백업, 스냅샷, 버전 관리, 특정 시점 복구 |
| 꾸준한 부하의 비용 절감 | 예약 인스턴스, Savings Plans |
| EC2·Fargate·Lambda에 두루 적용되는 약정 | Compute Savings Plans |
| 중단돼도 되는 배치·분석 작업, 비용 최소 | 스팟 인스턴스 |
| 소켓·코어 기준 라이선스 | 전용 호스트 |
| 과다 프로비저닝된 인스턴스 찾기 | Compute Optimizer |
| 예산 임계치 도달 시 알림 | AWS Budgets |
| 비용 추세 분석과 예측 | Cost Explorer |
| 가장 상세한 청구 데이터를 Athena로 분석 | Cost and Usage Report |
| 팀·프로젝트별 비용 나누기 | 비용 할당 태그 |
| 서비스 한도 임박, 유휴 리소스 점검 | Trusted Advisor |
| 스캔 문서에서 표·양식 추출 / 음성을 글로 / 리뷰 감정 분석 | Textract / Transcribe / Comprehend |

> 💡 **정리**: DR 문제는 RTO·RPO 숫자를 먼저 찾아 그것을 겨우 만족하는 가장 싼 전략을 고르고, 비용 문제는 사용 패턴이 꾸준한지 간헐적인지부터 본다.

### 시험 직전 점검: 조건 키워드별 판단법

SAA 문제는 보기 네 개가 모두 "동작은 하는" 경우가 많다. 정답을 가르는 것은 문제 끝에 붙은 **조건 키워드**다. 전 장에 걸쳐 키워드별로 어느 쪽을 고르는지 정리한다.

**문제 읽는 순서**

1. **마지막 문장부터** 읽는다. "가장 비용 효율적인 방법은?"인지 "운영 부담이 가장 적은 방법은?"인지 먼저 안다.
2. 본문에서 **요구사항**(반드시 지켜야 하는 것: 암호화, RTO, 규정, 실행 시간)에 표시한다.
3. 요구사항을 하나라도 못 지키는 보기를 지운다.
4. 남은 보기 중에서 **조건 키워드에 가장 맞는 것**을 고른다. 더 좋아 보이지만 요구하지 않은 기능이 붙은 보기는 대개 더 비싸거나 복잡해서 오답이다.

**키워드별 판단**

| 조건 키워드 | 고르는 쪽 | 피하는 쪽 |
|---|---|---|
| **가장 비용 효율적인 / 비용 최소** | 요구사항을 **겨우 만족하는** 가장 싼 것. 중단돼도 되면 스팟, 꾸준하면 예약·Savings Plans, 간헐적이면 Lambda. 오래된 데이터는 S3 수명 주기로 Glacier 계열. S3·DynamoDB는 게이트웨이 엔드포인트. RTO가 넉넉하면 백업 및 복원 | 요구보다 과한 구성(멀티 리전, 프로비저닝된 IOPS, 전용 호스트, Direct Connect), 항상 켜 둔 유휴 서버 |
| **운영 부담이 가장 적은** | **관리형·서버리스**. Fargate, Lambda, Aurora, DynamoDB, SQS, S3, AWS 관리형 규칙. "자동"이라는 말이 붙은 기능(자동 교체, 자동 확장, 수명 주기) | EC2에 직접 설치, 직접 만든 스크립트와 cron, 자체 관리형 클러스터 |
| **고가용성** | **다중 AZ**. AZ 2개 이상의 Auto Scaling + ELB, RDS 다중 AZ, AZ마다 NAT Gateway. S3·DynamoDB·Lambda처럼 기본이 다중 AZ인 서비스 | 단일 AZ, 단일 인스턴스, 인스턴스 스토어에만 있는 데이터. 읽기 전용 복제본만으로 고가용성을 주장하는 보기 |
| **가장 빠른 복구 / RTO·RPO 최소** | 이미 켜져 있는 대기 환경. 멀티 사이트, 웜 스탠바이, Aurora Global Database, DynamoDB 글로벌 테이블, Route 53 장애 조치 | 스냅샷에서 복원, 수동 절차 |
| **최소한의 변경 / 코드 수정 없이** | 지금 쓰는 기술과 **호환되는** 서비스. Kubernetes면 EKS, 기존 메시지 브로커 프로토콜이면 Amazon MQ, MySQL·PostgreSQL이면 같은 엔진의 RDS·Aurora, Windows 파일 공유면 FSx for Windows File Server, NFS면 EFS, 서버 통째 이전이면 Application Migration Service | 다시 설계해야 하는 선택(DynamoDB로 전환, Lambda로 재작성) |
| **가장 안전한** | IAM 역할과 임시 자격 증명, 최소 권한, 프라이빗 서브넷, Security Group 참조, VPC 엔드포인트, KMS 암호화, Secrets Manager | 액세스 키를 코드·환경변수에 저장, `0.0.0.0/0` 개방, 퍼블릭 버킷, 루트 사용자 사용 |
| **성능 / 지연 시간 최소** | 캐시(ElastiCache, DAX, CloudFront), 읽기 전용 복제본, 사용자와 가까운 리전·엣지, 배치 그룹, 프로비저닝된 IOPS | 캐시 없이 DB만 키우기 |
| **확장성 / 트래픽 급증** | Auto Scaling, SQS로 완충, 서버리스, 읽기 분산 | 큰 인스턴스 한 대로 수직 확장 |
| **느슨한 결합(decoupling)** | SQS, SNS, EventBridge를 사이에 둔다 | 서비스끼리 직접 동기 호출 |

**조건이 둘 이상일 때**: "고가용성이면서 가장 비용 효율적인"처럼 붙으면, 먼저 필수 조건(고가용성)을 못 지키는 보기를 지우고 남은 것 중 가장 싼 것을 고른다. 순서를 바꿔 가장 싼 것부터 고르면 단일 AZ 보기에 걸린다.

**함정 보기의 공통 특징**

- 존재하지 않는 기능을 그럴듯하게 쓴다(Security Group의 거부 규칙, 루트 도메인의 CNAME, 전이되는 VPC 피어링).
- 맞는 서비스지만 방향이 반대다(Transcribe와 Polly, Resolver 인바운드와 아웃바운드, 작업 역할과 작업 실행 역할).
- 탐지만 하는 서비스로 차단을 한다고 한다(GuardDuty, Config, CloudTrail, Flow Logs는 막지 않는다).
- 같은 리전 안의 수단으로 리전 장애에 대비한다고 한다(다중 AZ는 DR이 아니다).

> 💡 **정리**: 마지막 문장의 조건 키워드를 먼저 읽고, 요구사항을 못 지키는 보기를 지운 뒤, 남은 것 중 그 키워드에 가장 맞는(요구를 겨우 만족하는) 보기를 고른다.
