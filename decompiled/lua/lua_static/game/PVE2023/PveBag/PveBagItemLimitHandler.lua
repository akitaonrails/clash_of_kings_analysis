---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 背包 特殊道具限制处理
---------------------------------------------------------------------------------------------
local PveBagItemLimitHandler = {}
---------------------------------------------------------------------------------------------
-- 士兵卡
---------------------------------------------------------------------------------------------
PveBagItemLimitHandler["95"] = function( )
    local maxTroops = PVEDataCtl:getMaxToops()
    local curTroops = PVEDataCtl:getCurToops()
    return maxTroops - curTroops
end
---------------------------------------------------------------------------------------------
-- 体力卡
---------------------------------------------------------------------------------------------
PveBagItemLimitHandler["96"] = function( )
    local maxActionForce = PVEDataCtl:getMaxActionForceWithEffect()
    local curActionForce = PVEDataCtl:getActionForce()
    return maxActionForce - curActionForce
end
return PveBagItemLimitHandler