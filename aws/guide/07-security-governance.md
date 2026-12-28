7장. 보안 서비스·관리·거버넌스 — 1장에서 한 줄로 구별한 보안 서비스를 한 단계 깊이 보고, "여러 계정을 어떻게 통제하고 무슨 일이 있었는지 어떻게 아는가"를 다룬다. 읽은 뒤 [연습 문제](07-security-governance-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [Directory Service란](https://docs.aws.amazon.com/directoryservice/latest/admin-guide/what_is.html) · [ACM이란](https://docs.aws.amazon.com/acm/latest/userguide/acm-overview.html) · [CloudFront에서 인증서를 쓰기 위한 요건](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cnames-and-https-requirements.html)
- [AWS WAF 동작 방식](https://docs.aws.amazon.com/waf/latest/developerguide/how-aws-waf-works.html) · [속도 기반 규칙](https://docs.aws.amazon.com/waf/latest/developerguide/waf-rule-statement-type-rate-based.html) · [Shield Advanced 개요](https://docs.aws.amazon.com/waf/latest/developerguide/ddos-advanced-summary.html) · [Firewall Manager](https://docs.aws.amazon.com/waf/latest/developerguide/fms-chapter.html)
- [Organizations란](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_introduction.html) · [통합 결제](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/consolidated-billing.html) · [태그 정책](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_tag-policies.html) · [Control Tower란](https://docs.aws.amazon.com/controltower/latest/userguide/what-is-control-tower.html)
- [CloudWatch란](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/WhatIsCloudWatch.html) · [CloudWatch 에이전트](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/Install-CloudWatch-Agent.html) · [CloudWatch 경보](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/AlarmThatSendsEmail.html) · [CloudWatch Logs란](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/WhatIsCloudWatchLogs.html) · [Logs Insights](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/AnalyzingLogData.html)
- [CloudTrail이란](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-user-guide.html) · [데이터 이벤트 로깅](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/logging-data-events-with-cloudtrail.html) · [조직 트레일](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/creating-trail-organization.html) · [로그 파일 무결성 검증](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-log-file-validation-intro.html)
- [Config란](https://docs.aws.amazon.com/config/latest/developerguide/WhatIsConfig.html) · [Config 수정 작업](https://docs.aws.amazon.com/config/latest/developerguide/remediation.html) · [Config 집계자](https://docs.aws.amazon.com/config/latest/developerguide/aggregate-data.html)
- [Systems Manager란](https://docs.aws.amazon.com/systems-manager/latest/userguide/what-is-systems-manager.html) · [Session Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager.html) · [Patch Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/patch-manager.html) · [Trusted Advisor](https://docs.aws.amazon.com/awssupport/latest/user/trusted-advisor.html)

### 1장 복습 포인트: 7장을 읽기 전에

보안 서비스의 기본은 [1장](01-security.md)에서 이미 다뤘다. 이 장은 그 내용을 반복하지 않는다. 아래 질문에 바로 답이 나오지 않으면 1장의 해당 섹션을 먼저 다시 읽는다.

| 스스로 답해 볼 질문 | 다시 볼 1장 섹션 |
|---|---|
| EC2의 앱이 S3를 부를 때 왜 액세스 키가 아니라 역할을 쓰나 | IAM 역할과 임시 자격 증명 |
| 명시적 Deny, Allow, 기본 거부 중 무엇이 이기나 | 정책 평가 순서: 명시적 Deny가 이긴다 |
| SCP는 권한을 주나, 관리 계정에도 걸리나 | AWS Organizations와 SCP |
| 직원 로그인과 앱 고객 로그인에 각각 무엇을 쓰나 | 사람과 앱 사용자의 로그인: Identity Center와 Cognito |
| 고객 관리형 KMS 키가 정답이 되는 조건은 | KMS로 데이터 암호화하기 |
| DB 비밀번호 자동 교체는 어느 서비스인가 | 비밀값 보관: Secrets Manager와 Parameter Store |
| WAF·Shield·GuardDuty·Inspector·Macie는 각각 무엇을 막거나 찾나 | 이름이 비슷한 보안 서비스 구별하기 |

이 장에서 새로 더하는 내용은 세 묶음이다.

1. **1장에 없던 보안 서비스**: Directory Service, ACM 상세, Firewall Manager, 그리고 WAF 규칙과 Shield Advanced를 조금 더 깊이
2. **여러 계정 운영**: Organizations의 통합 결제·OU 설계·태그 정책, Control Tower
3. **관찰과 운영**: CloudWatch, CloudTrail, Config를 각각 깊이 보고 서로 구별하기, Systems Manager로 서버 운영하기

1장이 "누가 접근할 수 있나"였다면 이 장은 "규칙을 조직 전체에 어떻게 깔고, 지켜지는지 어떻게 확인하나"다.

> 💡 **정리**: IAM·SCP·KMS·비밀값·보안 서비스 구별은 1장에서 끝냈고, 7장은 디렉터리·인증서·방화벽 중앙 관리와 계정 거버넌스·모니터링·감사를 더한다.

### Directory Service 세 가지 고르기

회사에는 보통 **Active Directory**(AD, 직원 계정·그룹·PC를 관리하는 Microsoft의 디렉터리 서비스)가 있다. 직원은 AD 계정 하나로 사내 시스템에 로그인한다. **AWS Directory Service**는 AWS에서 AD를 쓰거나 기존 AD와 연결하는 방법 세 가지를 준다. 시험은 셋 중 무엇을 고를지 묻는다.

| 종류 | 정체 | 사용자 정보가 있는 곳 | 언제 고르나 |
|---|---|---|---|
| **AWS Managed Microsoft AD** | AWS가 운영해 주는 **진짜 Microsoft AD**. 서로 다른 AZ에 도메인 컨트롤러 한 쌍을 둔다 | AWS (온프레미스 AD와 **신뢰 관계**를 맺어 양쪽 계정을 함께 쓸 수 있다) | AWS에 AD가 필요한 워크로드(SQL Server, FSx for Windows File Server, WorkSpaces 등)를 올릴 때. 온프레미스 AD와 신뢰 관계가 필요할 때 |
| **AD Connector** | 온프레미스 AD로 인증 요청을 **전달만 하는 프록시** | 온프레미스에만 있다. AWS에는 저장하지 않는다 | 기존 온프레미스 AD 계정을 그대로 쓰고, 디렉터리 정보를 클라우드에 두고 싶지 않을 때 |
| **Simple AD** | Samba 기반의 AD 호환 독립 디렉터리. 기능이 제한적이다 | AWS | 소규모, 저비용, 기본 기능만. 온프레미스 AD와 신뢰 관계를 맺지 못한다 |

**고르는 기준**

- "온프레미스 AD와 **신뢰 관계**", "AD를 인식하는 Windows 워크로드를 AWS에서 실행" → Managed Microsoft AD
- "기존 온프레미스 AD를 **그대로 사용**", "사용자 정보를 AWS에 **복제·저장하지 않음**" → AD Connector. 온프레미스와 네트워크로 이어져 있어야 하므로 VPN이나 Direct Connect(8장)가 전제다
- "온프레미스 AD가 없다", "가장 저렴한 독립 디렉터리" → Simple AD. 다만 Simple AD는 현재 신규 고객에게 제공되지 않으므로, 문제에 보기로 나올 때 구별만 할 수 있으면 된다

**IAM Identity Center와의 관계**: Identity Center([1장](01-security.md))는 직원이 여러 AWS 계정에 로그인하게 해 주는 서비스이고, 그 **자격 증명 원본**(사용자 목록을 어디서 가져올지)으로 Managed Microsoft AD나 AD Connector를 지정할 수 있다. "회사 AD 계정으로 여러 AWS 계정 콘솔에 로그인"은 Identity Center + Directory Service의 조합이다.

Spring으로 치면 사용자 저장소를 자체 DB(`UserDetailsService`)로 둘지, 사내 LDAP에 물릴지 정하는 문제와 같다. AD Connector는 LDAP 서버를 그대로 바라보는 설정이고, Managed Microsoft AD는 LDAP 서버를 AWS에 하나 더 세우는 것이다.

> 💡 **정리**: AWS에 진짜 AD가 필요하거나 신뢰 관계를 맺으려면 Managed Microsoft AD, 온프레미스 AD로 인증만 넘기려면 AD Connector, 작고 독립된 디렉터리는 Simple AD다.

### ACM 인증서: 퍼블릭·프라이빗과 리전 제약

**ACM**(AWS Certificate Manager)은 TLS 인증서(HTTPS에 쓰는 서버 신원 증명서)를 발급·보관·갱신해 주는 서비스다. [1장](01-security.md)에서는 "ALB·CloudFront에 붙이는 무료 인증서"라고만 했다. 여기서는 시험에 나오는 세부 사항을 본다.

Spring Boot에서 `server.ssl.key-store`에 인증서 파일을 넣고 만료 전에 직접 교체하던 일을, 로드 밸런서 앞단으로 옮기고 갱신까지 맡기는 것이다. 앱 서버는 인증서를 몰라도 된다.

**인증서 종류**

| 종류 | 설명 | 갱신 |
|---|---|---|
| ACM 퍼블릭 인증서 | 인터넷에 공개된 도메인용. 추가 비용 없이 발급 | **자동 갱신** |
| 프라이빗 인증서 | **AWS Private CA**(사설 인증 기관을 만들어 주는 유료 서비스)로 발급. 내부 서비스 간 통신, 사내 도메인용 | 자동 갱신 |
| 가져온(imported) 인증서 | 다른 인증 기관에서 산 인증서를 ACM에 올린 것 | **자동 갱신 안 됨**. 만료 전에 직접 새로 받아 다시 올린다 |

**도메인 소유 검증**: 퍼블릭 인증서를 받으려면 그 도메인의 주인임을 증명해야 한다.

- **DNS 검증**: ACM이 알려 준 CNAME 레코드를 DNS에 추가한다. 레코드를 그대로 두면 **갱신도 자동**으로 이어진다. 권장 방식이다
- **이메일 검증**: 도메인 담당자 메일로 승인 링크를 받는다. 갱신 때도 사람이 승인해야 한다

**어디에 붙이나**: ACM 인증서는 Elastic Load Balancing, CloudFront, API Gateway 같은 **통합 서비스에 연결해서** 쓴다. 기본 퍼블릭 인증서는 개인 키를 꺼낼 수 없어 EC2의 웹 서버에 직접 설치하지 못한다(내보내기가 가능한 퍼블릭 인증서 옵션은 따로 요청해야 한다). 시험의 기본 전제는 "인증서는 ALB나 CloudFront에서 종료한다"다.

**리전 제약**: 시험에 가장 자주 나오는 부분이다.

- ACM 인증서는 **리전별 리소스**다. ALB에 붙이려면 **그 ALB와 같은 리전**에서 발급(또는 가져오기)해야 한다. 서울과 도쿄에 ALB가 있으면 리전마다 인증서가 필요하다
- **CloudFront에 붙일 인증서는 반드시 us-east-1(버지니아 북부)** 에서 발급해야 한다. 오리진이나 사용자가 어느 리전에 있든 같다

```bash
# CloudFront용 인증서는 리전을 us-east-1로 지정해 요청한다
aws acm request-certificate \
  --domain-name www.example.com \
  --validation-method DNS \
  --region us-east-1
```

가져온 인증서의 만료가 다가오면 ACM이 이벤트를 내므로, EventBridge 규칙으로 받아 SNS 알림을 보내는 구성을 만든다. AWS Config의 관리형 규칙으로 만료가 임박한 인증서를 찾을 수도 있다.

> 💡 **정리**: ACM 퍼블릭 인증서는 DNS 검증이면 자동 갱신되고, 가져온 인증서는 직접 갱신해야 하며, CloudFront용은 us-east-1, ALB용은 ALB와 같은 리전에서 발급한다.

### WAF 웹 ACL과 규칙 유형

[1장](01-security.md)에서 **AWS WAF**는 "웹 요청 내용을 보고 걸러 내는 L7 방화벽"이라고 정리했다. 여기서는 어떻게 구성하는지를 본다.

**웹 ACL**(Web Access Control List): 규칙을 담는 그릇이자 리소스에 연결하는 단위다. 규칙을 우선순위 순서로 평가하고, 어느 규칙에도 걸리지 않은 요청은 웹 ACL의 **기본 동작**(허용 또는 차단)을 따른다. 새 콘솔에서는 보호 팩(protection pack)이라는 이름으로도 보인다.

**연결할 수 있는 리소스**: CloudFront 배포, Application Load Balancer, API Gateway REST API, AppSync GraphQL API, Cognito 사용자 풀 등이다. **NLB나 EC2에는 직접 붙일 수 없다**(L7에서 동작하기 때문이다). CloudFront용 웹 ACL은 글로벌 범위로 만들고, 나머지는 리소스와 같은 리전에 만든다.

**규칙 유형**

| 유형 | 설명 | 예시 |
|---|---|---|
| **관리형 규칙 그룹** | AWS나 AWS Marketplace 판매자가 만들어 관리하는 규칙 묶음. 새 위협에 맞춰 알아서 갱신된다 | SQL 인젝션, XSS, 알려진 악성 입력, 악성 IP 평판 목록 |
| **사용자 지정 규칙** | 내가 조건을 적는 규칙 | 특정 IP 집합 허용·차단, 국가(지역) 일치, 헤더·URI·본문의 문자열·정규식 일치, 요청 크기 제한 |
| **속도 기반 규칙**(rate-based) | 일정 시간 동안 같은 출처(기본은 IP)에서 온 요청 수가 한도를 넘으면 동작 | 한 IP가 로그인 API를 과도하게 호출하면 차단, HTTP 플러드 완화 |

**규칙 동작**: 허용(Allow), 차단(Block), 집계(Count), CAPTCHA·챌린지. **집계**는 막지 않고 몇 건이 걸리는지만 센다. 새 규칙을 운영에 넣기 전에 정상 요청을 막지 않는지 확인하는 용도다.

**문제에서 고르는 기준**

- "SQL 인젝션·XSS를 **운영 부담 없이** 막는다" → AWS 관리형 규칙 그룹
- "한 IP에서 오는 **과도한 요청**", "무차별 대입 로그인 시도" → 속도 기반 규칙
- "특정 **국가** 차단" → 지역 일치 규칙 (CloudFront의 지리적 제한도 가능. [5장](05-cdn-database.md))
- "특정 IP 대역만 허용" → IP 집합 규칙

Spring Security의 필터 체인이 요청을 순서대로 검사하는 구조와 같은데, 그 필터를 앱 서버 앞(ALB·CloudFront)으로 올려 **악성 요청이 서버에 닿기 전에** 끊는다. 앱 코드를 고치지 않아도 되는 이유다.

API Gateway의 스로틀링([6장](06-analytics-integration.md))은 API 전체나 API 키 단위의 한도이고, WAF 속도 기반 규칙은 **출처 IP 단위**의 한도라는 점이 다르다.

> 💡 **정리**: 웹 ACL에 규칙을 담아 CloudFront·ALB·API Gateway에 붙이고, 흔한 웹 공격은 관리형 규칙, IP별 과도한 요청은 속도 기반 규칙으로 막는다.

### Shield Advanced와 Firewall Manager

**Shield Advanced가 필요한 경우**

**AWS Shield Standard**는 모든 고객에게 자동으로, 무료로 적용되며 흔한 네트워크·전송 계층(L3·L4) DDoS 공격을 막는다. 대부분은 이걸로 충분하다. 유료인 **Shield Advanced**는 아래 조건이 문제에 나올 때 답이 된다.

| 조건 | Shield Advanced가 주는 것 |
|---|---|
| 대규모·정교한 DDoS에 대한 강화된 보호 | CloudFront, Route 53, Global Accelerator, Elastic Load Balancing, 탄력적 IP에 대한 확장된 탐지·완화 |
| 공격 중에 **전문가의 도움**이 필요 | Shield 대응팀(SRT)의 지원 |
| 공격 때문에 늘어난 **요금을 보호**받고 싶다 | DDoS로 인한 확장 비용에 대한 비용 보호 |
| 공격 상황을 자세히 보고 싶다 | 공격 가시성·지표·보고서 |
| 애플리케이션 계층(L7) 공격까지 | WAF와 연동한 완화. 보호 대상 리소스의 기본 WAF 요금이 구독에 포함된다 |

구독은 월 고정 요금과 장기 약정이 붙는다. 그래서 "가장 비용 효율적으로 기본 DDoS 방어"는 Shield Standard(추가 작업 없음)이고, "DDoS 대응팀", "비용 보호"라는 말이 있어야 Advanced다.

**Firewall Manager**

계정이 수십 개가 되면 계정마다 WAF 규칙을 붙이고, 새 계정·새 ALB가 생길 때마다 빠뜨리지 않기가 어렵다. **AWS Firewall Manager**는 Organizations의 **여러 계정에 걸쳐 방화벽 규칙을 중앙에서 정의하고 자동으로 적용**하는 서비스다.

- 정책 하나에 "모든 계정의 ALB와 CloudFront에 이 WAF 규칙 그룹을 붙인다"고 적어 두면, **나중에 만들어지는 계정과 리소스에도 자동으로 적용**된다
- 관리할 수 있는 대상: AWS WAF 규칙, Shield Advanced 보호, VPC 보안 그룹, AWS Network Firewall, Route 53 Resolver DNS Firewall
- 전제 조건: AWS Organizations에 속해 있고, Firewall Manager 관리자 계정을 지정하며, 대상 계정에 AWS Config가 켜져 있어야 한다

| 무엇을 하고 싶은가 | 서비스 |
|---|---|
| 웹 요청을 규칙으로 필터링 | WAF |
| DDoS 방어 | Shield |
| 위 규칙들을 **조직의 모든 계정에 일관되게, 자동으로** | Firewall Manager |
| 계정이 쓸 수 있는 서비스·리전 자체를 제한 | SCP ([1장](01-security.md)) |

SCP는 "이 API를 호출할 수 없다"를 강제하고, Firewall Manager는 "이 방화벽 규칙이 반드시 붙어 있다"를 강제한다.

> 💡 **정리**: 대응팀 지원과 비용 보호가 필요하면 Shield Advanced, WAF·Shield·보안 그룹 규칙을 조직의 모든 계정과 새 리소스에 자동으로 적용하려면 Firewall Manager다.

### Organizations 심화: 통합 결제·OU·Control Tower

[1장](01-security.md)에서 Organizations는 "여러 계정을 묶고 SCP로 상한선을 건다"까지 봤다. 여기서는 비용과 계정 구조 쪽을 더한다.

**통합 결제(Consolidated Billing)**

- 조직의 모든 계정 요금이 **관리 계정의 청구서 하나**로 모인다. 계정별 내역은 그대로 볼 수 있다
- **사용량이 합산**된다. S3처럼 많이 쓸수록 단가가 내려가는 서비스는 조직 전체 사용량으로 구간이 계산돼 더 싸진다
- **예약 인스턴스와 Savings Plans 할인이 계정 사이에 공유**된다. 한 계정에서 산 약정이 남으면 다른 계정의 사용량에 적용된다(공유를 끌 수도 있다)
- Organizations 자체는 무료다

"여러 계정의 비용을 한곳에서 보고 대량 할인을 받는다"는 문제의 답이 통합 결제다.

**OU 설계**

OU(Organizational Unit, 계정을 묶는 폴더)는 회사 조직도가 아니라 **적용할 정책이 같은 것끼리** 묶는다.

```text
Root
├── Security OU        (로그 보관 계정, 보안 도구 계정)
├── Infrastructure OU  (공용 네트워크 계정)
├── Workloads OU
│   ├── Prod OU        (운영 계정들. 엄격한 SCP)
│   └── Dev OU         (개발 계정들. 리전·인스턴스 유형 제한)
└── Sandbox OU         (실험용. 지출 한도)
```

- SCP는 상위에서 하위로 **상속**된다. 루트에 붙이면 전체에, `Prod OU`에 붙이면 그 아래 계정에만 걸린다
- 로그(CloudTrail, Config)는 **별도의 로그 보관 계정**에 모아, 워크로드 계정의 관리자도 지울 수 없게 한다
- 관리 계정에는 SCP가 걸리지 않으므로 워크로드를 두지 않는다

**SCP 말고도 있는 정책**

- **태그 정책**: 태그 키와 허용 값을 표준화한다(`CostCenter`의 대소문자, 쓸 수 있는 값 목록). 비용을 태그로 나눠 보려면 태그가 일관돼야 한다
- **백업 정책**: AWS Backup 계획을 조직 전체에 적용한다

**AWS Control Tower**

여러 계정 환경을 모범 사례대로 **자동으로 세팅**해 주는 서비스다. Organizations, Identity Center, CloudTrail, Config를 직접 하나씩 엮는 대신 한 번에 깔아 준다.

- **랜딩 존**(Landing Zone): 모범 사례에 맞춘 다중 계정 기본 환경(로그 보관 계정, 감사 계정 포함)
- **컨트롤**(가드레일): 미리 만들어진 규칙. **예방**(SCP로 막는다), **탐지**(Config 규칙으로 찾는다), **선제**(리소스 생성 전에 검사한다) 세 종류
- **Account Factory**: 표준 설정이 적용된 새 계정을 찍어 낸다

"새로 다중 계정 환경을 만들면서 거버넌스를 **가장 적은 운영 부담으로**"는 Control Tower, "이미 있는 조직에 특정 금지 규칙 하나"는 SCP다. 계정 사이에 서브넷이나 Transit Gateway 같은 리소스를 나눠 쓰는 일은 AWS Resource Access Manager(RAM)가 맡는다.

> 💡 **정리**: 통합 결제로 사용량과 할인이 합산·공유되고, OU는 정책 단위로 설계하며, 다중 계정 환경을 모범 사례로 한 번에 세우려면 Control Tower다.

### CloudWatch 지표·경보·로그

**Amazon CloudWatch**는 AWS의 모니터링 서비스다. Spring Boot Actuator + Micrometer로 지표를 내고, Grafana로 보고, 알림을 걸고, 로그를 모아 검색하던 일을 한 서비스가 맡는다고 보면 된다. 지표, 경보, 로그 세 부분으로 나눠 본다.

**지표(Metrics)**

- AWS 서비스가 기본 지표를 자동으로 보낸다. EC2는 CPU 사용률, 네트워크 입출력, 디스크 I/O, 상태 검사 등
- EC2 기본 모니터링은 **5분 간격**, 세부 모니터링(유료)을 켜면 **1분 간격**이다
- **메모리 사용률과 디스크 사용률은 기본 지표에 없다.** 하이퍼바이저(가상 머신을 띄우는 계층)는 게스트 OS 안을 볼 수 없기 때문이다. 인스턴스에 **CloudWatch 에이전트**를 설치해야 수집되고, 사용자 지정 지표로 과금된다
- **사용자 지정 지표**: 앱이 `PutMetricData` API로 직접 보내는 지표(주문 수, 큐 대기 시간 등). Micrometer의 CloudWatch 레지스트리가 이 API를 쓴다

"메모리 사용률 기준으로 경보·Auto Scaling"이 나오면 답은 항상 **CloudWatch 에이전트로 사용자 지정 지표를 수집**하는 것이다.

**경보(Alarms)**

지표가 임계값을 넘으면 상태가 바뀌고 동작을 실행한다. 상태는 `OK`, `ALARM`, `INSUFFICIENT_DATA`(데이터 부족) 셋이다.

| 경보 동작 | 예시 |
|---|---|
| SNS 알림 | 운영자에게 이메일·SMS, Lambda 호출 |
| Auto Scaling 정책 실행 | CPU가 높으면 인스턴스 추가 |
| EC2 작업 | 중지, 종료, 재부팅, **복구**(하드웨어 문제 시 다른 호스트로 옮김) |

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name high-cpu \
  --namespace AWS/EC2 --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=i-0123456789abcdef0 \
  --statistic Average --period 300 --evaluation-periods 2 \
  --threshold 80 --comparison-operator GreaterThanThreshold \
  --alarm-actions arn:aws:sns:ap-northeast-2:111111111111:ops-alert
```

여러 경보를 AND·OR로 묶는 복합 경보로 불필요한 알림을 줄일 수 있다.

**로그(CloudWatch Logs)**

- **로그 그룹**(앱·서비스 단위) 안에 **로그 스트림**(인스턴스·컨테이너 단위)이 있다. EC2의 앱 로그 파일은 CloudWatch 에이전트가 올리고, Lambda·ECS·API Gateway 등은 직접 보낸다
- **보존 기간**은 로그 그룹마다 정한다. 기본값은 **만료 없음**이라 그대로 두면 저장 비용이 계속 쌓인다
- **지표 필터**: 로그에서 패턴(예: `ERROR`)이 나온 횟수를 지표로 만든다. 여기에 경보를 걸면 "오류 로그가 5분에 10번 넘으면 알림"이 된다
- **구독 필터**: 로그를 **실시간으로** Lambda, Kinesis Data Streams, Data Firehose로 흘려보낸다. OpenSearch로 보내 검색하거나 S3에 계속 쌓는 용도
- **S3로 내보내기**: 지난 로그를 한꺼번에 내보내는 배치 작업. 실시간이 아니다
- **Logs Insights**: 로그를 전용 쿼리 언어로 검색·집계한다

```text
fields @timestamp, @message
| filter @message like /ERROR/
| stats count() as errors by bin(5m)
```

**대시보드**: 여러 지표와 로그 쿼리 결과를 한 화면에 모은다. 여러 리전·여러 계정의 지표를 한 대시보드에 넣을 수 있다.

> 💡 **정리**: CloudWatch는 지표·경보·로그를 맡고, 메모리·디스크 사용률은 에이전트가 있어야 하며, 로그의 특정 패턴에 반응하려면 지표 필터 + 경보다.

### CloudTrail 심화: 이벤트 종류·조직 트레일·로그 무결성

**AWS CloudTrail**은 계정에서 일어난 **API 호출을 기록**한다. 누가(어떤 사용자·역할이), 언제, 어디서(어느 IP에서), 무엇을(어떤 API를) 했는지가 남는다. 애플리케이션의 감사 로그(audit log)를 AWS 계정 수준에서 자동으로 남기는 것이다.

**기본 동작**: 계정을 만들면 켜져 있고, **이벤트 기록**(Event history)에서 최근 **90일**의 관리 이벤트를 무료로 조회할 수 있다. 더 오래 보관하거나 다른 서비스와 연동하려면 **트레일**(Trail, 이벤트를 S3 버킷으로 계속 내보내는 설정)을 만든다.

**이벤트 종류**

| 종류 | 무엇을 기록하나 | 예시 | 기본 기록 여부 |
|---|---|---|---|
| **관리 이벤트** | 리소스를 만들고 바꾸고 지우는 제어 작업 | `RunInstances`, `CreateBucket`, `DeleteDBInstance`, 콘솔 로그인 | 기록한다 |
| **데이터 이벤트** | 리소스 **안의 데이터**에 대한 작업. 양이 매우 많다 | S3 `GetObject`·`PutObject`·`DeleteObject`, Lambda 함수 호출, DynamoDB 항목 조작 | **기록하지 않는다.** 트레일에서 따로 켜야 하고 추가 요금이 든다 |
| **Insights 이벤트** | 평소와 다른 API 호출량·오류율을 CloudTrail이 찾아낸 것 | 갑자기 늘어난 `TerminateInstances` 호출 | 따로 켠다 |

시험 함정은 이것이다. "S3 **버킷**을 누가 지웠나"는 관리 이벤트라 기본으로 남지만, "S3 **객체**를 누가 지웠나(읽었나)"는 데이터 이벤트라 **미리 켜 두지 않았으면 기록이 없다**.

**트레일 구성**

- **다중 리전 트레일**: 모든 리전의 이벤트를 한 버킷에 모은다. 안 쓰는 리전에서 일어난 수상한 활동도 잡는다
- **조직 트레일**: Organizations의 관리 계정(또는 위임된 관리자 계정)에서 만들면 **모든 멤버 계정의 이벤트가 한 버킷에 모인다**. 멤버 계정은 이 트레일을 수정하거나 지울 수 없다. "모든 계정의 API 활동을 중앙에 모으고 각 계정이 끄지 못하게"의 답이다
- 로그 버킷은 별도의 로그 보관 계정에 두고, SSE-KMS 암호화와 접근 제한을 건다

**로그 파일 무결성 검증**: 켜 두면 CloudTrail이 매시간 그 시간에 전달한 로그 파일들의 해시(SHA-256)를 담은 **다이제스트 파일**을 만들어 서명한다. 나중에 로그가 **수정·삭제·위조되지 않았는지** 검증할 수 있다. "감사 로그가 변조되지 않았음을 증명"이라는 요구의 답이다. 삭제 자체를 막으려면 S3 객체 잠금이나 MFA 삭제(3장)를 함께 쓴다.

```bash
aws cloudtrail validate-logs \
  --trail-arn arn:aws:cloudtrail:ap-northeast-2:111111111111:trail/org-trail \
  --start-time 2026-12-01T00:00:00Z
```

**실시간으로 반응하기**: CloudTrail 자체는 기록만 한다. 특정 API 호출에 바로 반응하려면 EventBridge 규칙([6장](06-analytics-integration.md))으로 그 이벤트를 받아 Lambda·SNS를 부르거나, 트레일을 CloudWatch Logs로 보내 지표 필터와 경보를 건다. 쌓인 로그를 SQL로 분석할 때는 Athena를 쓴다.

> 💡 **정리**: 관리 이벤트는 기본으로 90일 조회되지만 S3 객체·Lambda 호출 같은 데이터 이벤트는 따로 켜야 하고, 전 계정 중앙 수집은 조직 트레일, 변조 여부 확인은 로그 파일 무결성 검증이다.

### Config 심화: 규칙·수정 작업·집계자

**AWS Config**는 리소스의 **설정 상태를 계속 기록**하고 규칙에 맞는지 평가한다. CloudTrail이 "누가 API를 호출했나"라면 Config는 "그래서 리소스가 지금 어떤 상태이고, 전에는 어땠나"다. 보안 그룹 하나를 고르면 규칙이 언제 어떻게 바뀌어 왔는지 시간순으로 볼 수 있다.

**Config 규칙**: 리소스 설정이 바람직한 상태인지 평가해 **준수**(Compliant) 또는 **미준수**(Non-compliant)로 표시한다.

| 종류 | 설명 | 예시 |
|---|---|---|
| 관리형 규칙 | AWS가 미리 만들어 둔 규칙 | S3 버킷이 퍼블릭 읽기를 막고 있나, EBS 볼륨이 암호화됐나, 보안 그룹이 SSH(22)를 전체에 열었나, RDS가 다중 AZ인가, 필수 태그가 붙었나 |
| 사용자 지정 규칙 | Lambda 함수 등으로 직접 작성 | 회사 고유의 명명 규칙 |

평가는 설정이 **바뀔 때마다** 또는 **주기적으로** 돈다.

**가장 중요한 시험 포인트**: Config 규칙은 **막지 않는다**. 이미 만들어지거나 바뀐 리소스를 평가해서 알려 줄 뿐이다. 애초에 못 하게 막으려면 SCP나 IAM 정책([1장](01-security.md))이다.

| 요구 | 답 |
|---|---|
| 퍼블릭 버킷을 **만들지 못하게** | SCP·IAM 정책, S3 퍼블릭 액세스 차단 |
| 퍼블릭 버킷이 생기면 **찾아내서 알림** | Config 규칙 + SNS(EventBridge) |
| 찾아낸 뒤 **자동으로 고치기** | Config 규칙 + 수정 작업 |

**수정 작업(Remediation)**: 미준수 리소스를 고치는 동작을 규칙에 연결한다. 실제 실행은 **Systems Manager Automation 문서**(런북)가 맡는다. AWS가 제공하는 문서를 쓰거나 직접 만들 수 있고, 사람이 눌러 실행하는 수동 방식과 미준수가 되면 바로 도는 **자동 수정**을 고를 수 있다. 예를 들어 "SSH를 전체에 연 보안 그룹" 규칙에 해당 인바운드 규칙을 제거하는 문서를 자동 수정으로 걸어 둔다.

**집계자(Aggregator)**: Config는 리전별·계정별로 동작한다. 집계자는 **여러 계정과 여러 리전의 설정·준수 데이터를 한 계정에서 모아 보는** 기능이다. Organizations와 연동하면 조직 전체를 대상으로 잡을 수 있다. "모든 계정의 규정 준수 상태를 한 화면에서"의 답이다. 집계자는 보기 전용이라, 규칙을 여러 계정에 배포하는 것은 조직 규칙이나 적합성 팩(규칙과 수정 작업을 묶은 패키지)으로 한다.

**알림**: 설정 변경과 준수 상태 변화는 SNS나 EventBridge로 내보낼 수 있다.

> 💡 **정리**: Config는 설정 이력을 남기고 규칙으로 평가하되 막지는 못하며, 자동으로 고치려면 수정 작업(SSM Automation), 여러 계정·리전을 모아 보려면 집계자다.

### CloudWatch vs CloudTrail vs Config 구별하기

세 서비스는 이름도 하는 일도 비슷해 보여서 보기에 함께 나온다. **무엇을 기록하나**로 가른다.

| 항목 | CloudWatch | CloudTrail | Config |
|---|---|---|---|
| 답하는 질문 | 지금 **성능·상태가 어떤가** | **누가 언제 무엇을 했나** | 설정이 **어떻게 바뀌어 왔고 규칙에 맞나** |
| 기록 대상 | 지표, 애플리케이션·시스템 로그 | API 호출(관리·데이터 이벤트) | 리소스 구성 스냅샷과 변경 이력 |
| 대표 기능 | 경보, 대시보드, Logs Insights | 이벤트 기록, 트레일, 무결성 검증 | 규칙, 수정 작업, 집계자 |
| 비유 | Actuator 지표 + 로그 수집·알림 | 감사 로그 | 설정 파일의 Git 이력 + 정적 점검 |

같은 사건을 세 서비스가 각자 다르게 본다. 누군가 운영 보안 그룹의 22번 포트를 전체에 열었다고 하자.

- **CloudTrail**: `AuthorizeSecurityGroupIngress`를 어느 사용자가 몇 시에 어느 IP에서 호출했는지 기록한다
- **Config**: 그 보안 그룹의 설정이 이전과 어떻게 달라졌는지 기록하고, "SSH 제한" 규칙에 비춰 미준수로 표시한다(수정 작업이 있으면 되돌린다)
- **CloudWatch**: 그 뒤 인스턴스의 CPU·네트워크 지표가 어떻게 변했는지 보여 주고, 임계값을 넘으면 경보를 울린다

| 문제에 이런 말이 나오면 | 서비스 |
|---|---|
| CPU 사용률이 80%를 넘으면 알림 | CloudWatch 경보 |
| 애플리케이션 로그에서 오류 검색 | CloudWatch Logs(Logs Insights) |
| EC2 메모리 사용률 수집 | CloudWatch 에이전트 |
| 누가 인스턴스를 종료했나, 감사 | CloudTrail |
| 누가 S3 객체를 읽었나 | CloudTrail 데이터 이벤트 |
| 보안 그룹이 지난달에 어떤 상태였나 | Config |
| 암호화 안 된 볼륨을 찾아내 보고 | Config 규칙 |
| 리소스 상태 변화에 반응해 Lambda 실행 | EventBridge ([6장](06-analytics-integration.md)) |

**AWS Trusted Advisor**도 보기에 섞여 나온다. 계정을 훑어 **비용 최적화·성능·보안·내결함성·서비스 한도** 관점의 권장 사항을 알려 주는 점검 도구다(쓰지 않는 리소스, 열려 있는 포트, 한도에 가까운 서비스 등). 전체 점검을 보려면 상위 유료 지원 플랜이 필요하다. Config는 내가 정한 규칙으로 계속 평가하고, Trusted Advisor는 AWS가 정한 모범 사례 점검 목록을 보여 준다는 차이가 있다(10장에서 다시 다룬다).

> 💡 **정리**: 성능·로그·경보는 CloudWatch, API 호출 감사는 CloudTrail, 설정 이력과 규정 준수는 Config, 모범 사례 권장 사항은 Trusted Advisor다.

### Systems Manager로 서버 접속·패치·명령 실행

**AWS Systems Manager**(SSM)는 EC2와 온프레미스 서버를 **대규모로 운영**하기 위한 도구 모음이다. 서버마다 SSH로 들어가 손으로 하던 일을 중앙에서 한다.

**전제 조건**: 관리하려는 인스턴스에 ① **SSM 에이전트**가 돌고 있어야 하고(Amazon Linux 등 여러 AMI에 미리 설치돼 있다) ② Systems Manager 권한이 있는 **IAM 역할**(관리형 정책 `AmazonSSMManagedInstanceCore`)이 인스턴스 프로파일로 붙어 있어야 하며 ③ 인스턴스가 Systems Manager 엔드포인트에 닿을 수 있어야 한다(프라이빗 서브넷이면 NAT Gateway나 VPC 엔드포인트. 8장).

**Session Manager**: 인스턴스에 셸로 접속하는 기능이다. 기존 SSH 방식과 비교하면 시험에 나오는 이유가 보인다.

| 항목 | SSH + 배스천 호스트 | Session Manager |
|---|---|---|
| 인바운드 포트 | 22번을 열어야 한다 | **열 필요 없다** (에이전트가 바깥으로 연결한다) |
| 배스천 호스트(접속용 중계 서버) | 필요 | **필요 없다** |
| SSH 키 | 발급·배포·회수 관리 | **필요 없다** |
| 접근 제어 | 키를 가진 사람 | **IAM 정책** |
| 감사 | 직접 구성 | 접속 기록은 CloudTrail, 세션 내용은 S3·CloudWatch Logs에 남길 수 있다 |

"프라이빗 서브넷의 EC2에 **SSH 포트를 열지 않고**, **배스천 없이**, **키 관리 없이** 접속하고 기록을 남긴다"가 나오면 Session Manager다. "가장 안전한", "운영 부담이 가장 적은" 조건을 둘 다 만족한다.

```bash
aws ssm start-session --target i-0123456789abcdef0
```

**Run Command**: 여러 인스턴스에 **같은 명령·스크립트를 한 번에** 실행한다. 로그인하지 않으며, 태그로 대상을 고른다. "서버 100대에 설정 스크립트를 SSH 없이 실행"의 답이다.

```bash
aws ssm send-command \
  --document-name "AWS-RunShellScript" \
  --targets "Key=tag:Env,Values=prod" \
  --parameters 'commands=["systemctl restart order-api"]'
```

**Patch Manager**: OS와 소프트웨어 **패치를 자동화**한다.

- **패치 기준선**(Patch Baseline): 어떤 패치를 승인할지의 규칙(예: 보안 패치는 출시 며칠 뒤 자동 승인)
- **유지 관리 기간**(Maintenance Window): 패치를 적용할 시간대
- 인스턴스별 패치 준수 여부를 보고한다

"EC2 수백 대의 OS 패치를 정해진 시간에 자동 적용하고 준수 여부를 확인"이 나오면 Patch Manager다. 취약점을 **찾는** 것은 Inspector([1장](01-security.md))이고, **패치를 설치하는** 것은 Patch Manager다.

**그 밖의 기능**

- **Automation**: 여러 단계의 운영 작업을 런북으로 자동화한다(AMI 갱신, 인스턴스 재시작 등). Config 수정 작업이 이것을 쓴다
- **Parameter Store**: 설정값·비밀 저장소. Secrets Manager와의 비교는 [1장](01-security.md)에서 다뤘다
- 온프레미스 서버도 에이전트를 설치해 같은 방식으로 관리할 수 있다

> 💡 **정리**: SSH 포트·배스천·키 없이 접속하려면 Session Manager, 여러 서버에 명령을 한 번에 실행하려면 Run Command, OS 패치 자동화는 Patch Manager다.

### 7장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| AWS에서 진짜 Microsoft AD, 온프레미스 AD와 신뢰 관계 | AWS Managed Microsoft AD |
| 온프레미스 AD 계정 그대로, 클라우드에 디렉터리 정보 저장 안 함 | AD Connector |
| CloudFront에 붙일 인증서 | ACM, us-east-1에서 발급 |
| ALB에 붙일 인증서 | ACM, ALB와 같은 리전에서 발급 |
| 인증서 자동 갱신 | ACM 발급 인증서 + DNS 검증 (가져온 인증서는 수동) |
| 내부 서비스용 사설 인증서 | AWS Private CA |
| 한 IP의 과도한 요청 차단 | WAF 속도 기반 규칙 |
| 흔한 웹 공격을 운영 부담 없이 차단 | WAF 관리형 규칙 그룹 |
| DDoS 대응팀 지원, 공격으로 늘어난 비용 보호 | Shield Advanced |
| 조직 모든 계정에 WAF·보안 그룹 규칙을 자동 적용 | Firewall Manager |
| 여러 계정 요금을 하나로, 대량 할인·약정 할인 공유 | Organizations 통합 결제 |
| 태그 키·값 표준화 | 태그 정책 |
| 다중 계정 환경을 모범 사례로 자동 구성 | Control Tower |
| EC2 메모리·디스크 사용률 모니터링 | CloudWatch 에이전트 (사용자 지정 지표) |
| 로그에 특정 문자열이 나오면 알림 | CloudWatch Logs 지표 필터 + 경보 + SNS |
| 로그를 실시간으로 다른 서비스에 전달 | CloudWatch Logs 구독 필터 |
| 누가 리소스를 지웠나 | CloudTrail (관리 이벤트) |
| 누가 S3 객체를 읽거나 지웠나 | CloudTrail 데이터 이벤트 (미리 켜야 한다) |
| 모든 계정의 API 기록을 중앙에, 끌 수 없게 | CloudTrail 조직 트레일 |
| 감사 로그가 변조되지 않았음을 증명 | CloudTrail 로그 파일 무결성 검증 |
| 리소스 설정 변경 이력, 규정 준수 평가 | Config |
| 규칙 위반 리소스를 자동으로 고치기 | Config 규칙 + 수정 작업 (SSM Automation) |
| 여러 계정·리전의 준수 상태를 한곳에서 | Config 집계자 |
| SSH 포트·배스천·키 없이 EC2 접속 | Systems Manager Session Manager |
| 여러 서버에 스크립트를 한 번에 실행 | Systems Manager Run Command |
| OS 패치 자동화 | Systems Manager Patch Manager |
| 비용·보안·한도 모범 사례 권장 사항 | Trusted Advisor |

> 💡 **정리**: "막는다"는 SCP·WAF·Firewall Manager, "기록한다"는 CloudTrail·Config, "지켜본다"는 CloudWatch, "서버를 운영한다"는 Systems Manager로 먼저 나누면 보기가 줄어든다.
