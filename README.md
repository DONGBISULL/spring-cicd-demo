# spring-cicd-demo

GitHub Actions 로 Spring Boot 앱을 테스트 → 빌드 → Docker 이미지 push 하는 CI/CD 연습 프로젝트

## 파이프라인

```text
[개발자] git push (main)
    │
    ▼
[GitHub Actions]
  test-job ─▶ build-job ─▶ docker-job ─────────▶ deploy-job (예정)
  (테스트)     (jar 빌드)   (이미지 빌드, push)    (SSH로 EC2 접속)
                              │                      │
                              ▼                      ▼
                        [Docker Hub]  ◀── pull ── [EC2]
                        계정/spring-cicd-demo:<SHA>   docker compose pull
                                                     docker compose up -d
                                                         │
                                       사용자 ──▶ :80 ──▶ app 컨테이너 :8080
```

- PR 에서는 test / build / 이미지 빌드까지만 하고 push 는 하지 않음
- 이미지 태그: `<SHA>`, `latest`

## GitHub 레포 설정

Settings → Secrets and variables → Actions

| 종류 | 이름 | 값 |
| --- | --- | --- |
| Variable | `DOCKERHUB_USERNAME` | Docker Hub 계정명 |
| Secret | `DOCKERHUB_TOKEN` | Docker Hub Access Token |

## 로컬 개발 설정

clone 후 1회 실행 (커밋 전 자동 포맷 훅 활성화)

```sh
git config core.hooksPath .githooks
```

포맷 규칙과 pre-commit 훅 동작은 [DOC/code-format.md](@DOC/code-format.md), 훅 설정과 다른 훅 예시는 [DOC/git-hooks.md](@DOC/git-hooks.md) 참고

## 엔드포인트

- `GET /` : 인사 메시지
- `GET /health` : `{"status": "UP"}`
