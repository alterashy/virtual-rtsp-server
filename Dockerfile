FROM alpine:latest

WORKDIR /

# Install dependencies
RUN apk add --no-cache ffmpeg bash tar

# Copy MediaMTX tarball from local folder
COPY mediamtx_v1.15.1_linux_amd64.tar.gz /tmp/

# Extract MediaMTX directly from archive (no subfolder)
RUN tar -xzf /tmp/mediamtx_v1.15.1_linux_amd64.tar.gz -C /tmp \
    && mv /tmp/mediamtx /mediamtx \
    && chmod +x /mediamtx \
    && rm -rf /tmp/*

# Copy startup script
COPY start-streams.sh /start-streams.sh
RUN chmod +x /start-streams.sh

# Expose RTSP + HTTP ports
EXPOSE 8554 8888

CMD ["/start-streams.sh"]
