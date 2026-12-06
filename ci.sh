#!/usr/bin/env bash
set -euo pipefail

lint_code() {
  shellcheck ci.sh
}

test_unit() {
  rm -f laporan-test.xml
  [[ -d .venv ]] || python3 -m venv .venv || return 1
  .venv/bin/pip install -q -r requirements.txt -r requirements-dev.txt || return 1
  .venv/bin/python -m pytest -q --junitxml=laporan-test.xml tests || return 1
}

build_image() {
  docker build -t "sentra:$(git rev-parse --short HEAD)" .
}

smoke_test() {
  local img
  img="sentra:$(git rev-parse --short HEAD)"
  docker rm -f sentra-smoke >/dev/null 2>&1 || true
  docker run -d --name sentra-smoke -p 18080:5000 "$img" >/dev/null
  sleep 3
  curl -fsS http://localhost:18080/health >/dev/null
  docker rm -f sentra-smoke >/dev/null
}

for cmd in "$@"; do
  case "$cmd" in
    lint) lint_code ;;
    test) test_unit ;;
    build) build_image ;;
    smoke) smoke_test ;;
    *) echo "Perintah tidak dikenal: $cmd" >&2; exit 1 ;;
  esac
done
