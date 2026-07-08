-- @Author: tangwen
-- @Desc:   礼包链触发
-- @Note:   None

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local SgTriggerIcon = class("SgTriggerIcon",superClass)

function SgTriggerIcon.create(iconSize, contentSize)
    local view = SgTriggerIcon.new()
    view.m_group_name = "libao_sg_trigger"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return SgTriggerIcon