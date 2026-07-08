DuelTile = class("DuelTile", 
    function()
        return NewBaseTileLuaInfo:call("create")
    end
)

function DuelTile:create( index )
    local tile = DuelTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function DuelTile:ctor(index)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.cityIndex = index
    self:call("setCityIndex", index)
    self.cityInfo = self:call("getCityInfo")
    self.luaMap = self.cityInfo:call("getLuaMap")
    
    -- 开启时间
    self.openTime = atoi(self.luaMap.st) / 1000
    -- 报名结束时间
    self.applyEndTime = atoi(self.luaMap.t2) / 1000
    -- 选人结束时间
    self.selectEndTime = atoi(self.luaMap.t3) / 1000
    -- 战斗结束时间(配兵结束时间)
    self.endTime = atoi(self.luaMap.et) / 1000
  
end

function DuelTile:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function DuelTile:initView( index )
    if self:call("initTile", true) == false then return false  end
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:setVisible(false)
    -- self:refreshView()

    return true
end

function DuelTile:refreshView(params)
    self:setVisible(true)
    if params then
        self.detailData = dictToLuaTable(params)
        -- 是否报名
        self.apply = (self.detailData.apply == "1")
        -- 能否报名
        self.canApply = (self.detailData.canApply == "1")
        if self.canApply == false then self.apply = false end
        -- 是否能出战
        self.canFight = (self.detailData.canFight == "1")
    end

    local isCpatain = self.ctrl:isCaptainMe()

    local now = GlobalData:call("getTimeStamp")

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    
    if now < self.openTime then
        self:call("setButtonCount", 1)
        setCallBack(getLang("110076"), 1, self.history, TileButtonState.ButtonInformation) 
    elseif self.openTime <= now and now < self.applyEndTime then
        self:call("setButtonCount", 2)
        setCallBack(getLang("110076"), 2, self.history, TileButtonState.ButtonInformation) 
        if self.apply then
            setCallBack(getLang("45000234"), 3, self.applyFunc, TileButtonState.ButtonInformation) 
        else
            setCallBack(getLang("45000218"), 3, self.applyFunc, TileButtonState.ButtonInformation) 
        end

        if not self.canApply then self:call("setButtonEnable", 3, false) end
    elseif self.applyEndTime <= now and now < self.selectEndTime then
        if isCpatain then
            self:call("setButtonCount", 2)
            setCallBack(getLang("110076"), 2, self.history, TileButtonState.ButtonInformation) 
            setCallBack(getLang("45000235"), 3, self.select, TileButtonState.ButtonInformation) 
        else
            self:call("setButtonCount", 1)
            setCallBack(getLang("110076"), 1, self.history, TileButtonState.ButtonInformation) 
        end
    elseif self.selectEndTime <= now and now < self.endTime then
        if self.canFight then
            self:call("setButtonCount", 2)
            setCallBack(getLang("110076"), 2, self.history, TileButtonState.ButtonInformation) 
            setCallBack(getLang("45000236"), 3, self.config, TileButtonState.ButtonMarch) 
        else
            self:call("setButtonCount", 1)
            setCallBack(getLang("110076"), 1, self.history, TileButtonState.ButtonInformation) 
        end
    else
        self:call("setButtonCount", 1)
        setCallBack(getLang("110076"), 1, self.history, TileButtonState.ButtonInformation) 
    end
end

function DuelTile:applyHandler(params)
    local data = dictToLuaTable(params)
    self.apply = (data.apply == "1")
    self:refreshView()
end

function DuelTile:onEnter()
    registerScriptObserver(self, self.refreshView, "GET_WORLD_DETAIL_CMD_BACK")
    registerScriptObserver(self, self.applyHandler, "msg.craft.duelApply")
    local cmd = Drequire("game.command.WorldDetailCommand"):create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send() 
end

function DuelTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    unregisterScriptObserver(self, "msg.craft.duelApply")
end

function DuelTile:applyFunc()
    if self.canApply then
        self.ctrl:duelApply(self.cityIndex, not self.apply)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000776"))
    end
end

function DuelTile:getHasMarch()
    local hasMarch= false
    local function func( marchInfo)
        local targetType = marchInfo:getProperty("targetType")
        if targetType == WorldCityType.craft_duel
            and marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf 
        then
            hasMarch = true
            return false
        end

        return true
    end
    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    return hasMarch
end

function DuelTile:config()
    local hasMarch = self:getHasMarch()
    if hasMarch then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000361"))
    else
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
        self:closeTile()
    end
end

function DuelTile:select()
    local view = Drequire("game.worldCraft.duel.SelectView"):create(self.cityIndex, self.detailData)
    if view then
        PopupViewController:addPopupView(view)
    end
    self:closeTile()
end

function DuelTile:history()
    local view = Drequire("game.worldCraft.duel.HistoryView"):create(self.cityIndex, self.detailData)
    if view then
        PopupViewController:addPopupView(view)
    end
    self:closeTile()
end

function DuelTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
