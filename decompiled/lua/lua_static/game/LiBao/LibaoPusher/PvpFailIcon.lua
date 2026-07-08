-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 首次PVP战败礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local PvpFailIcon = class("PvpFailIcon",superClass)

function PvpFailIcon.create(iconSize, contentSize)
    local view = PvpFailIcon.new()
    view.m_group_name = "pvp_fail"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return PvpFailIcon