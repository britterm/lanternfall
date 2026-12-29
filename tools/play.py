"""Launch an exported Lanternfall build on the loopback interface."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import sys
import webbrowser
from urllib.request import urlopen

web = Path(__file__).resolve().parent.parent / "web"
address = ("127.0.0.1", 8094)
home = "http://127.0.0.1:8094/"
target = home + ("?debug=1" if "--debug" in sys.argv else "")

def main():
    if not (web / "index.pck").exists():
        sys.exit("Export the Web preset into web/ first.")
    try:
        server = ThreadingHTTPServer(address, partial(SimpleHTTPRequestHandler, directory=web))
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
        webbrowser.open(target)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass

if __name__ == "__main__":
    main()
