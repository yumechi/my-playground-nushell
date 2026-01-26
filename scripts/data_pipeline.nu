#!/usr/bin/env nu

# データパイプライン処理のサンプル
# nushell の強みである構造化データパイプライン、カスタム関数、
# エラーハンドリングを組み合わせた実践的な例

# カスタム関数: 評価をスコアに変換
def rating-to-score [rating: string] {
    match $rating {
        "excellent" => 5
        "good" => 4
        "average" => 3
        "poor" => 2
        "terrible" => 1
        _ => 0
    }
}

# カスタム関数: スコアを星評価に変換
def score-to-stars [score: int] {
    (0..<$score | each { '★' } | str join) | fill -c '☆' -w 5
}

# カスタム関数: パーセンテージバーを生成
def progress-bar [value: float, max: float, width: int = 20] {
    let ratio = ($value / $max)
    let filled = (($ratio * $width) | math round | into int)
    let empty = $width - $filled
    let filled_str = (0..<$filled | each { '█' } | str join)
    let empty_str = (0..<$empty | each { '░' } | str join)
    $"[($filled_str)($empty_str)] (($ratio * 100) | math round | into int)%"
}

def main [] {
    print "=== nushell データパイプライン処理 ==="
    print "構造化データの変換、集計、可視化を一連のパイプラインで実行"
    print ""

    # サンプルの製品レビューデータ
    let reviews = [
        { product: "ノートPC A", category: "電子機器", rating: "excellent", price: 150000, review_date: "2024-01-10" }
        { product: "ノートPC B", category: "電子機器", rating: "good", price: 120000, review_date: "2024-01-12" }
        { product: "マウス X", category: "周辺機器", rating: "average", price: 3000, review_date: "2024-01-08" }
        { product: "キーボード Y", category: "周辺機器", rating: "excellent", price: 15000, review_date: "2024-01-15" }
        { product: "モニター Z", category: "電子機器", rating: "good", price: 45000, review_date: "2024-01-11" }
        { product: "ヘッドセット", category: "周辺機器", rating: "poor", price: 8000, review_date: "2024-01-09" }
        { product: "SSD 1TB", category: "ストレージ", rating: "excellent", price: 12000, review_date: "2024-01-14" }
        { product: "HDD 4TB", category: "ストレージ", rating: "average", price: 10000, review_date: "2024-01-13" }
        { product: "USBハブ", category: "周辺機器", rating: "good", price: 2500, review_date: "2024-01-07" }
        { product: "Webカメラ", category: "周辺機器", rating: "terrible", price: 5000, review_date: "2024-01-16" }
    ]

    print "--- 元データ ---"
    $reviews | table
    print ""

    # パイプライン 1: データの強化 (スコアと星評価を追加)
    print "--- パイプライン 1: データの強化 ---"
    let enriched = $reviews
        | insert score { |row| rating-to-score $row.rating }
        | insert stars { |row| score-to-stars $row.score }

    $enriched | select product rating score stars | table
    print ""

    # パイプライン 2: カテゴリ別の分析
    print "--- パイプライン 2: カテゴリ別分析 ---"
    let category_stats = $enriched
        | group-by category
        | transpose category items
        | each { |row|
            let scores = ($row.items | get score)
            let prices = ($row.items | get price)
            {
                category: $row.category
                count: ($row.items | length)
                avg_score: ($scores | math avg | math round -p 1)
                avg_price: ($prices | math avg | math round)
                total_value: ($prices | math sum)
            }
        }
        | sort-by avg_score -r

    $category_stats | table
    print ""

    # パイプライン 3: 価格帯別の評価分布
    print "--- パイプライン 3: 価格帯別の評価分布 ---"
    let price_analysis = $enriched
        | insert price_range { |row|
            if $row.price < 5000 { "低価格 (〜5千円)" } else if $row.price < 20000 { "中価格 (5千〜2万円)" } else if $row.price < 50000 { "高価格 (2〜5万円)" } else { "プレミアム (5万円〜)" }
        }
        | group-by price_range
        | transpose price_range items
        | each { |row|
            let avg_score = ($row.items | get score | math avg)
            {
                price_range: $row.price_range
                count: ($row.items | length)
                avg_score: ($avg_score | math round -p 1)
                rating_bar: (progress-bar $avg_score 5.0 15)
            }
        }

    $price_analysis | table
    print ""

    # パイプライン 4: 上位・下位製品の抽出
    print "--- パイプライン 4: 評価上位製品 ---"
    $enriched
        | sort-by score -r
        | first 3
        | select product category stars price
        | table
    print ""

    print "--- 改善が必要な製品 (評価3未満) ---"
    $enriched
        | where score < 3
        | select product category stars price
        | table
    print ""

    # パイプライン 5: 時系列分析
    print "--- パイプライン 5: 日別レビュー数と平均スコア ---"
    $enriched
        | group-by review_date
        | transpose date items
        | each { |row|
            {
                date: $row.date
                review_count: ($row.items | length)
                avg_score: ($row.items | get score | math avg | math round -p 1)
            }
        }
        | sort-by date
        | table
    print ""

    # パイプライン 6: 複合条件でのフィルタリング
    print "--- パイプライン 6: コスパの良い製品 (スコア4以上 & 2万円以下) ---"
    $enriched
        | where { |row| $row.score >= 4 and $row.price <= 20000 }
        | sort-by price
        | select product category price stars
        | table
    print ""

    # 最終サマリー
    print "=== 分析サマリー ==="
    let all_scores = ($enriched | get score)
    print $"総製品数: ($enriched | length)"
    print $"平均スコア: ($all_scores | math avg | math round -p 2) / 5.0"
    print $"高評価製品率 \(4以上\): (($enriched | where score >= 4 | length) / ($enriched | length) * 100 | math round)%"
}

main
