local KingdomTransBarracksUnders = class("KingdomTransBarracksUnders", function (  )
    return cc.Layer:create()
end)


function KingdomTransBarracksUnders:ctor(cityInfo)
    local mapData = cityInfo:call("getLuaMap")
    if mapData.soldierId and mapData.soldierId ~= "" then
        self:createSoldireById(mapData.soldierId)
    else
        self:createSoldireById("33670002")
    end
end

function KingdomTransBarracksUnders:createSoldireById(soldierId)
    local node = cc.Node:create()
    self:addChild(node)
    CCLoadSprite:call("loadDynamicResourceByName", "HeroActTheme_soldires")
    local sf = CCLoadSprite:call("getSF","soldier01_0_00_.png")
    CCLoadSprite:call("doResourceByCommonIndex", 1, true)
    local shade = CCLoadSprite:createSprite("Common1_resRotate1.png")
    shade:setScale(2)
    shade:setPosition(ccp(-10,-34))
    node:addChild(shade)
    if sf then
        local xmlInfo = CCCommonUtilsForLua:getGroupByKey("heroTheme_soldireField") 
        local soldireInfo = xmlInfo[soldierId] or {}
        local name = soldireInfo.picName --soldier01_0 soldier01_1 soldier01_2...
        if nil == name or name == "" then
            dump(soldierId,"hxq KingdomTransBarracksUnders:createSoldireById name error! id is")
            return
        end
        local isFlipX = (soldireInfo.flip == "1")
        local dj_frameTbl = {}
        for i=0,8 do
            local sprName = name.."_0"..i.."_.png" --soldier01_0_01_.png
            local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
            if sf then
                dj_frameTbl[#dj_frameTbl+1] = sf
            else
                break
            end
        end
        local spr = CCLoadSprite:call("createSprite", "")
        node:addChild(spr)
        local pos_x = tonumber(soldireInfo.pos_x) or 0
        local pos_y = tonumber(soldireInfo.pos_y) or 0
        node:setPosition(ccp(pos_x,pos_y))
        spr:setFlipX(isFlipX)
        if soldireInfo.scale then
            node:setScale(tonumber(soldireInfo.scale) or 1)
        end
        local frameAnimation = cc.Animation:createWithSpriteFrames(dj_frameTbl, 0.11)
        local frameAnimate = cc.Animate:create(frameAnimation)
        local frameRepeat = cc.RepeatForever:create(frameAnimate)    
        spr:runAction(frameRepeat)
    else        
        local spr = CCLoadSprite:createSprite("icon_216006.png")
        spr:setPosition(ccp(20,50))
        node:addChild(spr)
    end

end

function addKingdomTransBarracksUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.kingdomTransBarracks then
        dump(cityInfo:getProperty("luaType"),"hxq cityInfo:getProperty(luaType) is ")
        return nil
    end

    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = KingdomTransBarracksUnders.new(cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)    
    return ret
end

return KingdomTransBarracksUnders