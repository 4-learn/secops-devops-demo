# 每支 demo.sh 共用：印出指令再執行（輸出就是簡報上的實測）
run() { echo "\$ $*"; eval "$@" 2>&1; echo; }
export PATH=$HOME/bin:$PATH
cd "$(dirname "$0")"
