# 인프라 저장소

AWS2팀 구름너머 우주로의 최종 프로젝트 인프라 코드다. 티켓 예매 사이트를 AWS에 두고 Azure로 재해 복구한다. 앱 코드는 다른 저장소에 있다.

## 폴더

```
aws/     AWS 자원
azure/   Azure 자원
modules/ 여러 곳에서 같이 쓰는 코드
```

`aws`와 `azure` 아래는 같은 다섯 계층이다. 폴더 하나가 Terraform 상태 하나다.

| 폴더 | 내용 |
|---|---|
| 00-iam | 계정, 역할, 권한 |
| 10-network | 기본 네트워크, 클라우드 간 연결 |
| 20-data | 데이터베이스, 캐시, 백업 |
| 30-compute | 앱 실행 환경, 접속 입구 |
| 40-observability | 모니터링 |

AWS에는 다른 클라우드나 앱 배포가 먼저 있어야 적용할 수 있는 계층이 네 개 더 있다. 앞의 다섯 계층과 상태를 나눠 두어, 준비가 안 된 동안에는 적용하지 않고 둘 수 있다.

| 폴더 | 내용 | 먼저 있어야 하는 것 |
|---|---|---|
| aws/35-platform | 클러스터 안에 설치하는 것: AWS Load Balancer Controller (Helm) | 30-compute, 실행하는 사람이 클러스터 관리자일 것 |
| aws/15-vpn | Site-to-Site VPN, Azure로 가는 경로, 터널 경보 | Azure VPN Gateway의 공인 IP |
| aws/50-edge | Route 53, 인증서, CloudFront, WAF, 상태 확인, 장애 조치 레코드 | 도메인, 앱 배포(ALB), Azure Application Gateway의 공인 IP |
| aws/60-sync | 비밀 값·파일 동기화 Lambda (AWS → Azure) | 15-vpn, Azure Key Vault와 Storage |

AWS 적용 순서는 10-network, 00-iam, 20-data, 30-compute, 35-platform, 40-observability, 15-vpn, 50-edge, 60-sync다. 15-vpn은 10-network와 20-data의 출력을 읽으므로 번호와 달리 그 뒤에 적용한다.

다른 팀이 줘야 하는 값(IP, 도메인 등)은 코드에 적지 않고 변수로 받는다. 각 폴더의 `terraform.tfvars.example`을 `terraform.tfvars`로 복사해 채운다.

다른 계층이 만든 값은 그 계층의 `output`을 `terraform_remote_state`로 읽어서 쓴다. IP나 주소를 손으로 옮겨 적지 않는다.

## 작업 순서

1. 아침 회의 뒤에 `main`을 자기 브랜치로 가져온다.
   ```
   git fetch origin
   git merge origin/main
   ```
2. 자기 브랜치에서 작업한다.
3. `terraform plan`으로 무엇이 바뀌는지 본다.
4. `main`으로 PR을 올리고 plan 결과를 붙인다.
5. 짝이 1차 리뷰를 한다.
6. 팀장이 승인하고 병합한다.
7. 다시 1번으로 간다.

PR은 Jira 카드 하나가 끝날 때마다 올린다. 여러 작업을 한 PR에 모으지 않는다.

## 올리면 안 되는 것

- 비밀번호, 액세스 키, 토큰
- `*.tfvars` (예시는 `*.tfvars.example`로 올린다)
- `*.tfstate`
