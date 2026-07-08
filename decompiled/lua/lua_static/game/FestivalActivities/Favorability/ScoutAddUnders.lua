local ScoutAddUnders = class("ScoutAddUnders", cc.Layer)

function ScoutAddUnders:ctor(cityInfo,luaMap )
    local icon = CCLoadSprite:createSprite("world_occupy_self.png")
    icon:setPositionY(_tile_height / 2)

    local moveTo1 = cc.MoveTo:create(0.5, ccp(0, _tile_height / 2 + 50))
    local moveTo2 = cc.MoveTo:create(0.5, ccp(0, _tile_height / 2))
    local seq = cc.Sequence:create(moveTo1, moveTo2)
    local forever = cc.RepeatForever:create(seq)
    icon:runAction(forever)
    
    self:addChild(icon)
end

function addScoutAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.hero_maintheme_scout then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    dump(luaMap, "addScoutAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = ScoutAddUnders.new(cityInfo,luaMap )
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

        local nameStr = getLang("650179", luaMap.htname)
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end

    return ret
end

return ScoutAddUnders