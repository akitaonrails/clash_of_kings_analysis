--黑骑士新生成建筑
local HeiqishiUnders = class("HeiqishiUnders", function (  )
    return cc.Layer:create()
end)

function HeiqishiUnders:ctor(cityInfo)   
    local spr = CCLoadSprite:createSprite("Heiqishi_build.png")
    spr:setScale(0.5)
    self:addChild(spr)
end

function addHeiqishiUnders( index)
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
 
    if cityInfo:getProperty("luaType") ~= WorldCityType.HEIQISHI_BUILD then 
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
     
    local under = HeiqishiUnders.new(cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)  
    return ret
end

return HeiqishiUnders