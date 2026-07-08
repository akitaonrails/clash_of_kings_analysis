SuperCampsiteRallyTilePanel = class("SuperCampsiteRallyTilePanel", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SuperCampsiteRallyTilePanel:create( index )
    local tile = SuperCampsiteRallyTilePanel.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SuperCampsiteRallyTilePanel:ctor(index)
    self.cityIndex = index
    self.superCampCtl = Drequire("game.Battlefield.SuperCampController").getInstance()
end

function SuperCampsiteRallyTilePanel:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end
    self.m_luaMap = cityInfo:call("getLuaMap")
    self.cityInfo = cityInfo
    self.superCampCtl:reqCityInfo(cityInfo:getProperty("parentCityIndex"), cityInfo:getProperty("tileServerId"))
    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")

    XEvtTimer:on("SuperCampController.lastAttackTimes.changed", function()
        self:refreshLastAttackTimes()
    end)
    self:createExtNode()
    self:refreshView()

    return true
end

function SuperCampsiteRallyTilePanel:onCleanup()
    XEvtTimer:off("SuperCampController.lastAttackTimes.changed")
end

function SuperCampsiteRallyTilePanel:onEnter(  )
	self:onEnterFrame()
	-- self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
	-- 	self:onEnterFrame()
	-- end, 1, false))
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.onEnterFrame)
end

function SuperCampsiteRallyTilePanel:onExit(  )
    if self.entry then
        --self:getScheduler():unscheduleScriptEntry(self.entry)
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SuperCampsiteRallyTilePanel:onEnterFrame()
    local now = WorldController:call("getInstance"):call("getTime")
    if atoi(self.m_luaMap.resetTime) > now and self.timeLbl then
        local leftTime = CC_SECTOA((atoi(self.m_luaMap.resetTime)-now)/1000)
        self.timeLbl:setString(getLang("10010017", leftTime))
    end
end

function SuperCampsiteRallyTilePanel:createExtNode()
    self:call("setBgContentSize", 500, 300)
    local extNode = cc.Node:create()
    local lineSpr = CCLoadSprite:call("createSprite", "fengexian.png")
    lineSpr:setScaleX(0.8)
    self.timeLbl = cc.Label:create()
    self.timeLbl:setString("")
    self.timeLbl:setColor(cc.c3b(255,0,0))
    self.timeLbl:setSystemFontSize(18)
    extNode:addChild(lineSpr)
    extNode:addChild(self.timeLbl)
    lineSpr:setPositionY(-225)
    self.timeLbl:setPositionY(-273)
    self:call("addNewNodeToRootNode", extNode)
end

function SuperCampsiteRallyTilePanel:refreshView()
    if self.cityInfo == nil then
        return
    end

    local idxArr = {2, 1, 3}
    -- 联盟标记自动设置
    self:call("setButtonCount", 3)
    -- self:call("setButtonName", 1, getLang("165832"))
    self:call("setButtonName", idxArr[1], getLang("165832"))    -- 详情
    self:call("setButtonName", idxArr[2], getLang("681452"))    -- 奖励说明
    self:call("setButtonName", idxArr[3], getLang("163000"))    -- 超级集结

    -- self:call("setButtonState", 1, TileButtonState.ButtonInformation)
    self:call("setButtonState", idxArr[1], TileButtonState.ButtonInformation)
    self:call("setButtonState", idxArr[2], TileButtonState.ButtonBarracks_Reward)
    self:call("setButtonState", idxArr[3], TileButtonState.ButtonRally)

    self:call("setButtonCallback", idxArr[1], cc.CallFunc:create(function ()
        self:clickBtnDetail()
    end))
    self:call("setButtonCallback", idxArr[2], cc.CallFunc:create(function ()
        self:clickBtnReward()
    end))
    self:call("setButtonCallback", idxArr[3], cc.CallFunc:create(function ()
        self:clickBtnSuperRally()
    end))
    -- local times = Drequire("game.Battlefield.SuperCampController").getInstance():getLastAttackTimes()
    self:refreshLastAttackTimes()
end

function SuperCampsiteRallyTilePanel:refreshLastAttackTimes()
    local times = self:getAttackTimes()
    if times and times > 0 then
        self:call("setAllianceString", getLang("101702", tostring(times)))
        self:call("setAlliancePosition", cc.p(0, -245))
    else
        self:call("setAllianceString", "")
    end
end

function SuperCampsiteRallyTilePanel:clickBtnDetail()
    self:closeTile()
    local view = nil
    local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "super_camp_reward", "k2") 
    if self.m_luaMap.level == k2 then
        view = Drequire("game.CivFortress.Barrack.SuperCampSpecialDetailView"):create(self.m_luaMap)
    else 
        if CCCommonUtilsForLua:isFunOpenByKey("super_camp_extra_reward")  then
            view = Drequire("game.CivFortress.Barrack.SuperCampDetailViewNew"):create(self.m_luaMap)
        else
            view = Drequire("game.CivFortress.Barrack.SuperCampDetailView"):create(self.m_luaMap)
        end
    end
  
    if view then
        PopupViewController:addPopupView(view)
    end
end

function SuperCampsiteRallyTilePanel:clickBtnReward()

    local playerInfo = self.cityInfo:call("getPlayerInfo")
    local type = playerInfo:getProperty("type")
   if CCCommonUtilsForLua:isFunOpenByKey("super_camp_extra_reward") then
      local view = Drequire("game.CivFortress.Barrack.SuperCampRewardViewNew"):create(self.m_luaMap, type ~= PlayerType.PlayerNone)
      PopupViewController:addPopupView(view)
   else
      local view = Drequire("game.CivFortress.Barrack.SuperCampRewardView"):create(self.m_luaMap, type ~= PlayerType.PlayerNone)
      PopupViewController:addPopupView(view)
   end


    
    self:closeTile()
end

function SuperCampsiteRallyTilePanel:clickBtnSuperRally()
    if not self:checkAttackTimesEnough() then
        return
    end
	-- local playerInfo = GlobalData:call("getPlayerInfo")
	-- if playerInfo == nil then
    --     MyPrint("SuperCampsiteRallyTilePanel:clickBtnSuperRally playerInfo is nil")
    --     return
    -- end

    -- if not playerInfo:call("isInAlliance") then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
    --     return
    -- end

    local teamCount = atoi(self.superCampCtl.teamCount)
    if teamCount > 0 then
        self:closeTile()
        local function fun(  )
            self:doSuperRally()
        end
        --661002=领主大人，该单位已有{0}支集结军团。\n确定继续集结进攻吗？
        YesNoDialog:call("show", getLang("661002", teamCount), cc.CallFunc:create(fun))
        return
    end

    self:doSuperRally()
end

function SuperCampsiteRallyTilePanel:doSuperRally()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end
    local view = Drequire("game.CivFortress.CivFortressSuperRallyView"):create(self.cityIndex)
    if view then
        PopupViewController:addPopupView(view)
    end

    self:closeTile()
end

function SuperCampsiteRallyTilePanel:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function SuperCampsiteRallyTilePanel:getAttackTimes()
    local times = self.superCampCtl:getLastAttackTimes()
    return atoi(times)
end

function SuperCampsiteRallyTilePanel:checkAttackTimesEnough()
    local times = self:getAttackTimes()
    if times < 1 then
        local function Confirm() self:openItemGetView() end
        local function Cancel() end
        YesNoDialog:call("showYesNoFun", getLang("101532"), cc.CallFunc:create(Confirm), getLang("confirm"), cc.CallFunc:create(Cancel), getLang("cancel_btn_label"))
    else
        return true
    end
end

function SuperCampsiteRallyTilePanel:openItemGetView()
    local itemId = self.superCampCtl:getMarchItemId() -- "36000011"   -- 超级营地道具
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(itemId)
    if view then
        PopupViewController:call("addPopupView", view)
    end
end
