---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟任务视图类Cell
---------------------------------------------------------------------------------------------
local PveTaskAchievementNode = class("PveTaskAchievementNode", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskAchievementNode:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveTaskAchievementNode.ccbi",0,viewSize,true,{
    })
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveTaskAchievementNode:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
end
return PveTaskAchievementNode
