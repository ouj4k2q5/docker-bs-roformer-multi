# Docker BS-RoFormer Multi-Stem

A Docker wrapper for running the [BS-RoFormer](https://github.com/lucidrains/BS-RoFormer) 6-stem model (vocals / drums / bass / guitar / piano / other) for source separation.

> ⚠️ **License notice**: The code in this repository (Dockerfile / Makefile / run.sh / README) is released under the [MIT License](./LICENSE). However, **the pretrained model weights `BS-Rofo-SW-Fixed.ckpt` are NOT bundled in this repository and their license is unclear**. They are downloaded during the Docker image build from the [`openmirlab/bs-roformer-infer`](https://github.com/openmirlab/bs-roformer-infer) registry. Please judge commercial use and redistribution of the model weights at your own risk. **Do not publish built Docker images (e.g., to Docker Hub).**
>
> [日本語版はこちら / Japanese version](./README.ja.md)

## Requirements

- Docker
- (For GPU) NVIDIA GPU + [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)

## Usage

### 1. Move into the repository

```bash
cd docker-bs-roformer-multi
```

### 2. Place an input file

```bash
cp /path/to/your/song.mp3 input/
```

### 3. Run

#### CPU / WAV output (default)

```bash
make run track=song.mp3
```

#### GPU / WAV output

```bash
make run track=song.mp3 gpu=true
```

#### CPU / MP3 output

```bash
make run track=song.mp3 mp3output=true
```

#### GPU / MP3 output

```bash
make run track=song.mp3 gpu=true mp3output=true
```

## Output

Separated stems are written under `output/<track basename>/`.

Example:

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

## Model

Model used: [`roformer-model-bs-roformer-sw-by-jarredou`](https://huggingface.co/enerjazzer/BS-ROFO-SW-Fixed) (6 stems + instrumental)

- Model weights are downloaded by [`bs-roformer-download`](https://github.com/openmirlab/bs-roformer-infer) during the Docker image build.
- No model weights are bundled in this repository.
- Because the model license is unclear, **please do not publish the built Docker image**.

## Build

The image is built automatically when you run `make run`. To build manually:

```bash
make build
```

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `track` | (required) | Input file name under `input/` |
| `gpu` | `false` | Use NVIDIA GPU when `true` |
| `mp3output` | `false` | Convert outputs to MP3 when `true` |

## Input formats

Any audio format readable by ffmpeg is supported (`mp3`, `wav`, `flac`, etc.). Internally the input is converted to 44.1 kHz stereo WAV before being passed to BS-RoFormer.

## License

- Code in this repository: [MIT License](./LICENSE)
- Package [`openmirlab/bs-roformer-infer`](https://github.com/openmirlab/bs-roformer-infer): MIT License
- Pretrained model weights [`BS-Rofo-SW-Fixed.ckpt`](https://huggingface.co/enerjazzer/BS-ROFO-SW-Fixed/resolve/main/BS-Rofo-SW-Fixed.ckpt): **license unclear** (source: [`enerjazzer/BS-ROFO-SW-Fixed`](https://huggingface.co/enerjazzer/BS-ROFO-SW-Fixed))

For details about the model weights, see [openmirlab/bs-roformer-infer Issue #3](https://github.com/openmirlab/bs-roformer-infer/issues/3).
