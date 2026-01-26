#!/usr/bin/env nu

# ディレクトリ内のファイル情報を表示するスクリプト

def main [path?: string] {
    let target = if ($path | is-empty) { "." } else { $path }

    print $"=== ($target) のファイル一覧 ==="

    ls $target | select name type size modified | table

    print ""
    print "=== サマリー ==="

    let files = ls $target
    let total_size = $files | where type == file | get size | math sum
    let file_count = $files | where type == file | length
    let dir_count = $files | where type == dir | length

    print $"ファイル数: ($file_count)"
    print $"ディレクトリ数: ($dir_count)"
    print $"合計サイズ: ($total_size)"
}

main
