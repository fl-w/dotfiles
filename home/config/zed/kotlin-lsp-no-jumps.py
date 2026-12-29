#!/usr/bin/python3
import os
import subprocess
import sys
from pathlib import Path

if sys.platform == "darwin":
    zed = Path.home() / "Library/Application Support/Zed"
else:
    zed = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")) / "zed"

launchers = zed.glob("extensions/work/kotlin/kotlin-lsp-*/*/bin/intellij-server")
newest = max(launchers, key=os.path.getmtime)
server = subprocess.Popen([newest, "--stdio"], stdout=subprocess.PIPE)

while header := server.stdout.readline():
    blank = server.stdout.readline()
    body = server.stdout.read(int(header.split(b":")[1]))
    body = body.replace(b'"definitionProvider":true', b'"definitionProvider":null')
    sys.stdout.buffer.write(header + blank + body)
    sys.stdout.buffer.flush()
