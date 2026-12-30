"""Put the two editions next to the Web build for on-demand requests."""
from pathlib import Path
from shutil import copyfile
from sys import argv

root=Path(__file__).resolve().parents[1]
for target in (argv[1:] or ["web"]):
    for edition in ("music","retro"):
        directory=root/target/edition
        directory.mkdir(exist_ok=True, parents=True)
        for track in (root/edition).glob('*.ogg'):
            copyfile(track,directory/track.name)
