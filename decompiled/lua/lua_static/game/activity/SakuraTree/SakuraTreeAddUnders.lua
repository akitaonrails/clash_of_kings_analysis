local SakuraTreeAddUnders =
    class(
    "SakuraTreeAddUnders",
    function()
        return cc.Layer:create()
    end
)

function SakuraTreeAddUnders:ctor(cityInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "SamuraiShodown_face")
    local dataMap = cityInfo:call("getLuaMap")
    local status = tonumber(dataMap.status)
    local node = cc.Node:create()
    local pic = "World_SakuraTree_5.png"
    if status == 1 or status == 0 then
        pic = "World_SakuraTree_1.png"
    elseif status == 2 then
        pic = "World_SakuraTree_3.png"
    end
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(_tile_width / spr:getContentSize().width)
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setPosition(cc.p(-0.5 * _tile_width, -0.5 * _tile_height))
    self:addChild(spr)

    -- 粒子
    if status == 3 then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/shihun_yinghua_1.plist"
        local plistPath2 = rootPath .. "skinparticle/shihun_yinghua_2.plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        local particle2 = ParticleController:call("createParticleForLua", plistPath2)
        if particle then
            particle:setPosition(cc.p(11, 50))
            particle:setScale(0.6)
            self:addChild(particle)
        end
        if particle2 then
            particle2:setPosition(cc.p(11, 50))
            particle2:setScale(0.6)
            self:addChild(particle2)
        end
    end
    --名字
    local downNode = cc.Node:create()
    self:addChild(downNode)
    downNode:setPosition(cc.p(0, -20))

    local spr = CCLoadSprite:call("createSprite", "frame_02png.png")
    spr:setScaleX(1.2)
    spr:setScaleY(0.8)
    downNode:addChild(spr)

    local name = getLang("4515009", dataMap.name)
    local label = cc.Label:create()
    label:setAnchorPoint(cc.p(0.5, 0.5))
    label:setSystemFontSize(20)
    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    downNode:addChild(label)
    label:setString(name)
    --花
    if tonumber(dataMap.energy) > 0 then
        local pic = "BTN_Samurai_pop.png"
        local spr = CCLoadSprite:call("createSprite", pic)
        spr:setScale(0.5)
        spr:setAnchorPoint(cc.p(0.5, 0.5))
        spr:setPosition(cc.p(40, 80))
        self:addChild(spr)
    end
end

function addSakuraTreeUnders(index)
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SakuraTree then
        return nil
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("2019_nakoruru_cherrytree") then
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SakuraTreeAddUnders.new(cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)
    return ret
end

return SakuraTreeAddUnders
