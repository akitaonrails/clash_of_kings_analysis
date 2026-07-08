# 10 — Coverage & Completeness Statement

Honest accounting of what was and was not analyzed, and confidence per claim type.

## What was fully covered
| Layer | Method | Completeness |
|---|---|---|
| **AndroidManifest / resources** | `jadx --no-src` decode + `xml.etree` parse | Complete |
| **Java (all 7 dex)** | `jadx --no-res -j 8` → ~28,824 `.java`; full ripgrep sweep | Complete (52 jadx decompile errors on individual methods, noted below) |
| **Lua** | 11,930 **plaintext** `.lua` extracted; full ripgrep sweep; key files read | High — no encryption barrier |
| **Native strings** | `strings -n 8` on both ABIs; `libgame.so`, `libBugly.so`, `libnative-keys-storer.so` | String-level only |

Sweeps were **full-corpus**, not sampled: endpoint, privacy-sink, out-of-bounds, SDK, and
monetization censuses ran across the entire Java + Lua tree plus native strings.

## Residual blind spots (what static analysis cannot see)
1. **Native `.so` semantics.** `libgame.so` (59 MB) holds the Cocos2d-x engine and compiled
   game/native logic. We string-scanned it but did **not** disassemble instructions. Any
   identifier collection, endpoint, or crypto implemented purely in native code beyond its
   string constants is **not** covered.
2. **Runtime payloads.** We prove *capability*, never *transmission*. What is actually sent
   to `bi-us-app.elexapp.com`, `cok.chat`, Bugly, Firebase, Branch, and AdMob — and how
   often — requires a MITM proxy capture. Not done.
3. **Server-side logic.** Gacha RNG, drop-rate enforcement, pricing, and the anti-addiction
   gating are **server-authoritative**. The client shows odds from config and sends a draw
   command; we cannot verify the server honors the displayed percentages.
4. **Server-pushed config & feature flags.** Many systems gate on `FunOpenController`,
   `IF.isPrivacyAgreed`, BI `COMPLIANCE` mode, and remote switches
   (`bisdk.elexapp.com/...switch...php`). Their runtime values are set by the server.
5. **Post-install downloads.** A live game may fetch additional Lua/assets/config after
   first launch; anything not in the shipped APK is out of scope.
6. **Encrypted payloads.** Elex BI payloads are RSA-encrypted; we read the field assembly in
   Java but not ciphertext on the wire.
7. **jadx decompile errors.** ~52 methods failed clean decompilation (e.g.
   `Udid.generateUUID` shows a stub). Behavior inferred from surrounding code; a couple of
   method bodies are not fully reconstructed.

## Confidence by claim type
| Claim type | Confidence |
|---|---|
| Permissions, components, package/version | **High** (manifest is authoritative) |
| SDK presence, endpoint strings | **High** (present in code); **Medium** that each is actually contacted at runtime |
| First-party data-collection *capability* (identifiers, clipboard, device info) | **High** (code read directly with `file:line`) |
| Consent-gating (`isPrivacyAgreed`), IMEI-stub, RSA encryption | **High** (read in source) |
| Monetization mechanics *present* | **High**; exact odds/prices **Low** (server-side) |
| Absence of location/camera/mic/contacts/SMS + ad-mediation SDKs | **High** (searched full corpus; manifest confirms) |
| Native-only behavior | **Low** (string scan only) |
| Actual runtime data flows | **Not established** — dynamic testing required |

## Reproduce
See [`README.md`](README.md) for the exact command sequence. Raw host census:
[`_evidence/hosts.txt`](_evidence/hosts.txt).
