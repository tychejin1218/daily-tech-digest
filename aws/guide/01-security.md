1장. 보안·권한 — 출제 비중이 가장 큰 영역(보안 아키텍처 설계 30%)의 바탕. 뒷부분의 KMS·Secrets Manager·보안 서비스는 7장에서 더 깊이 다루므로, 처음에는 가볍게 읽고 7장 때 다시 본다. 읽은 뒤 [연습 문제](01-security-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [IAM이란](https://docs.aws.amazon.com/IAM/latest/UserGuide/introduction.html) · [IAM 보안 모범 사례](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html) · [IAM FAQ](https://aws.amazon.com/iam/faqs/)
- [루트 사용자](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_root-user.html) · [MFA](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_credentials_mfa.html)
- [IAM 역할](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles.html) · [EC2에서 역할 쓰기](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use_switch-role-ec2.html) · [STS AssumeRole](https://docs.aws.amazon.com/STS/latest/APIReference/API_AssumeRole.html)
- [정책 평가 로직](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html) · [권한 경계](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_boundaries.html) · [SCP](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html) · [S3 버킷 정책](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucket-policies.html)
- [KMS 개요](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html) · [Secrets Manager](https://docs.aws.amazon.com/secretsmanager/latest/userguide/intro.html) · [Parameter Store](https://docs.aws.amazon.com/systems-manager/latest/userguide/systems-manager-parameter-store.html)
- [IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/what-is.html) · [Cognito](https://docs.aws.amazon.com/cognito/latest/developerguide/what-is-amazon-cognito.html)

### IAM의 큰 그림: 누가, 무엇을, 어디에

IAM(Identity and Access Management, AWS 계정 안의 인증·인가 시스템)은 모든 AWS API 호출에 대해 "**누가**(Principal) **무엇을**(Action) **어디에**(Resource) 해도 되는가"를 판단한다. 콘솔 클릭, AWS CLI, Spring 앱의 AWS SDK 호출이 전부 결국 API 호출이라서 같은 규칙을 탄다.

Spring Security에 빗대면 이렇다.

| IAM | Spring Security 비유 | 설명 |
|---|---|---|
| 사용자(User) | 로그인 계정 | 사람 또는 프로그램 하나. 영구 자격 증명(비밀번호, 액세스 키)을 가진다 |
| 그룹(Group) | 권한을 묶은 부서 | 사용자 여러 명에게 같은 정책을 한 번에 붙이는 용도. 그룹 안에 그룹은 못 넣는다 |
| 역할(Role) | 잠깐 쓰는 인증 토큰 | 주인이 정해지지 않은 권한 묶음. 필요한 쪽이 "맡아서(Assume)" 임시 자격 증명을 받는다 |
| 정책(Policy) | `@PreAuthorize` 규칙 | 무엇을 허용·거부할지 적은 JSON 문서. 사용자·그룹·역할에 붙인다 |

IAM은 **글로벌 서비스**다. 리전을 고르지 않고, 한 번 만든 사용자·역할은 모든 리전에서 쓴다.

기본값은 **전부 거부**다. 새로 만든 사용자는 아무것도 못 하고, 정책으로 허용한 것만 할 수 있다. 이게 최소 권한 원칙(필요한 권한만 주는 것)의 출발점이다.

> 💡 **정리**: IAM은 모든 API 호출에 "누가·무엇을·어디에"를 묻고, 명시적으로 허용하지 않은 건 전부 거부한다.

### 루트 사용자와 MFA

AWS 계정을 처음 만들 때 쓴 이메일 계정이 **루트 사용자**(계정의 모든 권한을 가진 최상위 계정)다. 결제 정보 변경, 계정 해지 같은 일부 작업은 루트만 할 수 있고, IAM 정책으로 루트의 권한을 줄일 수도 없다(단, Organizations의 SCP는 멤버 계정의 루트에도 적용된다. 뒤에서 다룬다).

그래서 시험과 실무 모두 정답 패턴이 정해져 있다.

1. 루트 사용자에 **MFA**(Multi-Factor Authentication, 비밀번호 + OTP 같은 2단계 인증)를 건다.
2. 루트 사용자의 **액세스 키는 만들지 않는다**(있으면 지운다).
3. 일상 작업은 관리자 권한을 가진 IAM 사용자나 IAM Identity Center 계정으로 한다.
4. 루트는 루트만 할 수 있는 작업에만 쓴다.

IAM 사용자에게도 MFA를 걸 수 있고, 정책의 조건(`aws:MultiFactorAuthPresent`)으로 "MFA로 로그인했을 때만 삭제 허용" 같은 규칙도 만들 수 있다.

> 💡 **정리**: 루트 사용자는 MFA를 걸고 금고에 넣어 둔다. 보기 중에 "루트 사용자로 작업" 또는 "루트 액세스 키 사용"이 있으면 거의 항상 오답이다.

### IAM 정책 문서 읽는 법

정책은 JSON 문서이고, 시험에 정책 JSON을 보여 주고 "이 정책으로 무엇이 가능한가"를 묻는 문제가 나온다. 구조는 단순하다.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::order-files/*",
      "Condition": {
        "IpAddress": { "aws:SourceIp": "203.0.113.0/24" }
      }
    }
  ]
}
```

- `Effect`: `Allow` 또는 `Deny`
- `Action`: 허용·거부할 API. `서비스:동작` 형식이고 `s3:*`처럼 와일드카드를 쓸 수 있다
- `Resource`: 대상. ARN(Amazon Resource Name, AWS 리소스의 고유 주소)으로 쓴다. 위 예시는 `order-files` 버킷 안의 객체 전부
- `Condition`: 추가 조건. IP, MFA 여부, 태그, 시간 등

`Version`의 `2012-10-17`은 날짜가 아니라 정책 언어 버전이다. 그대로 쓴다.

정책을 어디에 두느냐에 따라 종류가 나뉜다.

| 종류 | 설명 | 언제 쓰나 |
|---|---|---|
| AWS 관리형 정책 | AWS가 만들어 둔 정책(예: `ReadOnlyAccess`) | 빠르게 시작할 때 |
| 고객 관리형 정책 | 내가 만든 재사용 가능한 정책 | 여러 사용자·역할에 같은 규칙을 줄 때. 실무 기본값 |
| 인라인 정책 | 특정 사용자·역할 하나에 박혀 있는 정책 | 그 주체와 1:1로 묶여야 할 때만 |

> 💡 **정리**: 정책은 Effect·Action·Resource·Condition 네 칸만 읽으면 된다. 재사용은 고객 관리형, 1:1 고정은 인라인.

### 정책 평가 순서: 명시적 Deny가 이긴다

하나의 요청에 여러 정책이 걸려 있으면 AWS는 이 순서로 판단한다.

1. 어딘가에 **명시적 Deny**가 있으면 → 거부. 다른 Allow가 몇 개 있어도 소용없다.
2. Deny는 없고 **Allow가 있으면** → 허용.
3. 둘 다 없으면 → **기본 거부**(암묵적 Deny).

Spring으로 치면 `denyAll()` 규칙이 `permitAll()`보다 항상 먼저 걸리는 구조다.

같은 계정 안에서는 자격 증명 기반 정책(사용자·역할에 붙인 정책)과 리소스 기반 정책(S3 버킷 정책처럼 리소스에 붙인 정책) 중 **한쪽만 허용해도** 통과한다. 하지만 **다른 계정**에서 접근할 때는 **양쪽 모두** 허용해야 한다. 내 쪽 정책이 "B 계정 버킷 읽기 허용"이어도, B 계정 버킷 정책이 내 계정을 허용하지 않으면 거부된다.

여기에 "최대 한도"를 정하는 장치가 두 개 더 있다. 둘 다 **권한을 주지는 않고 줄이기만** 한다.

| 장치 | 적용 범위 | 비유 |
|---|---|---|
| 권한 경계(Permissions Boundary) | 특정 IAM 사용자·역할 하나 | "이 직원은 아무리 권한을 받아도 여기까지만" |
| SCP(서비스 제어 정책) | Organizations의 계정·OU 전체 | "이 부서(계정) 전체는 이 서비스를 못 쓴다" |

실제 권한은 **모든 장치가 허용하는 범위의 교집합**이다. 사용자 정책이 `s3:*`를 허용해도, 권한 경계나 SCP가 S3를 허용하지 않으면 못 쓴다.

> 💡 **정리**: 명시적 Deny > Allow > 기본 거부. 권한 경계와 SCP는 상한선일 뿐 권한을 주지 않고, 다른 계정 접근은 양쪽 모두 허용해야 한다.

### IAM 역할과 임시 자격 증명

역할은 시험 보안 문제의 핵심이다. 사용자는 액세스 키(영구 자격 증명)를 들고 다녀야 하는데, 이 키가 코드·설정 파일·AMI에 들어가면 유출 위험이 크다. 역할은 키를 들고 다니지 않는다. 필요한 쪽이 역할을 맡으면 **STS**(Security Token Service, 임시 자격 증명 발급 서비스)가 만료 시간이 있는 임시 키를 내준다. 만료되면 다시 받으면 되고, SDK가 이걸 자동으로 처리한다.

역할에는 정책이 두 종류 붙는다.

- **신뢰 정책**(Trust Policy): 누가 이 역할을 맡을 수 있나 (예: EC2 서비스, 계정 B)
- **권한 정책**(Permissions Policy): 이 역할을 맡으면 무엇을 할 수 있나 (예: S3 읽기)

역할을 쓰는 대표 상황은 네 가지다.

| 상황 | 방법 |
|---|---|
| EC2 위의 Spring 앱이 S3·DynamoDB를 호출 | 역할을 **인스턴스 프로파일**(역할을 EC2에 붙이는 껍데기)로 연결. SDK가 인스턴스 메타데이터에서 임시 키를 자동으로 가져온다 |
| Lambda·ECS 태스크가 다른 AWS 서비스를 호출 | Lambda 실행 역할, ECS 태스크 역할을 지정 |
| 계정 A의 앱이 계정 B의 리소스에 접근(cross-account) | 계정 B에 역할을 만들고 신뢰 정책에 계정 A를 넣는다. 계정 A가 `AssumeRole` 호출 |
| 회사 계정(SSO)·외부 IdP로 로그인한 사람이 AWS 사용 | 페더레이션(외부 인증 결과를 믿고 역할을 내주는 것). 보통 IAM Identity Center로 처리 |

```bash
# 계정 B의 역할을 맡아 임시 자격 증명 받기
aws sts assume-role \
  --role-arn arn:aws:iam::222222222222:role/ReadOrderBucket \
  --role-session-name order-batch
```

Spring 앱 코드에는 키를 적지 않는다. AWS SDK는 기본 자격 증명 체인(환경변수 → 설정 파일 → 컨테이너·인스턴스 역할 순서로 찾는 규칙)을 따르므로, EC2에 역할만 붙여 두면 코드 수정 없이 동작한다.

> 💡 **정리**: AWS 안에서 돌아가는 코드가 다른 AWS 서비스를 부르면 답은 항상 역할이다. 액세스 키를 코드·환경변수·AMI에 넣는 보기는 오답이다.

### 자격 증명 기반 정책 vs 리소스 기반 정책

같은 "S3 버킷 접근 허용"도 두 곳에 쓸 수 있다.

- **자격 증명 기반**: 사용자·역할 쪽에 붙인다. "이 역할은 버킷 X를 읽을 수 있다"
- **리소스 기반**: 리소스 쪽에 붙인다. "버킷 X는 이 역할(또는 계정 B)의 읽기를 받아 준다". `Principal` 항목이 있다는 게 특징이다

```json
{
  "Effect": "Allow",
  "Principal": { "AWS": "arn:aws:iam::222222222222:root" },
  "Action": "s3:GetObject",
  "Resource": "arn:aws:s3:::order-files/*"
}
```

위는 S3 버킷 정책으로, 계정 B(`222222222222`)에게 객체 읽기를 허용한다. 계정 B에서도 자기 사용자·역할에게 같은 권한을 줘야 실제로 접근된다(다른 계정은 양쪽 허용).

리소스 기반 정책을 지원하는 대표 서비스는 S3 버킷, SQS 큐, SNS 토픽, KMS 키, Lambda 함수다. 리소스 기반 정책으로 다른 계정에 직접 열어 주면 그 계정은 **자기 권한을 버리지 않고** 접근한다. 역할을 맡는 방식은 그 순간 원래 권한을 내려놓고 역할 권한만 갖게 된다는 차이가 있다.

> 💡 **정리**: `Principal`이 있으면 리소스 기반 정책이다. 다른 계정에 S3·SQS·KMS를 열어 줄 때는 리소스 정책 + 상대 계정의 IAM 허용이 함께 필요하다.

### AWS Organizations와 SCP

회사가 커지면 계정을 하나로 쓰지 않고 개발·운영·보안처럼 **여러 계정**으로 나눈다. 장애나 실수의 영향 범위를 계정 단위로 끊기 위해서다. 이 계정들을 한곳에서 관리하는 서비스가 **AWS Organizations**다.

- **관리 계정**(Management Account): 조직을 만든 계정. 결제를 한데 모은다(통합 결제)
- **OU**(Organizational Unit, 계정을 묶는 폴더): 예) `Prod` OU, `Dev` OU
- **SCP**(Service Control Policy, 서비스 제어 정책): OU나 계정에 붙여 "이 계정들에서는 최대 여기까지만 가능"을 정한다

SCP 시험 포인트는 셋이다.

1. SCP는 **권한을 주지 않는다**. 각 계정 안에서 IAM으로 허용해야 실제로 쓸 수 있다.
2. SCP는 멤버 계정의 **루트 사용자에게도 적용**된다. IAM으로는 루트를 못 막지만 SCP로는 막을 수 있다.
3. **관리 계정에는 적용되지 않는다**. 그래서 관리 계정에는 워크로드를 두지 않는다.

자주 나오는 SCP 예시는 "특정 리전 외에는 리소스 생성 금지", "CloudTrail 끄기 금지", "모든 계정에서 특정 서비스 사용 금지"다.

> 💡 **정리**: 여러 계정 전체에 "절대 하면 안 되는 것"을 강제하려면 SCP. 단, SCP는 상한선이라 각 계정의 IAM 허용이 따로 필요하고 관리 계정에는 걸리지 않는다.

### 사람과 앱 사용자의 로그인: Identity Center와 Cognito

"로그인"이 나오면 **누가** 로그인하는지부터 구분한다.

| 누가 | 서비스 | 설명 |
|---|---|---|
| 회사 직원이 여러 AWS 계정 콘솔에 | **IAM Identity Center** (옛 이름 AWS SSO) | 한 번 로그인으로 여러 계정에 접근. 회사 IdP(Active Directory, Okta 등)와 연결 가능. 직원마다 IAM 사용자를 만드는 것보다 이게 권장 방식 |
| 내 서비스의 고객이 웹·모바일 앱에 | **Amazon Cognito 사용자 풀** | 회원가입·로그인·소셜 로그인을 대신 처리하고 JWT 토큰을 발급. Spring으로 직접 만들던 회원 인증을 맡기는 것 |
| 앱 사용자가 S3·DynamoDB에 직접 접근 | **Amazon Cognito 자격 증명 풀** | 로그인한 앱 사용자에게 제한된 임시 AWS 자격 증명을 내준다 |

시험에서 "모바일 앱 사용자 수백만 명이 로그인하고, 각자 자기 S3 폴더에만 업로드"라면 Cognito다. "직원 50명이 계정 10개를 오가며 콘솔 사용"이라면 Identity Center다. 고객마다 IAM 사용자를 만드는 보기는 오답이다.

> 💡 **정리**: 직원의 AWS 접근은 IAM Identity Center, 내 앱의 고객 로그인은 Cognito. 고객용 IAM 사용자는 만들지 않는다.

### KMS로 데이터 암호화하기

**KMS**(Key Management Service)는 암호화 키를 만들고 보관하는 서비스다. 키 자체는 KMS 밖으로 나오지 않고, "이 데이터 암호화해 줘 / 복호화해 줘" 요청만 받는다. S3, EBS, RDS 같은 서비스의 "암호화" 체크박스 뒤에는 대부분 KMS가 있다.

**키의 종류**

| 종류 | 누가 관리 | 특징 |
|---|---|---|
| AWS 관리형 키 (예: `aws/s3`) | AWS | 서비스에서 암호화를 켜면 자동 생성. 키 정책을 바꿀 수 없다 |
| 고객 관리형 키 | 나 | 키 정책으로 누가 쓸지 직접 정한다. 자동 교체를 켜고 끌 수 있고, 사용 기록이 CloudTrail에 남는다 |

"누가 키를 쓸 수 있는지 직접 통제", "키 사용 감사", "다른 계정과 암호화 데이터 공유"라는 조건이 붙으면 **고객 관리형 키**가 정답이다.

**봉투 암호화**(Envelope Encryption): KMS에 직접 보내서 암호화할 수 있는 데이터는 4KB까지다. 큰 데이터는 KMS가 **데이터 키**를 하나 만들어 주고, 그 데이터 키로 데이터를 암호화한 뒤, 데이터 키는 KMS 키로 암호화해서 데이터 옆에 같이 저장한다. 편지(데이터)를 봉투(데이터 키)에 넣고 봉투를 금고 열쇠(KMS 키)로 잠그는 구조다. S3·EBS가 내부적으로 이렇게 동작한다.

**S3 서버 측 암호화 선택지**

- SSE-S3: S3가 키를 알아서 관리. 새 객체는 기본으로 이게 적용된다
- SSE-KMS: KMS 키 사용. 키 접근 통제와 감사 기록이 필요할 때
- SSE-C: 고객이 요청마다 키를 직접 보낸다. AWS에 키를 맡기면 안 된다는 조건일 때

전송 중 암호화는 TLS(HTTPS)로 하고, 인증서는 **ACM**(AWS Certificate Manager, 무료 TLS 인증서 발급·자동 갱신)으로 ALB·CloudFront에 붙인다.

> 💡 **정리**: 키 통제·감사가 필요하면 고객 관리형 KMS 키, 그냥 암호화만 되면 되면 SSE-S3나 AWS 관리형 키. 큰 데이터는 데이터 키로 암호화하는 봉투 암호화다.

### 비밀값 보관: Secrets Manager와 Parameter Store

Spring의 `application.yml`에 DB 비밀번호를 적어 Git에 올리는 대신 AWS에 보관하는 방법이 두 가지 있다.

| 항목 | Systems Manager Parameter Store | Secrets Manager |
|---|---|---|
| 용도 | 일반 설정값 + 간단한 비밀 | 비밀 전용 |
| 암호화 | `SecureString` 타입이면 KMS로 암호화 | 항상 KMS로 암호화 |
| 자동 교체(Rotation) | 없음 (직접 구현) | **내장**. RDS·Aurora 등은 바로 연동 |
| 비용 | 표준 파라미터는 무료 | 비밀 하나당 월 요금 |
| 다른 리전 복제 | 없음 | 지원 |

판단 기준은 거의 한 줄이다. "**자동으로 주기적 교체**"가 나오면 Secrets Manager, "**비용 최소**·단순 설정값"이면 Parameter Store.

Spring Boot에서는 Spring Cloud AWS를 쓰면 `spring.config.import`로 두 저장소의 값을 프로퍼티처럼 읽을 수 있다. 이때도 앱은 키가 아니라 **역할**로 저장소에 접근한다.

> 💡 **정리**: 자동 교체가 필요하면 Secrets Manager, 비용을 아끼는 단순 설정·비밀은 Parameter Store. 둘 다 앱은 역할로 접근한다.

### 이름이 비슷한 보안 서비스 구별하기

보안 영역에는 이름만 보고는 헷갈리는 서비스가 많다. 시험은 "이 상황에 맞는 서비스"를 고르게 하므로, **무엇을 막거나 찾는지** 한 줄로 외워 둔다.

| 서비스 | 하는 일 | 시험 키워드 |
|---|---|---|
| **AWS WAF** | 웹 요청을 규칙으로 걸러 낸다(L7). ALB·CloudFront·API Gateway에 붙인다 | SQL 인젝션, XSS, 특정 IP·국가 차단, 요청 속도 제한 |
| **AWS Shield** | DDoS(대량 트래픽 공격) 방어. Standard는 모든 고객에게 자동·무료, Advanced는 유료(대응팀 지원, 공격 비용 보호) | DDoS |
| **Amazon GuardDuty** | CloudTrail, VPC 흐름 로그, DNS 로그를 분석해 **위협을 탐지**한다. 에이전트 설치 없음 | 비정상 API 호출, 악성 IP 통신, 계정 탈취 의심 |
| **Amazon Inspector** | EC2·컨테이너 이미지·Lambda의 **소프트웨어 취약점(CVE)** 을 스캔 | 패치 안 된 취약점, 취약점 스캔 자동화 |
| **Amazon Macie** | S3에 있는 **민감 정보**(개인정보 등)를 찾아낸다 | S3의 PII, 개인정보 노출 탐지 |
| **AWS Security Hub** | 위 서비스들의 결과를 한 화면에 모으고 모범 사례 점검 | 보안 상태 통합 대시보드 |
| **AWS Config** | 리소스 설정 변경 이력과 규칙 위반 점검 | "S3 퍼블릭 버킷이 생기면 알림", 설정 규정 준수 |
| **AWS CloudTrail** | **누가 언제 어떤 API를 호출했는지** 기록 | 감사, 누가 지웠나 추적 |

헷갈리는 쌍은 이렇게 기억한다.

- WAF는 **웹 공격 내용**을 본다, Shield는 **트래픽 양**을 본다.
- GuardDuty는 **수상한 행동**을 찾는다, Inspector는 **소프트웨어 구멍**을 찾는다, Macie는 **S3 안의 민감 데이터**를 찾는다.
- CloudTrail은 **누가 무엇을 했나**, Config는 **설정이 어떻게 바뀌었고 규칙에 맞나**.

> 💡 **정리**: WAF=웹 공격 필터, Shield=DDoS, GuardDuty=위협 탐지, Inspector=취약점, Macie=S3 민감정보, CloudTrail=API 기록, Config=설정 이력.

### 1장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| EC2·Lambda·ECS의 앱이 다른 AWS 서비스 호출 | IAM 역할 (인스턴스 프로파일, 실행 역할, 태스크 역할) |
| 다른 계정의 리소스 접근 | 상대 계정에 역할 + AssumeRole, 또는 리소스 기반 정책 + 양쪽 허용 |
| 여러 계정 전체에 금지 규칙 강제 | Organizations SCP |
| 개발자가 스스로 역할을 만들되 일정 권한 이상은 못 주게 | 권한 경계 |
| 루트 계정 보호 | MFA, 액세스 키 삭제, 일상 사용 금지 |
| 직원의 여러 계정 로그인, 회사 AD 연동 | IAM Identity Center |
| 모바일·웹 앱 고객 로그인 | Cognito 사용자 풀 (AWS 리소스 직접 접근은 자격 증명 풀) |
| 키 접근 통제, 키 사용 감사 | 고객 관리형 KMS 키 (SSE-KMS) |
| 키를 AWS에 맡기면 안 됨 | SSE-C 또는 클라이언트 측 암호화 |
| DB 비밀번호 자동 교체 | Secrets Manager |
| 설정값 저장, 비용 최소 | Parameter Store |
| SQL 인젝션·XSS 차단 | WAF |
| DDoS 방어 | Shield (고급 보호·대응팀이면 Shield Advanced) |
| 계정 내 수상한 활동 탐지 | GuardDuty |
| S3의 개인정보 찾기 | Macie |
| 누가 리소스를 삭제했는지 추적 | CloudTrail |

> 💡 **정리**: 보안 문제는 "누가 접근하나(사람·앱·다른 계정)"와 "무엇을 지키나(권한·데이터·웹)"를 먼저 나누면 보기가 절반으로 줄어든다.
