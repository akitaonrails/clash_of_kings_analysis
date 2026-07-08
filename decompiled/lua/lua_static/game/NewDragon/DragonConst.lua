DragonState = { -- 龙状态
    UnActive = 0, -- 未激活
    Hatching = 1, -- 孵化中
    Hatched = 2, -- 孵化完成
    Normal = 3, -- 正常状态
}

DragonIntimacyType = { -- 龙交流类型
    Greet = 0, -- 问候
    Chat = 1, -- 聊天
    HandShake = 2, -- 握手
    Fondle = 3, -- 抚摸
}

DragonExploreState = { -- 龙游历状态
    Resting = 0, -- 未游历
    Exploring = 1, -- 游历中
    Rewarding = 2, -- 游历结束等待领奖
}

DragonSkillState = { -- 龙技能状态
    NotObtain = 0, -- 未获得
    Idle = 1, -- 空闲中
    Using = 2, -- 装备中
}

DragonEffectNum = { -- 龙作用号
    GreetIntimacy = 481, -- 提升“问候”增加的友好度
    ChatIntimacy = 482, -- 提升“聊天”增加的友好度
    HandShakeIntimacy = 483, -- 提升“称赞”的友好度
    FondleIntimacy = 484, -- 提升“抚摸”增加的友好度
    IntimacyDecrease = 485, -- 友好度的衰减速度减少
    PowerEnhance = 487, -- 提升龙的攻击力
    CritDamageEnhance = 488, -- 提升龙的暴击伤害
    CritRateEnhance = 489, -- 提升龙的暴击率
    GreetCd = 490, -- 减少“问候”的cd时间
    ChatCd = 491, -- 减少“聊天”的cd时间
    HandShakeCd = 492, -- 减少“称赞”的cd时间
    FondleCd = 493, -- 减少“抚摸”的cd时间
    ExploreLimit = 494, -- 龙游历需求的友好度下限降低
    PowerEnhancePlus = 3200, -- 龙的攻击力增加（绝对值）
    LevelUpFoodMinus = 3205, -- 升级龙时，所需的粮食减少  %
    LevelUpWoodMinus = 3206, -- 升级龙时，所需的木头减少  %
    LevelUpIronMinus = 3207, -- 升级龙时，所需的铁减少  %
    LevelUpStoneMinus = 3208, -- 升级龙时，所需的银减少  %
    LevelUpGoldMinus = 3209, -- 升级龙时，所需的金币减少  %
}

-- 龙底色
DragonColor = {
    [1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
    [6]="BG_jinengkuang_jin.png",
}
Dragon_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}
Dragon_BG_Circle = {
    "BG_jinengkuang_bai.png",
    "BG_jinengkuang_cheng.png",
    "BG_jinengkuang_lv.png",
    "BG_jinengkuang_lan.png",
    "BG_jinengkuang_zi.png",
    "BG_jinengkuang_jin.png",
}