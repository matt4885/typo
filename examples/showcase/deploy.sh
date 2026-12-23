#!/usr/bin/env bash
# Shell syntax showcase: release build & health-check script
set -euo pipefail

APP_NAME="${APP_NAME:-typo}"
OUT_DIR="${OUT_DIR:-./dist}"
TARGETS=("linux-x86_64" "macos-arm64")

log() {
    printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"
}

build_release() {
    local target="$1"
    log "Building ${APP_NAME} for ${target}..."
    mkdir -p "${OUT_DIR}/${target}"
    blood check && blood test
    blood build "${APP_NAME}.main" -o "${OUT_DIR}/${target}/${APP_NAME}"
}

for target in "${TARGETS[@]}"; do
    if [[ -n "${DRY_RUN:-}" ]]; then
        log "DRY_RUN: skipping ${target}"
        continue
    fi
    build_release "${target}"
done

log "All artifacts ready in ${OUT_DIR}"
