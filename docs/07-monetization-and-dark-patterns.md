# 07 — Monetization & Dark Patterns

This is the game-specific, first-class question. Evidence is from the **plaintext Lua**
under `unpacked/assets/lua_static/game/`. Note: **purchase/RNG resolution is server-side**
— the client sends a command and renders the result — so exact enforced odds and prices
are a residual blind spot (see [10](10-coverage.md)). What the client code *does* prove is
the *presence and design* of each mechanic.

## 1. Loot boxes / gacha ("luck draw", 抽卡 / 招募)
Multiple randomized-reward "luck draw" systems exist:
- Hero recruitment — `game/hero/LuckDraw/HeroLuckDrawView.lua` (奖池 "prize pool", 招募1次/10次 "recruit 1×/10×")
- Magic skill draw — `game/magic/LuckDraw/MagicLuckDrawView.lua`
- Formation training draw — `game/formationTrain/luck/FTLuckDrawView.lua` (+ `new/luck/`)
- Arms drill, anniversary draws — `game/anniversary11/ArmsDrill/*`

Mechanics observed: **free + paid draws** (`免费` free single pull vs paid premium pull),
**10-pull bundles**, and per-pool free-draw cooldowns/countdowns
(`v_normalFreeTime`, `v_seniorFreeTime` in `CommonPopup/OverView/Cell_Info/Cell_Magic.lua`).

### Odds ARE disclosed in-game (regulatory positive)
Dedicated probability-display screens exist and render rates as percentages:
- `game/magic/LuckDraw/MagicLuckDrawProbability.lua` — builds rows from a `rate_show`
  config string and sets each label to `rate.."%"` (`:initView`, the `for k=1,6` loop).
- `game/formationTrain/luck/FTLuckDrawProbability.lua` (+ `_ui`)

Rates come from config groups (e.g. `getPropByIdGroup("magic_skill_rate", propid, "rate_show")`),
so the player can view published drop rates before drawing. This is meaningful for
EU/Belgium/Netherlands loot-box scrutiny: the app **does surface odds**. Caveat: the client
displays odds from config; the **actual draw is resolved server-side** (`cmdManager`/
`getniManager` send pattern in `FTLuckDrawView.lua`), so static analysis cannot confirm the
server honors the displayed percentages.

## 2. FOMO / urgency / limited-time (pervasive)
Countdown/urgency scaffolding is everywhere (ripgrep file counts under `lua_static/`):

| Signal | Files |
|---|---|
| `leftTime` | 517 |
| `countDown` | 94 |
| `remainTime` | 60 |
| `limitTime` | 43 |
| `LimitTimeGift` (dedicated system) | 9 |

Dedicated limited-time offer systems: `game/LimitTimeGift/`, `game/LiBao/TimeRewardView.lua`,
plus countdown-gated activities across `game/activity/`, `game/dailyActivity/`,
`game/FestivalActivities/`. Urgency-driven offers are a core, deeply-integrated pattern here.

## 3. VIP tiers / pay-to-win scaling
`game/Vip/` implements a VIP/"Duke" progression (`VipDetailView`, `VipDukeMgr`,
`VipDukeNode*`, `VipDetailCell_store`). VIP level unlocks escalating perks and store tiers —
the classic strategy-game paid-progression ladder. Combined with resource/speed-up
purchases, this is a **pay-to-win** economy (advantage scales with spend), industry-standard
for the 4X/strategy genre but material for players.

## 4. Escalating recharge / spend ladders (whale-targeting)
- `game/RechargeLegend/`, `game/RechargeLegendKingdom/` — **cumulative recharge** reward
  ladders (`RechargeLegendCell`, `RechargeLegendController`, `RechargeLegendRankCell`,
  `RechargeLegendMaiShou`): spend more → unlock bigger rewards, with **spend leaderboards**
  (`RankCell`/`RankNode`) that gamify and socially reinforce heavy spending — a whale-
  targeting design.
- `game/GreenServerNewBp`, `game/HeroBP` — **Battle Pass** (free + paid track).

## 5. First-purchase & subscription incentives
| Mechanic | Evidence |
|---|---|
| First-recharge bonus | `firstRecharge`/`firstCharge` (10 / 16 files) |
| Monthly card (subscription) | `monthCard` (105 files); `game/LiBao/NewSubscribe/` (`NewSubscribeMgr`, `LuaSubscribeView`) |
| Growth fund | `growthFund` (25 files) |
| Daily gift | `dailyGift`, `game/dailyActivity/` |
| Gift-pack storefront | `game/LiBao/` (礼包 "gift pack" — large subsystem) |
| Deposit-for-return "Bank" | `game/Bank/`, `game/Bank_new/` |
| Score/currency malls | `game/ScoreMall/`, `game/NewAllianceStore/`, `game/store/`, `game/shop/` |

The `NewSubscribe` system gates behind `fun_subscribe` and opens `LuaSubscribeView` — a
recurring monthly-card style subscription (billed via the Google/AppCoins rails in [06](06-third-party-sdks.md)).

## 6. Youth protection / regulatory (`game/AntiAddiction/`)
A Chinese **anti-addiction + real-name authentication** system is present
(`AntiAddictionController`, `AntiAddictionRegisterView` — "防沉迷实名认证", `AntiAddictionTipsView`).
This enforces real-name registration and play-time/spend limits for minors, per Chinese
regulation. Its presence is a compliance positive for the China variant; whether it is
active in the Google Play/global build is server-config-driven (blind spot).

## Assessment
Clash of Kings deploys the **full modern F2P monetization toolkit**: gacha loot boxes,
pervasive FOMO countdowns, VIP pay-to-win tiers, cumulative-spend whale ladders with
leaderboards, first-purchase hooks, subscriptions, growth funds, and gift-pack malls. This
is **aggressive but industry-standard** for the 4X-strategy genre — not unique to this
title. The genuinely mitigating factors: **drop-rate odds are disclosed in-game**, and a
**real-name/anti-addiction** system exists for minors. The genuinely concerning patterns:
**spend leaderboards** that socially amplify whale behavior, and the fact that all RNG is
server-authoritative and thus unverifiable from the client.
