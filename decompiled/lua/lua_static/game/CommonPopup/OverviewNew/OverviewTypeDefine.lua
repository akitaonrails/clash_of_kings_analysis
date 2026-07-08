
local OverviewTypeDefine = {}

OverviewTypeDefine.Type = {
    Building = 1, -- 建筑建造
    SoldierTrain = 2, --士兵训练
    Science = 3, -- 科技
    ArkhamFactory = 4, -- 地下炼金工厂
    Troop = 5, -- 行军
    NewNavigation = 6, -- 航海贸易 
    TheHeavens = 7, -- 天空之境
    Tournament = 8, -- 皇家角斗场
    NCPetConTract = 9, -- 魔宠契约
    Alliance = 10, -- 联盟
    AlchemyWorkShop = 11, -- 炼金工坊
    Pier = 12, -- 码头
    Fort = 13, -- 陷阱制造
    Monster = 14, -- 年兽
    Hospital = 15, -- 医院
}

OverviewTypeDefine.State = {
    Init = 0, -- 初始化
    Idle = 1, -- 空闲
    Lock = 2, -- 未解锁
    Doing = 3, -- 进行中
    Complete = 4, -- 已完成
}

OverviewTypeDefine.BuildQueue = {
    BUILD_QUEUE_1ST = 1101, --必有
    BUILD_QUEUE_2ND = 1102, --3级以上购买解锁
    BUILD_QUEUE_3RD = 1103 --备用，尚未实现 
}

OverviewTypeDefine.ScienceQueue = {
    SCIENCE_QUEUE_1ST = 3701, -- 学院科技队列1
    SCIENCE_QUEUE_2ND = 3702, -- 学院科技队列2
    HighTech = 16, -- 贤者之塔队列
    RaceTech = 19, -- 先祖之魂队列
    ForeignTech = 43, -- 外来文明队列
}

OverviewTypeDefine.AllianceType = {
    AllianceDonate = 1001, -- 联盟捐献
    AllianceTreasure = 1002, -- 联盟宝藏
}

return OverviewTypeDefine