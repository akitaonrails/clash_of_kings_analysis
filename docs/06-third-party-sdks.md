# 06 — Third-Party SDK Inventory

By package namespace under `_work/jadx-src/sources/` (file counts indicate footprint, not
importance). Native: `libBugly.so`, `libnative-keys-storer.so`.

## Analytics / crash / attribution
| SDK | Evidence | Data it can receive | Vendor origin |
|---|---|---|---|
| **Tencent Bugly** | `com/tencent/bugly` (179 files incl. WeChat), `libBugly.so`, `android.bugly.qq.com`, `rqd.uu.qq.com` | Crash stacks, device model/OS, app version, logs | **China (Tencent)** |
| **Elex BI** (first-party) | `com/bi/demo` (28 files), `bi-us-app.elexapp.com` | Android ID, GAID, IP, device/phone info, events (RSA-encrypted) | China (Elex) |
| **Google Firebase** | `com/google/firebase` (393 files), Analytics/Crashlytics/Messaging/Installations, `*.firebaseio.com` | Analytics events, crash, push tokens, Realtime DB (forum/alliance) | US (Google) |
| **Branch.io** | `io/branch` (79 files), `bnc.lt`, `app.link` | Install attribution, deep-link params, device signals | US (Branch) |
| **Indicative** | `INDICATIVE_API_KEY` in `libnative-keys-storer.so` | Product analytics events | US (Indicative/mParticle) |

## Advertising
| SDK | Evidence | Notes |
|---|---|---|
| **Google AdMob / GMS Ads** | `com/google/android/gms/ads` (441 files), `doubleclick.net`, `googleadservices.com` | The only ad SDK present |

**Reassuring negative — no ad-mediation networks bundled.** Explicitly checked and
**absent**: AppsFlyer, Adjust, AppLovin, ironSource, Unity Ads, Vungle, Mintegral,
ByteDance/Pangle. For a game of this scale that is a notably clean ad-SDK profile
(attribution is Branch-only; ads are AdMob-only).

## Social login / share (regional)
| SDK | Package | Region |
|---|---|---|
| Facebook | `com/facebook` (398 files) | Global |
| WeChat | `com/tencent/mm` | China |
| Sina Weibo | `com/sina` (65 files) | China |
| Naver | `com/naver` (142 files) | Korea |
| VK | `com/vk` (928 files) | Russia |
| Twitter/X | `com/twitter` (246 files) | Global |
| Amazon | `com/amazon` (178 files) | Global |
| DMM | `com/dmm/*` | Japan |
| Google Sign-In | `com/google/android/gms/auth` | Global |

The breadth of regional login SDKs reflects a globally-published title with China, Korea,
Japan, Russia storefront variants. Each login SDK receives whatever profile the user
authorizes at sign-in (name, id, email/token) — standard OAuth scope, only if the user
chooses that provider.

## Billing / payments
| SDK | Package / native | Notes |
|---|---|---|
| Google Play Billing | GMS | Primary purchase rail |
| **AppCoins (Aptoide)** | `com/appcoins` (218 files), `libnative-keys-storer.so`, `wallet.appcoins.io` | **Alternative billing** rail; native key holder stores its API key |

## Cloud / infra
| SDK | Package | Use |
|---|---|---|
| AWS SDK | `com/amazonaws` (1158 files) | S3 transfer, Cognito (via `acs.amazonaws.com`) |
| Cocos2d-x | `org/cocos2dx` (35 Java + `libgame.so`) | Engine + Lua bridge |

## Customer support / chat
| SDK | Package | Origin |
|---|---|---|
| AIHelp | `net/aihelp` (571 files) | Global support SDK |
| Sobot | `com/sobot` (18 files) | **China** support SDK |
| Elex chat (`cok.chat`) | `com/elex/chatservice` (part of 1167 `com/elex` files) | First-party in-game chat |

## Push
- Firebase Cloud Messaging (`com.hcg.cok.fcm.*`) — primary.
- **Baidu Push** — manifest permission `baidu.push.permission.WRITE_PUSHINFOPROVIDER.*` (China push channel).

## Takeaway
The SDK stack is heavy but coherent for a global Chinese-published strategy game: one ad
network (AdMob), one attribution SDK (Branch), first-party + Tencent + Firebase analytics,
many regional login providers, and dual billing (Google + AppCoins). The two things a
privacy-conscious user should note are **Tencent Bugly** (China analytics/crash) and the
**Elex BI** telemetry pipeline; both are industry-normal for this publisher category.
