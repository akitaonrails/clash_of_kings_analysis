-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-30 18:25:58

--[[
    描述:适配文字底图
]]

local superClass = require('utils.adaptUIBg')
local adaptLabeBg = class("adaptLabeBg",superClass)
utils.adaptLabeBg = adaptLabeBg

function adaptLabeBg:redirectSetFunc(  )
    local label = self.m_label

    local old_set_func = label.setString
    label.setString = function ( labelSelf,str )
        old_set_func(labelSelf,str)
        self:refreshLayout()
    end
end

return adaptLabeBg