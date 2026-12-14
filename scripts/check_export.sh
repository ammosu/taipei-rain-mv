#!/usr/bin/env bash
# 成片檢查：bash check_export.sh OUT.mp4
# 解析度 1080x1920（直式）或 1920x1080（橫式）、30fps、bt709 色彩標記、響度 −14±1 LUFS、true peak ≤ −1 dBTP、超過 1 秒的靜音段。
# 任一項不合格 exit 1。
set -uo pipefail
f="${1:?用法：check_export.sh OUT.mp4}"
fail=0
ok()  { echo "  ✓ $*"; }
bad() { echo "  ✗ $*"; fail=1; }

# 用 key=value 讀：csv 的欄位順序是 ffprobe 內部順序，不是 show_entries 寫的順序
eval "$(ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height,r_frame_rate,color_space,color_primaries,color_transfer \
  -of default=nw=1 "$f" | sed -E 's/^([a-z_]+)=(.*)$/\1="\2"/')"
w=$width h=$height fps=$r_frame_rate cs=$color_space prim=$color_primaries trc=$color_transfer
[[ "$w x $h" == "1080 x 1920" || "$w x $h" == "1920 x 1080" ]] && ok "解析度 ${w}x${h}" || bad "解析度 ${w}x${h}（要 1080x1920 或 1920x1080）"
[[ "$fps" == "30/1" ]] && ok "fps $fps" || bad "fps $fps（要 30/1）"
[[ "$cs/$prim/$trc" == "bt709/bt709/bt709" ]] && ok "色彩 bt709" || bad "色彩標記 $cs/$prim/$trc（要 bt709/bt709/bt709）"

stats=$(ffmpeg -nostats -hide_banner -i "$f" -map 0:a -af ebur128=peak=true -f null - 2>&1 | sed -n '/Summary/,$p')
lufs=$(awk '/I:/ {print $2; exit}' <<<"$stats")
tp=$(awk '/Peak:/ {print $2; exit}' <<<"$stats")
awk -v x="$lufs" 'BEGIN{exit !(x>=-15 && x<=-13)}' && ok "響度 $lufs LUFS" || bad "響度 $lufs LUFS（要 −14±1）"
awk -v x="$tp" 'BEGIN{exit !(x<=-1)}' && ok "true peak $tp dBTP" || bad "true peak $tp dBTP（要 ≤ −1）"

# 背景音樂墊底，所以門檻用 −45 dB：低於這個且超過 1 秒＝真的沒聲音
sil=$(ffmpeg -nostats -hide_banner -i "$f" -map 0:a -af silencedetect=noise=-45dB:d=1 -f null - 2>&1 | grep -c silence_start)
[[ "$sil" == 0 ]] && ok "沒有超過 1 秒的靜音" || bad "有 $sil 段超過 1 秒的靜音"

exit $fail
