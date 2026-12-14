#!/bin/bash
# 採点。合格なら /logs/verifier/reward.txt に 1、不合格なら 0 を書く。
set -uo pipefail
mkdir -p /logs/verifier
cd /app
cp /tests/test_hidden.py /app/test_hidden.py
if python -m unittest test_hidden -v; then
  echo 1 > /logs/verifier/reward.txt
else
  echo 0 > /logs/verifier/reward.txt
fi
