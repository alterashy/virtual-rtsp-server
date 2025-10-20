#!/bin/bash

# Path to videos
VIDEOS_DIR=/videos
# Path to config
CONFIG_FILE=/config.yml

# Generate config if it doesn't exist or if videos changed
if [ ! -f "$CONFIG_FILE" ] || [ "$(ls -1 "$VIDEOS_DIR"/*.mp4 2>/dev/null | wc -l)" -gt 0 ]; then
  echo "paths:" > "$CONFIG_FILE"
  for video in "$VIDEOS_DIR"/*.mp4; do
    if [[ -f "$video" ]]; then
      filename=$(basename "$video" .mp4)
      echo "  $filename:" >> "$CONFIG_FILE"
      echo "    source: publisher" >> "$CONFIG_FILE"
      echo "    sourceOnDemand: no" >> "$CONFIG_FILE"
    fi
  done
  echo "  all_others:" >> "$CONFIG_FILE"
  echo "Config generated for $(ls "$VIDEOS_DIR"/*.mp4 2>/dev/null | wc -l) videos."
fi

# Start MediaMTX in background with config
/mediamtx /config.yml &

# Wait for it to start
sleep 2

VIDEOS_DIR="/videos"

STREAM_LIST=()

# Start FFmpeg streams (optimized for WSL/Docker stability)
for video in "$VIDEOS_DIR"/*.mp4; do
  if [[ -f "$video" ]]; then
    filename=$(basename "$video" .mp4)
    stream_url="rtsp://127.0.0.1:8554/$filename"

    ffmpeg -re -stream_loop -1 -i "$video" \
      -vf "fps=25,scale=-2:720" \
      -c:v libx264 -preset veryfast -tune zerolatency \
      -b:v 1200k -maxrate 1500k -bufsize 3000k \
      -g 25 -fflags nobuffer -flags low_delay \
      -rtsp_transport tcp \
      -f rtsp "$stream_url" >/dev/null 2>&1 &

    STREAM_LIST+=("$stream_url")
    echo "Started streaming $filename at $stream_url"
  fi
done

# --- Show active streams summary ---
echo ""
echo "--------------------"
echo "Active RTSP Streams:"
for url in "${STREAM_LIST[@]}"; do
  echo "  • $url"
done
echo "--------------------"
echo "Total: ${#STREAM_LIST[@]} stream(s)"
echo ""

# Keep container running
wait