-- @Author: tangwen
-- @Date:   2019-11-19 16:19:45
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-13 18:42:40

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local AttackCityFailureIcon = class("AttackCityFailureIcon",superClass)

function AttackCityFailureIcon.create(iconSize, contentSize)
    local view = AttackCityFailureIcon.new()
    view.m_group_name = "default"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return AttackCityFailureIcon