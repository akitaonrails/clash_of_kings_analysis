-- 巨龙建筑-军械库26 菜单

DBArmoryPopView = class("DBArmoryPopView",function()
    return NewBaseTileLuaInfo:call("create")
end)
local DragonBattleS13Controller =  require("game.dragonBattle.S13.DragonBattleS13Controller")
local DragonBattleS13BuildBuffController = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")
local ICON_TAG = 10

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:create( index )
    local ret = DBArmoryPopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *             如无法获取当前地块数据，则返回false                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:initView( index )
    self.cityIndex = index
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo
    self:call("setCityInfo", cityInfo)
    local luaType = self.m_cityInfo:getProperty("luaType")
	if  self.m_cityInfo:getProperty("cityType") ~= WorldCityType.LuaNewTile then
		luaType =  self.m_cityInfo:getProperty("cityType")
	end
    self.cityType = luaType

    self.dataBack = false
    self.canSupport = true
    self:initNodeEvent()
    self:call("addToParent")
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *            WorldDetailCommand 发送，获取点信息                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    registerScriptObserver(self, self.updateButton, "msg_DBBuff_effectEndTime_upd")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    unregisterScriptObserver(self, "msg_DBBuff_effectEndTime_upd")
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    self.viewData                   = {}
    local dragonBattleBuildingDetail = data.dragonBattleBuildingDetail or {}
    self.viewData.dragonBattleBuildingDetail = dragonBattleBuildingDetail
    self.viewData.state = atoi(dragonBattleBuildingDetail.state)
    self.viewData.stageLock = atoi(dragonBattleBuildingDetail.stageLock)
    self.viewData.hasNpc = data.hasNpc

    self:refreshView()
end

function DBArmoryPopView:updateButton(dict)
    local tbl = dictToLuaTable(dict)
    local buffId = tbl.buffId
    if string.isNilOrEmpty(buffId) then
        return
    end
    local skillType = atoi(tbl.skillType)
    if skillType == DragonBattleS13BuildBuffController.SkillType.SupportInvalid then
        self:refreshView()
    end
end

 --[[********************************************************************************************
 * refreshView -- 获取点信息后，刷新菜单                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if GlobalData:call("shared"):getProperty("obing") then 
        self:call("setButtonCount", 3)
        if self.viewData.hasNpc == 1 then
            setCallBack(getLang("101528"), 1, self.onClickTroopObNpc, TileButtonState.ButtonDragonBattleS8Npc) --101528=守军详情
        else
           setCallBack(getLang("108724"), 1, self.onClickTroopOb, TileButtonState.ButtonViewTroop) --108724=部队详情
        end
        setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
        setCallBack(getLang("140375"), 3, self.onClickObMail, TileButtonState.ButtonBattleMail) --140375=战报
        return
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
    local data = self:getBuildingData(self.cityIndex)
    local stageLock = data.stageLock
    if stageLock and data.ai ~= allianceInfo:getProperty("uid") then
        self:call("setButtonCount",    1 )
        setCallBack(getLang("110076"), 1, self.clickInfo, TileButtonState.ButtonInformation) --状态
        return
    end

    local buffIconIndex = -1
    local showBuffUse = DragonBattleS13Controller.getInstance():checkBuildAddBuffUse(data.buildingId)
    if data==nil or string.isNilOrEmpty(data.ai) then 
        local btnIndexList = {2,1,4,3} --状态 宣战 部队详情 占领
        if showBuffUse then
            btnIndexList = {2,5,4,3,1} --状态 宣战 部队详情 占领 buff
            buffIconIndex = btnIndexList[5]
        end
        local btnCount = #btnIndexList
        self:call("setButtonCount",    btnCount )
        setCallBack(getLang("108726"), btnIndexList[2], self.Rally, TileButtonState.ButtonRally) --宣战
        setCallBack(getLang("108720"), btnIndexList[4], self.March, TileButtonState.ButtonMarch) --占领
        setCallBack(getLang("108724"), btnIndexList[3], self.onTroopNpcClick, TileButtonState.ButtonViewTroop)--108724=部队详情
    elseif data.ai == allianceInfo:getProperty("uid") then
        local have = WorldController:call("isHasMyMarchAtIndex", self.cityIndex)
        local state = atoi(data.state)
        if state == 0 then
            self:call("setButtonCount", 2)
            setCallBack(getLang("115331"), 2, self.onClickRepairDetail, TileButtonState.ButtonInformation)--115331=查看详情
            setCallBack(getLang("115334"), 3, self.onClickRepair, TileButtonState.ButtonRepair)--115334=修理
            return
        elseif state == 1 then
            if have then --判断是否有自己的行军 有返回
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.onClickRepairDetail, TileButtonState.ButtonInformation)--115331=查看详情
                setCallBack(getLang("115334"), 1, self.onClickRepair, TileButtonState.ButtonRepair)--115334=修理
                setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome)--108725=返回
            else
                self:call("setButtonCount", 2)
                setCallBack(getLang("115331"), 2, self.onClickRepairDetail, TileButtonState.ButtonInformation)--115331=查看详情
                setCallBack(getLang("115334"), 3, self.onClickRepair, TileButtonState.ButtonRepair)--115334=修理
            end
            return
        else
            local btnIndexList = {2,5,4,3} --状态 部队详情 组队援助 士兵援助
            if showBuffUse then
                btnIndexList = {2,5,4,3,1}
                buffIconIndex = btnIndexList[5]
            end
            self:call("setButtonCount", #btnIndexList)
            setCallBack(getLang("108728"), btnIndexList[4], self.clickSurpport, TileButtonState.ButtonSupport)--108728=士兵援助
            setCallBack(getLang("110067"), btnIndexList[3], self.onClickRally, TileButtonState.ButtonRally)--110067=组队援助
            setCallBack(getLang("108724"), btnIndexList[2], self.onClickTroop, TileButtonState.ButtonViewTroop)--108724=部队详情
            local param = {skillType=DragonBattleS13BuildBuffController.SkillType.SupportInvalid, cityIndex=self.cityIndex}
            local SupportState = DragonBattleS13BuildBuffController.getInstance():checkEffectBuff(param)
            self.canSupport = not SupportState
            self:call("setButtonEnable", btnIndexList[4], self.canSupport)
            self:call("setButtonEnable", btnIndexList[3], self.canSupport)
        end
    else
        local btnIndexList = {2,5,1,4,3} --状态 部队详情 侦查 宣战 攻击
        if showBuffUse then
            btnIndexList = {2,5,1,4,3,6}
            buffIconIndex = btnIndexList[6]
        end
        self:call("setButtonCount",    #btnIndexList )
        setCallBack(getLang("108726"), btnIndexList[4], self.Rally, TileButtonState.ButtonRally) ----宣战--宣战
        setCallBack(getLang("108539"), btnIndexList[3], self.clickScout, TileButtonState.ButtonScout) --108539=侦查
        setCallBack(getLang("108723"), btnIndexList[5], self.March, TileButtonState.ButtonMarch) --攻击
        setCallBack(getLang("108724"), btnIndexList[2], self.onClickTroopNpc, TileButtonState.ButtonViewTroop)--108724=部队详情
    end
    setCallBack(getLang("110076"), 2, self.clickInfo, TileButtonState.ButtonInformation) --状态
    if buffIconIndex > 0 then
        setCallBack(getLang("53139815"), buffIconIndex, self.clickUseBuff, TileButtonState.ButtonDBTWBuffUse) --buff
        local btnNode = self:call("getButton", buffIconIndex)
        if btnNode and btnNode:getParent() then
            local spr = btnNode:getParent():getChildByTag(ICON_TAG)
            if spr then
                spr:setSpriteFrame(CCLoadSprite:call("loadResource", "db_icon_jingkuang.png"))
            end
        end
    end
end

function DBArmoryPopView:getBuildingData(index)
    local dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    local data = dbs13ctrl:getDBFBuildDataByIndex(index)
    return data
end

 --[[********************************************************************************************
 * clickInfo -- 详情                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:clickInfo()
    local gmFlag = PlayerInfoController:getGmFlag()
    if GlobalData:call("shared"):getProperty("obing") and not CCCommonUtilsForLua:isFunOpenByKey("ob_station") and gmFlag ~= 1 then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
    else
        SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)

        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tostring(self.cityIndex)), "cityIndex")
        dict:setObject(CCString:create("WarBuildInfoPopUpView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
    self:closeTile()
end

 --[[********************************************************************************************
 * Rally -- 集结，宣战                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:Rally()
	local playerInfo = GlobalData:call("getPlayerInfo")
	if playerInfo == nil then
        return
    end

    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local function doRally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doRally))
    else
        doRally()
    end
end

 --[[********************************************************************************************
 * March -- 攻击                                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:March()
    local function doMarch()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
    self:closeTile()
end

 --[[********************************************************************************************
 * clickSurpport -- 援助                                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:clickSurpport()
    if not self.canSupport then
        return
    end
    local function doSupport()
        YuanJunTipView:call("openYuanYunView", self.cityIndex, self.cityType, 0)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doSupport))
    else
        doSupport()
    end
    self:closeTile()
end

 --[[********************************************************************************************
 * clickScout -- 侦查                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:clickScout()
	local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

 --[[********************************************************************************************
 * onClickTroop -- 部队详情                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:onClickTroop( ... )
    SoundController:call("playEffects", Music_Sfx_click_button)
    
    local uuid = ""
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, v in pairs(marchInfo) do
        if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
            uuid = v:getProperty("uuid")

            if v:getProperty("teamUid") ~= "" then
                uuid = v:getProperty("teamUid")
            end
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    dict:setObject(CCString:create(uuid), "uuid")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

function DBArmoryPopView:clickUseBuff()
    local params = {cityIndex = self.cityIndex, cityType = self.cityType, targetType = DragonBattleS13BuildBuffController.TargetType.Build}
    local view = Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUseView"):create(params)
	PopupViewController:addPopupView(view)
    self:closeTile()
end

function DBArmoryPopView:getObParams()
    local params = {}
    local index = self.cityIndex
    local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
    if parentCityIndex ~= -1 then
        index = parentCityIndex
    end
    params.isFromBuilding = true
    params.tileServerId = self.m_cityInfo:getProperty("tileServerId")
    params.index = index
    params.cityType = self.cityType
	
    return params
end

 --[[********************************************************************************************
 * onClickTroop -- 组队援助                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:onClickRally()
    if not self.canSupport then
        return
    end
    local function rally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

 --[[********************************************************************************************
 * onTroopNpcClick -- 部队详情npc                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:onTroopNpcClick()
    local index = self.cityIndex
    local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
    if parentCityIndex ~= -1 then
        index = parentCityIndex
    end
    local t = {}
    t.cityType = self.cityType
    t.index = index
    onFireEvent("open_DragonNpcTroopArmyView", t)

    self:closeTile()
end

 --[[********************************************************************************************
 * onClickRepair -- 修理                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:onClickRepair()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local startTime = GlobalData:call("shared"):getProperty("dbFightBeginTime") - getWorldTime()
    if startTime > 0 and (serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL) then
        YesNoDialog:call("show", getLang("140142"))
        return
    end
    local index = self.cityIndex
    local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
    if parentCityIndex ~= -1 then
        index = parentCityIndex
    end
    YuanJunTipView:call("openYuanYunView", index, self.cityType, 0)

    self:closeTile()
end

 --[[********************************************************************************************
 * onClickRepairDetail -- 查看详情修理                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:onClickRepairDetail()
    local index = self.cityIndex
    local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
    if parentCityIndex ~= -1 then
        index = parentCityIndex
    end
    local t = {}
    t.cityType = self.cityType
    t.index = index
    onFireEvent("openDBS13RepairDetailView", t)

    self:closeTile()
end

 --[[********************************************************************************************
 * goHome -- 返回                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBArmoryPopView:goHome()
    local parentCityIndex = self.m_cityInfo:getProperty("parentCityIndex")
    local uuid = WorldController:call("getMyMarchUuidAtIndex", parentCityIndex)
    if uuid == "" then
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:closeTile()
end

--[[********************************************************************************************
* onClickTroopOb -- ob部队详情                                                                         *
*                                                                                             *
*=============================================================================================]]
function DBArmoryPopView:onClickTroopOb( ... )
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local params = self:getObParams()
	local view = Drequire("game.dragonBattle.DragonBattleOBTroopArmyView"):create(params)
	PopupViewController:addPopupInView(view)

    self:closeTile()
end

--[[********************************************************************************************
* onClickObMail -- 战报                                                                        *
*                                                                                              *
*=============================================================================================]]
function DBArmoryPopView:onClickObMail( ... )
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local params = self:getObParams()
    local view = Drequire("game.dragonBattle.DragonOBReportView"):create(params)
    PopupViewController:addPopupInView(view)

    self:closeTile()
end


--[[********************************************************************************************
* onClickTroopObNpc -- ob守军详情                                                                         *
*                                                                                             *
*=============================================================================================]]
function DBArmoryPopView:onClickTroopObNpc( ... )
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local params = self:getObParams()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8BuildingNpcTroopView"):create(params)
	PopupViewController:addPopupInView(view)

    self:closeTile()
end

--[[********************************************************************************************
* closeTile -- 关闭菜单                                                                         *
*                                                                                             *
*=============================================================================================]]
function DBArmoryPopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function DBArmoryPopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

return DBArmoryPopView