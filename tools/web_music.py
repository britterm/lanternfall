"""Put the full stereo tracks next to the Web build for on-demand requests."""
from pathlib import Path
from shutil import copyfile
from sys import argv

root=Path(__file__).resolve().parents[1]
for target in (argv[1:] or ["web"]):
    directory=root/target/'music'
    directory.mkdir(exist_ok=True, parents=True)
    for track in (root/'music').glob('*.ogg'):
        copyfile(track,directory/track.name)
