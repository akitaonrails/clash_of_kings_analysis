--[[
    EpochAddUnders
    纪元-地图点
]]
local EpochAddUnders = class("EpochAddUnders", function()
    return cc.Layer:create()
end)

function EpochAddUnders:ctor(cityInfo)
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    local pic = "epoch_icon.png"
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(_tile_width / spr:getContentSize().width)
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setPosition(cc.p(-0.5 * _tile_width, -0.5 * _tile_height))
    self:addChild(spr)
end

function addEpochAddUnders(index)
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end

    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end

    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = EpochAddUnders.new(cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(pos.x, pos.y + 100)
        nameBg:setScaleX(1)
        labelBatch:addChild(nameBg)
        ret:addObject(nameBg)

        local nameLabel = cc.Label:createWithSystemFont(getLang("52145661"), "Helvetica", 18, cc.size(0.0,0)) -- 571524={0}的粮仓
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y + 100)
        ret:addObject(nameLabel)
    end

    return ret
end

return EpochAddUnders
