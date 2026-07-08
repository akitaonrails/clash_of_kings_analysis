-- @Author: yanwei
-- @Date: 2021-03-01 20:00:31
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-01 20:08:32
-- 巅峰竞技场
local PinnacleController = class("PinnacleController")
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
    "curMarchNum"
}
local TableConfig = {
    ladder_gamble_mall = 'peak_ladder_gamble_mall',
    ladder_process = 'peak_ladder_process',
    ladder_rank = 'peak_ladder_rank',
    ladder_wr_skil = 'peak_ladder_wr_skil',
}
local StringTbl = {
    ResPackage                 = "Tournament_face",--动态资源包
    FunOpen                    = "peak_ladder_switch",--功能入口开关
    JingJiChang                = "52045037",--竞技场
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
    ShengLiLog                 = "105117",--我方胜利
    ShiBaiLog                  = "105118",--战斗失败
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
    GuiZeNeiRong               = "52045047",--规则说明内容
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
    LadderInfo = {"peakLadder.info","tournament.local.ladder.info"}, -- 页面信息
    LadderFight = {"peakLadder.fight","tournament.local.ladder.fight"}, -- 挑战
    LadderRefresh = {"peakLadder.refresh","tournament.local.ladder.refresh"},-- 刷新匹配
    LadderReport = {"peakLadder.report","tournament.local.ladder.report"},-- 日志
    AddFightNum = {"peakLadder.addFightNum","tournament.local.ladder.addFightNum"},-- 增加挑战
    LadderDailyGetReward = {"peakLadder.rankReward","tournament.local.ladder.rankReward"},-- 排行榜领奖
    LadderSeasonGetReward = {"peakLadder.phaseReward","tournament.local.ladder.phaseReward"},-- 段位领奖
    SkillInfo = {"peakLadder.skillInfo","tournament.local.ladder.skillInfo"}, -- 技能展示
    SkillBuy = {'peakLadder.skillBuy', "tournament.local.ladder.skillBuy"}, -- 技能购买
    ArmyPreview = {"peakLadder.preview","tournament.local.ladder.preview"},
    ReadMail = {"peakLadder.readmail", "tournament.local.peakLadder.readmail"}, -- 读邮件
    Arrange = {"peakLadder.arrange", "tournament.local.ladder.arrange"},-- 布阵
}

local ClassPath = {
    RacingPersonInfo = "game.tournament.pinnacle.PinnaclePersonInfo",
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
function PinnacleController.getInstance()
    if _instance == nil then
        _instance = PinnacleController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function PinnacleController:ctor()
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
    self.m_onReadMailEvent = utils.getEventClass():new()

    self.m_onLadderInfoEvent:add(self.onLadderInfo,self)
    -- CCLoadSprite:call("loadDynamicResourceByName", StringTbl.ResPackage)
    -- registerScriptObserver(self, self.onLadderInfo, MsgConfig.LadderInfo[2])
    self:reset()
    self.buffMap = {}
    self.m_requestMap = {}
    self.grade2phaseId = {}
    self.grade2phaseName = {}
    self:initPhaseMap()

    -- 防守、进攻军队
    self.m_defArmys = {}
    self.m_atkArmys = {}
end

function PinnacleController:initPhaseMap()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("peak_ladder_process")
    for k, v in pairs(xmlData or {}) do
        if v.group and v.group_lv then
            local grade = v.group .. ":" .. v.group_lv
            self.grade2phaseId[grade] = v.id
            self.grade2phaseName[grade] = getLang(v.name)
        end
    end
end

function PinnacleController:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey(StringTbl.FunOpen)
    return self.m_openFlag
end

function PinnacleController:getLadderInfoEvent(  )
    return self.m_onLadderInfoEvent
end

function PinnacleController:getLadderFightEvent(  )
    return self.m_onLadderFightEvent
end

function PinnacleController:getLadderRefreshEvent(  )
    return self.m_onLadderRefreshEvent
end

function PinnacleController:getLadderReportEvent(  )
    return self.m_onLadderReportEvent
end

function PinnacleController:getAddFightNumEvent(  )
    return self.m_onAddFightNumEvent
end

function PinnacleController:getLadderDailyGetRewardEvent(  )
    return self.m_onLadderDailyGetRewardEvent
end

function PinnacleController:getLadderSeasonGetRewardEvent(  )
    return self.m_onLadderSeasonGetRewardEvent
end

function PinnacleController:getSkillGotEvent(  )
    return self.m_onSkillGotEvent
end

function PinnacleController:getBattleLogEvent()
    return self.m_onBattleLogEvent
end

function PinnacleController:getReadMailEvent()
    return self.m_onReadMailEvent
end

function PinnacleController:reset(  )

end

function PinnacleController:purge()
    self:resetRequestMap()
    -- _instance = nil
    self.m_openFlag = nil
end

function PinnacleController:getClassPath()
    return ClassPath
end

function PinnacleController:getStageConfig(  )
    return TournamentStage
end

function PinnacleController:getTextStr( tour_stage )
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

function PinnacleController:getStringTbl(  )
    return StringTbl
end

function PinnacleController:getTableConfigTbl()
    -- 配置表名
    return TableConfig
end

function PinnacleController:getTableConfigName(name)
    -- 配置表名
    return TableConfig[name]
end

function PinnacleController:getPhaseId(grade)
    return self.grade2phaseId[grade] or ""
end

function PinnacleController:getPhaseName(grade)
    return self.grade2phaseName[grade] or ""
end

function PinnacleController:getTitle( titleStr )
    return self:getPhaseName(titleStr)
end

function PinnacleController:getRewardPreviewData( tType )
    if self.m_previewData and self.m_previewData[tType] then
        return self.m_previewData[tType]
    end
    self.m_previewData = self.m_previewData or {}

    local table_name = tType == RankRewardType.DailyRank and "peak_ladder_rank" or "peak_ladder_process"
    local t = CCCommonUtilsForLua:getGroupByKey(table_name)
    assert(not table.isNilOrEmpty(t),"no data of ".. table_name)

    self.m_previewData[tType] = table.map2arr(t)
    return self.m_previewData[tType]
end

function PinnacleController:getRewardSetById( rewardId )
    if self.m_rewardSet and self.m_rewardSet[rewardId] then
        return self.m_rewardSet[rewardId]
    end
    self.m_rewardSet = self.m_rewardSet or {}
    self.m_rewardSet[rewardId] = CCCommonUtilsForLua:getGroupByKey("reward")
    assert(not table.isNilOrEmpty(self.m_rewardSet[rewardId]))
    return self.m_rewardSet[rewardId]
end

function PinnacleController:getNameEx( info )
    if table.isNilOrEmpty(info) then
        info = {}
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        info.OSid = playerInfo:getProperty('selfServerId')
        local allianceInfo = playerInfo:getProperty("allianceInfo")
        local shortName = allianceInfo:getProperty("shortName")
        info.alli = shortName or ''
        info.name = playerInfo:getProperty("name")
    end
    local cross_id = info.OSid
    local cross_str = (not cross_id or cross_id == "-1") and "" or "#"..cross_id

    local alli = string.isNilOrEmpty(info.abbr) and "" or string.format("[%s]",info.abbr)
    local name = info.name or ''
    local name_ex = string.format("%s %s%s",cross_str,alli,name)
    return name_ex
end

function PinnacleController:makeHead( info,tHeadBg,iconSize )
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

function PinnacleController:getNameExO( info )
    local cross_id = info.OSid
    local cross_str = (not cross_id or cross_id == "-1") and "" or "#"..cross_id

    local alli = string.isNilOrEmpty(info.oAbbr) and "" or string.format("[%s]",info.oAbbr)
    local name = info.oName or ''
    local name_ex = string.format("%s %s%s",cross_str,alli,name)
    return name_ex
end

function PinnacleController:makeHeadO( info,tHeadBg,iconSize )
    if table.isNilOrEmpty(info) then
        info = info or {}
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

        info.pic = playerInfo:getProperty("pic")
        info.picVer = playerInfo:getProperty("picVer")
        info.uid = playerInfo:getProperty("uid")
        info.picfraId = playerInfo:getProperty("picfraId")
    end
    iconSize = iconSize or 95
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.oUid, info.oPic, info.oPicfraId, info.oPicVer, iconSize)               
    local tHeadBg_size = tHeadBg:getContentSize()
    tHeadBg:addChild(headIcon)
    headIcon:setPosition(cc.p(tHeadBg_size.width/2,tHeadBg_size.height/2))
    return headIcon
end

--[[
    refresh 处理
]]

function PinnacleController:refreshRaceData( res )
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
function PinnacleController:parseArmys(tbl)
    --解析军队
    local tpe = tonumber(tbl.type)
    local armys = tbl.armys or {}
    local function mergeTbl(from, to)
        -- 合并
        for k,v in pairs(from) do
            to[k] = v
        end
    end
    if tpe == 0 then
        mergeTbl(armys, self.m_atkArmys)
    else
        mergeTbl(armys, self.m_defArmys)
    end
end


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
    PinnacleController.getInstance().m_requestMap['LadderInfoCmd'] = nil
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
    
    PinnacleController.getInstance():refreshRaceData(rawData.params)

    if self.open == 1 then
        PinnacleController.getInstance().m_onLadderInfoEvent:emit(rawData.params)
    end
    
    return true
end

----------------------LadderFightCmd------------------------------------------
local LadderFightCmd = class("LadderFightCmd", LuaCommandBase)
function LadderFightCmd.create(matcher)
    local ret = LadderFightCmd.new()
    ret:initWithName(MsgConfig.LadderFight[1])
    ret:putParam("matcher",CCString:create(matcher))
    
    return ret
end

function LadderFightCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.LadderFight[1] then
        return false
    end
    PinnacleController.getInstance().m_requestMap['LadderFightCmd'] = nil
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
    
    PinnacleController.getInstance():refreshRaceData(rawData.params)
    PinnacleController.getInstance().m_onLadderFightEvent:emit(rawData.params)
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
    PinnacleController.getInstance().m_requestMap['LadderRefreshCmd'] = nil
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
    
    PinnacleController.getInstance():refreshRaceData(rawData.params)
    PinnacleController.getInstance().m_onLadderRefreshEvent:emit(rawData.params)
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
    PinnacleController.getInstance().m_requestMap['LadderReportCmd'] = nil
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
    
    PinnacleController.getInstance().m_onLadderReportEvent:emit(rawData.params)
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
    PinnacleController.getInstance().m_requestMap['AddFightNumCmd'] = nil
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

    PinnacleController.getInstance():refreshRaceData(rawData.params)
    PinnacleController.getInstance().m_onAddFightNumEvent:emit(rawData.params)
    return true
end

----------------------SkillInfoCmd--------------------------------
local SkillInfoCmd = class("SkillInfoCmd", LuaCommandBase)
function SkillInfoCmd.create()
    local ret = SkillInfoCmd.new()
    ret:initWithName(MsgConfig.SkillInfo[1])
    return ret
end

function SkillInfoCmd:handleReceive(dict)
    PinnacleController.getInstance().m_requestMap['SkillInfoCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    local tIns = PinnacleController.getInstance()
    if tbl.skillGot then 
        tIns:setGotSkill(tbl.skillGot) 
    end
    CCSafeNotificationCenter:postNotification("ladder_skill_change", params)

    PinnacleController.getInstance().m_onSkillGotEvent:emit()
    return true
end

----------------------SkillBuyCmd--------------------------------
local SkillBuyCmd = class("SkillBuyCmd", LuaCommandBase)
function SkillBuyCmd.create(skillId)
    local ret = SkillBuyCmd.new()
    ret:initWithName(MsgConfig.SkillBuy[1])
    ret:putParam("skillId", CCString:create(tostring(skillId)))
    return ret
end

function SkillBuyCmd:handleReceive(dict)
    PinnacleController.getInstance().m_requestMap['SkillBuyCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    local tIns = PinnacleController.getInstance()
    if tbl.skillGot then tIns:setGotSkill(tbl.skillGot) end
    CCSafeNotificationCenter:postNotification("ladder_skill_change", params)
    PinnacleController.getInstance():refreshRaceData(tbl)
    PinnacleController.getInstance().m_onSkillGotEvent:emit()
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
    PinnacleController.getInstance().m_requestMap['LadderDailyGetRewardCmd'] = nil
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
    PinnacleController.getInstance():refreshRaceData(rawData.params)
    PinnacleController.getInstance().m_onLadderDailyGetRewardEvent:emit(rawData.params)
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
    PinnacleController.getInstance().m_requestMap['LadderSeasonGetRewardCmd'] = nil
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

    PinnacleController.getInstance():refreshRaceData(rawData.params)
    PinnacleController.getInstance().m_onLadderSeasonGetRewardEvent:emit(rawData.params)
    return true
end

----------------------ArmyPreviewCmd------------------------------------------
local ArmyPreviewCmd = class("ArmyPreviewCmd", LuaCommandBase)
function ArmyPreviewCmd.create(tpe)
    local ret = ArmyPreviewCmd.new()
    ret:initWithName(MsgConfig.ArmyPreview[1])
    ret:putParam('type', CCInteger:create(tpe))
    return ret
end

function ArmyPreviewCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MsgConfig.ArmyPreview[1] then
        return false
    end
    PinnacleController.getInstance().m_requestMap['ArmyPreviewCmd'] = nil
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
    
    PinnacleController.getInstance():pushDataToTroopCtrl(rawData.params)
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
    PinnacleController.getInstance().m_requestMap['MailReadCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    PinnacleController.getInstance().m_onBattleLogEvent:emit(params)
    return true
end

--------------------MailReadNewCmd------------------------
local MailReadNewCmd = class("MailReadNewCmd", LuaCommandBase)
function MailReadNewCmd.create(params)
    local ret = MailReadNewCmd.new()
    ret:initWithName(MsgConfig.ReadMail[1])
    ret:putParam("mailId", CCString:create(tostring(params.mailId)))
    ret.m_params = params
    return ret
end

function MailReadNewCmd:handleReceive(dict)
    PinnacleController.getInstance().m_requestMap['MailReadNewCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    openSpecialBattleReport(params, eBattleType.eBattleType_PEAK_LADDER, 0, self.m_params.createTime)
    PinnacleControllerInst:getBattleLogEvent():emit()
    return true
end

----------------------LadderArrangeCmd----------------------
local LadderArrangeCmd = class("LadderArrangeCmd", LuaCommandBase)
function LadderArrangeCmd.create(params)
    -- 布阵 tpe 0进攻 1防守
    local ret = LadderArrangeCmd.new()
    ret:initWithName(MsgConfig.Arrange[1])
    local infos = params.armys
    local tpe = params.type
    ret:putParam('type', CCInteger:create(tpe))
    local armys = CCDictionary:create()
    ret:putParam('armys', armys)
    for i,v in pairs(infos) do
        local info = CCDictionary:create()

        local soldiers = CCDictionary:create()
        local soldier = v.soldier or {}
        for k2,v2 in pairs(soldier) do
            if tonumber(v2)>0 then
                soldiers:setObject(CCInteger:create(tonumber(v2)), k2)
            end
        end
        info:setObject(soldiers, 'soldiers')
        local heroFormation = v.hero or ''
        local dragonFormation = v.dragon or ''
        local aormation = v.aormation
        local angelArmyId = v.angelArmyId or ''
        info:setObject(CCString:create(heroFormation), "generalId")
        info:setObject(CCString:create(dragonFormation), "petDragonUid")
        info:setObject(CCString:create(angelArmyId), "angelArmyId")
        if not string.isNilOrEmpty(aormation) then
            info:setObject(CCInteger:create(tonumber(aormation)), "formationTrain")
        end
       
        info:setObject(CCString:create(v.battleBookUuid), "battleBookUuid")
        
        armys:setObject(info, tostring(i))
    end

    ret._params = params
    
    return ret
end

function LadderArrangeCmd:handleReceive(dict)
    PinnacleController.getInstance().m_requestMap['LadderArrangeCmd'] = nil
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    PinnacleController.getInstance():parseArmys(tbl)

    local params = self._params
    local isFight = params.isFight
    if isFight then
        local matcher = params.matcher
        PinnacleControllerInst:requestFight(matcher)
		PinnacleControllerInst:showRaceBattle()
    end
    return true
end
--[[
]]


function PinnacleController:getOpenFlag(  )
    return true
end

function PinnacleController:getNowStage(  )
    return TournamentStage.Match
end

function PinnacleController:getAddNumItemId(  )
    if self.m_addNumId then
        return self.m_addNumId
    end
    local id = self:getCurrentRaceData("additem") or "200002"
    assert(id)
    assert(tonumber(id))
    self.m_addNumId = tonumber(id)
    return self.m_addNumId
end

function PinnacleController:getAddNumItemNum(  )
    local id = self:getAddNumItemId()
    assert(id)
    local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(id))
    return tinfo and tinfo:call("getCNT") or 0,tinfo
end

function PinnacleController:canBuyFightNum()
    local needNum = self:getCurrentRaceData("additemuse")
    local itemNum = self:getAddNumItemNum()
    return itemNum >= atoi(needNum)
end

-- function PinnacleController:request( msg )
-- end

function PinnacleController:getRacingTabTitle(  )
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

function PinnacleController:requestLadderInfo(open)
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
        PinnacleController.getInstance().m_onLadderInfoEvent:emit(tbl)
    end
end

function PinnacleController:requestFight( matcher )
    if self.m_requestMap['LadderFightCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderFightCmd'] = true
    LadderFightCmd.create(matcher):send()
end

function PinnacleController:requestRefresh(  )
    if self.m_requestMap['LadderRefreshCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderRefreshCmd'] = true
    LadderRefreshCmd.create():send()
end

function PinnacleController:requestReport(  )
    if self.m_requestMap['LadderReportCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderReportCmd'] = true
    LadderReportCmd.create():send()
end

function PinnacleController:requestAddFightNum(  )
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

function PinnacleController:requestMail(uid)
    if self.m_requestMap['MailReadCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['MailReadCmd'] = true
    MailReadCmd.create(uid):send()
end

function PinnacleController:requestMailNew(params)
    if self.m_requestMap['MailReadNewCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['MailReadNewCmd'] = true
    MailReadNewCmd.create(params):send()
end

function PinnacleController:requestArrange(params)
    -- 保存队伍
    if self.m_requestMap['LadderArrangeCmd'] then
        return
    end
    self.m_requestMap['LadderArrangeCmd'] = true
    LadderArrangeCmd.create(params):send()
end

function PinnacleController:hasEnoughAddItem( needNum )
    local tinfo = ToolController:call("getToolInfoForLua", self:getAddNumItemId())
    if nil == tinfo then
        return false
    end

    needNum = needNum or 0
    local curNum = tinfo:call("getCNT") or 0
    return curNum >= needNum, curNum
end

function PinnacleController:showItemGetMethodView(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self:getAddNumItemId()))
end

function PinnacleController:requestSkill()
    if self.m_requestMap['SkillInfoCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['SkillInfoCmd'] = true
    SkillInfoCmd.create():send()
end

function PinnacleController:buySkill( skillId )
    if self.m_requestMap['SkillBuyCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['SkillBuyCmd'] = true
    SkillBuyCmd.create(skillId):send()
end

function PinnacleController:requestArmyPreview(  )
    ArmyPreviewCmd.create(0):send()
    ArmyPreviewCmd.create(1):send()
end

function PinnacleController:requestGetDailyReward(  )
    if self.m_requestMap['LadderDailyGetRewardCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderDailyGetRewardCmd'] = true
    LadderDailyGetRewardCmd.create():send()
end

function PinnacleController:requestGetSeasonReward(  )
    if self.m_requestMap['LadderSeasonGetRewardCmd'] then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("default"))
        return
    end
    self.m_requestMap['LadderSeasonGetRewardCmd'] = true
    LadderSeasonGetRewardCmd.create():send()
end

function PinnacleController:resetRequestMap(  )
    self.m_requestMap = {}
end

function PinnacleController:getOpponentData( params )
    local matchers = params.matchers
    return matchers
end

function PinnacleController:openLadder()
    if self:isOpen() then
        --开启等级
        CCLoadSprite:call("loadDynamicResourceByName", "PinnacleArena_face")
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

function PinnacleController:onLadderInfo( dictTable )
    if dictTable.status == "3" then
        self:showInRacingView(1,dictTable)
    else
        self:showNotRacingView(tonumber(dictTable.status),dictTable)
    end

end

--[[
    get data methods
]]
function PinnacleController:getCurrentRaceData( key )
    if key then
        return self.m_curRaceData and self.m_curRaceData[key]
    end
    return self.m_curRaceData
end

function PinnacleController:getMyRank(  )
    return self:getCurrentRaceData("curRank")
end

function PinnacleController:getYesRank()
    return self:getCurrentRaceData("yesRank")
end

function PinnacleController:getMyCoins(  )
    return self:getCurrentRaceData("curCoin") or "0"
end

function PinnacleController:getRankRewardByRank( rank_th )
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

function PinnacleController:applyRankingMethod( find_data )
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

function PinnacleController:getMyRankRewardYesterday(  )
    local myRank = self:getCurrentRaceData("yesRank") or 0
    myRank = tonumber(myRank)
    return self:getRankRewardByRank(myRank)
end

function PinnacleController:hasRankRewardYesterday(  )
    local t = tonumber( self:getCurrentRaceData("rankReward") or "0")
    return utils.numberToBool(t)
end

function PinnacleController:hasSeasonReward(  )
    local flag = atoi(self:getCurrentRaceData("phaseReward"))
    return utils.numberToBool(flag)
end

function PinnacleController:getRaceStoreItems( itemType )
    local itemData = self.m_raceStoreItems
    if not itemData then
        itemData = {CCCommonUtilsForLua:getGroupByKey("peak_ladder_gamble_mall"),CCCommonUtilsForLua:getGroupByKey("peak_ladder_wr_skil")}
        assert(not table.isNilOrEmpty(itemData[1]),"no peak_ladder_gamble_mall")
        assert(not table.isNilOrEmpty(itemData[2]),"no peak_ladder_wr_skil")

        self.m_raceStoreItems = itemData
    end
    
    return itemData[itemType or 1]
end

function PinnacleController:getLadderWrSkillById( skillId )
    local info = self:getRaceStoreItems(2)
    -- dump(info,"self:getRaceStoreItems(2)")
    assert(info[skillId],"no skill in peak_ladder_wr_skil " .. skillId)
    return info[skillId]
end

function PinnacleController:getExchangeStroeIns(  )
    self.m_curShopIns = self.m_curShopIns or Drequire("game.shop.ShopMallController").new(122)
    return self.m_curShopIns
end

function PinnacleController:isRankTimeAvalible(  )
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

function PinnacleController:pushDataToTroopCtrl( params )
    -- 1防守队伍  0进攻队伍
    if params then
        self:parseArmys(params)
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

function PinnacleController:setRank( label,rank )
    local hasRankNow = (rank ~= "0" and rank ~= "-1")
    if hasRankNow then
        label:setString(getLang(StringTbl.PaiMing, rank))
    else
        label:setString("")
    end
end

function PinnacleController:setYesRank(label, rank)
    local hasRankNow = (rank ~= "0" and rank ~= "-1")
    if hasRankNow then
        label:setString(getLang(StringTbl.ZuoTianPaiMing, rank))
    else
        label:setString("")
    end
end

function PinnacleController:setInracingView( tIns )
    self.m_curOpenInRacingView = tIns
end

function PinnacleController:showNotRacingView( tour_stage,res )
    -- test_ct = test_ct % (#test_arr) + 1
    -- local temp = test_arr[test_ct]
    -- tour_stage = TournamentStage.Prepare
    -- --temp[1]
    -- res = temp[2]
    -- cclog("showNotRacingView %s",tour_stage)
    -- dump(res,"showNotRacingView")
    local view = Drequire("game.tournament.pinnacle.PinnacleNotRacingView"):create(tour_stage,res,self)
    PopupViewController:addPopupInView(view)
end

function PinnacleController:showInRacingView( switchIdx,data )
    local view = Drequire("game.tournament.InRacingView"):create(switchIdx,data,self)
    PopupViewController:addPopupInView(view)
end

function PinnacleController:showRacingExchange( switchIdx )
    local view = Drequire("game.tournament.RacingExchange"):create(switchIdx,self)
    PopupViewController:addPopupInView(view)
end

function PinnacleController:showRacingBattleLog( switchIdx,data )
    switchIdx = switchIdx or 1
    local view = Drequire("game.tournament.RacingBattleLog"):create(switchIdx,data,self)
    PopupViewController:addPopupInView(view)
end

function PinnacleController:showRacingChangeSoldier(  )
    -- 设置防守
    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create("MarchFormationView"), "name")
    -- dict:setObject(CCString:create("20"), "index")
    -- LuaController:call("openPopViewInLua", dict)
    local view = Drequire("game.tournament.pinnacle.PinnacleBattleView"):createViewForPinnacle(-70, uid, 1) 
    if view ~= nil then
        PopupViewController:call("addPopupInView", view)
    end
end

function PinnacleController:showRacingSkill( skillGot )
    local view = Drequire("game.tournament.RacingSkillView"):create(skillGot,self)
    PopupViewController:addPopupView(view)
end

function PinnacleController:showRaceInterduce(  )
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(StringTbl.GuiZeNeiRong))
    PopupViewController:addPopupView(view)
end

function PinnacleController:showDailyRankReward(  )
    local view = Drequire("game.tournament.RacingDailyRankReward"):create(self)
    PopupViewController:addPopupView(view)
end

function PinnacleController:showRankRewardPreview( rewardType )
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

function PinnacleController:showRaceBattle( uuid )
    local view = Drequire("game.tournament.RacingBattle"):create(uuid,self)
    PopupViewController:addPopupView(view)
end

function PinnacleController:showChallenge(info)
    -- 挑战
    local uid = info.uid
    local curMarchNum = info.oMarchNum
    local res = self:checkMarchNum(curMarchNum)
    if not res then
        return
    end
    local view = Drequire("game.tournament.pinnacle.PinnacleBattleView"):createViewForPinnacle(-70, uid, 0) 
    if view ~= nil then
        PopupViewController:call("addPopupInView", view)
    end
end

--[[
    npc 处理
]]
function PinnacleController:createNpc()
    if self:isOpen() then
        return Drequire("game.tournament.TournamentNpc"):create()
    end
end

-- 获取npc的坐标和缩放倍数
function PinnacleController:getNpcData()

    local race_npc_pos = self.m_race_npc_pos
    if not race_npc_pos then
        race_npc_pos = {}
        self.m_race_npc_pos = race_npc_pos
        race_npc_pos[RACE_TYPE_LONG_YI]     = {3300,298}
        race_npc_pos[RACE_TYPE_WEI_JING]    = {3045,213}
        race_npc_pos[RACE_TYPE_DA_HE]       = {3360,150}
        race_npc_pos[RACE_TYPE_HUA_XIA]     = {3374,178}
        race_npc_pos[RACE_TYPE_ARAB]        = {3360,160}
    end

    local _raceType = CCCommonUtilsForLua:call("RACETYPE")
    local _x,_y = unpack(race_npc_pos[_raceType])

    local _xmlScale = 1
    local _scale = tonumber(_xmlScale) or 1

    local _dynamicRes = "Tournament_face"
    return {x = _x, y = _y, scale = _scale, dynamicRes = _dynamicRes}
end

--login.other同步buff
function PinnacleController:initData(dict)
    if dict == nil then return end
	local ladderSkill = dict:objectForKey("peakLadderSkill") --区别于竞技场
	if ladderSkill then
        local skillBuffArr = ladderSkill:objectForKey("skillBuffArr")
        if skillBuffArr then
            local buffArr = arrayToLuaTable(skillBuffArr)
            self:updateBuffMap(buffArr)
        end
    end
    -- 跑马灯
    local flyHint = dict:objectForKey("peakGuard")
    if flyHint then
        flyHint = dictToLuaTable(flyHint)
        if flyHint.msgId and flyHint.para and flyHint.special then
            local tbl = {}
            tbl.params = {}
            tbl.params.special = flyHint.special
            tbl.tip = getLang(flyHint.msgId, unpack(flyHint.para))
            require("game.flyHint.FlyHintManager").getManager():enQueue(luaToDict(tbl))
        end
    end
end

--更新buff池
function PinnacleController:updateBuffMap(buffArr)
    self.buffMap = {}
    for _, buff in ipairs(buffArr) do
        self.buffMap[buff.effectKey] = atoi(buff.effectValue)
    end
    --作用用号信息放到LuaEffectController.effectTbl中
    -- dump(self.buffMap,"hxq ournamentController:updateBuffMap self.buffMap is ")
    local luaEffectCtr = DataController.LuaEffectController -- 全局生效的作用号
    luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.Pinnacle,self.buffMap)
end

function PinnacleController:getGroupTblById(groupId)
    if nil == self.m_xmlTbl then
        self.m_xmlTbl = {}
        local skillTbl = CCCommonUtilsForLua:getGroupByKey("peak_ladder_wr_skil")
        for k, v in ipairs4ScatteredT(skillTbl) do
            if nil == self.m_xmlTbl[tonumber(v.group)] then
                self.m_xmlTbl[tonumber(v.group)] = {}
            end
            self.m_xmlTbl[tonumber(v.group)][tonumber(v.level)] = v
        end
    end
    return self.m_xmlTbl[tonumber(groupId)]
end

function PinnacleController:setGotSkill(gotSkills)
    self.gotSkills = {}
    local tempTbl = string.split(gotSkills, "|")
    for k,v in pairs(tempTbl) do
        local tempGotTbl = string.split(v, ";")
        self.gotSkills[tempGotTbl[2]] = tempGotTbl[1]
    end
end

function PinnacleController:getGotSkill()
    return self.gotSkills or {}
end

--获取buff作用号
function PinnacleController:getEffectValueByNum(num)
    return atoi(self.buffMap[tostring(num)])
end

function PinnacleController:getEffectStr(effectId, ignoreColor)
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

function PinnacleController:getUserDefaultKey(tpe)
    -- 本地保存的key
    if tpe == 0 then
        return 'attack_lastPinnacleFormation'
    end
    return 'define_lastPinnacleFormation'
end

--获取军队
function PinnacleController:getArmys(tpe)
    -- 0 进攻 1防守
    local armys = self.m_atkArmys
    if tpe == 1 then
        armys = self.m_defArmys
    end
    armys = utils.deepCopy(armys)
    local infos = {}
    local keysFrom = {'soliders', 'generalId', 'dragonUid', 'formationTrain', 'angelArmyId','battleBookUuid'}
    local keysTo = {'soldier', 'hero', 'dragon', 'aormation', 'angelArmyId','battleBookUuid'}
    for k,v in pairs(armys) do
        local info = {}
        for i,key in ipairs(keysFrom) do
            info[keysTo[i]] = v[keysFrom[i]]
        end
        infos[tonumber(k)] = info
    end
    return infos

end

function PinnacleController:checkArmysRepeat(armys)
    -- 检查军队之间是否重复
    if table.isNilOrEmpty(armys) then
        return false
    end
    local armyMap = {}
    local keys = {'hero', 'dragon', 'aormation','battleBookUuid'}
    local dialogs = {'2000379', '2000380', '550071',"361001"}
    local function checkRepeat(idx, num)
        local key = keys[idx]
        local value = armys[num][key]
        local other = true
        if key == 'aormation' and value == '0' then
            other = false
        end
        if not string.isNilOrEmpty(value) and other then
            local map = armyMap[key] or {}
            armyMap[key] = map
            if map[value] then
                -- 52045399=队伍{0}与队伍{1}中的{2}配置重复，请修改配置！
                LuaController:flyHint("", "", getLang("52045399", map[value], num, getLang(dialogs[idx])))
                return true
            else
                map[value] = num
            end
        end
    end
    local curNum = self:getCurMarchNum() --当前队伍数
    for i,v in pairs(armys) do
        if tonumber(i)<=curNum then
            for j, key in ipairs(keys) do
                local res = checkRepeat(j, i)
                if res then
                    return true
                end
            end
        end
    end
    return false
end

function PinnacleController:showExtEffect()
    -- 额外的属性加成
    return false
end

function PinnacleController:createRankNode(params)
    -- 排行榜
    params.type = 'peak_ladder' 
    params.id = '35366038'
    local content_node = Drequire(ClassPath.CommonRankView):createWithConfigId(params.id, params.type ,params.viewSize) 
    return content_node
end

function PinnacleController:showBattleResult(info)
    -- 战斗结果
    local view = Drequire('game.tournament.pinnacle.PinnacleBattleResult'):create(info)
    PopupViewController:addPopupView(view)
end

function PinnacleController:showBattleResultTip(isWin)
    -- 战斗结果提示
    
end

function PinnacleController:getCurMarchNum()
    -- 队伍数
    if self.m_curRaceData then
        return tonumber(self.m_curRaceData.curMarchNum or 3)
    end
    return 3
end

function PinnacleController:checkMarchNum( otherNum)
    -- 检查队伍数是否一致
    local res = (self:getCurMarchNum() == tonumber(otherNum or 0))
    if not res then
        LuaController:flyHint("", "", getLang("52045040"))   -- 52045040=您与对手的队列数不匹配，请挑战其他领主（段位晋升或下降导致队列数改变）
    end
    return res
end

local LOCAL_RANK_KEY = 'pinnacle_rank'

function PinnacleController:showLocalRankTip()
    -- 读取本地的排名
    -- 排名变化提示：每4小时检测一次，若本周期内无变化则轮空，每天最多提示6次
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local strInfo = CCUserDefault:sharedUserDefault():getStringForKey(LOCAL_RANK_KEY .. uid, '')
    Dprint('getLocalRank--', strInfo)
    if not string.isNilOrEmpty(strInfo) then
        strInfo = string.split(strInfo, ';')
        if #strInfo>=3 then
            local marchId = self:getCurrentRaceData('startTime') or 0
            local curRank = self:getCurrentRaceData('curRank') or 0
            local nowTime = getTimeStamp()
            
            local _marchId = strInfo[1]
            local _curRank = strInfo[2]
            local _nowTime = strInfo[3]
            if marchId == _marchId then
                if curRank == _curRank then
                    return
                end
                local circleTime = CCCommonUtilsForLua:getPropByIdGroup("data_config", "ladder_para_client", "k3")
                circleTime = tonumber(circleTime) or (4*60) --单位分钟
                if nowTime-_nowTime<circleTime*60 then
                    return
                end
                -- show
                self:showRankChangeView(_curRank, curRank)
            end
        end
    end

    self:saveLocalRank()
end

function PinnacleController:saveLocalRank()
    -- 存储本地排名
    local marchId = self:getCurrentRaceData('startTime') or 0  --比赛唯一标志
    local curRank = self:getCurrentRaceData('curRank') or 0
    local nowTime = getTimeStamp()
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local value = table.concat({marchId, curRank, nowTime}, ';')
    Dprint('saveLocalRank--', value)
    CCUserDefault:sharedUserDefault():setStringForKey(LOCAL_RANK_KEY .. uid, value)
end

function PinnacleController:showRankChangeView(_curRank, curRank)
    -- 名次变化弹框
    --170008=排名
    local tip = getLang("52045294", _curRank, curRank) --52045294=您在巅峰竞技场中的排名从第{0}名变为第{1}名\n\n(培养更多队列，在对战中更有优势）
    YesNoDialog:call("show", tip)
    -- local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(tip, {title = getLang('170008')})
	-- PopupViewController:addPopupView(view)
end

return PinnacleController
