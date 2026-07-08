-- @Author: yanwei
-- @Date: 2021-02-25 16:13:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 16:13:35
-- 背包信物Cell
local HeroBadgeItemCommon = Drequire('game.hero.badge.HeroBadgeItemCommon')
local HeroBadgeBagCell = class('HeroBadgeBagCell', HeroBadgeItemCommon)
function HeroBadgeBagCell:create()
    local cell = HeroBadgeBagCell.new()
	CCBLoadFile('HeroBadgeBagCell', cell)
    cell:initView()
    return cell
end

function HeroBadgeBagCell:initView()
    HeroBadgeItemCommon.initView(self)
end

return HeroBadgeBagCell