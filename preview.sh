#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export TMPDIR="$PWD/work" __GL_SHADER_DISK_CACHE_PATH="$PWD/work" XDG_CACHE_HOME="$PWD/work"
export VK_DRIVER_FILES=/usr/share/vulkan/icd.d/nvidia_icd.json
./work/render "${1:-84}" "${2:-10}" "${3:-173}" "${4:-1}" "${@:6}" | ffmpeg -hide_banner -loglevel error -y -f rawvideo -s 1080x1920 -r 30 -pix_fmt rgba -i - -vf "scale=${5:-405}:-1" -start_number 0 work/p%02d.png
