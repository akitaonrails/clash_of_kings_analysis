-- 地块数据结构：
-- owner       哨塔归属方服务器id
-- allianceid  哨塔归属方联盟id
-- grid        哨塔占地格数
-- itemid      哨塔配置表id
-- point       哨塔index
-- uuid        哨塔uuid
-- worldid     中立地带最初归属
-- configId    哨塔NPC配置ID(如果为空则表明哨塔内没有NPC)

NeutralTowerTilePopup = class("NeutralTowerTilePopup",function()
        return NewBaseTileLuaInfo:call("create")
    end
)
NeutralTowerTilePopup.__index = NeutralTowerTilePopup

function NeutralTowerTilePopup:create(cityIndex)
    local view = NeutralTowerTilePopup.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end
function NeutralTowerTilePopup:initView(cityIndex)

    self.cityInfo = nil
    self.cityIndex = cityIndex
    cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "neutral_server_fight") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return false
    end

    if NeutralLandManager.m_state ~= NeutralLandState.NeutralLandFight then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("165212"))
        return false
    end

    local function onNodeEvent(event)
        MyPrint("NeutralTowerTilePopup:onNodeEvent event is "..tostring(event))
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

function NeutralTowerTilePopup:refreshView(params)
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("NeutralTowerTilePopup:refreshView")
    self.m_playerInfo = GlobalData:call("getPlayerInfo")
    if self.m_playerInfo == nil then
        MyPrint("NeutralTowerTilePopup:refreshView playerInfo is nil")
        return
    end

    if self.m_playerInfo:getProperty("crossFightSrcServerId") == -1 then
        return
    end
    self.m_selfSrcServerId = self.m_playerInfo:getProperty("crossFightSrcServerId")
    MyPrint("NeutralTowerTilePopup:refreshView selfSrcServerId is "..tostring(self.m_selfSrcServerId))
    self.m_allianceId = self.m_playerInfo:call("getAllianceId")
    MyPrint("NeutralTowerTilePopup:refreshView alliance is"..tostring(self.m_allianceId))

    local tileServerId = self.cityInfo:getProperty("tileServerId")
    local dataMap = self.cityInfo:call("getLuaMap")
    dump(dataMap, "NeutralTowerTilePopup:refreshView dump dataMap ")
    MyPrint("NeutralTowerTilePopup:refreshView inSelfServer "..tostring(inSelfServer))
    if dataMap == nil then
        self:call("setButtonCount", 1)
        self:call("setButtonName", 1, getLang("115331"))
        self:call("setButtonState", 1, TileButtonState.ButtonInformation)
        local function callback() self:clickInformation() end
        self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
    else
        local owner = tileServerId
        if dataMap.owner ~= nil then
            owner = tonumber(dataMap.owner)
        end

        local ownerAlliance = ""
        if dataMap.allianceid ~= nil then
            ownerAlliance = dataMap.allianceid
        end

        local configId = ""
        if dataMap.configId ~= nil then
            configId = dataMap.configId
        end

        local haveMarchAtIndex = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
        local selfAttack = false
        if ownerAlliance == "" and ownerAlliance == self.m_allianceId and haveMarchAtIndex == "" then
            selfAttack = true
        end
        local watchTowerEnabel = FunBuildController:call("isExistBuildByTypeLv", 417000, 2) -- 417000瞭望塔
        if configId ~= "" then
            watchTowerEnabel = false
        end
        if owner ~= self.m_selfSrcServerId or ownerAlliance ~= self.m_allianceId or selfAttack or configId ~= "" then
            if watchTowerEnabel then
                self:call("setButtonCount", 4)

                self:call("setButtonName", 2, getLang("115331"))
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback() self:clickInformation() end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 5, getLang("108722"))
                self:call("setButtonState", 5, TileButtonState.ButtonScout)
                local function callback1() self:clickScout() end
                self:call("setButtonCallback", 5, cc.CallFunc:create(callback1))
                self:call("setButtonName", 4, getLang("108726"))
                self:call("setButtonState", 4, TileButtonState.ButtonRally)
                local function callback2() self:clickAllianceRally() end
                self:call("setButtonCallback", 4, cc.CallFunc:create(callback2))
                self:call("setButtonName", 3, getLang("108723"))
                self:call("setButtonState", 3, TileButtonState.ButtonMarch)
                local function callback3() self:clickMarch() end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback3))
            else
                self:call("setButtonCount", 3)

                self:call("setButtonName", 2, getLang("115331"))
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback() self:clickInformation() end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 1, getLang("108726"))
                self:call("setButtonState", 1, TileButtonState.ButtonRally)
                local function callback1() self:clickAllianceRally() end
                self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                self:call("setButtonName", 3, getLang("108723"))
                self:call("setButtonState", 3, TileButtonState.ButtonMarch)
                local function callback2() self:clickMarch() end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            end
        else
            if WorldController:call("isSelfMarchAtCityIndex", self.cityIndex) ~= "" then
                self:call("setButtonCount", 3)

                self:call("setButtonName", 2, getLang("115331"))
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback() self:clickInformation() end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 1, getLang("108728"))
                self:call("setButtonState", 1, TileButtonState.ButtonSupport)
                local function callback1() self:clickSupport() end
                self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
                self:call("setButtonName", 3, getLang("108725"))
                self:call("setButtonState", 3, TileButtonState.ButtonGoHome)
                local function callback2() self:clickGoHome() end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            else
                self:call("setButtonCount", 2)

                self:call("setButtonName", 2, getLang("115331"))
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback() self:clickInformation() end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 3, getLang("108728"))
                self:call("setButtonState", 3, TileButtonState.ButtonSupport)
                local function callback2() self:clickSupport() end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            end
        end
    end
end

function NeutralTowerTilePopup:clickInformation()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local lua_path = "game.NeutralLand.NeutralTowerDetailView"
    package.loaded[lua_path] = nil
    require(lua_path)
    local NeutralTowerDetailView = require(lua_path):create(self.cityIndex)
    PopupViewController:call("addPopupInView", NeutralTowerDetailView)
    self:closeTile()
end

function NeutralTowerTilePopup:clickSupport()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.NeutralLand_Tower, 0)
    self:closeTile()
end

function NeutralTowerTilePopup:clickGoHome()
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

function NeutralTowerTilePopup:clickScout()  
    local function scout()
        WorldController:call("openScoutView", self.cityIndex)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and not CCCommonUtilsForLua:isFunOpenByKey("neutral_attack_protect_tower") then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(scout))
    else
        scout()
    end
    self:closeTile()
end

function NeutralTowerTilePopup:clickMarch()
    local function march()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and not CCCommonUtilsForLua:isFunOpenByKey("neutral_attack_protect_tower") then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(march))
    else
        march()
    end
    self:closeTile()
end

function NeutralTowerTilePopup:clickAllianceRally()
    if self.m_playerInfo == nil then
        MyPrint("NeutralTowerTilePopup:clickAllianceRally playerInfo is nil")
        return
    end

    if not self.m_playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end
    local dataMap = self.cityInfo:call("getLuaMap")
    if dataMap == nil or dataMap.owner == nil then
        return
    end
    local owner = tonumber(dataMap.owner)
    if owner == self.m_selfSrcServerId then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(""))
    end

    local function rally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and not CCCommonUtilsForLua:isFunOpenByKey("neutral_attack_protect_tower") then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function NeutralTowerTilePopup:onEnter()
    local function onRefresh( ref )
        self:refreshView(ref)
        MyPrint("NeutralTowerTilePopup:onRefresh GET_WORLD_DETAIL_CMD_BACK")
    end
    self = tolua.cast(self, "cc.Node")
    local handler = self:registerHandler(onRefresh)
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_WORLD_DETAIL_CMD_BACK")
    MyPrint("NeutralTowerTilePopup:onEnter registerScriptObserver")
end

function NeutralTowerTilePopup:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function NeutralTowerTilePopup:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end