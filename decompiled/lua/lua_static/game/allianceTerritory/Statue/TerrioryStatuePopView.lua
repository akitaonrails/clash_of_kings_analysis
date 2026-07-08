-- 联盟神像弹出圈
TerrioryStatuePopView = class("TerrioryStatuePopView",function()
    return NewBaseTileLuaInfo:call("create")
end
)

function TerrioryStatuePopView.create( index )
    local ret = TerrioryStatuePopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function TerrioryStatuePopView:initView( index )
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
    self:refreshView()
    return true
end

function TerrioryStatuePopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function TerrioryStatuePopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function TerrioryStatuePopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function TerrioryStatuePopView:refreshDetail(ref)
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

function TerrioryStatuePopView:refreshView()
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
                setCallBack(getLang("624855"), 3, self.statueVisit, TileButtonState.ButtonAllianceStatueVisit)
                setCallBack(getLang("108725"), 1, self.goHome, TileButtonState.ButtonGoHome)
            else
                self:call("setButtonCount", 2)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("624855"), 3, self.statueVisit, TileButtonState.ButtonAllianceStatueVisit)
            end

            if self.atCtrl:getFunStatusByName(WorldCityType.tile_statue, "collect") then
                local function callback() self:allianceBuildStore() end
                self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
            end  
        else
            self:call("setButtonCount", 2)
            setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("624855"), 3, self.statueVisit, TileButtonState.ButtonAllianceStatueVisit)

            if self.atCtrl:getFunStatusByName(WorldCityType.tile_statue, "collect") then
                local function callback() self:allianceBuildStore() end
                self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
            end       
        end
    else
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
    end
end

function TerrioryStatuePopView:statueVisit()
    local view = Drequire("game.allianceTerritory.Statue.TerrioryStatueInfoView"):create()
	PopupViewController:addPopupInView(view)
    self:closeTile()
end

function TerrioryStatuePopView:allianceBuildStore()
    local cityType = self.m_cityInfo:getProperty("luaType")
    AllianceManager:call("getInstance"):call("storeAllianceBuilding", tostring(self.m_luaMap["uid"]), cityType)
    self:closeImmediately()
end

function TerrioryStatuePopView:build()
    local cityType = self.m_cityInfo:getProperty("luaType")
    YuanJunTipView:call("openYuanYunView", self.cityIndex, cityType, 1)
    self:closeTile()
end

function TerrioryStatuePopView:information()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TerritoryInfoDetailView"), "name")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "index")
    LuaController:call("openPopViewInLua", dict)
    self:closeTile()
end

function TerrioryStatuePopView:goHome()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:closeTile()
end

function TerrioryStatuePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function TerrioryStatuePopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

