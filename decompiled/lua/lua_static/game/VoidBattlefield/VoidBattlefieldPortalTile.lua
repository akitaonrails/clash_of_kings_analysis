VoidBattlefieldPortalTile = class("VoidBattlefieldPortalTile",function()
        return NewBaseTileLuaInfo:call("create")
    end
)
VoidBattlefieldPortalTile.__index = VoidBattlefieldPortalTile

function VoidBattlefieldPortalTile:create(cityIndex)
    local view = VoidBattlefieldPortalTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end
function VoidBattlefieldPortalTile:initView(cityIndex)

    self.cityInfo = nil
    self.cityIndex = cityIndex
    cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    local function onNodeEvent(event)
        MyPrint("VoidBattlefieldPortalTile:onNodeEvent event is "..tostring(event))
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self = tolua.cast(self, "cc.Node")
    self:registerScriptHandler(onNodeEvent)

    self = tolua.cast(self, "NewBaseTileLuaInfo")
    -- self:call("getTileInfoDetail")
    self:call("addToParent")
    self:refreshView(nil)
    return true
end

function VoidBattlefieldPortalTile:refreshView(params)
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("VoidBattlefieldPortalTile:refreshView")
    self.m_playerInfo = GlobalData:call("getPlayerInfo")
    if self.m_playerInfo == nil then
        MyPrint("VoidBattlefieldPortalTile:refreshView playerInfo is nil")
        return
    end

    -- if self.m_playerInfo:getProperty("crossFightSrcServerId") == -1 then
    --     return
    -- end
    self:call("setButtonCount", 3)

    self:call("setButtonName", 1, _lang("4514000"))
    self:call("setButtonState", 1, TileButtonState.ButtonVoidBattlefield)
    local function callback() self:clickVoidPortal() end
    self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
    self:call("setButtonName", 2, _lang("4514001"))
    self:call("setButtonState", 2, TileButtonState.ButtonVoidPortal)
    local function callback1() self:clickVoidBattlefield() end
    self:call("setButtonCallback", 2, cc.CallFunc:create(callback1))
    self:call("setButtonName", 3, _lang("4514002"))
    self:call("setButtonState", 3, TileButtonState.ButtonVoidMap)
    local function callback2() self:clickVoidMap() end
    self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
end

function VoidBattlefieldPortalTile:clickVoidPortal()   
    local lua_path = "game.VoidBattlefield.VoidBattlefieldDeclareWarView"
    package.loaded[lua_path] = nil
    require(lua_path)
    local VoidBattlefieldDeclareWarView = require(lua_path):create()
    PopupViewController:call("addPopupInView", VoidBattlefieldDeclareWarView)
    self:closeTile()
end

function VoidBattlefieldPortalTile:clickVoidBattlefield()
    local lua_path = "game.VoidBattlefield.VoidBattlefieldMainView"
    package.loaded[lua_path] = nil
    require(lua_path)
    local VoidBattlefieldMainView = require(lua_path):create()
    PopupViewController:call("addPopupInView", VoidBattlefieldMainView)
    self:closeTile()
end

function VoidBattlefieldPortalTile:clickVoidMap()
    local view = Drequire("game.VoidBattlefield.VoidBattlefieldWorldMapView"):create(1)
	if view then
		PopupViewController:addPopupInView(view)
	end
    self:closeTile()
end

function VoidBattlefieldPortalTile:onEnter()
    local function onRefresh( ref )
        self:refreshView(ref)
        MyPrint("VoidBattlefieldPortalTile:onRefresh GET_WORLD_DETAIL_CMD_BACK")
    end
    self = tolua.cast(self, "cc.Node")
    local handler = self:registerHandler(onRefresh)
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_WORLD_DETAIL_CMD_BACK")
    MyPrint("VoidBattlefieldPortalTile:onEnter registerScriptObserver")
end

function VoidBattlefieldPortalTile:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function VoidBattlefieldPortalTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end