# CLAUDE.md

このファイルは Claude Code (claude.ai/code) がこのリポジトリで作業する際のガイダンスを提供します。

## プロジェクト概要

nushell を試すための実験用リポジトリです。Podman を使用してコンテナ環境で nushell を実行します。

## 利用技術

- [nushell](https://www.nushell.sh/) - 新しいタイプのシェル
- [Podman](https://podman.io/) - コンテナ実行環境
- GitHub Actions - CI/CD

## プロジェクト構造

```
my-playground-nushell/
├── .github/
│   └── workflows/
│       └── nushell-test.yml  # GitHub Actions ワークフロー
├── CLAUDE.md          # Claude Code 用ガイダンス
├── Containerfile      # Podman/Docker 用コンテナ定義
├── LICENSE            # MIT ライセンス
├── README.md          # 操作方法・使い方
└── scripts/           # nushell サンプルスクリプト
    ├── hello.nu           # 挨拶スクリプト
    ├── file_info.nu       # ファイル情報表示
    ├── system_info.nu     # システム情報表示
    ├── json_processing.nu # JSON データ処理 (jq 不要)
    ├── csv_analysis.nu    # CSV/テーブルデータ分析
    ├── http_api.nu        # HTTP API 呼び出し
    └── data_pipeline.nu   # データパイプライン処理
```

## 開発ガイドライン

- nushell スクリプトは `.nu` 拡張子を使用
- サンプルスクリプトは `scripts/` フォルダに配置
- 新しいスクリプトを追加した場合はプロジェクト構造を更新
- **scripts/ 内のファイルでは外部通信（HTTP リクエスト等）を禁止** - 外部サーバーへの影響を避けるため、モックデータを使用すること
