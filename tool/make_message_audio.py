#!/usr/bin/env python3
"""Generate spoken audio for assets/data/messages.json using the Mac's built-in voices.

Run on the Mac from the project folder:
    python3 tool/make_message_audio.py            # picks a UK female voice
    python3 tool/make_message_audio.py "Kate"     # or name a voice
    say -v '?' | grep en_GB                       # list UK voices

Each message is split at its {stars} / {total} / {max} placeholders. The
fixed wording becomes phrase clips; the numbers come from number clips
("3 stars", "1 star", "60"). The app plays the pieces one after another.

Output (all generated, safe to delete and re-run):
    assets/audio/messages/phrases/pNNN.m4a
    assets/audio/messages/numbers/stars_N.m4a   (0..max)
    assets/audio/messages/numbers/num_N.m4a     (max)
    assets/audio/messages/manifest.json         phrase text -> file

Re-run this after editing messages.json; the tests fail until you do.
The splitting rule must match MessageLibrary.split in lib/models/messages.dart.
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
CURRICULUM = os.path.join(ROOT, "assets/data/curriculum.json")
OUT = os.path.join(ROOT, "assets/audio/messages")

TIERS = ["none", "bronze", "silver", "gold"]
PLACEHOLDER = re.compile(r"\{(stars|total|max)\}")
# Adult female UK voices, best first. A voice matches if its name starts
# with one of these (e.g. "Serena (Premium)", "Shelley (English (UK))").
PREFERRED = ["Serena (Premium)", "Kate (Premium)", "Serena (Enhanced)", "Kate (Enhanced)",
             "Stephanie (Enhanced)", "Serena", "Kate", "Stephanie", "Martha",
             "Shelley", "Flo", "Sandy"]
RATE = "165"  # words per minute; a little slower than normal for young children


def normalise(piece: str) -> str:
    """Same rule as the app: trim, drop leading punctuation, collapse spaces."""
    piece = re.sub(r"\s+", " ", piece).strip()
    piece = re.sub(r"^[\s.,!?;:]+", "", piece)
    return piece if re.search(r"[A-Za-z]", piece) else ""


def split(template: str):
    parts, pos = [], 0
    for m in PLACEHOLDER.finditer(template):
        text = normalise(template[pos:m.start()])
        if text:
            parts.append(("text", text))
        parts.append(("num", m.group(1)))
        pos = m.end()
    text = normalise(template[pos:])
    if text:
        parts.append(("text", text))
    return parts


def available_voices(locale="en_GB"):
    out = subprocess.run(["say", "-v", "?"], capture_output=True, text=True, check=True).stdout
    # Lines look like: "Shelley (English (UK)) en_GB    # Hello! My name is Shelley."
    voices = []
    for line in out.splitlines():
        m = re.match(r"^(.+?)\s+([a-z]{2,3}_[A-Z0-9]{2,3})\s+#", line)
        if m and m.group(2) == locale and m.group(1) not in voices:
            voices.append(m.group(1))
    return voices


def pick_voice(requested):
    voices = available_voices()
    if requested:
        match = [v for v in voices if v == requested or v.startswith(requested + " ")]
        if not match:
            sys.exit(f"Voice '{requested}' not found. UK voices here: {', '.join(voices)}")
        return match[0]
    for want in PREFERRED:
        for v in voices:
            if v == want or v.startswith(want + " "):
                return v
    sys.exit("No UK female voice found. Add one in System Settings > Accessibility > "
             "Spoken Content > System Voice > Manage Voices (English (UK): Serena or Kate).")


def speak(voice, text, dest, tmp):
    aiff = os.path.join(tmp, "clip.aiff")
    subprocess.run(["say", "-v", voice, "-r", RATE, "-o", aiff, text], check=True)
    # say writes 22 kHz mono; let afconvert choose a bitrate that suits it.
    subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", aiff, dest], check=True)


def main():
    voice = pick_voice(sys.argv[1] if len(sys.argv) > 1 else None)
    with open(MESSAGES) as f:
        messages = json.load(f)
    with open(CURRICULUM) as f:
        max_stars = len(json.load(f)["sentences"]) * 3

    phrases = []
    for tier in TIERS:
        for template in messages.get(tier, []):
            for kind, value in split(template):
                if kind == "text" and value not in phrases:
                    phrases.append(value)

    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(os.path.join(OUT, "phrases"))
    os.makedirs(os.path.join(OUT, "numbers"))

    print(f"Voice: {voice}")
    print(f"{len(phrases)} phrases, {max_stars + 2} number clips")
    manifest = {"voice": voice, "max": max_stars, "phrases": {}}
    with tempfile.TemporaryDirectory() as tmp:
        for i, text in enumerate(phrases, 1):
            name = f"p{i:03d}.m4a"
            speak(voice, text, os.path.join(OUT, "phrases", name), tmp)
            manifest["phrases"][text] = f"phrases/{name}"
            print(f"  {name}  {text}")
        for n in range(0, max_stars + 1):
            words = "1 star" if n == 1 else f"{n} stars"
            speak(voice, words, os.path.join(OUT, "numbers", f"stars_{n}.m4a"), tmp)
        speak(voice, str(max_stars), os.path.join(OUT, "numbers", f"num_{max_stars}.m4a"), tmp)

    with open(os.path.join(OUT, "manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
    print(f"Done. Wrote {OUT}")


if __name__ == "__main__":
    main()
