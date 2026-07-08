-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 攻打超级营地第一次失败礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local FightSuperCampIcon = class("FightSuperCampIcon",superClass)

function FightSuperCampIcon.create(iconSize, contentSize)
    local view = FightSuperCampIcon.new()
    view.m_group_name = "fight_super_camp"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return FightSuperCampIcon