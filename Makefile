SHELL := /bin/bash
.DELETE_ON_ERROR:
export TMPDIR := $(CURDIR)/work
export XDG_CACHE_HOME := $(CURDIR)/work
CXXFLAGS := -O3 -std=c++20 -Wall
FF := ffmpeg -nostdin -loglevel error -y
MOVIE ?= out/mv.mp4
cut = $(shell awk '$$2=="$(1)" {print $$3}' src/cuts.inc)
FRAMES := $(call cut,MOVIE_END)
SAMPLES := $(call cut,SONG_SAMPLES)
SECONDS_AUDIO := $(shell awk 'BEGIN{printf "%.6f",$(SAMPLES)/48000}')
RIVER_FRAME := $(call cut,RIVER_IN)
LAST_TRACK := $(call cut,TRACK_END)
AUDIO_FX := volume=1.12dB,aresample=192000,alimiter=limit=0.80:attack=5:release=80:level=false:latency=true,aresample=48000,atrim=end_sample=$(SAMPLES)
SHADERS := $(addprefix work/,$(addsuffix .spv,world lens blur color transition))
.PHONY: all movie check inspect subs sync verify sheet
all: work/render work/endtime work/rig.bin work/art.bin work/grip.bin work/master.m4a work/analysis.txt work/subbeats.csv $(SHADERS)
work:
	mkdir -p work
work/endtime: src/endtime.cpp src/cuts.inc | work
	g++ $(CXXFLAGS) $< -o $@
work/render: src/render.cpp src/retime.hpp src/animation.inc src/cuts.inc src/edits.hpp src/rig.inc | work
	g++ $(CXXFLAGS) $< -o $@ -lvulkan
work/art: src/art.cpp src/latte_art.hpp src/rig.inc src/turn_art.hpp src/back_art.hpp | work
	g++ $(CXXFLAGS) $< -o $@ $$(pkg-config --cflags --libs freetype2)
work/art.bin work/grip.bin &: work/art
	./work/art
work/music: src/music.cpp src/fft.hpp src/cuts.inc | work
	g++ $(CXXFLAGS) $< -o $@
work/song.raw: audio/song.flac | work
	$(FF) -i $< -ac 1 -ar 48000 -f f32le $@
work/music.bin work/beats.csv work/subbeats.csv work/analysis.txt &: work/music work/song.raw
	./work/music > work/analysis.txt
work/motion: src/motion.cpp src/retime.hpp src/animation.inc src/walk.hpp src/rig.inc src/cuts.inc | work
	g++ $(CXXFLAGS) $< -o $@
work/rig.bin: work/motion work/music.bin work/beats.csv
	./work/motion
work/mix.raw: audio/song.flac Makefile | work
	$(FF) -i $< -ar 48000 -ac 2 -f f32le $@
work/master.m4a: work/mix.raw Makefile | work
	$(FF) -ar 48000 -ac 2 -f f32le -i $< -af "$(AUDIO_FX)" -ar 48000 -c:a aac -b:a 320k -movie_timescale 48000 $@
work/%.spv: src/%.comp src/animation.inc src/common.glsl src/quay.glsl src/quay.inc src/parallax.glsl src/railcam.glsl src/drive.glsl src/streetcamera.glsl src/bridge.glsl src/table.glsl src/rig.inc src/cuts.inc | work
	glslc -I src $< -o $@
work/lens.spv: src/handrail.glsl src/atmosphere.glsl src/coffee.glsl src/grip.glsl src/grip.inc src/portrait.glsl src/cloth.glsl src/umbrella.glsl src/turn.glsl src/back.glsl src/taxi.glsl
work/world.spv: src/city.glsl src/shop.glsl src/crossing.glsl src/river.glsl src/intro.glsl
movie: all
	./export.sh
check:
	bash scripts/check_export.sh "$(MOVIE)"
work/inspect: src/inspect.cpp src/cuts.inc src/edits.hpp | work
	g++ $(CXXFLAGS) $< -o $@
inspect: work/inspect
	set -o pipefail; $(FF) -i "$(MOVIE)" -an -vf 'scale=270:480:flags=area,format=gray' -f rawvideo - | ./work/inspect
work/subcheck: src/subcheck.cpp src/cuts.inc src/voicecues.hpp | work
	g++ $(CXXFLAGS) $< -o $@
subs: work/subcheck
	set -o pipefail; $(FF) -f lavfi -i 'color=c=black:s=1080x1920:r=30:d=$(SECONDS_AUDIO)' -vf 'ass=src/lyrics.ass,format=gray' -f rawvideo - | ./work/subcheck
work/sync: src/sync.cpp src/cuts.inc src/voicecues.hpp | work
	g++ $(CXXFLAGS) $< -o $@
sync: work/sync work/song.raw
	set -o pipefail; $(FF) -i "$(MOVIE)" -map 0:a:0 -ac 1 -ar 48000 -t $(SECONDS_AUDIO) -f f32le - | ./work/sync
verify: check inspect subs proof sync contact grip
.PHONY: grip latte
work/gripcheck: src/gripcheck.cpp src/grip.inc src/cuts.inc src/edits.hpp | work
	g++ $(CXXFLAGS) $< -o $@
grip: work/gripcheck
	./work/gripcheck
# 每半秒抽一張已燒字的成片。時間標記只加在檢查圖上。
latte: | work
	mkdir -p work/r8/final
	$(FF) -ss 32 -t 8.1 -i "$(MOVIE)" -an -vf "setpts=PTS+32/TB,select='between(n,30,240)*not(mod(n-30,15))',scale=306:544:flags=lanczos:in_color_matrix=bt709,format=rgb24,drawtext=font=monospace:fontsize=16:fontcolor=white:box=1:boxcolor=black@0.56:boxborderw=5:x=13:y=13:text='%{eif\:floor(t)\:d}.%{eif\:mod(round(t*10)\,10)\:d} s',tile=5x3:nb_frames=15:padding=4:color=0x121420" -frames:v 1 work/r8/final/latte.png
# 從已封裝的成片取樣，各段均含燒入畫面的字幕與最終調色。
sheet: | work
	$(FF) -i "$(MOVIE)" -an -vf "select='eq(n,28)+eq(n,80)+eq(n,191)+eq(n,280)+eq(n,361)+eq(n,482)+eq(n,717)+eq(n,862)+eq(n,935)+eq(n,1036)+eq(n,1135)+eq(n,1214)+eq(n,1281)+eq(n,1348)+eq(n,1446)+eq(n,1512)+eq(n,1562)+eq(n,1621)+eq(n,1685)+eq(n,1774)+eq(n,1830)+eq(n,1885)+eq(n,1957)+eq(n,2005)+eq(n,2076)',scale=288:512:flags=lanczos:in_color_matrix=bt709,tile=5x5" -frames:v 1 work/overview.png
.PHONY: contact
work/contact: src/contact.cpp src/cuts.inc src/rig.inc | work
	g++ $(CXXFLAGS) $< -o $@
contact: work/contact work/rig.bin
	./work/contact
.PHONY: track
work/quaycheck: src/quaycheck.cpp src/retime.hpp src/animation.inc src/cuts.inc src/quay.inc | work
	g++ $(CXXFLAGS) $< -o $@
track: work/quaycheck
	set -o pipefail; $(FF) -i "$(MOVIE)" -an -vf 'trim=start_frame=$(RIVER_FRAME):end_frame=$(shell echo $$(($(LAST_TRACK)+1))),scale=1080:1920:in_color_matrix=bt709,format=rgb24' -fps_mode passthrough -f rawvideo - | ./work/quaycheck
.PHONY: shelter
work/shelter: src/shelter.cpp src/retime.hpp src/animation.inc src/quay.inc src/rig.inc src/cuts.inc | work
	g++ $(CXXFLAGS) $< -o $@
shelter: work/shelter work/rig.bin
	set -o pipefail; $(FF) -i "$(MOVIE)" -an -vf 'trim=start_frame=$(RIVER_FRAME):end_frame=$(shell echo $$(($(LAST_TRACK)+1))),scale=1080:1920:in_color_matrix=bt709,format=rgb24' -fps_mode passthrough -f rawvideo - | ./work/shelter
.PHONY: vocals
work/vocals: src/vocals.cpp src/fft.hpp src/cuts.inc | work
	g++ $(CXXFLAGS) $< -o $@
vocals: work/vocals audio/song.flac
	set -o pipefail; $(FF) -i audio/song.flac -ac 2 -ar 48000 -f f32le - | ./work/vocals
	for f in work/spectrum-*.ppm; do $(FF) -i "$$f" "$${f%.ppm}.png"; done

# 與 v5 lite 一樣使用 x264 slow / CRF 26，音軌從混音直接壓一次。
# AAC 128k 解碼峰值較高，另留限幅餘量。
.PHONY: lite
work/lite.m4a: work/mix.raw Makefile | work
	$(FF) -ar 48000 -ac 2 -f f32le -i $< -af "$(subst limit=0.80,limit=0.76,$(AUDIO_FX))" -ar 48000 -c:a aac -b:a 128k -movie_timescale 48000 $@
lite: work/lite.m4a work/sync work/endtime
	test "$$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$(MOVIE)")" = "$(FRAMES)"
	$(FF) -i "$(MOVIE)" -i work/lite.m4a -map 0:v:0 -map 1:a:0 -vf 'scale=540:960:flags=lanczos:in_color_matrix=bt709:out_color_matrix=bt709:in_range=tv:out_range=tv,setsar=1' -c:v libx264 -preset slow -crf 26 -pix_fmt yuv420p -profile:v high -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv -c:a copy -movie_timescale 48000 -video_track_timescale 48000 -movflags +faststart work/lite.new.mp4
	./work/endtime work/lite.new.mp4
	test "$$(ffprobe -v error -select_streams v:0 -show_entries stream=time_base,duration_ts -of csv=p=0 work/lite.new.mp4)" = "1/48000,$(SAMPLES)"
	test "$$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height,r_frame_rate,nb_frames -of csv=p=0 work/lite.new.mp4)" = "540,960,30/1,$(FRAMES)"
	test "$$(ffprobe -v error -select_streams a:0 -show_entries stream=duration_ts -of csv=p=0 work/lite.new.mp4)" = "$(SAMPLES)"
	$(MAKE) sync MOVIE=work/lite.new.mp4
	mv -f work/lite.new.mp4 out/mv_v6_lite.mp4

.PHONY: proof
work/proof: src/proof.cpp src/cuts.inc src/voicecues.hpp | work
	g++ $(CXXFLAGS) $< -o $@
proof: work/proof subs
	set -o pipefail; $(FF) -i "$(MOVIE)" -f lavfi -i 'color=c=black:s=1080x1920:r=30:d=$(SECONDS_AUDIO)' -filter_complex '[0:v]crop=1080:160:0:1460[p];[1:v]ass=src/lyrics.ass,crop=1080:160:0:1460[m];[p][m]vstack=inputs=2:shortest=1,format=gray' -an -f rawvideo - | ./work/proof

# 十句起音當格對照頻譜，單獨輸出的 QA 圖。
.PHONY: timing
work/timing: src/timing.cpp src/voicecues.hpp | work
	g++ $(CXXFLAGS) $< -o $@ $$(pkg-config --cflags --libs freetype2)
timing: work/timing vocals proof
	set -o pipefail; frames=$$(awk -F, 'NR>1 {printf "%seq(n,%d)",(NR==2?"":"+"),$$2}' work/burn.csv); \
	$(FF) -i "$(MOVIE)" -an -vf "select='$$frames',crop=1080:150:0:1474,scale=720:100:flags=lanczos:in_color_matrix=bt709,format=rgb24" -fps_mode passthrough -f rawvideo - | ./work/timing
	$(FF) -i work/timing.ppm -frames:v 1 work/timing.png
