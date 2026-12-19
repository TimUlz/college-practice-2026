"""Create the 30 fps walkthrough from an unmodified --record campaign capture."""
from pathlib import Path
from tempfile import TemporaryDirectory
import array
import os
import subprocess
import sys
import wave


def samples(name):
    with wave.open("assets/" + name + ".wav", "rb") as src:
        assert (src.getframerate(), src.getnchannels(), src.getsampwidth()) == (22050, 1, 2)
        return array.array("h", src.readframes(src.getnframes()))


log = Path(sys.argv[1]).read_text().splitlines()
frames = Path(sys.argv[2]).resolve()
files = sorted(frames.glob("n[0-9][0-9][0-9][0-9].png"))
assert files and any(line.startswith("STATE ") and " WON 3 " in line for line in log)
count = int(files[-1].stem[1:]) + 1
music = samples("pulse")
effects = [samples(s) for s in ("chime", "leap", "blast", "hurt", "slash", "parry", "iron", "bell", "water", "tell")]
mix = array.array("h", (round(.40 * music[i % len(music)]) for i in range(count * 735)))
for line in log:
    if not line.startswith("EVENT "):
        continue
    _, number, effect = line.split()
    for i, sample in enumerate(effects[int(effect)], int(number) * 735):
        if i >= len(mix):
            break
        mix[i] = max(-32768, min(32767, mix[i] + round(sample * .62)))

# During gate transitions the renderer omits a few frame numbers.
# Hold the last captured frame to keep the events in sync.
with TemporaryDirectory(dir=frames) as temp:
    root = Path(temp)
    last = None
    for i in range(count):
        name = f"n{i:04}.png"
        if (frames / name).is_file():
            last = frames / name
        assert last and i - int(last.stem[1:]) < 15
        os.link(last, root / name)
    with wave.open(str(root / "mix.wav"), "wb") as out:
        out.setparams((1, 2, 22050, 0, "NONE", "NONE"))
        out.writeframes(mix.tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", "30",
                    "-i", str(root / "n%04d.png"), "-i", str(root / "mix.wav"),
                    "-vf", "scale=1280:720", "-c:v", "libx264", "-preset", "veryfast",
                    "-crf", "19", "-pix_fmt", "yuv420p", "-c:a", "aac",
                    "-b:a", "128k", "-movflags", "+faststart", "-shortest",
                    "DidiCelis.mp4"], check=True)
