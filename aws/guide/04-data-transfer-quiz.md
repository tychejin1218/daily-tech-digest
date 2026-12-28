4장 데이터 전송·하이브리드 연습 문제. [4장 교재](04-data-transfer.md)를 읽은 뒤 푼다. 문제에서 프로토콜 단어(NFS·SMB·iSCSI·테이프·SFTP)와 조건 키워드(운영 부담이 가장 적은, 가장 비용 효율적인, 가장 빠른)에 표시하며 읽는다. 목표는 10문제 중 8문제 이상.

### Q1. 온프레미스 앱이 NFS로 쓰는 파일을 S3에 저장하려면?

회사 전산실의 파일 서버 용량이 부족하다. 온프레미스 애플리케이션은 NFS로 파일을 읽고 쓰며 코드를 수정할 수 없다. 파일은 S3에 객체로 저장해 수명 주기 정책을 적용하고 싶고, 최근에 쓴 파일은 온프레미스에서 빠르게 읽혀야 한다. 가장 알맞은 방법은?

- A. Amazon S3 File Gateway를 온프레미스에 배포한다
- B. Tape Gateway를 온프레미스에 배포한다
- C. AWS Transfer Family SFTP 서버를 만든다
- D. 애플리케이션이 S3 API를 직접 호출하게 한다

<details><summary>정답 보기</summary>

정답: A — S3 File Gateway는 NFS·SMB 파일 공유를 제공하면서 파일을 S3 객체로 저장하고, 최근 데이터를 로컬에 캐시한다. B는 테이프 백업용이다. C는 SFTP 프로토콜이라 NFS를 쓰는 앱을 수정해야 한다. D는 코드를 수정할 수 없다는 조건에 어긋난다.

</details>

> 💡 **핵심**: 온프레미스 NFS·SMB + S3 저장 + 로컬 캐시 = S3 File Gateway.

---

### Q2. 물리 테이프 백업을 없애되 백업 소프트웨어는 그대로 쓰려면?

회사가 물리 테이프 라이브러리로 야간 백업을 해 왔다. 테이프 장비 유지 비용을 없애고 싶지만, 현재 쓰는 백업 소프트웨어와 백업 절차는 바꾸고 싶지 않다. 백업 데이터는 저렴하게 장기 보관해야 한다. 가장 알맞은 방법은?

- A. AWS DataSync로 매일 S3에 복사한다
- B. Tape Gateway를 배포해 가상 테이프 라이브러리로 연결하고, 가상 테이프를 S3 Glacier 계열에 보관한다
- C. Volume Gateway 캐시 볼륨을 쓴다
- D. Snowball Edge를 매주 주문한다

<details><summary>정답 보기</summary>

정답: B — Tape Gateway는 백업 소프트웨어에 가상 테이프 라이브러리(VTL)로 보이므로 절차를 바꾸지 않고, 테이프를 Glacier Flexible Retrieval·Deep Archive에 싸게 보관한다. A는 백업 소프트웨어의 테이프 절차를 대체하지 못한다. C는 블록 볼륨용이다. D는 반복 백업에 맞지 않는 일회성 운송 수단이다.

</details>

> 💡 **핵심**: 테이프 대체 + 기존 백업 소프트웨어 유지 = Tape Gateway.

---

### Q3. Windows 앱이 쓰는 SMB 공유 폴더를 AWS로 옮기려면?

회사가 Windows 기반 업무 시스템을 AWS로 옮긴다. 이 시스템은 SMB 공유 폴더를 쓰고, 폴더 권한은 회사 Active Directory의 사용자·그룹으로 관리된다. 파일 서버는 AZ 장애에도 계속 동작해야 한다. 운영 부담이 가장 적은 방법은?

- A. Amazon EFS 파일 시스템을 만든다
- B. EC2 Windows 인스턴스 두 대에 파일 서버를 직접 구성한다
- C. Amazon FSx for Windows File Server를 다중 AZ로 배포하고 Active Directory에 연결한다
- D. Amazon FSx for Lustre를 쓴다

<details><summary>정답 보기</summary>

정답: C — FSx for Windows File Server는 SMB와 Active Directory 연동을 기본 지원하는 관리형 서비스이고, 다중 AZ 배포로 자동 장애 조치를 한다. A의 EFS는 NFS(리눅스)용이다. B도 가능하지만 설치·패치·이중화를 직접 운영해야 한다. D는 HPC용 리눅스 파일 시스템이다.

</details>

> 💡 **핵심**: Windows + SMB + Active Directory = FSx for Windows File Server.

---

### Q4. S3의 대량 데이터를 HPC 클러스터가 고속 처리하려면?

연구소가 S3에 저장된 수백 TB의 유전체 데이터를 EC2 수백 대의 HPC 클러스터로 분석한다. 계산 노드들은 데이터를 POSIX 파일 시스템으로 병렬 접근해야 하고, 지연이 매우 낮아야 한다. 분석 결과는 다시 S3에 저장한다. 가장 알맞은 스토리지는?

- A. Amazon EFS
- B. Amazon FSx for Lustre를 S3 버킷과 연결한다
- C. Amazon FSx for Windows File Server
- D. 노드마다 EBS gp3 볼륨에 데이터를 복사한다

<details><summary>정답 보기</summary>

정답: B — FSx for Lustre는 HPC용 병렬 파일 시스템이고 S3 버킷과 연결해 객체를 파일로 읽고 결과를 S3로 내보낼 수 있다. A는 공유는 되지만 HPC 수준의 병렬 성능과 S3 연동에 맞춘 서비스가 아니다. C는 Windows 공유용이다. D는 수백 대에 수백 TB를 각각 복사해야 해서 비용과 시간이 과도하다.

</details>

> 💡 **핵심**: HPC + 병렬 파일 시스템 + S3 연동 = FSx for Lustre.

---

### Q5. 리눅스와 Windows가 같은 데이터를 NFS와 SMB로 쓰려면?

회사가 온프레미스 NetApp 스토리지를 AWS로 옮긴다. 리눅스 서버는 NFS로, Windows 서버는 SMB로 **같은 데이터**에 접근해야 하고, 기존에 쓰던 스냅샷·복제 기능도 유지하고 싶다. 가장 알맞은 서비스는?

- A. Amazon EFS
- B. Amazon FSx for Windows File Server
- C. Amazon FSx for NetApp ONTAP
- D. Amazon S3

<details><summary>정답 보기</summary>

정답: C — FSx for NetApp ONTAP은 NFS·SMB·iSCSI를 동시에 지원하고 ONTAP의 스냅샷·복제 기능을 그대로 쓴다. A는 NFS만, B는 SMB만 지원한다. D는 객체 스토리지라 NFS·SMB로 직접 마운트하는 파일 시스템이 아니다.

</details>

> 💡 **핵심**: 멀티 프로토콜(NFS+SMB) 또는 NetApp = FSx for NetApp ONTAP.

---

### Q6. 거래처의 SFTP 업로드 방식을 유지하면서 서버를 없애려면?

회사는 거래처 200곳에서 매일 정산 파일을 SFTP로 받는다. 지금은 EC2에 SFTP 서버를 직접 운영하며 받은 파일을 스크립트로 S3에 옮긴다. 거래처의 전송 방식은 바꿀 수 없고, 서버 운영 부담을 없애고 싶다. 운영 부담이 가장 적은 방법은?

- A. AWS Transfer Family로 SFTP 엔드포인트를 만들고 저장소를 S3로 지정한다
- B. 거래처마다 IAM 사용자를 만들어 S3에 직접 올리게 한다
- C. AWS DataSync 에이전트를 거래처마다 설치한다
- D. EC2 SFTP 서버를 Auto Scaling 그룹으로 늘린다

<details><summary>정답 보기</summary>

정답: A — Transfer Family는 관리형 SFTP 서버라 거래처는 접속 주소만 바꾸면 되고, 파일은 S3에 바로 저장된다. B는 거래처의 전송 방식을 바꿔야 하고 장기 자격 증명을 나눠 주게 된다. C는 거래처 환경에 에이전트를 설치해야 해서 현실적이지 않다. D는 서버 운영 부담이 그대로다.

</details>

> 💡 **핵심**: 기존 SFTP 유지 + 관리형 + S3 저장 = Transfer Family.

---

### Q7. 온프레미스 NAS 파일을 EFS로 옮기고 매일 동기화하려면?

회사가 온프레미스 NFS 서버의 파일 50TB를 Amazon EFS로 옮긴다. 회사와 AWS는 1Gbps Direct Connect로 연결돼 있다. 전환 전까지 2주 동안 매일 밤 변경분을 반영해야 하고, 파일 권한과 타임스탬프가 유지돼야 하며, 업무 시간에는 회선을 많이 쓰면 안 된다. 운영 부담이 가장 적은 방법은?

- A. Snowball Edge를 주문해 데이터를 담아 보낸다
- B. 온프레미스에 DataSync 에이전트를 설치하고, 일정과 대역폭 제한을 건 DataSync 작업을 만든다
- C. EC2에 `rsync` 스크립트와 cron을 직접 구성한다
- D. S3 File Gateway를 배포한다

<details><summary>정답 보기</summary>

정답: B — DataSync는 NFS에서 EFS로 메타데이터를 보존하며 옮기고, 일정 실행·증분 전송·대역폭 제한·무결성 검증을 기본 제공한다. A는 회선이 충분한데 굳이 오프라인으로 보내는 것이고 매일 변경분 반영이 안 된다. C는 동작하지만 스크립트·검증·재시도를 직접 만들어 운영해야 한다. D는 목적지가 S3이고 마이그레이션 도구가 아니다.

</details>

> 💡 **핵심**: 온프레미스 파일 → EFS·FSx·S3, 일정에 따른 증분 복사 = DataSync.

---

### Q8. 느린 회선으로는 몇 달 걸리는 데이터를 옮기려면?

지방 연구소에 영상 데이터 120TB가 있다. 연구소의 인터넷 회선은 100Mbps이고 다른 업무와 함께 쓴다. 3주 안에 데이터를 S3로 옮겨야 한다. 가장 알맞은 방법은?

- A. 인터넷으로 AWS DataSync를 실행한다
- B. S3 Transfer Acceleration을 켜고 업로드한다
- C. AWS Direct Connect 전용 회선을 새로 신청해 전송한다
- D. Snowball Edge 기기에 데이터를 담아 AWS로 보낸다

<details><summary>정답 보기</summary>

정답: D — 100Mbps 회선을 전부 써도 120TB를 보내는 데 100일 이상 걸린다. 기기에 담아 운송하는 Snowball Edge만 기한을 맞출 수 있다. A와 B는 결국 같은 회선 대역폭에 묶여 기한 안에 끝나지 않는다. C는 회선 개통 자체에 몇 주 이상 걸려 기한을 맞추기 어렵다.

</details>

> 💡 **핵심**: 대용량 + 느린 회선 + 기한 촉박 = Snowball Edge로 물리 운송.

---

### Q9. 여러 서비스의 백업을 한곳에서 정책으로 관리하려면?

회사가 EC2, RDS, DynamoDB, EFS를 쓴다. 감사팀은 모든 데이터가 매일 백업되고 35일간 보관되며, 사본이 다른 리전에도 있다는 것을 한곳에서 확인하고 싶어 한다. 운영 부담이 가장 적은 방법은?

- A. 서비스마다 백업 기능을 각각 설정하고 Lambda로 다른 리전에 복사한다
- B. AWS Backup에서 백업 계획을 만들고 태그로 리소스를 지정하며, 교차 리전 복사를 설정한다
- C. Data Lifecycle Manager 정책을 만든다
- D. 모든 데이터를 매일 S3로 내보내는 스크립트를 만든다

<details><summary>정답 보기</summary>

정답: B — AWS Backup은 여러 서비스의 백업 일정·보관·교차 리전 복사를 하나의 백업 계획으로 관리하고 결과를 한곳에서 보여 준다. A와 D는 동작하더라도 서비스별 설정과 코드를 직접 운영해야 한다. C의 DLM은 EBS 스냅샷과 AMI만 다룬다.

</details>

> 💡 **핵심**: 여러 서비스 백업의 중앙 관리 = AWS Backup.

---

### Q10. 전체 데이터는 온프레미스에 두고 AWS로 백업만 하려면?

온프레미스 애플리케이션 서버가 iSCSI 블록 볼륨을 쓴다. 애플리케이션은 **전체 데이터**에 지연 없이 접근해야 하므로 데이터 원본은 온프레미스에 있어야 한다. 재해에 대비해 볼륨을 AWS에 주기적으로 백업하고, 필요하면 EBS 볼륨으로 복원하고 싶다. 가장 알맞은 방법은?

- A. Volume Gateway 저장 볼륨(Stored)
- B. Volume Gateway 캐시 볼륨(Cached)
- C. S3 File Gateway
- D. Amazon FSx for OpenZFS

<details><summary>정답 보기</summary>

정답: A — 저장 볼륨은 전체 데이터를 온프레미스에 두고 AWS로 비동기 백업하며, 백업은 EBS 스냅샷이라 EBS 볼륨으로 복원할 수 있다. B는 원본이 S3에 있고 자주 쓰는 데이터만 로컬에 캐시하므로 전체 데이터 저지연 조건에 맞지 않는다. C는 파일(NFS·SMB)용이고, D는 AWS 안의 NFS 파일 시스템이다.

</details>

> 💡 **핵심**: iSCSI + 원본은 로컬 + AWS는 백업 = Volume Gateway 저장 볼륨.
