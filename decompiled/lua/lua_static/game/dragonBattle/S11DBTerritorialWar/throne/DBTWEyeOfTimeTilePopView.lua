--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         时光之眼 菜单                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

DBTWEyeOfTimeTilePopView = class("DBTWEyeOfTimeTilePopView",function()
    return NewBaseTileLuaInfo:call("create")
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:create( index )
    local ret = DBTWEyeOfTimeTilePopView.new()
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
function DBTWEyeOfTimeTilePopView:initView( index )
    self.cityIndex = index
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo       = cityInfo
    self.cityInfoServerId =  self.m_cityInfo:getProperty("tileServerId")

    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self.resetClickCount = 0
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:initNodeEvent()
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
function DBTWEyeOfTimeTilePopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfoServerId)
    cmd:send()
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    --解析传递过来的数据
    -- http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc
    self.viewData                  = {}
    self.viewData.allianceId       = data.allianceId --占领者联盟id 没有占领不发
    self.viewData.campId           = tonumber(data.campId) --占领者阵营id 没有占领不发0 红 1 蓝
    self.viewData.occupyRewardNum  = tonumber(data.occupyRewardNum) --定时可获取的晶矿数
    self.viewData.occupyRewardTime = tonumber(data.occupyRewardTime) -- 定时获取晶矿的 时间间隔 毫秒
    self.viewData.calcScoreTime    = tonumber(data.calcScoreTime) --下次发晶矿的时间 毫秒 无人占领 设置0
    self.viewData.buildingId       = data.buildingId
    self.viewData.nextUseSkillTime = tonumber(data.nextUseSkillTime) --下次使用技能时间
    self.viewData.buildInfo        = data.buildInfo
    self.viewData.owner            = data.owner
    self.viewData.armyNum          = data.armyNum
    self.viewData.armyMaxNum       = data.armyMaxNum

    self:refreshView()
end

 --[[********************************************************************************************
 * refreshView -- 获取点信息后，刷新菜单                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if GlobalData:call("shared"):getProperty("obing") then 
        self:call("setButtonCount", 3)
        setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
        setCallBack(getLang("108724"), 1, self.onClickTroopOb, TileButtonState.ButtonViewTroop) --108724=部队详情
        setCallBack(getLang("140375"), 3, self.onClickObMail, TileButtonState.ButtonBattleMail) --140375=战报
        return
    end

    if self.viewData==nil or self.viewData.campId == nil then 
        self:call("setButtonCount",    3 )
        setCallBack(getLang("108726"), 1, self.Rally, TileButtonState.ButtonRally) --宣战
        setCallBack(getLang("108723"), 3, self.March, TileButtonState.ButtonMarch) --攻击
    elseif self.viewData.campId == DBTerritorialWarController.getInstance():getSelfCampId() then 
        self:call("setButtonCount",      5 )
        setCallBack(getLang("52525420"), 1, self.Reset, TileButtonState.ButtonReset) --52525420=重置
        setCallBack(getLang("108724"),   3, self.onClickTroop, TileButtonState.ButtonViewTroop) --108724=部队详情
        setCallBack(getLang("108582"),   4, self.Rally, TileButtonState.ButtonRally) --683861=集结
        setCallBack(getLang("102530"),   5, self.clickSurpport, TileButtonState.ButtonSupport) --102530=援助
    else
        self:call("setButtonCount",    4 )
        setCallBack(getLang("108726"), 4, self.Rally, TileButtonState.ButtonRally) ----宣战--宣战
        setCallBack(getLang("108539"), 1, self.clickScout, TileButtonState.ButtonScout) --108539=侦查
        setCallBack(getLang("108723"), 3, self.March, TileButtonState.ButtonMarch) --攻击
    end

    setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
end

 --[[********************************************************************************************
 * Reset -- 重置                                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:Reset()
    if self.resetClickCount > 0 then
        local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
        local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfoServerId)
        cmd:send()
    end

    self.resetClickCount = self.resetClickCount + 1
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.reset.DBTerritorialWarBuildingResetView"):create(self.viewData, self.cityIndex, self.cityInfoServerId)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * clickInfo -- 详情                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:clickInfo()
    DBTerritorialWarController.getInstance():openTimeEyeInfoPanel(self.viewData, self.cityIndex, self.cityInfoServerId)
    self:closeTile()
end

 --[[********************************************************************************************
 * clickSurpport -- 援助                                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:clickSurpport()
    local function doSupport()
        YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.TERRITORIAL_WAR_EYE_OF_TIME, 0)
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
 * Rally -- 集结，宣战                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:Rally()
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
function DBTWEyeOfTimeTilePopView:March()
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
 * clickScout -- 侦查                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBTWEyeOfTimeTilePopView:clickScout()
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
function DBTWEyeOfTimeTilePopView:onClickTroop( ... )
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

function DBTWEyeOfTimeTilePopView:getObParams()
    local params = {}
    params.isFromBuilding = true
    params.tileServerId = self.m_cityInfo:getProperty("tileServerId")
    params.index = self.cityIndex
    local luaType = self.m_cityInfo:getProperty("luaType")
	if  self.m_cityInfo:getProperty("cityType") ~= WorldCityType.LuaNewTile then
		luaType =  self.m_cityInfo:getProperty("cityType")
	end
    params.cityType = luaType
	
    return params
end

--[[********************************************************************************************
* onClickTroopOb -- ob部队详情                                                                         *
*                                                                                             *
*=============================================================================================]]
function DBTWEyeOfTimeTilePopView:onClickTroopOb( ... )
    local params = self:getObParams()
	local view = Drequire("game.dragonBattle.DragonBattleOBTroopArmyView"):create(params)
	PopupViewController:addPopupInView(view)

    self:closeTile()
end

--[[********************************************************************************************
* onClickObMail -- 战报                                                                        *
*                                                                                              *
*=============================================================================================]]
function DBTWEyeOfTimeTilePopView:onClickObMail( ... )
	local params = self:getObParams()
	local view = Drequire("game.dragonBattle.DragonOBReportView"):create(params)
	PopupViewController:addPopupInView(view)

    self:closeTile()
end

--[[********************************************************************************************
* closeTile -- 关闭菜单                                                                         *
*                                                                                             *
*=============================================================================================]]
function DBTWEyeOfTimeTilePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function DBTWEyeOfTimeTilePopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end