-- @Author: tangwen
-- @Desc:   建筑升级礼包弹框图标
-- @Note:   None

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local BuildLvlupIcon = class("BuildLvlupIcon",superClass)

function BuildLvlupIcon.create(iconSize, contentSize)
    local view = BuildLvlupIcon.new()
    view.m_group_name = "build_lvup"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return BuildLvlupIcon