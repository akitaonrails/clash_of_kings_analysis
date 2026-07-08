---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 :  PVE 工具类  
---------------------------------------------------------------------------------------------
local PveUtils = {}
---------------------------------------------------------------------------------------------
-- gotoTileAndTryOpen -- 前往目标点并尝试打开菜单
---------------------------------------------------------------------------------------------
function PveUtils.gotoTileAndTryOpen(x, y, open)
    local gotoPt = cc.p(x, y)
    WorldController:call("getInstance"):setProperty("lastInputX", x)
    WorldController:call("getInstance"):setProperty("lastInputY", y)
    local instance = PVEMapController:call("getInstance")
    instance:call("gotoTilePoint", gotoPt, false)
    if open then
        instance:call("openTileViewByPoint", gotoPt)
    end
end
return PveUtils