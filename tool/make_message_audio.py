#!/usr/bin/env python3
"""Make a spoken clip for every message in assets/data/messages.json,
using the Mac's built-in voices. Run on the Mac from the project folder:

    python3 tool/make_message_audio.py            # Shelley (UK female) by default
    python3 tool/make_message_audio.py Flo        # or name another voice
    say -v '?' | grep en_GB                       # list UK voices

Writes (all generated, safe to delete and re-run):
    assets/audio/messages/<tier>_NN.m4a
    assets/audio/messages/manifest.json     message text -> file

Re-run after editing messages.json; a test fails until you do.
Messages that contain {stars}/{total}/{max} are skipped (no audio).
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MESSAGES = os.path.join(ROOT, "assets/data/messages.json")
OUT = os.path.join(ROOT, "assets/audio/messages")
TIERS = ["none", "bronze", "silver", "gold"]
PREFERRED = ["Serena (Premium)", "Kate (Premium)", "Serena (Enhanced)", "Kate (Enhanced)",
             "Shelley", "Serena", "Kate", "Flo", "Sandy"]
RATE = "165"  # words per minute; a little slower for young children


def uk_voices():
    out = subprocess.run(["say", "-v", "?"], capture_output=True, text=True, check=True).stdout
    voices = []
    for line in out.splitlines():
        m = re.match(r"^(.+?)\s+([a-z]{2,3}_[A-Z0-9]{2,3})\s+#", line)
        if m and m.group(2) == "en_GB" and m.group(1) not in voices:
            voices.append(m.group(1))
    return voices


def pick_voice(requested):
    voices = uk_voices()
    wanted = [requested] if requested else PREFERRED
    for want in wanted:
        for v in voices:
            if v == want or v.startswith(want + " "):
                return v
    sys.exit(f"Voice not found. UK voices here: {', '.join(voices)}")


def speak(voice, text, dest, tmp):
    aiff = os.path.join(tmp, "clip.aiff")
    subprocess.run(["say", "-v", voice, "-r", RATE, "-o", aiff, text], check=True)
    subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", aiff, dest], check=True)


def main():
    voice = pick_voice(sys.argv[1] if len(sys.argv) > 1 else None)
    with open(MESSAGES) as f:
        messages = json.load(f)

    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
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
                speak(voice, text, os.path.join(OUT, name), tmp)
                manifest["clips"][text] = name
                print(f"  {name}  {text}")

    with open(os.path.join(OUT, "manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
    print(f"Done: {len(manifest['clips'])} clips in {OUT}")


if __name__ == "__main__":
    main()
