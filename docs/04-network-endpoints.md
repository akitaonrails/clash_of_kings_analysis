# 04 — Network Endpoints ("Dial-Home" Map)

Method: URL + bare-host census across `_work/jadx-src` (Java), `unpacked/assets` (Lua),
and native strings (`_work/native_strings.txt`). Full ranked list:
[`_evidence/hosts.txt`](_evidence/hosts.txt) — **227 unique hosts**.

Reminder: presence of a host string ≠ proof the app contacts it at runtime. Many strings
sit in bundled SDKs or config. Categorization below is by attribution, not by observed traffic.

## First-party — Elex / Clash of Kings infrastructure
The publisher's own back-end spans several domains. Elex is a Chinese company; its infra
mixes US-fronted and China-region endpoints.

| Host(s) | Role |
|---|---|
| `p1cok.elexapp.com`, `p3cok.elexapp.com`, `public.cok.elexapp.com`, `cok.middle.elexapp.com`, `api-config.middle.elexapp.com` | Game back-end / API |
| `accountapi1.elexapp.com`, `auth.travellet.net` | Account / auth |
| `cok.eleximg.com`, `cdn1.cok.eleximg.com`, `cokcn.eleximg.com`, `c3cdn.elexapp.com`, `lx3.cok.elexapp.ccgslb.net` | CDN (assets); `ccgslb.net` = ChinaCache CDN |
| `asset.cok.chat`, `cok-chat-asset.elex-tech.net`, `cok-chat-cdn-service.elex-tech.net`, `microblog.service.cok.chat`, `api-config.service.cok.chat` | **In-game chat / social service** (`cok.chat`) |
| **`bi-us-app.elexapp.com`**, **`bisdk.elexapp.com`**, **`bisdk-us.elexapp.com`**, **`collect.service.cok.chat`**, **`log.cok.elexapp.com`** | **Telemetry / business-intelligence / event collection** (see [05](05-data-collection.md), [06](06-third-party-sdks.md)) |
| `cnpay.cok.elexapp.com:9527`, `cnpay.cok.elexapp.com:8080`, `cnac.cok.elexapp.com`, `cok-pay.elex.com` | **Payment** (`cnpay` = China pay) |
| `cok-aliyun.elexmobile.com` | **Alibaba Cloud (Aliyun)**-fronted endpoint |
| `translate.elexapp.com` | In-game translation |
| `share.elexapp.com`, `cokplayer-sharecode.elexapp.com`, `linebak.elexapp.com` | Share / referral |
| `gm.cok.elexapp.com`, `api-survey.elex.com`, `wj.qq.com` | GM tools / player surveys (`wj.qq.com` = Tencent Questionnaire) |

### Leaked internal / non-production endpoints (build hygiene)
The following internal-looking hosts and IPs are baked into strings — they should not ship
in a release build and suggest imperfect build hygiene, though they are not themselves a
user-data risk:
- `git.elex-tech.com`, `elexcs-console-test.elex-tech.com`, `elexcs-console.elex-tech.net`, `elex-work.feishu.cn` (Feishu/Lark internal workspace)
- Hardcoded IP:port endpoints: `10.1.3.209:8181`, `10.0.2.2:20005` (RFC1918 / emulator loopback), `47.92.107.65:81`, `47.75.223.55:8209` (Alibaba Cloud ranges), `169.45.155.123:8080/8081`, `184.173.82.76` (SoftLayer/IBM)

## Third-party — analytics / crash
| Host | Vendor | Notes |
|---|---|---|
| `android.bugly.qq.com`, `astat.bugly.qcloud.com`, `rqd.uu.qq.com` | **Tencent Bugly** | Crash + analytics (China). Native `libBugly.so`. |
| `bi-us-app.elexapp.com` (first-party, listed above) | Elex BI | Event telemetry with RSA-encrypted payloads |
| `*.firebaseio.com` (`forumdb*`, `cokallianceshare`, `fabled-emissary-679`) | **Google Firebase Realtime DB** | Forum/alliance data channels |
| `INDICATIVE_API_KEY` (in `libnative-keys-storer.so`) | **Indicative** | Product analytics key bundled via AppCoins SDK |

## Third-party — advertising
| Host | Vendor |
|---|---|
| `googleads.g.doubleclick.net`, `pubads.g.doubleclick.net`, `ad.doubleclick.net`, `www.googleadservices.com` | **Google AdMob / DoubleClick** |
| `googlemobileadssdk.page.link` | AdMob SDK deeplink |

No third-party ad-mediation networks (AppLovin, ironSource, Unity Ads, Vungle, Mintegral)
were found — see [06](06-third-party-sdks.md).

## Third-party — attribution / deeplink
| Host | Vendor |
|---|---|
| `bnc.lt`, `cdn.branch.io`, `help.branch.io`, `clashofkings.app.link`, `branch.app.link` | **Branch.io** (install attribution + deep links) |

## Third-party — social login / share
Facebook (`graph.facebook.com`, `www.facebook.com`, `fb.me`, `fb.gg`), WeChat
(`open.weixin.qq.com`, `long.open.weixin.qq.com`), Sina Weibo (`api.weibo.com`,
`open.weibo.cn`), Naver (`nid.naver.com`, `cafe.naver.com`, `global.apis.naver.com`),
VK (`oauth.vk.com`, `api.vk.com`), Twitter/X (`api.twitter.com`, `upload.twitter.com`),
Google (`www.googleapis.com`), Amazon login, DMM (Japan).

## Third-party — payment / store / cloud
- Google Play Billing; **AppCoins** (`wallet.appcoins.io`) alternative billing.
- China / OEM stores referenced: `cok.mi.com` (Xiaomi), Baidu push, Aliyun.
- AWS: `s3.amazonaws.com`, `s3-us-west-1.amazonaws.com`, `acs.amazonaws.com` (Cognito/S3 via the bundled AWS SDK).

## Third-party — customer support
- AIHelp (`net.aihelp.*`, 571 Java files) and Sobot (`com.sobot.*`) in-app support/chat.

## Regional / jurisdiction note
The infrastructure is a globally-distributed mix. First-party data flows to **Elex-operated
endpoints, some China-region / Aliyun / ChinaCache-fronted** (`cnpay`, `cnac`,
`cok-aliyun.elexmobile.com`, `*.eleximg.com`, `ccgslb.net`). Analytics reaches **Tencent
Bugly (China)** and Google Firebase (US). For a Chinese-published title this is expected,
but users should understand telemetry and payment traffic can traverse China-region infra.
