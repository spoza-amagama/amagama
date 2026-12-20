"""Shared text-to-speech for the audio scripts: Kokoro, an open model
(Apache 2.0, so the clips may ship in the app), running offline on the Mac.

Default voice: bf_lily (British female). Others to try: bf_emma,
bf_isabella, bf_alice, bm_george, bm_lewis, bm_daniel, bm_fable.
The first run downloads the model (about 330 MB) from Hugging Face.
"""
import os
import subprocess
import sys

import numpy as np
import soundfile as sf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_VOICE = "bf_lily"
SPEED = 0.9  # a little slower for young children
RATE = 24000  # Kokoro's sample rate

_pipeline = None


def pick_voice(requested):
    voice = requested or DEFAULT_VOICE
    if not voice[:3] in ("bf_", "bm_"):
        sys.exit(f"Use a British Kokoro voice (bf_… or bm_…), not {voice!r}")
    return voice


def speak(voice, text, dest, tmp):
    """Writes [text] spoken by [voice] to [dest] (.m4a)."""
    global _pipeline
    if _pipeline is None:
        from kokoro import KPipeline
        _pipeline = KPipeline(lang_code="b", repo_id="hexgrad/Kokoro-82M")  # b = British English
    chunks = [audio for _, _, audio in _pipeline(text, voice=voice, speed=SPEED)]
    audio = np.concatenate([np.asarray(c) for c in chunks])
    audio = np.concatenate([np.zeros(int(RATE * 0.1)), audio, np.zeros(int(RATE * 0.15))])  # soft edges
    wav = os.path.join(tmp, "clip.wav")
    sf.write(wav, audio, RATE)
    subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", wav, dest], check=True)
