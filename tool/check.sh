#!/bin/bash
# Runs analysis and tests, saving output to check.log so Claude can read it.
cd "$(dirname "$0")/.."
{
  echo "== $(date) =="
  flutter --version 2>&1 | head -1
  echo "== pub get =="; flutter pub get 2>&1 | tail -5
  echo "== format =="; dart format --line-length 120 lib test 2>&1 | tail -1
  echo "== analyze =="; flutter analyze 2>&1
  echo "== test ==";    flutter test 2>&1
} > check.log 2>&1
tail -3 check.log
echo "Saved to check.log"
