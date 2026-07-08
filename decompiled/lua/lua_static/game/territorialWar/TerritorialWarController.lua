--[[********************************************************************************************
 * territorialWar.enter -- 进入战场 网络协议                                                      *
 *                                                                                             *
 *=============================================================================================]]

local TerritorialWar_ENTER_COMMAND = "territorialWar.enter"
local TerritorialWarEnterCommand = class("TerritorialWarEnterCommand", LuaCommandBase)

function TerritorialWarEnterCommand.create()
    CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_WAIT_ENTER_BATTLE_SCENE")
    local ret = TerritorialWarEnterCommand.new()
    ret:initWithName(TerritorialWar_ENTER_COMMAND)
    return ret
end

function TerritorialWarEnterCommand:handleReceive(dict)
	MyPrint("TerritorialWarEnterCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= TerritorialWar_ENTER_COMMAND then
    	MyPrint("TerritorialWarEnterCommand cmdname is nil")
        CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("TerritorialWarEnterCommand params is nil")
        CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    -- MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"TerritorialWarEnterCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if tbl.errorCode == "52525428" then 
            LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.cdTime))
        else
            LuaController:flyHint("", "", getLang(tbl.errorCode))
        end
        CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
        return true
    end

    if tbl.notReady and tbl.notReady == "1" then 
        CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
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
local TerritorialWar_LEAVE_COMMAND = "territorialWar.exit"
local TerritorialWarLeaveCommand = class("TerritorialWarLeaveCommand", LuaCommandBase)

function TerritorialWarLeaveCommand.create()
    local ret = TerritorialWarLeaveCommand.new()
    ret:initWithName(TerritorialWar_LEAVE_COMMAND)
    return ret
end

function TerritorialWarLeaveCommand:handleReceive(dict)
    MyPrint("TerritorialWarLeaveCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= TerritorialWar_LEAVE_COMMAND then
        MyPrint("TerritorialWarLeaveCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("TerritorialWarLeaveCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"TerritorialWarLeaveCommand tbl")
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
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            主控制器                                          *
 *                                            单例模式                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

TerritorialWarController = class("TerritorialWarController")
_TerritorialWarController = nil

function TerritorialWarController.getInstance()
    if  nil == _TerritorialWarController then 
        _TerritorialWarController = TerritorialWarController.new()
    end
    return _TerritorialWarController
end

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:ctor()
    self.model          = require("game.territorialWar.TerritorialWarModel").new()
    self.cmd            = require("game.territorialWar.TerritorialWarCmd").create()
    self.carrCtl        = require("game.territorialWar.TerritorialWarCarriageController").create()
    self.logCtl         = require("game.territorialWar.TerritorialWarBattleLogController").new()
    self.m_noticeCenter = require('game.formationTrain.utils.NotifierCenter').creat('TerritorialWarController')
end

 --[[********************************************************************************************
 * isSignUp -- 联盟是否报名                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:isSignUp()
    return self.model.isSignUp
end

 --[[********************************************************************************************
 * isMiss -- 联盟此次报名后，匹配阶段是否轮空                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:isMiss()
    return self.model.isMiss
end

 --[[********************************************************************************************
 * getNoticeCenter -- 消息中心                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getNoticeCenter()
    return self.m_noticeCenter
end

 --[[********************************************************************************************
 * requestActivityDetail -- 发送战场外数据请求                                                     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:requestActivityDetail()
    self.cmd:reqGetData()
end

 --[[********************************************************************************************
 * reqSignUp -- 报名，发送报名请求                                                                *
 *                                                                                             *
 * PARAM:                                                                                      *
 *      signGroup: 报名的场次                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:reqSignUp(signGroup)
    if signGroup == nil then 
        return 
    end
    self.cmd:reqSignUp(signGroup)
end

 --[[********************************************************************************************
 * reqR4 -- r4是否可报名状态切换                                                                  *
 *          客户端直接发送请求，服务器根据当前值做 取反 处理                                           *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:reqR4()
    self.cmd:reqR4()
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
function TerritorialWarController:getWarState()
    return self.model.state
end

 --[[********************************************************************************************
 * getMenuCurState -- 获取当前活动入口状态                                                        *
 *                    入口位于【战场与活动】界面，服务器会下发 当前阶段结束时间 和 下个阶段结束时间         *
 *                    如果次数恰巧当前阶段结束，并且未请求新数据，则本地对状态做 +1 操作，流转到下个阶段    *
 *                    避免在 当前阶段 结束时，状态错误的问题                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getMenuCurState()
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
function TerritorialWarController:canGotoBattleGround()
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
function TerritorialWarController:getSignUped()
    return self.model.signGroup ~= -1
end

--[[********************************************************************************************
* IsAllianceManager -- 是否盟主                                                                 *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarController:IsAllianceManager()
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
function TerritorialWarController:canSignUpWar()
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
function TerritorialWarController:getSignUpData()
    return self.model:getSignUpData()
end

 --[[********************************************************************************************
 * getCurStateEndTime -- 获取当前阶段结束时间戳                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getCurStateEndTime()
    return self.model:getCurStateEndTime()
end

 --[[********************************************************************************************
 * getWaitForSignUpTime -- 获取当前阶段结束时间戳                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getWaitForSignUpTime()
    return self.model.endTime
end

 --[[********************************************************************************************
 * getWaitForBattleTime -- 获取当前阶段结束时间戳                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getWaitForBattleTime()
    return self.model.endTime
end

 --[[********************************************************************************************
 * getRewardData -- 获取奖励数据                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getRewardData()
    return self.model:getRewardData()
end

 --[[********************************************************************************************
 * getR4Flag -- 获取r4是否可报名状态值                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getR4Flag()
    return self.model.setStatu
end

 --[[********************************************************************************************
 * updateDataFromNet -- 更新网络数据                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:updateDataFromNet(data)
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
function TerritorialWarController:updateR4Select(data)
    self.model.setStatu = data.setStatu == "1"
    CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_R4_CHANGE")
end

 --[[********************************************************************************************
 * updateSignUpRet -- 更新报名数据                                                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:updateSignUpRet(data)
    if data.signRet == "1" then 
        self.model:updateSignUpData(tonumber(data.signGroup), data.name)
        CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED")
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
function TerritorialWarController:setWillSelectChangeToTimeId(id)
    self.willSelectChangeToTimeId = id
	CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEING")
end

 --[[********************************************************************************************
 * enter -- enter生命周期                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:enter()
    local TerritorialWarEnterCommand = TerritorialWarEnterCommand.create()
    TerritorialWarEnterCommand:send()
end

 --[[********************************************************************************************
 * leave -- 离开战场                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:leave()
    self:hideLogView()
    local TerritorialWarLeaveCommand = TerritorialWarLeaveCommand.create()
    TerritorialWarLeaveCommand:send()
end

 --[[********************************************************************************************
 * openScoreInfoWindow -- 打开 勇士积分 排行榜 界面                                                *
 *                        先请求数据，得到数据后弹出界面                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:openScoreInfoWindow()
    self.cmd:reqScoreInfo()
end

 --[[********************************************************************************************
 * onOpenScoreInfoWindowNetData -- 传入网络数据，弹出 勇士积分 排行榜 界面                            *
 *                                得到数据后，调用此函数， 弹出界面                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:onOpenScoreInfoWindowNetData(tbl)
    if tbl.scoreInfo then 
        local view = Drequire("game.territorialWar.battleview.score.TerritorialWarScoreView"):create(tbl.scoreInfo)
        PopupViewController:addPopupInView(view)
    end
end

 --[[********************************************************************************************
 * isInTerritorialServer -- 当前是否在领土战服                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:isInTerritorialServer()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    return serverType == ServerType.SERVER_TERRITORIAL_WAR or serverType == ServerType.SERVER_TERRITORIAL_WAR_TEST
end

 --[[********************************************************************************************
 * getSelfCampId -- 获得当前玩家 的阵营id                                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getSelfCampId()
    return GlobalData:call("shared"):getProperty("tw_our_campId")
end

 --[[********************************************************************************************
 * createUIIcon -- 创建 [左下]勇士积分图标                                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:createUIIcon()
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
function TerritorialWarController:openCrystaInfoPanel(data)
    local view = Drequire("game.territorialWar.battleview.TerritorialWarCrystalBaseView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openCastleInfoPanel -- 打开 古堡 详情界面                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:openCastleInfoPanel(data)
    local view = Drequire("game.territorialWar.battleview.TerritorialWarCastleView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openWellInfoPanel -- 打开 水井 详情界面                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:openWellInfoPanel(data)
    local view = Drequire("game.territorialWar.battleview.TerritorialWarWellView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openDesertHandInfoPanel -- 打开 沙漠之手 详情界面                                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:openDesertHandInfoPanel(data)
    local view = Drequire("game.territorialWar.battleview.TerritorialWarDesertHandView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[***************************************************** **************************************
 * openKnightStatuaryInfoPanel -- 打开 骑士雕像 详情界面                                           *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:openKnightStatuaryInfoPanel(data)
    local view = Drequire("game.territorialWar.battleview.TerritorialWarKnightStatuaryView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openWarriorStatuaryInfoPanel -- 打开 勇士雕像 详情界面                                          *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:openWarriorStatuaryInfoPanel(data)
    local view = Drequire("game.territorialWar.battleview.TerritorialWarWarriorStatuaryView"):create(data)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * openTimeEyeInfoPanel -- 打开 时光之眼 详情界面                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:openTimeEyeInfoPanel(data, cityIndex, cityInfoServerId)
    local view = Drequire("game.territorialWar.battleview.TerritorialWarTimeEyeView"):create(data, cityIndex, cityInfoServerId)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * getCarriageInfo -- 拉取马车数据                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getCarriageInfo()
    self.cmd:reqCarriageInfo()
end

 --[[********************************************************************************************
 * getMiniMapInfo -- 拉取小地图数据                                                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getMiniMapInfo()
    self.cmd:reqMiniMapInfo()
end

 --[[********************************************************************************************
 * updateMiniMapInfo -- 更新                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:updateMiniMapInfo(data)
    self.miniMapInfo = data
    CCSafeNotificationCenter:postNotification("updateTerritorialWarMiniMapData", data)
end

 --[[********************************************************************************************
 * changeBuildingDir -- 改变 沙漠之手方向                                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:changeBuildingDir(buildingId, dir, callback)
    self.cmd:reqChangeDirection(buildingId, dir, callback)
end

 --[[********************************************************************************************
 * resetbuilding -- 重置建筑                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:resetbuilding(buildingId, resetBuildingId, callback)
    self.cmd:reqResetBuilding(buildingId, resetBuildingId, callback)
end

local tip_tag = 7335
 --[[********************************************************************************************
 * showScoreTips -- 弹出积分增加的tips                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:showScoreTips(data)
    local playerInfo   = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")

    if data.allianceId ~= allianceInfo:getProperty("uid") then 
        return
    end

    local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_TIP)
    if tipLayer then
        if tipLayer:getChildByTag(tip_tag) then
            tipLayer:removeChildByTag(tip_tag)
        end

        local hint = Drequire("game.territorialWar.view.TerritorialWarFlyTips"):create(data)
        if hint then
            hint:setTag(tip_tag)
            tipLayer:addChild(hint)
        end
    end
end

 --[[********************************************************************************************
 * showPlayerScoreTips -- 弹出玩家积分增加的tips                                                   *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:showPlayerScoreTips(data)
    local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_TIP)
    
    if tipLayer then
        if tipLayer:getChildByTag(tip_tag) then
            tipLayer:removeChildByTag(tip_tag)
        end

        local hint = Drequire("game.territorialWar.view.TerritorialWarFlyTips"):create(data)
        if hint then
            hint:setTag(tip_tag)
            tipLayer:addChild(hint)
        end
    end
end

 --[[********************************************************************************************
 * CleanCarriage -- 清除所有马车                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:CleanCarriage()
    self.carrCtl:clean()
end

 --[[********************************************************************************************
 * OnBattleEnd -- 【废弃】原设计在战场结束时，弹出不同面板                                            *
 *                 现在改为统一战场结束弹出提示框，并回到原服                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:OnBattleEnd(data)
    --战斗结束，根据是否胜利进行弹窗
    if data.isWin == "1" then 
        --胜利
    else
        --失败
    end
end

 --[[********************************************************************************************
 * getBuildingConfig -- 获取建筑配置                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getBuildingConfig(buildId)
    local config = luaXmlController:getGroupByKey("luaxml_territorial_war_building")
    -- dump(config)
    if config[buildId] ~= nil then 
        return config[buildId]
    end
    return nil
end

 --[[********************************************************************************************
 * checkBattleOver -- 检查 战斗阶段 是否结束                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:checkBattleOver()
    return self.model.isBattleOver
end

 --[[********************************************************************************************
 * showLogView -- 显示战斗日志面板                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:showLogView()
    -- if self.logView and tolua.isnull(self.logView) == false then 
    --     self.logView:setVisible(true)
    --     return
    -- end
    -- self.logView = Drequire("game.territorialWar.battleview.log.BattleLogView"):create(true)
    -- self.logView:setPositionY(600)
    -- local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MINIMAP)
    -- guiLayer:addChild( self.logView )
end

 --[[********************************************************************************************
 * hideLogView -- 隐藏战斗日志面板                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:hideLogView()
    -- if self.logView and tolua.isnull(self.logView) == false then 
    --     self.logView:setVisible(false)
    -- end
end

 --[[********************************************************************************************
 * showSeedTimeBar -- 显示战场准备阶段倒计时提示板                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:showSeedTimeBar(t)
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD 
					or PlayerInfoController:getServerType() ~= ServerType.SERVER_TERRITORIAL_WAR then 
        return
    end
    if t <= getTimeStamp() then 
        return
    end
    if self.seedTimeBar == nil or tolua.isnull(self.seedTimeBar) then 
        self.seedTimeBar = Drequire("game.territorialWar.battleview.SeedTimeBar"):create()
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
function TerritorialWarController:hideSeedTimeBar()
    if self.seedTimeBar ~= nil and tolua.isnull(self.seedTimeBar) == false then 
        self.seedTimeBar:hidePanel()
        self.seedTimeBar:setVisible(false)
    end
end

 --[[********************************************************************************************
 * pushTWBuildLog -- 推送建筑日志                                                                *
 *                   来自 territorial.war.building.log 协议推送调用                              *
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
function TerritorialWarController:pushTWBuildLog(data)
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
function TerritorialWarController:reqAllBuildLog()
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
        CCSafeNotificationCenter:postNotification( "TerritorialWarLogUpdate" )
    end)
end

 --[[********************************************************************************************
 * reqRunGuideComeback -- 记录引导次数                                                           *
 *                        TWFguide            bool    true表示需要引导                           *
 *                        TWFguideNum         int     已经引导次数                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:reqRunGuideComeback()
    self.cmd:reqRunGuide( function(data)
        -- GlobalData:call("shared"):setProperty("tw_TWFguide", data.TWFguide == "1")
    end)
end

 --[[********************************************************************************************
 * checkAndPlayGuide -- 确认并播放引导                                                           *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:checkAndPlayGuide()
    
    if GlobalData:call("shared"):getProperty("tw_TWFguide") == false then 
        return
    end
    GlobalData:call("shared"):setProperty("tw_TWFguide", false)

    self.InGuide = true
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face2")
    local guideId = CCCommonUtilsForLua:getPropByIdGroup("data_config","territorialWar","k4")

    self:reqRunGuideComeback()
end

 --[[********************************************************************************************
 * showCountDownPanel -- 显示最终十秒倒计时面板                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:showCountDownPanel(t)
    
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD 
					or PlayerInfoController:getServerType() ~= ServerType.SERVER_TERRITORIAL_WAR then 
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
        self.countDownView = Drequire("game.territorialWar.battleview.CountDownView"):create(t, isForce)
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
function TerritorialWarController:hideCountDownPanel()
    if self.countDownView ~= nil and tolua.isnull(self.countDownView) == false then 
        self.countDownView:setVisible(false)
    end
end

 --[[********************************************************************************************
 * getOwnerAllianceInfo -- 获取对战双方我方联盟信息                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getOwnerAllianceInfo()
    return self.model.ownerAllianceInfo
end

 --[[********************************************************************************************
 * getEnemyAllianceInfo -- 获取对战双方敌方联盟信息                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarController:getEnemyAllianceInfo()
    return self.model.enemyAllianceInfo
end