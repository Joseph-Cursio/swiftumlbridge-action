#!/usr/bin/env bash
set -euo pipefail

: "${SWIFTUMLBRIDGE_VERSION:?must be set (e.g. v1.0.0)}"

CACHE_DIR="${HOME}/.cache/swiftumlbridge/${SWIFTUMLBRIDGE_VERSION}"
BIN="${CACHE_DIR}/swiftumlbridge"

if [[ -x "${BIN}" ]]; then
  echo "swiftumlbridge ${SWIFTUMLBRIDGE_VERSION} restored from cache: ${BIN}"
else
  echo "Building swiftumlbridge ${SWIFTUMLBRIDGE_VERSION} from source..."
  mkdir -p "${CACHE_DIR}"
  WORK="$(mktemp -d)"
  trap 'rm -rf "${WORK}"' EXIT

  git clone \
    --depth 1 \
    --branch "${SWIFTUMLBRIDGE_VERSION}" \
    https://github.com/Joseph-Cursio/SwiftUMLStudio.git \
    "${WORK}/source"

  pushd "${WORK}/source/SwiftUMLBridge" >/dev/null
  swift build --configuration release --product swiftumlbridge
  cp ".build/release/swiftumlbridge" "${BIN}"
  popd >/dev/null
fi

if [[ -n "${GITHUB_PATH:-}" ]]; then
  echo "${CACHE_DIR}" >> "${GITHUB_PATH}"
fi

"${BIN}" --version
