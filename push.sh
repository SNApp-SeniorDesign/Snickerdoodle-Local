#!/bin/bash
# Usage: ./push.sh <file> [serial_device]
# Env:   DEST=/some/dir   (default: /root/Snickerdoodle-Local)
set -e

FILE="$1"
DEV="${2:-$(ls /dev/cu.usbmodem* 2>/dev/null | head -1)}"
DEST="${DEST:-/root/Snickerdoodle-Local}"
BAUD=115200

[ -f "$FILE" ] || { echo "File not found: $FILE"; exit 1; }
[ -n "$DEV" ]  || { echo "No /dev/cu.usbmodem* device found"; exit 1; }
command -v sz >/dev/null || { echo "sz not found (brew install lrzsz)"; exit 1; }

# Raw serial settings, no echo, no flow control
stty -f "$DEV" $BAUD raw -echo -ixon -ixoff -crtscts

exec 3<>"$DEV"

# Clear any partial input on the board's prompt
printf '\r' >&3
sleep 0.3

# Create (if needed) and enter the destination directory on the board
printf 'mkdir -p %q && cd %q\r' "$DEST" "$DEST" >&3
sleep 0.5

# Tell the board to start receiving (-b binary, -y overwrite existing)
printf 'rz -b -y\r' >&3
sleep 1

# Send the file (-b binary, -e escape control chars so the tty doesn't eat them)
sz -b -e "$FILE" <&3 >&3

exec 3>&-
echo "Done: sent $(basename "$FILE") to $DEST"