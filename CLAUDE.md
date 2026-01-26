# CLAUDE.md

このファイルは Claude Code (claude.ai/code) がこのリポジトリで作業する際のガイダンスを提供します。

## プロジェクト概要

nushell を試すための実験用リポジトリです。Podman を使用してコンテナ環境で nushell を実行します。

## プロジェクト構造

```
my-playground-nushell/
├── .github/
│   └── workflows/
│       └── nushell-test.yml  # GitHub Actions ワークフロー
├── CLAUDE.md          # Claude Code 用ガイダンス
├── Containerfile      # Podman/Docker 用コンテナ定義
├── README.md          # プロジェクト説明
└── scripts/           # nushell サンプルスクリプト
    ├── hello.nu           # 挨拶スクリプト
    ├── file_info.nu       # ファイル情報表示
    ├── system_info.nu     # システム情報表示
    ├── json_processing.nu # JSON データ処理 (jq 不要)
    ├── csv_analysis.nu    # CSV/テーブルデータ分析
    ├── http_api.nu        # HTTP API 呼び出し
    └── data_pipeline.nu   # データパイプライン処理
```

## 環境構築

### コンテナのビルド

```bash
podman build -t nushell-playground .
```

### nushell の起動

インタラクティブモードで起動:
```bash
podman run -it --rm nushell-playground
```

カレントディレクトリをマウントして起動:
```bash
podman run -it --rm -v $(pwd):/workspace:Z nushell-playground
```

サンプルスクリプトを実行:
```bash
# hello.nu を実行
podman run --rm nushell-playground scripts/hello.nu

# file_info.nu を実行
podman run --rm nushell-playground scripts/file_info.nu

# system_info.nu を実行
podman run --rm nushell-playground scripts/system_info.nu
```

ローカルのスクリプトを実行:
```bash
podman run --rm -v $(pwd):/workspace:Z nushell-playground /workspace/script.nu
```

## nushell 基本コマンド

```nu
# バージョン確認
version

# ファイル一覧
ls

# ファイル内容を表形式で表示
open data.csv

# パイプライン処理
ls | where size > 1kb | sort-by modified
```

## GitHub Actions

手動実行でスクリプトの動作確認ができます。

1. GitHub リポジトリの「Actions」タブを開く
2. 「Nushell Test」ワークフローを選択
3. 「Run workflow」をクリック
4. テストするブランチを入力（デフォルト: main）
5. 「Run workflow」で実行

## 開発ガイドライン

- nushell スクリプトは `.nu` 拡張子を使用
- サンプルスクリプトは `scripts/` フォルダに配置
- 新しいスクリプトを追加した場合はプロジェクト構造を更新
- **scripts/ 内のファイルでは外部通信（HTTP リクエスト等）を禁止** - 外部サーバーへの影響を避けるため、モックデータを使用すること
