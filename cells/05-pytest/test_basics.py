"""05｜pytest 最小範例：檔名 test_ 開頭、函式 test_ 開頭、用 assert 比對。"""


def count_known(rows):
    """算有幾筆是勒索軟體已知利用。"""
    return sum(r["ransomware"] == "Known" for r in rows)


def test_count_known():
    rows = [{"ransomware": "Known"}, {"ransomware": "Unknown"}, {"ransomware": "Known"}]
    assert count_known(rows) == 2


def test_empty():
    assert count_known([]) == 0


def test_wrong_on_purpose():
    # 故意寫錯的期望值：看 pytest 失敗時長什麼樣子
    assert count_known([{"ransomware": "Known"}]) == 2
