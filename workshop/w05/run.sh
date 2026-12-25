#!/bin/bash
cd "$(dirname "$0")"; python -m pytest -q -p no:cacheprovider test_count.py 2>&1 | grep -E "passed|failed|assert"
