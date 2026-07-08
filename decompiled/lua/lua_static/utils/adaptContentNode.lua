-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-30 18:38:58

--[[
    描述:适配拥有 content size 属性的 node
]]

local superClass = Drequire('utils.adaptUIBg')
local adaptContentNode = class("adaptContentNode",superClass)
utils.adaptContentNode = adaptContentNode

function adaptContentNode:redirectSetFunc(  )
    local label = self.m_label

    local old_set_func = label.setContentSize
    label.setContentSize = function ( labelSelf,... )
        old_set_func(labelSelf,...)
        self:refreshLayout()
    end
end

return adaptContentNode