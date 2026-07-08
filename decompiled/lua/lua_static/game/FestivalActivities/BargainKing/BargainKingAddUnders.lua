--[[
    BargainKingAddUnders
    砍价王-地图点
]]
local BargainKingAddUnders = class("BargainKingAddUnders", function()
    return cc.Layer:create()
end)

function BargainKingAddUnders:ctor(cityInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "BargainKing_face")
    local pic = "bargainking_stall.png"
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(_tile_width / spr:getContentSize().width)
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setPosition(cc.p(-0.5 * _tile_width, -0.5 * _tile_height))
    self:addChild(spr)

    local dataMap = cityInfo:call("getLuaMap")
    --[[
        isBargainHelp 当前摊位是否能被帮助（人数是否达到上限）
        bargainUids   所有帮助过该摊位的人（用于判断当前玩家能否帮助此摊位）
    ]]
    local selfUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if dataMap and dataMap.uid ~= selfUid and dataMap.isBargainHelp == "1" then
        local uidArr = string.split(dataMap.bargainUids, ";")
        local hasHelp = false
        for index, uid in ipairs(uidArr) do
            if selfUid == uid then
                hasHelp = true
                break
            end
        end

        -- 未帮助过且当前摊位可以被帮助，显示help图标
        if not hasHelp then
            local helpSprite = CCLoadSprite:call("createSprite", "bargainking_help.png")
            helpSprite:setPosition(cc.p(0, 150))
            self:addChild(helpSprite)
            local rt1 = cc.RotateBy:create(0.1, 15)
            local rt2 = cc.RotateBy:create(0.1, -30)
            local rt3 = cc.RotateBy:create(0.1, 22)
            local rt4 = cc.RotateBy:create(0.1, -14)
            local rt5 = cc.RotateBy:create(0.1, 7)
            local dt  = cc.DelayTime:create(1)
            local seq = cc.Sequence:create(rt1, rt2, rt3, rt4, rt5, dt)
            helpSprite:runAction(cc.RepeatForever:create(seq))
        end
    end
end

function addBargainKingAddUnders(index)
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
    local under = BargainKingAddUnders.new(cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    -- 新增显示粮仓拥有者
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(pos.x, pos.y - 20)
        labelBatch:addChild(nameBg)
        ret:addObject(nameBg)

        local dataMap = cityInfo:call("getLuaMap")
        if dataMap then
            local nameStr = ""
            if dataMap.abbr ~= "" then
                nameStr = string.join("", "[", dataMap.abbr, "]", dataMap.name)
            else
                nameStr = dataMap.name
            end

            local nameLabel = cc.Label:createWithSystemFont(getLang("52045230", nameStr), "Helvetica", 18, cc.size(0.0,0)) -- 52045230={0}的摊位
            nameLabel:setColor(cc.c3b(242, 237, 222))
            nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
            labelBatch:addChild(nameLabel, index)
            nameLabel:setPosition(pos.x, pos.y - 20)
            ret:addObject(nameLabel)
        end
    end

    return ret
end

return BargainKingAddUnders
