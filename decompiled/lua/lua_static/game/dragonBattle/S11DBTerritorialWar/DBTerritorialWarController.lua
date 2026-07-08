--[[********************************************************************************************
 * territorialWar.enter -- 进入战场 网络协议                                                      *
 *                                                                                             *
 *=============================================================================================]]

local DBTerritorialWar_ENTER_COMMAND = "territorialWar.enter"
local DBTerritorialWarEnterCommand = class("DBTerritorialWarEnterCommand", LuaCommandBase)

function DBTerritorialWarEnterCommand.create()
    CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_WAIT_ENTER_BATTLE_SCENE")
    local ret = DBTerritorialWarEnterCommand.new()
    ret:initWithName(DBTerritorialWar_ENTER_COMMAND)
    return ret
end

function DBTerritorialWarEnterCommand:handleReceive(dict)
	MyPrint("DBTerritorialWarEnterCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= DBTerritorialWar_ENTER_COMMAND then
    	MyPrint("DBTerritorialWarEnterCommand cmdname is nil")
        CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("DBTerritorialWarEnterCommand params is nil")
        CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    -- MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"DBTerritorialWarEnterCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if tbl.errorCode == "52525428" then 
            LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.cdTime))
        else
            LuaController:flyHint("", "", getLang(tbl.errorCode))
        end
        CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
        return true
    end

    if tbl.notReady and tbl.notReady == "1" then 
        CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
        LuaController:flyHint("", "", getLang("52525489")) --52525489=战场准备中，请稍候几分钟进入。
        return true
    end
    
    SceneController:call("setChangeSceneType", BattleChangeType.OtherServer)
    GameController:call("crossServerHandler", params, true)
    return true
end

--[[********************************************************************************************
 * territorialWar.exit -- 离开战场 网络协议                                                       *
 *                                                                                             *
 *=============================================================================================]]
local DBTerritorialWar_LEAVE_COMMAND = "territorialWar.exit"
local DBTerritorialWarLeaveCommand = class("DBTerritorialWarLeaveCommand", LuaCommandBase)

function DBTerritorialWarLeaveCommand.create()
    local ret = DBTerritorialWarLeaveCommand.new()
    ret:initWithName(DBTerritorialWar_LEAVE_COMMAND)
    return ret
end

function DBTerritorialWarLeaveCommand:handleReceive(dict)
    MyPrint("DBTerritorialWarLeaveCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= DBTerritorialWar_LEAVE_COMMAND then
        MyPrint("DBTerritorialWarLeaveCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("DBTerritorialWarLeaveCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"DBTerritorialWarLeaveCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)
    return true
end

--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            主控制器                                          *
 *                                            单例模式                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

DBTerritorialWarController = class("DBTerritorialWarController")
_Instance = nil
local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")

DBTerritorialWarController.CampType = {-- -1中立, 0红, 1蓝 
    NONE = "-1",        --没有选择任何阵营
    RED  = "0",         --阵营红 
    BLUE = "1",         --阵营蓝 
}

function DBTerritorialWarController.getInstance()
    if  nil == _Instance then 
        _Instance = DBTerritorialWarController.new()
    end
    return _Instance
end

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:ctor()
    self.model          = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarModel").new()
    self.cmd            = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCmd").create()
    self.carrCtl        = DBTerritorialWarCarriageController.getInstance()
    self.logCtl         = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarBattleLogController").new()
    self.m_noticeCenter = require('game.formationTrain.utils.NotifierCenter').creat('DBTerritorialWarController')

    self.buildList = {}
    self.buildPointIdMap = {}
    self.teamInfo = {}
    self.reqCarriageFlag = -1
end

 --[[********************************************************************************************
 * isSignUp -- 联盟是否报名                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:isSignUp()
    return self.model.isSignUp
end

 --[[********************************************************************************************
 * isMiss -- 联盟此次报名后，匹配阶段是否轮空                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:isMiss()
    return self.model.isMiss
end

 --[[********************************************************************************************
 * getNoticeCenter -- 消息中心                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getNoticeCenter()
    return self.m_noticeCenter
end

 --[[********************************************************************************************
 * getWarState -- 获取当前战争活动状态                                                            *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        0 空闲阶段                                                                            *
 *        1 报名阶段                                                                            *
 *        2 匹配阶段                                                                            *
 *        3 战斗阶段                                                                            *
 *        4 发奖阶段                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getWarState()
    return self.model.state
end

 --[[********************************************************************************************
 * getMenuCurState -- 获取当前活动入口状态                                                        *
 *                    入口位于【战场与活动】界面，服务器会下发 当前阶段结束时间 和 下个阶段结束时间         *
 *                    如果次数恰巧当前阶段结束，并且未请求新数据，则本地对状态做 +1 操作，流转到下个阶段    *
 *                    避免在 当前阶段 结束时，状态错误的问题                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getMenuCurState()
    if self.model.curEndTime==nil then 
        return self.model.state
    end

    if self.model.curEndTime <= getWorldTime() then 
        if self.model.state == 4 then 
            return 0
        else
            return self.model.state + 1
        end
    else
        return self.model.state
    end
end

--[[********************************************************************************************
* canGotoBattleGround -- 是否可以进入战场                                                        *
*                        判断当前时间 是否位于 玩家联盟报名场次的 时间范围内                          *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarController:canGotoBattleGround()
    local now = getTimeStamp()
    return self.model.fightStartTime <= now and now < self.model.fightEndTime
end

--[[********************************************************************************************
* getSignUped -- 获取当前报名的状态                                                              *
*                                                                                             *
* RETURN:                                                                                     *
*       0 未报名                                                                               *
*       1 已报名                                                                               *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarController:getSignUped()
    return self.model.signGroup ~= -1
end

--[[********************************************************************************************
* IsAllianceManager -- 是否盟主                                                                 *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarController:IsAllianceManager()
    local playerInfo   = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
	local rankLevel    = allianceInfo:getProperty("rank")

    return rankLevel == 5
end

--[[********************************************************************************************
* canSignUpWar -- 能否报名活动                                                                  *
*                 调用此接口后，应根据返回值做不同的操作，如：提示不同                                 *
*                                                                                             *
* RETURN:                                                                                     *
*       0 -- 可报名                                                                            *
*       1 -- 先加入联盟或者创建联盟                                                               *
*       2 -- 针对r4，仅领主可报名                                                                *
*       3 -- 针对普通联盟成员，仅盟主和r4可报名                                                    *
*       4 -- 针对普通联盟成员，仅盟主可报名                                                        *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarController:canSignUpWar()
    --是否有联盟
    if GlobalData:call("getPlayerInfo"):call("isInAlliance") == false then 
        return 1
    end

     -- 当前玩家能否是盟主
    if self:IsAllianceManager() then 
        return 0
    end

    --self.model.setStatu 表示r4是否有权限
    --r4以上玩家可进入
    local allianceInfo = GlobalData:call("getPlayerInfo"):getProperty("allianceInfo")
	local memberRank   = allianceInfo:getProperty("rank")

    if memberRank >= 4 then 
        if self.model.setStatu then 
            return 0
        else
            return 2
        end
    else
        if self.model.setStatu then 
            return 3
        else
            return 4
        end
    end
end

 --[[********************************************************************************************
 * getSignUpData -- 获取报名信息                                                                  *
 *                  包含可报名的时间，已选的项目，还有选择的玩家Nickname                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getSignUpData()
    return self.model:getSignUpData()
end

 --[[********************************************************************************************
 * getCurStateEndTime -- 获取当前阶段结束时间戳                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getCurStateEndTime()
    return self.model:getCurStateEndTime()
end

 --[[********************************************************************************************
 * getWaitForSignUpTime -- 获取当前阶段结束时间戳                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getWaitForSignUpTime()
    return self.model.endTime
end

 --[[********************************************************************************************
 * getWaitForBattleTime -- 获取当前阶段结束时间戳                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getWaitForBattleTime()
    return self.model.endTime
end

 --[[********************************************************************************************
 * getRewardData -- 获取奖励数据                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getRewardData()
    return self.model:getRewardData()
end

 --[[********************************************************************************************
 * getR4Flag -- 获取r4是否可报名状态值                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getR4Flag()
    return self.model.setStatu
end

 --[[********************************************************************************************
 * updateDataFromNet -- 更新网络数据                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:updateDataFromNet(data)
    self.model:updateDataFromNet(data)
    if self.updateDataCallback ~= nil then 
        self.updateDataCallback()
        self.updateDataCallback = nil 
    end
end

 --[[********************************************************************************************
 * updateR4Select -- 更新r4可报名数据                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:updateR4Select(data)
    self.model.setStatu = data.setStatu == "1"
    CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_R4_CHANGE")
end

 --[[********************************************************************************************
 * updateSignUpRet -- 更新报名数据                                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:updateSignUpRet(data)
    if data.signRet == "1" then 
        self.model:updateSignUpData(tonumber(data.signGroup), data.name)
        CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED")
        return
    end

    if data.signRet == "2" then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525369")) --52525369=当前非报名时间
        return
    end
    
    if data.signRet == "3" then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525360"))--52525360=该时段报名联盟数已满，请尝试其他时段
        return
    end
end

 --[[********************************************************************************************
 * setWillSelectChangeToTimeId -- 更新当前选中的报名时间阶段                                        *
 *                                此函数不会真实改变联盟报名时间段，只是针对选择进行一个缓存             *
 *                                并发送消息，用于视图刷新，可读取 willSelectChangeToTimeId 获取值    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:setWillSelectChangeToTimeId(id)
    self.willSelectChangeToTimeId = id
	CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEING")
end

-- 检查拉取马车信息
function DBTerritorialWarController:checkAndUpdateDragonBattleTerrItorial(sceneId, isInit)
    if not isCrossServerNow() then return end
    if self:isInTerritorialServer() and (isInit or (sceneId~=self.reqCarriageFlag and sceneId == SCENE_ID_WORLD)) then
        self:getCarriageInfo()
        if not GlobalData:call("shared"):getProperty("obing") then
            self:getMiniMapInfo()
        end
    end
    self.reqCarriageFlag = sceneId
end

 --[[********************************************************************************************
 * enter -- enter生命周期                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:enter()
    local DBTerritorialWarEnterCommand = DBTerritorialWarEnterCommand.create()
    DBTerritorialWarEnterCommand:send()
end

 --[[********************************************************************************************
 * leave -- 离开战场                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:leave()
    self:hideLogView()
    local DBTerritorialWarLeaveCommand = DBTerritorialWarLeaveCommand.create()
    DBTerritorialWarLeaveCommand:send()
end

 --[[********************************************************************************************
 * openScoreInfoWindow -- 打开 勇士积分 排行榜 界面                                                *
 *                        先请求数据，得到数据后弹出界面                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openScoreInfoWindow()
    self.cmd:reqScoreInfo()
end

 --[[********************************************************************************************
 * onOpenScoreInfoWindowNetData -- 传入网络数据，弹出 勇士积分 排行榜 界面                            *
 *                                得到数据后，调用此函数， 弹出界面                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:onOpenScoreInfoWindowNetData(tbl)
    if tbl.scoreInfo then 
        local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.score.DBTerritorialWarScoreView"):create(tbl.scoreInfo)
        PopupViewController:addPopupInView(view)
    end
end

 --[[********************************************************************************************
 * isInTerritorialServer -- 当前是否在领土战服                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:isInTerritorialServer()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    return serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR_TEST or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR_TEST
end

 --[[********************************************************************************************
 * isInTerritorialServer -- 当前是否在领土战服和巨龙服                                                  *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarController:isInTerritorialAndDragonBattleServer()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    return serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
        or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR_TEST 
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR 
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR_TEST
        or serverType == ServerType.SERVER_DRAGON_BATTLE
        or serverType == ServerType.SERVER_DRAGON_BATTLE_TEST
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF
        or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TEST
end

 --[[********************************************************************************************
 * getSelfCampId -- 获得当前玩家 的阵营id                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getSelfCampId()
    return GlobalData:call("shared"):getProperty("campType")
    -- return GlobalData:call("shared"):getProperty("tw_our_campId")
end

 --[[********************************************************************************************
 * createUIIcon -- 创建 [左下]勇士积分图标                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:createUIIcon()
    if self:isInTerritorialServer() then
        UiCompoentControoller.getIconEvent():emit(
            {icon_cfg = {iconName = "game.NightArena.NA_BuffIcon", iconType = 5}, eventType = "create"}
        )
    end
end

 --[[********************************************************************************************
 * openCrystaInfoPanel -- 打开 水晶基地 详情面板                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openCrystaInfoPanel(data)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCrystalBaseView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openCastleInfoPanel -- 打开 古堡 详情界面                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openCastleInfoPanel(data)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCastleView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openWellInfoPanel -- 打开 水井 详情界面                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openWellInfoPanel(data)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarWellView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openDesertHandInfoPanel -- 打开 沙漠之手 详情界面                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openDesertHandInfoPanel(data)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarDesertHandView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[***************************************************** **************************************
 * openKnightStatuaryInfoPanel -- 打开 骑士雕像 详情界面                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openKnightStatuaryInfoPanel(data)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarKnightStatuaryView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openWarriorStatuaryInfoPanel -- 打开 勇士雕像 详情界面                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openWarriorStatuaryInfoPanel(data)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarWarriorStatuaryView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openTimeEyeInfoPanel -- 打开 时光之眼 详情界面                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openTimeEyeInfoPanel(data, cityIndex, cityInfoServerId)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarTimeEyeView"):create(data, cityIndex, cityInfoServerId)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openTimeEyeInfoPanel -- 打开 马车 详情界面                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:openCarriageInfoPanel(data, carriageInfo)
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCarriageView"):create(data, carriageInfo)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * getCarriageInfo -- 拉取马车数据                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getCarriageInfo()
    self.cmd:reqCarriageInfo()
end

 --[[********************************************************************************************
 * getMiniMapInfo -- 拉取小地图数据                                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getMiniMapInfo()
    self.cmd:reqMiniMapInfo()
end

 --[[********************************************************************************************
 * updateMiniMapInfo -- 更新                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:updateMiniMapInfo(data)
    self:parseDataMiniMap(data)
    CCSafeNotificationCenter:postNotification("updateDBTerritorialWarMiniMapData", data)
end

function DBTerritorialWarController:parseDataMiniMap(data)
    self.miniMapInfo = data
    -- dump(data, "parseDataMiniMap tbl")
    for _, b in pairs(data.buildingInfo) do
        local buildingId = b.buildingId
        if not self.buildList[buildingId] then
            self.buildList[buildingId] = {}
        end
        self.buildList[buildingId] = b
        self.buildPointIdMap[b.pointId] = buildingId
    end
    for k, team in pairs(data.teamInfo) do
        local teamKey = "team"..team.campId
        self.teamInfo[teamKey] = team
        local teamScoreInfo = team.teamScoreInfo or {}
        for _, bScoreData in pairs(teamScoreInfo) do
            if team.campId ~= nil and team.campId ~= DBTerritorialWarController.CampType.NONE then
                self.buildList[bScoreData.buildingId][teamKey] = bScoreData.score
            end
        end
    end
end

 --[[********************************************************************************************
 * updateMiniMapInfoByData -- 更新                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:updateMiniMapInfoByData(buildingId, data)
    if self.buildList and self.buildList[buildingId] then
        local buildingInfo = self.buildList[buildingId]
        if data.campId then
            buildingInfo.occupyCampId = data.campId
        end
        if data.buildScore then
            buildingInfo["team"..data.campId] = data.buildScore
            buildingInfo["team"..data.otherCampId] = data.otherBuildScore
        end
    end
    if data.campId and data.totalScore and self.teamInfo["team"..data.campId] then
        self.teamInfo["team"..data.campId].teamScore = data.totalScore
    end
    if data.otherCampId and data.otherTotalScore and self.teamInfo["team"..data.otherCampId] then
        self.teamInfo["team"..data.otherCampId].teamScore = data.otherTotalScore
    end
    CCSafeNotificationCenter:postNotification("DBTW_REFRESH_MINIMAPBAR")
end

function DBTerritorialWarController:updateDBTWResetBuild(dict)
    local data = dictToLuaTable(dict)
    if self.buildList and self.buildList[data.buildingId] then
        self.buildList[data.buildingId].occupyCampId = "-1"
    end
    self:showTipsByType(dict,2)
    CCSafeNotificationCenter:postNotification("DBTW_REFRESH_MINIMAPBAR")
    CCSafeNotificationCenter:postNotification("DBTW_REFRESH_BUILD", dict) -- 小地图
end

function DBTerritorialWarController:updateDBTWCampChange(dict)
    local data = dictToLuaTable(dict)
    if self.buildList and self.buildList[data.buildingId] then
        if data.campId then
            self.buildList[data.buildingId].occupyCampId = data.campId
        end
    end
    CCSafeNotificationCenter:postNotification("DBTW_REFRESH_MINIMAPBAR")
    CCSafeNotificationCenter:postNotification("DBTW_REFRESH_BUILD", dict) -- 小地图
end

 --[[********************************************************************************************
 * changeBuildingDir -- 改变 沙漠之手方向                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:changeBuildingDir(buildingId, dir, callback)
    self.cmd:reqChangeDirection(buildingId, dir, callback)
end

 --[[********************************************************************************************
 * resetbuilding -- 重置建筑                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:resetbuilding(buildingId, resetBuildingId, callback)
    self.cmd:reqResetBuilding(buildingId, resetBuildingId, callback)
end

 --[[********************************************************************************************
 * resetbuilding -- 重置建筑                                                                     *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarController:reqOneBuildingLog(buildingId, callback)
    self.cmd:reqOneBuildingLog(buildingId, callback)
end

local tip_tag = 7335
local tipworld_tag = 7336
 --[[********************************************************************************************
 * showTipsByType -- 弹出tips  
 *  typeNum  -- 0积分;1沙漠之手转向;2重置建筑                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:showTipsByType(dict, typeNum)
    local data = dictToLuaTable(dict)
    data.tipsType = typeNum
    local buildingId = typeNum == 0 and data.param or data.buildingId
    if typeNum == 0 then
        self:updateMiniMapInfoByData(buildingId, data)
    end
    local param = luaToDict(data)
    if self:getMiniMapShowState() then
        CCSafeNotificationCenter:postNotification("DBTW_REFRESH_BUILD", param) -- 小地图
        return
    end

    local world = WorldMapView:call("instance")
    if nil == world then
        return 
    end
    local mapNode =  world:call("getCityNode")
    if mapNode then
        local pointData = self:getBuildDataById(buildingId)
        if not pointData then
            return
        end
        local pt = ccp(tonumber(pointData.x), tonumber(pointData.y))
        local pos = WorldController:call("getViewPointByTilePoint", pt)
        Drequire("game.dragonBattle.S11DBTerritorialWar.view.DBTerritorialWarFlyTipsNode"):create(buildingId, data, mapNode, tipworld_tag, pos)
    end
end
 --[[********************************************************************************************
 * CleanCarriage -- 清除所有马车                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:CleanCarriage()
    self.carrCtl:clean()
end

 --[[********************************************************************************************
 * getBuildingConfig -- 获取建筑配置                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getBuildingConfig(buildId)
    local config = luaXmlController:getGroupByKey("luaxml_dbterritorial_war_building")
    -- dump(config)
    if config[buildId] ~= nil then 
        return config[buildId]
    end
    return nil
end

function DBTerritorialWarController:getBuildingConfigByType(_type)
    local xmlData = luaXmlController:getGroupByKey("luaxml_dbterritorial_war_building")
     for k,v in pairs(xmlData or {}) do
        if atoi(v.pointType) == atoi(_type) then
           return v
        end
    end
    return nil
end

 --[[********************************************************************************************
 * getBuildingPic -- 获取建筑图                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getBuildingPic(param)
    local buildPic = ""
    local config = self:getBuildingConfig(param.buildingId)
    if config then
        buildPic = config.skinName .. ".png"
    end
    local _pointType = param.targetType or param.pointType
    if string.isNilOrEmpty(buildPic) and _pointType then
        local cfg = self:getBuildingConfigByType(_pointType)
        buildPic = cfg and cfg.skinName .. ".png" or ""
    end
    local name = cfg and self.dbs8Ctrl:getBuildNameByType(atoi(_pointType)) or ""
    if atoi(_pointType) == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
        local isBig = param.isBig or param.isDBTwCarriageBig
        buildPic = isBig == "1" and "TerritorialWar_mache_jin.png" or "TerritorialWar_mache_mu.png"
    end
    return buildPic
end

 --[[********************************************************************************************
 * checkBattleOver -- 检查 战斗阶段 是否结束                                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:checkBattleOver()
    return self.model.isBattleOver
end

 --[[********************************************************************************************
 * showLogView -- 显示战斗日志面板                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:showLogView()
    -- if self.logView and tolua.isnull(self.logView) == false then 
    --     self.logView:setVisible(true)
    --     return
    -- end
    -- self.logView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.log.DBBattleLogView"):create(true)
    -- self.logView:setPositionY(600)
    -- local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MINIMAP)
    -- guiLayer:addChild( self.logView )
end

 --[[********************************************************************************************
 * hideLogView -- 隐藏战斗日志面板                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:hideLogView()
    -- if self.logView and tolua.isnull(self.logView) == false then 
    --     self.logView:setVisible(false)
    -- end
end

 --[[********************************************************************************************
 * showSeedTimeBar -- 显示战场准备阶段倒计时提示板                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:showSeedTimeBar(t)
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD 
					or PlayerInfoController:getServerType() ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then 
        return
    end
    if t <= getTimeStamp() then 
        return
    end
    if self.seedTimeBar == nil or tolua.isnull(self.seedTimeBar) then 
        self.seedTimeBar = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBSeedTimeBar"):create()
        self.seedTimeBar:setPosition( cc.p(320, 300) )
        local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        if tipLayer then
            tipLayer:addChild( self.seedTimeBar )
        end
    end
    if self.seedTimeBar ~= nil and tolua.isnull(self.seedTimeBar) == false then 
        self.seedTimeBar:setTime(t)
        self.seedTimeBar:setVisible(true)
    end
end

 --[[********************************************************************************************
 * hideSeedTimeBar -- 隐藏战场准备阶段倒计时提示板                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:hideSeedTimeBar()
    if self.seedTimeBar ~= nil and tolua.isnull(self.seedTimeBar) == false then 
        self.seedTimeBar:hidePanel()
        self.seedTimeBar:setVisible(false)
    end
end

 --[[********************************************************************************************
 * pushTWBuildLog -- 推送建筑日志                                                                *
 *                   来自 push.dragon.battle.tw.building.log 协议推送调用                         *
 *                                                                                             *
 *                   aid         string  联盟ID，空表示系统推送消息，有联盟ID，联盟ID相等表示己方      *
 *                   lang        string  己方多语言ID                                           *
 *                   enemyLang   string  敌方多语言ID                                           *
 *                   buildingId  string  建筑ID                                                *
 *                   x           int     建筑x                                                 *
 *                   y           int     建筑y                                                 *
 *                   params      扩展参数 array string类型                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:pushTWBuildLog(data)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceId = playerInfo:call("getAllianceId")

    -- 当日志中联盟id不为空（非中立）状态时，如果是敌方联盟，且敌方联盟多语言为空，则该条消息忽略
    if data.aid ~= "" and data.aid ~= allianceId and data.enemyLang=="" then 
        return
    end

    self.logCtl:addMsg(data)
end

 --[[********************************************************************************************
 * reqAllBuildLog -- 获取所有已存档的建筑日志                                                      *
 *                   buildingLog array 里面的数据结构和territorial.war.building.log消息一样        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:reqAllBuildLog()
    self.logCtl:clean()
    self.cmd:reqAllBuildingLog( function(data)
        table.reverse(data.buildingLog)
        for _, v in pairs(data.buildingLog) do
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local allianceId = playerInfo:call("getAllianceId")
            
            if v.aid ~= "" and v.aid ~= allianceId and v.enemyLang=="" then 
                -- 当日志中联盟id不为空（非中立）状态是，如果是敌方联盟，且敌方联盟多语言为空，则该条消息忽略
            else
                self.logCtl:addMsgWithoutNotification(v)
            end
        end
        CCSafeNotificationCenter:postNotification( "DBTerritorialWarLogUpdate" )
    end)
end

--  --[[********************************************************************************************
--  * reqRunGuideComeback -- 记录引导次数                                                           *
--  *                        TWFguide            bool    true表示需要引导                           *
--  *                        TWFguideNum         int     已经引导次数                               *
--  *                                                                                             *
--  *=============================================================================================]]
-- function DBTerritorialWarController:reqRunGuideComeback()
--     self.cmd:reqRunGuide( function(data)
--         -- GlobalData:call("shared"):setProperty("tw_TWFguide", data.TWFguide == "1")
--     end)
-- end


 --[[********************************************************************************************
 * showCountDownPanel -- 显示最终十秒倒计时面板                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:showCountDownPanel(t)
    
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD 
					or PlayerInfoController:getServerType() ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then 
        return
    end

    if self.countDownView ~= null then 
        return
    end
    
    if PopupViewController:call("getCurrViewCount") > 0 then
        PopupViewController:call("removeAllPopupView")
    end

    local point = WorldController:call("getPointByIndex", 125251)
    WorldMapView:call("gotoTilePoint",point)

    local state = UIComponent:call("getInstance"):call("getMainUiState")
    if not state then 
        UIComponent:call("getInstance"):call("setMainUiState", true)
    end
    
    local isForce = CCCommonUtilsForLua:getPropByIdGroup("data_config","territorialWar","k3") == "1"
    if self.countDownView == null or tolua.isnull(self.countDownView) then 
        self.countDownView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBCountDownView"):create(t, isForce)
        local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 1)
        guiLayer:addChild( self.countDownView )
    end

    if self.countDownView ~= nil and tolua.isnull(self.countDownView) == false then 
        self.countDownView:setVisible(true)
    end
end

 --[[********************************************************************************************
 * hideCountDownPanel -- 隐藏最终十秒倒计时面板                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:hideCountDownPanel()
    if self.countDownView ~= nil and tolua.isnull(self.countDownView) == false then 
        self.countDownView:setVisible(false)
    end
end

 --[[********************************************************************************************
 * getOwnerAllianceInfo -- 获取对战双方我方联盟信息                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getOwnerAllianceInfo()
    return self.model.ownerAllianceInfo
end

 --[[********************************************************************************************
 * getEnemyAllianceInfo -- 获取对战双方敌方联盟信息                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getEnemyAllianceInfo()
    return self.model.enemyAllianceInfo
end

 --[[********************************************************************************************
 * getMiniMapShow -- 获取小地图显示状态                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getMiniMapShowState()
    return self.isShowMiniMap or false
end

function DBTerritorialWarController:setMiniMapShowState(state)
    self.isShowMiniMap = state
end

 --[[********************************************************************************************
 * getBuildDataById -- 获取建筑对应的位置                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarController:getBuildDataById(buildingId)
    return self.buildList[buildingId]
end

function DBTerritorialWarController:getBuildDataByPointId(pointId)
    local buildId = self.buildPointIdMap[pointId]
    local data = self:getBuildDataById(buildId)
    return data
end

function DBTerritorialWarController:getCampScore(campId)
    if self.teamInfo and self.teamInfo["team"..campId] then
        return self.teamInfo["team"..campId].teamScore
    end
    return 0
end

function DBTerritorialWarController:getCampOccupy()
    local redBuildOccupy = 0
    local blueBuildOccupy = 0
    for _, b in pairs(self.buildList) do
        if b.occupyCampId == DBTerritorialWarController.CampType.RED then
            redBuildOccupy = redBuildOccupy + 1
        elseif b.occupyCampId == DBTerritorialWarController.CampType.BLUE then
            blueBuildOccupy = blueBuildOccupy + 1
        end
    end
    Dprint("redBuildOccupy:", redBuildOccupy, "blueBuildOccupy:", blueBuildOccupy)
    return redBuildOccupy, blueBuildOccupy
end

function DBTerritorialWarController:getCampColor(campId)
    if campId == DBTerritorialWarController.CampType.RED then 
        return cc.c3b(255, 87, 94) -- return cc.c3b(222, 52, 35)
    elseif campId == DBTerritorialWarController.CampType.BLUE then 
        return cc.c3b(0, 230, 255) -- return cc.c3b(69, 194, 225)
    else
        return cc.c3b(255, 255, 255)
    end
end

function DBTerritorialWarController:showFlySystemUpdateHint(dict, _type)
    local worldTime = GlobalData:call("shared"):call("getWorldTime") 
    worldTime = worldTime * 1000
    worldTime = GlobalData:call("shared"):call("renewTime", worldTime)
    local time = worldTime + 1000 * 60
    local tip = ""
    local data = dictToLuaTable(dict)
    if _type == 1 then
        local config = self:getBuildingConfig(data.buildingId)
        local name = config and getLang(config.name) or ""
        tip = getLang("53139864", data.delayTime, name)
    end
    if string.isNilOrEmpty(tip) then
        return
    end
    CCCommonUtilsForLua:call("flySystemUpdateHint", time, true, tip, FlyHintType.FLY_HINT_NORMAL)
end

function DBTerritorialWarController:getCarriageNameAndDesc(isBig)
    local name = isBig and "53139890" or "53139889"
    local desc = isBig and "53139861" or "53139862"
    return name, desc
end

function DBTerritorialWarController:getDBTWPopMaiInfo(dict,tbl)
    local battleType = tbl.battleType
    if battleType == 3 or battleType == 7 then
        local reportState = tbl.reportState or 0
        local name = ""
        local contentText = ""
        if tbl.pointType == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
            name = getLang(self:getCarriageNameAndDesc(tbl.carriageIsBig))
            if tbl.isBigLoss == 1 then 
                contentText = getLang("105535")
            else
                local defName = tbl.defName or ""
                local attName = tbl.attName or ""
                local battleName = (tbl.isAtt == 1) and defName or attName
                contentText = getLang("52661260", battleName, name)
            end
        else
            local cityIndex = tbl.cityIndex or -1
            local buildData = self:getBuildDataByPointId(tostring(cityIndex))
            if buildData then
                local config = self:getBuildingConfig(buildData.buildingId)
                name = config and getLang(config.name) or ""
            end
            if tbl.kill then
                contentText = _lang_2("115341",tbl.kill,tbl.loss)
            end
        end
        if tbl.reportState == 0 then
            local nameStr = tbl.isAtt == 1 and getLang("140221", name) or getLang("140219", name)
            dict:setObject(CCString:create(nameStr), "nameText")
        else
            local nameStr = tbl.isAtt == 1 and getLang("140222", name) or getLang("140220", name)
            dict:setObject(CCString:create(nameStr), "nameText")
        end

        if not string.isNilOrEmpty(contentText) then
            dict:setObject(CCString:create(contentText), "contentText")
        end
    end
end

function DBTerritorialWarController:fireCommonEvent(dict, newKey)
    local tbl = dictToLuaTable(dict)
    -- dump(tbl,"tbl fireCommonEvent")
    if newKey == "getDBTWBuildRally" then
        local pic = self:getBuildingPic(tbl)
        local name = ""
        dict:setObject(CCString:create(pic), "pic")
        dict:setObject(CCString:create(name), "name")
    elseif newKey == "getDBTWCarriagePos" then
        self.carrCtl:getDBTWCarriagePos(dict,tbl)
    elseif newKey == "gotoWorldDBTWCarriage" then
        self.carrCtl:gotoWorldDBTWCarriage(dict,tbl)
    elseif newKey == "getDBTWPopMaiInfo" then
        self:getDBTWPopMaiInfo(dict,tbl)
    end
end

function DBTerritorialWarController:purge()
    self.reqCarriageFlag = -1
    _Instance = nil
end

return DBTerritorialWarController