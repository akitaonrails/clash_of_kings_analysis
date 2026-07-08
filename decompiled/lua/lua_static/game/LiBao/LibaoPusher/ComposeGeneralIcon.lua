-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 合成获得指定英雄礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local ComposeGeneralIcon = class("ComposeGeneralIcon",superClass)

function ComposeGeneralIcon.create(iconSize, contentSize)
    local view = ComposeGeneralIcon.new()
    view.m_group_name = "compose_general"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return ComposeGeneralIcon