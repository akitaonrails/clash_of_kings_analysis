integrateMonetTile = class("integrateMonetTile", 
    function()
        return NewBaseTileLuaInfo:call("create")
    end)

function integrateMonetTile:create( index )
    local tile = integrateMonetTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function integrateMonetTile:ctor(index)
    self.cityIndex = index
end

function integrateMonetTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")

    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:setVisible(false)

    return true
end

function integrateMonetTile:onEnter()
    registerScriptObserver(self, self.refreshView, "GET_WORLD_DETAIL_CMD_BACK")

    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function integrateMonetTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function integrateMonetTile:refreshView(param)
    if not param then return end

    self:setVisible(true)
    local data = dictToLuaTable(param)

    local bossData = param:objectForKey("data")
    if bossData then
        WorldBossController:call("updateBossInfoOutsideWorld", bossData)
    end

    bossData = dictToLuaTable(bossData)
    self.bossType = atoi(bossData.type)
    self.bossId = bossData.id
    self.attacktimes = atoi(bossData.attacktimes)

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    local tileServerId = self.cityInfo:getProperty("tileServerId")
    if not WorldController:call("isInSelfServer", tileServerId) or isCrossServerNow() then
        self:call("setButtonCount", 1)
        setCallBack(getLang("52045088"), 1, self.information, TileButtonState.ButtonShadowDragon)
    else
        self:call("setButtonCount", 3)
        setCallBack(getLang("170008"), 2, self.rank, TileButtonState.ButtonBossRank)
        setCallBack(getLang("52045088"), 1, self.information, TileButtonState.ButtonShadowDragon)
        setCallBack(getLang("108726"), 3, self.rally, TileButtonState.ButtonMarch)
    end
end

function integrateMonetTile:information()
    local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillView").new(self.bossId, self.attacktimes)
    PopupViewController:addPopupView(view) 

    self:closeTile()
end

function integrateMonetTile:rally()
    local isInAlliance = PlayerInfoController:isInAlliance()
    if not isInAlliance then 
        LuaController:flyHint("", "", getLang("52045504"))
        return  
    end

    local bInfo = WorldBossController:call("getBossInfoByType", self.bossType)
    if not bInfo then return end

    local castalLimit = bInfo:getProperty("castalLimit")
    local castalLevel = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv") 
    if castalLevel < castalLimit then
        if castalLimit > 30 then
            LuaController:flyHint("", "", getLang("152415", castalLimit - 30))
        else
            LuaController:flyHint("", "", getLang("152413", castalLimit))
        end
        return 
    end
    
    local leftTimes = WorldBossController:call("getBossLeftAttackTimes", self.bossType)
    if leftTimes <= 0 then
        LuaController:flyHint("", "", getLang("103991"))
        return 
    end

    local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
    local staminaCost = tolua.cast(bInfo, "WorldBossBaseInfo"):call("getStamineCost")
    if stamina < staminaCost then
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, dict, "137565")
	    PopupViewController:addPopupInView(view)
        return
    end

    AllianceManager:call("openAllianceMassView", self.cityIndex)
    self:closeTile()
end

function integrateMonetTile:rank()
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "name")
    local view = Drequire("game.WelfareIntegrate.monet.integrateMonetRankView").new(getLang(name))
    PopupViewController:addPopupInView(view)

    self:closeTile()
end

function integrateMonetTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
