"""Check the gameplay trace and summarise the 3 x 90 UE stat unit samples."""
import csv
from pathlib import Path
from statistics import median
import sys

folder = Path(__file__).parent / "metrics"
folder.mkdir(exist_ok=True)
for idx, tag in enumerate(("separate", "atlas")):
    csvfile = folder / (tag + ".csv")
    if len(sys.argv) == 3:
        log = Path(sys.argv[idx + 1]).read_text(errors="replace")
        for marker in ("pause 1", "pause 0", "HUD coins 3", "hit HP 0 FX=1 audio=1",
                       "reset HP=100 coins=1", "respawn HP=100 coins=0"):
            if "Orbit " + marker not in log:
                raise RuntimeError(f"{tag}: missing {marker}")
        samples = [line.split("StatSample,")[1].split(",")[:5]
                   for line in log.splitlines() if "StatSample," in line]
        with csvfile.open("w", newline="") as out:
            writer = csv.writer(out, lineterminator="\n")
            writer.writerow(["point", "frame_ms", "game_ms", "draw_ms", "gpu_ms"])
            writer.writerows(samples)
    with csvfile.open() as stream:
        rows = list(csv.DictReader(stream))
    assert len(rows) == 270
    for point in "012":
        group = [r for r in rows if r["point"] == point]
        assert len(group) == 90
        values = [median(float(r[k]) for r in group)
                  for k in ("frame_ms", "game_ms", "draw_ms", "gpu_ms")]
        assert min(values) > 0
        print(tag, point, *(f"{v:.3f}" for v in values))
