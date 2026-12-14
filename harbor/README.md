- Harbor 공식 Helm 저장소 추가

```shell
helm repo add harbor https://helm.goharbor.io
```

- 최신 공식 저장소

```shell
helm repo update
```

- 특정 레포 삭제

```shell
helm repo remove harbor
```

- 네임스페이스 생성

```shell
kubectl create namespace harbor
```

- 관리자 비밀번호 Secret 생성 (values.yaml 의 existingSecretAdminPassword 가 참조)

```shell
kubectl create secret generic harbor-admin-secret -n harbor --from-literal=password='<비밀번호>'
```

- Harbor 설치 (values-local.yaml 은 git 에서 제외된 로컬 전용 설정, 없으면 생략)

```shell
helm install harbor harbor/harbor -n harbor -f values.yaml -f values-local.yaml
```

- 설치 상태 확인

```shell
kubectl get pods -n harbor
```
