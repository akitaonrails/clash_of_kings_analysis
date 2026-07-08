ScoutTile = class("ScoutTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function ScoutTile:create( index )
    local tile = ScoutTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function ScoutTile:ctor(index)
    self.cityIndex = index
end

function ScoutTile:initView( index )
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
    self:refreshView()

    return true
end


function ScoutTile:onEnter()
    -- registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")

    -- local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    -- local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    -- cmd:send()

    -- self.entryId = self:getScheduler():scheduleScriptFunc(function(dt)  self:onEnterFrame(dt) end, 1, false)
end

function ScoutTile:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.entryId)
    -- unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end


function ScoutTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    self:call("setButtonCount", 2)
    setCallBack(getLang("600071"), 2, self.information, TileButtonState.ButtonInformation) -- 108730=说明
    setCallBack(getLang("108539"), 3, self.scout, TileButtonState.ButtonScout) -- 108539=侦查
end

function ScoutTile:information()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("650183"))
	PopupViewController:addPopupView(view)
    
    self:closeTile()
end

function ScoutTile:scout()
    SoundController:call("playEffects", Music_Sfx_click_button)

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local myUid = playerInfo:getProperty("uid")
    if self.luaMap.htuid == myUid then
        WorldController:call("openScoutView", self.cityIndex) 
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("650182", self.luaMap.htname))
    end
    self:closeTile()
end

function ScoutTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
