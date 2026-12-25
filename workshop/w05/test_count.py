# Workshop 05｜這個測試永遠會過，連程式寫錯都抓不到（只壞一個地方）
def count_known(rows):
    return len(rows)          # 故意的 bug：沒有過濾 Known


def test_count_known():
    rows = [{"ransomware": "Known"}, {"ransomware": "Unknown"}]
    count_known(rows) == 1
