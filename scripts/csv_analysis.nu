#!/usr/bin/env nu

# CSV データ分析のサンプル
# 通常のシェルでは awk, sed, cut などを組み合わせる必要がある処理を
# nushell では SQL ライクな構文で直感的に記述できます

def main [] {
    print "=== nushell の CSV/テーブルデータ分析 ==="
    print "SQL ライクな構文でデータを操作できます"
    print ""

    # サンプルの売上データを作成
    let sales = [
        { date: "2024-01-15", product: "ノートPC", category: "電子機器", quantity: 5, price: 120000 }
        { date: "2024-01-15", product: "マウス", category: "周辺機器", quantity: 20, price: 2500 }
        { date: "2024-01-16", product: "キーボード", category: "周辺機器", quantity: 15, price: 8000 }
        { date: "2024-01-16", product: "モニター", category: "電子機器", quantity: 8, price: 45000 }
        { date: "2024-01-17", product: "ノートPC", category: "電子機器", quantity: 3, price: 120000 }
        { date: "2024-01-17", product: "USBハブ", category: "周辺機器", quantity: 25, price: 3000 }
        { date: "2024-01-18", product: "SSD", category: "ストレージ", quantity: 12, price: 15000 }
        { date: "2024-01-18", product: "HDD", category: "ストレージ", quantity: 8, price: 8000 }
        { date: "2024-01-19", product: "ノートPC", category: "電子機器", quantity: 7, price: 120000 }
        { date: "2024-01-19", product: "マウス", category: "周辺機器", quantity: 30, price: 2500 }
    ]

    print "--- 売上データ ---"
    $sales | table
    print ""

    # 1. 売上金額の計算 (各行に total カラムを追加)
    print "--- 売上金額を計算 (insert でカラム追加) ---"
    let sales_with_total = $sales | insert total { |row| $row.quantity * $row.price }
    $sales_with_total | table
    print ""

    # 2. カテゴリ別の売上集計 (bash では複雑な awk スクリプトが必要)
    print "--- カテゴリ別売上集計 ---"
    $sales_with_total
        | group-by category
        | transpose category items
        | each { |row|
            let total_sales = ($row.items | get total | math sum)
            let total_qty = ($row.items | get quantity | math sum)
            { category: $row.category, total_quantity: $total_qty, total_sales: $total_sales }
        }
        | sort-by total_sales -r
        | table
    print ""

    # 3. 製品別の売上ランキング
    print "--- 製品別売上ランキング TOP 5 ---"
    $sales_with_total
        | group-by product
        | transpose product items
        | each { |row|
            let total_sales = ($row.items | get total | math sum)
            { product: $row.product, total_sales: $total_sales }
        }
        | sort-by total_sales -r
        | first 5
        | enumerate
        | each { |item| { rank: ($item.index + 1), product: $item.item.product, total_sales: $item.item.total_sales } }
        | table
    print ""

    # 4. 日別の売上推移
    print "--- 日別売上推移 ---"
    $sales_with_total
        | group-by date
        | transpose date items
        | each { |row|
            let daily_total = ($row.items | get total | math sum)
            { date: $row.date, daily_sales: $daily_total }
        }
        | sort-by date
        | table
    print ""

    # 5. 統計情報
    print "--- 統計サマリー ---"
    let all_totals = ($sales_with_total | get total)
    print $"総売上: ¥($all_totals | math sum | into string)"
    print $"平均売上: ¥($all_totals | math avg | math round | into string)"
    print $"最大売上: ¥($all_totals | math max | into string)"
    print $"最小売上: ¥($all_totals | math min | into string)"
    print $"取引件数: ($sales | length)"
    print ""

    # 6. 条件に基づくフィルタリング
    print "--- 高額取引 (10万円以上) ---"
    $sales_with_total | where total >= 100000 | table
    print ""

    # 7. CSV形式での出力
    print "--- CSV 形式での出力例 ---"
    $sales_with_total | first 3 | to csv
}

main
