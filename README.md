# 台北的雨：純程式碼渲染的 MV

一支 9:16 直式 MV，**所有畫面都由 C++20＋Vulkan compute＋GLSL 程式即時算出來**：沒有載入任何外部圖片、影片、3D 模型或貼圖，也沒有使用生圖、生影片模型。人物、傘、小黃、紙杯都是貝茲曲線畫的，只有招牌文字用 FreeType 排字。

程式由 GPT-6.3 Astra（透過 Codex CLI）從零撰寫，再依人工回饋迭代了 9 輪，開發過程記在 [docs/DEVLOG.md](docs/DEVLOG.md)（裡面提到的 `work/` 檢查圖檔沒有收進 repo，執行對應的 make 目標就會重新產生）。

成片請看 [Releases](../../releases)。

## 兩個版本

| 分支 | 歌曲 | 長度 |
|---|---|---|
| `main` | YuE2（`m-a-p/YuE2-3B`）演唱 | 71 秒 |
| `ace-a25` | ACE Music V1 Flash 演唱 | 59 秒 |

兩個分支畫面相同，剪接點、字幕與對拍依各自的歌重新對時。歌詞在 [lyrics_A.txt](lyrics_A.txt)。

## 技術重點

- **渲染**：無視窗 Vulkan compute 管線，每格在快門區間累加 24 次取樣做動態模糊，加上景深、玻璃雨珠折射、濕地反射、泛光、色調曲線與顆粒
- **人物動畫**：以每秒 240 步模擬慣性與跟隨；行人步態有腳掌接地檢查（`make contact`）
- **音樂對時**：程式自己分析節拍、段落與人聲起音，用來對齊剪接點和字幕
- **驗證**：`make verify` 會跑畫面、字幕、音畫同步、接觸與握杯等檢查

## 建置

需要 GPU（Vulkan）、g++（C++20）、pkg-config、Vulkan 開發檔、glslc、FreeType、Noto Sans CJK TC／Noto Serif CJK TC 字型，以及支援 libass 與 libx264 的 FFmpeg。開發時用的是 Ubuntu 26.04＋RTX 4090。

```bash
make -j8 all                 # 編譯程式、shader，分析音樂、產生圖層與動作
./preview.sh 0 1 1 8 540 40  # 預覽：輸出第 40 秒的畫格到 work/p00.png
./export.sh                  # 完整輸出 out/mv.mp4
make check                   # 檢查解析度、fps、bt709、響度與真峰值
```

## 授權

- **程式碼**：MIT（見 [LICENSE](LICENSE)）
- **歌曲**（`audio/song.flac`）：由 AI 模型生成，使用時請遵守各模型權重的授權：
  - `main`：YuE2，權重 [CC BY-NC 4.0（附創作者額外授權）](https://github.com/multimodal-art-projection/YuE)，**不可商用**
  - `ace-a25`：[ACE Music V1 Flash](https://github.com/ACE-Music/ACE-Music-V1-Flash)，權重 ACE Music v1 Flash Community License
- **歌詞**：原創，由 AI 撰寫後經 agy（Gemini 4 Neon）改寫
