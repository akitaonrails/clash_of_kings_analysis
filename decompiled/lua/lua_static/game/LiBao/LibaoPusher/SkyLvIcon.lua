-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 天空之境到达X等级推送礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local SkyLvIcon = class("SkyLvIcon",superClass)

function SkyLvIcon.create(iconSize, contentSize)
    local view = SkyLvIcon.new()
    view.m_group_name = "sky_lv"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return SkyLvIcon