#!/usr/bin/env nu

# システム情報を表示するスクリプト

def main [] {
    print "=== システム情報 ==="
    print ""

    # OS情報
    let os_info = (sys host)
    print $"ホスト名: ($os_info | get hostname)"
    print $"OS: ($os_info | get name)"
    print $"カーネル: ($os_info | get kernel_version)"

    print ""
    print "=== メモリ情報 ==="
    let mem = (sys mem)
    print $"合計: ($mem | get total)"
    print $"使用中: ($mem | get used)"
    print $"空き: ($mem | get free)"

    print ""
    print "=== 環境変数 (一部) ==="
    $env | select PATH HOME USER | transpose key value | table
}

main
