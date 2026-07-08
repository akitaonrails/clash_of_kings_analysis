local ResourceTile = class("ResourceTile", cc.Layer)

function ResourceTile:ctor(cityInfo,luaMap )
    local addHeight = 20
    local defaultHeight = 0
    local buildPath = "favorabilityBone.png"
    local defaultPath = "1700.png"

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
end

function addResourceAddUnders(index)
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.hero_maintheme_resource then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    dump(luaMap, "addScoutAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = ResourceTile.new(cityInfo,luaMap )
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

        local nameStr = getLang("650180", luaMap.htname)
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end

    return ret
end

return ResourceTile