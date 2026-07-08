-- @Author: yanwei
-- @Date:   2020-06-28 12:16:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-05 15:48:01
--属性详情cell
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTDetailPropsCell = class('FTDetailPropsCell', cc.Node)
function FTDetailPropsCell:create( info )
	-- FTDetailPropsCell
	local view = FTDetailPropsCell.new()
	view:setAnchorPoint(ccp(0, 0))
	CCBLoadFile('FTDetailPropsCell', view)
	if view:initView(info) then
		return view
	end
end

function FTDetailPropsCell:initView( info )
	--属性描述
	self.m_nodePros:setVisible(true)
	self.m_prosName:setString(info.name)
	self.m_prosDesc:setString(info.value)
	FTIconBase:setNameColor(self.m_prosName, info.quality)
	FTIconBase:setNameColor(self.m_prosDesc, info.quality)
	local width = self.m_prosDesc:getPositionX()-self.m_prosName:getPositionX()-self.m_prosDesc:getContentSize().width-10;
	self.m_prosName:setContentSize(cc.size(width, 30))
	return true
end

return FTDetailPropsCell