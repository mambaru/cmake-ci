#!/bin/bash
# Тест иерархии субмодулей, повторяющей demod.
# Копирует tests/projects во временный каталог, в каждом проекте снизу вверх
# добавляет cmake-ci как субмодуль, вызывает upgrade.sh и make <цель>, после чего
# запускает собранный myapp. Временная копия удаляется на выходе.
# Цель make передаётся первым аргументом, по умолчанию paranoid-tests.

set -euo pipefail

MAKE_GOAL="${1:-paranoid-tests}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CMAKE_CI="$(cd "$SCRIPT_DIR/.." && pwd)"
TEST_SRC="$SCRIPT_DIR/projects"

if [ ! -d "$TEST_SRC" ]; then
  echo "ERROR: $TEST_SRC not found" >&2
  exit 1
fi

WORK=$(mktemp -d -t wci-hierarchy-XXXXXX)
trap 'rm -rf "$WORK"' EXIT

echo "CMAKE_CI=$CMAKE_CI"
echo "WORK=$WORK"
echo "MAKE_GOAL=$MAKE_GOAL"

cp -r "$TEST_SRC/." "$WORK/"

export WCI_TEST_ROOT="$WORK"
export GIT_AUTHOR_NAME=wci-test
export GIT_AUTHOR_EMAIL=wci-test@localhost
export GIT_COMMITTER_NAME=wci-test
export GIT_COMMITTER_EMAIL=wci-test@localhost
# Разрешить git submodule add с локальными путями
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=protocol.file.allow
export GIT_CONFIG_VALUE_0=always

ORDER=(libbase libjson liblog libbuf libmsg libstat libflow libcore libsvc libio librpc libpack libroot myapp)

# Фаза 1: git init и первый коммит для каждого проекта
for name in "${ORDER[@]}"; do
  pushd "$WORK/$name" >/dev/null
    git init -q
    git add .
    git commit -qm "initial $name"
  popd >/dev/null
done

# Фаза 2: снизу вверх подключение cmake-ci, upgrade и сборка
for name in "${ORDER[@]}"; do
  echo
  echo "=========================================="
  echo "=== $name"
  echo "=========================================="
  pushd "$WORK/$name" >/dev/null
    git submodule add "$CMAKE_CI" external/cmake-ci
    git commit -qm "add cmake-ci"
    ./external/cmake-ci/scripts/upgrade.sh auto
    make "$MAKE_GOAL"
  popd >/dev/null
done

echo
echo "=== running myapp"
"$WORK/myapp/build/bin/myapp"

echo
echo "OK"
