-- @Author: tangwen
-- @Date:   2019-11-19 16:19:45
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-13 18:43:41

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local ExactlyTimePushIcon = class("ExactlyTimePushIcon",superClass)

function ExactlyTimePushIcon.create(iconSize, contentSize)
    local view = ExactlyTimePushIcon.new()
    view.m_group_name = "ex_libao1"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return ExactlyTimePushIcon