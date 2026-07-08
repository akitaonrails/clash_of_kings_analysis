-- @Author: yanwei
-- @Date:   2020-01-02 17:33:34
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-24 11:32:23
-- 属性总览cell
local FTNewMainTotalProsTcell = class('FTNewMainTotalProsTcell', CCTableViewCell)

function FTNewMainTotalProsTcell:create( ... )
	-- body
	local view = FTNewMainTotalProsTcell.new()
	CCBLoadFile('FTNewMainTotalProsTcell', view)
	if view:initView() then
		return view
	end
end

function FTNewMainTotalProsTcell:initView( ... )
	-- body
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	return true
end

function FTNewMainTotalProsTcell:refreshCell(info , idx)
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

	self.m_lblName:setString(getLang(dialog))
	self.m_lblAdd:setString(addStr)
	local width = self.m_lblAdd:getPositionX()-self.m_lblName:getPositionX()-self.m_lblAdd:getContentSize().width-10;
	self.m_lblName:setContentSize(cc.size(width, 30))
end

function FTNewMainTotalProsTcell:onEnter(  )
	
end

function FTNewMainTotalProsTcell:onExit(  )
	
end

return FTNewMainTotalProsTcell