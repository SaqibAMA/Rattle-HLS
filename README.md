# rattle-hls

An HLS streaming server written in [Rattle](https://github.com/anthropics/rattle). `hls_server <dir> [port]` is a static HTTP/1.1 file server (GET only, one thread per connection). `entrypoint.sh` uses ffmpeg inside the container to cut a video into a VOD HLS playlist, then runs `hls_server` on it.

Everything runs in Docker as linux/amd64 (Rattle only targets x86-64 Linux).

## Build

```sh
./build.sh
docker build --platform linux/amd64 -t rattle-hls .
```

`build.sh` clones Rattle into `build/rattle-src`, builds AnTT with Cargo in a container, and uses AnTT's stage-1 reference compiler (`reference/stage0/stage0.sh`) to compile `src/main.rt` with the standard library into `build/hls_server`. This skips the 4 to 6 hour self-hosting bootstrap and takes roughly 35 minutes on 14 cores. `tools/system-calls.txt` is spliced into the reference front end because it only knows 16 system calls and sockets need more.

## Run

```sh
./hls-serve /path/to/video.mp4 [port]
```

Open `http://localhost:8080/`. Safari plays the stream natively; other browsers use hls.js from a CDN.
