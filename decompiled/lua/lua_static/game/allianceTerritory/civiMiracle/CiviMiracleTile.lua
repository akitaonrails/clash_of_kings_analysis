CiviMiracleTile = class("CiviMiracleTile",function()
    return NewBaseTileLuaInfo:call("create")
end
)

function CiviMiracleTile.create( index )
    local ret = CiviMiracleTile.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function CiviMiracleTile:initView( index )
    Dprint("@@ CiviMiracleTile:initView".. tostring(index))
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

    local luaMap = cityInfo:call("getLuaMap")
    dump(luaMap)
    self.m_luaMap = luaMap
    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    Dprint("CiviMiracleTile:initView finish")
    return true
end

function CiviMiracleTile:initNodeEvent()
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


function CiviMiracleTile:onEnter()
    Dprint("@@ CiviMiracleTile:onEnter ")
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")

    -- Dprint("@@ WorldDetailCommand send",self.m_cityInfo:getProperty("tileServerId"))
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function CiviMiracleTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function CiviMiracleTile:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    -- dump(data,"@@ CiviMiracleTile")

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then return end

    if data.maxSoldier then
        self.soldierNax = atoi(data.maxSoldier)
    end

    if data.alreadySoldier then
        self.alreadySoldier = atoi(data.alreadySoldier)
    end

    local territory = ref:objectForKey("territory")
    if territory then
        self.m_cityInfo:call("updateAllTerrInfo", territory)
        local civiMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
        if atoi(data.point) == atoi(civiMiracleManager.pointIndex) and atoi(data.point) ~= 0 then
            DataController.CiviMiracleDefenceController:updateCiviMiracleBuildInfo(data.territory)
        end
    end    
end

function CiviMiracleTile:refreshView()
    local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
    local allianceInfo = playerInfo:getProperty('allianceInfo')
    local areaAid = self.m_cityInfo:getProperty("m_aArea_id")

    self.isMyAlliance = false
    if areaAid ~= "" and areaAid == allianceInfo:getProperty("uid") then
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
        local civiMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
        local sacrificeLock = civiMiracleManager.isSacrificeLock()        
        if state == AAreaState.Astate_Donate then
            if sacrificeLock then
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("115801"), 3, self.donate, TileButtonState.ButtonUpgrade)
                setCallBack(getLang("250049"), 1, self.star, TileButtonState.ButtonStarMap)
            else
                self:call("setButtonCount", 4)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("115801"), 3, self.donate, TileButtonState.ButtonUpgrade)
                setCallBack(getLang("250024"), 4, self.sacrifice, TileButtonState.ButtonSacrifice)
                setCallBack(getLang("250049"), 5, self.star, TileButtonState.ButtonStarMap)
            end
        elseif state == AAreaState.Astate_BeforeBuild then
            if sacrificeLock then
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
                setCallBack(getLang("250049"), 1, self.star, TileButtonState.ButtonStarMap)
            else
                self:call("setButtonCount", 4)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
                setCallBack(getLang("250024"), 4, self.sacrifice, TileButtonState.ButtonSacrifice)
                setCallBack(getLang("250049"), 5, self.star, TileButtonState.ButtonStarMap)
            end
        elseif state == AAreaState.Astate_Building then
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                if sacrificeLock then
                    self:call("setButtonCount", 4)
                    setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                    setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
                    setCallBack(getLang("108725"), 4, self.goHome, TileButtonState.ButtonGoHome)
                    setCallBack(getLang("250049"), 5, self.star, TileButtonState.ButtonStarMap)
                else
                    self:call("setButtonCount", 5)
                    setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
                    setCallBack(getLang("250014"), 2, self.build, TileButtonState.ButtonBuilding)
                    setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome)
                    setCallBack(getLang("250024"), 4, self.sacrifice, TileButtonState.ButtonSacrifice)
                    setCallBack(getLang("250049"), 5, self.star, TileButtonState.ButtonStarMap)
                end
            else
                if sacrificeLock then
                    self:call("setButtonCount", 3)
                    setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                    setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
                    setCallBack(getLang("250049"), 1, self.star, TileButtonState.ButtonStarMap)
                else
                    self:call("setButtonCount", 4)
                    setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                    setCallBack(getLang("250014"), 3, self.build, TileButtonState.ButtonBuilding)
                    setCallBack(getLang("250024"), 4, self.sacrifice, TileButtonState.ButtonSacrifice)
                    setCallBack(getLang("250049"), 5, self.star, TileButtonState.ButtonStarMap)
                end
            end
        else
            --奇迹保卫战是否可驻守
            if DataController.CiviMiracleDefenceController:checkCanMarch(state) then                
                self:call("setButtonCount", 5)
                setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250024"), 2, self.sacrifice, TileButtonState.ButtonSacrifice)
                setCallBack(getLang("250049"), 3, self.star, TileButtonState.ButtonStarMap)
                setCallBack(getLang("623932"), 4, self.defence, TileButtonState.ButtonMiracleDefence)
                setCallBack(getLang("623934"), 5, self.goHome, TileButtonState.ButtonGoHome)
                
            else
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("250024"), 3, self.sacrifice, TileButtonState.ButtonSacrifice)
                setCallBack(getLang("250049"), 1, self.star, TileButtonState.ButtonStarMap)
            end                        
        end

        -- 联盟建筑贮藏再放置功能
        if CCCommonUtilsForLua:isFunOpenByKey("building_up") then
            local function callback() self:allianceBuildStore() end
            self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
        end

    else
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
    end

end

function CiviMiracleTile:allianceBuildStore()
    local cityType = self.m_cityInfo:getProperty("luaType")
    AllianceManager:call("getInstance"):call("storeAllianceBuilding", tostring(self.m_luaMap["uid"]), cityType)
    self:closeImmediately()
end

function CiviMiracleTile:donate()
    if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders") then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceTerritoryView"), "name")
        dict:setObject(CCString:create(tostring(self.cityIndex)), "index")
        dict:setObject(CCString:create("true"), "isInTheWorld")
        dict:setObject(CCString:create(tostring(self.m_luaMap["uid"])), "uid")
        LuaController:call("openPopViewInLua", dict)

        self:closeTile()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function CiviMiracleTile:build()
    if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders") then
        local cityType = self.m_cityInfo:getProperty("luaType")
        YuanJunTipView:call("openYuanYunView", self.cityIndex, cityType, 0)

        self:closeTile()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function CiviMiracleTile:information()
    if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders") then 
        --如果在保卫期间
        if self.isMyAlliance and DataController.CiviMiracleDefenceController:getStage() == CiviMiracleConstData.StageType.Defence then
            DataController.CiviMiracleDefenceController:openDefenceDetailView()
        else
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("TerritoryInfoDetailView"), "name")
            dict:setObject(CCString:create(tostring(self.cityIndex)), "index")
            LuaController:call("openPopViewInLua", dict)
        end
        self:closeTile()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function CiviMiracleTile:goHome()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        dump("occur error")
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:closeTile()
end

function CiviMiracleTile:sacrifice()
    if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders") then  
        local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFunctionView"):create(SACRIFICE_SHOW)
        if view then
            PopupViewController:addPopupInView(view)
        end

        self:closeTile()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function CiviMiracleTile:star()
    if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders") then  
        if CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracleStar_face") == false then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
            return
        end

        local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFunctionView"):create(ALLIANCE_STAR_SHOW)
        if view then
            PopupViewController:addPopupInView(view)
        end

        self:closeTile()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

--驻守
function CiviMiracleTile:defence()    
    DataController.CiviMiracleDefenceController:openBattleView(self.cityIndex)
    self:closeTile()
end

function CiviMiracleTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function CiviMiracleTile:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end
