local TradeCaravanStationAddUnders = class("TradeCaravanStationAddUnders", cc.Layer)

function TradeCaravanStationAddUnders:ctor(cityInfo ,luaMap, mini_pos)
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face4")	
    local info = require("game.TradeCaravan.TradeCaravanController").getInstance():getBuildInfoByPos(mini_pos)
    local str = "camel_station_tile.png"
    if info then
        str = info.pic1 .. ".png"
    end
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(str)
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setPositionY(100)
        -- icon:setPositionX(50)
        icon:setScale(1.3)
        self:addChild(icon)
    else
        local icon = CCLoadSprite:call("createSprite", "1800.png")
        icon:setPositionY(100)
        self:addChild(icon)
    end
end

function addTradeCaravanStationAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.TRADE_CARAVAN then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    -- dump(luaMap, "addTradeCaravanStationAddUnders")
    local mini_pos = WorldController:call("getPointByIndex", cityInfo:getProperty("cityIndex"))
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = TradeCaravanStationAddUnders.new(cityInfo, luaMap, mini_pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local offset = 10
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -offset))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)

        local info = require("game.TradeCaravan.TradeCaravanController").getInstance():getBuildInfoByPos(mini_pos)
        local index = 0
        local name = getLang(info.name)
        local nameLabel = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - offset)
        ret:addObject(nameLabel)
    end

    return ret
end

return TradeCaravanStationAddUnders