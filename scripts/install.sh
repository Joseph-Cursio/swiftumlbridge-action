#!/usr/bin/env bash
set -euo pipefail

: "${SWIFTUMLBRIDGE_VERSION:?must be set (e.g. v1.0.0)}"

CACHE_DIR="${HOME}/.cache/swiftumlbridge/${SWIFTUMLBRIDGE_VERSION}"
BIN="${CACHE_DIR}/swiftumlbridge"

# SVG output loads its layout engine from this bundle, which must sit beside the executable.
BUNDLE_NAME="SwiftUMLBridge_SwiftUMLBridgeFramework.bundle"

# These releases predate the bundled layout engine, so their build produces no bundle.
case "${SWIFTUMLBRIDGE_VERSION}" in
  v0.1.0 | v0.2.0) NEEDS_BUNDLE=false ;;
  *) NEEDS_BUNDLE=true ;;
esac

is_installed() {
  [[ -x "${BIN}" ]] || return 1
  [[ "${NEEDS_BUNDLE}" == false || -d "${CACHE_DIR}/${BUNDLE_NAME}" ]]
}

if is_installed; then
  echo "swiftumlbridge ${SWIFTUMLBRIDGE_VERSION} restored from cache: ${BIN}"
else
  echo "Building swiftumlbridge ${SWIFTUMLBRIDGE_VERSION} from source..."
  WORK="$(mktemp -d)"
  # Filled beside CACHE_DIR and renamed at the end, so a failed step leaves no half-filled CACHE_DIR.
  STAGING="${CACHE_DIR}.partial.$$"
  trap 'rm -rf "${WORK}" "${STAGING}"' EXIT

  git clone \
    --depth 1 \
    --branch "${SWIFTUMLBRIDGE_VERSION}" \
    https://github.com/Joseph-Cursio/SwiftUMLStudio.git \
    "${WORK}/source"

  pushd "${WORK}/source/SwiftUMLBridge" >/dev/null
  swift build --configuration release --product swiftumlbridge
  mkdir -p "${STAGING}"
  cp ".build/release/swiftumlbridge" "${STAGING}/"
  if [[ "${NEEDS_BUNDLE}" == true ]]; then
    cp -R ".build/release/${BUNDLE_NAME}" "${STAGING}/"
  fi
  popd >/dev/null

  rm -rf "${CACHE_DIR}"
  mv "${STAGING}" "${CACHE_DIR}"
fi

if [[ -n "${GITHUB_PATH:-}" ]]; then
  echo "${CACHE_DIR}" >> "${GITHUB_PATH}"
fi

"${BIN}" --version
