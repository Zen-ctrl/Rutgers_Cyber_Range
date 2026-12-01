#!/usr/bin/env python3
"""Check that intra-repository Markdown links point to files that exist.

Scans every .md file in the repo and verifies each relative link target
resolves to a real path. External links (http/https/mailto) and in-page
anchors (#...) are skipped. Exits non-zero if any link is broken, so it can
gate CI.

Usage: python3 scripts/check_links.py [root_dir]   (default: repo root)
"""
import os
import re
import sys

LINK_RE = re.compile(r"\]\(([^)]+)\)")


def main() -> int:
    root = sys.argv[1] if len(sys.argv) > 1 else os.getcwd()
    md_files = []
    for dirpath, _dirs, files in os.walk(root):
        if os.sep + ".git" in dirpath:
            continue
        for name in files:
            if name.endswith(".md"):
                md_files.append(os.path.join(dirpath, name))

    broken = 0
    checked = 0
    for path in md_files:
        base = os.path.dirname(path)
        with open(path, encoding="utf-8") as fh:
            text = fh.read()
        for match in LINK_RE.finditer(text):
            link = match.group(1).split("#")[0].strip()
            if not link or link.startswith(("http://", "https://", "mailto:")):
                continue
            checked += 1
            target = os.path.normpath(os.path.join(base, link))
            if not os.path.exists(target):
                rel = os.path.relpath(path, root)
                print(f"BROKEN: {rel} -> {link}")
                broken += 1

    print(f"Checked {checked} intra-repo links across {len(md_files)} files; "
          f"{broken} broken.")
    return 1 if broken else 0


if __name__ == "__main__":
    raise SystemExit(main())
