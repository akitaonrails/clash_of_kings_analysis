# 01 — App Overview

## Identity

| Field | Value | Source |
|---|---|---|
| App | Clash of Kings | — |
| Package | `com.hcg.cok.gp` | `AndroidManifest.xml` `package="com.hcg.cok.gp"` |
| Version name | `12.00.0` | manifest `versionName` |
| Version code | `762862` | manifest `versionCode` |
| minSdkVersion | 21 (Android 5.0) | manifest |
| targetSdkVersion | 35 (Android 15) | manifest |
| Publisher | **Elex** (Elex-tech / Elex Wireless, Chinese) | first-party hosts `*.elexapp.com`, `*.elex-tech.com` (see [04](04-network-endpoints.md)) |
| APK analyzed | `com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk` (~363 MB, single APK) | — |

## Engine & code layout

Clash of Kings is a **Cocos2d-x game with a Lua scripting layer**. The overwhelming
majority of *game logic* lives in Lua, not in the Java/dex. The Java is mostly SDK glue
and a JNI bridge; the C++ engine + game are in `libgame.so`.

| Layer | Inventory | Notes |
|---|---|---|
| Java (dex) | 7 dex → **~28,824 decompiled `.java` files** | SDK glue + JNI bridge; first-party under `org.hcg.*`, `com.hcg.*`, `com.clash.*`, `com.elex.*` |
| Lua | **11,930 `.lua`, 0 `.luac`** — ships **PLAINTEXT** (UTF-8/ASCII) | `unpacked/assets/lua_static/` (11,517 files) + `assets/cocos/`. No XXTEA decryption needed. |
| Native | `libgame.so` (59 MB), `libBugly.so` (184 KB), `libnative-keys-storer.so` (204 KB) | Both ABIs: `arm64-v8a`, `armeabi-v7a` |

### The Lua is not encrypted

A Cocos2d-x game commonly ships XXTEA-encrypted `.luac`. **This build does not** — all
11,930 scripts are readable Lua source. `xxtea_decrypt` symbols exist inside `libgame.so`
(engine capability) but are not applied to these assets. This is the single biggest
reason the analysis reaches deep into game logic (monetization especially).

### Native libraries — corrected attribution

Initial recon guessed `libnative-keys-storer.so` was "custom crypto/secrets." Its only
exported JNI symbol tells the real story:

- `Java_com_appcoins_sdk_billing_helpers_PrivateKeysNativeHelper_getApiKey`
  — it is the **AppCoins (Aptoide) alternative-billing SDK's** native key holder. It also
  carries an `INDICATIVE_API_KEY` string (Indicative product analytics).
  Source: `_work/strings_keystorer.txt`.
- `libBugly.so` = **Tencent Bugly** crash/analytics native runtime.
- `libgame.so` = Cocos2d-x engine + compiled game/native logic (string-scanned only).

## Where the interesting behavior lives

- **Device/identity bridge to Lua**: `org/cocos2dx/ext/Device.java`, `org/cocos2dx/ext/Udid.java`
- **First-party telemetry SDK**: `com/bi/demo/*` (Elex "BI", endpoint `bi-us-app.elexapp.com`)
- **First-party device utils / anti-cheat**: `org/hcg/util/DeviceUtil.java`
- **Monetization**: `assets/lua_static/game/{LiBao,Bank,Vip,RechargeLegend,HeroBP,*LuckDraw}/…`
- **Chinese regulatory**: `assets/lua_static/game/AntiAddiction/*` (real-name / anti-addiction)
