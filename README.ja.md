# musl-builder

[![Release](https://img.shields.io/github/v/release/mitsucodes/musl-builder)](https://github.com/mitsucodes/musl-builder/releases)
[![Downloads](https://img.shields.io/github/downloads/mitsucodes/musl-builder/total)](https://github.com/mitsucodes/musl-builder/releases)

musl 向けクロスコンパイル環境をコンテナで構築し、以下を 3 アーキテクチャ向けにビルドするプロジェクトです。

- ddrescue 1.30
- util-linux 2.41.3 から wipefs

対象アーキテクチャ:

- amd64 (x86_64)
- arm64 (aarch64)
- arm (armv7)

## 生成物

コンテナ実行後、ホスト側の output ディレクトリに次のファイルが出力されます。

- output/ddrescue.amd64
- output/ddrescue.arm64
- output/ddrescue.arm
- output/wipefs.amd64
- output/wipefs.arm64
- output/wipefs.arm

## 使い方

前提:

- Podman
- podman compose

ビルドと実行:

```bash
podman compose up --build
```

単体ビルド例:

```bash
podman compose run --rm builder bash -c "/build/build-ddrescue.sh"
podman compose run --rm builder bash -c "/build/build-util-linux.sh"
```

## 構成

- Dockerfile
  - base: ビルド依存のインストール
  - toolchain: musl クロスツールチェーンの取得
  - final: ビルドスクリプト配置
- build.sh
  - ddrescue と util-linux を順に実行
- build-ddrescue.sh
  - ddrescue を 3 ターゲットでビルド
- build-util-linux.sh
  - wipefs を 3 ターゲットでビルド
- common.sh
  - ツールチェーン検出と共通設定

## 参照元

- musl toolchain releases:
  - https://github.com/cross-tools/musl-cross/releases/tag/20250929
- ddrescue:
  - https://ftp.gnu.org/gnu/ddrescue/
- util-linux:
  - https://github.com/util-linux/util-linux/releases/tag/v2.41.3
