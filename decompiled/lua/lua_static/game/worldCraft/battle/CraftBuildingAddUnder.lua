local CraftBuildingAddUnder = class("CraftBuildingAddUnder", cc.Layer)

function CraftBuildingAddUnder:ctor(cityInfo, luaMap, cityIndex)
    self.areaId = luaMap.areaId

    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()

    -- CCLoadSprite:call("loadDynamicResourceByName", "dragon_building")
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_building")

    local build = self.ctrl:getBuildConfig(cityIndex)
    -- dump(build)
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(build.icon .. ".png")
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        local position = splitString(build.iconPos, "|")
        icon:setPosition(atoi(position[1]), atoi(position[2]))

        local scale = 1
        if position[3] then scale = atoi(position[3]) end
        icon:setScale(scale)

        self:addChild(icon)
    else
        local icon = CCLoadSprite:call("createSprite", "dragon_b130.png")
        icon:setPositionY(68)
        self:addChild(icon)
    end

    registerNodeEventHandler(self)

    self.unBatchNode = cc.Node:create()

    --信息节点层级修改
    local batchNode = WorldMapView:call("getUnBatchLabelNode")
    if batchNode then
        local pos = cityInfo:call("GetPositionInMap") 
        self.unBatchNode:setPosition(ccp(pos.x, pos.y))
        batchNode:addChild(self.unBatchNode)
    end

    self.gatherNode = Drequire("game.worldCraft.battle.BuildGatherNode"):create(luaMap)
    self.gatherNode:setPositionY(_tile_height)
    self.gatherNode:setVisible(false)
    self.unBatchNode:addChild(self.gatherNode)

    
end

function CraftBuildingAddUnder:onEnter()
    self.ctrl:addAreaBuild(self.areaId, self)
end

function CraftBuildingAddUnder:onExit()
    self.ctrl:delAreaBuild(self.areaId)
end

function addCraftBuildingAddUnder( index )
	local world = WorldMapView:call("instance")
    if nil == world then return end

    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then return end
    
    if cityInfo:getProperty("luaType") ~= WorldCityType.craft_building then return end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = CraftBuildingAddUnder.new(cityInfo, luaMap, index)
    under:setTag(index)
    under:setPosition(ccp(pos.x, pos.y))
    ret:addObject(under)
    ret:addObject(under.unBatchNode)
    world:call("getCityBatchNode"):addChild(under, index)

    -- 添加文本
    local unBatchNode = WorldMapView:call("getUnBatchLabelNode")
    if unBatchNode then
        local node = cc.Node:create()
        node:setPosition(ccp(pos.x, pos.y))
        unBatchNode:addChild(node, index)

        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(ccp(0, 0 + _tile_height / 2))
        nameBg:setScaleX(1.2)
        node:addChild(nameBg)
        
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "wcb_building", luaMap.configId, "name")
        local nameLabel = cc.Label:createWithSystemFont(getLang(name), "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(ccp(0.5, 0.5))
        nameLabel:setPosition(0, _tile_height / 2)
        node:addChild(nameLabel, index)
        
        under.timeBg = CCLoadSprite:call("createSprite", "building_time_bg.png")
        under.timeBg:setVisible(false)
        under.timeBg:setPosition(0, _tile_height * 2)
        node:addChild(under.timeBg)

        under.timeFnt = CCLabelIFBMFont:call("create", "number.fnt")
        under.timeFnt:setVisible(false)
        under.timeFnt:setAnchorPoint(ccp(0.5, 0))
        under.timeFnt:setPosition(0, _tile_height * 2 - 7)
        node:addChild(under.timeFnt)

        ret:addObject(node)
    end

    return ret
end

return CraftBuildingAddUnder