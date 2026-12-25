# Workshop 06｜覆蓋率 97%，還差哪一行沒測到？
跑 `pytest -q --cov=app --cov-report=term-missing`，看 Missing 那一欄。
在 `tests/test_main.py` 補一個測試，讓覆蓋率變 100%。
驗證：`bash workshop/w06/check.sh`
