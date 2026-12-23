"""Speech checks and the personal dictionary for the dictation app (no Windows-only code here)."""

import os
import re
import collections

import numpy as np

SAMPLE_RATE = 16000
FRAME = 512  # 32 ms, fixed by the speech detector

# What Whisper tends to invent when it's given near-silence.
PHANTOMS = {
    "thank you", "thank you very much", "thank you so much", "thanks", "thanks for watching",
    "thank you for watching", "you", "bye", "bye bye", "goodbye", "so", "the", "i", "oh", "okay", "yeah",
    "please subscribe", "subscribe", "see you next time", "see you in the next video",
    "well see you next time", "ill see you next time", "ill see you in the next video",
}
MIN_SPEECH = 0.12          # seconds of detected voice needed to transcribe at all
PHANTOM_MIN_SPEECH = 0.30  # a lone "Thank you" needs this much...
PHANTOM_MIN_LEVEL = 0.20   # ...and at least this share of your usual loudness


def plain(text):
    return re.sub(r"\s+", " ", re.sub(r"[^\w\s]", "", text.lower())).strip()


def measure_speech(audio, boosted):
    """-> (seconds of voice, loudness of that voice before boosting)"""
    from faster_whisper.vad import get_vad_model
    pad = (FRAME - len(boosted) % FRAME) % FRAME
    probs = np.asarray(get_vad_model()(np.pad(boosted, (0, pad)).astype(np.float32))).ravel()
    voiced = np.flatnonzero(probs >= 0.5)
    if not len(voiced):
        return 0.0, 0.0
    rms = [float(np.sqrt(np.mean(audio[i * FRAME:(i + 1) * FRAME] ** 2)))
           for i in voiced if i * FRAME < len(audio)]
    return len(voiced) * FRAME / SAMPLE_RATE, float(np.percentile(rms, 75)) if rms else 0.0


class VoiceLevel:
    """Remembers how loud you normally are, so faint room sound can be told apart from you."""

    def __init__(self):
        self.recent = collections.deque(maxlen=40)

    def add(self, level):
        self.recent.append(level)

    def usual(self):
        return float(np.median(self.recent)) if len(self.recent) >= 3 else 0.02


def is_phantom(text, speech_secs, level, usual, logprob):
    if plain(text) not in PHANTOMS:
        return False
    return speech_secs < PHANTOM_MIN_SPEECH or level < usual * PHANTOM_MIN_LEVEL or logprob < -1.0


class Dictionary:
    """words.txt: one entry per line. Either a word to recognise, or  heard => correct."""

    def __init__(self, path):
        self.path = path
        self.mtime = None
        self.words, self.rules = [], []
        self.refresh()

    def refresh(self):
        try:
            m = os.stat(self.path).st_mtime_ns
        except OSError:
            self.mtime, self.words, self.rules = None, [], []
            return
        if m == self.mtime:
            return
        with open(self.path, encoding="utf-8-sig") as f:
            lines = f.read().splitlines()
        words, rules = [], []
        for line in lines:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            if "=>" in line:
                wrong, right = (x.strip() for x in line.split("=>", 1))
                if not wrong or not right:
                    continue
                gap = r"\s+".join(re.escape(w) for w in wrong.split())
                rules.append((re.compile(rf"(?<!\w){gap}(?!\w)", re.I), right))
                line = right
            if line not in words:
                words.append(line)
        rules.sort(key=lambda r: -len(r[0].pattern))  # longest phrase first
        self.words, self.rules, self.mtime = words, rules, m

    def hotwords(self):
        """Hint for the speech model; newest entries win if the list gets long."""
        return ", ".join(self.words[-60:]) or None

    def apply(self, text):
        for pattern, right in self.rules:
            text = pattern.sub(lambda _m, r=right: r, text)
        return text

    def is_echo(self, text):
        """True if the model just read our own word list back to us."""
        t = plain(text)
        words = [plain(w) for w in self.words]
        return any(t == " ".join(words[i:j]) for i in range(len(words)) for j in range(i + 2, len(words) + 1))

    def teach(self, right, wrong=""):
        right, wrong = (" ".join(x.replace("=>", " ").split()).lstrip("# ") for x in (right, wrong))
        if not right:
            return False
        line = f"{wrong} => {right}" if wrong and wrong != right else right
        old = ""
        if os.path.exists(self.path):
            with open(self.path, encoding="utf-8-sig") as f:
                old = f.read()
        lines = old.splitlines()
        if "=>" in line:  # a new correction for the same mishearing replaces the old one
            lines = [x for x in lines if "=>" not in x or x.split("=>")[0].strip().lower() != wrong.lower()]
        if line not in [x.strip() for x in lines]:
            lines.append(line)
        tmp = self.path + ".tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n")
        os.replace(tmp, self.path)
        self.mtime = None
        self.refresh()
        return True
