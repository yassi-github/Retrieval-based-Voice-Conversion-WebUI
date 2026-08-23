#!/bin/bash

set -e

if [[ ! -e pyproject.toml ]]; then
    printf 'ERROR: pyproject.toml not found on current directory. CWD: %s\n' "$(pwd)"
    exit 1
fi

uv sync

hf() {
    uv run hf "$@"
}
hf download lj1995/VoiceConversionWebUI --revision main --include "hubert_base/*" --local-dir assets
hf download lj1995/VoiceConversionWebUI rmvpe.pt --revision main --local-dir assets/rmvpe
hf download lj1995/VoiceConversionWebUI --revision main --include "pretrained/*" --include "pretrained_v2/*" --local-dir assets
hf download lj1995/VoiceConversionWebUI mute.zip --revision main --local-dir .model-downloads
uv run python -m zipfile -e .model-downloads/mute.zip logs
hf download lj1995/VoiceConversionWebUI --revision main --include "pymss_weights/*" --local-dir assets

exec uv run python webui.py
