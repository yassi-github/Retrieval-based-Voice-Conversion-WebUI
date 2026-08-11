FROM nvidia/cuda:12.6.0-devel-ubuntu24.04

WORKDIR /app

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y python3.12 python3.12-venv python3.12-dev ffmpeg unzip libsndfile1 libportaudio2

COPY . .
RUN chown -R ubuntu:ubuntu .

USER ubuntu
RUN python3.12 -m venv .venv && . .venv/bin/activate && python -m pip install --upgrade pip setuptools wheel

ENV VIRTUAL_ENV=/app/.venv
ENV PATH="/app/.venv/bin:${PATH}"

# NVIDIA GPUs before the RTX 50 series
RUN python -m pip install torch==2.7.1+cu118 torchaudio==2.7.1+cu118 --index-url https://download.pytorch.org/whl/cu118 --extra-index-url https://pypi.org/simple && python -m pip install -r requirments_cu118_py312.txt

# download models
RUN hf download lj1995/VoiceConversionWebUI --revision main --include "hubert_base/*" --local-dir assets \
	&& hf download lj1995/VoiceConversionWebUI rmvpe.pt --revision main --local-dir assets/rmvpe \
	&& hf download lj1995/VoiceConversionWebUI --revision main --include "pretrained/*" --include "pretrained_v2/*" --local-dir assets \
	&& hf download lj1995/VoiceConversionWebUI mute.zip --revision main --local-dir .model-downloads \
	&& python -m zipfile -e .model-downloads/mute.zip logs \
	&& hf download lj1995/VoiceConversionWebUI --revision main --include "pymss_weights/*" --local-dir assets

EXPOSE 7865
CMD ["python", "webui.py", "--noautoopen"]
