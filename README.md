# Rattle HLS

A small HLS video streaming server written in [Rattle](https://github.com/anthropics/rattle), Anthropic's Rust-like language for verified programs.

Give it a video. ffmpeg cuts it into an HLS playlist, and a 1 MB static binary compiled from [one Rattle file](src/main.rt) serves it to your browser.

> [!WARNING]
> This is an experiment, not a production server. It is built with `--unproved`, so nothing about it is verified. Rattle makes no guarantees for such builds, not even memory safety. It has no TLS, authentication, timeouts or connection limit, so keep it on localhost.

## Quick start

You need Docker, Git and Bash. Everything is compiled and run in containers.

```sh
git clone https://github.com/SaqibAMA/Rattle-HLS
cd Rattle-HLS
./build.sh
docker build --platform linux/amd64 -t rattle-hls .
./hls-serve /path/to/video.mp4 [port]
```

Then open `http://localhost:8080/`. Safari plays the stream natively, and other browsers load hls.js from a CDN.

The first build is slow: about 35 minutes with 14 cores and 16 GB of memory given to Docker. Rattle only targets x86-64 Linux, so on Apple Silicon the server runs under Docker's emulation.

## How it works

- [`src/main.rt`](src/main.rt) is the server: `hls_server <dir> [port]`, HTTP/1.1, GET only, one thread per connection. It uses Rattle's Rust dialect and standard library, with no other dependencies.
- [`entrypoint.sh`](entrypoint.sh) runs ffmpeg to make a VOD playlist with segments of about 4 seconds. H.264 video and AAC audio are copied, so those segments can run longer, and anything else is transcoded.
- [`build.sh`](build.sh) fetches a pinned Rattle commit, builds AnTT (Rattle's proof assistant) with Cargo, and has AnTT run Rattle's reference compiler. That avoids the four to six hours it takes to bootstrap the full Rattle compiler.
- [`tools/system-calls.txt`](tools/system-calls.txt) is spliced into the reference front end, which otherwise lacks the system calls that sockets need.

## Limitations

- Video on demand only: no live streams and no adaptive bitrate.
- No range requests, keep-alive or HEAD.
- Each file is read into memory before it is sent.

## License

[Apache 2.0](LICENSE), the same as Rattle.

This is a personal project and is not affiliated with Anthropic.
