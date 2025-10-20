# Virtual RTSP Streaming Service

This project sets up a containerized RTSP streaming service using MediaMTX and FFmpeg to stream `.mp4` video files over RTSP. It automatically generates a configuration based on videos in a mounted directory and provides access to streams via RTSP, a web interface (optional), and an API (optional).

## Prerequisites

- **Docker**: Ensure Docker is installed and running.
- **Docker Compose**: Required to orchestrate the service.
- **Video Files**: Place `.mp4` video files in a `./videos` directory.

## Project Structure

- `./videos`: Directory for `.mp4` video files (mounted to `/videos` in the container).
- `Dockerfile`: Builds the container image using Alpine Linux, FFmpeg, and MediaMTX.
- `docker-compose.yml`: Defines the service configuration, including ports, volumes, and network.
- `config.yml`: Configuration file for MediaMTX (auto-generated or mounted to `/config.yml`).
- `start-streams.sh`: Script to generate the MediaMTX configuration and start FFmpeg streams.

## Setup Instructions

1. **Clone the Repository**

   ```bash
   git clone <repository-url>
   cd <repository-directory>
   ```

2. **Prepare Video Files**
   Place your `.mp4` video files in the `./videos` directory. Ensure the directory exists:

   ```bash
   mkdir -p videos
   ```

3. **Build and Run the Service**
   Run the following command to build and start the container:

   ```bash
   docker-compose up -d --build
   ```

   This will:

   - Build the Docker image based on the `Dockerfile`.
   - Start the `virtual-rtsp` container.
   - Mount the `./videos` directory and `config.yml`.
   - Expose ports for RTSP (8554), web interface (8888).

4. **Verify the Service**
   - Check container logs to see active streams:
     ```bash
     docker logs virtual-rtsp
     ```
   - You should see a summary of active RTSP streams, e.g.:
     ```
     Active RTSP Streams:
      • rtsp://virtual-rtsp:8554/video1
      • rtsp://virtual-rtsp:8554/video2
     Total: 2 stream(s)
     ```

## Accessing Streams

- **RTSP Streams**: Each `.mp4` file in `./videos` is streamed at `rtsp://<host>:8554/<filename>`, where `<filename>` is the video file name without the `.mp4` extension.

  - Example: For `video1.mp4`, the stream URL is `rtsp://localhost:8554/video1`.
  - Use a media player like VLC to view streams:
    ```bash
    vlc rtsp://localhost:8554/<filename>
    ```

- **Web Interface (Optional)**: Access the MediaMTX web interface at `http://localhost:8888` for stream monitoring.

## Configuration Details

- **Video Processing**: FFmpeg streams videos with:

  - Resolution: Scaled to 720p (maintaining aspect ratio).
  - Frame Rate: 25 fps.
  - Codec: H.264 with `veryfast` preset and `zerolatency` tuning.
  - Bitrate: 1200k (max 1500k).
  - Transport: TCP for RTSP stability.

- **Auto-Generated Config**: The `start-streams.sh` script generates `/config.yml` based on `.mp4` files in `/videos`. Each video is configured as an RTSP source with `sourceOnDemand: no`.

- **Volumes**:

  - `./videos:/videos`: Mounts local video files to the container.
  - `./config.yml:/config.yml`: Mounts or auto-generates the MediaMTX configuration.

- **Ports**:

  - `8554`: RTSP streaming.
  - `8888`: Web interface (optional).

- **Restart Policy**: The container restarts automatically (`unless-stopped`) unless explicitly stopped.

## Adding or Updating Videos

1. Add or remove `.mp4` files in the `./videos` directory.
2. Restart the container to regenerate the configuration and streams:
   ```bash
   docker-compose restart
   ```

## Stopping the Service

To stop the service:

```bash
docker-compose down
```

## Troubleshooting

- **No Streams Listed**: Ensure `.mp4` files are present in `./videos` and are valid.
- **Port Conflicts**: Verify ports 8554 and 8888 are not in use.
- **Logs**: Check logs for errors:
  ```bash
  docker logs virtual-rtsp
  ```

## Notes for Developers

- **Custom Configuration**: You can provide a custom `config.yml` in the project root instead of relying on auto-generation.
- **MediaMTX Version**: Uses `mediamtx_v1.15.1_linux_amd64.tar.gz`. Update the `Dockerfile` if a newer version is needed.
- **FFmpeg Optimization**: The FFmpeg parameters are optimized for low latency and Docker/WSL compatibility. Adjust in `start-streams.sh` if needed.
- **Extending the Service**: Modify `start-streams.sh` to support additional video formats or streaming parameters.
