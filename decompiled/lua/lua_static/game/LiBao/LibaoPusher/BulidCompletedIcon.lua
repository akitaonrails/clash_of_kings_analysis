-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 建造完成礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local BulidCompletedIcon = class("BulidCompletedIcon",superClass)

function BulidCompletedIcon.create(iconSize, contentSize)
    local view = BulidCompletedIcon.new()
    view.m_group_name = "building_completed"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return BulidCompletedIcon