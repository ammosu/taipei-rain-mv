#!/usr/bin/env bash
# 第 9 輪只換 a25 拿鐵。所有路徑均相對此工作樹，通過檢查後才發布至 out/。
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p work/r9/{base,final} out
export TMPDIR="$PWD/work" XDG_CACHE_HOME="$PWD/work" __GL_SHADER_DISK_CACHE_PATH="$PWD/work"
export VK_DRIVER_FILES=/usr/share/vulkan/icd.d/nvidia_icd.json
# R6 的 out/mv.mp4 與原專案 out/mv_a25.mp4 內容相同。
if [[ ! -s work/r9/base/a25.mp4 ]]; then
 git cat-file blob 66ada4f:out/mv.mp4 >work/r9/base/a25.tmp
 mv work/r9/base/a25.tmp work/r9/base/a25.mp4
fi
sha256sum -c - <<'CHECK'
94377eb4b0760e6ae30ac2d788fa776186487628d26f9d3ea43d3349629b3b3f  work/r9/base/a25.mp4
d3e1144da86354e111089c5be302f58342266f4ecad46be3468550c3802fc651  audio/song.flac
6aebcefce1680c0c313da89d92bf0955d79174b8afdad7422b1b9c1322c9bca0  src/lyrics.ass
CHECK
make -j8 all work/latte_join
(
 cd work/r9/base
 ffmpeg -nostdin -v error -y -i a25.mp4 -map 0:v:0 -an -c copy source.mp4
 # 額外取出原片右緣裁掉的 8 像素，以保留參考畫面的編碼尺寸 1088×1920。
 ffmpeg -nostdin -v error -y -ss 27.3 -apply_cropping 0 -i a25.mp4 -an -frames:v 18 -pix_fmt yuv420p -f rawvideo after.yuv
 ffprobe -v error -select_streams v -show_entries packet=pos,flags,size,dts,pts -of csv=p=0 source.mp4 >source.csv
)
# 以全片時間戳繪製及燒字，取原時間軸第 564 至 828 格。
./work/render 564 265 1 "${1:-24}" | ffmpeg -y -nostdin -hide_banner -loglevel warning \
 -f rawvideo -pixel_format rgba -video_size 1080x1920 -framerate 30 -i - \
 -vf 'scale=out_color_matrix=bt709:out_range=tv,setsar=1/1,format=yuv420p,setpts=PTS+564,ass=src/lyrics.ass,setpts=PTS-STARTPTS' \
 -f rawvideo work/r9/edit.yuv
(
 cd work/r9
 test "$(stat -c %s edit.yuv)" -eq $((265 * 1080 * 1920 * 3 / 2))
 # 副歌轉場中途原本有 IDR，沿用其後的畫格重排方式。
 for scene in table bridge; do
  start=0; length=255; extra=''
  if [[ $scene = bridge ]]; then start=255; length=10; extra=":b-adapt=0:scenecut=0"; fi
  ffmpeg -y -v error -nostdin -f rawvideo -pixel_format yuv420p -video_size 1080x1920 -framerate 30 \
   -skip_initial_bytes "$((start * 1080 * 1920 * 3 / 2))" -i edit.yuv -an -frames:v "$length" \
   -vf "setsar=1/1,setparams=range=limited:color_primaries=bt709:color_trc=bt709:colorspace=bt709" \
   -c:v libx264 -preset "${2:-slow}" -crf "${3:-16}" -pix_fmt yuv420p -profile:v high \
   -x264-params "colorprim=bt709:transfer=bt709:colormatrix=bt709$extra" \
   -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv "$scene.mp4"
  ffprobe -v error -select_streams v -show_entries packet=pos,flags,size,dts,pts -of csv=p=0 "$scene.mp4" >"$scene.csv"
 done
 for frag in base/source table bridge; do
  test "$(ffprobe -v error -select_streams v:0 -show_entries stream=extradata_hash -show_data_hash sha256 -of csv=p=0 "$frag.mp4")" = 'SHA256:8074d9e9080867f149dd3d501f7858d482cf20958ecd6edc1c8f597667f1bf1d'
 done
 ../latte_join
 ffmpeg -nostdin -v error -y -i joined-video.mp4 -i base/a25.mp4 -map 0:v:0 -map 1:a:0 -c copy -movflags +faststart mv.new.mp4
)
stage=work/r9/mv.new.mp4
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$stage")" = "1774"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,pix_fmt,r_frame_rate -of csv=p=0 "$stage")" = "h264,yuv420p,30/1"
test "$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate,duration_ts -of csv=p=0 "$stage")" = "aac,48000,2837760"
make -j6 verify track shelter MOVIE="$stage" | tee work/r9/final/export.log
make identity MOVIE="$stage" | tee work/r9/final/identity.log
mv -f "$stage" out/mv.mp4
