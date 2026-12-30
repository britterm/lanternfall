"""Launch an exported Lanternfall build on the loopback interface."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import io
import json
import re
import sys
import webbrowser
from urllib.request import urlopen

web = Path(__file__).resolve().parent.parent / "web"
address = ("127.0.0.1", 8094)
home = "http://127.0.0.1:8094/"
target = home + ("?debug=1" if "--debug" in sys.argv else "")

class LocalGame(SimpleHTTPRequestHandler):
    """A local dedication stays outside the exported game and release tree."""
    def send_head(self):
        if self.headers.get("Host") not in {f"{host}:{address[1]}" for host in (address[0], "localhost")}:
            self.send_error(403)
            return None
        source = web.parent / "output/private/inscription.txt"
        if self.path.partition("?")[0] in ("/", "/index.html") and source.is_file():
            inscription = json.dumps(source.read_text().strip()).replace("<", r"\u003c")
            page = (web / "index.html").read_text()
            script = f"<script>window.lanternfallInscription={inscription}</script>"
            body = page.replace("</head>", script + "</head>", 1).encode()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            return io.BytesIO(body)
        # HTML media players need byte ranges to seek in an Ogg stream.
        path=Path(self.translate_path(self.path))
        if path.suffix == ".ogg" and path.is_file():
            size=path.stat().st_size
            match=re.fullmatch(r"bytes=(\d+)-(\d*)",self.headers.get("Range",""))
            start=int(match[1]) if match else 0
            end=min(size-1,int(match[2])) if match and match[2] else size-1
            if start > end:
                self.send_error(416)
                return None
            self.send_response(206 if match else 200)
            self.send_header("Content-Type","audio/ogg")
            self.send_header("Accept-Ranges","bytes")
            self.send_header("Content-Length",str(end-start+1))
            if match:self.send_header("Content-Range",f"bytes {start}-{end}/{size}")
            self.end_headers()
            with path.open("rb") as stream:
                stream.seek(start)
                return io.BytesIO(stream.read(end-start+1))
        return super().send_head()

def main():
    if not (web / "index.pck").exists():
        sys.exit("Export the Web preset into web/ first.")
    try:
        server = ThreadingHTTPServer(address, partial(LocalGame, directory=web))
    except OSError:
        # Reuse a running copy instead of serving the folder twice.
        with urlopen(home, timeout=2) as page:
            if b"<title>Lanternfall</title>" not in page.read(20000):
                sys.exit("Port 8094 is in use by another application.")
        if "--check" not in sys.argv:
            webbrowser.open(target)
        print("Lanternfall is already running at", home)
        return
    with server:
        if "--check" in sys.argv:
            print("Port available and build present.")
            return
        print("Play", home, "\nPlaytest", home + "?debug=1", "\nPress Control-C here to stop.")
        if "--no-browser" not in sys.argv:
            webbrowser.open(target)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass

if __name__ == "__main__":
    main()
