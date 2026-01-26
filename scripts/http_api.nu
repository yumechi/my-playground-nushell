#!/usr/bin/env nu

# HTTP API 呼び出しのサンプル
# ローカルに簡易 Web サーバーを立てて HTTP 通信を行います
# 通常のシェルでは curl + jq の組み合わせが必要な処理を
# nushell では http コマンドで直接構造化データとして取得できます

# テスト用の JSON データを作成
def create-test-data [] {
    let users_json = '[
        {"id": 1, "name": "Leanne Graham", "username": "Bret", "email": "Sincere@april.biz", "company": {"name": "Romaguera-Crona"}},
        {"id": 2, "name": "Ervin Howell", "username": "Antonette", "email": "Shanna@melissa.tv", "company": {"name": "Deckow-Crist"}},
        {"id": 3, "name": "Clementine Bauch", "username": "Samantha", "email": "Nathan@yesenia.net", "company": {"name": "Romaguera-Jacobson"}},
        {"id": 4, "name": "Patricia Lebsack", "username": "Karianne", "email": "Julianne@kory.org", "company": {"name": "Robel-Corkery"}},
        {"id": 5, "name": "Chelsey Dietrich", "username": "Kamren", "email": "Lucio@annie.ca", "company": {"name": "Keebler LLC"}}
    ]'

    let posts_json = '[
        {"userId": 1, "id": 1, "title": "sunt aut facere repellat", "body": "quia et suscipit"},
        {"userId": 1, "id": 2, "title": "qui est esse", "body": "est rerum tempore"},
        {"userId": 2, "id": 3, "title": "ea molestias quasi", "body": "et iusto sed quo"},
        {"userId": 2, "id": 4, "title": "eum et est occaecati", "body": "ullam et saepe"},
        {"userId": 3, "id": 5, "title": "nesciunt quas odio", "body": "repudiandae veniam"}
    ]'

    # テスト用ディレクトリを作成
    mkdir /tmp/api-test
    $users_json | save -f /tmp/api-test/users.json
    $posts_json | save -f /tmp/api-test/posts.json
}

# ローカルサーバーを起動 (バックグラウンド)
def start-local-server [port: int] {
    # busybox httpd をバックグラウンドで起動
    ^busybox httpd -p $port -h /tmp/api-test
    # サーバー起動を待機
    sleep 300ms
}

# サーバーを停止
def stop-local-server [] {
    # busybox httpd プロセスを終了
    ^pkill -f "busybox httpd" | ignore
}

def main [] {
    print "=== nushell の HTTP API 処理 ==="
    print "ローカルサーバーを立てて HTTP 通信を行います"
    print ""

    # テストデータを準備
    print "--- テストデータを準備中 ---"
    create-test-data
    print "テストデータを /tmp/api-test に作成しました"
    print ""

    # ローカルサーバーを起動
    let port = 8080
    print $"--- ローカルサーバーを起動 \(port: ($port)\) ---"
    start-local-server $port
    print "サーバー起動完了 (busybox httpd)"
    print ""

    # try-finally パターンでサーバーを確実に停止
    try {
        # ユーザーデータを取得
        print "--- HTTP GET: ユーザー一覧を取得 ---"
        let users = http get $"http://localhost:($port)/users.json" | from json
        $users | select id name username email | table
        print ""

        # 会社名でグループ化
        print "--- 会社別のユーザー数 ---"
        $users
            | each { |user| { name: $user.name, company: $user.company.name } }
            | group-by company
            | transpose company users
            | each { |row| { company: $row.company, count: ($row.users | length) } }
            | sort-by count -r
            | table
        print ""

        # 投稿データを取得
        print "--- HTTP GET: 投稿データを取得 ---"
        let posts = http get $"http://localhost:($port)/posts.json" | from json
        print $"総投稿数: ($posts | length)"
        print ""

        # ユーザーごとの投稿数を集計
        print "--- ユーザーごとの投稿数 ---"
        $posts
            | group-by userId
            | transpose userId posts
            | each { |row| { userId: $row.userId, post_count: ($row.posts | length) } }
            | sort-by post_count -r
            | table
        print ""

        # 投稿タイトルの文字数統計
        print "--- 投稿タイトルの統計 ---"
        let title_lengths = ($posts | each { |p| $p.title | str length })
        print $"平均タイトル長: ($title_lengths | math avg | math round) 文字"
        print $"最長タイトル: ($title_lengths | math max) 文字"
        print $"最短タイトル: ($title_lengths | math min) 文字"
        print ""

        # キーワード検索
        print "--- キーワード検索 (タイトルに 'est' を含む投稿) ---"
        $posts
            | where { |row| $row.title | str contains "est" }
            | select id userId title
            | table

    } catch { |err|
        print $"エラーが発生しました: ($err.msg)"
    }

    # サーバーを停止
    print ""
    print "--- ローカルサーバーを停止 ---"
    stop-local-server
    print "サーバー停止完了"

    # クリーンアップ
    rm -rf /tmp/api-test
    print "テストデータを削除しました"
}

main
