"""Records every line Goonj can say into one MP3 plus a JSON index.

Usage: build_voice.py MODEL.onnx lines.json OUT_DIR
Each line is spoken with Piper, pitched up a little for a small cheerful bat,
then joined with short gaps. voice.json maps line -> [start, length] seconds.
"""
import io, json, subprocess, sys, wave
from piper import PiperVoice

model, lines_path, out = sys.argv[1:4]
voice = PiperVoice.load(model)
lines = json.load(open(lines_path))
rate = voice.config.sample_rate
gap = b"\0\0" * int(rate * 0.12)
pcm, index, pos = bytearray(), {}, 0.0
for i, line in enumerate(lines):
    buf = io.BytesIO()
    with wave.open(buf, "wb") as w:
        voice.synthesize_wav(line, w)
    buf.seek(0)
    with wave.open(buf) as r:
        frames = r.readframes(r.getnframes())
    seconds = len(frames) / 2 / rate
    index[line] = [round(pos, 3), round(seconds, 3)]
    pcm += frames + gap
    pos += seconds + len(gap) / 2 / rate
raw = f"{out}/voice.raw"
open(raw, "wb").write(pcm)
# Pitch up ~12% while keeping the same length, so offsets stay valid.
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(rate), "-ac", "1", "-i", raw,
                "-af", f"asetrate={int(rate*1.12)},aresample={rate},atempo={1/1.12:.5f}",
                "-c:a", "libmp3lame", "-b:a", "40k", f"{out}/voice.mp3"], check=True)
json.dump(index, open(f"{out}/voice.json", "w"), ensure_ascii=False, separators=(",", ":"))
print(len(lines), "lines,", round(pos), "seconds")
