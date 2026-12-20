#!/usr/bin/env python3
"""Pack the presets into one compact bundle (bundle.dat) for easy shipping.

Usage: python3 bundle.py
"""
import base64, gzip, json, os

HERE = os.path.dirname(os.path.abspath(__file__))
FILES = ["presets/inbound-vless-ws.json", "presets/inbound-vless-xhttp.json",
         "presets/inbound-vless-httpupgrade.json", "presets/client-link.example",
         "presets/shaping.json", "presets/README.md"]

def main():
    blob = {}
    for f in FILES:
        with open(os.path.join(HERE, f), encoding="utf-8") as fh:
            blob[f] = fh.read()
    raw = json.dumps(blob, ensure_ascii=False).encode("utf-8")
    enc = base64.b64encode(gzip.compress(raw, 9, mtime=0)).decode("ascii")
    wrapped = "\n".join(enc[i:i + 76] for i in range(0, len(enc), 76)) + "\n"
    out = os.path.join(HERE, "bundle.dat")
    with open(out, "w", encoding="utf-8") as fh:
        fh.write(wrapped)
    print("bundled", FILES, "->", os.path.basename(out))

if __name__ == "__main__":
    main()
