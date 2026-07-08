-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:当页面 onCleanup 时自动调用加入管理组件的 onCleanup 方法
]]
local autoManageClass = class("autoManageClass")
utils.autoManageClass = autoManageClass

function autoManageClass:autoManageNode( node )
    self.m_auto_manage_node__ = self.m_auto_manage_node__ or {}
    table.insert(self.m_auto_manage_node__,node)
end

function autoManageClass:autoManageEvent( ev )
    self.m_auto_event_arr__ = self.m_auto_event_arr__ or {}
    table.insert(self.m_auto_event_arr__,ev)
end

return autoManageClass