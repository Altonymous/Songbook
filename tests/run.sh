#!/bin/sh
set -e
cd "$(dirname "$0")/.."
for file in *.lua tests/*.lua; do luajit -bl "$file" > /dev/null; done
for test in tests/test_*.lua tests/smoke.lua; do luajit "$test"; done
