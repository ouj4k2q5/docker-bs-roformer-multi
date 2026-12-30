#!/bin/bash
set -euo pipefail

TRACK="${1:-}"
MP3_OUTPUT="${2:-false}"

if [ -z "$TRACK" ]; then
    echo "Usage: run.sh <track> [mp3output=true]"
    exit 1
fi

INPUT_PATH="/data/input/${TRACK}"
if [ ! -f "$INPUT_PATH" ]; then
    echo "Error: file not found: ${INPUT_PATH}"
    exit 1
fi

BASENAME="$(basename "${TRACK}" | sed 's/\.[^.]*$//')"

TMP_DIR="$(mktemp -d)"
mkdir -p "${TMP_DIR}/input"
mkdir -p "${TMP_DIR}/output"

# bs-roformer-infer only accepts .wav files, so convert the input to WAV first.
WAV_NAME="${BASENAME}.wav"
ffmpeg -y -loglevel error -i "${INPUT_PATH}" -ar 44100 -ac 2 "${TMP_DIR}/input/${WAV_NAME}"

bs-roformer-infer \
    --input_folder "${TMP_DIR}/input" \
    --store_dir "${TMP_DIR}/output" \
    --device auto

mkdir -p "/data/output"

# If the output folder already exists from a previous run, remove it to avoid stale files.
if [ -d "/data/output/${BASENAME}" ]; then
    rm -rf "/data/output/${BASENAME}"
fi

mkdir -p "/data/output/${BASENAME}"

# bs-roformer-infer writes stems as flat files named <basename>_<stem>.wav.
for wav in "${TMP_DIR}/output/${BASENAME}"_*.wav; do
    [ -e "$wav" ] || continue
    mv "$wav" "/data/output/${BASENAME}/"
done

# Also move the instrumental mix if present.
if [ -f "${TMP_DIR}/output/${BASENAME}_instrumental.wav" ]; then
    mv "${TMP_DIR}/output/${BASENAME}_instrumental.wav" "/data/output/${BASENAME}/"
fi

if [ "$MP3_OUTPUT" = "true" ]; then
    while IFS= read -r -d '' wav; do
        mp3="${wav%.wav}.mp3"
        ffmpeg -y -loglevel error -i "$wav" -q:a 0 "$mp3"
        rm "$wav"
    done < <(find "/data/output/${BASENAME}" -type f -name '*.wav' -print0)
fi

rm -rf "${TMP_DIR}"
echo "Separation complete: /data/output/${BASENAME}"
