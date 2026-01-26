#!/usr/bin/env nu

# シンプルな挨拶スクリプト

def main [] {
    print "Hello from nushell!"
    print $"現在時刻: (date now | format date '%Y-%m-%d %H:%M:%S')"
    print $"nushell バージョン: (version | get version)"
}

main
