#!/bin/sh
# diff 기반 영향 테스트 선택기
# 사용법: scripts/select-tests.sh <기준 브랜치>   (예: origin/main → merge-base 이후 변경만 비교)
#         scripts/select-tests.sh --cached        (pre-commit: 스테이징된 내용 기준)
# 출력:   (빈 값)          → 전체 테스트 (판단이 애매할 때)
#         -x test          → 테스트 생략 (코드 변경 없음)
#         --tests A ...    → 선택된 테스트만
set -e

if [ "$1" = "--cached" ]; then
  changed=$(git diff --cached --name-only)
else
  changed=$(git diff --name-only "$1...HEAD")
fi

# src/test/java/a/b/FooTest.java → a.b.FooTest
to_class() {
  echo "${1#src/test/java/}" | sed 's#\.java$##; s#/#.#g'
}

args=""
for f in $changed; do
  case "$f" in
    # 안전장치: 빌드 설정·리소스 변경은 어디에 영향이 갈지 모르므로 전체 실행
    build.gradle | settings.gradle | gradlew | gradle/* | src/main/resources/* | src/test/resources/*)
      exit 0 ;;
    # main 코드 → 같은 이름의 FooTest / FooTests, 짝이 되는 테스트가 없으면 전체 실행
    src/main/java/*.java)
      base=${f#src/main/java/}
      base=${base%.java}
      found=""
      for t in "src/test/java/${base}Test.java" "src/test/java/${base}Tests.java"; do
        if [ -f "$t" ]; then args="$args --tests $(to_class "$t")"; found=1; fi
      done
      if [ -z "$found" ] && [ -f "$f" ]; then exit 0; fi ;;
    # 테스트 코드 자체가 바뀐 경우
    src/test/java/*Test.java | src/test/java/*Tests.java)
      if [ -f "$f" ]; then args="$args --tests $(to_class "$f")"; fi ;;
    # 테스트 공통 코드(fixture 등)나 그 밖의 src 변경 → 전체 실행
    src/*)
      exit 0 ;;
  esac
done

if [ -z "$args" ]; then
  echo "-x test"
else
  echo "$args"
fi
