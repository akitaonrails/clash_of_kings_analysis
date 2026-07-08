-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 首次击杀X级野怪礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local KillMonsterLevelIcon = class("KillMonsterLevelIcon",superClass)

function KillMonsterLevelIcon.create(iconSize, contentSize)
    local view = KillMonsterLevelIcon.new()
    view.m_group_name = "kill_monster_level"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return KillMonsterLevelIcon