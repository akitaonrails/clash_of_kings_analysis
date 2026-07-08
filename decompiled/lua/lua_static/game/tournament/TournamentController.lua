local TournamentController = class("TournamentController")
--[[
]]

--[[
"LadderInfoCmd:handleReceive" = {
    "cmd"    = "ladder.info"
    "params" = {
        "_cok_"      : "147167000054",
        "addingTime" : "1560147250",
        "curCoin"    : "1200",
        "curCup"     : "1200",
        "curGrade"   : "1:2",
        "curRank"    : "-1"
        "infoDic"    : {
        },
        "matchers"   : {
            1 = *MAX NESTING*
        },
        "maxFight"   : "8",
        "myFight"    : "0",
        "nextFight"  : "60000",
        "nextFlush"  : "600000",
        "nextTime"   : "1562169600",
        "status"     : "3"
    }
}

"LadderFightCmd:handleReceive" = {
    "cmd"    = "ladder.info"
    "params" = {
        "_cok_"      = "164248000088"
        "addingTime" = "1560164484"
        "curCoin"    = "1290"
        "curCup"     = "1290"
        "curGrade"   = "1:2"
        "curRank"    = "-1"
        "infoDic" = {
        }
        "matchers" = {
            1 = *MAX NESTING*
        }
        "maxFight"   = "8"
        "myFight"    = "0"
        "nextFight"  = "1560164340006"
        "nextFlush"  = "600000"
        "nextTime"   = "1562169600"
        "status"     = "3"
    }
}

]]

local RefreshSelfKeys = {
    "curCoin",
    "curCup" ,
    "curGrade",
    "curRank",
    "maxFight",
    "myFight" ,
    "phaseId",
    "status",
    "startTime",
    "additem",
    "additemuse",
    "yesRank",
    "rankReward",
    "phaseReward",
    "nextFlush",
    "nextFight",
    "nextTime",
    "aNum",
    "effectId",
    "deltaCoin",
}

local TableConfig = {
    ladder_gamble_mall = 'ladder_gamble_mall',
    ladder_process = 'ladder_process',
    ladder_rank = 'ladder_rank',
    ladder_wr_skil = 'ladder_wr_skil',
}

local StringTbl = {
    ResPackage                 = "Tournament_face",--动态资源包
    FunOpen                    = "ladder_switch",--功能入口开关
    JingJiChang                = "620026",--竞技场
    GeRenXingXi                = "620051",--个人信息
    TiaoChanDuiShou            = "620052",--挑战对手
    PaiHangBang                = "620053",--排行榜
    PiPeiQi                    = "620027",--匹配期
    ZhunBeiQi                  = "620028",--准备期
    JingJiQi                   = "620029",--竞技期
    JieSuanQi                  = "620030",--结算期
    XiuZhanQi                  = "620031",--休战期
    -- HuangJinSanJie             = "default",--黄金三阶
    JingJiPaiMing              = "620044",--竞技排名
    JingJiBi                   = "620045",--竞技币
    JiangLi                    = "3200031",--奖励
    PaiMingJiangLiXiangQing    = "620081",--排名奖励详情
    MeiRiPaiMingLingJiang      = "620047",--每日排名领奖
    SaiJiJiangLi               = "620039",--赛季奖励
    JunXianJiNeng              = "620040",--军衔技能
    JingJiShangDian            = "620048",--竞技商店
    RiZhi                      = "620049",--日志
    BuZhiFangShou              = "620050",--布置防守部队

    HouGuanBi                  = "default",--... 后关闭功能
    ShuaXingCD                 = "620058",--刷新cd
    ShuaXing                   = "175402",--刷新
    TiaoZhanShuoMing           = "620059",--挑战说明
    TiaoZhanCiShu              = "620060",--挑战次数
    TiaoZhanCD                 = "620062",--挑战CD

    MeiRiYuLan                 = "620047",--每天排名预览
    SaiJiYuLan                 = "620039",--赛季排名预览

    JunXianDaoJu               = "default",--军衔道具
    StartTitle                 = "620001",--开始段位

    PaiMing                    = "620055",--排名
    BeiShu                     = "620056",--杯数
    DuiWu                      = "620057",--队伍数量
    TiaoZhan                   = "137531",--挑战

    JingGongRiZi               = "620067",--进攻日志
    FangShouRiZi               = "620068",--防守日志
    ChengBao                   = "620064",--城堡
    ShengLi                    = "620065",--我方胜利，获得
    ShiBai                     = "620066",--我方失败，损失
    ShengLiNew                 = "620133",--我方胜利，获得{0}杯数,竞技币+{1}
    ShiBaiNew                  = "620134",--我方失败，损失{0}杯数,竞技币+{1}
    ChaKanZhanBao              = "620063",--查看战报
    NingDeMingCi               = "620044",--您的名次
    LingJiang                  = "107516",--领奖
    JiHuo                      = "146314",--激活
    TeQuanEWai                 = "620054",--特权额外奖励
    ZhanDou                    = "175224",--战斗
    ShangYiSaiji               = "620033",--上一赛季您的成绩：
    ZuiJiaBiaoXian             = "620146",--本赛季最佳表现
    ZuiGaoDuanWei              = "620034",--最高段位：
    ZuiGaoBeiShu               = "620035",--最高杯数
    ZuiGaoPaiMing              = "620036",--最高排名
    TeQuanTianShu              = "620037",--剩余特权天数
    ZuiZhongChengJi            = "620142",--本赛季您的最终成绩
    JieSuanDuanWei             = "620143",--结算段位
    JieSuanBeiShu              = "620144",--结算杯数
    JieSuanPaiMing             = "620145",--结算排名

    XiayiSaiji                 = "620107",--下一赛季
    QiShiDuanwei               = "620108",--起始段位
    QiShiBeiShu                = "620109",--起始杯数

    NoRaceSkill                = "620110",--未获得技能时显示
    GuiZeShuoming              = "620038",--规则说明
    GuiZeNeiRong               = "620032",--规则说明内容
    JiNeng                     = "620040",--技能
    Hou_Paiming                = "620111",--后开始排名
    Hou_Kaiqi                  = "620112",--后，排行榜开启
    FenZuFuWuQi                = "620042",--分组服务器
    ZuoTianPaiMing             = "620126",--昨天排名
    WoFangTeXiao               = "620131",--我方特效
    DiFangTeXiao               = "620132",--敌方特效
    SuiJiShuXingShuoMing       = "620135",--随机属性说明
}

local TournamentStage = utils.toNumberEnum({
    {"Blank",0},
    {"Match"}, --
    {"Prepare"},
    {"Competition"},
    {"Calculate"},
})

local RankRewardType = utils.toNumberEnum({
    {"DailyRank",1}, --
    {"SeasonRank"},
})

local MsgConfig = {
    LadderInfo = {"ladder.info","tournament.local.ladder.info"},
    LadderFight = {"ladder.fight","tournament.local.ladder.fight"},
    LadderRefresh = {"ladder.refresh","tournament.local.ladder.refresh"},
    LadderReport = {"ladder.report","tournament.local.ladder.report"},
    AddFightNum = {"ladder.addFightNum","tournament.local.ladder.addFightNum"},
    LadderDailyGetReward = {"ladder.rankReward","tournament.local.ladder.rankReward"},
    LadderSeasonGetReward = {"ladder.phaseReward","tournament.local.ladder.phaseReward"},
    SkillInfo = {"ladder.skillInfo","tournament.local.ladder.skillInfo"},
    ArmyPreview = {"ladder.preview","tournament.local.ladder.preview"},
}

local ClassPath = {
    RacingPersonInfo = "game.tournament.RacingPersonInfo",
	RacingOpponent = "game.tournament.RacingOpponent",
	CommonRankView = "game.CommonPopup.commonRank.CommonRankView",
}

local info_meta = {
    __index = function ( t,k )
        return rawget(t,k) or rawget(t,'o' .. string.headCharToUp(k))
    end
}

local Use_Fake = false


local _instance = nil
function TournamentController.getInstance()
    if _instance == nil then
        _instance = TournamentController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function TournamentController:ctor()
    self.m_onLadderInfoEvent =      utils.getEventClass():new()
    self.m_onLadderFightEvent =     utils.getEventClass():new()
    self.m_onLadderRefreshEvent =   utils.getEventClass():new()
    self.m_onLadderReportEvent =    utils.getEventClass():new()
    self.m_onAddFightNumEvent =     utils.getEventClass():new()
    self.m_onLadderDailyGetRewardEvent =     utils.getEventClass():new()
    self.m_onLadderSeasonGetRewardEvent =     utils.getEventClass():new()
    self.m_onSkillGotEvent =     utils.getEventClass():new()
    self.m_onArmyPreviewEvent = utils.getEventClass():new()
    self.m_onBattleLogEvent = utils.getEventClass():new()

    self.m_onLadderInfoEvent:add(self.onLadderInfo,self)
    -- CCLoadSprite:call("loadDynamicResourceByName", StringTbl.ResPackage)
    -- registerScriptObserver(self, self.onLadderInfo, MsgConfig.LadderInfo[2])
    self:reset()
    self.buffMap = {}
    self.m_requestMap = {}
    self.grade2phaseId = {}
    self.grade2phaseName = {}
    self.lastFormation = "" --最近一次战斗的编队设置
    self:initPhaseMap()
end

function TournamentController:initPhaseMap()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("ladder_process")
    for k, v in pairs(xmlData or {}) do
        if v.group and v.group_lv then
            local grade = v.group .. ":" .. v.group_lv
            self.grade2phaseId[grade] = v.id
            self.grade2phaseName[grade] = getLang(v.name)
        end
    end
end

function TournamentController:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey(StringTbl.FunOpen)
    return self.m_openFlag
end

function TournamentController:getLadderInfoEvent(  )
    return self.m_onLadderInfoEvent
end

function TournamentController:getLadderFightEvent(  )
    return self.m_onLadderFightEvent
end

function TournamentController:getLadderRefreshEvent(  )
    return self.m_onLadderRefreshEvent
end

function TournamentController:getLadderReportEvent(  )
    return self.m_onLadderReportEvent
end

function TournamentController:getAddFightNumEvent(  )
    return self.m_onAddFightNumEvent
end

function TournamentController:getLadderDailyGetRewardEvent(  )
    return self.m_onLadderDailyGetRewardEvent
end

function TournamentController:getLadderSeasonGetRewardEvent(  )
    return self.m_onLadderSeasonGetRewardEvent
end

function TournamentController:getSkillGotEvent(  )
    return self.m_onSkillGotEvent
end

function TournamentController:getBattleLogEvent()
    return self.m_onBattleLogEvent
end

function TournamentController:reset(  )

end

function TournamentController:purge()
    self:resetRequestMap()
    -- _instance = nil
    self.m_openFlag = nil
end

function TournamentController:getStageConfig(  )
    return TournamentStage
end

function TournamentController:getClassPath()
    return ClassPath
end

function TournamentController:getTextStr( tour_stage )
    assert(tour_stage)

    local stage_title = self.m_stage_title
    if not stage_title then
        stage_title = {
            [TournamentStage.Blank] = {getLang(StringTbl.XiuZhanQi),  getLang(StringTbl.XiuZhanQi),   getLang("default")},
            [TournamentStage.Match] = {getLang(StringTbl.PiPeiQi),    getLang(StringTbl.PiPeiQi),     getLang(StringTbl.GuiZeNeiRong)},
            [TournamentStage.Prepare] = {getLang(StringTbl.ZhunBeiQi),  getLang(StringTbl.FenZuFuWuQi),   getLang("default")},
            [TournamentStage.Competition] = {getLang(StringTbl.JingJiQi),   getLang(StringTbl.JingJiQi),    getLang("default")},
            [TournamentStage.Calculate] = {getLang(StringTbl.JieSuanQi),  getLang(StringTbl.JieSuanQi),   getLang("default")}
        }
        self.m_stage_title = stage_title
    end

    return stage_title[tonumber(tour_stage)]
end

function TournamentController:getStringTbl(  )
    return StringTbl
end

function TournamentController:getTableConfigTbl()
    -- 配置表名
    return TableConfig
end

function TournamentController:getTableConfigName(name)
    -- 配置表名
    return TableConfig[name]
end

function TournamentController:getPhaseId(grade)
    return self.grade2phaseId[grade] or ""
end

function TournamentController:getPhaseName(grade)
    return self.grade2phaseName[grade] or ""
end

function TournamentController:getTitle( titleStr )
    return self:getPhaseName(titleStr)
end

function TournamentController:getRewardPreviewData( tType )
    if self.m_previewData and self.m_previewData[tType] then
        return self.m_previewData[tType]
    end
    self.m_previewData = self.m_previewData or {}

    local table_name = tType == RankRewardType.DailyRank and "ladder_rank" or "ladder_process"
    local t = CCCommonUtilsForLua:getGroupByKey(table_name)
    assert(not table.isNilOrEmpty(t),"no data of ".. table_name)

    self.m_previewData[tType] = table.map2arr(t)
    return self.m_previewData[tType]
end

function TournamentController:getRewardSetById( rewardId )
    if self.m_rewardSet and self.m_rewardSet[rewardId] then
        return self.m_rewardSet[rewardId]
    end
    self.m_rewardSet = self.m_rewardSet or {}
    self.m_rewardSet[rewardId] = CCCommonUtilsForLua:getGroupByKey("reward")
    assert(not table.isNilOrEmpty(self.m_rewardSet[rewardId]))
    return self.m_rewardSet[rewardId]
end

function TournamentController:getNameEx( info )
    local cross_id = info.OSid
    local cross_str = (not cross_id or cross_id == "-1") and "" or "#"..cross_id

    local alli = string.isNilOrEmpty(info.abbr) and "" or string.format("[%s]",info.abbr)
    local name_ex = string.format("%s %s%s",cross_str,alli,info.name)
    return name_ex
end

function TournamentController:makeHead( info,tHeadBg,iconSize )
    if table.isNilOrEmpty(info) then
        info = info or {}
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

        info.pic = playerInfo:getProperty("pic")
        info.picVer = playerInfo:getProperty("picVer")
        info.uid = playerInfo:getProperty("uid")
        info.picfraId = playerInfo:getProperty("picfraId")
    end
    iconSize = iconSize or 95
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, info.picVer, iconSize)               
    local tHeadBg_size = tHeadBg:getContentSize()
    tHeadBg:addChild(headIcon)
    headIcon:setPosition(cc.p(tHeadBg_size.width/2,tHeadBg_size.height/2))
    return headIcon
end

--[[
    refresh 处理
]]

function TournamentController:refreshRaceData( res )
    self.m_curRaceData = self.m_curRaceData or {}
    for _,key in ipairs(RefreshSelfKeys) do
        if res[key] then
            self.m_curRaceData[key] = res[key]
        end
    end
end

--[[
    消息处理
]]


----------------------LadderInfoCmd------------------------------------------
local LadderInfoCmd = class("LadderInfoCmd", LuaCommandBase)
function LadderInfoCmd:ctor(open)
    self.super.ctor(self, MsgConfig.LadderInfo[1])
    self.open = open
end

function LadderInfoCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.LadderInfo[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['LadderInfoCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end
    
    TournamentController.getInstance():refreshRaceData(rawData.params)

    if self.open == 1 then
        TournamentController.getInstance().m_onLadderInfoEvent:emit(rawData.params)
    end
    
    return true
end

----------------------LadderFightCmd------------------------------------------
local LadderFightCmd = class("LadderFightCmd", LuaCommandBase)
function LadderFightCmd.create(data)
    local ret = LadderFightCmd.new()
    ret:initWithName(MsgConfig.LadderFight[1])
    ret:putParam("matcher",CCString:create(data.matcher))
    ret:putParam("petDragonUid", CCString:create(data.petDragonUid))
    ret:putParam("generalId", CCString:create(data.generalId))
    ret:putParam("aormationId", CCString:create(data.aormationId))
    if not string.isNilOrEmpty(data.battleBookUuid) then
       ret:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end
    
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(data.aormationId)
        if formationTrain then
            ret:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end 
    ret:putParam("soldiers", data.soldiers)
    -- 数量显示模式 数字/百分比
    if not string.isNilOrEmpty(data.formatMode) then
        ret:putParam("formatMode", CCString:create(data.formatMode))
    end
    -- 是否为全兵部署
    if not string.isNilOrEmpty(data.isOpenAllDeployed) then
        local var = data.isOpenAllDeployed == "true" and true or false
        ret:putParam("isOpenAllDeployed", CCBool:create(var))
    end

    return ret
end

function LadderFightCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.LadderFight[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['LadderFightCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end
    
    TournamentController.getInstance():refreshRaceData(rawData.params)
    TournamentController.getInstance().m_onLadderFightEvent:emit(rawData.params)
    return true
end

----------------------LadderRefreshCmd------------------------------------------
local LadderRefreshCmd = class("LadderRefreshCmd", LuaCommandBase)
function LadderRefreshCmd.create()
    local ret = LadderRefreshCmd.new()
    ret:initWithName(MsgConfig.LadderRefresh[1])
    return ret
end

function LadderRefreshCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.LadderRefresh[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['LadderRefreshCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end
    
    TournamentController.getInstance():refreshRaceData(rawData.params)
    TournamentController.getInstance().m_onLadderRefreshEvent:emit(rawData.params)
    return true
end

----------------------LadderReportCmd------------------------------------------
local LadderReportCmd = class("LadderReportCmd", LuaCommandBase)
function LadderReportCmd.create()
    local ret = LadderReportCmd.new()
    ret:initWithName(MsgConfig.LadderReport[1])
    return ret
end

function LadderReportCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.LadderReport[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['LadderReportCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end


    for _,v in ipairs(rawData.params.ary) do
        setmetatable(v,info_meta)
    end
    
    TournamentController.getInstance().m_onLadderReportEvent:emit(rawData.params)
    return true
end

----------------------AddFightNumCmd------------------------------------------
local AddFightNumCmd = class("AddFightNumCmd", LuaCommandBase)
function AddFightNumCmd.create(uuid)
    local ret = AddFightNumCmd.new()
    ret:initWithName(MsgConfig.AddFightNum[1])
    ret:putParam("matcher",CCString:create(uuid))
    return ret
end

function AddFightNumCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.AddFightNum[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['AddFightNumCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end
    
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("104908"))

    TournamentController.getInstance():refreshRaceData(rawData.params)
    TournamentController.getInstance().m_onAddFightNumEvent:emit(rawData.params)
    return true
end

----------------------SkillInfoCmd--------------------------------
local SkillInfoCmd = class("SkillInfoCmd", LuaCommandBase)
function SkillInfoCmd.create()
    local ret = SkillInfoCmd.new()
    ret:initWithName("ladder.skillInfo")
    return ret
end

function SkillInfoCmd:handleReceive(dict)
    TournamentController.getInstance().m_requestMap['SkillInfoCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    local tIns = TournamentController.getInstance()
    if tbl.skillGot then 
        tIns:setGotSkill(tbl.skillGot) 
    end
    CCSafeNotificationCenter:postNotification("ladder_skill_change", params)

    TournamentController.getInstance().m_onSkillGotEvent:emit()
    return true
end

----------------------SkillBuyCmd--------------------------------
local SkillBuyCmd = class("SkillBuyCmd", LuaCommandBase)
function SkillBuyCmd.create(skillId)
    local ret = SkillBuyCmd.new()
    ret:initWithName("ladder.skillBuy")
    ret:putParam("skillId", CCString:create(tostring(skillId)))
    return ret
end

function SkillBuyCmd:handleReceive(dict)
    TournamentController.getInstance().m_requestMap['SkillBuyCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    local tIns = TournamentController.getInstance()
    if tbl.skillGot then tIns:setGotSkill(tbl.skillGot) end
    CCSafeNotificationCenter:postNotification("ladder_skill_change", params)
    TournamentController.getInstance():refreshRaceData(tbl)
    TournamentController.getInstance().m_onSkillGotEvent:emit()
    return true
end


----------------------LadderDailyGetRewardCmd------------------------------------------
local LadderDailyGetRewardCmd = class("LadderDailyGetRewardCmd", LuaCommandBase)
function LadderDailyGetRewardCmd.create()
    local ret = LadderDailyGetRewardCmd.new()
    ret:initWithName(MsgConfig.LadderDailyGetReward[1])
    return ret
end

function LadderDailyGetRewardCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.LadderDailyGetReward[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['LadderDailyGetRewardCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("620117"))
    
    rawData.params.rankReward = '0'
    TournamentController.getInstance():refreshRaceData(rawData.params)
    TournamentController.getInstance().m_onLadderDailyGetRewardEvent:emit(rawData.params)
    return true
end

----------------------LadderSeasonGetRewardCmd------------------------------------------
local LadderSeasonGetRewardCmd = class("LadderSeasonGetRewardCmd", LuaCommandBase)
function LadderSeasonGetRewardCmd.create()
    local ret = LadderSeasonGetRewardCmd.new()
    ret:initWithName(MsgConfig.LadderSeasonGetReward[1])
    return ret
end

function LadderSeasonGetRewardCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.LadderSeasonGetReward[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['LadderSeasonGetRewardCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end
    
    --领奖
    if rawData.params.reward then
        local rewardArray = rawData.params.reward
        local rwdArr = luaToArray(rewardArray)
        PortActController:call("flyReward", rwdArr, false)
        local rwdInfo = RewardController:call("retReward", rwdArr)
        CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    end

    TournamentController.getInstance():refreshRaceData(rawData.params)
    TournamentController.getInstance().m_onLadderSeasonGetRewardEvent:emit(rawData.params)
    return true
end

----------------------ArmyPreviewCmd------------------------------------------
local ArmyPreviewCmd = class("ArmyPreviewCmd", LuaCommandBase)
function ArmyPreviewCmd.create()
    local ret = ArmyPreviewCmd.new()
    ret:initWithName(MsgConfig.ArmyPreview[1])
    return ret
end

function ArmyPreviewCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.ArmyPreview[1] then
        return false
    end
    TournamentController.getInstance().m_requestMap['ArmyPreviewCmd'] = nil
    local rawData = dictToLuaTable(dict)

    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
        return true
    end
    
    TournamentController.getInstance():pushDataToTroopCtrl(rawData.params)
    return true
end

--------------------MailReadCmd------------------------
local MailReadCmd = class("MailReadCmd", LuaCommandBase)
function MailReadCmd.create(uid)
    local ret = MailReadCmd.new()
    ret:initWithName("mail.read")
    ret:putParam("uid", CCString:create(tostring(uid)))
    return ret
end

function MailReadCmd:handleReceive(dict)
    TournamentController.getInstance().m_requestMap['MailReadCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    TournamentController.getInstance().m_onBattleLogEvent:emit(params)
    return true
end

--------------------MailReadNewCmd------------------------
local MailReadNewCmd = class("MailReadNewCmd", LuaCommandBase)
function MailReadNewCmd.create(params)
    local ret = MailReadNewCmd.new()
    ret:initWithName("ladder.readmail")
    ret:putParam("mailId", CCString:create(tostring(params.mailId)))
    ret.m_params = params
    return ret
end

function MailReadNewCmd:handleReceive(dict)
    TournamentController.getInstance().m_requestMap['MailReadNewCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    openSpecialBattleReport(params, eBattleType.eBattleype_LADDER_REPORT, 0, self.m_params.createTime)
    return true
end
--[[
]]


function TournamentController:getOpenFlag(  )
    return true
end

function TournamentController:getNowStage(  )
    return TournamentStage.Match
end

function TournamentController:getAddNumItemId(  )
    if self.m_addNumId then
        return self.m_addNumId
    end
    local id = self:getCurrentRaceData("additem") or "200002"
    assert(id)
    assert(tonumber(id))
    self.m_addNumId = tonumber(id)
    return self.m_addNumId
end

function TournamentController:getAddNumItemNum(  )
    local id = self:getAddNumItemId()
    assert(id)
    local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(id))
    return tinfo and tinfo:call("getCNT") or 0,tinfo
end

function TournamentController:canBuyFightNum()
    local needNum = self:getCurrentRaceData("additemuse")
    local itemNum = self:getAddNumItemNum()
    return itemNum >= atoi(needNum)
end

-- function TournamentController:request( msg )
-- end

function TournamentController:getRacingTabTitle(  )
    local s = self.m_tabTitleStr
    if not s then
        s = {StringTbl.GeRenXingXi,StringTbl.TiaoChanDuiShou,StringTbl.PaiHangBang}
        self.m_tabTitleStr = s
    end
    return s
end

--[[
    request
]]

function TournamentController:requestLadderInfo(open)
    if not Use_Fake then
        if self.m_requestMap['LadderInfoCmd'] then
            -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
            return
        end
        self.m_requestMap['LadderInfoCmd'] = true
        -- self:showNotRacingView()
        open = open or 1
        LadderInfoCmd.new(open):send()
    else

        local tbl = utils.jsonDecode([[
            {
            "_cok_"      : "147167000054",
            "addingTime" : "1560147250",
            "curCoin"    : "1200",
            "curCup"     : "1200 fake data",
            "curGrade"   : "1:2",
            "curRank"    : "-1",
            "infoDic"    : {
            },
            "matchers"   : {
                
            },
            "maxFight"   : "8",
            "myFight"    : "0",
            "nextFight"  : "60000",
            "nextFlush"  : "600000",
            "nextTime"   : "1562169600",
            "status"     : "3"
            }
            ]])
        self:refreshRaceData(tbl)
        TournamentController.getInstance().m_onLadderInfoEvent:emit(tbl)
    end
end

function TournamentController:requestFight( data )
    if self.m_requestMap['LadderFightCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderFightCmd'] = true
    LadderFightCmd.create(data):send()
end

function TournamentController:requestRefresh(  )
    if self.m_requestMap['LadderRefreshCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderRefreshCmd'] = true
    LadderRefreshCmd.create():send()
end

function TournamentController:requestReport(  )
    if self.m_requestMap['LadderReportCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderReportCmd'] = true
    LadderReportCmd.create():send()
end

function TournamentController:requestAddFightNum(  )
    if self.m_requestMap['AddFightNumCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end

    local function buyFightNum()
        self.m_requestMap['AddFightNumCmd'] = true
        AddFightNumCmd.create():send()
    end

    local itemId = atoi(self:getCurrentRaceData("additem"))
    local tInfo = ToolController:call("getToolInfoForLua", itemId)
    if tInfo then
        local needNum = self:getCurrentRaceData("additemuse")
        local itemName = tInfo:call("getName")
        YesNoDialog:show(getLang("620115", needNum, itemName), buyFightNum)
    else
        buyFightNum()
    end

    -- if self:hasEnoughAddItem(1) then
    --     AddFightNumCmd.create():send()
    -- else
    --     self:showItemGetMethodView()
    -- end
end

function TournamentController:requestMail(uid)
    if self.m_requestMap['MailReadCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['MailReadCmd'] = true
    MailReadCmd.create(uid):send()
end

function TournamentController:requestMailNew(params)
    if self.m_requestMap['MailReadNewCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['MailReadNewCmd'] = true
    MailReadNewCmd.create(params):send()
end

function TournamentController:hasEnoughAddItem( needNum )
    local tinfo = ToolController:call("getToolInfoForLua", self:getAddNumItemId())
    if nil == tinfo then
        return false
    end

    needNum = needNum or 0
    local curNum = tinfo:call("getCNT") or 0
    return curNum >= needNum, curNum
end

function TournamentController:showItemGetMethodView(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self:getAddNumItemId()))
end

function TournamentController:requestSkill()
    if self.m_requestMap['SkillInfoCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['SkillInfoCmd'] = true
    SkillInfoCmd.create():send()
end

function TournamentController:buySkill( skillId )
    if self.m_requestMap['SkillBuyCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['SkillBuyCmd'] = true
    SkillBuyCmd.create(skillId):send()
end

function TournamentController:requestArmyPreview(  )
    if self.m_requestMap['ArmyPreviewCmd'] then
        return
    end
    self.m_requestMap['ArmyPreviewCmd'] = true
    ArmyPreviewCmd.create():send()
end

function TournamentController:requestGetDailyReward(  )
    if self.m_requestMap['LadderDailyGetRewardCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderDailyGetRewardCmd'] = true
    LadderDailyGetRewardCmd.create():send()
end

function TournamentController:requestGetSeasonReward(  )
    if self.m_requestMap['LadderSeasonGetRewardCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderSeasonGetRewardCmd'] = true
    LadderSeasonGetRewardCmd.create():send()
end

function TournamentController:resetRequestMap(  )
    self.m_requestMap = {}
end

function TournamentController:getOpponentData( params )
    local matchers = params.matchers
    return matchers
end

function TournamentController:openLadder()
    if self:isOpen() then
        --开启等级
        local openLevel = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "ladder_para_client", "k1"))
        local _, openLevel = FunOpenController:unlockLevel("b_arena", openLevel)
        openLevel = atoi(openLevel)
        local mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")

        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("620123"))	--620123=跨服期间，无法参与皇家角斗场
        elseif mainCityLv < openLevel then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("620122", openLevel)) --620122=城堡等级不足{0}级，无法参与皇家角斗场
        else
            self:requestLadderInfo()
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
    end
end

function TournamentController:onLadderInfo( dictTable )
    if dictTable.lastFormation then
        self.m_lastFormation = dictTable.lastFormation
    end
    if dictTable.status == "3" then
        self:showInRacingView(1,dictTable)
    else
        self:showNotRacingView(tonumber(dictTable.status),dictTable)
    end

end

--[[
    get data methods
]]
function TournamentController:getLastFormation( )
    return self.m_lastFormation or ""
end

function TournamentController:getCurrentRaceData( key )
    if key then
        return self.m_curRaceData and self.m_curRaceData[key]
    end
    return self.m_curRaceData
end

function TournamentController:getMyRank(  )
    return self:getCurrentRaceData("curRank")
end

function TournamentController:getYesRank()
    return self:getCurrentRaceData("yesRank")
end

function TournamentController:getMyCoins(  )
    return self:getCurrentRaceData("curCoin") or "0"
end

function TournamentController:getRankRewardByRank( rank_th )
    assert(rank_th)
    if rank_th <= 0 then
        return 0
    end
    local l_data = self:getRewardPreviewData(RankRewardType.DailyRank)
    local find_data = table.find(l_data,function ( cur )
        local st = splitString(cur.ranking, ";")
        if #st == 2 then
            if rank_th >= atoi(st[1]) and rank_th <= atoi(st[2]) then
                return true
            end
        else
            return rank_th == tonumber(cur.ranking)
        end
    end)
    local data = clone(find_data)
    data.ranking = tostring(rank_th)
    return self:applyRankingMethod(data)
    -- if find_data then
    --     if find_data.type == "1" then -- 公式计算
    --         -- 公式：1/（名次)^0.3 *10000+500
    --         return math.floor(10000 / math.pow(tonumber(find_data.ranking), 0.3) + 500)
    --     else
    --         return tonumber(find_data.value)
    --     end
    -- else
    --     return 0
    -- end
end

function TournamentController:applyRankingMethod( find_data )
    if find_data then
        if find_data.type == "1" then -- 公式计算
            -- 公式:  1/排名^0.27*100000+4000
            return math.floor(1 / math.pow(tonumber(find_data.ranking), 0.27) * 100000 + 4000)
        else
            return tonumber(find_data.value)
        end
    else
        return 0
    end
end

function TournamentController:getMyRankRewardYesterday(  )
    local myRank = self:getCurrentRaceData("yesRank") or 0
    myRank = tonumber(myRank)
    return self:getRankRewardByRank(myRank)
end

function TournamentController:hasRankRewardYesterday(  )
    local t = tonumber( self:getCurrentRaceData("rankReward") or "0")
    return utils.numberToBool(t)
end

function TournamentController:hasSeasonReward(  )
    local flag = atoi(self:getCurrentRaceData("phaseReward"))
    return utils.numberToBool(flag)
end

function TournamentController:getRaceStoreItems( itemType )
    local itemData = self.m_raceStoreItems
    if not itemData then
        itemData = {CCCommonUtilsForLua:getGroupByKey("ladder_gamble_mall"),CCCommonUtilsForLua:getGroupByKey("ladder_wr_skil")}
        assert(not table.isNilOrEmpty(itemData[1]),"no ladder_gamble_mall")
        assert(not table.isNilOrEmpty(itemData[2]),"no ladder_wr_skil")

        self.m_raceStoreItems = itemData
    end
    
    return itemData[itemType or 1]
end

function TournamentController:getLadderWrSkillById( skillId )
    local info = self:getRaceStoreItems(2)
    -- dump(info,"self:getRaceStoreItems(2)")
    assert(info[skillId],"no skill in ladder_wr_skil " .. skillId)
    return info[skillId]
end

function TournamentController:getExchangeStroeIns(  )
    self.m_curShopIns = self.m_curShopIns or Drequire("game.shop.ShopMallController").new(103)
    return self.m_curShopIns
end

function TournamentController:isRankTimeAvalible(  )
    if LUA_DEBUG == 1 then
        return true
    end
    local startTime = tonumber( self:getCurrentRaceData("startTime") or "0")
    local timeNow = utils.timeNow()

    if startTime == 0 then
        return false,utils.trimTimeStampToZero(timeNow) + 86400
    end

    startTime = startTime / 1000
    local timeNow = utils.timeNow()
    return (startTime + 86400) < timeNow , startTime + 86400 - timeNow
end

function TournamentController:pushDataToTroopCtrl( params )
    if params then
        local dict
        local cvt_keys = {
            {"aormationId","aormationId"},
            {"dragonUid","dragonFormation"},
            {"generalId","heroFormation"},
            {"formationTrain", "formationTrain"},
            {"angelArmyId", "angelArmyId"},
            {"battleBookUuid","battleBookUuid"}
        }

        for _,v in ipairs(cvt_keys) do
            local paramId = params[v[1]]
            if paramId then
                dict = dict or CCDictionary:create()
                dict:setObject(CCString:create(paramId),v[2])
            end
        end

        local soliders = params.soliders
        if not table.isNilOrEmpty(soliders) then
            local r = {}
            for k,v in pairs(soliders) do
                table.insert(r,k .. ',' .. v)
            end
            soliders = table.concat(r,'|')
            dict = dict or CCDictionary:create()
            dict:setObject(CCString:create(soliders),"formation")
        end

        if dict then
            local defaultValues = {
                {"","customName"},
                {"20","index1"},
                {"0","numType"}
            }

            for _,v in ipairs(defaultValues) do
                dict:setObject(CCString:create(v[1]),v[2])
            end

            local array = CCArray:create()
            dict = tolua.cast(dict, "cc.Ref")
            array:addObject(dict)

            local dic1 = CCDictionary:create()
            dic1:setObject(array, "army_formation")

            -- self.m_hadPushedToTroopCtrl = true
            TroopsController:call("getInstance"):call("initFormatData", dic1, false)
        end

    end
end

--[[
    ui

    {"Match",1}, --
    {"Prepare"},
    {"Competition"},
    {"Calculate"},
    {"Blank"},
]]

-- local test_arr = {
--     {TournamentStage.Match,utils.jsonDecode([[{
--     "_cok_"      : "517382000034",
--     "addingTime" : "1560517401",
--     "curCoin"    : "6290",
--     "group"      : "42;142;2",
--     "infoDic"    : {},
--     "nextTime"   : "1560520955",
--     "phaseId"    : "5885402",
--     "status"     : "2"
-- }]])},
--     {TournamentStage.Prepare,utils.jsonDecode([[{
--     "_cok_"      : "517382000034",
--     "addingTime" : "1560517401",
--     "curCoin"    : "6290",
--     "group"      : "42;142;2",
--     "infoDic"    : {},
--     "nextTime"   : "1560520955",
--     "phaseId"    : "5885402",
--     "status"     : "2"
-- }]])},
--     {TournamentStage.Calculate,utils.jsonDecode([[{
--     "_cok_"      : "517571000054",
--     "addingTime" : "1560517657",
--     "cup"        : "1000",
--     "curCoin"    : "6290",
--     "infoDic"    : {},
--     "maxCup"     : "0",
--     "maxGrade"   : "1:1",
--     "maxRank"    : "-1",
--     "nextTime"   : "1560521149",
--     "phaseId"    : "5885401",
--     "privilege"  : "0",
--     "status"     : "4"
-- }]])},
--     {TournamentStage.Blank,utils.jsonDecode([[{
--     "_cok_"      : "517571000076",
--     "addingTime" : "1560517712",
--     "curCoin"    : "6290",
--     "infoDic"    : {},
--     "maxCup"     : "0",
--     "maxGrade"   : "1:1",
--     "maxRank"    : "-1",
--     "nextCup"    : "1000",
--     "nextGrade"  : "1:1",
--     "nextTime"   : "1560521299",
--     "phaseId"    : "5885401",
--     "privilege"  : "0",
--     "status"     : "5"
-- }]])}
-- }

-- local test_ct = 0

function TournamentController:setRank( label,rank )
    local hasRankNow = (rank ~= "0" and rank ~= "-1")
    if hasRankNow then
        label:setString(getLang(StringTbl.PaiMing, rank))
    else
        label:setString("")
    end
end

function TournamentController:setYesRank(label, rank)
    local hasRankNow = (rank ~= "0" and rank ~= "-1")
    if hasRankNow then
        label:setString(getLang(StringTbl.ZuoTianPaiMing, rank))
    else
        label:setString("")
    end
end

function TournamentController:setInracingView( tIns )
    self.m_curOpenInRacingView = tIns
end

function TournamentController:showNotRacingView( tour_stage,res )
    -- test_ct = test_ct % (#test_arr) + 1
    -- local temp = test_arr[test_ct]
    -- tour_stage = TournamentStage.Prepare
    -- --temp[1]
    -- res = temp[2]
    -- cclog("showNotRacingView %s",tour_stage)
    -- dump(res,"showNotRacingView")
    local view = Drequire("game.tournament.NotRacingView"):create(tour_stage,res,self)
    PopupViewController:addPopupInView(view)
end

function TournamentController:showInRacingView( switchIdx,data )
    local view = Drequire("game.tournament.InRacingView"):create(switchIdx,data,self)
    PopupViewController:addPopupInView(view)
end

function TournamentController:showRacingExchange( switchIdx )
    local view = Drequire("game.tournament.RacingExchange"):create(switchIdx,self)
    PopupViewController:addPopupInView(view)
end

function TournamentController:showRacingBattleLog( switchIdx,data )
    switchIdx = switchIdx or 1
    local view = Drequire("game.tournament.RacingBattleLog"):create(switchIdx,data,self)
    PopupViewController:addPopupInView(view)
end

function TournamentController:showRacingChangeSoldier(  )
    local view = Drequire("game.CommonPopup.BattleView"):createViewForRoyalArena(-71) 
    if view ~= nil then
        PopupViewController:call("addPopupInView", view)
    end
    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create("MarchFormationView"), "name")
    -- dict:setObject(CCString:create("20"), "index")
    -- LuaController:call("openPopViewInLua", dict)
end

function TournamentController:showRacingSkill( skillGot )
    local view = Drequire("game.tournament.RacingSkillView"):create(skillGot,self)
    PopupViewController:addPopupView(view)
end

function TournamentController:showRaceInterduce(  )
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(StringTbl.GuiZeNeiRong))
    PopupViewController:addPopupView(view)
end

function TournamentController:showDailyRankReward(  )
    local view = Drequire("game.tournament.RacingDailyRankReward"):create(self)
    PopupViewController:addPopupView(view)
end

function TournamentController:showRankRewardPreview( rewardType )
    if rewardType == RankRewardType.SeasonRank then
        local data = {type=rewardType,data=self:getRewardPreviewData(rewardType)}
        local view = Drequire("game.tournament.RacingRankRewardPreview"):create(data,self)
        PopupViewController:addPopupView(view)
    else
        if self.m_curOpenInRacingView then
            self.m_curOpenInRacingView:showDailyRankReward()
        end
    end
end

function TournamentController:showRaceBattle( uuid )
    local view = Drequire("game.tournament.RacingBattle"):create(uuid,self)
    PopupViewController:addPopupView(view)
end

function TournamentController:showChallenge(info)
    -- 挑战
    local uid = info.uid
    if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_arena_lua") then
        local view = Drequire("game.CommonPopup.BattleView"):createViewForArena(-68, uid) 
        if view ~= nil then
            PopupViewController:call("addPopupInView", view)
        end
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("OpenBattleViewForArena"), "name")
        dict:setObject(CCString:create("-68"), "type")
        dict:setObject(CCString:create(uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end
end

--[[
    npc 处理
]]
function TournamentController:createNpc()
    if isFunOpenByKey("peak_ladder_building") then
        return Drequire("game.tournament.TournamentNpc"):create()
    end
end

-- 获取npc的坐标和缩放倍数
function TournamentController:getNpcData()

    local race_npc_pos = self.m_race_npc_pos
    if not race_npc_pos then
        race_npc_pos = {}
        self.m_race_npc_pos = race_npc_pos
        race_npc_pos[RACE_TYPE_LONG_YI]     = {3300,315}
        race_npc_pos[RACE_TYPE_WEI_JING]    = {3045,230}
        race_npc_pos[RACE_TYPE_DA_HE]       = {3260,250}
        race_npc_pos[RACE_TYPE_HUA_XIA]     = {3400,278}
        race_npc_pos[RACE_TYPE_ARAB]        = {3150,600}
    end

    local _raceType = CCCommonUtilsForLua:call("RACETYPE")
    local _x,_y = unpack(race_npc_pos[_raceType])

    local _xmlScale = 1
    local _scale = tonumber(_xmlScale) or 1

    local _dynamicRes = "Tournament_face"
    return {x = _x, y = _y, scale = _scale, dynamicRes = _dynamicRes}
end

--login.other同步buff
function TournamentController:initData(dict)
    if dict == nil then return end
	local ladderSkill = dict:objectForKey("ladderSkill")
	if ladderSkill then
        local skillBuffArr = ladderSkill:objectForKey("skillBuffArr")
        if skillBuffArr then
            local buffArr = arrayToLuaTable(skillBuffArr)
            self:updateBuffMap(buffArr)
        end
	end
end

--更新buff池
function TournamentController:updateBuffMap(buffArr)
    self.buffMap = {}
    for _, buff in ipairs(buffArr) do
        self.buffMap[buff.effectKey] = atoi(buff.effectValue)
    end
    --作用用号信息放到LuaEffectController.effectTbl中
    -- dump(self.buffMap,"hxq ournamentController:updateBuffMap self.buffMap is ")
    local luaEffectCtr = DataController.LuaEffectController
    luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.Tournament,self.buffMap)
end

function TournamentController:getGroupTblById(groupId)
    if nil == self.m_xmlTbl then
        self.m_xmlTbl = {}
        local skillTbl = CCCommonUtilsForLua:getGroupByKey("ladder_wr_skil")
        for k, v in ipairs4ScatteredT(skillTbl) do
            if nil == self.m_xmlTbl[tonumber(v.group)] then
                self.m_xmlTbl[tonumber(v.group)] = {}
            end
            self.m_xmlTbl[tonumber(v.group)][tonumber(v.level)] = v
        end
    end
    return self.m_xmlTbl[tonumber(groupId)]
end

function TournamentController:setGotSkill(gotSkills)
    self.gotSkills = {}
    local tempTbl = string.split(gotSkills, "|")
    for k,v in pairs(tempTbl) do
        local tempGotTbl = string.split(v, ";")
        self.gotSkills[tempGotTbl[2]] = tempGotTbl[1]
    end
end

function TournamentController:getGotSkill()
    return self.gotSkills or {}
end

--获取buff作用号
function TournamentController:getEffectValueByNum(num)
    return atoi(self.buffMap[tostring(num)])
end

function TournamentController:getEffectStr(effectId, ignoreColor)
	local effectDes = CCCommonUtilsForLua:call("getPropByIdGroup", "ladder_attack", effectId, "decs") 
	local value = CCCommonUtilsForLua:call("getPropByIdGroup", "ladder_attack", effectId, "value")
	local quality = CCCommonUtilsForLua:call("getPropByIdGroup", "ladder_attack", effectId, "quality")
	local param = splitString(value, ";")
    local effectStr = getLang(effectDes, param[1], param[2], param[3], param[4])
    if ignoreColor then
        return effectStr
    else
        local hexRgba = getHexRgbaByQuality(atoi(quality))
        return "<c " .. hexRgba .. ">" .. effectStr
    end
end

function TournamentController:showExtEffect()
    -- 额外的属性加成
    return true
end

function TournamentController:createRankNode(params)
    -- 排行榜
    local content_node = Drequire(ClassPath.CommonRankView):create(params)
    return content_node
end

function TournamentController:showBattleResult(info)
    -- 战斗结果
    self.m_onBattleLogEvent:emit()
end

function TournamentController:showBattleResultTip(isWin)
    -- 战斗结果提示
    local msg = isWin and "620124" or "620125"
	local deltaCoin = self:getCurrentRaceData("deltaCoin")
	CCCommonUtilsForLua:call("flyHint", "", "", getLang(msg, deltaCoin))
end

function TournamentController:showLocalRankTip()
    -- 排名变化
end


function TournamentController:saveDefenceTroop(params)
    local  requestParam = {
		{"petDragonUid",CCString:create(params.petDragonUid)},
		{"generalId",CCString:create(params.generalId)},
        {"aormationId",CCString:create(atoi(params.aormationId))},
        {"index",CCInteger:create(atoi(params.index))},
		{"soldiers",params.soldiers},
	}
    if CCCommonUtilsForLua:isFunOpenByKey("formation_train") then
        table.insert(requestParam, {"formationTrain",CCInteger:create(atoi(params.aormationId))})
    end
    
    table.insert(requestParam, {"battleBookUuid",CCString:create(params.battleBookUuid)})
    
    utils.requestServer("ladder.arrange",requestParam,nil,function ( tbl )
        -- dump(tbl, "ladder.arrange", 10)
        LuaController:flyHint("", "", getLang("103683", getLang("620050")))
        TournamentController.getInstance():pushDataToTroopCtrl(tbl)
    end)
end

return TournamentController

