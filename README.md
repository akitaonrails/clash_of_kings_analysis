# Clash of Kings — Privacy & Behavior Analysis

A static reverse-engineering analysis of the **Clash of Kings** Android game
(package `com.hcg.cok.gp`, version **12.00.0**, publisher **Elex**), answering: what data
it collects, where it sends it, whether it reaches out of bounds, and how it monetizes.

> **Static analysis caveat:** this examines the app's *code* — what it is **built to do**.
> It does **not** prove what it transmits at runtime. "Capability present" ≠ "behavior
> observed." Confirming real data flows needs a live MITM capture (see
> [docs/10-coverage.md](docs/10-coverage.md)).

- **APK analyzed:** `com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk` (~363 MB)
- **Engine:** Cocos2d-x + **Lua** (11,930 **plaintext** scripts — no encryption) + `libgame.so`
- **Java:** 7 dex → ~28,824 decompiled files

## TL;DR

Clash of Kings is a **conventional, aggressively-monetized global strategy game** from a
Chinese publisher. The good news for privacy: **no location, camera, microphone, contacts,
SMS, call-log, or IMEI collection** — and the two most sensitive reads it *can* do
(installed-app list, Wi-Fi MAC) are **consent-gated**. **No malware or covert exfiltration**
was found in the Java or Lua layers. The concerns are (1) a **reset-resistant device ID**
persisted in four places to survive reinstall, (2) **telemetry to China-region infra and
Tencent**, and (3) the **full modern loot-box + whale-targeting monetization toolkit** —
though gacha odds are disclosed and a minor-protection system exists.

## What it collects about you

| Category | Collected? | Notes |
|---|---|---|
| GPS / location | ❌ No | No location permission at all |
| Camera / microphone | ❌ No | No permission, no capture code |
| Contacts / SMS / call log / calendar | ❌ No | None |
| IMEI / phone number | ❌ No | First-party `getDeviceId` returns empty |
| **Persistent device UUID** | ✅ Yes | Stored in system settings + prefs + SD card + cloud backup so it **survives reinstall** |
| Google Advertising ID (GAID) | ✅ Yes | For ads/attribution |
| Android ID, device model, OS, locale, timezone, screen, CPU/mem | ✅ Yes | Device fingerprint |
| Facebook attribution id | ✅ Yes | Cross-app read (standard FB ads) |
| Installed-app list | ⚠️ Conditional | **Consent-gated**; limited (no "query all packages") |
| Wi-Fi MAC address | ⚠️ Conditional | **Consent-gated**; anonymized on modern Android |
| Clipboard | ⚠️ Capable | Read/write exposed to game code; timing unverified |
| Gameplay / purchase telemetry | ✅ Yes | To Elex BI (encrypted), Tencent Bugly, Google Firebase |

## Where it sends data

First-party **Elex** back-end (game API, CDN, in-game chat, telemetry, payment) — a global
mix that includes **China-region / Alibaba Cloud / ChinaCache-fronted** endpoints for
telemetry and payments. Third parties: **Tencent Bugly** (China crash/analytics),
**Google Firebase + AdMob** (US), **Branch.io** (attribution), and regional social logins
(Facebook, WeChat, Weibo, Naver, VK, Twitter, Amazon, DMM). Full map:
[docs/04-network-endpoints.md](docs/04-network-endpoints.md).

## Monetization & dark patterns

The complete F2P toolkit: **gacha loot boxes** (hero/skill "luck draws"), pervasive
**FOMO countdown** offers, **VIP pay-to-win** tiers, **cumulative-spend whale ladders with
spend leaderboards**, first-purchase bonuses, **monthly-card subscriptions**, growth funds,
and gift-pack malls. Mitigating: **drop-rate odds are disclosed in-game**, and a Chinese
**anti-addiction / real-name** system for minors is present. Details:
[docs/07-monetization-and-dark-patterns.md](docs/07-monetization-and-dark-patterns.md).

## Reports

| # | Report |
|---|--------|
| 01 | [App overview](docs/01-app-overview.md) |
| 02 | [Permissions](docs/02-permissions.md) |
| 03 | [Manifest components](docs/03-manifest-components.md) |
| 04 | [Network endpoints (dial-home map)](docs/04-network-endpoints.md) |
| 05 | [Data collection](docs/05-data-collection.md) |
| 06 | [Third-party SDKs](docs/06-third-party-sdks.md) |
| 07 | [Monetization & dark patterns](docs/07-monetization-and-dark-patterns.md) |
| 08 | [OS / clipboard / out-of-bounds](docs/08-os-and-clipboard-access.md) |
| 09 | [Assessment (verdict)](docs/09-assessment.md) |
| 10 | [Coverage & honesty statement](docs/10-coverage.md) |

## Method / reproduce

```sh
unzip -o -q *.apk -d unpacked/
jadx --no-res -j 8 -d _work/jadx-src *.apk     # Java (7 dex)
jadx --no-src   -d _work/jadx-res *.apk        # manifest + resources
for f in unpacked/lib/*/*.so; do strings -n 8 "$f"; done > _work/native_strings.txt
# Lua is plaintext under unpacked/assets/ — grep directly, no XXTEA needed.
```

The decompiled Java + Lua sources and decoded evidence are committed; the APK is
gitignored. Analysis performed with jadx, ripgrep, and manual source review.

## Caveats

This is a **static** analysis. Server-side logic (gacha RNG, pricing, compliance gating),
native `libgame.so` internals, and actual runtime network payloads are **not** covered —
see [docs/10-coverage.md](docs/10-coverage.md) for the full blind-spot list and the dynamic
follow-ups (MITM capture, Frida clipboard trace, native disassembly) needed to close them.
