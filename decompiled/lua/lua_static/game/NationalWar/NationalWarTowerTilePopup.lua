
NationalWarTowerTilePopup = class("NationalWarTowerTilePopup", 
    function()
        return NewBaseTileLuaInfo:call("create")
    end
)

local PeaceTime = 0
local WarTime = 1
local WarWaiting = 2

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarTowerTilePopup:create( index )
    local ret = NationalWarTowerTilePopup.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function NationalWarTowerTilePopup:initView( index )
    Dprint("@@ NationalWarTowerTilePopup:initView".. tostring(index))
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    Dprint("cityInfo", cityInfo)
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo
    self.m_state = PeaceTime

    self.m_luaMap = cityInfo:call("getLuaMap")
    dump(self.m_luaMap, "NationalWarTowerTilePopup")
    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    Dprint("NationalWarTowerTilePopup:initView finish")
    return true
end

function NationalWarTowerTilePopup:initNodeEvent()
    local function onNodeEvent(event)
        Dprint("@@ onNodeEvent",event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function NationalWarTowerTilePopup:onEnter()
   
end

function NationalWarTowerTilePopup:onExit()
    
end

function NationalWarTowerTilePopup:refreshView()

    local playerInfo = GlobalData:call("getPlayerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")


    local function isSelfBuilding(playerName, allianceId)
        if playerInfo:call("isInAlliance") then
            return allianceInfo:getProperty("uid") == allianceId
        else
            dump(playerName, "playerNameplayerName1")
            dump(playerInfo:getProperty("name"), "playerNameplayerName2")
            return playerInfo:getProperty("name") == playerName
        end

        return false
    end

    local allianceId = self.m_cityInfo:getProperty("allianceId")
    local playerName = self.m_cityInfo:getProperty("playerName")
    self.buildIsOccupy = (playerName ~= nil and playerName ~= "")

    self.type = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(self.m_luaMap.configId), "type")

    local selfBuild = isSelfBuilding(playerName, allianceId) or false
    local tileServerId = self.m_cityInfo:getProperty("tileServerId")

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if WorldController:call("isInSelfServer", tileServerId) then
        local st = self.m_luaMap.st
        local et = self.m_luaMap.et
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        local state = 0
        if now < tonumber(st) then
            state = PeaceTime
        elseif now >= tonumber(st) and now < tonumber(et) then
            state = WarTime
        else 
            state = WarWaiting
        end
        self.m_state = state
        if state == WarWaiting then
            self:setNotOpenTimeButtons(setCallBack)
        elseif state == PeaceTime then
            self:setPeaceTimeButtons(setCallBack)
        else
            if selfBuild then
                if self:isNationalWarWarTimeOccupy() then
                    self:setPeaceTimeButtons(setCallBack)
                else
                    self:setDefenderWarTimeButtons(setCallBack)
                end
            else
                if self:isNationalWarWarTimeOccupy() then
                    self:setPeaceTimeButtons(setCallBack)
                else
                    self:setAttackerWarTimeButtons(setCallBack)
                end
            end
        end
    else
        self:setPeaceTimeButtons(setCallBack)
    end
end

function NationalWarTowerTilePopup:isNationalWarWarTimeOccupy()
    local isOccupy = false;
    if self.m_luaMap.ekos and tonumber(self.m_luaMap.ekos) > 0 and self.m_luaMap.ost and tonumber(self.m_luaMap.ost) > 0 and self.m_luaMap.oet and tonumber(self.m_luaMap.oet) > 0 and self.type ~= "3" then --圣坛才有占领时长
        local timeNow = WorldController:call("getInstance"):call("getTime") / 1000
        if timeNow > tonumber(self.m_luaMap.oet) then -- 占领时间已经满足
            isOccupy = true;
        end
    end
    return isOccupy;
end

function NationalWarTowerTilePopup:setNotOpenTimeButtons( setCallBack )
    Dprint("setNotOpenTimeButtons")
    self:call("setButtonCount", 1)
    setCallBack(getLang("110076"), 1, self.onInfoClick, TileButtonState.ButtonInformation)
end

function NationalWarTowerTilePopup:setPeaceTimeButtons( setCallBack )
    Dprint("setPeaceTimeButtons")
    self:call("setButtonCount", 1)
    setCallBack(getLang("110076"), 1, self.onInfoClick, TileButtonState.ButtonInformation)
end

function NationalWarTowerTilePopup:setAttackerWarTimeButtons( setCallBack )
    Dprint("setAttackerWarTimeButtons")
    local watchTowerEnabel = FunBuildController:call("isExistBuildByTypeLv", 417000, 2)
    local rallyPos = 4
    if watchTowerEnabel and self.buildIsOccupy then
        self:call("setButtonCount", 4)
        setCallBack(getLang("108722"), 5, self.onClickScout, TileButtonState.ButtonScout)
    else
        self:call("setButtonCount", 3)
        rallyPos = 1
    end
    setCallBack(getLang("110076"), 2, self.onInfoClick, TileButtonState.ButtonInformation)
    setCallBack(getLang("108723"), 3, self.onClickAttack, TileButtonState.ButtonMarch)
    setCallBack(getLang("108726"), rallyPos, self.onClickRally, TileButtonState.ButtonRally)
end

function NationalWarTowerTilePopup:setDefenderWarTimeButtons( setCallBack )
    Dprint("setDefenderWarTimeButtons")

    self:call("setButtonCount", 4)
    setCallBack(getLang("110076"), 2, self.onInfoClick, TileButtonState.ButtonInformation)
    setCallBack(getLang("108728"), 3, self.onClickSurpport, TileButtonState.ButtonSupport)
    setCallBack(getLang("110067"), 4, self.onClickRally, TileButtonState.ButtonRally)
    setCallBack(getLang("108724"), 5, self.onClickTroop, TileButtonState.ButtonViewTroop)
end

function NationalWarTowerTilePopup:onInfoClick( ... )
    local detailsView = Drequire("game.NationalWar.NationalWarBuffTowerDetailView"):create(self.m_luaMap.configId, self.cityIndex, self.m_state)
    PopupViewController:addPopupInView(detailsView)
end

function NationalWarTowerTilePopup:onClickScout( ... )
    SoundController:call("playEffects", Music_Sfx_click_button)

    local warningTips = ToolController:call("getBeforeBattleWarning")
    local function scout() 
        WorldController:call("openScoutView", self.cityIndex) 
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:show(warningTips, scout)
    else
        scout()
    end
end

function NationalWarTowerTilePopup:onClickAttack( ... )
    local function march()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(march))
    else
        march()
    end
end

function NationalWarTowerTilePopup:onClickRally( ... )
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        MyPrint("NationalWarTowerTilePopup:clickAllianceRally playerInfo is nil")
        return
    end

    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then return end

    local function rally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function NationalWarTowerTilePopup:onClickSurpport( ... )
    SoundController:call("playEffects", Music_Sfx_click_button)
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.nationalwar_buff_building, 0)
    self:closeTile()
end

function NationalWarTowerTilePopup:onClickTroop( ... )
    SoundController:call("playEffects", Music_Sfx_click_button)
    
    local uuid = ""
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, v in pairs(marchInfo) do
        if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
            uuid = v:getProperty("uuid")

            if v:getProperty("teamUid") ~= "" then
                uuid = v:getProperty("teamUid")
            end
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    dict:setObject(CCString:create(uuid), "uuid")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

function NationalWarTowerTilePopup:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
