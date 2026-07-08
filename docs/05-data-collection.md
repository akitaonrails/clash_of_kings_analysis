# 05 — Data Collection

What device/user data the app is **built** to read and expose. Static evidence only;
runtime transmission is not proven here (see [10](10-coverage.md)).

## A. Persistent cross-reinstall device identifier — the headline finding
`org/cocos2dx/ext/Udid.java` builds a device UID and replicates it into **four durable
locations** so it survives uninstall/reinstall and "clear data":

1. `Settings.System` under key `"uuid"` — requires **`WRITE_SETTINGS`** (`Udid.java:126-136`, `saveUid`).
2. App `SharedPreferences` (`cok_openudid_prefs`) (`Udid.java:146-160`).
3. **External storage** file `/<public>/system/identity/<packageName>` (`Udid.java:178-236`, `saveNewUuidToSDCard`).
4. **Cloud backup** via `BackupManager.dataChanged()` keyed on `Build.MODEL` (`Udid.java:489-508`, `saveDataToCloud`).

The UID itself is `UUID.randomUUID()` concatenated with `Build.MODEL + Build.BOARD + Build.ID`
(`Udid.java:423-434, 485-487`). This is a deliberately **reset-resistant device fingerprint**.
It is not an OS hardware ID (no IMEI/serial), but its multi-location persistence is far more
aggressive than a normal app identifier. Typical purposes: attribution integrity, ban/
multi-account enforcement, and cross-install account recovery — but it is privacy-relevant
and worth flagging.

## B. Engine→Lua device bridge (`org/cocos2dx/ext/Device.java`)
These native-callable methods expose device data to the Lua game layer:

| Method | Data | Line | Notes |
|---|---|---|---|
| `clipboardGetText` / `clipboardSetText` | **Clipboard read & write** | 60-80 | Exposed to Lua; see [08](08-os-and-clipboard-access.md) |
| `getAppPackageList` | **Installed applications** (label + package) | 187-209 | **Gated behind `IF.isPrivacyAgreed`** (line 188); no `QUERY_ALL_PACKAGES` |
| `getFacebookAttributionId` | Reads `content://com.facebook.katana.provider.AttributionIdProvider` | 292-333 | Cross-app read of FB's attribution id (standard FB ads pattern) |
| `getLocalIP` | Local network interface IPv4 addresses | 215-232 | LAN IPs, not public IP |
| `getProcessName` | Running app process names | 169-185 | Self/other running processes |
| `getHandSetInfo`, `getDeviceName`, `getDeviceManufacturer`, `getOsVersion` | `Build.MODEL/MANUFACTURER/VERSION` | 82-91, 264-278 | Standard device fingerprint |
| `getCountry`, `getLanguage`, `getDeviceTimeZone` | Locale country, language, timezone | 44-54, 211-213, 280-282 | |
| `getDisplayWidth/Height`, `getDeviceType` | Screen metrics, phone/tablet | 253-290 | |
| `getDeviceMem`, `cpuInfo`, `getCpuTemparature`, `availMem/totalMem` | `/proc/meminfo`, `/proc/cpuinfo`, `/sys/class/thermal/*` | 353-463 | Perf + fingerprint |

`Udid.getMacAddr` (Wi-Fi MAC) is **also gated behind `IF.isPrivacyAgreed`** (`Udid.java:436-441`)
and on modern Android returns the anonymized `02:00:00:00:00:00`.

### Reassuring gating
Both the two most sensitive first-party reads — **installed-app list** and **MAC address** —
are explicitly gated on a privacy-consent flag (`IF.isPrivacyAgreed`). That indicates a
consent-gate design rather than silent collection.

## C. First-party telemetry SDK — Elex "BI" (`com/bi/demo/*`)
A first-party analytics SDK that batches events to `https://bi-us-app.elexapp.com/client/loading`
(config/switch at `bisdk.elexapp.com`), with a Room DB cache and **RSA-encrypted** payloads
(`com/bi/demo/mode/Config.java:URL`, `publicKey`, `isEncrypt`; encryptors under
`com/bi/demo/encrypt/*`).

Fields assembled (`Config.initConfig`, `com/bi/demo/utils/{AppUtils,BiUtils}.java`):
- **Android ID** (`Settings.Secure "android_id"`) — `AppUtils.getAndroidId:195-202`
- **Google Advertising ID / GPID** (`gpid`, `AppUtils.getGpid`)
- Package name, app version, platform, OS name/version, system language, country
- Network type/status, **IP**, phone info (`Build.BRAND/PRODUCT/DEVICE/ID`) — `BiUtils.getPhoneInfo:20-28`
- A generated device UUID (`AndroidId + random GUID`) — `BiUtils.createDeviceUUID:17`

**Reassuring negative:** `AppUtils.getDeviceId()` is **stubbed to return `""`**
(`AppUtils.java:112-114`) — the BI SDK does **not** read IMEI. It also carries a
`NORMAL` vs **`COMPLIANCE`** mode switch (`Config.mMode`) that gates identifier collection,
consistent with region-based (GDPR/CCPA) compliance behavior.

## D. Identifiers summary
| Identifier | Collected? | Where |
|---|---|---|
| IMEI / telephony serial | **No** (first-party `getDeviceId` stubbed; no code path reads IMEI) | — |
| Android ID | Yes | BI SDK, `AppUtils.getAndroidId` |
| Google Advertising ID (GAID) | Yes | BI SDK `gpid`; `AdvertisingIdClient` in 24 files |
| MAC address | Conditional (privacy-gated, anonymized on modern OS) | `Udid.getMacAddr` |
| Persistent app UUID | Yes — aggressively persisted across reinstall | `Udid.java` (§A) |
| Facebook attribution id | Yes (cross-app provider) | `Device.getFacebookAttributionId` |
| Installed apps | Conditional (privacy-gated, no `QUERY_ALL_PACKAGES`) | `Device.getAppPackageList` |
| Location (GPS) | **No** — no location permission, no `getLastKnownLocation` in first-party code | — |
| Contacts / SMS / Call log / Calendar | **No** | — |
| Camera / Microphone | **No** first-party capture (no permission) | — |

## E. What is NOT collected (reassuring)
No GPS/location, no contacts, no SMS/call log, no calendar, no camera/mic capture, and no
IMEI in first-party code. The collected set is **device-fingerprint + advertising/attribution
identifiers + gameplay/BI telemetry** — aggressive on device-ID persistence, but *not* a
surveillance-grade sensor grab.
