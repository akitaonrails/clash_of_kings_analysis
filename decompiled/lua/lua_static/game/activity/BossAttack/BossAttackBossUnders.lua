--boss(伊欧德)
local BossAttackBossUnders = class('BossAttackBossUnders',function() return cc.Layer:create() end)
local BossAttackCtl = require("game.activity.BossAttack.BossAttackCtl").getInstance()
function BossAttackBossUnders:ctor(cityInfo)  
    local dataMap = cityInfo:call('getLuaMap')
    if dataMap == nil then      
        return nil
    end

    local node = cc.Node:create()
    self:addChild(node)
    local boss = BossAttackCtl:addBossSpine(dataMap.bossId,node,false,true)
    if not boss then
        local spr = CCLoadSprite:createSprite('1706.png')
        node:addChild(spr)
    end
end

function addBossAttackBossUnders(index)
    local world = WorldMapView:call('instance')
    if not world then
        return 
    end
    local cityInfo = WorldController:call('getCityInfoByIndex', index)
    if not cityInfo then
        return 
    end
    local dataMap = cityInfo:call('getLuaMap')
    if not dataMap  then
       return 
    end
    if cityInfo:getProperty('luaType') ~= WorldCityType.BOSS_ATTACK then
       return 
    end
    local pos = cityInfo:call('GetPositionInMap')
    local ret = CCArray:create()
    local under = BossAttackBossUnders.new(cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call('getCityBatchNode'):addChild(under, index)
    return ret
end

return BossAttackBossUnders
