local PaoKuCommon = PaoKuCommon or {}
local size = cc.Director:getInstance():getIFWinSize()

PaoKuCommon.HpType = {
    Soldier = 1,
    Enemy = 2,
}

PaoKuCommon.EnemyState = 
{
    none = 1,
    --出生
    appear = 2,
    --移动
    move = 3,
    --攻击
    attack = 4,
    --死亡
    dead = 5
}

PaoKuCommon.MoveDirection = 
{
    No = 1,
    Left = 2,
    right = 3
}

PaoKuCommon.BarrelType = 
{
    People = 1,
    Weapon = 2,
}

PaoKuCommon.BarrierState = 
{
    Live = 1,
    Dead = 2,
}

PaoKuCommon.BulletState = 
{
    Live = 1,
    Dead = 2,
}

PaoKuCommon.PlayerState = 
{
    Live = 1,
    Dead = 2,
}

PaoKuCommon.EnemyMoveDirection = 
{
    Down = 1,
    Left = 2,
    Right = 3
}

PaoKuCommon.LevelPosType =
{
    LeftJustifying = 1,
    RightJustifying = 2,
    Percentage = 3,
}


PaoKuCommon.LevelItemType =
{
    Enemy = 1,
    Barrel = 2,
    Block = 3,
}

PaoKuCommon.LevelItemPosType =
{
    Left = 1,
    Center = 2,
    Right = 3,
    Size = 4,
}

PaoKuCommon.ConfigurationType =
{
    Bullet = 1,
    Barrel = 2,
    Block = 3,
    Enemy = 4,
    Player = 5,
    Map = 6,
}

-- 敌人类型
PaoKuCommon.EnemyType =
{
    Kulou = 1, 
    Yeren = 2, 
    Banrenma = 3, 
    Shitouren = 4, 
    Red = 5
}

-- 武器类型
PaoKuCommon.WeaponType = 
{
    BulletBlue = 1,
    BulletGreen = 2
}

-- 子弹碰撞物体类型
PaoKuCommon.CollisionType =
{
    Block = 1, 
    Barrel = 2,
    Enemy = 3,
}

PaoKuCommon.GameSpeed = 1/30
PaoKuCommon.Speed = 1/30
-- 板子加兵后新兵免疫：若干逻辑帧内不与 hp<0 的灭队板子结算（防与杀板重叠误触）
PaoKuCommon.BlockSpawnSoldierImmunityFrames = 2 * 1 / PaoKuCommon.GameSpeed
PaoKuCommon.isUseLocalConfig = false

PaoKuCommon.mapConfig = {
    {
        bottom_y = 250,
        enemyMinY = 250,
        removeY = 0,
        collisionStartDistance = 300,
        width = 100,
        angle = 10,
        heightOffset = 0,
        centerX = size.width / 2,
    },
    {
        bottom_y = 250,
        enemyMinY = 250,
        removeY = 0,
        collisionStartDistance = 300,
        width = 100,
        angle = 12,
        heightOffset = 0,
        centerX = size.width / 2 - 10,
    }
}

PaoKuCommon.SoldierConfig = 
{
    {
        index = 1,
        type = PaoKuCommon.ConfigurationType.Player,
        name = "Blue",

        radius = 55,
        hp = 5,
        speed = 1,

        spAnchorPoint = cc.p(0.54, 0.36),
        size = cc.size(30, 110),
        startScale = 0.6,
        hpBarOffset = cc.p(0, 130),
        spriteName = "Blue_Lv1@attack_0.png",

        isLocal = true,

        shengji = {
            jsonPath = 'Spine/Paoku/soldier_shengji',
            atlasPath = 'Paoku/sk_shengji_face',
            jsonNameFile = 'soldier_shengji.json',
            atlasNameFile = 'sk_shengji_face.atlas',
        },

        appear = {
            jsonPath = 'Spine/Paoku/soldier_appear',
            atlasPath = 'Paoku/sk_appear_face',
            jsonNameFile = 'soldier_appear.json',
            atlasNameFile = 'sk_appear_face.atlas',
        },

        shadowOffset = cc.p(-5, 10),
        shadowName = "paoku_shadow_player.png",
        shadowScale = 0.7,
    }
}
PaoKuCommon.WeaponConfig = {
    {
        index = 1,
        shootOffsetTime = 8 * PaoKuCommon.Speed,
        bulletUpOffset = cc.p(8, 138),
        bulletMoveOffset = cc.p(21, 134),
    },
    {
        index = 2,
        shootOffsetTime = 8 * PaoKuCommon.Speed,
        bulletUpOffset = cc.p(11, 128),
        bulletMoveOffset = cc.p(21, 120),
    },
    {
        index = 3,
        shootOffsetTime = 8 * PaoKuCommon.Speed,
        bulletUpOffset = cc.p(15.774, 136.485),
        bulletMoveOffset = cc.p(12.906, 139.811),
    },
    {
        index = 4,
        shootOffsetTime = 0,
        bulletUpOffset = cc.p(20.075, 138.377),
        bulletMoveOffset = cc.p(21.509, 124.754),
    },
}

PaoKuCommon.EnemyConfig = {
    {
        index = 1,
        hurt = 0,
        hp = 10000,
        speed = -100,
        atkSpeed = 1,

        spAnchorPoint = cc.p(0.53, 0.37),
        collisionSize = cc.size(25*2, 30),
        collisionOffset = cc.p(0, 0),
        size = cc.size(60, 90),
        startScale = 0.35,
        maxScale = 0.85,

        name = "Kulou",
        spriteName = "Kulou@move_0.png",

        hpBarOffset = cc.p(0, 120),

        shadowOffset = cc.p(0, 0),
        shadowName = "paoku_shadow_enemy.png",
        shadowScale = 0.5,
        --box = true,

        attackCount = 11
    },
    {
        index = 2,
        hurt = 0,
        hp = 10000,
        speed = -100,
        atkSpeed = 1,

        spAnchorPoint = cc.p(0.52, 0.27),
        attackAnchorPoint = cc.p(0.52, 0.37),
        collisionSize = cc.size(80, 60),
        collisionOffset = cc.p(0, 0),
        size = cc.size(100, 140),
        startScale = 0.5,
        maxScale = 0.85,

        name = "Yeren",
        spriteName = "Yeren@move_0.png",

        hpBarOffset = cc.p(0, 160),

        shadowOffset = cc.p(0, -10),
        shadowName = "paoku_shadow_enemy.png",
        shadowScale = 0.5,
        --box = true,
    },
    {
        index = 3,
        hurt = 0,
        hp = 10000,
        speed = -100,
        atkSpeed = 1,

        spAnchorPoint = cc.p(0.52, 0.27),
        attackAnchorPoint = cc.p(0.52, 0.37),
        collisionSize = cc.size(55*1.2, 75),
        collisionOffset = cc.p(0, 0),
        size = cc.size(110, 170),
        startScale = 0.5,
        maxScale = 0.85,

        name = "Banrenma",
        spriteName = "Banrenma@move_0.png",

        hpBarOffset = cc.p(0, 190),

        shadowOffset = cc.p(0, -10),
        shadowName = "paoku_shadow_enemy.png",
        shadowScale = 0.48,
        --box = true,
    },
    {
        index = 4,
        hurt = 0,
        hp = 10000,
        speed = -100,
        atkSpeed = 1,

        spAnchorPoint = cc.p(0.52, 0.34),
        attackAnchorPoint = cc.p(0.52, 0.37),
        collisionSize = cc.size(65*1.2, 75),
        collisionOffset = cc.p(0, 0),
        size = cc.size(140, 160),
        startScale = 0.5,
        maxScale = 0.85,

        name = "Shitouren",
        spriteName = "Shitouren@move_0.png",

        hpBarOffset = cc.p(0, 170),

        shadowOffset = cc.p(-5, 10),
        shadowName = "paoku_shadow_enemy.png",
        shadowScale = 0.56,
        --box = true,
    },
    {
        index = 5,
        hurt = 0,
        hp = 10000,
        speed = -100,
        atkSpeed = 1,

        spAnchorPoint = cc.p(0.5, 0.36),
        collisionSize = cc.size(25*2, 30),
        collisionOffset = cc.p(0, 0),
        size = cc.size(60, 90),
        startScale = 0.35,
        maxScale = 0.85,

        name = "Red",
        spriteName = "Red@move_0.png",

        hpBarOffset = cc.p(0, 120),

        shadowOffset = cc.p(0, 0),
        shadowName = "paoku_shadow_enemy.png",
        shadowScale = 0.5,
        --box = true,

        attackCount = 14
    }
}

PaoKuCommon.BulletConfig = {
    {
        index = 1,
        startScale = 1,
        size = cc.size(6, 46),
        spAnchorPoint = cc.p(0.47, 0.53),
        anchorPoint = cc.p(0.5, 0.5),

        effect = 1,
        spriteName = "paoku_bullet_1.png",

        attackSpeed = 1,
        distance = 600,
        hurt = 1,
        speed = 600,
        critRate = 5,
        crit = 2
    },
    {
        index = 2,
        startScale = 1,
        size = cc.size(6, 50),
        spAnchorPoint = cc.p(0.479, 0.46),
        anchorPoint = cc.p(0.5, 0.5),

        effect = 2,
        spriteName = "paoku_bullet_2.png",

        attackSpeed = 1,
        distance = 600,
        hurt = 1,
        speed = 600,
        critRate = 5,
        crit = 2
    },
    {
        index = 3,
        startScale = 1,
        size = cc.size(6, 50),
        spAnchorPoint = cc.p(0.479, 0.46),
        anchorPoint = cc.p(0.5, 0.5),

        effect = 2,
        spriteName = "paoku_bullet_2.png",

        attackSpeed = 1,
        distance = 600,
        hurt = 1,
        speed = 600,
        critRate = 5,
        crit = 2
    },
    {
        index = 4,
        startScale = 1,
        size = cc.size(6, 50),
        spAnchorPoint = cc.p(0.479, 0.46),
        anchorPoint = cc.p(0.5, 0.5),

        effect = 3,
        spriteName = "paoku_bullet_2.png",

        attackSpeed = 1,
        distance = 600,
        hurt = 1,
        speed = 600,
        critRate = 5,
        crit = 2
    },
    {
        index = 5,
        startScale = 1,
        size = cc.size(6, 50),
        spAnchorPoint = cc.p(0.479, 0.46),
        anchorPoint = cc.p(0.5, 0.5),

        effect = 3,
        spriteName = "paoku_bullet_2.png",

        attackSpeed = 1,
        distance = 600,
        hurt = 1,
        speed = 600,
        critRate = 5,
        crit = 2
    }
}

PaoKuCommon.BulletEffectConfig = {
    {
        index = 1,
        fireOffsetTime = 3 * PaoKuCommon.Speed,
        anchorPoint = cc.p(0.51, 0.42),
        explodeAnchorPoint = cc.p(0.4758254, 0.5598334),
    },
    {
        index = 2,
        fireOffsetTime = 3 * PaoKuCommon.Speed,
        anchorPoint = cc.p(0.526, 0.418),
        explodeAnchorPoint = cc.p(0.4940516, 0.5963069),
    },
    {
        index = 3,
        fireOffsetTime = 0,
        anchorPoint = cc.p(0.5305375, 0.4107148),
        explodeAnchorPoint = cc.p(0.4663907, 0.4739477),
    }
}

PaoKuCommon.BlockConfig = 
{
    {
        id = 1,
        type = PaoKuCommon.ConfigurationType.Block,
        spriteName = "xiaoyouxi_beiban_hong.png",
        changeSpriteName = "xiaoyouxi_beiban_lan.png",
        startScale = 0.4,
        maxScale = 1,
        value = -6,
        speed = -55,
        size = cc.size(156, 32),
        spAnchorPoint = cc.p(0.5569124, 0.217708),
        anchorPoint = cc.p(0.5, 0),
        fontSize = 70,
        needSymbol = 1,
        numberOffset = cc.p(0, 40),
    },
}

PaoKuCommon.BarrelConfig = 
{
    {
        id = 1,
        startScale = 0.4,
        maxScale = 1,
        value = 6,
        speed = -55,
        spAnchorPoint = cc.p(0.55, 0.415),
        size = cc.size(152, 124),
        typePosOffset = cc.p(0, 147),
        typeScale = 1,
        hurt = 2,
        barrelType = PaoKuCommon.BarrelType.People,
        soldierNumber = 1,
        numberOffset = cc.p(0, 46),
        fontSize = 50,
        explodeName = "Mutong@baozha_0.png",
        explodeScale = 3,
        spriteName = "Mutong@move_0.png",
    },
    {
        id = 2,
        startScale = 0.4,
        maxScale = 1,
        value = 6,
        speed = -55,
        spAnchorPoint = cc.p(0.55, 0.415),
        size = cc.size(152, 124),
        typePosOffset = cc.p(0, 126),
        typeScale = 1,
        hurt = 2,
        numberOffset = cc.p(0, 46),
        fontSize = 50,
        explodeName = "Mutong@baozha_0.png",
        explodeScale = 3,
        spriteName = "Mutong@move_0.png",
        weaponLevel = 2,
        barrelType = PaoKuCommon.BarrelType.Weapon,
    }
}


PaoKuCommon.xTrackDead = 30
PaoKuCommon.speedY = -55
PaoKuCommon.speedX = 70
PaoKuCommon.endOffsetY = 30

-- ============================================================================
-- 敌人「伪透视」缓动：speed / x 步长 / scale 都按统一缓动曲线沿 y 进度 t 变化
-- t = (birthY - y) / (birthY - enemyMinY) ∈ [0, 1]
--   speed factor = ySpeedFactorMin + ease(t) * (ySpeedFactorMax - ySpeedFactorMin)
--   scale        = startScale       + ease(t) * (maxScale       - startScale)
-- ease 输入输出都是 [0, 1]，可以自由换。下面给出常用缓动；把 PaoKuCommon.yProgressEase
-- 指到想要的函数即可。
-- ============================================================================

-- 先慢后快（sine ease-in）：远端缓启动，近端冲刺，符合"凑近时压迫感骤增"的直觉
function PaoKuCommon.easeInSine(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return 1 - math.cos(t * math.pi * 0.5)
end

-- 先慢后快·更夸张（quintic ease-in，t^5）：前半段几乎不动，末段拉爆，压迫感比 sine 强很多
function PaoKuCommon.easeInQuint(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return t * t * t * t * t
end

-- 先快后慢（sine ease-out）：远端就快、临近反而放缓，适合"远处突然出现 / 临近停顿"的氛围
function PaoKuCommon.easeOutSine(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return math.sin(t * math.pi * 0.5)
end

-- 先快后慢·更夸张（exponential ease-out，1 - 2^(-10t)）：
-- 起步就猛冲、迅速接近终点然后明显减速收尾，体感像"远处嗖一下就压过来、临近反而慢慢停"
function PaoKuCommon.easeOutExpo(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return 1 - 2 ^ (-10 * t)
end

-- 两头慢中间快（sine ease-in-out）：S 形
-- 通过 inOutSinePower 把 t 做 pre-warp（t^p）调拐点位置：
--   p = 1   → 标准对称 S，"中段快"在 t = 0.5
--   p < 1   → "中段快"提前（p 越小越早）；p > 1 → 推迟
-- 拐点 m 与 p 的换算：p = ln(0.5) / ln(m)
--   m=0.2→p≈0.43, m=0.3→p≈0.58, m=0.4→p≈0.76, m=0.5→p=1, m=0.6→p≈1.36, m=0.7→p≈1.94
-- 保证 f(0)=0、f(1)=1、两端导数 ≈ 0、C∞ 连续，无折点。
PaoKuCommon.inOutSinePower = 0.8
function PaoKuCommon.easeInOutSine(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return 0.5 - 0.5 * math.cos((t ^ PaoKuCommon.inOutSinePower) * math.pi)
end

-- 线性兜底
function PaoKuCommon.easeLinear(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return t
end

-- 当前使用的缓动函数（speed / scale / x 步长 共用同一条曲线）
PaoKuCommon.yProgressEase = PaoKuCommon.easeInOutSine


-- 缓动模式下的 speed factor 上下限：t=0 取 Min，t=1 取 Max
PaoKuCommon.ySpeedFactorMin = 0.50
PaoKuCommon.ySpeedFactorMax = 1.20

-- 敌人 x 追踪 playerX 的延迟帧数：N 帧前的 playerX 才会被 enemy 拿来当目标。
-- 0 → 无延迟（追当前帧）；N > 0 → 模拟反应延迟，N 越大反应越迟钝。
-- 60fps 下 5 帧 ≈ 83ms 反应延迟。
PaoKuCommon.playerXDelayFrames = 5

-- PaoKuEnemySystem:addCache 每个 schedule tick 最多创建多少个 enemy。
-- 旧实现一次造 m_cacheSize/10 = 20 只，会在一帧内集中创建大量 cocos 节点 + addChild，
-- 引起明显 spike。改成小批量跨更多帧分摊（默认 2 只/tick * 20ms ≈ 100 只/s），
-- 单帧创建开销可忽略，缓存填满总用时仍在 1~2 秒内可控。
-- 若需要更快填满可调大；想完全消除卡顿可调到 1。
PaoKuCommon.cacheCreatePerTick = 8

-- PaoKuPlayerSystem 预热池（schedule + addCache）每 tick 造多少 soldier。
-- 思路完全沿用 enemy：startGameWithFileName 期间 cloud 还在屏幕上时把整局可能用到的
-- soldier（≈#soldierPos）一次性建好（含 PaoKuSprite + PaoKuShadow + PaoKuSoldierFireSprite +
-- cacheComRefs），进游戏后桶板 / 桶子加兵 = 池里 pop 一只 + 复位 + setVisible(true)，
-- 零 addChild、零 spine 加载（3 个 spine 由各自 _ensureXxx 在真正使用时再建）。
-- 默认 2 / tick * 20ms ≈ 100 只 / s；soldierPos 上限 ~100，预填在 1 秒左右完成。
PaoKuCommon.soldierCreatePerTick = 2

-- PaoKuBulletSystem 预热池：预先建好 N 个 bullet 节点，开打后士兵开火只从池取，
-- 没有现场 createSprite / addChild。N 取连发 1 秒以内可能出现的子弹峰值（典型 30~60 兵 × 1 弹）。
PaoKuCommon.bulletPreloadSize  = 100
PaoKuCommon.bulletCreatePerTick = 4

-- 士兵开火相位错峰：原本 PlayerSystem 用一个全局 m_t 节拍，所有 soldier 同帧开火
-- → 视觉上前后排同步 BANG、无层次感。改成按"排"（按 soldierPos 的 y 去重）独立节拍：
--   rowFireDelay        : 相邻两排的相位差（秒）。会被 clamp 到 attackSpeed/rowCount 内，
--                          避免 (R-1)*delay 跨过整个攻击周期导致某些排永远射不出来。
--   frontRowFiresFirst  : true = 前排（y 小）先射、后排（y 大）依次延迟；false 反之。
-- 典型 attackSpeed 0.2~0.4s × 行数 3~5，0.06 是肉眼能感知波次但不影响 DPS 的平衡值。
PaoKuCommon.rowFireDelay        = 0.06
PaoKuCommon.frontRowFiresFirst  = true

-- 敌人生成多排时的「砖墙错落」：同一波同时刷出 N 排敌人时，第 1 排（按 y 大→小排序的
-- 最远那排）当基准 dx=0，第 2 排开始按 +offset / -offset 交替整排平移 x，
-- 让前后排不严格列对齐，避免大量方阵的呆板感。
--   0  = 关闭该效果（保留原版方阵）
--   正数 = 偏移像素；典型敌人 collision 宽 ~30~50px，10~15px 错落感最自然
-- 偏移直接写 enemy.m_currentPos.x；sprite 下一帧 PaoKuEnemySpriteCom:update 自然同步，
-- 后续 _repositionGroupByScale / _clampGroupToSideBounds / x 追踪都按真实位置工作。
PaoKuCommon.rowStaggerOffset    = 10

-- block / barrel 专用：过 enemyMinY 之后，scale 在 maxScale 基础上额外再放大的比例。
-- 也就是说：在 enemyMinY 时 scale = maxScale；到 removeY 时 scale = maxScale * (1 + ratio)。
-- 仅 PaoKuMoveScaleToRemoveCom 用到（block / barrel）；enemy 的 PaoKuMoveScaleCom 不受影响。
PaoKuCommon.afterMinYExtraScaleRatio = 0.15

-- ============================================================================
-- 下面两张 segments 表是旧的分档实现，保留作配置数据兜底/参考；
-- 当前 _getYSpeedFactor / PaoKuMoveScaleCom 已经改成走 yProgressEase + Min/Max，不再读它们。
-- 想退回到分档模式：把 PaoKuCommon.yProgressEase = nil，再到 _getYSpeedFactor 里启用旧查表分支。
-- ============================================================================
-- 敌人 y 推进的「伪透视」分段递增速度表：dy/dt = speedY * factor
-- t = (birthY - y) / (birthY - enemyMinY) ∈ [0, 1]，0 = 刚出生（远），1 = 到达前排（近）
-- 表里每行 { tStart, factor }，按 tStart 升序写；t 落在 [tStart_i, tStart_{i+1}) 区间用 factor_i。
-- 末段一直生效到 t = 1。改这张表就能调节奏，不用动代码。
-- 40 档等距 t 步长 0.025，factor 0.50 → 1.20 线性铺开，每跨一档增速约 0.018；
-- 与 scaleSegments 完全对齐（同样 40 档），每跨一档 speed + scale 同时切换。
PaoKuCommon.ySpeedSegments = {
    { 0.000, 0.50 },
    { 0.025, 0.52 },
    { 0.050, 0.54 },
    { 0.075, 0.55 },
    { 0.100, 0.57 },
    { 0.125, 0.59 },
    { 0.150, 0.61 },
    { 0.175, 0.63 },
    { 0.200, 0.64 },
    { 0.225, 0.66 },
    { 0.250, 0.68 },
    { 0.275, 0.70 },
    { 0.300, 0.72 },
    { 0.325, 0.73 },
    { 0.350, 0.75 },
    { 0.375, 0.77 },
    { 0.400, 0.79 },
    { 0.425, 0.81 },
    { 0.450, 0.82 },
    { 0.475, 0.84 },
    { 0.500, 0.86 },
    { 0.525, 0.88 },
    { 0.550, 0.90 },
    { 0.575, 0.91 },
    { 0.600, 0.93 },
    { 0.625, 0.95 },
    { 0.650, 0.97 },
    { 0.675, 0.99 },
    { 0.700, 1.00 },
    { 0.725, 1.02 },
    { 0.750, 1.04 },
    { 0.775, 1.06 },
    { 0.800, 1.07 },
    { 0.825, 1.09 },
    { 0.850, 1.11 },
    { 0.875, 1.13 },
    { 0.900, 1.15 },
    { 0.925, 1.16 },
    { 0.950, 1.18 },
    { 0.975, 1.20 },
}

-- 敌人「伪透视」缩放分段表：与 ySpeedSegments 用同一套 t 标度（按 y 进度切档），
-- 但这里每行存的是 [startScale, maxScale] 之间的「进度 0~1」，1 = maxScale、0 = startScale。
-- 取到的最终 scale = startScale + progress * (maxScale - startScale)，按敌人 config 自动适配。
-- 40 档等距 t 步长 0.025，与 ySpeedSegments 完全对齐 —— 每一档都同时切换 speed + scale，
-- 每跨一档 progress 跳 1/39（≈2.6%），阶跃非常细腻，接近平滑但仍保留切档"咬合"节奏。
PaoKuCommon.scaleSegments = {
    { 0.000,  0 / 39 },
    { 0.025,  1 / 39 },
    { 0.050,  2 / 39 },
    { 0.075,  3 / 39 },
    { 0.100,  4 / 39 },
    { 0.125,  5 / 39 },
    { 0.150,  6 / 39 },
    { 0.175,  7 / 39 },
    { 0.200,  8 / 39 },
    { 0.225,  9 / 39 },
    { 0.250, 10 / 39 },
    { 0.275, 11 / 39 },
    { 0.300, 12 / 39 },
    { 0.325, 13 / 39 },
    { 0.350, 14 / 39 },
    { 0.375, 15 / 39 },
    { 0.400, 16 / 39 },
    { 0.425, 17 / 39 },
    { 0.450, 18 / 39 },
    { 0.475, 19 / 39 },
    { 0.500, 20 / 39 },
    { 0.525, 21 / 39 },
    { 0.550, 22 / 39 },
    { 0.575, 23 / 39 },
    { 0.600, 24 / 39 },
    { 0.625, 25 / 39 },
    { 0.650, 26 / 39 },
    { 0.675, 27 / 39 },
    { 0.700, 28 / 39 },
    { 0.725, 29 / 39 },
    { 0.750, 30 / 39 },
    { 0.775, 31 / 39 },
    { 0.800, 32 / 39 },
    { 0.825, 33 / 39 },
    { 0.850, 34 / 39 },
    { 0.875, 35 / 39 },
    { 0.900, 36 / 39 },
    { 0.925, 37 / 39 },
    { 0.950, 38 / 39 },
    { 0.975, 39 / 39 },
}

-- 编队 lock-step 允许的「额外间距」（像素）：
-- 当 v.data.y - (fornt.data.y + fornt.data.height) <= formationGap 时，
-- 后排判定为「与前排同编队」，速度链至少不慢于前排（chain rule 生效）；
-- 超过这个阈值后，后排被视为「另一波」，按自己 y 算的慢 factor 独立下落，
-- 避免新生成的远排被强行拉到末档速度冲刺。
-- 当前行高度 height = 30；默认 60 ≈ 2 行高，可容纳正常出怪间隔，又能切出"波次"感。
PaoKuCommon.formationGap = 60

return PaoKuCommon