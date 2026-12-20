#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10,<3.13"
# dependencies = [
#   "kokoro>=0.9.4",
#   "torch>=2.6,<2.8",  # newer torch dropped torch.jit.script, which spaCy's transformer plugin needs
#   "soundfile",
#   "numpy",
#   "pip",
#   "en-core-web-sm @ https://github.com/explosion/spacy-models/releases/download/en_core_web_sm-3.8.0/en_core_web_sm-3.8.0-py3-none-any.whl",
# ]
# ///
"""Make a spoken clip for every message in assets/data/messages.json,
with Kokoro (see tool/tts.py). Run on the Mac from the project folder:

    uv run tool/make_message_audio.py             # Lily (bf_lily) by default
    uv run tool/make_message_audio.py bf_emma     # or name another British voice

Writes (all generated, safe to delete and re-run):
    assets/audio/messages/<tier>_NN.m4a
    assets/audio/messages/manifest.json     message text -> file

Re-run after editing messages.json; a test fails until you do.
Messages that contain {stars}/{total}/{max} are skipped (no audio).
"""
import json
import os
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tts import ROOT, pick_voice, speak  # noqa: E402

MESSAGES = os.path.join(ROOT, "assets/data/messages.json")
OUT = os.path.join(ROOT, "assets/audio/messages")
TIERS = ["none", "bronze", "silver", "gold"]


def main():
    voice = pick_voice(sys.argv[1] if len(sys.argv) > 1 else None)
    with open(MESSAGES) as f:
        messages = json.load(f)

    # Build in a side folder and swap it in only when every clip worked,
    # so a failed run never leaves the app without audio.
    new = OUT + ".new"
    shutil.rmtree(new, ignore_errors=True)
    os.makedirs(new)
    print(f"Voice: {voice}")
    manifest = {"voice": voice, "clips": {}}
    with tempfile.TemporaryDirectory() as tmp:
        for tier in TIERS:
            for i, text in enumerate(messages.get(tier, []), 1):
                if "{" in text:
                    print(f"  skipped (has a placeholder): {text}")
                    continue
                if text in manifest["clips"]:
                    continue  # same wording used in two tiers
                name = f"{tier}_{i:02d}.m4a"
                speak(voice, text, os.path.join(new, name), tmp)
                manifest["clips"][text] = name
                print(f"  {name}  {text}")

    with open(os.path.join(new, "manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
    shutil.rmtree(OUT, ignore_errors=True)
    os.rename(new, OUT)
    print(f"Done: {len(manifest['clips'])} clips in {OUT}")


if __name__ == "__main__":
    main()
