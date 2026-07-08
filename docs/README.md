# Clash of Kings — Static Privacy & Behavior Analysis (`docs/`)

This directory holds the evidence-backed reports. Every substantive claim cites
`file:line` in the decompiled tree. This is a **static** analysis: it shows what the
app is *built to do*, not what it provably transmits at runtime. Capability ≠ behavior.

## Reports

| # | Report | Covers |
|---|--------|--------|
| 01 | [01-app-overview.md](01-app-overview.md) | Package, engine, dex/native/Lua inventory |
| 02 | [02-permissions.md](02-permissions.md) | Declared permissions, classified; notable absences |
| 03 | [03-manifest-components.md](03-manifest-components.md) | Exported activities/services/receivers/providers |
| 04 | [04-network-endpoints.md](04-network-endpoints.md) | The "dial-home" map — Elex infra + third parties |
| 05 | [05-data-collection.md](05-data-collection.md) | Identifiers, clipboard, installed apps, device fingerprint |
| 06 | [06-third-party-sdks.md](06-third-party-sdks.md) | Tencent Bugly, AdMob, Branch, social/login, billing |
| 07 | [07-monetization-and-dark-patterns.md](07-monetization-and-dark-patterns.md) | Gacha odds, FOMO, VIP, recharge ladders |
| 08 | [08-os-and-clipboard-access.md](08-os-and-clipboard-access.md) | Out-of-bounds / cross-app verification |
| 09 | [09-assessment.md](09-assessment.md) | Evidence-weighted verdict + dynamic follow-ups |
| 10 | [10-coverage.md](10-coverage.md) | Completeness & honesty statement, residual blind spots |

## Method (reproduce)

```sh
# 0. tools: jadx 1.5.x, ripgrep, python3, unzip, strings
APK=com-hcg-cok-gp-762862-75458277-*.apk
unzip -o -q "$APK" -d unpacked/
jadx --no-res -j 8 -d _work/jadx-src "$APK"          # Java: 7 dex -> ~28,800 files
jadx --no-src   -d _work/jadx-res "$APK"             # AndroidManifest + resources
unzip -o -q "$APK" 'lib/arm64-v8a/*' -d _work/so     # native libs
for f in _work/so/lib/*/*.so; do strings -n 8 "$f"; done > _work/native_strings.txt
# Lua ships PLAINTEXT under unpacked/assets/ (11,930 .lua, 0 .luac) — no XXTEA needed.
```

Raw evidence artifacts live in [`_evidence/`](_evidence/) (e.g. `hosts.txt`).

## Coverage snapshot

- **Java**: fully decompiled (all 7 dex) and grep-swept.
- **Lua**: 11,930 plaintext scripts — fully grep-swept, key files read.
- **Native**: string-scanned (`libgame.so` 59 MB, `libBugly.so`, `libnative-keys-storer.so`).
  Instruction-level semantics of the `.so` are **not** disassembled — a stated blind spot.
- **Not covered**: runtime payloads, server-pushed config, server-side gacha RNG,
  anything downloaded post-install. See [10-coverage.md](10-coverage.md).
