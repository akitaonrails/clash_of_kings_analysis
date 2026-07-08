--pve头像落地点
local PVEUndersMonster = class("PVEUndersMonster", cc.Layer)



function addPVEUndersMonster( index )
    local instance =  PVEMapController:call("getInstance")
    local cityInfo = instance:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local parent = instance:call("getMapLayerCity")
    
    local pos = instance:call("getViewPtByIndex",index)   
    local point = instance:call("getTilePtByIndex",index)     
    local ret = CCArray:create()
    local luaMap = cityInfo:call("getLuaMap")
    local monsterId = luaMap.pointItem
    local under = Drequire("game.PVE2023.PVEMapPoint.PVEMonsterNode"):create(monsterId,{curHP = luaMap.monsterHp,index = index,pve_special_effect_value = luaMap.pve_special_effect_value,scale = 0.8})
    parent:addChild(under)
   
    under:setPosition(cc.p(pos.x, pos.y-5))
    ret:addObject(under)
    return ret
end

return PVEUndersMonster
