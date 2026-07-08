-- 地块数据结构：
-- state       A/D建筑状态 对应KingdomMiracleManager的KingdomMiracleState
-- owner       A/D建筑归属方服务器id
-- grid        A/D建筑地格范围
-- updatetime  A/D建筑值增减结束时间戳

local KingdomMiracleManager = require("game.KingdomMiracle.KingdomMiracleManager")

KingdomBuildingTile = class("KingdomBuildingTile",function()
        return NewBaseTileLuaInfo:call("create")
    end
)
KingdomBuildingTile.__index = KingdomBuildingTile

function KingdomBuildingTile:create(cityIndex)
    local view = KingdomBuildingTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end
function KingdomBuildingTile:initView(cityIndex)

    self.cityInfo = nil
    self.cityIndex = cityIndex
    cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "kingdom_building_miracle") == false and CCCommonUtilsForLua:call("isFunOpenByKey", "AD_building") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return false
    end

    local function onNodeEvent(event)
        MyPrint("KingdomBuildingTile:onNodeEvent event is "..tostring(event))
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

function KingdomBuildingTile:refreshView(params)
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("KingdomBuildingTile:refreshView")
    local tileServerId = self.cityInfo:getProperty("tileServerId") -- 地块所属服务器ID
    local inSelfServer = WorldController:call("isInSelfServer", tileServerId) -- 地块是否为当前服务器
    self.m_playerInfo = GlobalData:call("getPlayerInfo")
    if self.m_playerInfo == nil then
        MyPrint("KingdomBuildingTile:refreshView playerInfo is nil")
        return
    end

    self.m_selfSrcServerId = self.m_playerInfo:getProperty("selfServerId")
    if self.m_playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
        self.m_selfSrcServerId = self.m_playerInfo:getProperty("crossFightSrcServerId")
    end
    MyPrint("KingdomBuildingTile:refreshView selfSrcServerId is "..tostring(self.m_selfSrcServerId))

    if inSelfServer == false then
        self:call("setButtonCount", 1)
        self:call("setButtonName", 1, getLang("115331"))
        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
        local function callback() self:clickInformation() end
        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
    else
        local dataMap = self.cityInfo:call("getLuaMap")
        dump(dataMap, "KingdomBuildingTile:refreshView dump dataMap ")
        if dataMap == nil then
            self:call("setButtonCount", 1)
            self:call("setButtonName", 1, getLang("115331"))
            self:call("setButtonState", 1, TileButtonState.ButtonInformation)
            local function callback() self:clickInformation() end
            self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
        else
            local state = KingdomMiracleState.Initing
            if dataMap.state ~= nil then
                state = tonumber(dataMap.state)
            end
            
            if state == KingdomMiracleState.Defending then
                if WorldController:call("isSelfMarchAtCityIndex", self.cityIndex) == "" then
                    self:call("setButtonCount", 3)
                    self:call("setButtonName", 2, getLang("115331"))
                    self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                    local function callback() self:clickInformation() end
                    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                    self:call("setButtonName", 1, getLang("164820"))
                    self:call("setButtonState", 1, TileButtonState.ButtonSkill)
                    local function callback1() self:clickSkill() end
                    self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                    self:call("setButtonName", 3, getLang("115333"))
                    self:call("setButtonState", 3, TileButtonState.ButtonStation)
                    local function callback2() self:clickStation() end
                    self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
                else
                    self:call("setButtonCount", 4)
                    self:call("setButtonName", 2, getLang("115331"))
                    self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                    local function callback() self:clickInformation() end
                    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                    self:call("setButtonName", 5, getLang("164820"))
                    self:call("setButtonState", 5, TileButtonState.ButtonSkill)
                    local function callback1() self:clickSkill() end
                    self:call("setButtonCallback", 5, cc.CallFunc:create(callback1))
                    self:call("setButtonName", 4, getLang("115333"))
                    self:call("setButtonState", 4, TileButtonState.ButtonStation)
                    local function callback2() self:clickStation() end
                    self:call("setButtonCallback", 4, cc.CallFunc:create(callback2))
                    self:call("setButtonName", 3, getLang("108725"))
                    self:call("setButtonState", 3, TileButtonState.ButtonGoHome)
                    local function callback3() self:clickGoHome() end
                    self:call("setButtonCallback", 3, cc.CallFunc:create(callback3))
                end
            elseif state == KingdomMiracleState.Creating or state == KingdomMiracleState.Protecting then
                self:call("setButtonCount", 1)
                self:call("setButtonName", 1, getLang("115331"))
                self:call("setButtonState", 1, TileButtonState.ButtonInformation)
                local function callback() self:clickInformation() end
                self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
            end
        end
    end
end

function KingdomBuildingTile:clickInformation()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local state = KingdomMiracleState.Initing
    local dataMap = self.cityInfo:call("getLuaMap")
    if dataMap ~= nil and dataMap.state ~= nil then
        state = tonumber(dataMap.state)
    end

    if state == KingdomMiracleState.Initing or state == KingdomMiracleState.Fixing or state == KingdomMiracleState.Destroying then
        return
    elseif state == KingdomMiracleState.Creating or state == KingdomMiracleState.Protecting then

    else

    end

    local dataTable = {}
    dataTable.uuid = dataMap.uuid
    dataTable.type = dataMap.type
    dataTable.cityIndex = self.cityIndex
    dataTable.state = state
    dataTable.canFightMiracle = self:canFightMiracle()
    local lua_path = "game.KingdomMiracle.KingdomADView"
    package.loaded[lua_path] = nil
    require(lua_path)
    local adView = require(lua_path):create(dataTable)
    PopupViewController:addPopupInView(adView)

    self:closeTile()
end

function KingdomBuildingTile:clickStation()
    local canFightMiracle = self:canFightMiracle()
    if canFightMiracle ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", canFightMiracle)
        return
    end
    local buildingType = KingdomBuildingType.KingdomAttBuilding
    local dataMap = self.cityInfo:call("getLuaMap")
    if dataMap ~= nil and dataMap.type ~= nil then
        buildingType = tonumber(dataMap.type)
    end

    YuanJunTipView:call("openYuanYunView", self.cityIndex, buildingType, 0)
    self:closeTile()
end

function KingdomBuildingTile:clickSkill()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end
    local state = KingdomMiracleState.Initing
    local dataMap = self.cityInfo:call("getLuaMap")
    if dataMap ~= nil and dataMap.state ~= nil then
        state = tonumber(dataMap.state)
    end
    if state == KingdomMiracleState.Initing or state == KingdomMiracleState.Fixing or state == KingdomMiracleState.Destroying then
        return
    end
    local dataTable = {}
    dataTable.uuid = dataMap.uuid
    dataTable.type = dataMap.type
    local lua_path = "game.KingdomMiracle.KingdomADSkillView"
    package.loaded[lua_path] = nil
    require(lua_path)
    local adView = require(lua_path):create(dataTable)
    PopupViewController:addPopupInView(adView)

    self:closeTile()
end

function KingdomBuildingTile:clickGoHome()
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

function KingdomBuildingTile:onEnter()
end

function KingdomBuildingTile:onExit()
end

function KingdomBuildingTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function KingdomBuildingTile:canFightMiracle()
    if self.m_selfSrcServerId == self.m_playerInfo:getProperty("selfServerId") then
        return ""
    end

    local kingdomMiracleInfo = KingdomMiracleManager.getKingdomMiracleInfo(KingdomBuildingType.KingdomMiracle)
    dump(kingdomMiracleInfo, "KingdomMiracleTile:dump kingdomMiracleInfo")
    -- 自己的王国奇迹是否处于未解锁状态 或者 归属权未夺回 需要弹出提示
    if kingdomMiracleInfo ~= nil then
        local state = KingdomMiracleState.Initing
        if kingdomMiracleInfo.state ~= nil then
            state = tonumber(kingdomMiracleInfo.state)
        end
        local owner = tileServerId
        if kingdomMiracleInfo.owner ~= nil then
            owner = tonumber(kingdomMiracleInfo.owner)
        end

        local state = KingdomMiracleState.Initing
        if state == KingdomMiracleState.Creating or state == KingdomMiracleState.Initing then
            return tostring(getLang("165092"))
        elseif owner ~= self.m_selfSrcServerId then
            return tostring(getLang("165090"))
        end
    end
    return ""
end