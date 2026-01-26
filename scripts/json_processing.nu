#!/usr/bin/env nu

# JSON データ処理のサンプル
# 通常のシェルでは jq などの外部ツールが必要だが、nushell ではネイティブにサポート

def main [] {
    print "=== nushell の JSON 処理 ==="
    print "通常のシェルでは jq が必要な処理を、nushell ではネイティブに実行できます"
    print ""

    # サンプルの JSON データを作成
    let users = [
        { name: "田中太郎", age: 28, department: "開発", skills: ["Python", "Rust", "nushell"] }
        { name: "山田花子", age: 35, department: "開発", skills: ["JavaScript", "TypeScript"] }
        { name: "佐藤次郎", age: 42, department: "営業", skills: ["Excel", "PowerPoint"] }
        { name: "鈴木美咲", age: 25, department: "開発", skills: ["Go", "Docker", "Kubernetes"] }
        { name: "高橋健一", age: 38, department: "人事", skills: ["HR管理", "採用"] }
    ]

    print "--- 元データ ---"
    $users | table
    print ""

    # 1. フィルタリング (bash + jq: jq '.[] | select(.department == "開発")')
    print "--- 開発部門のメンバー (where 句) ---"
    $users | where department == "開発" | table
    print ""

    # 2. 特定フィールドの抽出 (bash + jq: jq '.[] | {name, age}')
    print "--- 名前と年齢のみ抽出 (select 句) ---"
    $users | select name age | table
    print ""

    # 3. 条件付きフィルタ (bash + jq: jq '.[] | select(.age > 30)')
    print "--- 30歳以上のメンバー ---"
    $users | where age > 30 | table
    print ""

    # 4. ソート (bash + jq: jq 'sort_by(.age)')
    print "--- 年齢順にソート ---"
    $users | sort-by age | select name age | table
    print ""

    # 5. 集計 (bash + jq: 複雑なスクリプトが必要)
    print "--- 部門別の人数 (group-by) ---"
    $users | group-by department | transpose department members | each { |row|
        { department: $row.department, count: ($row.members | length) }
    } | table
    print ""

    # 6. ネストしたデータへのアクセス
    print "--- 各メンバーのスキル数 ---"
    $users | each { |user|
        { name: $user.name, skill_count: ($user.skills | length) }
    } | table
    print ""

    # 7. 平均年齢の計算
    let avg_age = ($users | get age | math avg)
    print $"--- 平均年齢: ($avg_age | into string -d 1) 歳 ---"
    print ""

    # 8. JSON 文字列との相互変換
    print "--- JSON 文字列への変換 (to json) ---"
    $users | first | to json
}

main
