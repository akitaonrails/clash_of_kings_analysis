# 02 — Permissions

Source: `_work/jadx-res/resources/AndroidManifest.xml` (`uses-permission` entries).

## Declared permissions (classified)

### Expected for an online free-to-play game
| Permission | Purpose |
|---|---|
| `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE` | Networking + connectivity checks |
| `WAKE_LOCK`, `VIBRATE`, `FOREGROUND_SERVICE` | Downloads, haptics, notifications |
| `POST_NOTIFICATIONS` | Android 13+ notification opt-in |
| `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` | Asset cache; also identity file (see below) |
| `com.android.vending.BILLING` | Google Play in-app purchases |
| `com.google.android.c2dm.permission.RECEIVE`, `...gsf.permission.READ_GSERVICES`, `BIND_GET_INSTALL_REFERRER_SERVICE` | FCM push + Play install-referrer |
| `com.google.android.gms.permission.AD_ID`, `ACCESS_ADSERVICES_AD_ID/ATTRIBUTION/TOPICS` | Google Advertising ID + Privacy Sandbox ad APIs |

### Notable — worth calling out
| Permission | Why notable |
|---|---|
| **`READ_PHONE_STATE`** | Dangerous permission. Historically used for IMEI/telephony IDs. In first-party code the BI SDK's `getDeviceId()` is **stubbed to return `""`** (`com/bi/demo/utils/AppUtils.java:112`), so no IMEI is read there. Present largely for SDKs; residual risk that native/SDK code reads telephony state. |
| **`WRITE_SETTINGS`** | Unusual for a game. Used to persist a device UID into `Settings.System` so it **survives reinstall/data-clear** (`org/cocos2dx/ext/Udid.java:126-144, 251-256`). See [05](05-data-collection.md). |
| `CHANGE_WIFI_STATE` | Beyond read-only Wi-Fi; can toggle Wi-Fi. Common in older SDKs. |
| **`com.appcoins.BILLING`** | AppCoins (Aptoide) **alternative billing** — a second payment rail outside Google Play. |
| **`baidu.push.permission.WRITE_PUSHINFOPROVIDER.com.hcg.cok.gp`** | Baidu Push (Chinese push infra) permission is declared. |
| `ACCESS_DEVICE_STATS`, `ACCESS_INSTANT_APPS`, `READ_GSERVICES` | System/OEM-flavored; benign but broad. |

### Reassuring ABSENCES (dangerous perms **not** requested)
The app does **not** declare any of these commonly-abused permissions:

- ❌ `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` — **no GPS location**
- ❌ `CAMERA`
- ❌ `RECORD_AUDIO`
- ❌ `READ_CONTACTS` / `WRITE_CONTACTS` / `GET_ACCOUNTS`
- ❌ `READ_SMS` / `SEND_SMS` / `RECEIVE_SMS`
- ❌ `READ_CALL_LOG` / `READ_CALENDAR`
- ❌ `QUERY_ALL_PACKAGES` (see note below)
- ❌ `BLUETOOTH*`, `NFC`, `BODY_SENSORS`

This is a meaningful negative: the permission surface is far narrower than the "worst
case" for a Chinese-published game. There is **no location, camera, mic, contacts, or SMS**
access at the manifest level.

### Note on installed-app enumeration
The app has **no `QUERY_ALL_PACKAGES`** permission. Its installed-app enumerator
(`Device.getAppPackageList`, [05](05-data-collection.md)) uses `getInstalledApplications`,
which on modern Android (target 35) returns only apps matching the manifest `<queries>`
plus visible ones — not the full device inventory. It is additionally **gated behind
`IF.isPrivacyAgreed`** (`org/cocos2dx/ext/Device.java:188`).
