-- @Author: yanwei
-- @Date:   2020-01-02 17:36:48
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-12 10:36:18
-- 阵法组合cell
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewMainTotalProsSCell = class('FTNewMainTotalProsSCell', CCTableViewCell)

function FTNewMainTotalProsSCell:create( viewSize )
	-- body
	local view = FTNewMainTotalProsSCell.new()
	view.viewSize = viewSize
	CCBLoadFile('FTNewMainTotalProsSCell', view, viewSize)
	if view:initView() then
		return view
	end
end

function FTNewMainTotalProsSCell:initView( ... )
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.bagModel = self.control:getBagModel()
	CCCommonUtilsForLua:setButtonTitle(self.m_btnMore, getLang('9711842')) --9711842=生效位置
	return true
end

function FTNewMainTotalProsSCell:refreshCell(info , idx)
	self.info = info
	local combination = info[#info].combination --套装属性
	local quality = combination.quality --品质
	local group = combination.group
	local num = combination.num

	local name = combination.name or '' --名字
	self.m_lblName:setString( getLang(name) )
	FTIconBase:setNameColor(self.m_lblName, quality)

	for k,v in ipairs(info) do
		v = v.combination
		local nameNum = getLang('190002')--190002=套装加成
		local desc = self.configModel:getFTCombDialog(v) --描述
		local qualityTmp = v.quality --品质
		local desTab = {nameNum, '(', v.num, ')', ':', desc}
		self["m_lblAdd"..k]:setString(table.concat(desTab, ''))
		FTIconBase:setNameColor(self["m_lblAdd"..k], qualityTmp)
	end
end

function FTNewMainTotalProsSCell:onClickWhere(  )
	local idxs = self.info[#self.info].idxs --生效位置
	gNotifierCenter:trigger(Events.FTMainPositionShow, idxs)
end

function FTNewMainTotalProsSCell:onEnter(  )
	
end

function FTNewMainTotalProsSCell:onExit(  )
	
end

return FTNewMainTotalProsSCell