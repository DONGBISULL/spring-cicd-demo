# spring-cicd-demo

## Harbor kubernetes Helm 으로 설치

## Harbor 설치

```bash

kubectl cluster-info

# Helm 버전 확인
helm version

```

### Harbor

- 컨테이너 이미지/관리

핵심 기능
• 이미지 저장소(Registry): OCI 이미지/차트 저장, 태깅, 버전 관리
• 보안/취약점 스캔: Trivy 등 스캐너 연동, CVE 보고서/정책(차단) 지원

### Helm

- 쿠버네티스 패키지 매니저

핵심 기능

1. 배포 자동화
   여러 구성 ( Deployment, Service, PVC, Ingress )을 하나의 chart 로 묶고 helm install 한 번에 배포 가능하도록 함
2. 템플릿화
   values.yaml 변수만 바꾸면 환경별 차이를 쉽게 적용
3. 버전 관리 & 업그레이드/롤백
   helm upgrade → 새 버전으로 교체
