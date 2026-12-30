"""Translate FFmpeg object lists into a single BCC64X driver response."""
# Copyright (c) 2026 adecc Systemhaus GmbH
# SPDX-License-Identifier: MIT
import pathlib
import shlex
import subprocess
import sys
import tempfile


def quote(arg):
    # GNU/Clang response tokenization, as in the OpenSSL BCC64X contract.
    return '"' + arg.replace('\\', '\\\\').replace('"', '\\"') + '"'


def main():
    compiler, *args = sys.argv[1:]
    if not any(arg.startswith("@") for arg in args):
        return subprocess.call([compiler, *args])
    expanded = []
    for arg in args:
        if not arg.startswith("@"):
            expanded.append(arg)
            continue
        source = pathlib.Path(arg[1:])
        if not source.is_file():
            raise RuntimeError(f"Missing FFmpeg object response: {source}")
        # Upstream library.mak writes a whitespace-separated list of
        # relative object paths, not compiler or linker switches.
        objects = shlex.split(source.read_text(encoding="utf-8"), posix=True)
        for obj in objects:
            if not obj.endswith(".o") or obj.startswith(("-", "@")):
                raise RuntimeError(f"Unexpected FFmpeg response entry: {obj}")
            if not pathlib.Path(obj).is_file():
                raise RuntimeError(f"Missing FFmpeg response object: {obj}")
            expanded.append(pathlib.Path(obj).as_posix())
    # One response at the driver boundary; no nested @ argument reaches LLD.
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", newline="\n",
                                     suffix=".rsp", dir=".buildengine",
                                     delete=False) as response:
        path = pathlib.Path(response.name)
        response.write("\n".join(quote(arg) for arg in expanded) + "\n")
    try:
        return subprocess.call([compiler, "@" + path.as_posix()])
    finally:
        path.unlink()


if __name__ == "__main__":
    sys.exit(main())
