9장. 자동화·컨테이너·서버리스 — "서버를 어디까지 직접 관리할 것인가"를 고르는 장이다. 분량은 짧지만 "운영 부담이 가장 적은" 조건이 붙은 문제의 정답이 대부분 여기서 나온다. 읽은 뒤 [연습 문제](09-automation-serverless-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [CloudFormation이란](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/Welcome.html) · [변경 세트](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/using-cfn-updating-stacks-changesets.html) · [StackSets](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/what-is-cfnstacksets.html) · [드리프트 감지](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/using-cfn-stack-drift.html)
- [Elastic Beanstalk이란](https://docs.aws.amazon.com/elasticbeanstalk/latest/dg/Welcome.html) · [Beanstalk 배포 정책](https://docs.aws.amazon.com/elasticbeanstalk/latest/dg/using-features.rolling-version-deploy.html)
- [ECR이란](https://docs.aws.amazon.com/AmazonECR/latest/userguide/what-is-ecr.html) · [ECS란](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/Welcome.html) · [ECS 작업 역할](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-iam-roles.html) · [ECS 작업 실행 역할](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task_execution_IAM_role.html) · [ECS의 Fargate](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html) · [EKS란](https://docs.aws.amazon.com/eks/latest/userguide/what-is-eks.html)
- [Lambda란](https://docs.aws.amazon.com/lambda/latest/dg/welcome.html) · [Lambda 할당량](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) · [Lambda 동시성](https://docs.aws.amazon.com/lambda/latest/dg/lambda-concurrency.html) · [Lambda와 VPC](https://docs.aws.amazon.com/lambda/latest/dg/configuration-vpc.html) · [Lambda 계층](https://docs.aws.amazon.com/lambda/latest/dg/chapter-layers.html) · [Lambda SnapStart](https://docs.aws.amazon.com/lambda/latest/dg/snapstart.html) · [Lambda FAQ](https://aws.amazon.com/lambda/faqs/)
- [AWS Batch란](https://docs.aws.amazon.com/batch/latest/userguide/what-is-batch.html)

### CloudFormation 템플릿과 스택

**CloudFormation**은 AWS 리소스를 코드로 정의해 만들고 고치고 지우는 서비스다. 이런 방식을 IaC(Infrastructure as Code, 인프라를 코드로 관리)라고 한다. `application.yml`에 원하는 설정을 적으면 Spring이 그대로 띄워 주듯, 원하는 인프라의 **최종 상태**를 적으면 CloudFormation이 순서를 알아서 정해 만든다.

| 용어 | 뜻 |
|---|---|
| 템플릿 | 리소스를 정의한 YAML 또는 JSON 파일 |
| 스택 | 템플릿 하나로 만든 리소스 묶음. 생성·수정·삭제의 단위다. 스택을 지우면 그 안의 리소스가 함께 지워진다 |

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Parameters:
  Env:
    Type: String
    AllowedValues: [dev, prod]
Resources:                      # 필수 섹션은 Resources 하나뿐
  OrderBucket:
    Type: AWS::S3::Bucket
    DeletionPolicy: Retain      # 스택을 지워도 버킷은 남긴다
    Properties:
      BucketName: !Sub "order-files-${Env}"
Outputs:
  BucketArn:
    Value: !GetAtt OrderBucket.Arn
```

- `Parameters`: 스택을 만들 때 받는 입력값. 같은 템플릿으로 dev·prod 환경을 따로 만든다
- `Resources`: 만들 리소스. **유일한 필수 섹션**
- `Outputs`: 만든 결과값. 다른 스택이 가져다 쓸 수 있다(교차 스택 참조)
- `DeletionPolicy`: 스택 삭제 시 리소스를 남길지(`Retain`), 스냅샷을 뜨고 지울지(`Snapshot`) 정한다. DB나 버킷을 실수로 날리지 않게 하는 장치

스택 생성·수정 중 하나라도 실패하면 **자동으로 롤백**해 이전 상태로 돌아간다. CloudFormation 자체는 무료이고 만들어진 리소스 요금만 낸다.

시험에서 CloudFormation이 정답이 되는 키워드는 "같은 환경을 **반복해서 똑같이** 만들기", "다른 리전·계정에 인프라 복제", "인프라를 버전 관리", "DR 리전에 환경을 빠르게 재현"이다.

> 💡 **정리**: 인프라를 반복 가능하게 똑같이 만들어야 하면 CloudFormation이고, 템플릿은 설계도, 스택은 그 설계도로 만든 리소스 묶음이다.

### CloudFormation 변경 세트, StackSets, 드리프트 감지

운영 중인 스택을 다룰 때 쓰는 세 기능이다. 이름과 용도를 짝지어 묻는다.

| 기능 | 하는 일 | 시험 키워드 |
|---|---|---|
| **변경 세트**(Change Set) | 수정한 템플릿을 적용하면 **무엇이 바뀌는지 미리** 보여 준다. 어떤 리소스가 추가·수정·교체(삭제 후 재생성)되는지 확인한 뒤 실행한다 | 업데이트 전 영향 확인, 실수로 DB가 교체되는 것 방지 |
| **StackSets** | 템플릿 하나를 **여러 계정·여러 리전**에 한 번에 배포한다. Organizations와 연동하면 OU에 새 계정이 들어올 때 자동 배포도 된다 | 모든 계정에 같은 보안 설정·역할·Config 규칙 배포 |
| **드리프트 감지**(Drift Detection) | 누군가 콘솔에서 **직접 고쳐서** 실제 리소스가 템플릿과 달라진 것을 찾아낸다. 찾기만 하고 되돌리지는 않는다 | 수동 변경 탐지, 템플릿과 실제 상태 불일치 |

변경 세트는 Git의 `diff`를 보고 머지하는 것, 또는 Flyway 마이그레이션을 적용하기 전에 실행될 SQL을 확인하는 것과 같다. 특히 리소스의 어떤 속성은 바꾸면 **교체**가 일어나는데(예: RDS 인스턴스의 일부 속성), 변경 세트에서 이를 미리 볼 수 있다.

관련 도구도 이름은 알아 둔다. **AWS CDK**는 Java·TypeScript 같은 프로그래밍 언어로 인프라를 작성하면 CloudFormation 템플릿으로 바꿔 주는 도구이고, **AWS SAM**은 Lambda·API Gateway 같은 서버리스 리소스를 짧게 쓰게 해 주는 CloudFormation 확장이다.

> 💡 **정리**: 적용 전 미리 보기는 변경 세트, 여러 계정·리전 일괄 배포는 StackSets, 수동 변경 탐지는 드리프트 감지다.

### Elastic Beanstalk과 배포 정책, CloudFormation과의 차이

**Elastic Beanstalk**은 애플리케이션 코드만 올리면 실행 환경을 통째로 만들어 주는 서비스다. Spring Boot JAR 파일을 올리면 EC2, Auto Scaling 그룹, 로드 밸런서, 상태 모니터링을 알아서 구성한다. Java, Tomcat, Node.js, Python, Docker 등을 지원한다.

- 만들어진 EC2·ALB는 내 계정에 그대로 보이고 **직접 설정을 바꿀 수 있다**. 편의 기능일 뿐 통제권을 가져가지 않는다.
- Beanstalk 자체는 무료이고 만들어진 리소스 요금만 낸다.
- 환경은 두 종류다. **웹 서버 환경**(HTTP 요청 처리)과 **작업자 환경**(SQS 큐의 메시지를 꺼내 처리하는 백그라운드 작업).
- Beanstalk 환경 안에 RDS를 함께 만들면 환경을 지울 때 DB도 지워진다. 운영 DB는 환경 밖에 따로 만든다.

**배포 정책**

| 정책 | 방식 | 배포 중 용량 | 특징 |
|---|---|---|---|
| 한 번에 모두(All at once) | 모든 인스턴스에 동시에 배포 | 잠시 서비스 중단 | 가장 빠르다. 개발 환경용 |
| 롤링(Rolling) | 몇 대씩 묶어 차례로 배포 | 배포 중인 묶음만큼 줄어든다 | 중단 없음. 추가 비용 없음 |
| 추가 배치를 사용한 롤링(Rolling with additional batch) | 새 인스턴스 묶음을 먼저 띄운 뒤 롤링 | **전체 용량 유지** | 약간의 추가 비용 |
| 변경 불가(Immutable) | **새 인스턴스 그룹**에 새 버전을 띄우고, 정상이면 기존 인스턴스를 교체 | 전체 용량 유지 | 기존 인스턴스를 건드리지 않아 실패 시 새 인스턴스만 종료하면 된다. 롤백이 빠르고 안전 |
| 트래픽 분할(Traffic splitting) | 새 인스턴스 그룹을 띄우고 트래픽의 **일부만** 일정 시간 보내 본다 | 전체 용량 유지 | 카나리 테스트 |

이와 별개로 **블루/그린 배포**는 환경을 하나 더 만들어 새 버전을 올린 뒤 두 환경의 URL을 맞바꾸는(CNAME 교체) 방식이다.

**Beanstalk vs CloudFormation**

| 항목 | Elastic Beanstalk | CloudFormation |
|---|---|---|
| 관점 | **애플리케이션** 중심 | **인프라** 중심 |
| 입력 | 앱 코드(JAR, WAR, Docker 이미지) | 템플릿(YAML·JSON) |
| 다루는 범위 | 웹 앱 실행에 필요한 정해진 구성 | 거의 모든 AWS 리소스 |
| 맞는 상황 | 인프라를 잘 모르는 개발자가 웹 앱을 빨리 배포 | VPC·IAM·DB까지 포함한 전체 환경을 코드로 반복 생성 |

Beanstalk은 내부적으로 CloudFormation을 써서 리소스를 만든다. 둘은 경쟁 관계가 아니라 추상화 수준이 다르다.

> 💡 **정리**: 코드만 올려 웹 앱을 빨리 띄우면 Beanstalk, 인프라 전체를 코드로 정의하면 CloudFormation이고, Beanstalk 배포에서 용량을 유지하면서 롤백이 가장 안전한 정책은 변경 불가다.

### 컨테이너 기초와 ECR

**컨테이너**는 애플리케이션과 실행에 필요한 것(JDK, 라이브러리, 설정)을 한 덩어리로 묶어 어디서나 똑같이 실행하는 기술이다. Spring Boot 개발자에게는 이미 익숙한 흐름이다.

```dockerfile
FROM eclipse-temurin:21-jre
COPY build/libs/order-api.jar app.jar
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

| 용어 | 뜻 | Java 비유 |
|---|---|---|
| 이미지 | 실행에 필요한 모든 것을 담은 읽기 전용 꾸러미 | 클래스(설계도) 또는 JAR 파일 |
| 컨테이너 | 이미지를 실행한 프로세스 | 인스턴스(실행 중인 객체) |
| 레지스트리 | 이미지를 저장하고 내려받는 저장소 | Maven Central, Nexus |
| 오케스트레이터 | 컨테이너 여러 개를 어디에 몇 개 띄울지 관리 | 서버 여러 대의 배포·재시작을 대신 해 주는 운영자 |

VM(EC2)이 OS까지 통째로 가진 집 한 채라면, 컨테이너는 OS 커널을 공유하는 방 한 칸이다. 그래서 가볍고 빨리 뜬다.

**Amazon ECR**(Elastic Container Registry)은 AWS의 컨테이너 이미지 레지스트리다. Docker Hub의 AWS판이고, 접근 권한을 IAM으로 통제한다.

- 프라이빗 리포지토리에 이미지를 올리고(push) ECS·EKS·Lambda가 내려받는다(pull).
- **이미지 스캔**: 올린 이미지의 소프트웨어 취약점을 검사한다([1장](01-security.md)의 Inspector와 연동).
- **수명 주기 정책**: 오래된 이미지를 자동으로 지워 저장 비용을 줄인다.
- 다른 리전·계정으로 이미지를 복제할 수 있다.

AWS에서 컨테이너를 돌릴 때 정해야 하는 것은 둘이다. **무엇으로 관리할지**(ECS 또는 EKS)와 **어디서 돌릴지**(EC2 또는 Fargate). 이어지는 섹션에서 차례로 본다.

> 💡 **정리**: 이미지는 설계도, 컨테이너는 실행 중인 프로세스이고, AWS에서 이미지를 보관하는 곳은 ECR이다.

### ECS 작업 정의와 서비스, 두 가지 IAM 역할

**Amazon ECS**(Elastic Container Service)는 AWS가 만든 컨테이너 오케스트레이터다. 용어 네 개만 알면 된다.

| 용어 | 뜻 | 비유 |
|---|---|---|
| 클러스터 | 작업이 돌아가는 논리적 묶음 | 서버 그룹 |
| **작업 정의**(Task Definition) | 어떤 이미지를, CPU·메모리 얼마로, 어떤 포트·환경변수·역할로 실행할지 적은 설계서 | `docker-compose.yml` |
| **작업**(Task) | 작업 정의를 실행한 것. 컨테이너 1개 이상 | 실행 중인 앱 인스턴스 1개 |
| **서비스**(Service) | 작업을 **항상 N개 유지**한다. 죽으면 다시 띄우고, ALB에 연결하고, Auto Scaling도 한다 | Auto Scaling 그룹 |

한 번 돌고 끝나는 배치는 작업을 직접 실행하고, 계속 떠 있어야 하는 API 서버는 서비스로 만든다. 작업 여러 개가 파일을 공유해야 하면 EFS(여러 곳에서 동시에 붙는 파일 시스템, [3장](03-storage.md))를 마운트한다.

**작업 역할 vs 작업 실행 역할**

작업 정의에는 IAM 역할을 두 개 적는다. 이름이 비슷해서 시험이 좋아한다(1장에서는 "태스크 역할"이라고 불렀다).

| 역할 | 누가 쓰나 | 무엇을 하나 |
|---|---|---|
| **작업 역할**(Task Role) | 컨테이너 안의 **내 애플리케이션 코드** | S3 읽기, DynamoDB 쓰기, SQS 메시지 받기 등 앱이 AWS 서비스를 호출할 때 |
| **작업 실행 역할**(Task Execution Role) | 작업을 띄우는 **ECS 자체**(컨테이너 에이전트) | ECR에서 이미지 내려받기, CloudWatch Logs로 로그 보내기, Secrets Manager·Parameter Store의 값을 환경변수로 넣어 주기 |

"컨테이너가 시작조차 못 하고 이미지를 못 받아 온다"면 실행 역할 문제이고, "앱이 떴는데 S3 호출에서 권한 오류가 난다"면 작업 역할 문제다. 작업마다 다른 작업 역할을 줄 수 있으므로, EC2 인스턴스 프로파일 하나에 모든 권한을 몰아 주는 것보다 최소 권한 원칙에 맞다.

> 💡 **정리**: 작업 정의는 설계서, 서비스는 작업 수를 유지하는 관리자이고, 앱 코드의 AWS 권한은 작업 역할, 이미지 받기와 로그 전송은 작업 실행 역할이다.

### ECS 시작 유형: EC2 vs Fargate

ECS 작업을 **어디서** 돌릴지 정하는 것이 시작 유형이다.

| 항목 | EC2 시작 유형 | Fargate 시작 유형 |
|---|---|---|
| 서버 | 내 EC2 인스턴스들이 클러스터에 등록된다 | **서버가 보이지 않는다**(서버리스 컨테이너) |
| 내가 관리하는 것 | 인스턴스 유형 선택, OS 패치, 인스턴스 수 조정, 컨테이너 에이전트 | 작업 정의의 CPU·메모리 값뿐 |
| 과금 | 띄워 둔 EC2 인스턴스 요금(작업이 없어도 나간다) | 작업이 쓴 vCPU·메모리 × 실행 시간 |
| 비용 절감 수단 | 예약 인스턴스, Savings Plans, 스팟 인스턴스 | Savings Plans, Fargate Spot(중단될 수 있는 대신 저렴) |
| 맞는 상황 | GPU나 특정 인스턴스 유형이 필요, 호스트 수준 제어 필요, 꾸준히 꽉 채워 쓰는 대규모 워크로드 | 운영 부담 최소, 트래픽 변동이 큼, 작은 팀 |

판단 기준은 단순하다. "**서버(인프라)를 관리하지 않고** 컨테이너 실행", "운영 부담이 가장 적은"이면 **Fargate**다. "호스트 OS에 접근", "GPU", "인스턴스를 꽉 채워 비용 최적화"면 EC2 시작 유형이다.

Fargate 작업은 작업마다 자기 네트워크 인터페이스와 사설 IP를 받는다. 그래서 작업 단위로 Security Group을 붙일 수 있다. 프라이빗 서브넷의 Fargate 작업이 ECR에서 이미지를 받으려면 NAT Gateway나 VPC 엔드포인트([8장](08-network.md))가 필요하다는 점도 연결해서 기억한다.

> 💡 **정리**: 서버 관리 없이 컨테이너를 돌리면 Fargate, 호스트 제어나 특수 인스턴스가 필요하면 EC2 시작 유형이다.

### EKS와 ECS vs EKS

**Amazon EKS**(Elastic Kubernetes Service)는 관리형 **Kubernetes**(쿠버네티스, 오픈소스 컨테이너 오케스트레이터)다. Kubernetes의 컨트롤 플레인(클러스터를 지휘하는 관리 서버들)을 AWS가 여러 AZ에 걸쳐 운영해 주고, 나는 워크로드만 올린다. 컨테이너가 실제로 도는 노드는 EC2(관리형 노드 그룹)나 Fargate 중에서 고른다.

| 항목 | ECS | EKS |
|---|---|---|
| 정체 | AWS 고유 오케스트레이터 | 표준 Kubernetes |
| 배우기 | 쉽다. 개념이 적다 | 어렵다. Kubernetes 지식 필요 |
| AWS 연동 | 가장 매끄럽다 | 잘 되지만 설정할 것이 더 많다 |
| 이식성 | AWS에서만 | 온프레미스·다른 클라우드의 Kubernetes와 같은 매니페스트·도구를 쓴다 |
| 맞는 상황 | 컨테이너를 새로 시작, 단순하게 운영 | **이미 Kubernetes를 쓰고 있음**, 멀티 클라우드·하이브리드, Kubernetes 생태계 도구(Helm 등) 사용 |

문제에 "Kubernetes", "기존 매니페스트를 그대로", "오픈소스 도구와 호환", "다른 클라우드로 옮길 수 있게"가 나오면 EKS다. 그런 말이 없고 "가장 단순하게", "운영 부담 최소"면 ECS(+ Fargate)다.

온프레미스 서버에서도 같은 방식으로 컨테이너를 관리하고 싶을 때 쓰는 ECS Anywhere와 EKS Anywhere는 이름만 알아 둔다.

> 💡 **정리**: Kubernetes라는 말이나 이식성 요구가 있으면 EKS, 없으면 더 단순한 ECS다.

### Lambda 기본: 트리거, 실행 시간, 메모리

**AWS Lambda**는 서버 없이 **함수** 단위로 코드를 실행하는 서비스다. 이벤트가 오면 실행되고, 실행된 만큼만 요금을 낸다. 요청이 없으면 요금도 없다. Spring으로 치면 `@EventListener`나 `@Scheduled` 메서드 하나만 떼어 내 AWS에 맡기는 것이다.

**트리거(호출 방식) 세 가지**

| 방식 | 대표 트리거 | 동작 |
|---|---|---|
| 동기 호출 | API Gateway, ALB | 호출한 쪽이 응답을 기다린다. 오류도 그대로 돌아간다 |
| 비동기 호출 | S3 이벤트, SNS, EventBridge | Lambda가 이벤트를 내부 큐에 받아 두고 실행한다. 실패하면 자동으로 다시 시도하고, 끝내 실패한 이벤트는 DLQ(Dead Letter Queue, 실패 메시지 보관 큐)나 대상(destination)으로 보낼 수 있다 |
| 이벤트 소스 매핑 | SQS, Kinesis, DynamoDB Streams | **Lambda가 큐·스트림을 대신 폴링**해서 메시지를 묶음으로 가져와 실행한다 |

**주요 한도와 설정**

| 항목 | 내용 |
|---|---|
| 실행 시간 | 시험 기준 **한 번 실행에 최대 15분(900초)**. 넘으면 강제 종료 |
| 메모리 | 128MB~10,240MB. **CPU는 메모리에 비례**해 함께 늘어난다. CPU만 따로 고를 수 없다 |
| 임시 저장소(`/tmp`) | 512MB~10,240MB. 실행 환경이 사라지면 함께 사라진다 |
| 배포 패키지 | zip은 압축 50MB·압축 해제 250MB, 컨테이너 이미지는 10GB까지 |
| 과금 | 요청 수 + 실행 시간 × 설정한 메모리 |

실행 시간 한도는 문서마다 표기가 다를 수 있다(공식 FAQ는 15분, 최근 할당량 문서는 더 긴 값을 적고 있다). 시험 문제는 15분을 기준으로 나오므로 "15분을 넘는 작업은 Lambda 하나로 못 한다"로 외운다.

메모리를 올리면 CPU도 늘어 실행 시간이 줄어든다. 그래서 메모리를 올렸는데 총비용이 오히려 줄어드는 경우가 있다. "Lambda 함수가 느리다, CPU가 부족하다"의 답은 메모리 증설이다.

권한은 [1장](01-security.md)의 역할 구조 그대로다. 함수가 다른 AWS 서비스를 부를 때는 **실행 역할**, 누가 이 함수를 호출할 수 있는지는 함수의 **리소스 기반 정책**으로 정한다.

Lambda는 상태를 기억하지 않는다(stateless). 세션이나 데이터는 DynamoDB, S3, ElastiCache 같은 바깥 저장소에 둔다.

> 💡 **정리**: Lambda는 이벤트가 올 때만 실행되고 실행한 만큼만 내며, 한 번에 15분을 넘길 수 없고 CPU를 늘리려면 메모리를 올린다.

### Lambda 동시성과 콜드 스타트, VPC 연결

**동시성**(Concurrency)은 같은 순간에 실행 중인 함수 인스턴스의 수다. 요청이 동시에 100개 오면 실행 환경 100개가 뜬다. 계정에는 리전별 동시성 한도(기본 1,000, 상향 요청 가능)가 있고, 넘으면 요청이 **스로틀링**(한도 초과로 거절)된다.

| 설정 | 하는 일 | 비용 | 쓰는 경우 |
|---|---|---|---|
| **예약 동시성**(Reserved) | 이 함수 몫으로 동시성을 **떼어 두고**, 동시에 그 이상은 못 쓰게 **상한도 건다** | 추가 요금 없음 | 중요한 함수의 몫 보장. 또는 뒤의 DB를 보호하려고 함수의 최대 동시 실행 수를 제한 |
| **프로비저닝된 동시성**(Provisioned) | 실행 환경을 **미리 띄워 초기화까지 끝내 둔다** | 띄워 둔 만큼 요금 | 콜드 스타트를 없애야 하는 지연 시간에 민감한 API |

**콜드 스타트**는 실행 환경이 새로 만들어질 때 생기는 지연이다. 코드를 내려받고, 런타임(JVM)을 띄우고, 초기화 코드를 실행하는 시간이 첫 요청에 더해진다. JVM과 Spring 컨텍스트는 뜨는 데 오래 걸려서 Java 함수가 특히 불리하다. 대책은 둘이다.

- **프로비저닝된 동시성**: 미리 띄워 둔다. 확실하지만 요금이 든다.
- **SnapStart**: 초기화가 끝난 실행 환경을 스냅샷으로 떠 두고, 새 환경을 그 스냅샷에서 복원한다. Java 11 이상을 지원한다.

**VPC 연결**

Lambda 함수는 기본적으로 AWS가 관리하는 네트워크에서 실행된다. 인터넷과 AWS 공용 엔드포인트에는 닿지만, **내 VPC의 프라이빗 리소스(RDS, ElastiCache)에는 닿지 못한다**. 닿게 하려면 함수에 VPC의 서브넷과 Security Group을 지정한다.

- VPC에 연결한 함수는 그 서브넷의 규칙을 따른다. **인터넷으로 나가려면 프라이빗 서브넷 + NAT Gateway**가 필요하다. 퍼블릭 서브넷에 연결해도 함수에는 퍼블릭 IP가 없어 인터넷이 안 된다.
- VPC 안에서 S3·DynamoDB·SQS를 호출하려면 NAT Gateway 또는 VPC 엔드포인트([8장](08-network.md))를 쓴다.
- 함수가 순식간에 수백 개로 늘면 RDS 연결 수가 바닥난다. **RDS Proxy**(DB 연결을 풀로 모아 재사용해 주는 프록시)를 사이에 둔다. HikariCP를 함수 바깥에 따로 둔 셈이다.

**그 밖의 기능**

- **계층**(Layer): 여러 함수가 함께 쓰는 라이브러리·의존성을 따로 묶어 올리는 zip. 함수 하나에 5개까지 붙인다. 배포 패키지가 작아지고 공통 코드를 한곳에서 관리한다.
- **버전과 별칭**: 별칭에 가중치를 줘서 새 버전으로 트래픽을 조금씩 옮길 수 있다.
- **Lambda@Edge**: CloudFront 엣지 로케이션에서 실행되는 Lambda로, 요청·응답을 사용자 가까이에서 가공한다.

> 💡 **정리**: 함수 몫 보장과 상한은 예약 동시성, 콜드 스타트 제거는 프로비저닝된 동시성(Java는 SnapStart도), VPC에 연결한 함수가 인터넷에 나가려면 NAT Gateway가 필요하다.

### 전형적인 서버리스 아키텍처 패턴

시험의 "서버리스", "운영 부담 최소", "사용량이 들쭉날쭉" 문제는 몇 가지 정해진 조합으로 답이 나온다. API Gateway, SQS, SNS, EventBridge, Step Functions의 자세한 내용은 [6장](06-analytics-integration.md)에 있고, 여기서는 조합만 본다.

**패턴 1. 서버리스 웹 API**

```
사용자 ─→ CloudFront ─→ S3 (React 정적 파일)
   │
   └────→ API Gateway ─→ Lambda ─→ DynamoDB
              │
          Cognito (로그인·토큰 검증)
```

Spring Boot로 치면 컨트롤러 진입점이 API Gateway, 서비스 로직이 Lambda, 저장소가 DynamoDB다. 서버가 한 대도 없고, 요청이 없으면 비용도 거의 없으며, 모든 구성 요소가 자동으로 확장된다. 관계형 DB가 꼭 필요하면 DynamoDB 자리에 Aurora Serverless([5장](05-cdn-database.md))를 둔다.

**패턴 2. 파일 업로드 후 자동 처리**

```
사용자 ─→ S3 버킷 ──(객체 생성 이벤트)──→ Lambda ─→ 결과를 다른 S3 버킷·DynamoDB에 저장
```

이미지 썸네일 생성, 업로드된 CSV 파싱, 메타데이터 추출이 여기에 해당한다. 원본 버킷과 결과 버킷을 **따로** 둬야 한다. 같은 버킷에 결과를 쓰면 그 이벤트가 다시 함수를 불러 무한 반복된다.

**패턴 3. 큐로 완충하는 비동기 처리**

```
API Gateway ─→ Lambda(접수) ─→ SQS ─→ Lambda(처리) ─→ DB
                                 └─→ DLQ (반복 실패한 메시지)
```

주문 폭주처럼 요청이 몰릴 때 SQS가 완충 역할을 해서 뒤의 DB를 보호한다. 처리 함수가 실패해도 메시지는 큐에 남아 다시 처리된다. "트래픽 급증에도 요청을 잃지 않게", "구성 요소를 느슨하게 결합"이 키워드다.

**패턴 4. 스케줄과 워크플로**

| 요구 | 조합 |
|---|---|
| 매일 새벽 정해진 시각에 실행(cron) | EventBridge 스케줄 → Lambda |
| 한 이벤트를 여러 시스템에 동시에 전달(fan-out) | SNS → 여러 SQS·Lambda |
| 여러 단계를 순서·분기·재시도와 함께 실행, 전체가 15분을 넘김 | Step Functions가 Lambda들을 차례로 호출 |

> 💡 **정리**: 서버리스 웹 API는 API Gateway + Lambda + DynamoDB, 파일 처리는 S3 이벤트 → Lambda, 몰리는 요청은 SQS로 완충하고, 긴 다단계 작업은 Step Functions로 엮는다.

### Lambda vs Fargate vs EC2 선택 기준

컴퓨팅을 고르는 문제는 "얼마나 오래 도는가", "누가 서버를 관리하는가", "얼마나 꾸준히 쓰는가" 세 가지로 갈린다.

| 항목 | Lambda | Fargate (ECS·EKS) | EC2 |
|---|---|---|---|
| 실행 단위 | 함수 | 컨테이너 | 가상 서버 |
| 실행 시간 | 짧다(시험 기준 15분 이내) | 제한 없음 | 제한 없음 |
| 서버 관리 | 없음 | 없음 | OS 패치·용량까지 직접 |
| 요청이 없을 때 | 비용 없음(0으로 줄어든다) | 떠 있는 작업만큼 낸다 | 켜 둔 인스턴스만큼 낸다 |
| 확장 속도 | 요청마다 즉시 | 작업 단위(수십 초~분) | 인스턴스 단위(분) |
| 제어 수준 | 가장 낮다 | 중간 | 가장 높다(OS, GPU, 전용 호스트, 라이선스) |
| 맞는 워크로드 | 이벤트 처리, 간헐적·짧은 작업, 사용량이 들쭉날쭉한 API | 오래 떠 있는 API 서버, 15분을 넘는 작업, 기존 컨테이너화된 앱 | 특수 OS·소프트웨어, 라이선스 제약, 꾸준하고 예측 가능한 대규모 부하 |

판단 순서는 이렇다.

1. 작업이 **15분 안에 끝나고 이벤트로 시작**하나? → Lambda
2. 15분을 넘거나 **계속 떠 있어야** 하고, 서버는 관리하기 싫은가? → Fargate
3. OS 수준 제어, GPU, 라이선스, 특정 인스턴스 유형이 필요한가? → EC2
4. 기존 Spring Boot 앱을 **코드 변경을 최소로** 옮기나? → 컨테이너로 싸서 Fargate, 또는 Elastic Beanstalk

**AWS Batch**는 배치 작업 전용 관리형 서비스다. 작업을 **작업 큐**에 넣으면 Batch가 **컴퓨팅 환경**(EC2, 스팟, Fargate)을 필요한 만큼 띄워 컨테이너로 실행하고, 끝나면 줄인다. 실행 시간 제한이 없고 스팟 인스턴스로 비용을 크게 줄일 수 있다. "몇 시간 걸리는 대량 배치", "수천 개의 계산 작업을 병렬로", "작업 사이 의존 관계"가 키워드다. Lambda는 15분 한도 때문에 오답이 된다.

**AWS App Runner**는 컨테이너 이미지나 소스 코드를 주면 로드 밸런서·확장·HTTPS까지 갖춘 웹 서비스를 만들어 주는 서비스다. 공식 문서 기준으로 현재 신규 고객을 받지 않으므로 이름과 용도만 알아 둔다.

> 💡 **정리**: 짧고 간헐적인 이벤트 처리는 Lambda, 오래 도는 컨테이너를 서버 없이는 Fargate, OS 제어가 필요하면 EC2, 몇 시간짜리 대량 배치는 AWS Batch다.

### 9장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| 같은 인프라를 반복해서 똑같이 생성, 인프라 버전 관리 | CloudFormation |
| 스택 업데이트 전에 바뀔 내용 확인 | 변경 세트 |
| 여러 계정·리전에 같은 템플릿 배포 | StackSets |
| 콘솔에서 수동으로 바꾼 리소스 찾기 | 드리프트 감지 |
| 스택을 지워도 DB·버킷은 보존 | `DeletionPolicy: Retain` (또는 `Snapshot`) |
| 인프라를 모르는 개발자가 웹 앱을 빨리 배포 | Elastic Beanstalk |
| Beanstalk에서 용량 유지 + 실패 시 빠른 롤백 | 변경 불가(Immutable) 배포 |
| 컨테이너 이미지 저장 | ECR |
| 서버 관리 없이 컨테이너 실행 | ECS + Fargate |
| 컨테이너 앱이 S3·DynamoDB 호출 | 작업 역할 |
| ECS가 ECR 이미지 내려받기, 로그 전송, 비밀값 주입 | 작업 실행 역할 |
| Kubernetes, 기존 매니페스트 유지, 멀티 클라우드 | EKS |
| S3 업로드 시 자동 처리, 간헐적 이벤트, 비용 최소 | Lambda |
| 서버리스 REST API | API Gateway + Lambda + DynamoDB |
| Lambda 콜드 스타트 제거 | 프로비저닝된 동시성 (Java는 SnapStart) |
| Lambda가 DB를 과부하시키지 않게 동시 실행 수 제한 | 예약 동시성 |
| Lambda에서 RDS 연결 수 고갈 | RDS Proxy |
| Lambda가 프라이빗 RDS에 접근 | 함수를 VPC에 연결 (인터넷도 필요하면 NAT Gateway) |
| 15분을 넘는 작업 | Fargate, AWS Batch, 또는 Step Functions로 나누기 |
| 몇 시간짜리 대량 배치, 비용 최소 | AWS Batch + 스팟 |

> 💡 **정리**: 이 장의 문제는 "운영 부담 최소"면 관리형·서버리스 쪽으로, "제어·호환성"이면 EC2·EKS 쪽으로 기운다.
