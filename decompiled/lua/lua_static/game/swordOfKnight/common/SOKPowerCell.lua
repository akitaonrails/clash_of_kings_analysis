-- @Author: haoyanwei
-- @Date:   2020-10-14 10:31:17
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-10-14 11:35:05
-- 战斗力 cell
local SOKPowerCell = class('SOKPowerCell', CCTableViewCell)

function SOKPowerCell:create( nowLevel )
	local cell =  SOKPowerCell.new()
	CCBLoadFile('SOKPowerCell', cell)
	cell:initCell(nowLevel)
	return cell
end

function SOKPowerCell:initCell( nowLevel )
	self.nowLevel = nowLevel
end

function SOKPowerCell:refreshCell( info, idx )
	-- 刷新
	self.info = info
	self.m_lblLevel:setString(info.level or 0)
	self.m_lblValue:setString(info.power or 0)
	local sameLevel = info.level == self.nowLevel
	self.m_bg:setVisible(sameLevel or idx%2==0)
	local bgPath = 'UI_frame_chat.png'
	if sameLevel then
		bgPath = 'orange_bar_bg.png'
	end
	self.m_bg:setSpriteFrame(CCLoadSprite:call("getSF", bgPath))
	self.m_bg:setContentSize(self:getContentSize())
end

return SOKPowerCell