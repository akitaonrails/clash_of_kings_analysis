-- @Author:fenghaibin 
-- @Date: 2022-03-15
-- @Description: 攻打年兽第一次失败礼包弹框图标

local superClass = require("game.LiBao.LibaoPusher.LibaoPusherIcon")
local FightYearBossIcon = class("FightYearBossIcon",superClass)

function FightYearBossIcon.create(iconSize, contentSize)
    local view = FightYearBossIcon.new()
    view.m_group_name = "fight_year_boss"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

return FightYearBossIcon