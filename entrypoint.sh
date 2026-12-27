#!/bin/sh
set -euf
video=$1
port=${2:-8080}
out=$(mktemp -d)

vcodec=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 "$video")
acodec=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$video" || true)

if [ "$vcodec" = h264 ]; then vopts="-c:v copy"; else vopts="-c:v libx264 -preset veryfast -pix_fmt yuv420p -force_key_frames expr:gte(t,n_forced*4)"; fi
if [ -z "$acodec" ]; then aopts="-an"; elif [ "$acodec" = aac ]; then aopts="-c:a copy"; else aopts="-c:a aac"; fi

ffmpeg -v error -y -i "$video" -map 0:v:0 -map '0:a:0?' $vopts $aopts \
  -f hls -hls_time 4 -hls_playlist_type vod -hls_list_size 0 \
  -hls_segment_filename "$out/seg%05d.ts" "$out/stream.m3u8"

cat > "$out/index.html" <<'HTML'
<!doctype html>
<meta charset="utf-8">
<title>stream</title>
<style>body{margin:0;background:#000}video{width:100vw;height:100vh}</style>
<video id="v" controls autoplay muted></video>
<script src="https://cdn.jsdelivr.net/npm/hls.js@1"></script>
<script>
var v = document.getElementById('v');
if (v.canPlayType('application/vnd.apple.mpegurl')) {
  v.src = 'stream.m3u8';
} else if (window.Hls && Hls.isSupported()) {
  var hls = new Hls();
  hls.loadSource('stream.m3u8');
  hls.attachMedia(v);
}
</script>
HTML

echo "serving on http://localhost:$port/"
exec hls_server "$out" "$port"
