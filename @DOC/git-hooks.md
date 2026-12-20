# Git 훅 설정

## 1. 훅 위치 (`.githooks`)

훅은 Git이 추적하는 `.githooks/`에 두고, Git이 이 폴더를 보도록 설정한다.

```sh
# clone 후 1회 실행 (로컬 git 설정이라 저장소에 저장되지 않음)
git config core.hooksPath .githooks
```

- 기본 훅 위치인 `.git/hooks`는 Git이 추적하지 않아 팀원과 공유되지 않으므로 `.githooks`로 옮김
- `.gitattributes`에 `/.githooks/* text eol=lf` 추가 (윈도우에서 CRLF로 바뀌면 훅 실행이 깨짐)
- 훅 파일은 `.githooks/<훅 이름>`으로 두고, 실행 권한이 있어야 함 (`chmod +x`)
- `core.hooksPath`를 설정하지 않은 사람에게는 훅이 동작하지 않음 (CI 검사가 최종 안전장치)

## 2. 훅이란

`git commit`, `git push` 같은 명령의 특정 시점에 Git이 자동으로 실행하는 스크립트.
스크립트가 0으로 끝나면 진행, 0이 아니면 커밋/push 취소.

## 3. 자주 쓰는 훅

`prepare-commit-msg`와 `pre-push`는 예시이며 이 저장소에는 아직 없다.

| 훅                   | 실행 시점                   | 흔한 용도                                 | `--no-verify`로 건너뛰기 |
|----------------------|-----------------------------|-------------------------------------------|--------------------------|
| `pre-commit`         | 커밋 메시지 작성 전         | 포맷 적용, 린트, 비밀키 검사              | 가능                     |
| `prepare-commit-msg` | 커밋 메시지 편집기가 뜨기 전 | 브랜치명의 이슈 번호를 메시지에 자동 삽입 | 불가 (항상 실행)         |
| `pre-push`           | push 직전                   | 테스트 실행, `main` 직접 push 차단        | 가능                     |

- 커밋마다 실행되는 `pre-commit`은 빨라야 하므로, 오래 걸리는 테스트는 `pre-push`나 CI로 미룬다
- 훅 건너뛰기: `git commit --no-verify`, `git push --no-verify`

### pre-commit

포맷을 적용하는 용도가 가장 흔하다 (이 저장소의 `.githooks/pre-commit`, [code-format.md](code-format.md) 3장 참고). 그 외 예시:

- 린트 실행 (`./gradlew checkstyleMain` 등)
- 비밀키·`.env` 같은 파일이 스테이징됐는지 검사
- 큰 파일(예: 10MB 이상) 커밋 차단

### prepare-commit-msg

`.githooks/prepare-commit-msg` 예시: 브랜치명이 `feature/ABC-123-login`이면 메시지 앞에 `[ABC-123]`을 붙인다.

```sh
#!/bin/sh
# $1: 커밋 메시지 파일, $2: 메시지 출처 (message, template, merge, squash, commit)
case "$2" in merge|squash|commit) exit 0 ;; esac   # merge, squash, --amend 등은 건드리지 않음

ticket=$(git branch --show-current | grep -oE '[A-Z]+-[0-9]+')
[ -z "$ticket" ] && exit 0

msg=$(cat "$1")
case "$msg" in "[$ticket]"*) exit 0 ;; esac        # 이미 붙어 있으면 중복 방지
printf '[%s] %s\n' "$ticket" "$msg" > "$1"
```

### pre-push

`.githooks/pre-push` 예시: `main`에 직접 push하는 것을 막고, push 전에 테스트를 돌린다.

```sh
#!/bin/sh
# 표준 입력으로 push할 브랜치 정보가 한 줄씩 들어옴: <local ref> <local sha> <remote ref> <remote sha>
while read local_ref local_sha remote_ref remote_sha; do
  if [ "$remote_ref" = "refs/heads/main" ]; then
    echo "main 브랜치에 직접 push할 수 없습니다. PR을 사용하세요."
    exit 1
  fi
done

./gradlew test -q || exit 1
```

- CI에서 이미 테스트를 돌린다면 로컬 push가 느려지는 것과 맞바꾸는 셈이므로, 빠른 검사만 넣는 경우도 많다
- `main` 보호는 GitHub 브랜치 보호 규칙으로도 할 수 있다 (훅은 `--no-verify`로 우회 가능하므로 서버 쪽 규칙이 확실함)
