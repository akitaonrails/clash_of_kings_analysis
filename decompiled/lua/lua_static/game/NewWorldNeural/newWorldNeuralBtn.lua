-- 新联盟据点_大地图按钮（由 territoryWorldResBtn 复制改名；协议与资源逻辑占位与原版一致）
-- 联盟新资源点btn word.get 获得基本信息，  world.get.detail 获得其他信息


local NewWorldNeuralController = require("game.NewWorldNeural.NewWorldNeuralController")
local OpState = NewWorldNeuralController.OpState
local FieldKey = NewWorldNeuralController.FieldKey


newWorldNeuralBtn = class("newWorldNeuralBtn",function()
    return NewBaseTileLuaInfo:call("create")
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function newWorldNeuralBtn:create( index )
    local ret = newWorldNeuralBtn.new()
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
function newWorldNeuralBtn:initView( index )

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
    self.dataBack   = false
    self.m_luaMap = self.m_cityInfo:call("getLuaMap")
   
    self.m_Aid  =  self.m_cityInfo:getProperty("allianceId")
    self.m_playerInfo= GlobalData:call("shared"):getProperty("playerInfo")
    self.selfTerritoryId = self.m_playerInfo:call("getAllianceId")
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function newWorldNeuralBtn:initNodeEvent()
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
function newWorldNeuralBtn:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()

   
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function newWorldNeuralBtn:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self:closeSchedule()
end

function newWorldNeuralBtn:updateTime(dt)
    
    self.production =  self.production - self.spd/20
    if  self.production > 0 then 
        local pd = math.floor(self.production)
        self:call("setTitleString", tostring(pd))
    else 
        self:closeSchedule()
    end 
end 
function newWorldNeuralBtn:openSchedule()

    if not self.v_scheduleId then
       
     --   self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 0.05 , false)
    end

end 

function newWorldNeuralBtn:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function newWorldNeuralBtn:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    --解析传递过来的数据
    self.detailData  = data  --这里主要是 采集数据，其他数据 从world.get  处理

    --判断是否有驻军
    local uidList = string.split(data.ownerList, ";")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local info_uid = playerInfo:getProperty("uid")
    for key, v in pairs(uidList) do
        if v == info_uid then
            self.canReplenishTroops = false
            break
        end
    end
    
    self:refreshView()
end

function newWorldNeuralBtn:refreshView()

    local function setCallBack(name, index, func, state, guideUIName)
        if guideUIName == nil then
            guideUIName = ""
        end
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state, guideUIName)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
      
    if not self.m_playerInfo:call("isInAlliance") then --不是联盟玩家的玩家认识是否都只能看见一个按钮
        self:call("setButtonCount", 1)
        setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
        return
    end
    
    local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
    local currentSerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("currentServerId")
    if selfServerId == currentSerId then
        isInSelfServer = true
    end

    -- 跨服：不可行军/宣战/侦查等，仅保留描述（详情）
    if isCrossServerNow() or selfServerId ~= currentSerId then
        self:call("setButtonCount", 1)
        setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
        return
    end
    self:refreshButtonsByOpState(self.m_luaMap[FieldKey.opState],setCallBack)
end

function newWorldNeuralBtn:refreshButtonsByOpState(opState,setCallBack)
    local s = tonumber(opState)
    if s == OpState.ClosedFirstContest then
        self:applyButtons_ClosedFirstContest(setCallBack) --只有一个按键
    elseif s == OpState.OpenUnclaimed then
        self:applyButtons_OpenUnclaimed(setCallBack)
    elseif s == OpState.OccupiedContesting then
        self:applyButtons_OccupiedContesting(setCallBack)
    elseif s == OpState.ControlledShield then
        self:applyButtons_ControlledShield(setCallBack)
    elseif s == OpState.OccupiedPostShield then
        self:applyButtons_OccupiedPostShield(setCallBack)
    else
        self:applyButtons_OpStateUnknown(setCallBack)
    end
end

function newWorldNeuralBtn:applyButtons_ClosedFirstContest(setCallBack)
    self:call("setButtonCount", 1)
    setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
end

function newWorldNeuralBtn:applyButtons_OpenUnclaimed(setCallBack)
    self:call("setButtonCount", 3)
    setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
    setCallBack(getLang("108726"), 1, self.Rally, TileButtonState.ButtonKingdomRally)--宣战 
    setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 攻击
end

function newWorldNeuralBtn:setOccupiedRallyButton(setCallBack, index)
    if self.m_Aid == self.selfTerritoryId then
        setCallBack(getLang("110067"), index, self.clickRally, TileButtonState.ButtonRally) --110067=组队援助
    else
        setCallBack(getLang("108726"), index, self.clickRally, TileButtonState.ButtonKingdomRally) --108726=宣战
    end
end


function newWorldNeuralBtn:applyButtons_OccupiedContesting(setCallBack)

    -- if self.selfTerritoryId == "" then
    --     return
    -- end
    if self.m_Aid == "" then --没有人和归属
        self:call("setButtonCount", 3)
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
        setCallBack(getLang("80000263"), 1, self.Rally, TileButtonState.ButtonKingdomRally)--宣战 
        setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 
        return
    end

    if self.m_Aid == self.selfTerritoryId then --自己控制
        self:call("setButtonCount", 4)
        
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
        setCallBack(getLang("108724"), 1, self.onClickTroop, TileButtonState.ButtonViewTroop) --108724=部队详情
        self:setOccupiedRallyButton(setCallBack, 3)
        setCallBack(getLang("108728"), 4, self.clickSurpport, TileButtonState.ButtonSupport) --108728=士兵援助
        return
    end 

    self:call("setButtonCount", 4)
    setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
    setCallBack(getLang("108722"), 1, self.clickScout, TileButtonState.ButtonScout)
    self:setOccupiedRallyButton(setCallBack, 4)
    setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 攻击
end

function newWorldNeuralBtn:applyButtons_ControlledShield(setCallBack)
     if self.m_Aid == self.selfTerritoryId then  
         self:call("setButtonCount", 4)
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
        setCallBack(getLang("108724"), 1, self.onClickTroop, TileButtonState.ButtonViewTroop) --108724=部队详情
        self:setOccupiedRallyButton(setCallBack, 3)
        setCallBack(getLang("108728"), 4, self.clickSurpport, TileButtonState.ButtonSupport) --108728=士兵援助
     else
        self:call("setButtonCount", 1)
        setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
     end 
    
end

function newWorldNeuralBtn:applyButtons_OccupiedPostShield(setCallBack)
    if self.m_Aid == self.selfTerritoryId then --自己控制
        self:call("setButtonCount", 4)
        
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
        setCallBack(getLang("108724"), 1, self.onClickTroop, TileButtonState.ButtonViewTroop) --108724=部队详情
        self:setOccupiedRallyButton(setCallBack, 3)
        setCallBack(getLang("108728"), 4, self.clickSurpport, TileButtonState.ButtonSupport) --108728=士兵援助
        return
    end 

    self:call("setButtonCount", 4)
    setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
    setCallBack(getLang("108722"), 1, self.clickScout, TileButtonState.ButtonScout)
    self:setOccupiedRallyButton(setCallBack, 4)
    setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 攻击
end

function newWorldNeuralBtn:applyButtons_OpStateUnknown(setCallBack)

end

function newWorldNeuralBtn:isOnwerAlliance()
    local allianceId = self.m_cityInfo:getProperty("m_aArea_id")
    local selfTerritoryId = utils.getTerritoryId()
    return selfTerritoryId == allianceId
end 

function newWorldNeuralBtn:clickAttack( ... )
    local function doMarch()
      --  WorldController:call("openMarchDeploy", self.cityIndex, 1)
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodBattle)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and (not self:isOnwerAlliance()) then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
    self:closeTile()
end


function newWorldNeuralBtn:clickScout()
	local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and (not self:isOnwerAlliance()) then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

function newWorldNeuralBtn:Rally()
	local playerInfo = GlobalData:call("getPlayerInfo")
	if playerInfo == nil then
		playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	end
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
        AllianceManager:call("openAllianceMassView", self.cityIndex)
        self:closeTile()
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doRally))
    else
        doRally()
    end
end

function newWorldNeuralBtn:clickRally()
	
	local playerInfo = GlobalData:call("getPlayerInfo")
	if playerInfo == nil then
        MyPrint("NeutralTowerTilePopup:clickAllianceRally playerInfo is nil")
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


function newWorldNeuralBtn:clickSurpport()
    local function doSupport()
        YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.NEUTRAL_OP, 0)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doSupport))
    else
        doSupport()
    end
end

function newWorldNeuralBtn:onClickInfo() -- 详情  

    local view = Drequire("game.NewWorldNeural.NewWorldNeuralDetails"):create({
        luaMap = self.m_luaMap,
        cityInfo = self.m_cityInfo,
    })
    if view then
        PopupViewController:addPopupView(view)
    end
   self:closeTile()
    -- 有驻军时显示详情 
end







 --[[********************************************************************************************
 * onClickTroop -- 部队详情                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function newWorldNeuralBtn:onClickTroop( ... )
    -- SoundController:call("playEffects", Music_Sfx_click_button)
    
    local view = Drequire("game.NewWorldNeural.NewWorldNeuralinfoView"):create(self.m_luaMap,self.cityIndex)
    if view then
        PopupViewController:addPopupView(view)
    end
     
    -- local uuid      = ""
    -- local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")

    -- for k, v in pairs(marchInfo) do
    --     if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
    --         uuid = v:getProperty("uuid")

    --         if v:getProperty("teamUid") ~= "" then
    --             uuid = v:getProperty("teamUid")
    --         end
    --     end
    -- end

    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    -- dict:setObject(CCString:create(uuid), "uuid")
    -- dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    -- LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

--[[********************************************************************************************
* closeTile -- 关闭菜单                                                                         *
*                                                                                             *
*=============================================================================================]]
function newWorldNeuralBtn:closeTile()
   self = tolua.cast(self, "NewBaseTileLuaInfo")
   self:call("closeThis")
end

function newWorldNeuralBtn:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

function newWorldNeuralBtn:checkWarnTips(warningTips)
    -- 聚落之战战斗不破罩
    local ClashSettlementController = require("game.WelfareIntegrate.ClashSettlement.ClashSettlementController").getInstance()
    local protectCoverEft = ClashSettlementController:checkProtectCover()
    if protectCoverEft then
        local m_allianceResInfo  = self.m_cityInfo:getProperty("m_allianceResourceTileInfo")  
        local _type =  m_allianceResInfo:getProperty("type")
        if _type >= 18 and _type <= 24 then
            warningTips = ""
        end
    end
    return warningTips
end

