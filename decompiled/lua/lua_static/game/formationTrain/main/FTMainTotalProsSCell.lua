-- @Author: yanwei
-- @Date:   2020-01-02 17:36:48
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-11 12:28:25
-- 阵法组合cell
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTMainTotalProsSCell = class('FTMainTotalProsSCell', CCTableViewCell)

function FTMainTotalProsSCell:create( viewSize )
	-- body
	local view = FTMainTotalProsSCell.new()
	view.viewSize = viewSize
	Drequire("game.formationTrain.main.FTMainTotalProsSCell_ui"):create(view, 0, viewSize)
	if view:initView() then
		return view
	end
end

function FTMainTotalProsSCell:initView( ... )
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.bagModel = self.control:getBagModel()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMore, getLang('9711842')) --9711842=生效位置
	return true
end

function FTMainTotalProsSCell:refreshCell(info , idx)
	self.info = info
	local combination = info[#info].combination --套装属性
	local quality = combination.quality --品质
	local group = combination.group
	local num = combination.num

	local name = combination.name or '' --名字
	self.ui.m_lblName:setString( getLang(name) )
	FTIconBase:setNameColor(self.ui.m_lblName, quality)

	for k,v in ipairs(info) do
		v = v.combination
		local nameNum = getLang('9711925', v.num)--9711925={0}件套装属性
		local desc = self.configModel:getFTCombDialog(v) --描述
		local qualityTmp = v.quality --品质
		self.ui["m_lblAdd"..k]:setString(nameNum..':'..desc)
		FTIconBase:setNameColor(self.ui["m_lblAdd"..k], qualityTmp)
	end
	self.ui.m_bg:setVisible(idx%2 == 1)
end

function FTMainTotalProsSCell:onClickWhere(  )
	local idxs = self.info[#self.info].idxs --生效位置
	gNotifierCenter:trigger(Events.FTMainPositionShow, idxs)
end

function FTMainTotalProsSCell:onEnter(  )
	
end

function FTMainTotalProsSCell:onExit(  )
	
end

return FTMainTotalProsSCell