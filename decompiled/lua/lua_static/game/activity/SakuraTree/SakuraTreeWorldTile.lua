SakuraTreeWorldTile =
    class(
    "SakuraTreeWorldTile",
    function()
        return NewBaseTileLuaInfo:call("create")
    end
)
SakuraTreeWorldTile.__index = SakuraTreeWorldTile

function SakuraTreeWorldTile:create(cityIndex)
    local view = SakuraTreeWorldTile.new()
    if view:initView(cityIndex) == true then
        return view
    end
    return nil
end
function SakuraTreeWorldTile:initView(cityIndex)
    self.cityInfo = nil
    self.cityIndex = cityIndex
    cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self:call("setCityInfo", cityInfo)

    if self:call("initTile", true) == false then
        return false
    end

    local function onNodeEvent(event)
        MyPrint("SakuraTreeWorldTile:onNodeEvent event is " .. tostring(event))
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

function SakuraTreeWorldTile:refreshView(params)
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    MyPrint("SakuraTreeWorldTile:refreshView")
    self.m_playerInfo = GlobalData:call("getPlayerInfo")
    if self.m_playerInfo == nil then
        MyPrint("SakuraTreeWorldTile:refreshView playerInfo is nil")
        return
    end

    self.dataMap = cityInfo:call("getLuaMap")
    if self.dataMap == nil then
        return
    end
    local uid = self.dataMap.uid
    local status = tonumber(self.dataMap.status)
    local allianceId = self.dataMap.allianceId

    if uid == self.m_playerInfo:getProperty("uid") then
        self:call("setButtonCount", 3)

        self:call("setButtonName", 2, getLang("115331")) --详情
        self:call("setButtonState", 2, TileButtonState.ButtonInformation)
        local function callback()
            self:clickInformation()
        end
        self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
        self:call("setButtonName", 1, getLang("139082")) --移动
        self:call("setButtonState", 1, TileButtonState.ButtonRally)
        local function callback1()
            self:clickAllianceRally()
        end
        self:call("setButtonCallback", 1, cc.CallFunc:create(callback1))
        if status == 1 then
            self:call("setButtonName", 3, getLang("250014")) --修建
            self:call("setButtonState", 3, TileButtonState.ButtonBuild)
        else
            self:call("setButtonName", 3, getLang("115333")) --驻守
            self:call("setButtonState", 3, TileButtonState.ButtonStation)
        end
        local function callback2()
            self:clickMarch()
        end
        self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
    else
        if allianceId == self.m_playerInfo:call("getAllianceId") then
            if status == 1 then
                self:call("setButtonCount", 2)

                self:call("setButtonName", 2, getLang("115331")) --详情
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback()
                    self:clickInformation()
                end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 3, getLang("250014")) --修建
                self:call("setButtonState", 3, TileButtonState.ButtonBuild)
                local function callback2()
                    self:clickMarch()
                end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            elseif status > 1 then
                self:call("setButtonCount", 2)

                self:call("setButtonName", 2, getLang("115331")) --详情
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback()
                    self:clickInformation()
                end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 3, getLang("4515001")) --赠送
                self:call("setButtonState", 3, TileButtonState.ButtonStation)
                local function callback2()
                    self:clickMarch()
                end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            end
        else
            if status == 1 then
                self:call("setButtonCount", 1)

                self:call("setButtonName", 1, getLang("115331")) --详情
                self:call("setButtonState", 1, TileButtonState.ButtonInformation)
                local function callback()
                    self:clickInformation()
                end
                self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
            elseif status > 1 then
                self:call("setButtonCount", 2)

                self:call("setButtonName", 2, getLang("115331")) --详情
                self:call("setButtonState", 2, TileButtonState.ButtonInformation)
                local function callback()
                    self:clickInformation()
                end
                self:call("setButtonCallback", 2, cc.CallFunc:create(callback))
                self:call("setButtonName", 3, getLang("103600")) --攻击
                self:call("setButtonState", 3, TileButtonState.ButtonMarch)
                local function callback2()
                    self:clickMarch()
                end
                self:call("setButtonCallback", 3, cc.CallFunc:create(callback2))
            end
        end
    end
end

function SakuraTreeWorldTile:clickInformation()
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        local view = Drequire("game.activity.SakuraTree.SakuraTreeDetailView"):create(self.cityIndex)
        if view then
            PopupViewController:addPopupInView(view)
        end
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()
end

function SakuraTreeWorldTile:clickAllianceRally()
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        LuaWorldController:setPlaceData(
            {
                type = 4
            }
        )
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()
end

function SakuraTreeWorldTile:clickMarch()
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, 30)
    self:closeTile()
end

function SakuraTreeWorldTile:clickGive()
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, 30)
    self:closeTile()
end

function SakuraTreeWorldTile:onEnter()
    local function onRefresh(ref)
        self:refreshView(ref)
        MyPrint("SakuraTreeWorldTile:onRefresh GET_WORLD_DETAIL_CMD_BACK")
    end
    self = tolua.cast(self, "cc.Node")
    local handler = self:registerHandler(onRefresh)
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "GET_WORLD_DETAIL_CMD_BACK")
    MyPrint("SakuraTreeWorldTile:onEnter registerScriptObserver")
end

function SakuraTreeWorldTile:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function SakuraTreeWorldTile:closeTile()
    self.funcTable = nil
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
