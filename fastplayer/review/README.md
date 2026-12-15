# 審査・操作確認用サンプル

2026-11-19作成。自作の図形・文字と合成音だけを使用する。利用者の原本やGoogle認証情報は含めない。確認用動画・スクリーンショット作成への利用を許可する。

`draw-demo.swift` が映像原画の生成元。macOSで `swift draw-demo.swift demo.png` を実行し、FFmpegで20秒・30fps、H.264/AACへ変換した。図形に緩やかなズームと低音量の220Hz合成音を加えている。キー間隔は30フレーム、映像1920×1080、音声48kHz。第三者のコンテンツは使わない。

この動画は性能・画質・同期の網羅試験用素材ではない。App Store掲載画像では最新のアプリで実際に再生した画面を撮影する。

再生成例（FFmpegは別途用意）：

```sh
swift draw-demo.swift demo.png
ffmpeg -loop 1 -i demo.png -f lavfi -i 'sine=frequency=220:sample_rate=48000' -t 20 -vf 'scale=1920:1080,zoompan=z=min(zoom+0.00004\,1.04):d=1:s=1920x1080:fps=30' -af 'volume=0.03,afade=t=in:d=1,afade=t=out:st=19:d=1' -c:v libx264 -preset fast -crf 23 -pix_fmt yuv420p -g 30 -c:a aac -b:a 96k -movflags +faststart FastPlayer-sample.mp4
```

## 4K部分ズーム用の追加サンプル

2026-12-15作成。自作の山並みとゴンドラを毎フレーム別々に動かす。3840×2160、16秒、30fps、BT.709 SDR、H.264 High 5.1、AAC 48kHz。8秒付近の車体の小さな文字と斜線が比較対象。ブラウザー用の静止画は8秒のフレームを縮小したもの。映像・音声とも審査や操作確認に利用できる。公開するのはMP4とプレビュー用JPEG、生成手順と描画コードのみ。実アカウントの保護動画や鍵は含めない。

既存ファイルを上書きせず、一時ディレクトリに再生成する手順（macOS、Swift、FFmpeg 9.0.2で確認）。

```sh
T=$(mktemp -d "${TMPDIR%/}/fp-review4k.XXXXXXXX")
swift draw-4k.swift "$T"
ffmpeg -v error -nostdin -n -framerate 30 -loop 1 -i "$T/ridge.png" -framerate 30 -loop 1 -i "$T/cabin.png" \
 -f lavfi -i 'aevalsrc=0.009*sin(2*PI*220*t)+0.007*sin(2*PI*330*t)+0.006*sin(2*PI*440*t):s=48000:d=16' \
 -filter_complex '[0:v]format=rgb24,crop=3840:2160:2*n:0[bg];[bg][1:v]overlay=x=1440+2*(n-1)-320:y=788-floor((n-1)/2):format=rgb,scale=in_transfer=iec61966-2-1:out_transfer=bt709:out_primaries=bt709:out_color_matrix=bt709:out_range=tv,format=yuv420p,setsar=1[v]' \
 -map '[v]' -map 2:a -af 'afade=t=in:d=1,afade=t=out:st=14:d=2' -t 16 \
 -c:v libx264 -threads 6 -profile:v high -level:v 5.1 -crf 16 -preset veryfast -g 30 -keyint_min 30 -sc_threshold 0 \
 -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv -video_track_timescale 30000 \
 -c:a aac -b:a 96k -movflags +faststart -map_metadata -1 "$T/FastPlayer-4K.mp4"
ffmpeg -v error -ss 8 -i "$T/FastPlayer-4K.mp4" -frames:v 1 -vf scale=960:540 -q:v 2 "$T/alpine.jpg"
```
