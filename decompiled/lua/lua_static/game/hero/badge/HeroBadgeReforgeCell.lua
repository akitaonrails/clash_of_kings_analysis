-- @Author: yanwei
-- @Date: 2021-11-18 15:14:01
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-11-18 15:14:01
-- 信物属性重铸cell
local HeroBadgeItemCommon = Drequire('game.hero.badge.HeroBadgeItemCommon')
local HeroBadgeReforgeCell = class('HeroBadgeReforgeCell', HeroBadgeItemCommon)
function HeroBadgeReforgeCell:create()
    local cell = HeroBadgeReforgeCell.new()
	CCBLoadFile('HeroBadgeBagCell', cell)
    cell:initView()
    return cell
end

function HeroBadgeReforgeCell:initView()
    HeroBadgeItemCommon.initView(self)
end

function HeroBadgeReforgeCell:refreshCell(info, idx, selects)
    self.m_selects = selects
    HeroBadgeItemCommon.refreshCell(self, info, idx)
    self:refreshSel()
end

function HeroBadgeReforgeCell:refreshSel()
    -- 选定状态
    self.m_nodeSelect:setVisible(not not self.m_selects[self.m_info.uuid])
end

function HeroBadgeReforgeCell:onClickSelf()
    gNotifierCenter:trigger(Events.HeroBadgeSelectReforgeItem, self.m_idx+1)
    self:refreshSel()
end

return HeroBadgeReforgeCell