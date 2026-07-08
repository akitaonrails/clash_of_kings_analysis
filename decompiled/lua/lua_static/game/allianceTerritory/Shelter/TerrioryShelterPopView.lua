-- 联盟庇护所弹出圈
TerrioryShelterPopView = class("TerrioryShelterPopView",function()
    return NewBaseTileLuaInfo:call("create")
end
)

function TerrioryShelterPopView.create( index )
    local ret = TerrioryShelterPopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function TerrioryShelterPopView:initView( index )
    self.atCtrl = require("game.allianceTerritory.AllianceTerritoryController").getInstance()
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo

    local luaMap = cityInfo:call("getLuaMap")
    self.m_luaMap = luaMap
    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshViewNew()
    return true
end

function TerrioryShelterPopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function TerrioryShelterPopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function TerrioryShelterPopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function TerrioryShelterPopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then return end

    local territory = ref:objectForKey("territory")
    if territory then
        self.m_cityInfo:call("updateAllTerrInfo", territory)
    end    
end

-- 屏蔽攻击援护所功能
function TerrioryShelterPopView:refreshViewNew()
    self.inSelfServer = WorldController:call("isInSelfServer", self.m_cityInfo:getProperty("tileServerId"))
    if self.inSelfServer == false then
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
        return 
    end

    local areaAid = self.m_cityInfo:getProperty("m_aArea_id")
    local m_allianceId = PlayerInfoController:getAllianceId() 

    self.isMyAlliance = false
    if areaAid ~= "" and areaAid == m_allianceId then
        self.isMyAlliance = true
    end

    local state = atoi(self.m_luaMap["state"])
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    
    if self.isMyAlliance then     
        if state == AAreaState.Astate_BeforeBuild then
            self:call("setButtonCount", 2)
            setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
        elseif state == AAreaState.Astate_Building then
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
                setCallBack(getLang("108725"), 1, self.goHome, TileButtonState.ButtonGoHome)
            else
                self:call("setButtonCount", 2)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
            end
        elseif state == AAreaState.Astate_Garrison then
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome)
                setCallBack(getLang("624833"), 4, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)
            else
                self:call("setButtonCount", 2)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("624833"), 3, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)
            end

            if self.atCtrl:getFunStatusByName(WorldCityType.tile_shelter, "collect") then
                local function callback() self:allianceBuildStore() end
                self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
            end
        else
            self:call("setButtonCount", 2)
            setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("624833"), 3, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)

            if self.atCtrl:getFunStatusByName(WorldCityType.tile_shelter, "collect") then
                local function callback() self:allianceBuildStore() end
                self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
            end          
        end
    else
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation) 
    end
end

function TerrioryShelterPopView:refreshView()
    self.inSelfServer = WorldController:call("isInSelfServer", self.m_cityInfo:getProperty("tileServerId"))
    if self.inSelfServer == false then
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
        return 
    end

    local areaAid = self.m_cityInfo:getProperty("m_aArea_id")
    local m_allianceId = PlayerInfoController:getAllianceId() 

    self.isMyAlliance = false
    if areaAid ~= "" and areaAid == m_allianceId then
        self.isMyAlliance = true
    end

    local state = atoi(self.m_luaMap["state"])
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if self.isMyAlliance then     
        if state == AAreaState.Astate_BeforeBuild then
            self:call("setButtonCount", 2)
            setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
        elseif state == AAreaState.Astate_Building then
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
                setCallBack(getLang("108725"), 1, self.goHome, TileButtonState.ButtonGoHome)
            else
                self:call("setButtonCount", 2)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
            end
        elseif state == AAreaState.Astate_Garrison then
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                self:call("setButtonCount", 4)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("115333"), 3, self.build, TileButtonState.ButtonStation)
                setCallBack(getLang("108725"), 4, self.goHome, TileButtonState.ButtonGoHome)
                setCallBack(getLang("624833"), 5, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)
            else
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("115333"), 2, self.build, TileButtonState.ButtonStation)
                setCallBack(getLang("624833"), 3, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)
            end

            if self.atCtrl:getFunStatusByName(WorldCityType.tile_shelter, "collect") then
                local function callback() self:allianceBuildStore() end
                self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
            end
        elseif state == AAreaState.Astate_UnGarrison then
            self:call("setButtonCount", 3)
            setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("115333"), 2, self.build, TileButtonState.ButtonStation)
            setCallBack(getLang("624833"), 3, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)

            if self.atCtrl:getFunStatusByName(WorldCityType.tile_shelter, "collect") then
                local function callback() self:allianceBuildStore() end
                self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
            end
        elseif state == AAreaState.Astate_Damaged then
            self:call("setButtonCount", 3)
            setCallBack(getLang("624833"), 1, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)
            setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("115334"), 3, self.build, TileButtonState.ButtonRepair)
        elseif state == AAreaState.Astate_FixIng then
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                self:call("setButtonCount", 4)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("115334"), 3, self.build, TileButtonState.ButtonRepair)
                setCallBack(getLang("108725"), 1, self.goHome, TileButtonState.ButtonGoHome)
                setCallBack(getLang("624833"), 4, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)
            else
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("115334"), 3, self.build, TileButtonState.ButtonRepair)
                setCallBack(getLang("624833"), 1, self.donateSoldier, TileButtonState.ButtonAllianceShelterDonate)
            end
        elseif state == AAreaState.Astate_Destroy then
            self:call("setButtonCount", 3)
            setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("108723"), 3, self.March, TileButtonState.ButtonMarch)
            setCallBack(getLang("108726"), 1, self.Rally, TileButtonState.ButtonRally)
        else
            self:call("setButtonCount", 1)
            setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)              
        end
    else
        self:call("setButtonCount", 4)
        setCallBack(getLang("108722"), 1, self.Scout, TileButtonState.ButtonScout)   
        setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
        setCallBack(getLang("108723"), 3, self.March, TileButtonState.ButtonMarch)
        setCallBack(getLang("108726"), 4, self.Rally, TileButtonState.ButtonRally)
    end
end

function TerrioryShelterPopView:donateSoldier()
    local view = Drequire("game.allianceTerritory.Shelter.TerrioryShelterDonateInfoView"):create(self.cityIndex)
	PopupViewController:addPopupInView(view)
    self:closeTile()
end

function TerrioryShelterPopView:allianceBuildStore()
    local cityType = self.m_cityInfo:getProperty("luaType")
    AllianceManager:call("getInstance"):call("storeAllianceBuilding", tostring(self.m_luaMap["uid"]), cityType)
    self:closeImmediately()
end

function TerrioryShelterPopView:build()
    local cityType = self.m_cityInfo:getProperty("luaType")
    YuanJunTipView:call("openYuanYunView", self.cityIndex, cityType, 1)
    self:closeTile()
end

function TerrioryShelterPopView:information()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TerritoryInfoDetailView"), "name")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "index")
    LuaController:call("openPopViewInLua", dict)
    self:closeTile()
end

function TerrioryShelterPopView:goHome()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:closeTile()
end

-- 侦查
function TerrioryShelterPopView:Scout()
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

-- 攻击
function TerrioryShelterPopView:March()
	local function doMarch()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
    self:closeTile()
end

-- 集结
function TerrioryShelterPopView:Rally()
	local playerInfo = GlobalData:call("getPlayerInfo")
	if playerInfo == nil then
        return
    end

    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local function doRally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doRally))
    else
        doRally()
    end
end

function TerrioryShelterPopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function TerrioryShelterPopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

