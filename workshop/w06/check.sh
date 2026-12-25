#!/bin/bash
cd "$(dirname "$0")/../.."
python -m pytest -q --cov=app --cov-report=term-missing -p no:cacheprovider tests 2>&1 | grep -E "^app/main.py|^TOTAL|passed|failed"
