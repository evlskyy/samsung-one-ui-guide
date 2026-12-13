#!/usr/bin/env python3
"""Extract public Galaxy S9+ experimental-track facts with Scrapling.

Sources (facts only, rewritten in our own words in the docs):
- LineageOS wiki device page for star2lte (support status, model list).
- Unofficial UN1CA 9810 README on GitHub (branch, supported models, WIP status).

Falls back to the standard library when Scrapling is unavailable.
"""

from __future__ import annotations

import argparse
import datetime as _dt
import json
import re
import sys
import urllib.request
from pathlib import Path

LINEAGE_URL = "https://wiki.lineageos.org/devices/star2lte/"
UN1CA_README_URL = (
    "https://raw.githubusercontent.com/Eend15/Unofficial-Un1ca-9810/Seventeen/README.md"
)


def fetch_text(url: str) -> tuple[str, str]:
    try:
        from scrapling.fetchers import Fetcher  # type: ignore

        page = Fetcher.get(url, timeout=30)
        text = page.get_all_text(separator=" ") if url.endswith("/") else str(page.content)
        if isinstance(text, str) and text.strip():
            return text, "scrapling"
    except Exception as exc:
        print(f"[warn] Scrapling path unavailable for {url} ({exc}); using stdlib", file=sys.stderr)

    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:  # noqa: S310 - CLI-defined public URLs
        raw = resp.read().decode("utf-8", errors="replace")
    text = re.sub(r"<[^>]+>", " ", raw) if url.endswith("/") else raw
    return text, "stdlib-urllib"


def extract_s9plus(lineage_text: str, un1ca_text: str) -> dict:
    lin = re.sub(r"\s+", " ", lineage_text)
    un1 = re.sub(r"\s+", " ", un1ca_text)

    def has(pattern: str, text: str) -> bool:
        return re.search(pattern, text, flags=re.IGNORECASE) is not None

    def models_near(pattern: str, text: str) -> list[str]:
        m = re.search(pattern, text, flags=re.IGNORECASE)
        if not m:
            return []
        seg = text[m.start() : m.start() + 400]
        return sorted(set(re.findall(r"SM-G965[A-Z/]*", seg)))

    return {
        "device": "Samsung Galaxy S9+",
        "codename_exynos": "star2lte",
        "lineageos": {
            "source_url": LINEAGE_URL,
            "no_longer_maintained": has(r"no longer maintained", lin),
            "supported_models_found": models_near(r"Supported models", lin),
            "kernel_source_hint": "android_kernel_samsung_exynos9810" if "exynos9810" in lin else None,
        },
        "unofficial_un1ca_9810": {
            "source_url": "https://github.com/Eend15/Unofficial-Un1ca-9810",
            "readme_url": UN1CA_README_URL,
            "branch_one_ui_9": "Seventeen" if "Seventeen" in un1ca_text else None,
            "work_in_progress": has(r"Work in progress", un1),
            "snapdragon_not_supported": has(r"Snapdragon models are not supported", un1),
            "supported_models_found": models_near(r"Galaxy S9\+ \(Exynos\)", un1),
            "base_firmware_hint": (
                "Galaxy S24 FE SM-S721B" if "SM-S721B" in un1ca_text else None
            ),
        },
        "official_last": {
            "note": (
                "Galaxy S9+ official software ended at Android 10 / One UI 2.5 "
                "(security patch May 2022 per public firmware indexes)."
            )
        },
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output", default="tools/s9plus_snapshot.json")
    args = ap.parse_args()

    lin_text, lin_engine = fetch_text(LINEAGE_URL)
    un1_text, un1_engine = fetch_text(UN1CA_README_URL)
    data = extract_s9plus(lin_text, un1_text)
    data.update(
        {
            "fetched_at_utc": _dt.datetime.now(_dt.timezone.utc).isoformat(),
            "engines": {"lineageos_wiki": lin_engine, "un1ca_readme": un1_engine},
            "note": (
                "Facts only. Verify the exact model/codename on-device and re-check "
                "upstream docs before any experimental work."
            ),
        }
    )

    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(json.dumps(data, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
