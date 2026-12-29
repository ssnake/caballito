"""Prints speed and memory for one time span of a test: stats.py <result folder> <from> <to>"""
import pathlib
import re
import sys
from datetime import datetime

folder = pathlib.Path(sys.argv[1])
start, end = map(datetime.fromisoformat, sys.argv[2:4])
fps, longest, slow_frames = [], [], 0
for line in open(folder / "frames.log", errors="replace"):
    if not re.match(r"\d{4}-\d\d-\d\dT", line):
        continue
    if not start <= datetime.fromisoformat(line[:23]) <= end:
        continue
    # The game's own "fps" text hides short drops, so this counts the frames in each stretch.
    if m := re.search(r"times between presents over (\d+) frames.*total interval (\d+) us", line):
        fps.append(int(m[1]) * 1e6 / int(m[2]))
    if m := re.search(r"99th [\d.]+, longest ([\d.]+)", line):
        longest.append(float(m[1]))
    slow_frames += "hitch: frame interval" in line
card = [row.split(",") for row in open(folder / "card.csv") if row.count(",") == 3]
if not fps:
    sys.exit("No speed lines in this time span.")
print(f"Average fps: {sum(fps) / len(fps):.1f}")
print(f"Slowest 5 seconds: {min(fps):.1f} fps")
print("Each 5 seconds:", " ".join(f"{x:.1f}" for x in fps))
print(f"Slow single frames: {slow_frames} (longest {max(longest, default=0):.0f} ms)")
if card:
    print(f"Card memory, highest: {max(int(r[0]) for r in card)} MiB")
