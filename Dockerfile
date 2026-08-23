FROM nvidia/cuda:12.6.0-devel-ubuntu24.04

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y ffmpeg unzip libsndfile1 libportaudio2

USER ubuntu

COPY --from=ghcr.io/astral-sh/uv:0.12-trixie-slim /usr/local/bin/uv /usr/local/bin/uvx /bin/
COPY ./entrypoint.sh /

EXPOSE 7865
ENTRYPOINT ["/entrypoint.sh"]
