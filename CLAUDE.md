# CLAUDE.md

このファイルは Claude Code (claude.ai/code) がこのリポジトリで作業する際のガイダンスを提供します。

## プロジェクト概要

nushell を試すための実験用リポジトリです。Podman を使用してコンテナ環境で nushell を実行します。

## プロジェクト構造

```
my-playground-nushell/
├── CLAUDE.md          # Claude Code 用ガイダンス
├── Containerfile      # Podman/Docker 用コンテナ定義
└── README.md          # プロジェクト説明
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

スクリプトを実行:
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

## 開発ガイドライン

- nushell スクリプトは `.nu` 拡張子を使用
- 新しいスクリプトを追加した場合はプロジェクト構造を更新
