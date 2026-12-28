4장. 데이터 전송·하이브리드 — 온프레미스(회사 전산실)의 데이터를 AWS로 옮기거나, 온프레미스와 AWS 스토리지를 이어 쓰는 서비스를 구별하는 장. 서비스마다 깊이는 얕고, "이 상황에 어느 서비스인가"를 고르는 문제가 거의 전부다. 3장보다 짧다. 읽은 뒤 [연습 문제](04-data-transfer-quiz.md)를 푼다. 전체 계획은 [로드맵](../README.md).

**이 장의 공식 문서**

- [S3 File Gateway](https://docs.aws.amazon.com/filegateway/latest/files3/what-is-file-s3.html) · [Volume Gateway](https://docs.aws.amazon.com/storagegateway/latest/vgw/WhatIsStorageGateway.html) · [Tape Gateway](https://docs.aws.amazon.com/storagegateway/latest/tgw/WhatIsStorageGateway.html) · [FSx File Gateway](https://docs.aws.amazon.com/filegateway/latest/filefsxw/what-is-file-fsxw.html) · [Storage Gateway FAQ](https://aws.amazon.com/storagegateway/faqs/)
- [Amazon FSx](https://aws.amazon.com/fsx/) · [FSx 고르기](https://aws.amazon.com/fsx/when-to-choose-fsx/) · [FSx for Windows File Server](https://docs.aws.amazon.com/fsx/latest/WindowsGuide/what-is.html) · [FSx for Lustre](https://docs.aws.amazon.com/fsx/latest/LustreGuide/what-is.html) · [FSx for NetApp ONTAP](https://docs.aws.amazon.com/fsx/latest/ONTAPGuide/what-is-fsx-ontap.html) · [FSx for OpenZFS](https://docs.aws.amazon.com/fsx/latest/OpenZFSGuide/what-is-fsx.html)
- [Transfer Family](https://docs.aws.amazon.com/transfer/latest/userguide/what-is-aws-transfer-family.html) · [DataSync](https://docs.aws.amazon.com/datasync/latest/userguide/what-is-datasync.html) · [DataSync FAQ](https://aws.amazon.com/datasync/faqs/)
- [Snowball Edge](https://docs.aws.amazon.com/snowball/latest/developer-guide/whatisedge.html) · [Data Transfer Terminal](https://docs.aws.amazon.com/datatransferterminal/latest/userguide/what-is-dtt.html)
- [AWS Backup](https://docs.aws.amazon.com/aws-backup/latest/devguide/whatisbackup.html) · [Backup Vault Lock](https://docs.aws.amazon.com/aws-backup/latest/devguide/vault-lock.html) · [Direct Connect](https://docs.aws.amazon.com/directconnect/latest/UserGuide/Welcome.html)

### 데이터 전송 서비스의 큰 그림

이 장의 서비스는 이름이 비슷하고 하는 일이 겹쳐 보인다. 먼저 질문 세 개로 나눈다.

1. **한 번 옮기고 끝인가, 계속 이어 쓸 것인가?** 옮기기(마이그레이션)면 DataSync나 Snowball, 온프레미스 앱이 계속 AWS 스토리지를 쓰는 구조(하이브리드)면 Storage Gateway다.
2. **네트워크로 보낼 수 있는 양인가?** 회선이 감당하면 온라인(DataSync), 몇 주~몇 달이 걸릴 양이면 오프라인(기기에 담아 택배로 보내는 Snowball)이다.
3. **상대가 어떤 프로토콜을 쓰는가?** 거래처가 SFTP로 보낸다면 Transfer Family, Windows 공유 폴더(SMB)가 필요하면 FSx for Windows다.

| 서비스 | 한 줄 정의 |
|---|---|
| **Storage Gateway** | 온프레미스 앱이 익숙한 프로토콜(NFS·SMB·iSCSI·테이프)로 AWS 스토리지를 쓰게 해 주는 다리 |
| **FSx** | AWS가 운영해 주는 상용·오픈소스 파일 시스템(Windows, Lustre, NetApp ONTAP, OpenZFS) |
| **Transfer Family** | S3·EFS 앞에 세우는 관리형 SFTP·FTPS·FTP 서버 |
| **DataSync** | 온프레미스 ↔ AWS, AWS ↔ AWS 사이의 대량 복사·동기화 도구 |
| **Snow 패밀리** | 데이터를 기기에 담아 물리적으로 운송 |
| **AWS Backup** | 여러 AWS 서비스의 백업을 한곳에서 정책으로 관리 |

**하이브리드**는 온프레미스와 클라우드를 함께 쓰는 구성을 말한다. 시험은 "전부 클라우드로 옮긴 회사"보다 "옮기는 중이거나 일부를 남겨 둔 회사"의 상황을 자주 낸다.

> 💡 **정리**: "옮기나, 이어 쓰나", "온라인인가, 오프라인인가", "어떤 프로토콜인가" 세 질문으로 서비스가 갈린다.

### Storage Gateway 종류 구별하기

**Storage Gateway**는 온프레미스에 설치하는 게이트웨이(보통 가상 머신)다. 온프레미스 앱은 평소 쓰던 프로토콜로 게이트웨이에 읽고 쓰고, 게이트웨이가 뒤에서 데이터를 AWS로 보낸다. 자주 쓰는 데이터는 게이트웨이의 **로컬 캐시**에 남아 있어 빠르게 읽힌다. 앱을 고치지 않고 스토리지만 클라우드로 넓히는 방법이다.

| 종류 | 앱이 쓰는 프로토콜 | AWS에 저장되는 곳 | 시험 키워드 |
|---|---|---|---|
| **S3 File Gateway** | NFS, SMB (파일 공유) | S3 버킷. **파일 하나가 객체 하나**로 저장된다 | 온프레미스 파일 서버 용량 부족, 파일을 S3에 두고 S3 수명 주기·분석에 활용, 로컬 캐시로 저지연 |
| **Volume Gateway** | iSCSI (블록 디스크) | S3에 저장, **EBS 스냅샷**으로 백업 | 온프레미스 서버의 디스크 볼륨을 AWS에 백업, 재해 시 EBS로 복원 |
| **Tape Gateway** | iSCSI 가상 테이프 라이브러리(VTL) | S3, 보관은 Glacier Flexible Retrieval·Deep Archive | **물리 테이프 백업을 대체**, 기존 백업 소프트웨어는 그대로 |
| **FSx File Gateway** | SMB | FSx for Windows File Server | 신규 고객에게는 더 이상 제공되지 않는다. 이름과 용도(FSx for Windows의 온프레미스 캐시)만 알아 둔다 |

**Volume Gateway의 두 가지 방식**

| 방식 | 원본 데이터 위치 | 맞는 상황 |
|---|---|---|
| **캐시 볼륨**(Cached) | **S3**. 자주 쓰는 데이터만 로컬에 캐시 | 온프레미스 스토리지를 늘리지 않고 용량을 확장 |
| **저장 볼륨**(Stored) | **온프레미스**. 전체 데이터가 로컬에 있고 AWS로 비동기 백업 | 전체 데이터에 저지연으로 접근해야 하고, AWS는 백업·재해 복구용 |

구별하는 요령은 **프로토콜 단어**다. 문제에 NFS·SMB·파일 공유가 나오면 File Gateway, iSCSI·블록·볼륨이 나오면 Volume Gateway, 테이프·백업 소프트웨어가 나오면 Tape Gateway다.

> 💡 **정리**: 파일(NFS·SMB)은 S3 File Gateway, 블록(iSCSI)은 Volume Gateway, 테이프 대체는 Tape Gateway. 공통점은 온프레미스 앱을 고치지 않는다는 것이다.

### FSx 4종 고르기: Windows·Lustre·ONTAP·OpenZFS

**FSx**는 널리 쓰이는 파일 시스템을 AWS가 대신 설치·패치·백업해 주는 관리형 서비스다. EFS가 "AWS가 만든 NFS"라면, FSx는 "기존에 쓰던 파일 시스템 제품을 그대로 클라우드에서" 쓰는 선택지다.

| 종류 | 프로토콜 | 맞는 상황 | 시험 키워드 |
|---|---|---|---|
| **FSx for Windows File Server** | SMB | Windows 서버·앱의 공유 폴더 | SMB, NTFS, **Active Directory 연동**, DFS, Windows 기반 앱 마이그레이션 |
| **FSx for Lustre** | Lustre (리눅스) | 대규모 병렬 계산용 초고속 파일 시스템 | **HPC**, 머신러닝 학습, 영상 처리, 금융 모델링, **S3 연동** |
| **FSx for NetApp ONTAP** | NFS, SMB, iSCSI를 **동시에** | 온프레미스 NetApp 스토리지 마이그레이션, 리눅스·Windows·macOS가 함께 쓰는 공유 스토리지 | 멀티 프로토콜, NetApp, 스냅샷·복제·중복 제거 |
| **FSx for OpenZFS** | NFS | 온프레미스 ZFS 기반 파일 서버 마이그레이션 | ZFS, 리눅스 파일 서버를 그대로 이전 |

고르는 순서는 간단하다.

1. **Windows**, SMB, Active Directory → FSx for Windows File Server
2. **HPC**, 초고속 병렬 처리, S3 데이터를 파일 시스템으로 → FSx for Lustre
3. NFS와 SMB를 **같이**, 또는 NetApp → FSx for NetApp ONTAP
4. ZFS → FSx for OpenZFS
5. 그냥 리눅스 서버 여러 대의 공유 폴더 → 3장의 **EFS**

EFS와 헷갈리는 지점은 Windows다. EFS는 리눅스(NFS) 전용이라 "Windows 인스턴스들이 공유할 파일 시스템"에는 답이 될 수 없다.

> 💡 **정리**: Windows·SMB·AD는 FSx for Windows, HPC는 Lustre, 멀티 프로토콜·NetApp은 ONTAP, ZFS는 OpenZFS, 리눅스 공유 폴더는 EFS다.

### FSx for Windows와 Lustre의 배포 옵션

시험에 세부 옵션까지 나오는 것은 Windows와 Lustre 두 가지다.

**FSx for Windows File Server**

- **Active Directory**(Windows 환경의 사용자·권한 관리 시스템)와 연동해 기존 사용자 계정과 폴더 권한(NTFS ACL)을 그대로 쓴다. AWS Managed Microsoft AD나 온프레미스 AD에 연결한다.
- **단일 AZ**와 **다중 AZ** 배포가 있다. 다중 AZ는 다른 AZ에 대기 파일 서버를 두고 장애 시 자동으로 넘어간다. "고가용성 Windows 파일 공유"의 답이다.
- 스토리지는 SSD와 HDD 중에서 고른다. 성능이 필요하면 SSD, 비용이 우선이면 HDD다.
- SMB 프로토콜이라 Windows뿐 아니라 리눅스에서도 마운트할 수 있다.
- 온프레미스에서는 Direct Connect나 VPN을 통해 접근한다.

**FSx for Lustre**

Lustre는 수많은 서버가 동시에 읽고 쓰는 것을 전제로 만든 병렬 파일 시스템이다.

| 배포 유형 | 데이터 복제 | 맞는 상황 |
|---|---|---|
| **스크래치**(Scratch) | 복제하지 않는다. 파일 서버가 고장 나면 데이터를 잃을 수 있다 | 단기 처리용 임시 저장소. 원본은 S3에 있고 계산 중에만 쓰는 경우. 더 싸다 |
| **영구**(Persistent) | 같은 AZ 안에서 복제하고, 파일 서버가 고장 나면 자동으로 교체한다 | 장기간 돌리는 워크로드, 잃으면 안 되는 데이터 |

**S3 연동**이 핵심 기능이다. S3 버킷을 Lustre 파일 시스템에 연결하면 S3의 객체가 파일로 보이고, 처리 결과를 다시 S3로 내보낼 수 있다. "S3에 쌓인 대량의 데이터를 HPC 클러스터가 파일 시스템으로 고속 처리"가 전형적인 문제다.

> 💡 **정리**: FSx for Windows는 AD 연동과 다중 AZ가 포인트이고, FSx for Lustre는 S3 연동과 스크래치(임시·저렴) vs 영구(복제) 구분이 포인트다.

### Transfer Family: SFTP로 S3에 넣기

**AWS Transfer Family**는 관리형 파일 전송 서버다. 지원하는 프로토콜은 다음과 같다.

| 프로토콜 | 설명 |
|---|---|
| **SFTP** | SSH 위에서 동작하는 파일 전송. 가장 흔하다 |
| **FTPS** | FTP에 TLS 암호화를 더한 것 |
| **FTP** | 암호화 없는 옛 방식. VPC 내부용 엔드포인트로만 열 수 있다 |
| **AS2** | 기업 간(B2B) 문서 교환에 쓰는 프로토콜 |

받은 파일은 **S3 또는 EFS**에 바로 저장된다.

백엔드 개발자에게 익숙한 상황이 있다. 거래처·은행·기관이 매일 정산 파일을 **SFTP로** 보내오고, 이쪽에서 EC2에 SFTP 서버를 직접 운영하는 경우다. 서버 패치, 디스크 관리, 이중화가 전부 일이다. Transfer Family로 바꾸면 거래처는 **접속 주소만 바꾸고 쓰던 클라이언트·스크립트를 그대로** 쓰고, 파일은 S3에 쌓이며, 서버 운영은 AWS가 한다. S3에 들어온 뒤에는 3장의 이벤트 알림으로 후속 처리를 붙일 수 있다.

- 사용자 인증은 서비스가 직접 관리하는 방식(SSH 키), Active Directory, 사용자 지정 자격 증명 공급자(기존 인증 시스템 연동) 중에서 고른다.
- 엔드포인트는 인터넷에 공개하거나 VPC 안에만 둘 수 있다.
- 기존 SFTP 서버의 호스트 이름을 유지하려면 Route 53에서 DNS를 Transfer Family 엔드포인트로 돌린다.

"기존 SFTP 워크플로를 **바꾸지 않고**", "SFTP 서버 **운영 부담 없이**", "파일을 S3에"가 함께 나오면 Transfer Family다.

> 💡 **정리**: 외부 상대가 SFTP·FTPS·FTP로 파일을 주고받아야 하고 저장소가 S3·EFS라면 Transfer Family다.

### DataSync: 온라인 대량 복사와 동기화

**AWS DataSync**는 네트워크로 데이터를 옮기는 관리형 복사 도구다. 직접 `rsync` 스크립트와 cron을 짜던 일을 대신한다.

**어디서 어디로**

| 출발지 | 목적지 | 에이전트 |
|---|---|---|
| 온프레미스 NFS·SMB 파일 서버, HDFS, 객체 스토리지 | S3, EFS, FSx(Windows·Lustre·ONTAP·OpenZFS) | 온프레미스에 **DataSync 에이전트**(가상 머신)를 설치 |
| AWS 스토리지 (예: EFS) | 다른 AWS 스토리지 (예: 다른 리전의 EFS, S3) | 필요 없음 |
| 다른 클라우드의 스토리지 | AWS 스토리지 | 구성에 따라 다름 |

**해 주는 일**

- 전송 중 암호화와 **데이터 무결성 검증**을 자동으로 한다.
- 파일 권한, 타임스탬프 같은 **메타데이터를 보존**한다.
- **일정**(매시간·매일·매주)을 걸어 반복 실행할 수 있고, 두 번째부터는 바뀐 것만 옮긴다.
- **대역폭 제한**을 걸 수 있다. 업무 시간에 회사 회선을 다 차지하지 않게 한다.
- S3로 보낼 때 스토리지 클래스를 지정할 수 있어, 오래된 데이터를 Glacier 계열로 바로 보낼 수 있다.

주의할 점은 DataSync가 **실시간 동기화가 아니라** 일정에 따라 도는 작업이라는 것이다. 전용 회선(Direct Connect) 위에서도, 인터넷 위에서도 돈다.

**DataSync와 Storage Gateway는 자주 함께 보기에 나온다.**

| | DataSync | Storage Gateway |
|---|---|---|
| 목적 | 데이터를 **옮긴다**(마이그레이션, 주기적 복제) | 온프레미스 앱이 AWS 스토리지를 **계속 쓴다** |
| 온프레미스 앱 | 옮긴 뒤에는 AWS 쪽 스토리지를 직접 쓴다 | 게이트웨이를 통해 계속 읽고 쓴다(로컬 캐시) |
| 키워드 | 마이그레이션, 일정, 복제, EFS·FSx로 이전 | 하이브리드, 저지연 로컬 접근, 앱 수정 없이 |

두 서비스를 이어 쓰는 경우도 있다. DataSync로 기존 데이터를 한 번에 S3로 옮기고, 그 뒤로는 S3 File Gateway로 온프레미스 앱이 계속 접근하는 구성이다.

> 💡 **정리**: 온프레미스 파일을 S3·EFS·FSx로 네트워크를 통해 옮기거나 주기적으로 복제하면 DataSync다. 온프레미스 출발지에는 에이전트가 필요하다.

### Snow 패밀리: 네트워크로 못 보내는 데이터

데이터가 너무 많거나 회선이 너무 느리면 네트워크 전송은 현실적이지 않다. 100TB를 100Mbps 회선으로 보내면 회선을 꽉 채워 써도 90일이 넘게 걸린다(100TB는 8억 메가비트, 초당 100메가비트로 나누면 800만 초다). 이럴 때 AWS가 보내 주는 **저장 장치에 데이터를 담아 택배로 돌려보내는** 방식이 Snow 패밀리다.

**Snowball Edge**가 대표 기기다.

- 충격에 강한 케이스에 대용량 저장 장치와 컴퓨팅 자원이 들어 있다. 구성은 **스토리지 최적화**와 **컴퓨팅 최적화** 두 가지다.
- 흐름은 "작업 생성 → 기기 수령 → 사내 네트워크에 연결해 데이터 복사 → 반송 → AWS가 S3에 적재"다. S3에서 내보내는 반대 방향도 된다.
- 기기에 담긴 데이터는 **암호화가 강제**된다.
- 기기에서 EC2 호환 인스턴스를 돌릴 수 있어, 인터넷이 없거나 불안정한 현장(선박, 공장, 오지)에서 **엣지 컴퓨팅**(데이터가 생기는 곳에서 바로 처리) 용도로도 쓴다.
- 데이터는 **S3로** 들어간다. Glacier 계열에 보관하려면 S3에 들어온 뒤 수명 주기 정책으로 옮긴다.

**시험에서 고르는 기준**: "수십 TB~PB 규모", "네트워크로는 몇 주 이상 걸린다", "대역폭이 제한적이다", "인터넷 연결이 없다"가 나오면 Snowball이다. 반대로 회선이 충분하고 며칠 안에 끝나는 양이면 DataSync가 답이다.

**현재 제공 상태(2026-12 공식 문서 기준)**: Snowball Edge는 **신규 고객에게 더 이상 제공되지 않고**, 기존 고객만 쓸 수 있다. 공식 문서는 신규 고객에게 온라인 전송은 DataSync, 물리 전송은 **AWS Data Transfer Terminal**(내 저장 장치를 AWS 시설에 가져가 고속 회선으로 올리는 방식), 엣지 컴퓨팅은 AWS Outposts를 안내한다. 기출 유형 문제에는 여전히 Snowball이 정답으로 나오고, Snowcone·Snowmobile 같은 다른 Snow 기기 이름이 보기에 나오기도 한다(현재 공식 Snowball Edge 문서가 다루는 기기는 Snowball Edge뿐이다). 시험 대비로는 "**네트워크로 못 보내는 대용량 = Snow 기기로 물리 운송**"이라는 판단 기준을 익히면 된다.

> 💡 **정리**: 네트워크로 보내면 몇 주 이상 걸리는 대용량이거나 연결이 없는 현장이면 Snowball Edge로 물리 운송한다. 데이터는 S3로 들어간다.

### AWS Backup으로 백업 중앙 관리하기

서비스마다 백업 기능이 따로 있다. EBS는 스냅샷, RDS는 자동 백업, DynamoDB는 온디맨드 백업, EFS는 또 다르다. 서비스가 늘면 "모든 데이터가 규정대로 백업되고 있나"를 한눈에 보기 어렵다. **AWS Backup**은 이 백업들을 **한곳에서 정책으로** 관리한다.

| 개념 | 설명 |
|---|---|
| **백업 계획**(Backup Plan) | 언제(일정), 얼마나 오래(보관 기간), 언제 콜드 스토리지로 옮길지 정한 정책 |
| **리소스 할당** | 어떤 리소스를 백업할지. **태그**로 지정할 수 있다(예: `backup=daily` 태그가 붙은 것 전부) |
| **백업 볼트**(Backup Vault) | 백업(복구 시점)을 담는 저장소. KMS 키로 암호화한다 |

지원 대상은 EC2, EBS, RDS, Aurora, DynamoDB, EFS, FSx, S3, Storage Gateway 볼륨 등이다.

시험 포인트는 네 가지다.

1. **교차 리전 복사**: 백업을 다른 리전으로 자동 복사한다. 재해 복구 요건에 쓴다.
2. **교차 계정 복사**: 백업을 다른 계정으로 복사한다. 운영 계정이 탈취돼도 백업이 남는다.
3. **Organizations 연동**: 조직의 여러 계정에 백업 정책을 한 번에 적용한다.
4. **Backup Vault Lock**: 볼트의 백업을 WORM으로 만든다. 본인을 포함해 누구도 백업을 지우거나 보관 기간을 바꾸지 못하게 한다. 랜섬웨어·내부자 삭제 대비 문제의 답이다.

3장에서 본 Data Lifecycle Manager와 구별한다. DLM은 **EBS 스냅샷과 AMI**만 자동화하고, AWS Backup은 **여러 서비스를 통합**한다. "여러 서비스의 백업을 중앙에서", "백업 규정 준수를 한곳에서 확인"이 나오면 AWS Backup이다.

> 💡 **정리**: 여러 서비스·여러 계정의 백업을 하나의 정책으로 관리하면 AWS Backup이다. 지울 수 없는 백업이 필요하면 Backup Vault Lock을 더한다.

### 데이터 전송 서비스 다섯 가지 중 고르기

이 장의 결론이다. 다섯 가지가 한 문제의 보기로 함께 나온다.

| 서비스 | 성격 | 고르는 조건 |
|---|---|---|
| **DataSync** | 온라인 복사·동기화 도구 | 네트워크로 옮길 수 있는 양, 마이그레이션이나 주기적 복제, 목적지가 S3·EFS·FSx |
| **Storage Gateway** | 하이브리드 스토리지 다리 | 온프레미스 앱이 **계속** NFS·SMB·iSCSI·테이프로 쓰면서 데이터는 AWS에 저장, 로컬 캐시 |
| **Snowball Edge** | 오프라인 물리 운송 | 네트워크로는 너무 오래 걸리는 대용량, 대역폭 부족, 연결 없는 현장 |
| **Transfer Family** | 관리형 SFTP·FTPS·FTP 서버 | 외부 상대가 **SFTP 등 기존 프로토콜**로 파일을 주고받는다 |
| **Direct Connect** | 온프레미스와 AWS를 잇는 **전용 회선** | 지속적으로 대량의 데이터가 오가고, 일정한 대역폭과 지연이 필요하다 |

**Direct Connect**(8장에서 자세히 다룬다)는 데이터를 옮기는 도구가 아니라 **길**이다. 인터넷 대신 전용 회선으로 AWS에 연결하므로 대역폭과 지연이 일정하다. 다만 회선을 새로 개통하는 데 보통 몇 주 이상 걸린다. 그래서 "**이번 주 안에** 옮겨야 한다" 같은 조건에서는 답이 될 수 없고, DataSync나 Snowball이 답이 된다. 이미 Direct Connect가 있는 회사라면 그 위에서 DataSync를 돌리는 조합이 흔하다.

판단 순서를 정리하면 이렇다.

1. 상대가 SFTP·FTPS·FTP로 보낸다 → **Transfer Family**
2. 온프레미스 앱이 앞으로도 그 데이터를 파일·볼륨·테이프로 계속 쓴다 → **Storage Gateway**
3. 한 번 옮기거나 주기적으로 복제한다
   - 네트워크로 감당할 수 있다 → **DataSync**
   - 양이 너무 많거나 회선이 느리다 → **Snowball Edge**
4. 온프레미스와 AWS 사이에 안정적인 대용량 연결이 **계속** 필요하다 → **Direct Connect** (그 위에 DataSync·Storage Gateway를 올린다)
5. 백업을 정책으로 중앙 관리한다 → **AWS Backup**

> 💡 **정리**: 프로토콜이 SFTP면 Transfer Family, 계속 이어 쓰면 Storage Gateway, 온라인으로 옮기면 DataSync, 오프라인으로 옮기면 Snowball, 안정적인 전용 회선이 필요하면 Direct Connect다.

### 4장 요약: 문제 키워드로 정답 찾기

시험 문제의 조건 키워드와 정답을 이어 둔 표다. 연습 문제를 풀기 전에 한 번, 시험 직전에 한 번 본다.

| 문제에 이런 말이 나오면 | 정답 방향 |
|---|---|
| 온프레미스 앱이 NFS·SMB로 쓰고 데이터는 S3에, 로컬 캐시 | S3 File Gateway |
| 온프레미스 iSCSI 볼륨을 AWS에 백업, EBS 스냅샷으로 복원 | Volume Gateway |
| 전체 데이터는 로컬에 두고 AWS로 비동기 백업 | Volume Gateway 저장 볼륨 |
| 물리 테이프 백업 대체, 백업 소프트웨어는 그대로 | Tape Gateway |
| Windows 공유 폴더, SMB, Active Directory | FSx for Windows File Server |
| HPC·머신러닝용 초고속 병렬 파일 시스템, S3 연동 | FSx for Lustre |
| 단기 처리용 임시 Lustre, 비용 최소 | 스크래치 파일 시스템 |
| NFS·SMB·iSCSI 동시 지원, NetApp 이전 | FSx for NetApp ONTAP |
| ZFS 파일 서버 이전 | FSx for OpenZFS |
| 리눅스 서버 여러 대의 공유 파일 시스템 | EFS (3장) |
| 거래처의 SFTP 업로드를 그대로 받아 S3에 | Transfer Family |
| 온프레미스 NAS를 S3·EFS·FSx로 이전, 주기적 동기화 | DataSync |
| EFS에서 다른 리전의 EFS로 복사 | DataSync (에이전트 없이) |
| 수십 TB 이상, 네트워크로는 몇 주 이상, 대역폭 부족 | Snowball Edge |
| 인터넷이 없는 현장에서 데이터 수집·처리 | Snowball Edge (엣지 컴퓨팅) |
| 여러 서비스의 백업을 중앙에서 정책으로 | AWS Backup |
| 누구도 지울 수 없는 백업 | AWS Backup Vault Lock |
| 온프레미스와 AWS 사이 일정한 대역폭의 전용 연결 | Direct Connect (개통에 시간이 걸린다) |

> 💡 **정리**: 데이터 전송 문제는 프로토콜 단어(NFS·SMB·iSCSI·테이프·SFTP)와 조건 단어(계속 쓴다·옮긴다·너무 크다)만 찾으면 답이 정해진다.
