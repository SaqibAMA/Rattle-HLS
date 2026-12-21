FROM --platform=linux/amd64 alpine:3.20
RUN sed -i 's|http://|https://|' /etc/apk/repositories && apk add --no-cache ffmpeg
COPY build/hls_server /usr/local/bin/hls_server
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
