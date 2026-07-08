# AGENTS.md — Clash of Kings Privacy & Behavior Analysis

You are picking up a **static reverse-engineering privacy/behavior analysis** of the
**Clash of Kings** Android game. This file is your full brief. The same methodology
was proven on a sibling project (`~/Projects/tiktok_analysis`) — mirror its rigor,
structure, and honesty standards.

## Mission

Answer, with evidence:
1. What data does the app gather from the device/user and send to its servers (and
   to third parties)?
2. Where does it "dial home" — which servers, operated by whom, in which regions?
3. Does it reach **out of bounds** (other apps, OS internals) beyond its function?
4. **Monetization & dark patterns** — loot-box/gacha odds, FOMO timers, pay-to-win,
   whale-targeting, deceptive pricing. (For a strategy game this is a first-class
   question, not an afterthought — loot boxes draw gambling-regulation scrutiny in the
   EU/Belgium/Netherlands.)
5. Any malicious code patterns.

Deliver a `docs/` report set (structure below) + the decompiled source, committed to git.

## Ground truth about THIS app (from initial recon — verify, don't trust blindly)

| Fact | Value |
|---|---|
| File | `com-hcg-cok-gp-762862-75458277-...apk` (single APK, ~363 MB) |
| Package (likely) | `com.hcg.cok.gp` — Clash of Kings, publisher **Elex** (Chinese) |
| Engine | **Cocos2d-x with Lua** (`assets/cocos/cocos2d/*.lua`, `libgame.so`) |
| Dex | 7 (thin — Java is mostly SDK glue; **real game logic is in Lua + native**) |
| Native libs | `libgame.so` (engine+game), `libBugly.so` (**Tencent** crash/analytics), `libnative-keys-storer.so` (custom crypto/secrets) |
| ABIs | arm64-v8a, armeabi-v7a |

**Critical difference from a normal app:** most logic is **NOT in the Java/dex**. It's
in **Lua scripts** (under `assets/`, possibly XXTEA-encrypted `.luac`) and in
`libgame.so`. A dex-only analysis will miss almost everything. You MUST analyze the
Lua and native layers.

## Analysis principles (non-negotiable — these are what made the sibling report credible)

1. **"Capability present" ≠ "behavior proven."** Static code shows what the app is
   *built to do*, not what it sends at runtime. Say so, every time.
2. **Cite `file:line`** for every substantive claim.
3. **Separate first-party from bundled-SDK code.** A `content://sms` string inside an
   ad SDK or a compliance monitor is not the game reading your SMS.
4. **Flag what you cannot see:** native `.so` semantics (string-scan only unless you
   disassemble), encrypted/obfuscated strings, runtime-decrypted Lua, server-pushed config.
5. **Be fair and calibrated.** Don't sensationalize. Distinguish "aggressive but
   industry-standard" from "genuinely unusual." Note reassuring negatives explicitly.
6. **Full-corpus, not sampled.** Use `ripgrep` across the whole decompiled tree AND the
   Lua AND native strings. State coverage and residual gaps honestly at the end.

## Environment & tools (already installed)

`jadx` (1.5.x), `ripgrep` (`rg`), `python3`, `git`, `git-lfs`, `unzip`, `strings`.
For Lua: a Cocos2d-x **XXTEA** decryptor may be needed if `.luac` files are encrypted
(see Phase 7). `apktool` is optional for smali/resources.

## Phased methodology (run in order; adapt commands to the real filenames)

### Phase 0 — Repo setup
```sh
cd ~/Projects/clash_of_kings_analysis
git init
printf '*.apk\n*.xapk\n*.dex\nunpacked/\n_work/\n' > .gitignore   # keep the big binary out
git lfs install --local
# .gitattributes: route any committed binary through LFS (png/so/dex/etc.)
git add .gitignore .gitattributes AGENTS.md && git commit -m "init: analysis scaffold"
```
Decompiled Lua/Java is text → committed directly. The APK stays gitignored. Ask the
user for a GitHub remote (the sibling repo pushed to `git@github.com:akitaonrails/...`).

### Phase 1 — Unpack + manifest + permissions
```sh
mkdir -p unpacked _work docs docs/_evidence
unzip -o -q *.apk -d unpacked/
jadx --no-src -d _work/jadx-res unpacked/../*.apk       # decodes AndroidManifest + resources
# Parse permissions & components with python xml.etree (see sibling report 02/03).
```
Produce: permission table (classified: expected/notable/suspicious; note ABSENT
dangerous perms too), and exported components (activities/services/receivers/providers)
— flag any exported provider/service with no permission guard.

### Phase 2 — Decompile Java + extract native + extract Lua
```sh
# Full Java decompile (7 dex → fast)
jadx --no-res -j 8 -d _work/jadx-src *.apk
# Native libs + strings (BOTH ABIs; arm64 is primary)
mkdir -p _work/so && unzip -o -q *.apk 'lib/arm64-v8a/*' -d _work/so
for f in _work/so/lib/*/*.so; do strings -n 8 "$f"; done > _work/native_strings.txt
# Lua assets (THE important part for a Cocos2d-x game)
mkdir -p _work/lua && unzip -o -q *.apk 'assets/*' -d _work/lua
find _work/lua -iname '*.lua' -o -iname '*.luac' | head       # inventory
```

### Phase 3 — Endpoint / "dial-home" census (Java + native + Lua)
```sh
# hosts from ALL sources
{ rg -oiN --no-filename 'https?://[a-z0-9._~:/?#%-]+' _work/jadx-src _work/lua 2>/dev/null;
  strings -n 6 _work/so/lib/*/*.so | rg -oiN 'https?://[a-z0-9._~:/?#%-]+'; } \
 | sed -E 's#https?://##; s#[/?"].*##' | tr 'A-Z' 'a-z' | sort -u > docs/_evidence/hosts.txt
# also bare domains (game servers, analytics, ad networks, CDN)
rg -oiN --no-filename '([a-z0-9-]+\.)+(com|net|org|cn|io|gg)' _work/lua _work/jadx-src 2>/dev/null | sort -u
```
Categorize each host: game backend / CDN / **analytics (Tencent Bugly, others)** / ad
networks / social login (Facebook, Google) / payment / unknown. Note Chinese-publisher
infrastructure and any China-region endpoints. Flag any unattributable host.

### Phase 4 — Privacy-sink census (Java + Lua + native strings)
Grep the full tree for each sink and record **file counts + classes**, not just hits:
location, contacts, clipboard (`getPrimaryClip`), telephony IDs (`getDeviceId`,
`getSimCountryIso`, `getSubscriberId`), Wi-Fi/BT scan, `getInstalledPackages`,
advertising ID, `MediaProjection`, `SensorManager`, camera/mic, `AccountManager`.
Do the same conceptually in Lua (search for `device`, `imei`, `mac`, `location`,
`clipboard`, `getInfo`). Distinguish game-feature use from fingerprinting.

### Phase 5 — Out-of-bounds OS / cross-app scan
Grep Java+native for: `content://` authorities (sms/call_log/calendar/other-apps),
`Runtime.exec`/`ProcessBuilder` (list the actual commands), `/proc`//`/sys`//`/data/data/`
paths, `su`/root-detection binaries, `getInstalledPackages` full-list vs targeted.
Verdict per finding: reading other apps' data / privilege escalation / bulk
enumeration — OR self-inspection / anti-cheat / device fingerprint. (Games often ship
**anti-cheat/emulator/root detection** — classify it as such, not as malice.)

### Phase 6 — Third-party SDK inventory
Enumerate SDKs by package/lib signature: **Tencent Bugly** (confirmed), ad networks
(AdMob, AppLovin, ironSource, Unity Ads, Facebook Audience, Mintegral, Vungle…),
attribution (AppsFlyer/Adjust), analytics, social login, payment (Google Play Billing,
possibly Chinese SKUs). For each: what data it receives, endpoint, and whether it's a
Chinese vs Western vendor.

### Phase 7 — Lua game logic: MONETIZATION & DARK PATTERNS (game-specific, high priority)
This is where a strategy game differs most from a social app.
```sh
# If Lua is plaintext, grep directly. If .luac is XXTEA-encrypted (common in Cocos2d-x),
# the key is usually in libgame.so or the loader — search strings for it, or look for
# xxtea_decrypt / 'xxtea' / a sign key passed to cc.setXXTEAKeyAndSign.
rg -i 'xxtea|setXXTEAKey|luaSetXXTEA' _work/jadx-src _work/native_strings.txt
# Monetization / loot-box / gacha signals:
rg -il 'gacha|lootbox|loot_box|draw_rate|drop_rate|probability|reward_pool|vip|whale|gift_pack|first_recharge|limited_time|flash_sale|bundle|discount|countdown|energy|stamina|treasure|lucky|spin|roulette|summon' _work/lua
```
Report: loot-box / random-reward mechanics and any **published drop rates**;
limited-time / countdown / FOMO offers; VIP tiers & pay-to-win scaling; first-purchase
and escalating recharge incentives; energy/timer gating; and whether odds are disclosed
(regulatory relevance). Cite the Lua files.

### Phase 8 — Obfuscated config / string decode
If configs/strings are obfuscated (XOR, XXTEA, base64+cipher), brute-force simple
schemes (single-byte XOR worked on the sibling project with key `0x55`). Save decoded
artifacts to `docs/_evidence/`.

### Phase 9 — Coverage & completeness statement
End with an honest matrix: what was fully scanned (Java, Lua, native strings, manifest)
vs. residual blind spots (native `.so` semantics, encrypted/runtime-decrypted Lua,
server-pushed config, anything downloaded post-install). State confidence per claim.

## Report structure to produce (in `docs/`, markdown)

Mirror the sibling project, adjusted for a game:
- `README.md` (docs index + method + reproduce steps)
- `01-app-overview.md` — package, engine (Cocos2d-x/Lua), dex/native/Lua inventory
- `02-permissions.md`
- `03-manifest-components.md`
- `04-network-endpoints.md` — the dial-home map
- `05-data-collection.md` — identifiers, location, clipboard, sensors, etc.
- `06-third-party-sdks.md` — Tencent Bugly, ad networks, attribution
- `07-monetization-and-dark-patterns.md` — **loot boxes, FOMO, pay-to-win, drop rates**
- `08-os-and-clipboard-access.md` — out-of-bounds verification
- `09-assessment.md` — evidence-weighted verdict + dynamic follow-ups needed
- `10-coverage.md` — completeness/honesty statement
- Plus a plain-language **"what it gathers about you"** summary in the root `README.md`.

Also write a **root `README.md`** that is user-friendly: TL;DR, "what it collects,"
version analyzed, source of the APK, links to each report, and caveats.

## Git / push conventions
- Commit the decompiled Java **and the Lua sources** (text) + decoded configs + docs.
- Keep the `.apk` gitignored; Git LFS for any committed binaries.
- End commit messages with: `Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>`
- Only push when the user asks; confirm the remote with them first.

## Anti-hallucination reminders
- If you didn't read the line, don't claim what it does — grep it and open it.
- Native `.so` and encrypted Lua are black boxes until decrypted/disassembled — say so.
- A capability's presence is not proof it fires; the real payloads need dynamic capture
  (rooted device/emulator + MITM proxy + Frida). Note this as the follow-up.

## Reference
The proven end-to-end example (reports, evidence, decompiled source, DIY guide) lives
at `~/Projects/tiktok_analysis` (pushed to GitHub). Read its `docs/09-deep-scan-
coverage.md` and `docs/11-diy-reproduce-guide.md` for the exact rigor and command
patterns to replicate here.
