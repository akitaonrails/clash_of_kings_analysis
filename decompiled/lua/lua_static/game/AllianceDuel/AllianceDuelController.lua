-- 联盟对决控制类，包含服务器协议与数据逻辑
local AllianceDuelController = class("AllianceDuelController")
local _AllianceDuelController_ = _AllianceDuelController_ or nil

local AllianceDuelCMD = {
    info = "unifight.info",
    apply = "unifight.apply",
    notify = "unifight.notify",
    point = "unifight.point",
    occupy = "unifight.occupy",
    move = "unifight.move",
    retreat = "unifight.retreat",
    remove = "unifight.remove",
    viewAward = "unifight.viewAward",
    score = "unifight.score",
    award = "unifight.award",
    view = "unifight.view",
    record = "unifight.record",
    awardRecord = "unifight.awardRecord",
    readMail = "unifight.readMail",
    enemyArrange = "unifight.inspect",
    enemyPoint = "unifight.peek",
    history = "unifight.history",
    march = "unifight.march",
    adjust = "unifight.adjust",
    tv = "unifight.tv",
    thumb = "unifight.thumb",
    look = "unifight.look",
    top = "unifight.top",
}

-------------------------------------------- 1.主界面信息 --------------------------------------------
local AllianceDuelInfoCommand = class("AllianceDuelInfoCommand", LuaCommandBase)
function AllianceDuelInfoCommand:create(type)
    local ret = AllianceDuelInfoCommand.new()
    ret:initWithName(AllianceDuelCMD.info)
    self.type = type
    return ret
end

function AllianceDuelInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelInfoCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    AllianceDuelController.getInstance():parseInfoDataBack(self.type, params)
    return true
end
----------------------------------------------------------------------------------------

-------------------------------------------- 2.报名 --------------------------------------------
local AllianceDuelApplyCommand = class("AllianceDuelApplyCommand", LuaCommandBase)

function AllianceDuelApplyCommand:create()
    local ret = AllianceDuelApplyCommand.new()
    ret:initWithName(AllianceDuelCMD.apply)
    return ret
end

function AllianceDuelApplyCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelApplyCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    -- 报名成功
    CCCommonUtilsForLua:call("flyHint", "", "", _lang("173350"))

    -- 重新请求界面命令
    AllianceDuelController.getInstance():requestData(AllianceDuelCMD.info, 2)
    return true
end
----------------------------------------------------------------------------------------

---------------------------3.邮件通知--------------------------------------------------
local AllianceDuelNotifyCommand = class("AllianceDuelNotifyCommand", LuaCommandBase)
function AllianceDuelNotifyCommand:create(Notify)
    local ret = AllianceDuelNotifyCommand.new()
    ret:initWithName(AllianceDuelCMD.notify)
    return ret
end

function AllianceDuelNotifyCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelNotifyCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    -- 提示成功
    CCCommonUtilsForLua:call("flyHint", "", "", _lang("623726"))

    return true
end
---------------------------------------------------------

---------------------------4.查看点信息---------------------------
local AllianceDuelPointCommand = class("AllianceDuelPointCommand", LuaCommandBase)
function AllianceDuelPointCommand:create(pointIndex)
    local ret = AllianceDuelPointCommand.new()
    ret:initWithName(AllianceDuelCMD.point)
    ret:putParam("pointIndex", CCInteger:create(pointIndex))
    return ret
end

function AllianceDuelPointCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelPointCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelPointCommand", params)
    return true
end
---------------------------------------------------------

---------------------------5.占领---------------------------
local AllianceDuelOccupyCommand = class("AllianceDuelOccupyCommand", LuaCommandBase)
function AllianceDuelOccupyCommand:create(params)
    local ret = AllianceDuelOccupyCommand.new()
    ret:initWithName(AllianceDuelCMD.occupy)
    ret:putParam("pointIndex", CCInteger:create(tonumber(params.pointIndex)))
    ret:putParam("petDragonUid", CCString:create(params.petDragonUid))
    ret:putParam("generalId", CCString:create(params.generalId))
    ret:putParam("aormationId", CCString:create(params.aormationId))
    if not string.isNilOrEmpty(params.battleBookUuid) then
        ret:putParam("battleBookUuid", CCString:create(params.battleBookUuid))
    end
    ret:putParam("seed", CCInteger:create(AllianceDuelController.getInstance().mapSeed))
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(params.aormationId)
        if formationTrain then
            ret:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end 
    ret:putParam("soldiers", params.soldiers)
    self.pointIndex = params.pointIndex
    return ret
end

function AllianceDuelOccupyCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelOccupyCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    
    AllianceDuelController.getInstance():postMsgRefreshPoint("occupy", self.pointIndex)
    
    return true
end
---------------------------------------------------------

---------------------------6.移动---------------------------
local AllianceDuelMoveCommand = class("AllianceDuelMoveCommand", LuaCommandBase)
function AllianceDuelMoveCommand:create(pointIndex)
    local ret = AllianceDuelMoveCommand.new()
    ret:initWithName(AllianceDuelCMD.move)
    ret:putParam("pointIndex", CCInteger:create(pointIndex))
    ret:putParam("seed", CCInteger:create(AllianceDuelController.getInstance().mapSeed))
    self.pointIndex = pointIndex
    return ret
end

function AllianceDuelMoveCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelMoveCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    
    AllianceDuelController.getInstance():postMsgRefreshPoint("move", self.pointIndex)

    return true
end
---------------------------------------------------------

---------------------------7.返回---------------------------
local AllianceDuelRetreatCommand = class("AllianceDuelRetreatCommand", LuaCommandBase)
function AllianceDuelRetreatCommand:create(pointIndex)
    local ret = AllianceDuelRetreatCommand.new()
    ret:initWithName(AllianceDuelCMD.retreat)
    ret:putParam("seed", CCInteger:create(AllianceDuelController.getInstance().mapSeed))
    self.pointIndex = pointIndex
    return ret
end

function AllianceDuelRetreatCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelRetreatCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    AllianceDuelController.getInstance():postMsgRefreshPoint("retreat", self.pointIndex)

    return true
end
---------------------------------------------------------

---------------------------8.遣返----------------------------
local AllianceDuelRemoveCommand = class("AllianceDuelRemoveCommand", LuaCommandBase)
function AllianceDuelRemoveCommand:create(pointIndex)
    local ret = AllianceDuelRemoveCommand.new()
    ret:initWithName(AllianceDuelCMD.remove)
    ret:putParam("pointIndex", CCInteger:create(pointIndex))
    ret:putParam("seed", CCInteger:create(AllianceDuelController.getInstance().mapSeed))
    self.pointIndex = pointIndex
    return ret
end

function AllianceDuelRemoveCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelRemoveCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    AllianceDuelController.getInstance():postMsgRefreshPoint("remove", self.pointIndex)
    return true
end
---------------------------------------------------------

-------------------------9.查看封赏--------------------------------------
local AllianceDuelViewAwardCommand = class("AllianceDuelViewAwardCommand", LuaCommandBase)
function AllianceDuelViewAwardCommand:create(teamUUID)
    local ret = AllianceDuelViewAwardCommand.new()
    ret:initWithName(AllianceDuelCMD.viewAward)
    ret:putParam("teamUUID", CCString:create(teamUUID))
    return ret
end

function AllianceDuelViewAwardCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelViewAwardCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceDuelViewAwardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------10.得分列表-----------------------------
local AllianceDuelScoreCommand = class("AllianceDuelScoreCommand", LuaCommandBase)
function AllianceDuelScoreCommand:create()
    local ret = AllianceDuelScoreCommand.new()
    ret:initWithName(AllianceDuelCMD.score)
    return ret
end

function AllianceDuelScoreCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelScoreCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelScoreCommand", params)
    return true
end
-----------------------------------------------------------------

---------------------11.奖赏-------------------------------------
local AllianceDuelAwardCommand = class("AllianceDuelAwardCommand", LuaCommandBase)
function AllianceDuelAwardCommand:create(params)
    local ret = AllianceDuelAwardCommand.new()
    ret:initWithName(AllianceDuelCMD.award)
    ret:putParam("rewardId", CCString:create(params.rewardId))
    ret:putParam("awardUid", CCString:create(params.awardUid))
    return ret
end

function AllianceDuelAwardCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelAwardCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceDuelAwardCommand", params)
    return true
end
-----------------------------------------------------------------

------------------------12.回放-------------------------------------
local AllianceDuelViewCommand = class("AllianceDuelViewCommand", LuaCommandBase)
function AllianceDuelViewCommand:create(params)
    local ret = AllianceDuelViewCommand.new()
    ret:initWithName(AllianceDuelCMD.view)
    ret:putParam("round", CCInteger:create(tonumber(params.round)))
    self.m_params = params
    return ret
end

function AllianceDuelViewCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelViewCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    AllianceDuelController.getInstance():parseViewDataBack(self.m_params, params)
    return true
end
-----------------------------------------------------------------

------------------------13.战报-------------------------------------
local AllianceDuelRecordCommand = class("AllianceDuelRecordCommand", LuaCommandBase)
function AllianceDuelRecordCommand:create(params)
    local ret = AllianceDuelRecordCommand.new()
    ret:initWithName(AllianceDuelCMD.record)
    ret:putParam("round", CCInteger:create(params))
    return ret
end

function AllianceDuelRecordCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelRecordCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceDuelRecordCommand", params)
    return true
end
-----------------------------------------------------------------

------------------------14.封赏列表-------------------------------------
local AllianceDuelAwardRecordCommand = class("AllianceDuelAwardRecordCommand", LuaCommandBase)
function AllianceDuelAwardRecordCommand:create()
    local ret = AllianceDuelAwardRecordCommand.new()
    ret:initWithName(AllianceDuelCMD.awardRecord)
    return ret
end

function AllianceDuelAwardRecordCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelAwardRecordCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceDuelAwardRecordCommand", params)
    return true
end
-----------------------------------------------------------------

------------------------15.查看战报数据-------------------------------------
local AllianceDuelReadMailCommand = class("AllianceDuelReadMailCommand", LuaCommandBase)
function AllianceDuelReadMailCommand:create(mailId)
    local ret = AllianceDuelReadMailCommand.new()
    ret:initWithName(AllianceDuelCMD.readMail)
    ret:putParam("mailId", CCString:create(mailId))
    return ret
end

function AllianceDuelReadMailCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelReadMailCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    openSpecialBattleReport(params, eBattleType.eBattleType_ALLIANCE_DUEL, 1)

    -- dump(tbl, "AllianceDuelReadMailCommandAllianceDuelReadMailCommand11", 10)
    -- dump(reporttbl, "AllianceDuelReadMailCommandAllianceDuelReadMailCommand", 10)
    return true
end
-----------------------------------------------------------------
    
---------------------------16.查看敌人布阵信息---------------------------
local AllianceDuelEnemyArrangeCommand = class("AllianceDuelEnemyArrangeCommand", LuaCommandBase)
function AllianceDuelEnemyArrangeCommand:create()
    local ret = AllianceDuelEnemyArrangeCommand.new()
    ret:initWithName(AllianceDuelCMD.enemyArrange)
    return ret
end

function AllianceDuelEnemyArrangeCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelEnemyArrangeCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelEnemyArrangeCommand", params)
    return true
end
---------------------------------------------------------

---------------------------17.查看敌人点信息---------------------------
local AllianceDuelEnemyPointCommand = class("AllianceDuelEnemyPointCommand", LuaCommandBase)
function AllianceDuelEnemyPointCommand:create(pointIndex)
    local ret = AllianceDuelEnemyPointCommand.new()
    ret:initWithName(AllianceDuelCMD.enemyPoint)
    ret:putParam("pointIndex", CCInteger:create(pointIndex))
    return ret
end

function AllianceDuelEnemyPointCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelEnemyPointCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelPointCommand", params)
    return true
end
---------------------------------------------------------

---------------------------18.查看三场战斗胜负信息---------------------------
local AllianceDuelBattleHistoryCommand = class("AllianceDuelBattleHistoryCommand", LuaCommandBase)
function AllianceDuelBattleHistoryCommand:create()
    local ret = AllianceDuelBattleHistoryCommand.new()
    ret:initWithName(AllianceDuelCMD.history)
    return ret
end

function AllianceDuelBattleHistoryCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelBattleHistoryCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelBattleHistoryCommand", params)
    return true
end
---------------------------------------------------------

---------------------------19.提前集结布局协议---------------------------
local AllianceDuelBattleMarchCommand = class("AllianceDuelBattleMarchCommand", LuaCommandBase)
function AllianceDuelBattleMarchCommand:create()
    local ret = AllianceDuelBattleMarchCommand.new()
    ret:initWithName(AllianceDuelCMD.march)
    return ret
end

function AllianceDuelBattleMarchCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelBattleMarchCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    AllianceDuelController.getInstance():parseMarchDataBack(params)
    return true
end
---------------------------------------------------------

---------------------------20.盟主换防协议---------------------------
local AllianceDuelExchangeTroopsCommand = class("AllianceDuelExchangeTroopsCommand", LuaCommandBase)
function AllianceDuelExchangeTroopsCommand:create(params)
    local ret = AllianceDuelExchangeTroopsCommand.new()
    ret:initWithName(AllianceDuelCMD.adjust)
    ret:putParam("fromIndex", CCInteger:create(params.fromIndex))
    ret:putParam("toIndex", CCInteger:create(params.toIndex))
    ret:putParam("seed", CCInteger:create(AllianceDuelController.getInstance().mapSeed))
    return ret
end

function AllianceDuelExchangeTroopsCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    Dprint("AllianceDuelExchangeTroopsCommand:handleReceive | parse tbl=", tbl)
    -- 换防结束
    local dict = CCDictionary:create()
	dict:setObject(CCString:create("0"), "isBegin")
    CCSafeNotificationCenter:postNotification("msgAllianceDuelExchangeTroops",dict)
    
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    LuaController:flyHint("", "", getLang("624065"))   --换防成功
    return true
end
---------------------------------------------------------

---------------------------21.联盟TV协议---------------------------
local AllianceDuelTVInfoCommand = class("AllianceDuelTVInfoCommand", LuaCommandBase)
function AllianceDuelTVInfoCommand:create()
    local ret = AllianceDuelTVInfoCommand.new()
    ret:initWithName(AllianceDuelCMD.tv)
    return ret
end

function AllianceDuelTVInfoCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    -- Dprint("AllianceDuelTVInfoCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelTVInfoCommand", params)
    return true
end
---------------------------------------------------------

---------------------------22.tv点赞协议---------------------------
local AllianceDuelThumbUpCommand = class("AllianceDuelThumbUpCommand", LuaCommandBase)
function AllianceDuelThumbUpCommand:create(params)
    local ret = AllianceDuelThumbUpCommand.new()
    ret:initWithName(AllianceDuelCMD.thumb)
    ret:putParam("leftAid", CCString:create(params.leftAid))
    ret:putParam("round", CCInteger:create(params.round))
    ret:putParam("period", CCInteger:create(params.period))
    ret.leftAid = params.leftAid
    return ret
end

function AllianceDuelThumbUpCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    -- Dprint("AllianceDuelThumbUpCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    AllianceDuelController.getInstance().thumbkey = self.leftAid
    AllianceDuelController.getInstance().thumbtime = WorldController:call("getInstance"):call("getTime")
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelThumbCommand", params)
    return true
end
---------------------------------------------------------

---------------------------23.查看联盟TV战报协议---------------------------
local AllianceDuelLookTVCommand = class("AllianceDuelLookTVCommand", LuaCommandBase)
function AllianceDuelLookTVCommand:create(params)
    local ret = AllianceDuelLookTVCommand.new()
    ret:initWithName(AllianceDuelCMD.look)
    ret:putParam("leftAid", CCString:create(params.leftAid))
    ret:putParam("round", CCInteger:create(params.round))
    ret:putParam("period", CCInteger:create(params.period))
    self.m_params = params
    return ret
end

function AllianceDuelLookTVCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    -- Dprint("AllianceDuelLookTVCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    -- CCSafeNotificationCenter:postNotification("MsgAllianceDuelLookTVCommand", params)
    AllianceDuelController.getInstance():parseLookDataBack(self.m_params, params)
    return true
end
---------------------------------------------------------

---------------------------24.联盟TV top协议---------------------------
local AllianceDuelTVTopCommand = class("AllianceDuelTVTopCommand", LuaCommandBase)
function AllianceDuelTVTopCommand:create(params)
    local ret = AllianceDuelTVTopCommand.new()
    ret:initWithName(AllianceDuelCMD.top)
    ret:putParam("period", CCInteger:create(params.period))
    return ret
end

function AllianceDuelTVTopCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    -- Dprint("AllianceDuelTVTopCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("AllianceDuelRemoveWait")
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelTVTopCommand", params)
    return true
end
---------------------------------------------------------

-----------------------------------------------------------------
function AllianceDuelController.getInstance()
    if not _AllianceDuelController_ then
        _AllianceDuelController_ = AllianceDuelController.new()
    end
    return _AllianceDuelController_
end

function AllianceDuelController:ctor()
    self.m_battlePeriod = {
        preMarch = 0,
        prepare = 1,
        simulate = 2,
        fight = 3, 
        calc = 4,
        playBack = 5,
    }
    self.m_occupyIndex = -1 -- -1:自己未占领，0-15:自己占领的id
    self.m_castlePoints = {} -- 要塞点
    self.m_cityPoints = {} -- 城堡点
    self.m_linePoints = {} -- 行军经过的点
    self.m_curRound = 0 -- 当前第几轮战斗
    self.m_curPeriod = "uf_sleep" -- 当前阶段
    self.m_curTvPeriod = 1 -- 荣誉期
    self.period = 0 -- 当前top期
    self.thumbkey = "" -- 被点赞的leftAid
    self.thumbtime = 0 -- 点赞时间
    self.mapSeed = 0 -- 地图种子
end

function AllianceDuelController:purge()
    self.m_occupyIndex = -1 
    self.m_castlePoints = {}
    self.m_cityPoints = {}
    self.m_linePoints = {}
end

-- 获取个人奖励数据
function AllianceDuelController:getPersonalRewardTable()
    local rewardData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("unifight_person_reward")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = v
            table.insert( rewardData, #rewardData + 1, oneData )
        end
    end
    table.sort( rewardData, function(a, b) return tonumber(a.id) < tonumber(b.id) end )
    return rewardData
end

-- 获取积分奖励rewardId
function AllianceDuelController:getPersonalPointRewardId(point)
    local rewardId = ""
    local rewardData = self:getPersonalRewardTable()
    for i=1, #rewardData do
        if point < tonumber(rewardData[1].score) then
            rewardId = ""
        elseif point >= tonumber(rewardData[#rewardData].score) then
            rewardId = rewardData[#rewardData].rewardId
        else
            if point >= tonumber(rewardData[i].score) and point < tonumber(rewardData[i+1].score) then
                rewardId = rewardData[i].rewardId
            end
        end
    end
    
    return rewardId
end

function AllianceDuelController:getGiftNameById(id)
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "unifight_award_reward", id, "name")
    return name
end

function AllianceDuelController:getMsgStr(cmdType)
    return AllianceDuelCMD[cmdType]
end

-- 请求命令
function AllianceDuelController:requestData(type, params)
    local reqCmd = nil
    if type == AllianceDuelCMD.info then 
        reqCmd = AllianceDuelInfoCommand:create(params)
    elseif type == AllianceDuelCMD.apply then
        reqCmd = AllianceDuelApplyCommand:create()
    elseif type == AllianceDuelCMD.notify then
        reqCmd = AllianceDuelNotifyCommand:create()
    elseif type == AllianceDuelCMD.point then
        reqCmd = AllianceDuelPointCommand:create(params.pointIndex)
    elseif type == AllianceDuelCMD.occupy then
        reqCmd = AllianceDuelOccupyCommand:create(params)
    elseif type == AllianceDuelCMD.move then
        reqCmd = AllianceDuelMoveCommand:create(params.pointIndex)
    elseif type == AllianceDuelCMD.retreat then
        reqCmd = AllianceDuelRetreatCommand:create(params.pointIndex)
    elseif type == AllianceDuelCMD.remove then
        reqCmd = AllianceDuelRemoveCommand:create(params.pointIndex)
    elseif type == AllianceDuelCMD.viewAward then
        reqCmd = AllianceDuelViewAwardCommand:create()
    elseif type == AllianceDuelCMD.score then
        reqCmd = AllianceDuelScoreCommand:create()
    elseif type == AllianceDuelCMD.award then
        reqCmd = AllianceDuelAwardCommand:create(params)
    elseif type == AllianceDuelCMD.view then
        reqCmd = AllianceDuelViewCommand:create(params)
    elseif type == AllianceDuelCMD.record then
        reqCmd = AllianceDuelRecordCommand:create(params)
    elseif type == AllianceDuelCMD.awardRecord then
        reqCmd = AllianceDuelAwardRecordCommand:create()
    elseif type == AllianceDuelCMD.readMail then
        reqCmd = AllianceDuelReadMailCommand:create(params)
    elseif type == AllianceDuelCMD.enemyArrange then
        reqCmd = AllianceDuelEnemyArrangeCommand:create()
    elseif type == AllianceDuelCMD.enemyPoint then
        reqCmd = AllianceDuelEnemyPointCommand:create(params.pointIndex)
    elseif type == AllianceDuelCMD.history then
        reqCmd = AllianceDuelBattleHistoryCommand:create()
    elseif type == AllianceDuelCMD.march then
        reqCmd = AllianceDuelBattleMarchCommand:create()
    elseif type == AllianceDuelCMD.adjust then
        reqCmd = AllianceDuelExchangeTroopsCommand:create(params)
    elseif type == AllianceDuelCMD.tv then
        reqCmd = AllianceDuelTVInfoCommand:create()
    elseif type == AllianceDuelCMD.thumb then
        reqCmd = AllianceDuelThumbUpCommand:create(params)
    elseif type == AllianceDuelCMD.look then
        reqCmd = AllianceDuelLookTVCommand:create(params)
    elseif type == AllianceDuelCMD.top then
        reqCmd = AllianceDuelTVTopCommand:create(params)
    else

    end
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AllianceDuelController:isAllianceLeader() 
    local isAllianceLeader = false
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo and playerInfo:call("isInAlliance") then
        local allianceInfo = playerInfo:getProperty("allianceInfo")
        if allianceInfo then
            local rank = allianceInfo:getProperty("rank")
            if rank == 5 then -- r5是联盟盟主
                isAllianceLeader = true
            end
        end
    end
    return isAllianceLeader
end

function AllianceDuelController:setOccupyIndex(pointIndex)
    self.m_occupyIndex = pointIndex
end

function AllianceDuelController:getOccupyIndex()
    return self.m_occupyIndex
end

function AllianceDuelController:postMsgRefreshPoint(opType, pointIndex)
    local dictInfo = CCDictionary:create()
    dictInfo:setObject(CCInteger:create(pointIndex), "pointIndex")
    dictInfo:setObject(CCString:create(opType), "opType")
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelRefreshPoint", dictInfo)
end

-- 请求info命令
function AllianceDuelController:requestInfoData(type) 
    local reqInfoCmd = AllianceDuelInfoCommand:create(type)
    reqInfoCmd:send()
end

-- 解析数据
function AllianceDuelController:parseInfoDataBack(type, params) 
    local tbl = dictToLuaTable(params)
    dump(tbl, "AllianceDuelController:parseInfoDataBack-" .. type)
    local viewTbl = {
		uff_march = {view = "game.AllianceDuel.AllianceDuelBattleFieldView", battlePeriod = 1}, -- 战场布局期
		uff_simulate = {view = "game.AllianceDuel.AllianceDuelBattleFieldView", battlePeriod = 2},  -- 战争准备期
		uff_fight = {view = "game.AllianceDuel.AllianceDuelBattleFieldView", battlePeriod = 3}, -- 战争期
		uf_award = {view = "game.AllianceDuel.AllianceDuelBattleResultView", battlePeriod = 4}, -- 结算期
	}
	self.mapSeed = tonumber(tbl.seed) or 0
    if type == 1 then -- 打开界面 
        self.m_curPeriod = tbl.phase
        self.period = tonumber(tbl.peroid) or 0
        self.thumbkey = tbl.thumbkey
        self.thumbtime = tonumber(tbl.thumbtime) or 0
        self.m_curTvPeriod = self:updateTVPeriod()
        if tbl.phase == "uf_sleep" 
            or tbl.phase == "uf_prepare" 
            or tbl.phase == "uf_match" 
            or tbl.phase == "uf_wait" then
            local view = Drequire("game.AllianceDuel.AllianceDuelMainView"):create(params)
            PopupViewController:addPopupInView(view)
        elseif tbl.phase == "uff_march" 
                or tbl.phase == "uff_simulate" 
                or tbl.phase == "uff_fight" 
                or tbl.phase == "uf_award"then

            self.m_curRound = tonumber(tbl.round) or 0
            if tbl.apply == "0" then -- 未报名的默认进入休息期
                tbl.phase = "uf_sleep"
                local view = Drequire("game.AllianceDuel.AllianceDuelMainView"):create(params)
                PopupViewController:addPopupInView(view)
            else
                tbl.battlePeriod = viewTbl[tbl.phase].battlePeriod
                if tbl.phase == "uff_fight" then -- 战斗期由于服务器觉得数据太多，单独请求一次view协议
                    local params = {
                        period = viewTbl[tbl.phase].battlePeriod,
                        start = tbl.start ,
                        duration = tbl.duration,
                        phase = tbl.phase,
                        info = tbl.info,
                        myScore = tbl.myScore or 0,
                        sumScore = tbl.sumScore or 0,
                        round = self.m_curRound,
                    }
                    self:requestData(AllianceDuelCMD.view, params)
                else
                    local view = Drequire(viewTbl[tbl.phase].view):create(tbl)
                    PopupViewController:addPopupInView(view)
                end
            end
        end
    elseif type == 2 then -- 左下角打开联盟TV功能
        self.m_curPeriod = tbl.phase
        self.m_curRound = tonumber(tbl.round) or 0
        self.period = tonumber(tbl.peroid) or 0
        self.m_curTvPeriod = self:updateTVPeriod()
        local view = Drequire("game.AllianceDuel.AllianceDuelTVView"):create()
	    PopupViewController:addPopupInView(view)
    else -- 刷新数据
        CCSafeNotificationCenter:postNotification("MsgAllianceDuelInfoCommand", params)
    end
end

function AllianceDuelController:parseViewDataBack(selfParams, params) 
    local tbl = dictToLuaTable(params)
    tbl.battlePeriod = selfParams.period
    tbl.start = selfParams.start
    tbl.duration = selfParams.duration
    dump(tbl, "AllianceDuelController:parseViewDataBack-", 10)
    if self:isBattleFinish(tbl) and tbl.battlePeriod == self.m_battlePeriod.fight then -- 战斗阶段进行判断, 回放避开这个问题
        tbl.info = selfParams.info
        tbl.myScore = selfParams.myScore
        tbl.sumScore = selfParams.sumScore
        local view = Drequire("game.AllianceDuel.AllianceDuelBattleResultView"):create(tbl)
        PopupViewController:addPopupInView(view)
    else
        tbl.phase = selfParams.phase
        local view = Drequire("game.AllianceDuel.AllianceDuelBattleFieldView"):create(tbl)
        PopupViewController:addPopupInView(view)
    end
end

function AllianceDuelController:isBattleFinish(tbl) 
    local startTime = tbl.start or 0
    local isFinish = true
    if tbl.event and tbl.event ~= "" then
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        local passTime = now - tonumber(startTime)/1000
        local eventTbl = utils.jsonDecode(tbl.event) or {}
        
        for i=1, #eventTbl do
            local v = eventTbl[i]
            if v.st and v.st/1000 > passTime then
                isFinish = false
            end
        end
    end
    
    return isFinish
end

-- 解析提前集结布阵信息
function AllianceDuelController:parseMarchDataBack(params)
    local tbl = dictToLuaTable(params)
    dump(tbl, "parseMarchDataBack", 10)
    tbl.battlePeriod = self.m_battlePeriod.preMarch
    local view = Drequire("game.AllianceDuel.AllianceDuelBattleFieldView"):create(tbl)
    PopupViewController:addPopupInView(view)
end

-- 攻击衰减百分比
function AllianceDuelController:getAttackAttenuation()
    local k9 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_duel_att", "k9")) or 20
    return k9
end

function AllianceDuelController:getBattleConfigTime() 
    local k5 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_duel_att", "k5")) or 12
    local k6 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_duel_att", "k6")) or 8
    return k5,k6
end

function AllianceDuelController:getSpeedConfigArr() 
    local k7 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_duel_att", "k7")
    if k7 == "" then
        k7 = "1;2;4;8;16;32"
    end 
    local speedArr = string.split(k7, ";")
    return speedArr
end

-- 联盟条件人数配置
function AllianceDuelController:getAllianceMemberConfig()
    local k11 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_duel_att", "k11")) or 0
    local k12 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_duel_att", "k12")) or 0
    return k11,k12
end

-- 侦查倒计时
function AllianceDuelController:getDetectiveCd()
    local k10 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_duel_att", "k10")) or 30
    return k10
end

-- 获取封赏描述
function AllianceDuelController:getWinTimesAwardDes(winTimes)
    local des_tbl1 = {"624033", "624032", "624031", "624030"}
    local des_tbl2 = {"624038", "624037", "624036", "624035"}
    winTimes = math.min(3, winTimes)
    winTimes = math.max(0, winTimes)
    return des_tbl1[winTimes+1], des_tbl2[winTimes+1]
end

-- 获取每场战斗胜负描述
function AllianceDuelController:getPerBattleResultDes(battleTimes, result)
    -- result 0:失败，1:胜利
    local des_tbl1 = {"624040", "624041", "624042"}
    local des_tbl2 = {"624044", "624043"}
    battleTimes = math.min(3, battleTimes)
    battleTimes = math.max(1, battleTimes)
    result = math.min(1, result)
    result = math.max(0, result)
    local des = getLang(des_tbl1[battleTimes], getLang(des_tbl2[result+1]))
    return des
end

-- 获取战斗三个阶段的描述
function AllianceDuelController:getFightPeriodDes(period)
    local round = math.min(3,self.m_curRound)
    round = math.max(1,round)
    local roundTxt = {
        uff_march = {"624009", "624012", "624015"},
        uff_simulate = {"624010", "624013", "624016"},
        uff_fight = {"624011", "624014", "624017"},
    }
    local des = roundTxt[period][round]
    return des
end

-- 获取三场战斗的数据
function AllianceDuelController:getAllBattleResultData(info, st)
    local leftName = "COK_ROBBOT"
    local rightName = "COK_ROBBOT"
    local leftIcon = ""
    local rightIcon = ""
    if info.m_aInfo and info.m_aInfo ~= "" then
        local data = utils.jsonDecode(info.m_aInfo)
        leftName = data.name
        leftIcon = data.icon
    end
    if info.o_aInfo and info.o_aInfo ~= "" then
        local data = utils.jsonDecode(info.o_aInfo)
        rightName = data.name
        rightIcon = data.icon
    end

    local sourceData = {
        {lnum = 0,rnum = 1,dialog = "",max = 1, leftName = leftName, rightName = rightName, 
        leftIcon = leftIcon, rightIcon = rightIcon, st = st, round = -1}, -- 第一场
        {lnum = 0,rnum = 1,dialog = "",max = 1, leftName = leftName, rightName = rightName, 
        leftIcon = leftIcon, rightIcon = rightIcon, st = st, round = -1}, -- 第二场
        {lnum = 0,rnum = 1,dialog = "",max = 1, leftName = leftName, rightName = rightName, 
        leftIcon = leftIcon, rightIcon = rightIcon, st = st, round = -1}, -- 第三场
    }
    
    if info.list then
        for i=1, #info.list do
            local l_o = info.list[i]
            local round = tonumber(l_o.round)
            sourceData[round].round = round
            if l_o.curWin == info.m_aid then
                sourceData[round].lnum = 1
                sourceData[round].rnum = 0
            end
        end
    end
    local winTimes = 0 
    for i=1, #sourceData do
        local v = sourceData[i]
        v.dialog = self:getPerBattleResultDes(i, v.lnum)
        if v.lnum == 1 then 
            winTimes = winTimes + 1
        end
    end
    return sourceData, winTimes
end

function AllianceDuelController:parsePushUnifightData(params) 
    local data = dictToLuaTable(params)
    self.mapSeed = tonumber(data.seed) or 0
    -- dump(data, "AllianceDuelController:parsePushUnifightData", 10)
    CCSafeNotificationCenter:postNotification("MsgAllianceDuelPushRefreshPoint", params)
end

-- 获取点的坐标
function AllianceDuelController:getPointPos()
    self.m_castlePoints = {{},{},{}}
    self.m_cityPoints = {}
    self.m_linePoints = {{},{},{}}

    local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_duel_coordinate")
    if xmlData then
        local all_data = {}
        for k, v in pairs(xmlData) do
            table.insert(all_data, #all_data+1, v)
        end
        table.sort( all_data, function(a, b) return tonumber(a.id) < tonumber(b.id) end )
        for i=1, #all_data do
            v = all_data[i]
            local cs_data = {tonumber(v.x), tonumber(v.y)}
            if v.type == "1" and v.way == "1" then -- 城堡点
                table.insert(self.m_cityPoints, #self.m_cityPoints+1, cs_data)
            elseif v.type == "2" then -- 要塞点
                if v.way == "1" then
                    table.insert(self.m_castlePoints[1], #self.m_castlePoints[1]+1, cs_data)
                elseif v.way == "2" then
                    table.insert(self.m_castlePoints[2], #self.m_castlePoints[2]+1, cs_data)
                else
                    table.insert(self.m_castlePoints[3], #self.m_castlePoints[3]+1, cs_data)
                end
            end

            -- 行军经过点 三路
            local line_data = v
            line_data.pos = cc.p(tonumber(v.x), tonumber(v.y))
            if line_data.way == "1" then
                table.insert(self.m_linePoints[1], #self.m_linePoints[1]+1, line_data)
            elseif line_data.way == "2" then
                table.insert(self.m_linePoints[2], #self.m_linePoints[2]+1, line_data)
            else
                table.insert(self.m_linePoints[3], #self.m_linePoints[3]+1, line_data)
            end
        end
    end
end

-- 倒计时到了关闭界面重开界面
function AllianceDuelController:closeViewAndOpenNew(node, timeLeft)
    if timeLeft < -1000 and timeLeft > -4000 then 
        self:requestInfoData(1)
        node:onPopupReturnClick()
    end
end

-- 5.13之后 都用步兵方阵
function AllianceDuelController:useNewTroopsAni()
    return true
end

-- 划分联盟tv荣誉期和投票期
function AllianceDuelController:updateTVPeriod()
    local tv_priod = 1 -- 荣誉期
    local p_arr_1 = {"uf_sleep", "uf_prepare", "uf_match", "uff_march", "uff_simulate", "uff_fight"}
    local p_arr_2 = {"uf_award", "uf_wait"}
    for i=1, #p_arr_1 do
        if p_arr_1[i] == self.m_curPeriod then
            return tv_priod
        end
    end

    for i=1, #p_arr_2 do
        if p_arr_2[i] == self.m_curPeriod then
            tv_priod = 2 -- 投票期
            return tv_priod
        end
    end
end

function AllianceDuelController:parseLookDataBack(selfParams, params) 
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "AllianceDuelController:parseLookDataBack-", 10)
    tbl.battlePeriod = self.m_battlePeriod.playBack
    tbl.start = -1
    tbl.duration = 0
    tbl.phase = "uf_sleep"
    tbl.tvPeriod = 1
    tbl.m_aInfo= tbl.lInfo
    tbl.o_aInfo= tbl.rInfo
    local lInfotbl = utils.jsonDecode(tbl.lInfo)
    local rInfotbl = utils.jsonDecode(tbl.rInfo)
    tbl.m_sid= lInfotbl.sid or 1
    tbl.o_sid= rInfotbl.sid or 1
    local view = Drequire("game.AllianceDuel.AllianceDuelBattleFieldView"):create(tbl)
    PopupViewController:addPopupInView(view)
end

function AllianceDuelController:hasThumbReport(leftAid) 
    local isThumb = false
    if self:isThumbToday() and leftAid == self.thumbkey then
        isThumb = true
    end
    return isThumb
end

function AllianceDuelController:isThumbToday() 
    local thumb = false
    if self.thumbtime ~= 0 then
        local ymdThumb = CCCommonUtilsForLua:call("timeStampToYMD", self.thumbtime/1000)
        local now = WorldController:call("getInstance"):call("getTime")
        local ymdNow = CCCommonUtilsForLua:call("timeStampToYMD", now/1000)
        if ymdThumb == ymdNow then
            thumb = true
        end
    end
    return thumb
end

return AllianceDuelController
