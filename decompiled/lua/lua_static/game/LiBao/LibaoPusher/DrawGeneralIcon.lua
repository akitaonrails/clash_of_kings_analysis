-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 招募到指定英雄礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local DrawGeneralIcon = class("DrawGeneralIcon",superClass)

function DrawGeneralIcon.create(iconSize, contentSize)
    local view = DrawGeneralIcon.new()
    view.m_group_name = "draw_general"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return DrawGeneralIcon