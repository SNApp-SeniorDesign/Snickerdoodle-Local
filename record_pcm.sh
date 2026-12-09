#!/usr/bin/env bash

# Record Mac microphone audio and convert it to the format expected by the
# Snickerdoodle Goertzel input:
#   mono, 48 kHz, signed 16-bit, little-endian raw PCM

set -euo pipefail

usage() {
    cat <<'EOF'
Usage:
  ./record_pcm.sh [duration_seconds] [output_basename] [audio_device]
  ./record_pcm.sh --tone [duration_seconds] [output_basename]

Examples:
  ./record_pcm.sh 5 recording 1
  ./record_pcm.sh --tone 5 test_4khz

The default microphone is device 1, which is the MacBook Pro Microphone on
the current Mac device list. The script creates both .wav and .pcm files.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
fi

MODE="microphone"
if [[ "${1:-}" == "--tone" ]]; then
    MODE="tone"
    DURATION="${2:-5}"
    BASENAME="${3:-test_4khz}"
else
    DURATION="${1:-5}"
    BASENAME="${2:-recording}"
    AUDIO_DEVICE="${3:-1}"
fi

WAV_FILE="${BASENAME}.wav"
PCM_FILE="${BASENAME}.pcm"

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "Error: ffmpeg is not installed. Install it with: brew install ffmpeg" >&2
    exit 1
fi

if [[ "$MODE" == "tone" ]]; then
    echo "Generating 4 kHz test tone for ${DURATION} seconds..."
    ffmpeg -hide_banner -loglevel error -y \
        -f lavfi -i "sine=frequency=4000:sample_rate=48000:duration=${DURATION}" \
        -ac 1 -ar 48000 -c:a pcm_s16le "$WAV_FILE"
else
    echo "Recording ${DURATION} seconds from AVFoundation audio device ${AUDIO_DEVICE}..."
    echo "Speak or play the sound now. Press Ctrl-C to stop early."
    ffmpeg -hide_banner \
        -f avfoundation -i ":${AUDIO_DEVICE}" \
        -t "$DURATION" -vn \
        -ac 1 -ar 48000 -c:a pcm_s16le "$WAV_FILE"
fi

echo "Converting ${WAV_FILE} to raw PCM..."
ffmpeg -hide_banner -loglevel error -y \
    -i "$WAV_FILE" \
    -f s16le -ac 1 -ar 48000 "$PCM_FILE"

PCM_BYTES=$(wc -c < "$PCM_FILE" | tr -d ' ')
PCM_SAMPLES=$((PCM_BYTES / 2))

echo
echo "Created:"
echo "  WAV: ${WAV_FILE}"
echo "  PCM: ${PCM_FILE}"
echo "  PCM bytes: ${PCM_BYTES}"
echo "  PCM samples: ${PCM_SAMPLES}"
echo
echo "Format: mono, 48000 Hz, signed 16-bit little-endian raw PCM"
echo "First samples:"
xxd -g 2 -l 32 "$PCM_FILE"
