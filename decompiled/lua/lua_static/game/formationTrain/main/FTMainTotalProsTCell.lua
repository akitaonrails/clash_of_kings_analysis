-- @Author: yanwei
-- @Date:   2020-01-02 17:33:34
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-05 16:05:29
-- 属性总览cell
local FTMainTotalProsTcell = class('FTMainTotalProsTcell', CCTableViewCell)

function FTMainTotalProsTcell:create( ... )
	-- body
	local view = FTMainTotalProsTcell.new()
	Drequire("game.formationTrain.main.FTMainTotalProsTCell_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function FTMainTotalProsTcell:initView( ... )
	-- body
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	return true
end

function FTMainTotalProsTcell:refreshCell(info , idx)
	--{effect = key, total = value, effectConfig = effectConfig, comb = value} effect作用号 total总的属性值 effectConfig作用号的配置 comb套装属性加成
	local effectConfig = info.effectConfig
	local dialog = effectConfig.dialog
	local valuetype = effectConfig.valuetype
	local strValue = self.control:getValueByValueType(info.total, valuetype)
	local addStr = strValue
	if info.comb>0 then
		strValue = self.control:getValueByValueType(info.comb, valuetype)
		local tabCnt = {addStr, '(', getLang('9711843'), '+', strValue, ')'}--9711843=套装属性
		addStr = table.concat( tabCnt, '')
	end 

	self.ui.m_lblName:setString(getLang(dialog))
	self.ui.m_lblAdd:setString(addStr)
	self.ui.m_bg:setVisible(idx%2 == 1)
	local width = self.ui.m_lblAdd:getPositionX()-self.ui.m_lblName:getPositionX()-self.ui.m_lblAdd:getContentSize().width-10;
	self.ui.m_lblName:setContentSize(cc.size(width, 30))
end

function FTMainTotalProsTcell:onEnter(  )
	
end

function FTMainTotalProsTcell:onExit(  )
	
end

return FTMainTotalProsTcell