# 09 — Assessment

Evidence-weighted verdict. Static analysis: capability is proven, runtime transmission is
not (see [10](10-coverage.md)).

## Headline
Clash of Kings is a **conventional, aggressively-monetized global strategy game** from a
Chinese publisher (Elex). Its data collection is **device-fingerprint + advertising/
attribution identifiers + gameplay telemetry** — notably *without* the high-harm sensors
(no location, camera, mic, contacts, SMS, or IMEI in first-party code). Its monetization is
the full modern F2P dark-pattern toolkit, but with **disclosed gacha odds** and a
**minor-protection** system. **No malware or covert-exfiltration behavior was found** in the
Java or Lua layers.

## What it gathers (proven capability)
1. **A reset-resistant persistent device UUID**, replicated to `Settings.System`, app prefs,
   external storage, and cloud backup so it survives reinstall/data-clear
   (`Udid.java`). *Most privacy-relevant first-party mechanism.*
2. **Advertising/attribution identifiers** — Google Advertising ID (GAID), Android ID, and
   Facebook attribution id — via the Elex BI SDK and Branch.io.
3. **Device fingerprint** — model, manufacturer, OS, locale, timezone, screen, CPU/mem/
   thermal, local IP.
4. **Installed-app list** and **MAC address** — both **consent-gated** (`IF.isPrivacyAgreed`).
5. **Clipboard read/write** capability exposed to the game layer (timing unverified).
6. **Gameplay/BI telemetry** to Elex (`bi-us-app.elexapp.com`, RSA-encrypted) and crash/
   analytics to Tencent Bugly and Google Firebase.

## Where it dials home
Elex first-party infra (game API, CDN, chat, telemetry, payment) — a global mix with
**China-region / Aliyun / ChinaCache-fronted** endpoints for telemetry and payment.
Third parties: Tencent Bugly (China), Google Firebase/AdMob (US), Branch.io (US), and
regional social-login providers. Full map in [04](04-network-endpoints.md).

## Risk-calibrated findings

| Finding | Severity | Rationale |
|---|---|---|
| Persistent cross-reinstall device UUID (4 storage sinks, `WRITE_SETTINGS`) | **Notable** | Deliberately reset-resistant; beyond normal app ID persistence. Likely anti-fraud/multi-account, but privacy-relevant. |
| Telemetry to China-region infra + Tencent Bugly | **Notable** | Jurisdiction concern for some users; industry-normal for the publisher. |
| Whale-targeting spend ladders + spend leaderboards | **Notable** | Amplifies heavy spending socially; ethically material. |
| Pervasive FOMO countdowns, VIP pay-to-win, subscriptions | Moderate | Aggressive but industry-standard F2P. |
| Clipboard read exposed to Lua | Moderate (unverified) | Capability present; needs runtime check for scrape behavior. |
| `READ_PHONE_STATE`, `WRITE_SETTINGS`, `CHANGE_WIFI_STATE` | Moderate | Broad perms; first-party IMEI read is stubbed out. |
| Leaked internal endpoints/IPs in release strings | Low | Build-hygiene issue, not a user-data risk. |
| AppCoins alternative billing | Low/Informational | Second payment rail outside Google Play. |

### Reassuring negatives (explicitly)
- ❌ No location, camera, microphone, contacts, SMS, call log, or calendar access.
- ❌ No IMEI collection in first-party code (`getDeviceId` stubbed to `""`).
- ❌ No third-party ad-mediation SDKs (AppsFlyer/Adjust/AppLovin/ironSource/Unity/Vungle/
  Mintegral/ByteDance all **absent**); ads are AdMob-only, attribution Branch-only.
- ❌ No SMS/call-log/other-app private-data reads; no RCE/remote-payload path in Java/Lua.
- ✅ Installed-app list and MAC address are **consent-gated**.
- ✅ Gacha **drop-rate odds are disclosed** in-game; **anti-addiction/real-name** system present.
- ✅ BI telemetry payloads are **RSA-encrypted** and have a **compliance mode** switch.

## Dynamic follow-ups needed to close the gaps
1. **MITM proxy** (rooted device/emulator + Frida + cert pinning bypass) to capture what
   `bi-us-app.elexapp.com`, `cok.chat`, and Bugly actually transmit, and how often.
2. **Clipboard runtime trace** — hook `Device.clipboardGetText` to confirm it only fires on
   explicit user paste, not background polling.
3. **Server-side gacha audit** — statistically test whether observed pull outcomes match the
   in-game displayed odds (client can't prove this).
4. **`libgame.so` disassembly** — confirm no additional identifier collection or endpoints
   hidden in native code (string scan only, so far).
5. **Compliance-mode verification** — confirm the BI SDK's `COMPLIANCE` mode actually engages
   for EU/CCPA users at runtime.
