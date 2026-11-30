#!/bin/sh
# Rebuild the boot screen: logo.png (bootloader logo = first video frame) and bootanimation.ts
# (1080p30 H.264 Main in an MP4 container; the name is what Rockchip's boot-video player expects).
# Needs: python3 with pillow + numpy, ffmpeg with libx264.
set -e
cd "$(dirname "$0")"
python3 render.py logo logo.png
rm -rf frames && python3 render.py frames frames 15
ffmpeg -loglevel error -y -framerate 30 -i frames/%04d.png -f lavfi -i anullsrc=r=44100:cl=stereo -shortest \
  -c:v libx264 -profile:v main -level 4.0 -pix_fmt yuv420p -preset slow -crf 20 -maxrate 8M -bufsize 16M -g 30 \
  -c:a aac -b:a 32k -movflags +faststart -f mp4 bootanimation.ts
rm -rf frames
sha256sum logo.png bootanimation.ts
