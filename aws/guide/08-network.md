8장. 네트워크 — Route 53과 VPC. 범위가 가장 넓고 거의 모든 아키텍처 문제의 배경이 되는 장이다. 한 번에 다 읽지 말고 Route 53(앞 4개 섹션)과 VPC(나머지)로 나눠 이틀 이상에 걸쳐 본다. 읽은 뒤 [연습 문제](08-network-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [Route 53이란](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/Welcome.html) · [라우팅 정책 선택](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/routing-policy.html) · [Alias와 일반 레코드 선택](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resource-record-sets-choosing-alias-non-alias.html) · [상태 확인과 DNS 장애 조치](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/dns-failover.html) · [Route 53 FAQ](https://aws.amazon.com/route53/faqs/)
- [프라이빗 호스팅 영역](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/hosted-zones-private.html) · [Route 53 Resolver](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resolver.html)
- [VPC란](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html) · [서브넷](https://docs.aws.amazon.com/vpc/latest/userguide/configure-subnets.html) · [서브넷 CIDR 크기](https://docs.aws.amazon.com/vpc/latest/userguide/subnet-sizing.html) · [라우팅 테이블](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Route_Tables.html) · [VPC FAQ](https://aws.amazon.com/vpc/faqs/)
- [인터넷 게이트웨이](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html) · [NAT Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway.html) · [NAT Gateway와 NAT 인스턴스 비교](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-comparison.html)
- [Security Group](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-groups.html) · [네트워크 ACL](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-acls.html) · [Security Group과 NACL 비교](https://docs.aws.amazon.com/vpc/latest/userguide/infrastructure-security.html) · [VPC Flow Logs](https://docs.aws.amazon.com/vpc/latest/userguide/flow-logs.html) · [Session Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager.html)
- [VPC 피어링](https://docs.aws.amazon.com/vpc/latest/peering/what-is-vpc-peering.html) · [Transit Gateway](https://docs.aws.amazon.com/vpc/latest/tgw/what-is-transit-gateway.html) · [Site-to-Site VPN](https://docs.aws.amazon.com/vpn/latest/s2svpn/VPC_VPN.html) · [Direct Connect](https://docs.aws.amazon.com/directconnect/latest/UserGuide/Welcome.html) · [Direct Connect 암호화](https://docs.aws.amazon.com/directconnect/latest/UserGuide/encryption-in-transit.html)
- [PrivateLink와 VPC 엔드포인트](https://docs.aws.amazon.com/vpc/latest/privatelink/what-is-privatelink.html) · [게이트웨이 엔드포인트](https://docs.aws.amazon.com/vpc/latest/privatelink/gateway-endpoints.html) · [엔드포인트 서비스로 내 서비스 공유](https://docs.aws.amazon.com/vpc/latest/privatelink/privatelink-share-your-services.html)
- [데이터 전송 요금 이해하기](https://docs.aws.amazon.com/cur/latest/userguide/cur-data-transfers-charges.html)

### Route 53 호스팅 영역과 레코드 유형

**Route 53**은 AWS의 DNS(도메인 이름을 IP 주소로 바꿔 주는 전화번호부) 서비스다. 도메인 등록, DNS 응답, 상태 확인 세 가지 일을 한다. IAM처럼 **글로벌 서비스**라 리전을 고르지 않는다.

**호스팅 영역**(Hosted Zone)은 도메인 하나의 레코드를 담는 그릇이다. 두 종류가 있다.

| 종류 | 누가 조회하나 | 용도 |
|---|---|---|
| 퍼블릭 호스팅 영역 | 인터넷의 누구나 | `www.shop.com` 같은 서비스 도메인 |
| 프라이빗 호스팅 영역 | 연결해 둔 VPC 안에서만 | `db.internal.shop` 같은 내부 이름. 사내 DNS와 같은 역할 |

프라이빗 호스팅 영역을 쓰려면 VPC의 DNS 설정 두 가지(`enableDnsSupport`, `enableDnsHostnames`)가 켜져 있어야 한다. 같은 도메인 이름으로 퍼블릭·프라이빗 영역을 둘 다 만들어 안과 밖에서 서로 다른 주소를 돌려주는 구성(분할 보기 DNS)도 가능하다.

**자주 나오는 레코드 유형**

| 유형 | 가리키는 것 | 예 |
|---|---|---|
| A | IPv4 주소 | `api.shop.com → 203.0.113.10` |
| AAAA | IPv6 주소 | |
| CNAME | 다른 도메인 이름 | `www.shop.com → shop.example.net` |
| MX | 메일 서버 | |
| TXT | 임의의 문자열 | 도메인 소유 확인, 메일 인증 |
| NS | 이 영역을 맡은 네임 서버 | 호스팅 영역을 만들면 자동 생성 |

레코드에는 **TTL**(Time To Live, 응답을 캐시해 둘 시간)이 있다. TTL이 길면 조회 비용과 지연이 줄지만 주소를 바꿨을 때 퍼지는 데 오래 걸린다. 장애 조치용 레코드는 TTL을 짧게 잡는다.

> 💡 **정리**: 인터넷에 공개할 이름은 퍼블릭 호스팅 영역, VPC 안에서만 쓸 이름은 프라이빗 호스팅 영역이고, TTL이 길수록 변경이 늦게 퍼진다.

### Alias 레코드 vs CNAME 레코드

둘 다 "이 이름은 저 이름을 따라가라"는 뜻이지만 시험은 차이를 묻는다. **Alias**는 Route 53에만 있는 확장 기능으로, AWS 리소스를 가리키는 전용 레코드다.

| 항목 | CNAME | Alias |
|---|---|---|
| 가리킬 수 있는 대상 | 아무 도메인 이름 | AWS 리소스(ELB, CloudFront 배포, API Gateway, S3 정적 웹 사이트 엔드포인트, Elastic Beanstalk 환경, Global Accelerator, VPC 인터페이스 엔드포인트)와 같은 호스팅 영역의 다른 레코드 |
| 루트 도메인(`shop.com`, zone apex) | **쓸 수 없다** | **쓸 수 있다** |
| 조회 요금 | 부과 | AWS 리소스를 가리키는 Alias 조회는 무료 |
| 대상 IP가 바뀔 때 | 이름만 따라가므로 상관없음 | Route 53이 알아서 반영 |
| 레코드 유형 | CNAME | A 또는 AAAA(유형은 A인데 값이 AWS 리소스) |

ALB의 IP는 수시로 바뀌기 때문에 A 레코드에 IP를 직접 적을 수 없다. 그래서 `shop.com`(루트 도메인)을 ALB에 연결하려면 답은 **Alias A 레코드** 하나뿐이다. `www.shop.com`처럼 서브도메인이면 CNAME도 가능하지만, AWS 리소스가 대상이면 Alias가 무료이고 더 낫다.

Alias로 **EC2 인스턴스의 퍼블릭 DNS 이름은 가리킬 수 없다**. EC2 하나를 직접 연결하려면 Elastic IP를 A 레코드에 적는다.

> 💡 **정리**: 루트 도메인을 ELB·CloudFront·S3 웹 사이트에 연결하면 Alias. CNAME은 루트 도메인에 못 쓰고, Alias는 EC2 DNS 이름을 못 가리킨다.

### Route 53 라우팅 정책 8가지

같은 이름에 레코드를 여러 개 두고 "어떤 기준으로 답을 고를지" 정하는 것이 라우팅 정책이다. DNS는 주소를 알려 줄 뿐 트래픽을 직접 나르지 않는다는 점이 로드 밸런서와 다르다.

| 정책 | 답을 고르는 기준 | 시험 키워드 |
|---|---|---|
| 단순(Simple) | 기준 없음. 값이 여러 개면 전부 무작위 순서로 돌려준다. 상태 확인을 붙일 수 없다 | 리소스 하나 |
| 가중치(Weighted) | 레코드마다 준 비율 | 새 버전에 트래픽 10%만 보내기, 블루/그린·카나리 배포, 리전 간 비율 분배 |
| 지연 시간(Latency) | 사용자에게 **네트워크 지연이 가장 짧은** 리전 | 여러 리전 운영, 가장 빠른 응답 |
| 장애 조치(Failover) | 기본(primary)이 정상인 동안은 기본, 죽으면 보조(secondary) | 액티브-패시브, DR 리전으로 자동 전환, 장애 시 S3 정적 안내 페이지 |
| 지리 위치(Geolocation) | 사용자가 **있는 곳**(대륙·국가) | 국가별 콘텐츠·언어, 데이터 현지화 규정, 특정 국가 차단 |
| 지리 근접(Geoproximity) | 사용자와 리소스의 **거리**. 편향(bias) 값으로 한 리소스가 맡는 지역을 넓히거나 좁힌다 | 특정 리전으로 트래픽을 조금씩 더 끌어오기 |
| 다중 값 응답(Multivalue answer) | 정상인 레코드 여러 개(최대 8개)를 돌려준다. 레코드마다 상태 확인 가능 | 간단한 DNS 수준 분산 + 상태 확인 |
| IP 기반(IP-based) | 사용자의 **IP 대역**(CIDR) | 특정 통신사·회사 대역을 정해진 엔드포인트로 |

**헷갈리는 쌍**

- **지연 시간 vs 지리 위치**: 지연 시간은 "빠른 곳"이고 지리 위치는 "정해진 곳"이다. 가까운 리전이 항상 가장 빠른 건 아니다. "독일 사용자는 반드시 프랑크푸르트 리전으로"처럼 규정·콘텐츠가 이유면 지리 위치, 성능이 이유면 지연 시간.
- **지리 위치 vs 지리 근접**: 지리 위치는 국가 경계로 나누고, 지리 근접은 거리로 나누되 편향 값으로 경계를 옮길 수 있다. 지리 위치는 어느 규칙에도 안 걸리는 사용자를 위한 **기본 레코드**를 두지 않으면 그 사용자에게 응답을 못 준다.
- **단순 vs 다중 값 응답**: 둘 다 값을 여러 개 주지만, 다중 값 응답만 상태 확인으로 죽은 주소를 뺀다. 그래도 로드 밸런서를 대신하지는 못한다.

정책은 조합할 수 있다. 예를 들어 지연 시간 정책으로 리전을 고르고, 리전마다 장애 조치 레코드를 두는 식이다.

> 💡 **정리**: 비율이면 가중치, 속도면 지연 시간, 죽으면 넘기기는 장애 조치, 국가·규정이면 지리 위치, 거리와 편향이면 지리 근접, 상태 확인이 붙은 여러 답이면 다중 값 응답이다.

### Route 53 상태 확인과 DNS 장애 조치

**상태 확인**(Health Check)은 Route 53이 엔드포인트가 살아 있는지 주기적으로 찔러 보는 기능이다. 장애 조치·가중치·지연 시간·다중 값 응답 레코드에 붙이면 비정상인 레코드는 응답에서 빠진다. Spring Boot Actuator의 `/actuator/health`를 전 세계 여러 곳에서 대신 호출해 주는 것이라고 보면 된다.

상태 확인의 대상은 세 가지다.

| 대상 | 설명 |
|---|---|
| 엔드포인트 | 지정한 IP나 도메인에 HTTP·HTTPS·TCP 요청을 보내 확인 |
| 다른 상태 확인들 (계산된 상태 확인) | 여러 상태 확인 결과를 묶어 "3개 중 2개 이상 정상이면 정상"처럼 판단 |
| CloudWatch 경보 | 경보 상태를 따라간다 |

Route 53의 상태 확인기는 **VPC 밖(인터넷)** 에 있다. 그래서 프라이빗 서브넷의 리소스는 직접 찔러 볼 수 없다. 이때는 그 리소스의 지표로 **CloudWatch 경보**를 만들고, 상태 확인이 그 경보를 보게 한다.

**액티브-패시브 장애 조치** 구성은 이렇다.

1. 기본 리전 ALB를 가리키는 레코드를 장애 조치 정책의 **기본(Primary)** 으로 만들고 상태 확인을 붙인다.
2. DR 리전 ALB(또는 S3 정적 안내 페이지)를 가리키는 레코드를 **보조(Secondary)** 로 만든다.
3. 기본이 비정상이 되면 Route 53이 보조의 주소를 답한다.

Alias 레코드는 별도 상태 확인 대신 **대상 상태 평가**(Evaluate Target Health)를 켜서 ELB 자체의 상태를 따라가게 할 수 있다.

전환 속도는 상태 확인 주기와 **TTL**에 달려 있다. 클라이언트가 예전 답을 캐시한 동안은 죽은 주소로 계속 간다. DNS 캐시와 무관하게 빨리 전환해야 한다면 고정 IP를 주는 Global Accelerator([5장](05-cdn-database.md))가 답인 경우가 많다.

> 💡 **정리**: 리전 장애 시 자동 전환은 장애 조치 정책 + 상태 확인이고, 프라이빗 리소스는 CloudWatch 경보를 거쳐 확인한다.

### VPC 기본: CIDR, 서브넷, 라우팅 테이블

**VPC**(Virtual Private Cloud)는 AWS 안에 만드는 나만의 사설 네트워크다. 회사 건물에 빗대면 이렇다.

| AWS | 회사 건물 비유 | 설명 |
|---|---|---|
| VPC | 건물 전체 | 리전 하나에 속한다. IP 대역(CIDR)을 정해 만든다 |
| 서브넷 | 층 | VPC 대역을 쪼갠 구역. **AZ 하나에만 속한다** |
| 라우팅 테이블 | 층마다 붙은 안내판 | "이 목적지는 저 문으로" 규칙. 서브넷마다 하나가 연결된다 |
| 인터넷 게이트웨이 | 건물 정문 | VPC와 인터넷을 잇는 출입구 |
| Security Group | 사무실 문 앞 경비 | 인스턴스(네트워크 인터페이스) 단위 방화벽 |
| NACL | 층 입구 검문소 | 서브넷 단위 방화벽 |

**CIDR**(IP 대역 표기법)은 `10.0.0.0/16`처럼 쓴다. 슬래시 뒤 숫자가 작을수록 대역이 크다. `/16`은 주소 65,536개, `/24`는 256개다. VPC의 IPv4 CIDR은 `/16`~`/28` 사이로 정하고, 보통 사설 대역(`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`)에서 고른다. 나중에 피어링이나 온프레미스 연결을 하려면 **대역이 서로 겹치면 안 되므로** 처음부터 겹치지 않게 잡는다.

서브넷마다 **주소 5개**(앞의 4개와 마지막 1개)는 AWS가 예약해 쓸 수 없다. `/24` 서브넷이면 쓸 수 있는 주소는 251개다.

**퍼블릭 서브넷과 프라이빗 서브넷을 가르는 것은 라우팅 테이블 하나뿐이다.** 서브넷에 "퍼블릭" 체크박스 같은 건 없다.

- 라우팅 테이블에 `0.0.0.0/0 → 인터넷 게이트웨이` 경로가 **있으면 퍼블릭 서브넷**
- 그 경로가 **없으면 프라이빗 서브넷**

아래는 시험에 가장 자주 나오는 구성이다. AZ 2개에 걸쳐 퍼블릭 서브넷에는 ALB와 NAT Gateway를, 프라이빗 서브넷에는 앱 서버와 DB를 둔다.

```
                             Internet
                                |
                       [ Internet Gateway ]
                                |
+------------------------ VPC 10.0.0.0/16 ------------------------+
|                                                                  |
|   AZ-a                             AZ-c                          |
|  +---------------------------+    +---------------------------+  |
|  | Public  10.0.0.0/24       |    | Public  10.0.1.0/24       |  |
|  |  ALB node  /  NAT GW-a    |    |  ALB node  /  NAT GW-c    |  |
|  +---------------------------+    +---------------------------+  |
|                |                                |                |
|  +---------------------------+    +---------------------------+  |
|  | Private 10.0.10.0/24      |    | Private 10.0.11.0/24      |  |
|  |  App EC2 (Auto Scaling)   |    |  App EC2 (Auto Scaling)   |  |
|  +---------------------------+    +---------------------------+  |
|                |                                |                |
|  +---------------------------+    +---------------------------+  |
|  | Private 10.0.20.0/24      |    | Private 10.0.21.0/24      |  |
|  |  RDS primary              |<-->|  RDS standby (Multi-AZ)   |  |
|  +---------------------------+    +---------------------------+  |
|                                                                  |
+------------------------------------------------------------------+
```

| 서브넷 | 라우팅 테이블 | 뜻 |
|---|---|---|
| 퍼블릭 (두 AZ) | `10.0.0.0/16 → local`, `0.0.0.0/0 → 인터넷 게이트웨이` | 인터넷과 양방향 통신 |
| 프라이빗 앱 (AZ-a) | `10.0.0.0/16 → local`, `0.0.0.0/0 → NAT GW-a` | 밖으로 나가는 것만 가능. AZ-c는 NAT GW-c로 |
| 프라이빗 DB | `10.0.0.0/16 → local` | VPC 안에서만 통신 |

`local` 경로는 모든 라우팅 테이블에 기본으로 있어서, 같은 VPC 안의 서브넷끼리는 따로 설정하지 않아도 통신된다(막으려면 Security Group·NACL로 막는다). 사용자는 ALB까지만 닿고, 앱 서버와 DB는 인터넷에서 직접 보이지 않는다.

> 💡 **정리**: 서브넷은 AZ 하나에 속하고, 라우팅 테이블에 인터넷 게이트웨이로 가는 경로가 있으면 퍼블릭, 없으면 프라이빗이다.

### 인터넷 게이트웨이와 NAT Gateway

**인터넷 게이트웨이**(IGW)는 VPC와 인터넷 사이의 출입구다. VPC당 하나를 붙이고, AWS가 관리하며 수평 확장되므로 고가용성이나 대역폭을 신경 쓸 필요가 없다. 인스턴스가 인터넷과 직접 통신하려면 세 가지가 모두 필요하다.

1. VPC에 인터넷 게이트웨이가 붙어 있다.
2. 서브넷 라우팅 테이블에 `0.0.0.0/0 → IGW` 경로가 있다.
3. 인스턴스에 **퍼블릭 IP 또는 Elastic IP**(고정 퍼블릭 IP)가 있다.

**NAT Gateway**는 프라이빗 서브넷의 인스턴스가 **밖으로 나가는 통신만** 할 수 있게 해 준다. 사내 PC가 공유기를 거쳐 인터넷을 쓰지만 밖에서는 사내 PC로 직접 들어올 수 없는 것과 같다. 프라이빗 서브넷의 앱 서버가 OS 패치를 받거나 외부 결제 API를 호출할 때 쓴다.

- NAT Gateway 자체는 **퍼블릭 서브넷**에 두고 Elastic IP를 붙인다.
- 프라이빗 서브넷 라우팅 테이블에 `0.0.0.0/0 → NAT Gateway` 경로를 넣는다.
- NAT Gateway는 **AZ 하나에 속한다**. 그 AZ가 죽으면 그 NAT를 쓰던 다른 AZ의 인스턴스도 밖으로 못 나간다. 그래서 **AZ마다 NAT Gateway를 하나씩 두고, 각 AZ의 프라이빗 서브넷이 자기 AZ의 NAT를 쓰게** 하는 것이 고가용성 정답이다.

최근에는 여러 AZ로 자동 확장되는 리전 NAT Gateway 모드도 생겼지만, 시험 문제는 위의 AZ별 배치를 기준으로 나온다.

**NAT Gateway vs NAT 인스턴스**

| 항목 | NAT Gateway | NAT 인스턴스 |
|---|---|---|
| 정체 | AWS 관리형 서비스 | 내가 띄운 EC2 한 대 |
| 가용성·확장 | AZ 안에서 자동으로 이중화·확장 | 직접 구성(스크립트로 장애 조치) |
| 대역폭 | 자동 확장 | 인스턴스 유형에 묶임 |
| 운영 | 패치 불필요 | OS 패치, 소스/대상 확인(source/destination check) 끄기 필요 |
| Security Group | 붙일 수 없다 | 붙일 수 있다 |
| Bastion 겸용 | 불가 | 가능 |

"운영 부담 최소", "고가용성"이면 NAT Gateway다. NAT 인스턴스는 옛 방식이고 AWS도 NAT Gateway로 옮기기를 권한다. IPv6는 NAT 대신 **송신 전용 인터넷 게이트웨이**(Egress-only Internet Gateway)로 같은 효과를 낸다.

> 💡 **정리**: 인터넷과 양방향은 인터넷 게이트웨이 + 퍼블릭 IP, 프라이빗 서브넷의 아웃바운드 전용은 퍼블릭 서브넷에 둔 NAT Gateway이고, 고가용성이 필요하면 AZ마다 하나씩 둔다.

### Security Group vs NACL, 그리고 VPC Flow Logs

VPC의 방화벽은 두 겹이다. 둘의 차이는 시험 단골이다.

| 항목 | Security Group | NACL(Network ACL) |
|---|---|---|
| 적용 단위 | 인스턴스(정확히는 네트워크 인터페이스) | 서브넷 |
| 상태 | **상태 저장(stateful)**: 들어온 요청의 응답은 아웃바운드 규칙과 상관없이 나간다 | **상태 비저장(stateless)**: 들어오는 것과 나가는 것을 각각 허용해야 한다 |
| 규칙 종류 | **허용만** | **허용과 거부** |
| 평가 방식 | 모든 규칙을 보고 하나라도 허용이면 통과 | 번호가 낮은 규칙부터 보고 처음 맞는 규칙에서 끝 |
| 기본값 | 새로 만들면 인바운드 전부 차단, 아웃바운드 전부 허용 | 기본 NACL은 전부 허용, 새로 만든 NACL은 전부 거부 |
| 출발지 지정 | CIDR 또는 **다른 Security Group** | CIDR만 |

**Security Group에서 꼭 기억할 것**: 출발지에 IP 대신 다른 Security Group을 적을 수 있다. 계층형 구조에서는 이렇게 쓴다.

| Security Group | 인바운드 규칙 |
|---|---|
| ALB용 | 443 포트, 출발지 `0.0.0.0/0` |
| 앱 서버용 | 8080 포트, 출발지 **ALB용 Security Group** |
| DB용 | 3306 포트, 출발지 **앱 서버용 Security Group** |

Auto Scaling으로 앱 서버 IP가 계속 바뀌어도 규칙을 고칠 필요가 없고, 앱 서버 말고는 DB에 닿을 수 없다. "가장 안전한 방법" 문제의 정답 형태다.

**NACL에서 꼭 기억할 것**: 특정 IP를 **거부**할 수 있는 건 NACL뿐이다. "공격하는 IP 대역을 서브넷 수준에서 차단"이면 NACL 거부 규칙이다. 상태 비저장이므로 인바운드 443을 허용했다면 응답이 나갈 수 있게 아웃바운드에 **임시 포트**(ephemeral port, 클라이언트가 응답을 받으려고 임시로 여는 포트. 보통 1024~65535 범위) 대역도 허용해야 한다. 이걸 빠뜨려서 "요청은 들어오는데 응답이 안 간다"는 상황이 문제로 나온다.

**VPC Flow Logs**는 VPC·서브넷·네트워크 인터페이스 단위로 오가는 IP 트래픽의 **기록**(출발지·목적지 IP와 포트, 프로토콜, 허용/거부 여부)을 남긴다. 패킷 내용은 담지 않는다. CloudWatch Logs, S3, Data Firehose로 보낼 수 있다. "어떤 트래픽이 거부되는지 확인", "연결이 안 되는 원인 조사", "네트워크 트래픽 감사"가 키워드다. S3에 쌓고 Athena([6장](06-analytics-integration.md))로 조회하는 구성이 자주 나온다.

> 💡 **정리**: Security Group은 인스턴스 단위·상태 저장·허용만, NACL은 서브넷 단위·상태 비저장·허용과 거부이고, 무엇이 막혔는지는 VPC Flow Logs로 본다.

### 프라이빗 인스턴스 접속: Bastion Host와 Session Manager

프라이빗 서브넷의 EC2에는 인터넷에서 직접 SSH로 들어갈 수 없다. 운영자가 접속하는 방법은 두 가지다.

**Bastion Host**(배스천 호스트, 점프 서버)는 퍼블릭 서브넷에 둔 작은 EC2다. 운영자가 여기에 먼저 SSH로 들어온 뒤 프라이빗 인스턴스로 건너간다. 건물 로비의 방문자 접수대와 같다.

- Bastion의 Security Group: 22번 포트를 **회사 IP 대역에서만** 허용(`0.0.0.0/0`으로 열면 오답)
- 프라이빗 인스턴스의 Security Group: 22번 포트를 **Bastion의 Security Group에서만** 허용

**Session Manager**(AWS Systems Manager의 기능)는 Bastion 없이 브라우저나 AWS CLI로 인스턴스 셸에 들어가게 해 준다.

| 항목 | Bastion Host | Session Manager |
|---|---|---|
| 인바운드 포트 | 22번을 열어야 함 | **열 필요 없음** |
| SSH 키 | 관리해야 함 | 필요 없음 |
| 관리할 서버 | Bastion EC2(패치, 이중화) | 없음 |
| 접근 통제 | Security Group + 키 | IAM 정책 |
| 기록 | 직접 구성 | 누가 접속했는지 CloudTrail에 남고, 세션 내용을 S3·CloudWatch Logs에 남길 수 있다 |

Session Manager를 쓰려면 인스턴스에 SSM Agent가 있고, 인스턴스 역할에 Systems Manager 권한(`AmazonSSMManagedInstanceCore` 정책)이 있어야 하며, 인스턴스가 Systems Manager 엔드포인트로 나갈 수 있어야 한다(NAT Gateway 또는 인터페이스 엔드포인트).

```bash
# SSH 키도 22번 포트도 없이 프라이빗 인스턴스에 접속
aws ssm start-session --target i-0123456789abcdef0
```

"SSH 포트를 열지 않고", "SSH 키 관리 없이", "접속 기록 감사", "운영 부담 최소"면 Session Manager다.

> 💡 **정리**: 프라이빗 인스턴스 접속의 기본 답은 Session Manager이고, Bastion Host를 쓴다면 회사 IP에서만 22번을 열고 프라이빗 인스턴스는 Bastion의 Security Group만 허용한다.

### VPC끼리 연결: 피어링과 Transit Gateway

**VPC 피어링**은 VPC 두 개를 1:1로 잇는 연결이다. 다른 계정, 다른 리전의 VPC와도 맺을 수 있고, 트래픽은 인터넷을 거치지 않고 AWS 내부망으로 간다. 건물 두 채 사이에 놓은 연결 통로다.

- 두 VPC의 **CIDR이 겹치면 맺을 수 없다**.
- 피어링을 맺은 뒤 **양쪽 라우팅 테이블에 상대 대역으로 가는 경로**를 넣어야 실제로 통신된다. Security Group도 열어야 한다.
- **전이 라우팅이 안 된다**. A–B, B–C가 피어링돼 있어도 A는 C와 통신할 수 없다. A–C를 따로 맺어야 한다. 마찬가지로 B의 NAT Gateway·VPN·인터넷 게이트웨이를 A가 빌려 쓸 수도 없다.

VPC가 늘면 피어링 수가 빠르게 불어난다. 전부 서로 연결하려면 VPC 4개에 6개, 10개에 45개가 필요하다.

**Transit Gateway**는 가운데에 두는 **허브**다. VPC, VPN, Direct Connect를 모두 여기에 붙이면 서로 통신된다. 건물마다 통로를 놓는 대신 중앙 환승역을 하나 두는 구조(hub-and-spoke)다.

| 항목 | VPC 피어링 | Transit Gateway |
|---|---|---|
| 구조 | 1:1 | 중앙 허브에 모두 연결 |
| 전이 라우팅 | 불가 | 가능(Transit Gateway 라우팅 테이블로 통제) |
| 온프레미스 연결 공유 | 불가 | VPN·Direct Connect를 한 번 붙여 모든 VPC가 공유 |
| 비용 | 연결 자체는 무료(데이터 전송 요금만) | 연결(attachment)당 시간 요금 + 처리량 요금 |
| 알맞은 규모 | VPC 몇 개 | VPC 수십 개 이상, 여러 계정 |

Transit Gateway는 리전 단위 리소스이고, 다른 리전의 Transit Gateway와 피어링할 수 있다. AWS RAM(Resource Access Manager, 리소스를 다른 계정과 공유하는 서비스)으로 여러 계정이 함께 쓴다. 라우팅 테이블을 나눠 "개발 VPC끼리는 통신, 운영 VPC와는 차단" 같은 격리도 한다.

> 💡 **정리**: VPC 두세 개를 싸게 잇는 건 피어링(전이 라우팅 불가, CIDR 겹침 불가), VPC 여러 개와 온프레미스를 한곳에서 잇는 건 Transit Gateway다.

### 온프레미스 연결: Site-to-Site VPN vs Direct Connect

회사 데이터센터(온프레미스)와 VPC를 사설 IP로 잇는 방법은 두 가지다.

**Site-to-Site VPN**은 **인터넷 위에** IPsec(패킷을 암호화하는 표준 프로토콜) 암호화 터널을 만든다. AWS 쪽에는 **가상 프라이빗 게이트웨이**(VGW, VPC에 붙이는 VPN 종단) 또는 Transit Gateway를, 회사 쪽에는 **고객 게이트웨이**(회사 VPN 장비를 AWS에 등록한 정보)를 둔다. VPN 연결 하나에는 고가용성을 위한 터널이 2개 들어 있다.

**Direct Connect**(DX)는 회사와 AWS 사이에 **전용 회선**을 놓는다. 인터넷을 거치지 않아 대역폭과 지연이 일정하다. 전용 연결(물리 포트를 통째로 쓰는 방식)과 호스팅 연결(파트너 회선을 나눠 쓰는 방식)이 있다. **Direct Connect 게이트웨이**를 쓰면 회선 하나로 여러 리전의 VPC에 닿는다.

| 항목 | Site-to-Site VPN | Direct Connect |
|---|---|---|
| 경로 | 공용 인터넷 | 전용 회선 |
| 구축 시간 | **짧다**(설정만 하면 됨) | **길다**(회선 공사가 필요해 보통 몇 주 이상) |
| 암호화 | **기본으로 암호화**(IPsec) | **기본으로는 암호화하지 않는다** |
| 성능 | 인터넷 상태에 따라 흔들림 | 일정하고 높은 대역폭 |
| 비용 | 낮다 | 높다(포트 시간 요금). 대신 나가는 데이터 요금 단가는 인터넷보다 낮다 |
| 키워드 | 빨리, 저렴하게, 암호화 | 대용량, 일정한 성능, 인터넷을 거치지 않음 |

**시험에 나오는 조합**

- **Direct Connect + 암호화**: Direct Connect 위에 VPN을 얹는다(전용 회선의 성능 + IPsec 암호화). 지원하는 연결에서는 MACsec(회선 구간 암호화)도 쓴다.
- **Direct Connect의 백업**: 가장 비용 효율적인 백업은 **Site-to-Site VPN**이다. 평소엔 Direct Connect, 끊기면 VPN으로 넘어간다. 복원력이 최우선이면 **다른 Direct Connect 로케이션에 회선을 하나 더** 둔다.
- **지금 당장 연결해야 하고 Direct Connect는 나중에**: 먼저 VPN을 쓰고 Direct Connect가 개통되면 전환한다.
- **여러 지사를 서로 연결**: 가상 프라이빗 게이트웨이 하나에 지사 VPN을 여럿 붙이는 VPN CloudHub, 또는 Transit Gateway.

**하이브리드 DNS: Route 53 Resolver 엔드포인트**

회선을 이은 뒤에는 서로의 내부 도메인 이름도 풀 수 있어야 한다. VPC에는 Route 53 Resolver(VPC 기본 DNS 서버)가 있고, 온프레미스와는 엔드포인트로 잇는다. 방향은 **DNS 질의가 VPC 기준으로 어느 쪽으로 가느냐**로 외운다.

| 엔드포인트 | 질의 방향 | 쓰는 경우 |
|---|---|---|
| 인바운드 엔드포인트 | 온프레미스 → VPC | 회사 서버가 프라이빗 호스팅 영역의 이름(`db.internal.shop`)을 조회 |
| 아웃바운드 엔드포인트 + 전달 규칙 | VPC → 온프레미스 | EC2가 회사 내부 도메인(`erp.corp.local`)을 조회. 규칙에 적은 도메인만 회사 DNS 서버로 넘긴다 |

> 💡 **정리**: 빨리·싸게·암호화는 VPN, 일정한 성능과 대용량은 Direct Connect이고, Direct Connect는 기본 암호화가 없으며 백업은 VPN이 가장 저렴하다.

### VPC 엔드포인트: 게이트웨이와 인터페이스

프라이빗 서브넷의 앱이 S3나 SQS를 호출하면, 기본적으로는 NAT Gateway를 거쳐 **인터넷 쪽 공용 엔드포인트**로 나간다. **VPC 엔드포인트**는 인터넷을 거치지 않고 VPC 안에서 AWS 서비스로 바로 가는 전용 통로다. NAT Gateway도 인터넷 게이트웨이도 필요 없다.

| 항목 | 게이트웨이 엔드포인트 | 인터페이스 엔드포인트 |
|---|---|---|
| 지원 서비스 | **S3와 DynamoDB 둘뿐** | 대부분의 AWS 서비스(SQS, SNS, ECR, Secrets Manager, CloudWatch, Systems Manager 등) |
| 동작 방식 | **라우팅 테이블**에 경로가 추가된다 | 서브넷에 사설 IP를 가진 **네트워크 인터페이스(ENI)** 가 생긴다. **PrivateLink** 기술 |
| 비용 | **무료** | 시간 요금 + 처리한 데이터 요금 |
| 접근 통제 | 엔드포인트 정책 | 엔드포인트 정책 + Security Group |
| VPC 밖에서 사용 | 불가(그 VPC 안에서만) | 가능(온프레미스에서 VPN·Direct Connect로, 피어링된 VPC에서) |

S3는 두 종류를 모두 지원한다. VPC 안의 EC2가 S3를 쓴다면 무료인 **게이트웨이 엔드포인트**가 기본 답이다. 온프레미스에서 Direct Connect를 거쳐 S3에 사설로 닿아야 하면 인터페이스 엔드포인트를 쓴다.

엔드포인트와 함께 쓰는 통제 수단도 나온다. S3 버킷 정책에 `aws:sourceVpce` 조건을 걸면 "이 버킷은 우리 VPC 엔드포인트를 거친 요청만 받는다"를 강제할 수 있다.

```json
{
  "Effect": "Deny",
  "Principal": "*",
  "Action": "s3:*",
  "Resource": ["arn:aws:s3:::order-files", "arn:aws:s3:::order-files/*"],
  "Condition": {
    "StringNotEquals": { "aws:sourceVpce": "vpce-0a1b2c3d4e5f67890" }
  }
}
```

**엔드포인트 서비스**(PrivateLink로 내 서비스 공개): 반대로 내가 만든 서비스를 다른 VPC·다른 계정에 사설로 제공할 수도 있다. 제공하는 쪽은 서비스 앞에 **NLB**(Network Load Balancer)를 두고 엔드포인트 서비스로 등록하고, 쓰는 쪽은 자기 VPC에 인터페이스 엔드포인트를 만든다. 피어링과 달리 네트워크 전체가 아니라 **서비스 하나만** 열리고, 두 VPC의 CIDR이 겹쳐도 된다. "수백 개 고객 VPC에 우리 API를 인터넷 노출 없이 제공"이 키워드다.

> 💡 **정리**: S3·DynamoDB는 무료인 게이트웨이 엔드포인트, 나머지 서비스와 온프레미스에서의 접근은 인터페이스 엔드포인트(PrivateLink), 내 서비스를 다른 VPC에 하나만 열어 주려면 NLB + 엔드포인트 서비스다.

### 데이터 전송 비용 원칙

AWS 요금에서 놓치기 쉬운 항목이 데이터 전송 요금이다. 시험은 금액을 묻지 않고 **어느 경로가 더 싼지**를 묻는다. 원칙만 외운다.

| 경로 | 요금 |
|---|---|
| 인터넷 → AWS (들어오는 데이터) | 무료 |
| 같은 AZ 안, **프라이빗 IP**로 통신 | 무료 |
| 같은 리전의 **다른 AZ** | 유료 |
| 같은 리전 안이라도 **퍼블릭 IP·Elastic IP**로 통신 | 유료 |
| **다른 리전** | 유료(AZ 간보다 비싸다) |
| AWS → 인터넷 (나가는 데이터) | 유료(가장 비싸다) |
| 같은 리전의 EC2 ↔ S3 | 전송 요금 무료 |
| AWS 오리진(S3, ALB, EC2) → CloudFront | 무료 |
| NAT Gateway 통과 | 시간 요금 + **처리한 데이터 양만큼 요금**(데이터 전송 요금과 별도) |

여기서 나오는 판단 기준은 이렇다.

- 같은 VPC 안의 통신은 **프라이빗 IP**를 쓴다. 퍼블릭 IP로 돌아가면 요금이 붙는다.
- 프라이빗 서브넷에서 S3·DynamoDB로 가는 대용량 트래픽이 NAT Gateway를 지나고 있으면, **게이트웨이 엔드포인트**로 바꿔 NAT 처리 요금을 없앤다. 이 장에서 가장 자주 나오는 비용 문제다.
- AZ 간 전송 요금을 줄이려고 모든 걸 한 AZ에 몰면 고가용성을 잃는다. 문제 조건이 "고가용성"인지 "비용 최소"인지 본다.
- 인터넷으로 많이 나가는 정적 콘텐츠는 CloudFront([5장](05-cdn-database.md))를 앞에 둔다.
- 온프레미스로 꾸준히 대량 전송한다면 Direct Connect가 나가는 데이터 단가가 낮다.

> 💡 **정리**: 들어오는 데이터와 같은 AZ의 프라이빗 IP 통신은 무료, AZ 간·리전 간·인터넷 아웃바운드 순으로 비싸지고, S3로 가는 NAT 트래픽은 게이트웨이 엔드포인트로 돌려 줄인다.

### 8장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| 루트 도메인(`shop.com`)을 ALB·CloudFront·S3 웹 사이트에 연결 | Alias 레코드 |
| 새 버전에 트래픽 일부만 보내기 | 가중치 라우팅 |
| 여러 리전 중 가장 빠른 곳으로 | 지연 시간 라우팅 |
| 리전 장애 시 DR 리전으로 자동 전환 | 장애 조치 라우팅 + 상태 확인 |
| 국가별로 정해진 리전·콘텐츠, 규정 | 지리 위치 라우팅 |
| 프라이빗 리소스의 상태 확인 | CloudWatch 경보 기반 상태 확인 |
| VPC 안에서만 쓰는 도메인 이름 | 프라이빗 호스팅 영역 |
| 온프레미스에서 VPC의 프라이빗 이름 조회 / 그 반대 | Resolver 인바운드 엔드포인트 / 아웃바운드 엔드포인트 + 전달 규칙 |
| 프라이빗 서브넷 인스턴스가 인터넷에서 패치 다운로드 | 퍼블릭 서브넷의 NAT Gateway (고가용성이면 AZ마다) |
| 특정 IP 대역 차단 | NACL 거부 규칙 (웹 요청 내용 기반이면 [1장](01-security.md)의 WAF) |
| DB는 앱 서버에서만 접근 | DB Security Group의 출발지를 앱 Security Group으로 |
| 요청은 들어오는데 응답이 안 나감 | NACL 아웃바운드 임시 포트 |
| 거부된 트래픽 확인, 네트워크 감사 | VPC Flow Logs |
| SSH 포트·키 없이 프라이빗 인스턴스 접속 | Systems Manager Session Manager |
| VPC 두 개 연결, 비용 최소 | VPC 피어링 |
| VPC 수십 개와 온프레미스를 중앙에서 연결 | Transit Gateway |
| 온프레미스와 빨리·저렴하게 암호화 연결 | Site-to-Site VPN |
| 온프레미스와 일정한 성능, 대용량, 인터넷 미경유 | Direct Connect (암호화까지면 그 위에 VPN) |
| Direct Connect의 비용 효율적인 백업 | Site-to-Site VPN |
| 프라이빗 서브넷에서 S3·DynamoDB 접근, 인터넷 미경유, 비용 최소 | 게이트웨이 엔드포인트 |
| 프라이빗 서브넷에서 SQS·ECR·Secrets Manager 등 접근 | 인터페이스 엔드포인트 |
| 내 서비스를 다른 계정 VPC에 인터넷 노출 없이 제공 | NLB + 엔드포인트 서비스(PrivateLink) |

> 💡 **정리**: 네트워크 문제는 "트래픽이 어디서 어디로 가나(인터넷·VPC 간·온프레미스·AWS 서비스)"를 먼저 그리고, 그 경로에 맞는 게이트웨이를 고르면 풀린다.
