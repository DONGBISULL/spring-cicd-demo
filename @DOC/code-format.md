# 코드 포맷 설정 (Palantir Java Format)

## 1. Gradle Spotless 설정

`build.gradle`

```groovy
plugins {
    id 'com.diffplug.spotless' version '7.0.2'
}

spotless {
    java {
        palantirJavaFormat()
    }
}
```

| 명령                      | 설명                               |
|---------------------------|------------------------------------|
| `./gradlew spotlessCheck` | 포맷 위반 검사 (위반 시 빌드 실패) |
| `./gradlew spotlessApply` | 포맷 자동 적용 (import 정리 포함)  |

## 2. IntelliJ 플러그인

- Settings → Plugins → `palantir-java-format` 설치 후 **IDE 재시작 필요**
- 활성화: Settings → Other Settings → palantir-java-format (`.idea/palantir-java-format.xml`을 직접 고치면 IDE가 덮어쓸 수 있으니 설정 화면에서
  변경)
- `⌥⌘L`(Reformat Code) 시에만 적용됨. 저장 시 자동 적용은 Settings → Tools → Actions on Save에서 설정

IntelliJ에서 맞추려면 Settings → Editor → Code Style → Java → Imports:

- Class count / Names count to use import with `*` → `999`
- Import Layout → `import static all other imports`, 빈 줄, `import all other imports` 만 남기기

## 3. 커밋 전 자동 포맷 (git pre-commit 훅)

커밋 직전에 Spotless로 포맷을 적용하는 훅. 훅 위치(`.githooks`), `core.hooksPath` 설정, 다른 훅 종류는 [git-hooks.md](git-hooks.md) 참고.

`.githooks/pre-commit`

```sh
#!/bin/sh
# 커밋 전에 spotlessApply로 포맷하고, 스테이징된 Java 파일을 다시 add
files=$(git diff --cached --name-only --diff-filter=ACMR -- '*.java')
[ -z "$files" ] && exit 0

./gradlew spotlessApply -q || exit 1
echo "$files" | xargs git add
```

### 동작 / 주의사항

- 스테이징된 `.java` 파일이 없으면 Gradle을 실행하지 않음
- `spotlessApply`는 프로젝트 전체를 포맷하므로, 스테이징 안 한 파일도 작업 폴더에서 포맷됨 (커밋에는 미포함)
- 파일 일부만 스테이징 (`git add -p`)한 경우 파일 전체가 다시 add됨
- 훅을 건너뛰거나 설정하지 않은 경우를 대비해 CI의 `spotlessCheck`가 최종 안전장치

### IntelliJ로 커밋할 때

- IntelliJ도 내부적으로 git으로 커밋하므로 훅이 그대로 실행됨
- 커밋 창 (`⌘K`) → 톱니바퀴 (Commit Options) → **Run Git hooks** 체크 확인 (기본 켜짐)
- 커밋 창의 "Reformat code" / "Optimize imports" 옵션은 IntelliJ 설정 기준이라 Spotless와 결과가 다를 수 있음
