#!/usr/bin/env bash
# Pipeline CI Lokal - Aplikasi Sentra (Minggu 09)
set -euo pipefail

IMAGE_NAME="sentra"
IMAGE_TAG="${IMAGE_TAG:-$(git rev-parse --short HEAD 2>/dev/null || echo dev)}"
SMOKE_PORT=28080
CONTAINER_NAME="sentra-smoke-$$"
PYTHON_BIN=".venv/bin/python"
[ -x "$PYTHON_BIN" ] || PYTHON_BIN="python3"

# Array penampung rekapitulasi hasil stage
STAGES=()
STATUSES=()
DURATIONS=()

cleanup() {
  docker rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

stage_lint() {
  echo "==> [STAGE 1] LINT (shellcheck)"
  mapfile -t sh_files < <(find . -maxdepth 2 -name '*.sh' ! -path './.venv/*')
  if [ "${#sh_files[@]}" -gt 0 ]; then
    shellcheck -x "${sh_files[@]}"
  fi
}

stage_test() {
  echo "==> [STAGE 2] TEST (pytest)"
  "$PYTHON_BIN" -m pytest -q tests
}

stage_build() {
  echo "==> [STAGE 3] BUILD (docker build -> ${IMAGE_NAME}:${IMAGE_TAG})"
  docker build -q -t "${IMAGE_NAME}:${IMAGE_TAG}" . >/dev/null
}

stage_smoke() {
  echo "==> [STAGE 4] SMOKE TEST (container & /health)"
  docker rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true
  docker run -d --name "$CONTAINER_NAME" -p "${SMOKE_PORT}:5000" "${IMAGE_NAME}:${IMAGE_TAG}" >/dev/null

  for _ in $(seq 1 15); do
    if curl -fsS "http://127.0.0.1:${SMOKE_PORT}/health" >/dev/null 2>&1; then
      echo "Endpoint /health merespons HTTP 200 OK"
      return 0
    fi
    sleep 1
  done

  echo "ERROR: Smoke test gagal dalam 15 detik" >&2
  docker logs "$CONTAINER_NAME" || true
  return 1
}

run_stage() {
  local name="$1"
  local t0 t1 dur
  t0=$(date +%s)

  case "$name" in
    lint)  stage_lint ;;
    test)  stage_test ;;
    build) stage_build ;;
    smoke) stage_smoke ;;
    *)
      echo "Stage tidak dikenal: $name" >&2
      exit 64
      ;;
  esac

  t1=$(date +%s)
  dur=$((t1 - t0))
  STAGES+=("$name")
  STATUSES+=("LULUS")
  DURATIONS+=("${dur}s")
}

TARGET_STAGES=("$@")
if [ "${#TARGET_STAGES[@]}" -eq 0 ]; then
  TARGET_STAGES=(lint test build smoke)
fi

TOTAL_START=$(date +%s)
for s in "${TARGET_STAGES[@]}"; do
  run_stage "$s"
done
TOTAL_END=$(date +%s)

echo ""
echo "=========================================="
printf "%-12s | %-10s | %-8s\n" "STAGE" "STATUS" "DURASI"
echo "------------------------------------------"
for i in "${!STAGES[@]}"; do
  printf "%-12s | %-10s | %-8s\n" "${STAGES[$i]}" "${STATUSES[$i]}" "${DURATIONS[$i]}"
done
echo "=========================================="
echo "TOTAL WAKTU PIPELINE: $((TOTAL_END - TOTAL_START)) detik (LULUS)"
