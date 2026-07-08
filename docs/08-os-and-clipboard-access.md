# 08 — OS / Cross-App / Clipboard (Out-of-Bounds Verification)

Question: does the app reach **beyond its own function** into other apps or OS internals?
Verdict per finding: self-inspection / anti-cheat / fingerprint **vs** reading other apps'
data / privilege escalation / bulk enumeration.

## Clipboard
- `org/cocos2dx/ext/Device.java:60-80` — `clipboardGetText()` / `clipboardSetText()` are
  exposed to the Lua layer. The game **can read and write the system clipboard**.
- Games legitimately use this for referral/invite/gift codes and support IDs. There is no
  evidence of a background/periodic clipboard scrape in the Java bridge — it is a
  request/response method callable from Lua. **Runtime testing needed** to confirm it is
  only invoked on explicit paste/copy actions. Classification: **capable, likely benign,
  unverified timing.**

## Cross-app content providers read
Full `content://` census (Java + Lua). Findings are all standard SDK glue:
- `content://com.facebook.katana.provider.AttributionIdProvider` — Facebook attribution id
  (`Device.getFacebookAttributionId`, `Device.java:292-333`). Reads another app (FB), but
  it is the sanctioned FB-ads attribution pattern.
- `content://com.google.android.gsf.gservices`, `...gms.phenotype`,
  `...gms.instantapps.provider` — Google Play services internals.
- `content://com.tencent.mm.sdk.comm.provider/*` — WeChat SDK IPC (pay/share/mini-program).
- `content://downloads/public_downloads` — Download manager.

**No reads of SMS, call log, contacts, calendar, or other apps' private data.** This is a
clean negative.

## Installed-app enumeration
- `Device.getAppPackageList` (`Device.java:187-209`) uses `getInstalledApplications(8192)`,
  **gated behind `IF.isPrivacyAgreed`**, and there is **no `QUERY_ALL_PACKAGES`** permission,
  so on target SDK 35 results are limited to `<queries>`-visible apps. Classification:
  **targeted/limited, consent-gated — not bulk device inventory.**
- `Device.getProcessName` / `getRunningAppProcesses` — running process names. On modern
  Android this returns essentially only the app's own processes. Classification:
  **self-inspection / anti-cheat.**

## Process execution
- `org/hcg/util/DeviceUtil.java` uses a `ProcessBuilder` to run a shell-style command and
  read `getInputStream()` — a `getprop`/device-property style read for device info.
  No evidence of downloading or executing remote payloads. Classification:
  **device fingerprint / anti-cheat utility.**
- Other `Runtime.exec`/`ProcessBuilder` occurrences are inside SDKs (Tencent Bugly,
  Elex chatservice, Apache Commons).

## Root / emulator detection
- `org/hcg/util/DeviceUtil.java:158-163` `isEmulator()` checks `Build.FINGERPRINT` for
  `generic`/`vbox`/`test-keys`, `Build.MODEL` for `google_sdk`/`Emulator`/`MuMu`/`virtual`,
  `Build.SERIAL`, and `Build.MANUFACTURER` for `Genymotion`.
- Classification: **standard anti-cheat / emulator detection**, not malicious. It is used to
  flag cheat-prone environments, not to exfiltrate data.

## `/proc` and `/sys` access
- `Device.java` reads `/proc/meminfo`, `/proc/cpuinfo`, `/sys/class/thermal/thermal_zone0/*`
  (lines 353-463) for memory/CPU/thermal — **performance tuning + device fingerprint**, all
  world-readable, no privilege escalation.

## Verdict
No out-of-bounds behavior of concern. Everything found is either (a) sanctioned SDK IPC
(Facebook/WeChat/Google), (b) self-inspection and anti-cheat (emulator/root detection,
process/mem/CPU reads), or (c) consent-gated, permission-limited installed-app listing. The
only capability worth a runtime check is **clipboard read timing**. No reading of other
apps' private user data, no privilege escalation, no remote code execution path found in the
Java/Lua layers. (Native `libgame.so` semantics remain a stated blind spot — see [10](10-coverage.md).)
