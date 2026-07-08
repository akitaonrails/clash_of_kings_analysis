
---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟 收集视图类
---------------------------------------------------------------------------------------------
local PveAllianceCollectLayer = class("PveAllianceCollectLayer", cc.Layer)
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveAllianceCollectLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveAllianceCollectLayer.ccbi",0,viewSize,true,{
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveAllianceCollectLayer:initView()
end

return PveAllianceCollectLayer