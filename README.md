# my-playground-nushell

nushell を試すための実験用リポジトリです。

> Note: これは個人の実験・学習用リポジトリです。コードの品質や動作は保証しません。

## 使用技術

- [nushell](https://www.nushell.sh/) - 新しいタイプのシェル (MIT License)

## 環境構築

### コンテナのビルド

```bash
podman build -t nushell-playground .
```

## nushell の起動

インタラクティブモードで起動:
```bash
podman run -it --rm nushell-playground
```

カレントディレクトリをマウントして起動:
```bash
podman run -it --rm -v $(pwd):/workspace:Z nushell-playground
```

## スクリプトの実行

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

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
