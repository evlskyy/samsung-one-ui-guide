#!/usr/bin/env python3
"""Extract public SM-A556E firmware facts needed by the tutorial.

Primary path: Scrapling's Fetcher (pip package ``scrapling[fetchers]``).
Fallback path: Python standard library only.

The script reads a public firmware-index page, extracts a small set of
facts with regular expressions (latest build, One UI 9 build/date, and
CSC codes reported as not yet updated), and writes a JSON snapshot.
It does not download firmware and does not copy page design or prose
into the site; the tutorial text is written separately.
"""

from __future__ import annotations

import argparse
import datetime as _dt
import json
import re
import sys
import urllib.request
from pathlib import Path

DEFAULT_URL = "https://firmwareindex.com/samsung/sm-a556e/"
MODEL = "SM-A556E"


def fetch_text(url: str) -> tuple[str, str]:
    try:
        from scrapling.fetchers import Fetcher  # type: ignore

        page = Fetcher.get(url, timeout=30)
        text = page.get_all_text(separator=" ")
        if isinstance(text, str) and text.strip():
            return text, "scrapling"
    except Exception as exc:  # fall back to stdlib below
        print(f"[warn] Scrapling path unavailable ({exc}); using stdlib", file=sys.stderr)

    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:  # noqa: S310 - public URL from CLI arg
        html = resp.read().decode("utf-8", errors="replace")
    text = re.sub(r"<[^>]+>", " ", html)
    return text, "stdlib-urllib"


def extract(text: str) -> dict:
    flat = re.sub(r"\s+", " ", text)

    def grab(pattern: str) -> str | None:
        m = re.search(pattern, flat, flags=re.IGNORECASE)
        return m.group(1).strip("` ") if m else None

    latest_build = grab(r"The newest build,\s*`?([A-Z0-9]{10,})`?")
    seg = re.search(r"One UI 9 came to the SM-A556E(.{0,160})", flat)
    seg_text = seg.group(1) if seg else ""
    m_build = re.search(r"(A556[A-Z0-9]{6,})", seg_text)
    one_ui_9_build = m_build.group(1) if m_build else None
    one_ui_9_date = grab(r"One UI 9 came to the SM-A556E on ([A-Z][a-z]{2} \d{1,2}, \d{4})")
    not_yet = grab(r"Not yet there:\s*([A-Z, ]+?)\.")
    cscs = [c.strip() for c in not_yet.split(",")] if not_yet else []
    cscs = [c for c in cscs if re.fullmatch(r"[A-Z]{3}", c)]

    return {
        "model": MODEL,
        "latest_build": latest_build,
        "one_ui_9_build": one_ui_9_build,
        "one_ui_9_date": one_ui_9_date,
        "csc_not_yet_on_latest_build": cscs,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--url", default=DEFAULT_URL)
    ap.add_argument("--output", default="tools/firmware_snapshot.json")
    args = ap.parse_args()

    text, engine = fetch_text(args.url)
    data = extract(text)
    data.update(
        {
            "source_url": args.url,
            "fetched_at_utc": _dt.datetime.now(_dt.timezone.utc).isoformat(),
            "engine": engine,
            "note": "Facts only. Verify the build for your exact CSC on-device before any update/flash.",
        }
    )

    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(json.dumps(data, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
