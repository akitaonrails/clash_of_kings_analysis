--[[
    WorldMarchLineTileView
]]

local MSG_CLOSE_WORLD_MARCH_LINE_TILE_VIEW = "close_world_march_line_tile_view"

local WorldMarchLineTileView = class( "WorldMarchLineTileView",
    function()
        return NewBaseTileLuaInfo:call("create")
    end
)

local _panel_height = 220.0


function WorldMarchLineTileView:create(march_uuid, click_point)
    local view = WorldMarchLineTileView.new()
    if view:initView(march_uuid, click_point) then
        return view
    end
    return nil
end

function WorldMarchLineTileView:initView(march_uuid, click_point)
    self.m_marchId = march_uuid
    self.m_marchInfo = WorldController:call("getWorldMarchInfoByUuid", self.m_marchId)
    if not self.m_marchInfo == nil then
        return false
    end

    local endIndex = self.m_marchInfo:getProperty("endPointIndex")

    self.m_cityInfo = WorldController:call("getCityInfoByIndex", endIndex)
    if self.m_cityInfo == nil then
        return false
    end

    self:call("setCityIndex", endIndex)
    if self:call("initTileForMarchLine", true, true) == false then
        return false
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self:registerScriptHandler(onNodeEvent)
    -- self = tolua.cast(self, "NewBaseTileLuaInfo")
    -- self:call("addToParent")
    WorldMapView:call("instance"):call("addPopupView6", self, click_point)
    -- local temp_point = WorldMapView:call("instance"):convertToNodeSpace(click_point)
    -- self:call("resetPos", temp_point)

    self:call("setModelLayerTouchPriority", 3)

    local remainTime = self.m_marchInfo:getProperty("endStamp") - getTimeStamp()
    if (remainTime <= 0) then
        return false
    end

    self.m_playerUuid = self.m_marchInfo:getProperty("ouid")

    local nameStr = self.m_marchInfo:getProperty("playerName")
    if (self.m_marchInfo:getProperty("asn") ~= "") then
        nameStr = string.format("(%s)%s", self.m_marchInfo:getProperty("asn"), self.m_marchInfo:getProperty("playerName"))
    end

    self:call("setAllianceString", nameStr)
    self:call("setAlliancePosition", cc.p(0, -130))

    local size = self:getContentSize()
    self:setPosition(ccp(0, size.height/2))
    -- if CCCommonUtilsForLua:isIosAndroidPad() then  -------!!!!!!!! and CCCommonUtilsForLua:getIsHDViewPort()
    --     self:setPosition(ccp(0, size.height/60))
    -- end

    local endPt = WorldController:call("getPointByIndex", endIndex)
    local ptStr = string.format("To (%d, %d)", endPt.x, endPt.y)
    self:call("setTitlePointString", ptStr)
    self:call("setTitlePointPosition", cc.p(0, -190))

    local state = self.m_marchInfo:getProperty("stateType")
    local stateStr = ""
    if state == MarchStateType.StateMarch then
        stateStr = getLang("108562") -- 108562=出征
    elseif state == MarchStateType.StateReturn then
        stateStr = getLang("108572") -- 108572=返回
    end

    self:call("setTitleString", stateStr)
    self:call("setTitlePosition", cc.p(-10, -160))

    self.m_underline = CCLoadSprite:call("createScale9Sprite","line_white.png")
    self.m_underline:setContentSize(CCSize(110, 1))
    self.m_underline:setPosition(cc.p(5, -200))
    self:call("addNewNodeToRootNode", self.m_underline)

    local isSelf = self.m_marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf
    local marchType = self.m_marchInfo:getProperty("marchType")
    if marchType == MarchMethodType.MethodRally and not isSelf then
        local marchInfos = WorldController:call("getInstance"):getProperty("m_marchInfo")
        for _, info in pairs(marchInfos) do
            if info:getProperty("teamUid") == self.m_marchInfo:getProperty("uuid") and info:getProperty("uuid") ~= self.m_marchInfo:getProperty("uuid") then
                isSelf = info:getProperty("ownerType") == PlayerType.PlayerSelf
                break
            end
        end
    end

    if isSelf then
        self:call("setButtonCount", 3)

        self:call("setButtonName", 1, getLang("10300102")) -- 10300102=定位部队
        self:call("setButtonCallback", 1, cc.CallFunc:create(function() self:gotoTroop() end))
        self:call("setButtonState", 1, TileButtonState.ButtonMyTroop)

        self:call("setButtonName", 2, getLang("10300100")) -- 10300100=定位起点
        self:call("setButtonCallback", 2, cc.CallFunc:create(function() self:gotoStartPoint() end))
        self:call("setButtonState", 2, TileButtonState.ButtonStartPoint)

        self:call("setButtonName", 3, getLang("10300101")) -- 10300101=定位终点
        self:call("setButtonCallback", 3, cc.CallFunc:create(function() self:gotoEndPoint() end))
        self:call("setButtonState", 3, TileButtonState.ButtonEndPoint)
    end

    -- 添加箭头和文字
    local arrow_node = cc.Node:create()
    local arrow_sprite = CCLoadSprite:call("createSprite", "icon_world_arrow.png")
    local arrow_label = cc.Label:create()
    arrow_label:setString(stateStr)
    arrow_label:setColor(cc.c3b(255,0,0))
    arrow_label:setSystemFontSize(18)
    arrow_node:addChild(arrow_sprite)
    arrow_node:addChild(arrow_label)
    self:call("addNewNodeToRootNode", arrow_node)

    -- 设置箭头方向
    local startPt = WorldController:call("getPointByIndex", self.m_marchInfo:getProperty("startPointIndex"))
    local start_view_point = WorldController:call("getViewPointByTilePoint", startPt)
    local end_view_point = WorldController:call("getViewPointByTilePoint", endPt)
    local rotation = - 90 + (math.atan2(end_view_point.x - start_view_point.x, end_view_point.y - start_view_point.y)) / math.pi * 180
    arrow_sprite:setRotation(rotation)
    -- 文字方向始终朝上
    if rotation > 90 or rotation < -90 then
        arrow_label:setRotation(rotation - 180)
    else
        arrow_label:setRotation(rotation)
    end

    return true
end

function WorldMarchLineTileView:gotoTroop()
    WorldMapView:call("instance"):call("showTroopInfo", self.m_marchId)
    self:closeThis()
end

function WorldMarchLineTileView:gotoStartPoint()
    if self.m_marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf then
        local startPt = WorldController:call("getPointByIndex", self.m_marchInfo:getProperty("startPointIndex"))
        local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId") ----------!!!!!!!!!!
        WorldMapView:call("instance"):call("gotoTilePoint", startPt, selfServerId)
    end

    self:closeThis()
end

function WorldMarchLineTileView:gotoEndPoint()
    if self.m_marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf then
        local endPt = WorldController:call("getPointByIndex", self.m_marchInfo:getProperty("endPointIndex"))
        local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId") ----------!!!!!!!!!!
        WorldMapView:call("instance"):call("gotoTilePoint", endPt, selfServerId)
    end

    self:closeThis()
end

function WorldMarchLineTileView:onEnter()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    -- dump("MSG_CLOSE_WORLD_MARCH_LINE_TILE_VIEW")
    registerScriptObserver(self, self.closeSelf, MSG_CLOSE_WORLD_MARCH_LINE_TILE_VIEW)
end

function WorldMarchLineTileView:onExit()
    unregisterScriptObserver(self, MSG_CLOSE_WORLD_MARCH_LINE_TILE_VIEW)
end


function WorldMarchLineTileView:closeThis()
    self:call("closeThis")
end

function WorldMarchLineTileView:closeSelf(ref)
    if (ref == nil) then
        return
    end

    local march_tag = ref:getValue()
    -- dump(march_tag, "-------------- march_tag")
    -- dump(self.m_marchInfo:getProperty("marchTag"), "-------------- self march_tag")
    if (march_tag == self.m_marchInfo:getProperty("marchTag")) then
        self:call("closeThis")
    end
end

return WorldMarchLineTileView