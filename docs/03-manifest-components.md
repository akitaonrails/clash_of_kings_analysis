# 03 — Manifest Components

Source: `_work/jadx-res/resources/AndroidManifest.xml`, parsed with `xml.etree`.
"Exported" = `android:exported="true"` **or** has an `<intent-filter>` with no explicit
`exported="false"`.

## Main entry
- `com.clash.of.kings.EmpireActivity` — main launcher activity (exported, LAUNCHER intent filter). This is the Cocos2d-x host activity.

## Exported activities (12) — nearly all are SDK OAuth/deeplink callbacks
| Activity | Belongs to | Guard |
|---|---|---|
| `com.clash.of.kings.EmpireActivity` | first-party (game) | LAUNCHER |
| `com.hcg.cok.gp.wxapi.WXEntryActivity` | **WeChat** SDK callback | intent-filter |
| `com.dmm.android.sdk.olgid.*` (×3) | **DMM** (Japan) login | intent-filter |
| `com.elex.timeline.view.MainActivity` | first-party (Elex timeline) | intent-filter |
| `com.facebook.CustomTabActivity` | **Facebook** login | intent-filter |
| `com.amazon.identity.auth.device.workflow.WorkflowActivity` | **Amazon** login | intent-filter |
| `com.nhn.android.naverlogin.ui.OAuthLoginActivity` | **Naver** (Korea) login | — |
| `com.appcoins.sdk.billing.{Uri,WebIap}CommunicationActivity` | **AppCoins** billing | intent-filter |
| `com.sina.weibo.sdk.share.ShareTransActivity` | **Sina Weibo** share | intent-filter |

These are standard OAuth/share/billing callback activities. They receive intents by
design (deeplink redirect targets); this is normal SDK behavior, not a first-party
data-exposure surface.

## Exported services (10)
Standard framework/SDK services — Firebase Instance ID, FCM (`com.hcg.cok.fcm.MyMessagingService`,
`MyIDService`), `androidx.work` `SystemJobService` (guarded `BIND_JOB_SERVICE`),
AWS `TransferService`, Sobot polling (`com.sobot.web.service.SobotPollingService`),
GMS `RevocationBoundService` (permission-guarded), local-notification services under
`org.hcg.notifies.*`. No first-party service exposes an unguarded command surface of concern.

## Exported receivers (8)
Firebase/FCM receivers (permission-guarded with `com.google.android.c2dm.permission.SEND`),
`org.hcg.notifies.*` local-notification receivers, `com.clash.of.twitter.TwitterReceiver`,
a legacy `MyAnalyticsReceiver`, and `androidx.work` `DiagnosticsReceiver` (guarded `DUMP`).

## Exported providers (1)
- `com.facebook.FacebookContentProvider` — exported with no explicit permission. This is
  **standard Facebook SDK** behavior; the authority embeds the app id, and it exposes only
  FB-SDK image-sharing, not app data. Not a first-party leak.

## Verdict
No exported first-party component exposes sensitive data or an unguarded privileged
action. The exported set is dominated by well-known SDK login/share/billing callbacks,
which are exported by necessity. The one unguarded provider is Facebook's, which is benign
by design. **No red flags at the component level.**
