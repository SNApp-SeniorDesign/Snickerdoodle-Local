#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage:"
    echo "  $0 [duration] [output_basename] [audio_device]"
    echo "  $0 --tone [duration] [output_basename]"
    echo
    echo "Examples:"
    echo "  $0 5 by_v_test 0"
    echo "  $0 --tone 5 test_4khz"
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "Error: ffmpeg is not installed."
    exit 1
fi

MODE="microphone"

if [[ "${1:-}" == "--tone" ]]; then
    MODE="tone"
    DURATION="${2:-5}"
    BASENAME="${3:-test_4khz}"
else
    DURATION="${1:-5}"
    BASENAME="${2:-recording}"
    AUDIO_DEVICE="${3:-0}"
fi

WAV_FILE="${BASENAME}.wav"
PCM_FILE="${BASENAME}.pcm"

if [[ "$MODE" == "tone" ]]; then
    echo "Generating 4 kHz tone for ${DURATION} seconds..."

    ffmpeg -hide_banner -loglevel error -y \
        -f lavfi \
        -i "sine=frequency=4000:sample_rate=48000:duration=${DURATION}" \
        -ac 1 \
        -ar 48000 \
        -c:a pcm_s16le \
        "$WAV_FILE"
else
    echo "Recording ${DURATION} seconds from AVFoundation device ${AUDIO_DEVICE}..."
    echo "Speak or play the sound now."

    ffmpeg -hide_banner -loglevel error -y \
        -f avfoundation \
        -i ":${AUDIO_DEVICE}" \
        -t "$DURATION" \
        -ac 1 \
        -ar 48000 \
        -c:a pcm_s16le \
        "$WAV_FILE"
fi

if [[ ! -s "$WAV_FILE" ]]; then
    echo "ERROR: WAV file was not created or is empty."
    exit 1
fi

echo "Converting WAV to raw PCM..."

ffmpeg -hide_banner -loglevel error -y \
    -i "$WAV_FILE" \
    -map 0:a:0 \
    -f s16le \
    -ac 1 \
    -ar 48000 \
    -c:a pcm_s16le \
    "$PCM_FILE"

if [[ ! -s "$PCM_FILE" ]]; then
    echo "ERROR: PCM conversion produced an empty file."
    exit 1
fi

PCM_BYTES=$(wc -c < "$PCM_FILE" | tr -d ' ')
PCM_SAMPLES=$((PCM_BYTES / 2))

echo
echo "Created successfully:"
echo "  WAV:     $WAV_FILE"
echo "  PCM:     $PCM_FILE"
echo "  Bytes:   $PCM_BYTES"
echo "  Samples: $PCM_SAMPLES"
echo
echo "Format: mono, 48000 Hz, signed 16-bit little-endian raw PCM"