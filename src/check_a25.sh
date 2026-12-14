#!/usr/bin/env bash
# 比對實際解碼的 Y、Cb、Cr 平面，另查每個 AAC 封包的內容與播放時間。
set -euo pipefail
cd "$(dirname "$0")/.."
export TMPDIR="$PWD/work" XDG_CACHE_HOME="$PWD/work"
movie=${1:-out/mv.mp4}
original=work/r9/base/a25.mp4
dir=work/r9/final
mkdir -p "$dir"
for name in original patched; do
 file=$original
 if [[ $name = patched ]]; then file=$movie; fi
 ffmpeg -v error -nostdin -y -xerror -i "$file" -map 0:v:0 -fps_mode passthrough -f framehash -hash sha256 "$dir/$name.frames"
 ffprobe -v error -select_streams a:0 -show_entries packet=pts,dts,duration,data_hash -show_data_hash sha256 -of csv=p=0 "$file" >"$dir/$name.aac"
 ffprobe -v error -select_streams v:0 -show_entries packet=pts -of csv=p=0 "$file" | sort -n >"$dir/$name.pts"
done
cmp "$dir/original.aac" "$dir/patched.aac"
cmp "$dir/original.pts" "$dir/patched.pts"
test "$(wc -l <"$dir/patched.pts")" = 1774
test "$(grep -c SHA256 "$dir/patched.aac")" = 2773
echo "兩版的 2,773 個 AAC 封包、音訊時間戳和影格顯示時間一致。"
paste "$dir/original.frames" "$dir/patched.frames" | awk '
 !/^#/ {
  if(NF!=12 || $3+0!=n || $9+0!=n || $5+0!=3110400 || $11+0!=3110400) bad++
  if(n<564 || n>=829){
   if($6!=$12){if(!diff)print "非拿鐵區發生變更",n;diff++}
   else same++
  } else if ($6!=$12) changed++
  n++
 }
 END{
  printf "%d 格，替換範圍 564–828（含兩端混接），其中 %d 格有異。其他 %d 格逐像素相同，範圍外 %d 格不同。\n",n,changed,same,diff
  exit !(n==1774&&same==1509&&!diff&&!bad&&changed>0)
 }'
