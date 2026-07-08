local UIMiniIcon = class("UIMiniIcon", cc.Node)

local centerArea = 25
local centerPoint = 31

function UIMiniIcon.create(nodeSize, contentSize)
    return UIMiniIcon.new(nodeSize, contentSize)
end

function UIMiniIcon:ctor(nodeSize, contentSize)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    Drequire("game.worldCraft.battle.UIMiniIcon_ui"):create(self, 0)

    self.open = true
    self.showScale = 1
    self:initNode(nodeSize, contentSize)
end

function UIMiniIcon:initNode(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    
    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setPosition(winSize.width, 168)

    self._tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    self._tile_count_x = 63
    
    local size = self.ui.m_miniMapSp:getContentSize()
    self._tile_height = size.height / self._tile_count_x
    self._tile_width = size.width / self._tile_count_x

    self.finalScale = winSize.width / size.width

    self:addText()
    self:addArea()
    self:addBuild()
end

function UIMiniIcon:addText()
    local team = GlobalData:call("shared"):getProperty("team")
    local teamUuid = team:getProperty("uuid")

    for _, cData in ipairs(self.ctrl.baseData) do
        local index = cData.camp
        if cData.uuid == teamUuid then
            self.ui["m_nameLabel" .. index]:setString(getLang("45000772"))
        else
            self.ui["m_nameLabel" .. index]:setString(getLang("45000773"))
        end
    end
end

function UIMiniIcon:getMapPos(pointId) 
    local point = WorldController:call("getPointByIndex", pointId)
    local magin = ccp(point.x - centerPoint, point.y - centerPoint)
    local mapX = (magin.x - magin.y) * self._tile_width / 2
    local mapY = -(magin.x + magin.y) * self._tile_height / 2
    return ccp(mapX, mapY)
end

function UIMiniIcon:addArea()
    for _, area in pairs(self.ctrl.areas) do
        local pointId = atoi(area.buildIndex)
        
        --非王座建筑中心点靠下 往上提一格
        if atoi(area.areaId) ~= centerArea then
            pointId = pointId - self._tile_count_x - 1
        end

        local mapPos = self:getMapPos(pointId)
        local areaRes = self.ctrl:getAreaMiniRes(area.camp)

        local areaSp = CCLoadSprite:call("createSprite", areaRes)
        areaSp:setScale(0.4)
        areaSp:setPosition(mapPos)
        areaSp:setTag(atoi(area.areaId))
        -- areaSp:setOpacity(168)

        if atoi(area.camp) == 0 then areaSp:setOpacity(0) end

        self.ui.m_areaNode:addChild(areaSp)
    end
end

function UIMiniIcon:addBuild()
    local builds = self.ctrl:getBuildConfig()
    for pointId, build in pairs(builds) do
        if build.miniShow == "1" then
            local mapPos = self:getMapPos(atoi(pointId))
            local miniIcon = CCLoadSprite:call("createSprite", build.mini .. ".png")
            miniIcon:setScale(0.1)
            miniIcon:setPosition(mapPos)
            miniIcon:setTag(atoi(pointId))
            self.ui.m_buildNode:addChild(miniIcon)
        end
    end
end

function UIMiniIcon:refreshArea(params)
    local data = dictToLuaTable(params)

    if atoi(data.camp) > 0 and data.areaId then
        local areaSp = self.ui.m_areaNode:getChildByTag(atoi(data.areaId))

        areaSp = tolua.cast(areaSp, "cc.Sprite")

        if areaSp then
            local areaRes = self.ctrl:getAreaMiniRes(data.camp)
            local sf = CCLoadSprite:call("loadResource", areaRes)
            areaSp:setSpriteFrame(sf)
            areaSp:setOpacity(255)
        end
    end
end

function UIMiniIcon:showFinal()
    self:setPositionY(368)
    self.ui.m_viewSp:setVisible(false)
    self.showScale = self.finalScale
    self.over = true
    self.open = false
    self:setVisible(true)
    self:touchEvent()
end

function UIMiniIcon:onEnterFrame()
    if self.over then return end

    local worldMap = WorldMapView:call('instance')
    if worldMap then
        local tilePoint = worldMap:call("getViewCenterTilePoint")
        local tileIndex = WorldController:call("getIndexByPoint", tilePoint)
        local mapPos = self:getMapPos(tileIndex)
        self.ui.m_viewSp:setPosition(mapPos)
        self.ui.m_viewSp:setVisible(true)
    else
        self.ui.m_viewSp:setVisible(false)
    end
end

function UIMiniIcon:onEnter()
    self:onEnterFrame()
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.entryId = self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)

    registerScriptObserver(self, self.refreshArea, "msg.craft.area")
    registerScriptObserver(self, self.showFinal, "msg.craft.winlose")
end

function UIMiniIcon:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entryId)

    unregisterScriptObserver(self, "msg.craft.area")
    unregisterScriptObserver(self, "msg.craft.winlose")
end

local count = 0
function UIMiniIcon:touchEvent()
    self.open = not self.open 

    local dst = ccp(45, -20)
    self.ui.m_previewSpr:setScaleX(-0.5)

    if not self.open then 
        dst = ccp(345, -20) 
        self.ui.m_previewSpr:setScaleX(0.5)
    end

    local move = cc.MoveTo:create(0.2, dst)
    local scale = self.open and self.showScale or 1
    local scaleTo = cc.ScaleTo:create(0.2, scale)
    local spawn = cc.Spawn:create(move, scaleTo)
    self.ui.m_baseNode:stopAllActions()
    self.ui.m_baseNode:runAction(spawn)
end

function UIMiniIcon:onSceneChanged(sceneId)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

return UIMiniIcon