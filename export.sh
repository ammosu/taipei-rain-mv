#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p work out
export TMPDIR="$PWD/work" __GL_SHADER_DISK_CACHE_PATH="$PWD/work" XDG_CACHE_HOME="$PWD/work"
export VK_DRIVER_FILES=/usr/share/vulkan/icd.d/nvidia_icd.json
stage=work/mv.new.mp4
frames=$(awk '$2=="MOVIE_END"{print $3}' src/cuts.inc)
samples=$(awk '$2=="SONG_SAMPLES"{print $3}' src/cuts.inc)
test "$(ffprobe -v error -select_streams a:0 -show_entries stream=duration_ts -of csv=p=0 audio/song.flac)" = "$samples"
./work/render 0 "$frames" 1 "${1:-24}" | ffmpeg -y -nostdin -hide_banner -loglevel warning \
 -f rawvideo -pixel_format rgba -video_size 1080x1920 -framerate 30 -i - -i work/master.m4a \
 -map 0:v -map 1:a -vf 'scale=out_color_matrix=bt709:out_range=tv,setsar=1/1,format=yuv420p,ass=src/lyrics.ass,setparams=range=limited:color_primaries=bt709:color_trc=bt709:colorspace=bt709' \
 -c:v libx264 -preset "${2:-slow}" -crf "${3:-16}" -pix_fmt yuv420p -profile:v high -x264-params colorprim=bt709:transfer=bt709:colormatrix=bt709 \
 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv \
 -c:a copy -movie_timescale 48000 -video_track_timescale 48000 -movflags +faststart "$stage"
./work/endtime "$stage"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=time_base,duration_ts -of csv=p=0 "$stage")" = "1/48000,$samples"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$stage")" = "$frames"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,pix_fmt,r_frame_rate -of csv=p=0 "$stage")" = "h264,yuv420p,30/1"
test "$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate,duration_ts -of csv=p=0 "$stage")" = "aac,48000,$samples"
make -j4 verify MOVIE="$stage" | tee work/last-export.log
mv -f "$stage" out/mv.mp4
