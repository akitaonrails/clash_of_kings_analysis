ExpeditionSuperMineTile = class("ExpeditionSuperMineTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function ExpeditionSuperMineTile:create( index )
    local tile = ExpeditionSuperMineTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function ExpeditionSuperMineTile:ctor(index)
    self.cityIndex = index
end

function ExpeditionSuperMineTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    dump(self.luaMap)

    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")

    self.ownerType = self:getOwnerType()
    self:refreshView()
    self:checkTip()

    return true
end

function ExpeditionSuperMineTile:checkTip()
    local now = GlobalData:call("getTimeStamp")
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local luaType = self.cityInfo:getProperty("luaType")
    local memory = (luaType == WorldCityType.expedition_super_mine) and "ExpeditionSuperMineTip" or "ExpeditionSuperMineSubTip"
    local markTime = CCUserDefault:sharedUserDefault():getIntegerForKey(memory .. uid, 0)
    if now > markTime then
        local tomorrowTime = GlobalDataCtr.getTomorrowTime()
        CCUserDefault:sharedUserDefault():setIntegerForKey(memory .. uid, tomorrowTime)
        CCUserDefault:sharedUserDefault():flush()
        
        local memoryTip = (luaType == WorldCityType.expedition_super_mine) and getLang("600117") or getLang("600118")
        local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(memoryTip)
	    PopupViewController:addPopupView(view)
    end
end

function ExpeditionSuperMineTile:getOwnerType()
    local ownerType = PlayerType.PlayerNone 
    local function func( marchInfo )
        if marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
                and marchInfo:getProperty("endPointIndex") == self.cityIndex
        then
            ownerType = marchInfo:getProperty("ownerType")
            return false
        end

        return true
    end
    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    return ownerType
end

function ExpeditionSuperMineTile:getHasOccupyed()
    local hasOccupyed = false
    local function func( marchInfo)
        local targetType = marchInfo:getProperty("targetType")
        if (targetType == WorldCityType.expedition_super_mine 
            or targetType == WorldCityType.expedition_super_mine_sub)
            and marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf 
            and marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
        then
            hasOccupyed = true
            return false
        end

        return true
    end
    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    return hasOccupyed
end

function ExpeditionSuperMineTile:onEnterFrame()
    if self.dataBack then
        local now = WorldController:call("getTime")
        local duration = now - self.occupyStartTime + 500
        local currentLoad = math.floor(self.occupySpeed * duration / 1000)

        local load = math.min(self.troopMax, self.resSum)
        if load == 0 then load = self.resSum end
        if currentLoad >= load and self.resSum ~= 0 then
            self:closeTile()
        end

        self:call("setTitleString", CC_CMDITOA(self.resSum - currentLoad))
    end
end

function ExpeditionSuperMineTile:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")

    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()

    self.entryId = self:getScheduler():scheduleScriptFunc(function(dt)  self:onEnterFrame(dt) end, 1, false)
end

function ExpeditionSuperMineTile:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entryId)
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function ExpeditionSuperMineTile:addNameNode()
    local node = self:call("getNode", 6)
    if node then
        local parent = node:getParent()
        local nameNode = cc.Node:create()
        nameNode:setPosition(0, -84)
        nameNode:setTag(666)
        nameNode:setAnchorPoint(ccp(0, 0))

        parent:removeChildByTag(666)
        parent:addChild(nameNode)

        local bg = CCLoadSprite:createSprite("name_bg.png")
        nameNode:addChild(bg)

        local playerName = self.cityInfo:getProperty("playerName")
        local playerAbbr = self.cityInfo:getProperty("leagueAsn")

        local owner = ""
        if playerAbbr == "" then
            owner = playerName
        else
            owner = "(" .. playerAbbr .. ")" .. playerName
        end

        local color = cc.c3b(255, 255, 255)
        local crossServerId = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
        if atoi(self.srcServer) > 0 then 
            owner = owner .. "#" .. self.srcServer 
            if crossServerId ~= self.srcServer then color = cc.c3b(255, 0, 0) end
        end

        local label = cc.Label:createWithSystemFont(owner, "Helvetica", 18, cc.size(0, 0))
        label:setColor(color)
        nameNode:addChild(label)
    end
end

function ExpeditionSuperMineTile:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then return end
    dump(data,"@@ ExpeditionSuperMineTile")

    self.dataBack = true

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then return end

    self.resType = atoi(data.rt) 
    self.ownUid = data.uid
    self.troopMax = atoi(data.q)
    self.occupySpeed = atoi(data.spd)
    self.occupyStartTime = atoi(data.sdt)
    self.occupyEndTime = atoi(data.occupyEndTime)
    self.srcServer = atoi(data.srcServer)

    if self.ownerType ~= PlayerType.PlayerNone and self.ownerType ~= PlayerType.PlayerSelf then 
        self:addNameNode() 
    end

    --初始采集的资源
    self.collect = atoi(data.col)
    self.resSum = atoi(data.tq)
    self.cityInfo:call("setResourceNum", self.resSum)

    local resIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(self.resType), "icon")
    self:call("setTitleIcon", resIcon .. ".png")
    
    self.tileData = data
    self:onEnterFrame()
end

function ExpeditionSuperMineTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if self.ownerType ~= PlayerType.PlayerNone then
        self:call("setButtonCount", 2)
        setCallBack(getLang("600071"), 2, self.information, TileButtonState.ButtonInformation) -- 108730=说明
        setCallBack(getLang("600073"), 3, self.detail, TileButtonState.ButtonExpeditionDetail) -- 4514023=详情
    else
        self:call("setButtonCount", 2)
        setCallBack(getLang("600071"), 2, self.information, TileButtonState.ButtonInformation) -- 108730=说明
        setCallBack(getLang("600072"), 3, self.occupy, TileButtonState.ButtonOccupy) -- 108720=占领
    end
end

function ExpeditionSuperMineTile:information()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("600093"))
	PopupViewController:addPopupView(view)
    
    self:closeTile()
end

function ExpeditionSuperMineTile:detail()
    if self.dataBack then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local uid = playerInfo:getProperty("uid")
        local allianceInfo = playerInfo:getProperty("allianceInfo")
        local allianceId = allianceInfo:getProperty("uid")

        local viewPath = "game.fortress.superMine.ExpeditionSuperMineView"
        
        if self.ownerType == PlayerType.PlayerSelf then
            viewPath = "game.fortress.superMine.ExpeditionSuperMineSelf"
        elseif self.ownerType == PlayerType.PlayerAlliance then
            viewPath = "game.fortress.superMine.ExpeditionSuperMineAlly"
        else
            viewPath = "game.fortress.superMine.ExpeditionSuperMineEnemy"
        end

        local view = Drequire(viewPath):create(self.cityIndex, self.tileData)
        PopupViewController:addPopupView(view)

        self:closeTile()
    -- else
    --     --173279=服务器暂时无法响应，请稍后再试
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("173279"))
    end
end

function ExpeditionSuperMineTile:occupy()
    if self.dataBack then
        --是否已经占领了超级矿
        local hasOccupyed = self:getHasOccupyed()
        if hasOccupyed then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("600106"))
        else
            WorldController:call("openMarchDeploy", self.cityIndex, 1)
        end

        self:closeTile()
    end
end

function ExpeditionSuperMineTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
