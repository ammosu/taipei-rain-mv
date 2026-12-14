#!/usr/bin/env bash
set -euo pipefail
export TMPDIR="$PWD/work" XDG_CACHE_HOME="$PWD/work"
movie=${1:-out/mv.mp4}
d=work/r9/final
mkdir -p "$d/full"
ffmpeg -nostdin -v error -y -ss 18 -t 10.25 -i "$movie" -an -filter_complex "
[0:v]setpts=PTS+18/TB,split=5[a][b][c][d][e];
[a]select='between(n,15,300)*not(mod(n-15,15))',split=2[full][grid];
[full]scale=in_color_matrix=bt709,format=rgb24[fg];
[grid]scale=270:480:flags=lanczos:in_color_matrix=bt709,format=rgb24,drawtext=font=monospace:fontsize=15:fontcolor=white:box=1:boxcolor=black@0.52:boxborderw=5:x=13:y=13:text='%{eif\:floor(t)\:d}.%{eif\:mod(round(t*10)\,10)\:d} s',tile=5x4:nb_frames=20:padding=3:color=0x111824[sheet];
[b]select='eq(n,109)+eq(n,113)+eq(n,117)+eq(n,121)+eq(n,125)+eq(n,128)+eq(n,132)+eq(n,138)+eq(n,168)+eq(n,193)+eq(n,218)+eq(n,265)',crop=752:490:328:737,scale=480:-1:flags=lanczos:in_color_matrix=bt709,format=rgb24,drawtext=font=monospace:fontsize=14:fontcolor=white:box=1:boxcolor=black@0.53:boxborderw=4:x=12:y=12:text='%{eif\:floor(t)\:d}.%{eif\:mod(round(t*1000)\,1000)\:d\:3} s',tile=3x4:nb_frames=12:padding=2:color=0x111824[grip];
[c]select='between(n,135,240)*not(mod(n-135,15))',crop=584:702:210:22,scale=316:-1:flags=lanczos:in_color_matrix=bt709,format=rgb24,drawtext=font=monospace:fontsize=14:fontcolor=white:box=1:boxcolor=black@0.53:boxborderw=4:x=12:y=12:text='%{eif\:floor(t)\:d}.%{eif\:mod(round(t*10)\,10)\:d} s',tile=4x2:nb_frames=8:padding=2:color=0x111824[steam];
[d]select='eq(n,13)+eq(n,14)+eq(n,24)+eq(n,29)+eq(n,31)+eq(n,126)+eq(n,128)+eq(n,130)+eq(n,254)+eq(n,256)+eq(n,277)+eq(n,279)+eq(n,282)+eq(n,288)+eq(n,289)',scale=234:416:flags=lanczos:in_color_matrix=bt709,format=rgb24,drawtext=font=monospace:fontsize=14:fontcolor=white:box=1:boxcolor=black@0.53:boxborderw=4:x=12:y=12:text='%{eif\:floor(t)\:d}.%{eif\:mod(round(t*1000)\,1000)\:d\:3} s',tile=5x3:nb_frames=15:padding=2:color=0x111824[cuts];
[e]select='between(n,108,139)',crop=720:448:360:760,scale=270:168:flags=lanczos:in_color_matrix=bt709,format=rgb24,tile=4x8:nb_frames=32:padding=2:color=0x111824[reach]" \
 -map '[fg]' -fps_mode passthrough -frame_pts 1 -threads 4 "$d/full/%04d.png" \
 -map '[sheet]' -frames:v 1 "$d/latte.png" -map '[grip]' -frames:v 1 "$d/grip.png" \
 -map '[cuts]' -frames:v 1 "$d/cuts.png" -map '[steam]' -frames:v 1 "$d/steam.png" \
 -map '[reach]' -frames:v 1 "$d/reach.png"
# 18.8 至 27.3 秒的完整 GOP。原始視訊有兩格解碼延遲，依 DTS 切在 8.5 - 2/30 秒。
ffmpeg -nostdin -v error -y -ss 18.8 -t 8.433333 -i "$movie" -ss 18.8 -t 8.50 -i "$movie" \
 -map 0:v:0 -map 1:a:0 -c copy -movflags +faststart "$d/review.mp4"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$d/review.mp4")" = 255
