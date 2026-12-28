2장. 컴퓨팅 — 서버(EC2)를 고르고, 싸게 사고, 여러 대로 늘려 장애에도 버티게 만드는 장. 복원력(26%)·고성능(24%)·비용 최적화(20%) 영역 문제의 바탕이 된다. 읽은 뒤 [연습 문제](02-compute-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [EC2란](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/concepts.html) · [인스턴스 유형](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-types.html) · [EC2 FAQ](https://aws.amazon.com/ec2/faqs/)
- [구매 옵션](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-purchasing-options.html) · [스팟 인스턴스](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-spot-instances.html) · [Savings Plans](https://docs.aws.amazon.com/savingsplans/latest/userguide/what-is-savings-plans.html) · [전용 호스트](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/dedicated-hosts-overview.html)
- [AMI](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMIs.html) · [사용자 데이터](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/user-data.html) · [인스턴스 메타데이터](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-instance-metadata.html)
- [탄력적 IP](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/elastic-ip-addresses-eip.html) · [ENI](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-eni.html) · [보안 그룹](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-security-groups.html) · [배치 그룹](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/placement-groups.html)
- [인스턴스 상태 변화](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-instance-lifecycle.html) · [최대 절전](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/Hibernate.html)
- [ELB란](https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/what-is-load-balancing.html) · [ELB 동작 방식(교차 영역)](https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/how-elastic-load-balancing-works.html) · [ALB](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/introduction.html) · [NLB](https://docs.aws.amazon.com/elasticloadbalancing/latest/network/introduction.html) · [GWLB](https://docs.aws.amazon.com/elasticloadbalancing/latest/gateway/introduction.html) · [ELB FAQ](https://aws.amazon.com/elasticloadbalancing/faqs/)
- [EC2 Auto Scaling이란](https://docs.aws.amazon.com/autoscaling/ec2/userguide/what-is-amazon-ec2-auto-scaling.html) · [시작 템플릿](https://docs.aws.amazon.com/autoscaling/ec2/userguide/launch-templates.html) · [동적 조정](https://docs.aws.amazon.com/autoscaling/ec2/userguide/as-scale-based-on-demand.html) · [예측 조정](https://docs.aws.amazon.com/autoscaling/ec2/userguide/ec2-auto-scaling-predictive-scaling.html) · [쿨다운](https://docs.aws.amazon.com/autoscaling/ec2/userguide/ec2-auto-scaling-scaling-cooldowns.html) · [수명 주기 후크](https://docs.aws.amazon.com/autoscaling/ec2/userguide/lifecycle-hooks.html)

### EC2 인스턴스 유형 고르기

**EC2**(Elastic Compute Cloud)는 AWS에서 빌려 쓰는 가상 서버다. Spring Boot JAR를 올릴 리눅스 서버 한 대라고 생각하면 된다. 서버 사양은 **인스턴스 유형**으로 고르고, 이름에 규칙이 있다.

```
m5.xlarge
│└ 세대(숫자가 클수록 최신)
└─ 패밀리(용도)      .xlarge = 크기(vCPU·메모리 양)
```

시험은 세부 사양이 아니라 "이 워크로드에 어떤 **패밀리**가 맞나"를 묻는다.

| 분류 | 대표 패밀리 | 맞는 워크로드 |
|---|---|---|
| 범용 | T, M | 웹 서버, 일반 API 서버, 개발 환경 |
| 컴퓨팅 최적화 | C | 배치 처리, 인코딩, 과학 계산처럼 CPU를 많이 쓰는 작업 |
| 메모리 최적화 | R, X | 인메모리 캐시, 대용량 DB, 실시간 대규모 데이터 처리 |
| 스토리지 최적화 | I, D | 로컬 디스크에 순차·랜덤 I/O가 매우 많은 작업(NoSQL, 데이터 웨어하우스) |
| 가속 컴퓨팅 | P, G | GPU가 필요한 머신러닝 학습, 그래픽 렌더링 |

**T 패밀리**는 버스트 가능(burstable) 인스턴스다. 평소에는 CPU를 조금만 쓰며 **CPU 크레딧**(잠깐 CPU를 100% 쓸 수 있는 적립금)을 모으고, 트래픽이 튈 때 크레딧을 써서 성능을 올린다. 평소 한가하고 가끔 바쁜 개발 서버·소규모 웹 서버에 싸게 쓸 수 있지만, CPU를 계속 높게 쓰는 서비스에는 맞지 않는다.

사양을 바꾸는 것(예: `m5.large` → `m5.xlarge`)은 인스턴스를 **중지한 뒤** 유형을 바꾸고 다시 시작하면 된다. 어떤 유형이 맞는지 모르겠다면 **AWS Compute Optimizer**(실제 사용량을 분석해 알맞은 유형을 추천하는 서비스)가 답이다.

> 💡 **정리**: 패밀리 글자로 용도를 고른다. 범용 T·M, CPU는 C, 메모리는 R·X, 로컬 디스크 I/O는 I·D, GPU는 P·G.

### EC2 구매 옵션: 온디맨드·예약·스팟·Savings Plans

같은 인스턴스도 **어떻게 사느냐**에 따라 요금이 크게 달라진다. 비용 최적화 문제의 단골이다.

| 옵션 | 약정 | 할인 | 맞는 상황 |
|---|---|---|---|
| **온디맨드** | 없음. 쓴 만큼 초 단위 과금 | 없음(기준 가격) | 기간이 짧거나 예측이 안 되는 워크로드, 테스트 |
| **예약 인스턴스(RI)** | 1년 또는 3년 | 최대 72% | 1년 내내 켜 두는 서버. 인스턴스 패밀리·리전을 정해 두고 약정 |
| **Savings Plans** | 1년 또는 3년, **시간당 사용 금액**을 약정 | 최대 72% | RI와 같은 상황인데 유형을 바꿀 여지를 두고 싶을 때 |
| **스팟 인스턴스** | 없음 | 최대 90% | **중간에 꺼져도 되는** 작업(배치, 데이터 분석, CI, 상태 없는 워커) |
| **전용 호스트**(Dedicated Host) | 온디맨드 또는 예약 | — | 물리 서버 한 대를 통째로 빌림. 소켓·코어 단위 **기존 라이선스(BYOL)** 사용, 규제 요건 |
| **전용 인스턴스**(Dedicated Instance) | — | — | 다른 고객과 하드웨어를 공유하지 않기만 하면 될 때. 어느 물리 서버에 올라가는지는 통제하지 못한다 |

**예약 인스턴스 세부**

- **표준 RI**: 할인이 가장 크다(최대 72%). 인스턴스 패밀리를 바꿀 수 없다.
- **전환형(Convertible) RI**: 할인이 조금 작다(최대 66%). 약정 기간 중에 패밀리·OS 등을 바꿀 수 있다.
- 결제 방식은 전액 선결제·부분 선결제·선결제 없음 세 가지이고, 먼저 많이 낼수록 할인이 커진다.

**Savings Plans 두 종류**

- **Compute Savings Plans**: 가장 유연하다(최대 66%). 인스턴스 패밀리·크기·리전·OS가 바뀌어도 적용되고 **Fargate와 Lambda 사용량에도** 적용된다.
- **EC2 Instance Savings Plans**: 할인이 가장 크다(최대 72%). 특정 리전의 특정 인스턴스 패밀리에 묶인다.

**스팟 인스턴스**는 AWS의 남는 용량을 싸게 쓰는 대신, AWS가 그 용량이 필요해지면 **2분 전 알림** 후 회수한다. DB나 결제 서버처럼 꺼지면 안 되는 곳에는 쓰지 않는다. Auto Scaling 그룹에서 온디맨드와 스팟을 섞어 쓰면 "기본 용량은 온디맨드, 추가 용량은 스팟"으로 비용을 줄일 수 있다.

**용량 예약**(On-Demand Capacity Reservation)은 할인이 아니라 "특정 AZ에 이 유형 N대를 확실히 띄울 수 있게" 자리를 잡아 두는 기능이다. 약정 기간 없이 언제든 만들고 취소할 수 있다.

> 💡 **정리**: 항상 켜 두면 RI·Savings Plans, 꺼져도 되면 스팟, 짧고 예측 불가면 온디맨드, 소켓 단위 라이선스면 전용 호스트.

### AMI와 사용자 데이터로 서버 찍어내기

**AMI**(Amazon Machine Image)는 인스턴스를 만들 때 쓰는 틀이다. OS, 설치된 소프트웨어, 루트 볼륨 내용이 들어 있다. 온프레미스의 "서버 골든 이미지"나 Docker 이미지와 같은 역할이다.

- AMI는 **리전 단위**다. 다른 리전에서 쓰려면 그 리전으로 **복사**한다(재해 복구 문제에 자주 나온다).
- 다른 계정과 공유할 수 있고, AWS Marketplace에서 사거나 직접 만들 수 있다.
- EBS 기반 AMI는 내부적으로 EBS 스냅샷(3장)을 가리킨다.

**사용자 데이터**(User Data)는 인스턴스가 **처음 부팅될 때 한 번** 실행되는 스크립트다. 기본적으로 root 권한으로 실행된다.

```bash
#!/bin/bash
dnf install -y java-21-amazon-corretto-headless
mkdir -p /opt/app
aws s3 cp s3://my-artifacts/order-api.jar /opt/app/app.jar
nohup java -jar /opt/app/app.jar &
```

위 스크립트가 S3에서 JAR를 받으려면 인스턴스에 IAM 역할이 붙어 있어야 한다([1장](01-security.md)). 사용자 데이터에 액세스 키를 적는 보기는 오답이다.

**골든 AMI vs 사용자 데이터**: 사용자 데이터로 매번 전부 설치하면 부팅이 느려 Auto Scaling이 늦게 반응한다. 무거운 설치는 미리 끝낸 AMI(골든 AMI)에 넣어 두고, 환경별로 달라지는 설정만 사용자 데이터로 처리하면 부팅이 빨라진다. "새 인스턴스가 서비스에 투입되기까지 시간을 줄이려면"이라는 문제의 답이 골든 AMI다.

**인스턴스 메타데이터**는 인스턴스 안에서 `http://169.254.169.254/latest/meta-data/`로 조회하는 자기 정보(인스턴스 ID, IP, 붙어 있는 역할의 임시 자격 증명 등)다. 토큰을 먼저 받아야 하는 IMDSv2가 더 안전한 방식이다.

> 💡 **정리**: AMI는 서버의 틀(리전 단위, 복사 가능), 사용자 데이터는 첫 부팅 스크립트. 부팅 시간을 줄이려면 설치를 끝낸 골든 AMI를 쓴다.

### EC2 네트워크 기초: 보안 그룹·탄력적 IP·ENI

**보안 그룹**(Security Group)은 인스턴스 앞에 서는 가상 방화벽이다. 자세한 내용과 NACL 비교는 8장에서 다루고, 여기서는 네 가지만 기억한다.

1. **허용 규칙만** 있다. 거부 규칙은 쓸 수 없다.
2. **상태 저장(stateful)** 이다. 들어온 요청을 허용했다면 그 응답은 아웃바운드 규칙과 상관없이 나간다.
3. 새로 만든 보안 그룹은 인바운드를 전부 막고 아웃바운드를 전부 허용한다.
4. 규칙의 출발지로 IP 대역뿐 아니라 **다른 보안 그룹**을 지정할 수 있다.

4번이 시험에 자주 나온다. "웹 서버만 DB에 접근할 수 있게"라면 DB 보안 그룹의 인바운드에 웹 서버의 IP가 아니라 **웹 서버 보안 그룹 ID**를 넣는다. 서버가 늘거나 IP가 바뀌어도 규칙을 고칠 필요가 없다.

| 증상 | 원인 |
|---|---|
| 접속이 **타임아웃** 된다 | 보안 그룹(또는 네트워크)이 막고 있다 |
| **Connection refused**가 난다 | 네트워크는 통과했고, 애플리케이션이 그 포트에서 안 떠 있다 |

**IP 주소 세 가지**

| 종류 | 특징 |
|---|---|
| 프라이빗 IP | VPC 안에서 쓰는 주소. 인스턴스를 중지했다 켜도 유지된다 |
| 퍼블릭 IP | 인터넷에서 접근하는 주소. 인스턴스를 **중지했다 시작하면 바뀐다** |
| **탄력적 IP**(Elastic IP, EIP) | 내 계정에 고정으로 할당받는 퍼블릭 IPv4 주소. 인스턴스를 바꿔 붙일 수 있다 |

탄력적 IP는 계정당 리전마다 기본 5개까지이고, 퍼블릭 IPv4 주소는 쓰고 있든 아니든 요금이 붙는다. 그래서 "고정 주소가 필요하다"는 요구에 탄력적 IP를 여러 개 붙이는 것보다 **로드 밸런서의 DNS 이름**이나 Route 53을 쓰는 설계가 보통 더 좋은 답이다.

**ENI**(Elastic Network Interface)는 가상 랜카드다. 프라이빗 IP, 탄력적 IP, 보안 그룹, MAC 주소가 여기에 붙는다. ENI는 **특정 AZ에 묶이고**, 같은 AZ 안에서는 다른 인스턴스로 떼어 붙일 수 있다. 장애 난 서버의 ENI를 대기 서버로 옮겨 IP를 그대로 넘기는 구성이 가능하다.

> 💡 **정리**: 보안 그룹은 허용만 있는 상태 저장 방화벽이고 다른 보안 그룹을 출발지로 지정할 수 있다. 중지 후에도 같은 퍼블릭 주소가 필요하면 탄력적 IP.

### 배치 그룹: cluster·spread·partition

**배치 그룹**(Placement Group)은 인스턴스들을 물리 서버에 **어떻게 배치할지** AWS에 요청하는 설정이다. 세 가지 전략이 있고, 시험은 상황에 맞는 전략을 고르게 한다.

| 전략 | 배치 방식 | 장점 | 단점·제한 | 맞는 워크로드 |
|---|---|---|---|---|
| **cluster** | 한 AZ 안에서 서로 가깝게 모은다 | 인스턴스 간 지연이 매우 낮고 네트워크 처리량이 높다 | 그 AZ나 하드웨어에 문제가 생기면 함께 영향을 받는다 | HPC(고성능 컴퓨팅), 노드끼리 통신이 많은 계산 작업 |
| **spread** | 인스턴스마다 **서로 다른 하드웨어(랙)** 에 둔다 | 하드웨어 장애가 한 대에만 영향을 준다 | 그룹당 AZ마다 실행 중인 인스턴스 **7대**까지 | 서로 떨어져 있어야 하는 소수의 중요한 인스턴스 |
| **partition** | 인스턴스를 파티션(랙 묶음)으로 나눠, 파티션끼리 하드웨어를 공유하지 않게 한다 | 대규모 클러스터에서 랙 장애 범위를 파티션 하나로 제한 | AZ마다 파티션 **7개**까지(인스턴스 수는 계정 한도까지) | Hadoop, Cassandra, Kafka 같은 대규모 분산 시스템 |

고르는 기준은 한 줄씩이다.

- "노드 간 **지연 시간 최소**, 고속 네트워크" → cluster
- "**소수**의 중요한 인스턴스가 동시에 죽지 않게" → spread
- "**수백 대** 규모의 분산 시스템을 랙 단위로 분리" → partition

> 💡 **정리**: cluster는 성능(가깝게), spread는 소수 인스턴스의 가용성(멀리), partition은 대규모 분산 시스템의 랙 분리다.

### 인스턴스 수명주기: 중지·최대 절전·종료

인스턴스를 끄는 방법은 세 가지이고, **무엇이 남고 무엇이 사라지는지**가 시험 포인트다.

| 동작 | EBS 루트 볼륨 | 메모리(RAM) | 인스턴스 스토어 | 퍼블릭 IP | 과금 |
|---|---|---|---|---|---|
| **재부팅** | 유지 | 사라짐(OS 재시작) | 유지 | 유지 | 계속 |
| **중지**(Stop) | 유지 | 사라짐 | **사라짐** | 바뀜(탄력적 IP는 유지) | 인스턴스 요금은 멈추고 EBS 요금만 |
| **최대 절전**(Hibernate) | 유지 | **EBS 루트 볼륨에 저장**했다가 복원 | 사라짐 | 바뀜(탄력적 IP는 유지) | 중지와 같음 |
| **종료**(Terminate) | 기본값은 **삭제** | 사라짐 | 사라짐 | 반납 | 끝 |

**최대 절전**은 노트북 덮개를 닫는 것과 같다. 메모리 내용을 암호화된 EBS 루트 볼륨에 써 두고, 다시 켜면 프로세스가 그대로 이어진다. JVM 워밍업이나 캐시 적재처럼 **초기화가 오래 걸리는 앱을 빨리 다시 띄워야 할 때** 답이 된다. 조건은 루트 볼륨이 EBS이고 암호화돼 있어야 하며, 메모리 내용을 담을 만큼 커야 한다는 것이다.

**종료할 때 볼륨**: 루트 볼륨은 `DeleteOnTermination` 속성이 기본으로 켜져 있어 함께 지워지고, 추가로 붙인 EBS 볼륨은 기본으로 남는다. 종료 후에도 루트 볼륨 데이터를 남기려면 이 속성을 끈다.

**종료 방지**(Termination Protection)를 켜면 콘솔·API로 실수로 종료하는 것을 막는다.

```bash
# 실수로 종료하지 못하게 보호
aws ec2 modify-instance-attribute \
  --instance-id i-0123456789abcdef0 \
  --disable-api-termination
```

> 💡 **정리**: 중지는 EBS만 남고 메모리와 인스턴스 스토어가 사라진다. 메모리 상태까지 살리려면 최대 절전, 종료하면 루트 볼륨이 기본으로 지워진다.

### 고가용성과 확장성의 차이

두 단어는 비슷해 보이지만 다른 문제를 푼다.

| 개념 | 뜻 | AWS에서 하는 방법 |
|---|---|---|
| **수직 확장**(Scale Up) | 서버 한 대의 사양을 올린다 | 인스턴스 유형 변경(`m5.large` → `m5.2xlarge`). 중지가 필요하고 한계가 있다 |
| **수평 확장**(Scale Out) | 서버 대수를 늘린다 | Auto Scaling 그룹 + 로드 밸런서. 한계가 사실상 없다 |
| **고가용성**(High Availability) | 일부가 죽어도 서비스가 계속된다 | **여러 AZ**에 인스턴스를 나눠 두고 로드 밸런서로 묶는다 |

**AZ**(Availability Zone, 가용 영역)는 한 리전 안에서 물리적으로 떨어진 데이터센터 묶음이다. AZ 하나가 통째로 문제를 일으켜도 다른 AZ는 살아 있도록 설계돼 있다. 그래서 시험의 "고가용성" 정답에는 거의 항상 **다중 AZ**가 들어간다. 서버 한 대를 아무리 큰 것으로 바꿔도(수직 확장) 그 한 대가 죽으면 끝이므로 고가용성이 아니다.

수평 확장을 하려면 앱이 **상태를 서버 안에 두지 않아야**(stateless) 한다. Spring 앱이 세션을 서버 메모리에, 업로드 파일을 로컬 디스크에 두면 서버가 늘거나 교체될 때 데이터가 사라진다. 세션은 ElastiCache(Redis)나 DynamoDB로, 파일은 S3나 EFS로 빼는 것이 정답 패턴이다.

이 장의 나머지는 이 그림을 만드는 두 부품이다.

- **ELB**: 들어오는 요청을 여러 인스턴스에 나눠 주고, 죽은 인스턴스를 빼 준다.
- **Auto Scaling**: 인스턴스 수를 부하에 맞춰 늘리고 줄이며, 죽은 인스턴스를 새로 띄운다.

> 💡 **정리**: 확장성은 부하를 감당하는 능력(대수를 늘리는 수평 확장이 기본), 고가용성은 장애를 견디는 능력(다중 AZ). 둘 다 하려면 여러 AZ에 걸친 Auto Scaling 그룹 + 로드 밸런서다.

### ELB 종류: ALB·NLB·GWLB

**ELB**(Elastic Load Balancing)는 AWS가 관리하는 로드 밸런서다. 온프레미스에서 Nginx나 L4 스위치가 하던 일을 맡는다. 종류별로 다루는 계층이 다르다.

| 항목 | **ALB** (Application) | **NLB** (Network) | **GWLB** (Gateway) |
|---|---|---|---|
| 계층 | L7 (HTTP, HTTPS, gRPC) | L4 (TCP, UDP, TLS) | L3 (IP 패킷) |
| 라우팅 기준 | URL 경로, 호스트 이름, HTTP 헤더, 쿼리 문자열 등 **요청 내용** | IP와 포트 | 모든 트래픽을 보안 어플라이언스로 넘김 |
| 주소 | DNS 이름(IP는 바뀔 수 있다) | AZ마다 **고정 IP**, 탄력적 IP 지정 가능 | — |
| 대상 | 인스턴스, IP, **Lambda 함수** | 인스턴스, IP, **ALB** | 방화벽·침입 탐지 같은 서드파티 가상 어플라이언스 |
| 맞는 상황 | 웹 서비스, 마이크로서비스, 컨테이너 | 초저지연·초당 수백만 요청, 고정 IP 필요, HTTP가 아닌 프로토콜 | 모든 트래픽을 방화벽 장비로 검사 |

**ALB**는 요청 내용을 보고 나눈다. `/api/orders/*`는 주문 서비스 대상 그룹으로, `/api/users/*`는 회원 서비스 대상 그룹으로 보내는 **경로 기반 라우팅**, `admin.example.com`과 `api.example.com`을 다른 곳으로 보내는 **호스트 기반 라우팅**이 가능하다. Spring Cloud Gateway가 하던 라우팅을 로드 밸런서가 대신하는 셈이다. ALB 뒤의 앱에서 보이는 요청 IP는 ALB의 것이므로, 실제 클라이언트 IP는 `X-Forwarded-For` 헤더에서 읽는다.

**NLB**는 패킷 내용을 보지 않고 빠르게 넘긴다. "고정 IP를 방화벽 허용 목록에 등록해야 한다", "TCP·UDP 프로토콜이다", "지연 시간이 극도로 낮아야 한다"가 NLB 키워드다.

**GWLB**는 GENEVE 프로토콜(포트 6081)로 트래픽을 보안 어플라이언스 무리에 보내고 돌려받는다. "서드파티 방화벽·IDS/IPS 장비를 여러 대로 확장해 모든 트래픽을 검사"가 키워드다.

**HTTPS**: ALB·NLB에 **ACM** 인증서를 붙여 로드 밸런서에서 TLS를 끝낼 수 있다(TLS 종료). 하나의 리스너에 인증서 여러 개를 두고 도메인별로 골라 쓰는 SNI도 지원한다. Classic Load Balancer(CLB)는 이전 세대라 새 설계의 정답이 되는 일은 거의 없다.

> 💡 **정리**: HTTP 요청 내용으로 나누면 ALB, 고정 IP·TCP/UDP·초저지연이면 NLB, 서드파티 보안 장비로 트래픽을 넘기면 GWLB.

### 대상 그룹·상태 확인·고정 세션·교차 영역 로드 밸런싱

로드 밸런서의 구조는 **리스너**(어떤 포트·프로토콜로 받을지) → **규칙** → **대상 그룹**(요청을 받을 대상의 묶음)이다.

**상태 확인**(Health Check): 로드 밸런서가 대상에게 주기적으로 요청을 보내 살아 있는지 확인하고, 실패한 대상에는 트래픽을 보내지 않는다. Spring Boot라면 Actuator의 `/actuator/health`를 상태 확인 경로로 지정하는 것이 보통이다.

여기서 자주 틀리는 점이 있다. 로드 밸런서는 비정상 대상을 **빼기만** 하고 새로 만들어 주지는 않는다. 교체는 Auto Scaling 그룹의 일이고, Auto Scaling 그룹은 기본적으로 EC2 상태 검사만 본다. 앱이 죽었는데 서버는 살아 있는 경우까지 교체하려면 Auto Scaling 그룹의 상태 확인 유형에 **ELB 상태 확인**을 추가한다.

**고정 세션**(Sticky Session): 같은 사용자의 요청을 계속 같은 대상으로 보내는 기능이다. ALB는 쿠키로, NLB는 출발지 IP로 구현한다. 세션을 서버 메모리에 둔 레거시 앱을 그대로 올릴 때 쓰지만, 특정 서버에 부하가 쏠리고 그 서버가 죽으면 세션도 사라진다. 시험에서 더 좋은 답은 대개 **세션을 ElastiCache나 DynamoDB로 빼는 것**이다.

**교차 영역 로드 밸런싱**(Cross-Zone Load Balancing): 로드 밸런서 노드가 자기 AZ의 대상에만 나눠 줄지, 모든 AZ의 대상에 고르게 나눠 줄지를 정한다. AZ A에 2대, AZ B에 8대가 있을 때 이 기능이 꺼져 있으면 A의 2대가 트래픽의 절반을 나눠 받아 과부하가 걸린다.

| 로드 밸런서 | 교차 영역 기본값 |
|---|---|
| ALB | **항상 켜짐**(대상 그룹 단위로 끌 수 있다) |
| NLB, GWLB | **기본 꺼짐**(켤 수 있다) |

**등록 취소 지연**(Deregistration Delay, 연결 드레이닝): 대상을 뺄 때 처리 중인 요청이 끝나도록 기다려 주는 시간이다. 기본값은 300초다. 배포나 축소 때 요청이 중간에 끊기지 않게 한다.

> 💡 **정리**: 로드 밸런서는 비정상 대상을 빼기만 하고 교체는 Auto Scaling이 한다. 교차 영역은 ALB가 항상 켜짐, NLB·GWLB는 기본 꺼짐이다.

### Auto Scaling 그룹과 시작 템플릿

**Auto Scaling 그룹**(ASG)은 같은 설정의 인스턴스 묶음을 관리한다. 숫자 세 개로 범위를 정한다.

- **최소**(min): 아무리 한가해도 이만큼은 유지
- **최대**(max): 아무리 바빠도 이 이상은 안 늘림(비용 상한)
- **원하는 용량**(desired): 지금 유지할 대수. 조정 정책이 이 값을 올리고 내린다

**시작 템플릿**(Launch Template)은 "어떤 인스턴스를 띄울지"를 적은 설정이다. AMI, 인스턴스 유형, 보안 그룹, IAM 역할(인스턴스 프로파일), 사용자 데이터가 들어간다. 버전 관리가 되고, 여러 인스턴스 유형과 온디맨드·스팟 혼합을 지정할 수 있다. 예전 방식인 **시작 구성**(Launch Configuration)은 수정이 안 되고 새 기능을 지원하지 않으므로, 둘이 같이 보기에 나오면 시작 템플릿을 고른다.

Auto Scaling 그룹이 해 주는 일은 조정만이 아니다.

| 기능 | 설명 |
|---|---|
| 자가 복구 | 비정상 인스턴스를 종료하고 새로 띄워 원하는 용량을 유지한다. 조정 정책 없이 min=max=1로 두면 "죽으면 다시 살아나는 서버 한 대"가 된다 |
| AZ 분산 | 여러 AZ의 서브넷을 지정하면 인스턴스를 고르게 나눠 띄운다. 한 AZ에 문제가 생기면 다른 AZ에 띄운다 |
| ELB 연동 | 새 인스턴스를 대상 그룹에 자동 등록하고, 종료할 때 자동으로 뺀다 |
| 인스턴스 새로 고침 | 시작 템플릿(새 AMI 등)을 바꾼 뒤 기존 인스턴스를 조금씩 교체한다 |

**상태 확인 유예 기간**(Health Check Grace Period)은 새 인스턴스가 부팅하고 앱이 뜰 때까지 상태 확인 실패를 봐주는 시간이다. Spring Boot 앱의 기동 시간보다 짧게 잡으면 뜨기도 전에 비정상으로 판정돼 계속 교체되는 일이 생긴다.

> 💡 **정리**: 시작 템플릿이 "무엇을 띄울지", Auto Scaling 그룹이 "몇 대를 어느 AZ에 유지할지"를 정한다. 조정 정책이 없어도 죽은 인스턴스는 자동으로 교체된다.

### Auto Scaling 조정 정책과 쿨다운·수명 주기 후크

원하는 용량을 **언제 어떻게 바꿀지** 정하는 것이 조정 정책이다. 시험은 상황에 맞는 정책을 고르게 한다.

| 정책 | 동작 | 맞는 상황 |
|---|---|---|
| **대상 추적**(Target Tracking) | 지표의 목표값만 정하면(예: 평균 CPU 50%) 알아서 늘리고 줄인다. 에어컨 희망 온도 설정과 같다 | 대부분의 경우. 가장 단순하고 권장되는 방식 |
| **단계 조정**(Step Scaling) | CloudWatch 경보가 울렸을 때 초과 폭에 따라 다르게 조정(70% 넘으면 +1, 90% 넘으면 +3) | 부하 크기에 따라 반응 강도를 직접 정하고 싶을 때 |
| **단순 조정**(Simple Scaling) | 경보 하나에 조정 하나. 조정 후 쿨다운이 끝나야 다음 조정 | 예전 방식. 지금은 권장하지 않는다 |
| **예약 조정**(Scheduled) | 정해 둔 시각에 용량을 바꾼다 | 트래픽이 늘 시각을 **미리 아는** 경우(평일 9시, 이벤트 시작 시각) |
| **예측 조정**(Predictive) | 과거 지표의 반복 패턴을 학습해 부하를 예측하고 **미리** 늘린다 | 매일·매주 주기가 뚜렷한 트래픽 |

대상 추적·단계 조정은 부하가 생긴 **뒤에** 반응한다(동적 조정). 인스턴스가 뜨는 데 몇 분이 걸리므로, 급증 시각을 아는 경우에는 예약 조정이나 예측 조정으로 미리 늘려 두는 것이 정답이다.

```bash
# 대상 추적: 그룹 평균 CPU를 50%로 유지
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name order-api-asg \
  --policy-name keep-cpu-50 \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration '{
    "PredefinedMetricSpecification": {
      "PredefinedMetricType": "ASGAverageCPUUtilization"
    },
    "TargetValue": 50.0
  }'
```

기준 지표는 CPU만이 아니다. ALB 대상당 요청 수, 네트워크 입출력, 그리고 **사용자 지정 지표**를 쓸 수 있다. SQS 큐를 처리하는 워커라면 CPU보다 **큐에 쌓인 메시지 수**를 기준으로 조정하는 것이 정답이다.

**쿨다운**(Cooldown): 조정 직후 새 인스턴스의 효과가 지표에 반영되기 전에 또 조정하는 것을 막는 대기 시간이다. 기본값은 300초이고 단순 조정에 적용된다. 인스턴스가 너무 자주 늘었다 줄었다 하면 쿨다운을 늘리고, 반응이 너무 느리면 줄인다(부팅이 빠른 골든 AMI가 함께 답이 된다).

**수명 주기 후크**(Lifecycle Hook): 인스턴스가 서비스에 투입되기 직전(`Pending:Wait`)이나 종료되기 직전(`Terminating:Wait`)에 잠깐 멈춰 세우고 작업을 끼워 넣는 기능이다. 기본 대기 시간은 1시간이다.

| 시점 | 쓰는 예 |
|---|---|
| 시작할 때 | 소프트웨어 설치·설정이 끝난 뒤에 트래픽을 받게 한다 |
| 종료할 때 | 로그를 S3로 옮기거나, 처리 중인 작업을 마무리한 뒤 종료한다 |

> 💡 **정리**: 기본은 대상 추적, 시각을 알면 예약 조정, 주기 패턴이면 예측 조정이다. 종료 전에 로그를 건지는 일은 수명 주기 후크로 한다.

### 2장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| 1~3년 내내 일정하게 쓰는 서버, 비용 절감 | 예약 인스턴스 또는 Savings Plans |
| 인스턴스 패밀리·리전이 바뀔 수 있음, Fargate·Lambda도 함께 할인 | Compute Savings Plans |
| 중단돼도 되는 배치·분석 작업, 가장 싸게 | 스팟 인스턴스 |
| 소켓·코어 단위 라이선스(BYOL), 물리 서버 가시성 | 전용 호스트 |
| 특정 AZ에 용량을 확실히 확보(약정 없이) | 온디맨드 용량 예약 |
| 새 인스턴스의 부팅·투입 시간을 줄이기 | 골든 AMI |
| 다른 리전에서 같은 서버 띄우기 | AMI를 그 리전으로 복사 |
| 웹 서버만 DB에 접근 허용 | DB 보안 그룹의 출발지에 웹 서버 보안 그룹 지정 |
| HPC, 노드 간 저지연·고속 네트워크 | cluster 배치 그룹 |
| 소수의 중요한 인스턴스를 서로 다른 하드웨어에 | spread 배치 그룹 |
| Hadoop·Kafka·Cassandra 대규모 클러스터의 랙 분리 | partition 배치 그룹 |
| 메모리 상태를 유지하고 빠르게 재개 | 최대 절전(Hibernate) |
| URL 경로·호스트 이름으로 라우팅, Lambda를 대상으로 | ALB |
| 고정 IP, TCP·UDP, 초저지연 | NLB |
| 서드파티 방화벽·IDS/IPS로 트래픽 검사 | GWLB |
| 세션 때문에 같은 서버로 보내야 함 | 고정 세션 (더 좋은 답: 세션을 ElastiCache·DynamoDB로) |
| 앱이 죽은 인스턴스도 자동 교체 | Auto Scaling 그룹에 ELB 상태 확인 사용 |
| 평균 CPU를 일정 수준으로 유지 | 대상 추적 조정 |
| 정해진 시각에 트래픽 증가 | 예약 조정 |
| 반복되는 주기 패턴에 미리 대비 | 예측 조정 |
| SQS 큐 길이에 맞춰 워커 수 조절 | 큐 메시지 수 기반 사용자 지정 지표로 조정 |
| 종료 전에 로그 백업, 투입 전에 설치 완료 | 수명 주기 후크 |

> 💡 **정리**: 컴퓨팅 문제는 "얼마나 오래·끊겨도 되나(구매 옵션)", "어느 계층에서 나누나(ELB 종류)", "언제 늘리나(조정 정책)" 세 질문으로 풀린다.
