local ExpeditionSuperMineAddUnders = class("ExpeditionSuperMineAddUnders", cc.Layer)

local fadeTime = 1.68

function ExpeditionSuperMineAddUnders:ctor(index, cityInfo, luaMap)
    CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")

    local luaType = cityInfo:getProperty("luaType")
    local buildPath = "fortress_mine.png"
    local defaultPath = "1800.png"

    local addHeight = 80
    local defaultHeight = 0
    if luaType == WorldCityType.expedition_super_mine then
        buildPath = "fortress_mine.png"
        defaultHeight = 50
    elseif luaType == WorldCityType.expedition_super_mine_sub then
        buildPath = "fortress_submine.png"
        defaultPath = "1700.png"
        addHeight = 20
    end

    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(buildPath)
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPositionY(addHeight)
        self:addChild(icon)
    else
        local icon = CCLoadSprite:call("createSprite", defaultPath)
        icon:setPositionY(defaultHeight)
        self:addChild(icon)
    end

    self.luaType = luaType
    self.cityIndex = index
    self.luaMap = luaMap
    self.occupy = luaMap.uid and luaMap.uid ~= "" or false
    self.parentOccupy = luaMap.mo and luaMap.mo ~= "0" or false
    registerNodeEventHandler(self)
end

function ExpeditionSuperMineAddUnders:refreshLine()
    local world = WorldMapView:call("instance")
    if nil == world then return end

    local drawRedNode = world:call("getDrawRedNode")
    local drawBlueNode = world:call("getDrawBlueNode")

    --主矿存在给连线
    if drawRedNode and drawBlueNode and self.luaType == WorldCityType.expedition_super_mine_sub then
        drawRedNode:removeChildByTag(self.cityIndex)
        drawBlueNode:removeChildByTag(self.cityIndex)

        if self.luaMap.mp and atoi(self.luaMap.mp) > 0 then
            local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
            if nil == cityInfo then return end

            local src = cityInfo:call("GetPositionInMap")
            local point = WorldController:call("getPointByIndex", atoi(self.luaMap.mp))
            local dst = WorldController:call("getViewPointByTilePoint", point)

            src.y = src.y + _tile_height / 2
            dst.y = dst.y + _tile_height

            --主矿辅矿同时有人占领 蓝线
            if self.parentOccupy and self.occupy then
                local fade = cc.FadeIn:create(fadeTime)
                local blueLine = CCLineBatchedSprite:call("createForLua", "bthunder128.png", src, dst, 128, 128)
                blueLine:setTag(self.cityIndex)
                blueLine:setOpacity(0)
                blueLine:runAction(fade)
                drawBlueNode:addChild(blueLine)
            else
                local redLine = CCLineBatchedSprite:call("createForLua", "rthunder128.png", src, dst, 128, 128)
                redLine:setTag(self.cityIndex)
                redLine:setOpacity(155)
                drawRedNode:addChild(redLine)
            end
        end
    end
end

function ExpeditionSuperMineAddUnders:supermineOccupy(param)
    local pInt = tolua.cast(param, "CCInteger")
    if param and pInt then
        local index = pInt:getValue()

        if self.luaType == WorldCityType.expedition_super_mine_sub then
            if self.cityIndex == index then
                self.occupy = true
                self:refreshLine()
            elseif atoi(self.luaMap.mp) == index then
                self.parentOccupy = true
                self:refreshLine()
            end             
        end
    end
end

function ExpeditionSuperMineAddUnders:supermineEmpty(param)
    local pInt = tolua.cast(param, "CCInteger")
    if param and pInt then
        local index = pInt:getValue()
        if self.luaType == WorldCityType.expedition_super_mine_sub then
            if self.cityIndex == index then
                self.occupy = false
                self:refreshLine()
            elseif atoi(self.luaMap.mp) == index then
                self.parentOccupy = false
                self:refreshLine()
            end 
        end
    end
end

function ExpeditionSuperMineAddUnders:supermineDisappear(param)
    local pInt = tolua.cast(param, "CCInteger")
    if param and pInt then
        local index = pInt:getValue()
        if self.luaType == WorldCityType.expedition_super_mine_sub then
            if self.cityIndex == index then
                self.luaMap.mp = 0
                self:refreshLine()
            elseif atoi(self.luaMap.mp) == index then
                self.luaMap.mp = 0
                self:refreshLine()
            end 
        end
    end
end

function ExpeditionSuperMineAddUnders:onEnter()
    registerScriptObserver(self, self.supermineOccupy, "expedition.supermine.occupy") 
    registerScriptObserver(self, self.supermineEmpty, "expedition.supermine.empty")
    registerScriptObserver(self, self.supermineDisappear, "expedition.supermine.disappear")
    self:refreshLine()
end

function ExpeditionSuperMineAddUnders:onExit()
    self:removeLine()
    unregisterScriptObserver(self, "expedition.supermine.occupy")
    unregisterScriptObserver(self, "expedition.supermine.empty")
    unregisterScriptObserver(self, "expedition.supermine.disappear")
end

function ExpeditionSuperMineAddUnders:removeLine()
    local world = WorldMapView:call("instance")
    if nil == world then return end

    local drawRedNode = world:call("getDrawRedNode")
    local drawBlueNode = world:call("getDrawBlueNode")

    --主矿存在给连线
    if drawRedNode and drawBlueNode and self.luaType == WorldCityType.expedition_super_mine_sub then
        drawRedNode:removeChildByTag(self.cityIndex)
        drawBlueNode:removeChildByTag(self.cityIndex)
    end
end

function addExpeditionSuperMineAddUnders( index )
    local world = WorldMapView:call("instance")
    if nil == world then return end
    
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then return end

    local luaType = cityInfo:getProperty("luaType")
    if luaType ~= WorldCityType.expedition_super_mine 
        and luaType ~= WorldCityType.expedition_super_mine_sub then
        return
    end

    local luaMap = cityInfo:call("getLuaMap")
    -- dump(luaMap, "addExpeditionSuperMineAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = ExpeditionSuperMineAddUnders.new(index, cityInfo, luaMap)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -50))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)
        
        local nameStr = getLang("600067")
        if luaType == WorldCityType.expedition_super_mine_sub then nameStr = getLang("600068") end
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end

    return ret
end

return ExpeditionSuperMineAddUnders