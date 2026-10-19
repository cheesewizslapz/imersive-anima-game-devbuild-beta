#!/bin/bash
# Runs the life-systems tests headless (Claude, Oct 11, 2026).
# usage: life/tests/run_tests.sh <godot binary> <project folder> [results file]
# 1) imports the project once (so class names and models are known), 2) runs the suite with --debug so
# GDScript warnings are caught too, 3) prints the LIFE lines and exits 0 when everything passed.
G="${1:-godot}"
P="${2:-.}"
OUT="${3:-life_test_results.txt}"
"$G" --headless --path "$P" --import >/dev/null 2>&1
"$G" --headless --debug --path "$P" --script res://life/tests/run_tests.gd </dev/null >"$OUT" 2>&1
STATUS=$?
grep "^LIFE" "$OUT"
grep -q "RESULT PASS" "$OUT" && [ $STATUS -eq 0 ] && exit 0
exit 1
