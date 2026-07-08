COSDoanteSoldireTowerTile = class("COSDoanteSoldireTowerTile",function()
        return NewBaseTileLuaInfo:call("create")
    end
)
COSDoanteSoldireTowerTile.__index = COSDoanteSoldireTowerTile

function COSDoanteSoldireTowerTile:create(cityIndex)
    local view = COSDoanteSoldireTowerTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end
function COSDoanteSoldireTowerTile:initView(cityIndex)

    self.cityInfo = nil
    self.cityIndex = cityIndex
    cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    local function onNodeEvent(event)
        MyPrint("COSDoanteSoldireTowerTile:onNodeEvent event is "..tostring(event))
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

function COSDoanteSoldireTowerTile:refreshView(params)
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("COSDoanteSoldireTowerTile:refreshView")
    self.m_playerInfo = GlobalData:call("getPlayerInfo")
    if self.m_playerInfo == nil then
        MyPrint("COSDoanteSoldireTowerTile:refreshView playerInfo is nil")
        return
    end

    -- if self.m_playerInfo:getProperty("crossFightSrcServerId") == -1 then
    --     return
    -- end
    self:call("setButtonCount", 4)

    self:call("setButtonName", 4, _lang("108724"))
    self:call("setButtonState", 4, TileButtonState.ButtonCOSSoldireInfo)
    local function callback() self:clickSoldireInfo() end
    self:call("setButtonCallback", 4, cc.CallFunc:create(callback))
    self:call("setButtonName", 2, _lang("182168"))
    self:call("setButtonState", 2, TileButtonState.ButtonCOSDonateSoldire)
    local function callback1() self:clickDonateSoldire() end
    self:call("setButtonCallback", 2, cc.CallFunc:create(callback1))
    self:call("setButtonName", 3, _lang("182160"))
    self:call("setButtonState", 3, TileButtonState.ButtonCOSMainView)
    local function callback2() self:clickCOSMainView() end
    self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))

    self:call("setButtonName", 5, _lang("550039"))
    self:call("setButtonState", 5, TileButtonState.ButtonRecall)
    local function callback3() self:callBackSoldier() end
    self:call("setButtonCallback", 5, cc.CallFunc:create(callback3))
end

function COSDoanteSoldireTowerTile:clickSoldireInfo()   
    local lua_path = "game.activity.CallOfSoldiresAct.COSDonateSoldireInfoView"
    package.loaded[lua_path] = nil
    Drequire(lua_path)
    local COSDonateSoldireInfoView = Drequire(lua_path):create()
    PopupViewController:call("addPopupView", COSDonateSoldireInfoView)
    self:closeTile()
end

function COSDoanteSoldireTowerTile:clickDonateSoldire()
    if not isCrossServerNow() then
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, 32)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()
    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create("25"), "battleType")
    -- dict:setObject(CCString:create("OpenCOSActBattleView"), "name")
    -- LuaController:call("openPopViewInLua", dict)
    -- self:closeTile()
end

function COSDoanteSoldireTowerTile:clickCOSMainView()
    COSDataController.getInstance():fireEventRef("openUIInWorld")
    self:closeTile()
end

function COSDoanteSoldireTowerTile:onEnter()
    local function onRefresh( ref )
        self:refreshView(ref)
        MyPrint("COSDoanteSoldireTowerTile:onRefresh GET_WORLD_DETAIL_CMD_BACK")
    end
    self = tolua.cast(self, "cc.Node")
    local handler = self:registerHandler(onRefresh)
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_WORLD_DETAIL_CMD_BACK")
end

function COSDoanteSoldireTowerTile:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function COSDoanteSoldireTowerTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function COSDoanteSoldireTowerTile:callBackSoldier()
    local view = Drequire("game.activity.CallOfSoldiresAct.COSDonateSoldireTipsView"):create2()
    if view then
        PopupViewController:addPopupView(view)
    end
    self:closeTile()
end