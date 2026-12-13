# Build log

Clean-room original tutorial site. No Samsung HTML, CSS, JS, images, fonts,
or copy were used as a starting point; only public factual metadata (build
numbers, dates, CSC codes) was collected and written about in original words.

| Date | Scope | Status | Notes |
|---|---|---|---|
| 2026-12-13 | Design tokens + contrast check | done | 15 pairs, 0 failing AA (`design/tokens.json`) |
| 2026-12-13 | Scrapling snapshot (SM-A556E) | done | `tools/firmware_snapshot.json`, engine=scrapling |
| 2026-12-13 | Official scripts (backup dry-run/execute, check) | done | `bash -n` OK; backup dry-run exercised |
| 2026-12-13 | Unofficial preflight gate | done | read-only; `--apply/--flash` refused with exit 2 |
| 2026-12-13 | Galaxy S9+ experimental track | done | `galaxy-s9-plus-experimental/` (matrix, checklist, read-only preflight tested with fake ADB: Exynos→LANJUT-Riset, Snapdragon→STOP) |
| 2026-12-13 | Scrapling snapshot (S9+) | done | `tools/s9plus_snapshot.json` (LineageOS wiki via Scrapling; UN1CA README facts) |
| 2026-12-13 | Site S9+ section + variant checker | done | `#s9plus` section, TOC/header links, JS syntax checked |
| 2026-12-13 | S9+ brick-rescue toolkit | done | `recovery/` detector + stock-package checker; stub-tested 3 USB/ADB classes, model-mismatch and bit-downgrade refusals; read-only, no flashing |
| 2026-12-13 | S9+ case note: unknown One UI 8 port → crash/heat/reboot | done | documented why A55 firmware cannot be transplanted to S9+; stock rescue + thermal baseline before any One UI 9 port experiment |
| 2026-12-13 | Upstream UN1CA integration | done | `UPSTREAM.md` (branch map Android-16 vs Seventeen, no GitHub releases found, relevant thermal/restart issues as context) + read-only `check-upstream-repo.sh` stub-tested pass/mismatch |
| 2026-12-13 | Tutorial site `site/index.html` | done | dark UI, OS tabs, checker, checklist |
| 2026-12-13 | Git commit / GitHub publish | done | v0.1.0 initial public release at `evlskyy/samsung-one-ui-guide`; owner approved launch after readiness audit |

Harder than expected: the premise “SM-A556E tidak support One UI 9” turned
out to be CSC-specific on current data, so the Unofficial track is framed
as a gated research folder instead of a ready-made bypass patch.
