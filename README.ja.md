# Docker BS-RoFormer Multi-Stem

[BS-RoFormer](https://github.com/lucidrains/BS-RoFormer) の 6-stem モデル（vocals / drums / bass / guitar / piano / other）をワンライナーで実行できる Docker コンテナです。

> ⚠️ **ライセンス注意**: このリポジトリのコード（Dockerfile / Makefile / run.sh / README）は [MIT License](./LICENSE) で提供されます。ただし、**学習済みモデルウェイト `BS-Rofo-SW-Fixed.ckpt` は本リポジトリに含まれておらず、ライセンスが不明です**。ビルド時に [`openmirlab/bs-roformer-infer`](https://github.com/openmirlab/bs-roformer-infer) のレジストリからダウンロードされます。モデルウェイトの商用利用や再配布は各自の責任で判断してください。**ビルド済み Docker イメージの公開（Docker Hub 等への push）は避けてください**。
>
> [English version / 英語版](./README.md)

## 必要環境

- Docker
- （GPU を使う場合）NVIDIA GPU + [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)

## 使い方

### 1. リポジトリに移動

```bash
cd docker-bs-roformer-multi
```

### 2. 入力ファイルを配置

```bash
cp /path/to/your/song.mp3 input/
```

### 3. 実行

#### CPU / WAV 出力（デフォルト）

```bash
make run track=song.mp3
```

#### GPU / WAV 出力

```bash
make run track=song.mp3 gpu=true
```

#### CPU / MP3 出力

```bash
make run track=song.mp3 mp3output=true
```

#### GPU / MP3 出力

```bash
make run track=song.mp3 gpu=true mp3output=true
```

## 出力

`output/<曲名>/` 以下に分離結果が出力されます。

例：

```
output/song/
├── vocals.wav      (or vocals.mp3)
├── drums.wav
├── bass.wav
├── guitar.wav
├── piano.wav
├── other.wav
└── song_instrumental.wav
```

## モデル

使用モデル: [`roformer-model-bs-roformer-sw-by-jarredou`](https://huggingface.co/enerjazzer/BS-ROFO-SW-Fixed)（6-stem + instrumental）

- モデルウェイトは Docker イメージのビルド時に [`bs-roformer-download`](https://github.com/openmirlab/bs-roformer-infer) でダウンロードされます。
- このリポジトリにはモデルウェイトは同梱されていません。
- モデルのライセンスは不明であるため、**ビルド済みイメージを公開しないでください**。

## ビルド

通常は `make run` 時に自動でビルドされます。手動でビルドする場合：

```bash
make build
```

## パラメータ

| パラメータ | デフォルト | 説明 |
|---|---|---|
| `track` | （必須） | `input/` 以下の入力ファイル名 |
| `gpu` | `false` | `true` で NVIDIA GPU を使用 |
| `mp3output` | `false` | `true` で出力を MP3 に変換 |

## 入力形式

`mp3` / `wav` / `flac` など ffmpeg が読める音声ファイルに対応しています。内部で 44.1 kHz stereo WAV に変換してから BS-RoFormer に渡します。

## ライセンス

- このリポジトリのコード: [MIT License](./LICENSE)
- 使用パッケージ [`openmirlab/bs-roformer-infer`](https://github.com/openmirlab/bs-roformer-infer): MIT License
- 学習済みモデルウェイト [`BS-Rofo-SW-Fixed.ckpt`](https://huggingface.co/enerjazzer/BS-ROFO-SW-Fixed/resolve/main/BS-Rofo-SW-Fixed.ckpt): **ライセンス不明**（配布元: [`enerjazzer/BS-ROFO-SW-Fixed`](https://huggingface.co/enerjazzer/BS-ROFO-SW-Fixed)）

モデルウェイトに関する詳細は [openmirlab/bs-roformer-infer の Issue #3](https://github.com/openmirlab/bs-roformer-infer/issues/3) を参照してください。
