-- 地块数据结构：

NeutralResourceTilePopup = class("NeutralResourceTilePopup",function()
        return NewBaseTileLuaInfo:call("create")
    end
)
NeutralResourceTilePopup.__index = NeutralResourceTilePopup

ActivityNowState = 
{
    nowStateInit = 0, -- 初始
    nowStatePreFight = 1, -- 刷新争夺
    nowStateFight = 2, -- 争夺
    nowStatePreCarry = 3, -- 刷新采集
    nowStateCarry = 4 -- 采集
}

function NeutralResourceTilePopup:create(cityIndex)
    local view = NeutralResourceTilePopup.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end
function NeutralResourceTilePopup:initView(cityIndex)

    self.cityInfo = nil
    self.cityIndex = cityIndex
    cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    local function onNodeEvent(event)
        MyPrint("NeutralResourceTilePopup:onNodeEvent event is "..tostring(event))
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self = tolua.cast(self, "cc.Node")
    self:registerScriptHandler(onNodeEvent)

    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("getTileInfoDetail")
    self:call("addToParent")
    self:refreshView(nil)
    return true
end

function NeutralResourceTilePopup:refreshView(params)
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("NeutralResourceTilePopup:refreshView")
    local dataMap = self.cityInfo:call("getLuaMap")
    dump(dataMap, "NeutralResourceTilePopup:refreshView dump dataMap ")

    self.m_load = 0
    if dataMap ~= nil and dataMap.id ~= nil then
        local resId = tostring(dataMap.id)
        local resType = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "type"))
        local itemId = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "goods"))
        local count = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "num"))
        self.m_load = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "load"))
        if resType == 2 then -- 资源矿
            local pic = CCCommonUtilsForLua:call("getResourceIconByType", itemId)
            self:call("setTitleIcon", pic)
            self:call("setTitleString", tostring(count))
            -- self:call("setTitleColor", cc.c3b(0,0,0))
        elseif resType == 1 then -- 道具矿
            local pic = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
            self:call("setTitleIcon", pic)
            self:call("setTitleString", "X"..tostring(count))
            -- self:call("setTitleColor", cc.c3b(0,0,0))
        end
    end

    if dataMap == nil then
        self:call("setButtonCount", 1)
        self:call("setButtonName", 1, getLang("115331"))
        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
        local function callback() self:clickInformation() end
        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
    else
        local watchTowerEnabel = FunBuildController:call("isExistBuildByTypeLv", 417000, 2) -- 417000瞭望塔
        local ownerType = WorldController:call("getCityOwnerTypeByIndex", self.cityIndex)
        MyPrint("ownerType is "..tostring(ownerType))
        if ownerType == PlayerType.PlayerNone then
            self:call("setButtonCount", 2)
            self:call("setButtonName", 2, getLang("115331"))
            self:call("setButtonState", 2, TileButtonState.ButtonInformation)
            local function callback() self:clickInformation() end
            self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
            self:call("setButtonName", 3, getLang("108720"))
            self:call("setButtonState", 3, TileButtonState.ButtonOccupy)
            local function callback1() self:clickMarch() end
            self:call("setButtonCallback", 3, cc.CallFunc:create(callback1))
        elseif ownerType == PlayerType.PlayerAlliance then
            self:call("setButtonCount", 2)
            self:call("setButtonName", 2, getLang("115331"))
            self:call("setButtonState", 2, TileButtonState.ButtonInformation)
            local function callback() self:clickInformation() end
            self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
            self:call("setButtonName", 3, getLang("108721"))
            self:call("setButtonState", 3, TileButtonState.ButtonProfile)
            local function callback1() self:clickProfile() end
            self:call("setButtonCallback", 3, cc.CallFunc:create(callback1))
        elseif ownerType == PlayerType.PlayerOther then
            if watchTowerEnabel then
                self:call("setButtonCount", 3)
                self:call("setButtonName", 2, getLang("115331"))
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback() self:clickInformation() end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 1, getLang("108722"))
                self:call("setButtonState", 1, TileButtonState.ButtonScout)
                local function callback1() self:clickScout() end
                self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                self:call("setButtonName", 3, getLang("108723"))
                self:call("setButtonState", 3, TileButtonState.ButtonMarch)
                local function callback3() self:clickMarch() end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback3))
            else
                self:call("setButtonCount", 2)
                self:call("setButtonName", 2, getLang("115331"))
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback() self:clickInformation() end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 3, getLang("108723"))
                self:call("setButtonState", 3, TileButtonState.ButtonMarch)
                local function callback2() self:clickMarch() end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            end
        elseif ownerType == PlayerType.PlayerSelf then
            self:call("setButtonCount", 2)
            self:call("setButtonName", 2, getLang("115331"))
            self:call("setButtonState", 2, TileButtonState.ButtonInformation)
            local function callback() self:clickInformation() end
            self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
            self:call("setButtonName", 3, getLang("108725"))
            self:call("setButtonState", 3, TileButtonState.ButtonGoHome)
            local function callback2() self:clickGoHome() end
            self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            
        end
    end
end

function NeutralResourceTilePopup:clickInformation()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local ownerType = WorldController:call("getCityOwnerTypeByIndex", self.cityIndex)
    MyPrint("ownerType is "..tostring(ownerType))

    local lua_path = ""
    if ownerType == PlayerType.PlayerSelf then
        lua_path = "game.NeutralLand.NeutralResourceDetailView"
    else
        lua_path = "game.NeutralLand.NeutralResourcePopView"
    end
    package.loaded[lua_path] = nil
    require(lua_path)
    local view = require(lua_path):create(self.cityIndex)
    PopupViewController:call("addPopupView", view)

    self:closeTile()
end

function NeutralResourceTilePopup:clickGoHome()
    local worldmap = WorldMapView:call("instance")
    if worldmap == nil then
        return nil
    end

    local marchUuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
    if marchUuid ~= "" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(marchUuid), "marchId")
        worldmap:call("afterMarchCancel", dict)
    end
    self:closeTile()
end

function NeutralResourceTilePopup:clickScout()
    local function scout()
        WorldController:call("openScoutView", self.cityIndex)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(scout))
    else
        scout()
    end
    self:closeTile()
end

function NeutralResourceTilePopup:clickMarch()
    local function march()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
    end
    -- 判断负重
    local totalLoad = 0
    local mainCityLv = FunBuildController:call("getMainCityLv")
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    local tempData = CCCommonUtilsForLua:getGroupByKey("sp_load")
    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local aimPoint = WorldController:call("getPointByIndex", self.cityIndex)
    local ownerType = WorldController:call("getCityOwnerTypeByIndex", self.cityIndex)
    local cityType = cityInfo:getProperty("luaType")
    local neutralState = ActivityController:call("getInstance"):getProperty("m_neutralState")
    -- MyPrint("34435566432324",NeutralLandManager.checkIsInSaveZone(aimPoint), cityType, neutralState == ActivityNowState.nowStateCarry, aimPoint.x,aimPoint.y)
    local ownerType = WorldController:call("getCityOwnerTypeByIndex", self.cityIndex)
    if NeutralLandManager.checkIsInSaveZone(selfPoint) and not NeutralLandManager.checkIsInSaveZone(aimPoint) and neutralState == ActivityNowState.nowStateCarry and ownerType ~= PlayerType.PlayerOther and GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_NEUTRAL_LAND then -- 如果当前不在安全区，目标在安全区
        YesNoDialog:show(getLang("165826")) -- 165826=您不能在安全区内采集非安全区资源。
    elseif NeutralLandManager.checkIsInSaveZone(selfPoint) and not NeutralLandManager.checkIsInSaveZone(aimPoint) and neutralState == ActivityNowState.nowStateCarry and ownerType == PlayerType.PlayerOther and GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_NEUTRAL_LAND then
        YesNoDialog:show(getLang("165824")) -- 165824=您不能在安全区内对其他领主进行攻击。
    elseif NeutralLandManager.checkIsInSaveZone(aimPoint) and cityType == WorldCityType.NeutralLand_Resource and neutralState == ActivityNowState.nowStateCarry and ownerType == PlayerType.PlayerOther and GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_NEUTRAL_LAND then 
        YesNoDialog:show(getLang("165827")) -- 165827=您不能对安全区内其他领主采集的矿产发动攻击。
    -- elseif NeutralLandManager.checkIsInSaveZone(aimPoint) and cityType == WorldCityType.NeutralLand_Resource and neutralState == ActivityNowState.nowStateCarry and ownerType ~= PlayerType.PlayerOther then 
    --     YesNoDialog:show(getLang("165824")) -- 165824=您不能在安全区内对其他领主进行攻击。
    else
        for key,value in pairs(tempData) do
            if tonumber(key) % 100 == mainCityLv then
                totalLoad = value.load
            end
        end
        totalLoad = (100 + NeutralLandManager.m_addLoad) / 100 * totalLoad

        if NeutralLandManager.m_curLoad + self.m_load > totalLoad then
            YesNoDialog:call("show", getLang("165163"), cc.CallFunc:create(march))
        end

        local warningTips = ToolController:call("getBeforeBattleWarning")
        if warningTips ~= "" and ownerType == PlayerType.PlayerOther then
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(march))
        else
            march()
        end
    end
    self:closeTile()
end

function NeutralResourceTilePopup:clickProfile()
    if self.m_uuid == nil then
        return
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(tostring(self.m_uuid)), "uid")
    LuaController:call("openPopViewInLua", dict)
end

function NeutralResourceTilePopup:onEnter()
    local function onRefresh( ref )
        self:dataBack(ref)
        MyPrint("NeutralResourceTilePopup:onRefresh GET_WORLD_DETAIL_CMD_BACK")
    end
    self = tolua.cast(self, "cc.Node")
    local handler = self:registerHandler(onRefresh)
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_WORLD_DETAIL_CMD_BACK")
    MyPrint("NeutralResourceTilePopup:onEnter registerScriptObserver")
end

function NeutralResourceTilePopup:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function NeutralResourceTilePopup:dataBack(dict)
    if dict == nil then
        return
    end

    local tbl = dictToLuaTable(params)
    if tbl == nil then
        return
    end

    dump(tbl, "NeutralResourceTilePopup:dataBack dump data ")
end

function NeutralResourceTilePopup:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end