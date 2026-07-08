integrateShadowTile = class("integrateShadowTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function integrateShadowTile:create( index )
    local tile = integrateShadowTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function integrateShadowTile:ctor(index)
    self.cityIndex = index
end

function integrateShadowTile:initView( index )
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

function integrateShadowTile:onEnter()
    registerScriptObserver(self, self.refreshView, "GET_WORLD_DETAIL_CMD_BACK")

    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function integrateShadowTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function integrateShadowTile:refreshView(param)
    if not param then return end

    local bossData = param:objectForKey("data")
    if bossData then
        WorldBossController:call("updateBossInfoOutsideWorld", bossData)
    end
    
    bossData = dictToLuaTable(bossData)
    if bossData == nil then
        return
    end
    self:setVisible(true)
    self.bossType = atoi(bossData.type)
    self.bossId = bossData.id
    self.attackTimes = atoi(bossData.attacktimes)
    self.killTimes = atoi(bossData.killtimes)
    self.joinRewardRemainNum = atoi(bossData.joinRewardRemainNum)
    self.joinRewardTime = atoi(bossData.joinRewardTime) / 1000
    self.nextMarchTime = atoi(bossData.nextMarchTime) / 1000
    self.marchNum = atoi(bossData.marchNum)
    self.isGetJoinReward = (bossData.isGetJoinReward == "1")
    self.lastAttackTimes = atoi(bossData.last_attack_times)
    self.isJoin = (bossData.isJoin == "1")
    -- dump(data, "refreshView")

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
        local bInfo = WorldBossController:call("getBossInfoByType", self.bossType)
        local bossInfo = bInfo:getProperty("m_bossInfo")
        if bossInfo:getProperty("m_BossState") == 1 then
            self:call("setButtonCount", 3)
            setCallBack(getLang("170008"), 2, self.rank, TileButtonState.ButtonBossRank)
            setCallBack(getLang("52045088"), 1, self.information, TileButtonState.ButtonShadowDragon)
            setCallBack(getLang("108723"), 3, self.attack, TileButtonState.ButtonMarch)
        else
            self:call("setButtonCount", 2)
            setCallBack(getLang("170008"), 2, self.rank, TileButtonState.ButtonBossRank)
            setCallBack(getLang("103992"), 3, self.collect, TileButtonState.ButtonMarch)
        end
    end
end

function integrateShadowTile:information()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.bossId == "930027" then
        local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillView").new(self.bossId, self.killTimes)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillViewOld").new(self.bossId, self.killTimes)
        PopupViewController:addPopupView(view)
    end
    

    self:closeTile()
end

function integrateShadowTile:attack()
    local bInfo = WorldBossController:call("getBossInfoByType", self.bossType)
    if not bInfo then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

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
    
    if self.lastAttackTimes == 0 then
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

    local now = getTimeStamp()
    local remain = self.nextMarchTime - now
    if remain > 0 then
        if remain < 60 then
            LuaController:flyHint("", "", getLang("52045107", remain))
        else
            local min = math.floor(remain / 60)
            LuaController:flyHint("", "", getLang("52045103", min))
        end
        return
    end

    if self.marchNum > 0 then
        LuaController:flyHint("", "", getLang("52045106"))
        self:closeTile()
        return
    end

    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodWorldBoss)
    self:closeTile()
end

function integrateShadowTile:collect()
    local bInfo = WorldBossController:call("getBossInfoByType", self.bossType)
    if not bInfo then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    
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

    if not self.isJoin then
        LuaController:flyHint("", "", getLang("52045110"))
        return 
    end

    local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
    local staminaCost = tolua.cast(bInfo, "WorldBossBaseInfo"):call("getStamineCost")
    if stamina < staminaCost then
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, dict, "137565")
	    PopupViewController:addPopupInView(view)

        return
    end

    if self.isGetJoinReward then
        LuaController:flyHint("", "", getLang("52045104"))
        return 
    end

    if self.joinRewardRemainNum <= 0 then
        LuaController:flyHint("", "", getLang("52045105"))
        return
    end

    if self.marchNum > 0 then
        LuaController:flyHint("", "", getLang("52045106"))
        self:closeTile()
        return
    end

    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodShadowDragonBoss)
    self:closeTile()
end

function integrateShadowTile:rank()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowRankView").new(self.bossId, self.bossType)
    PopupViewController:addPopupInView(view)

    self:closeTile()
end

function integrateShadowTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
