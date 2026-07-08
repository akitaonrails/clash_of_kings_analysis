-- @Author: haoyanwei
-- @Date:   2020-02-13 14:53:08
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-19 11:24:49
-- 全部分解
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTBreakAllView = class('FTBreakAllView', function() return PopupBaseView:create() end)
FTBreakAllView.__index = FTBreakAllView

local AUTOBREAK_KEY = 'AUTOBREAK_KEY'

function FTBreakAllView:create(dataList)
	local view = FTBreakAllView.new()
	Drequire("game.formationTrain.bag.FTBreakAllView_ui"):create(view, 0)

	view:initView(dataList)
  	return view
end

function FTBreakAllView:initView(dataList)
	self.dataList = dataList
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.numlist = self.bagModel:getQualityNums(self.dataList)
	self.selects = {}--选中的条目 
	self:createCells()

	--自动分解开关
	local autoBreak = isFunOpenByKey('formation_train_auto')
	self.ui.m_btnFilter:setVisible(autoBreak)
	if autoBreak then
		self.ui.m_btnClear:setPositionX(-140)
	else
		self.ui.m_btnClear:setPositionX(0)
	end
end

function FTBreakAllView:createCells(  )
	-- 创建cell
	local FTBreakAllCell = Drequire('game.formationTrain.bag.FTBreakAllCell')
	local h = 0
	for k,v in ipairs4ScatteredT(self.numlist) do
		local state = false
		if k<=3 then
			state = true
			self.selects[k] = true
		end
		local cell = FTBreakAllCell:create(state, k, #v, function ( quality,state )
			self:onClickCell(quality, state)
		end)
		self.ui.m_nodeList:addChild(cell)
		cell:setPositionY(h)
		h = h-cell:getContentSize().height -10
	end
end

function FTBreakAllView:onClickCell(quality, state)
	-- 选择cell
	self.selects[quality] = state
end

function FTBreakAllView:onClickBreak( ... )
	-- 分解
	local tabList = {}
	for k,v in pairs(self.numlist) do
		if self.selects[k] then
			for i,obj in ipairs(v) do
				if not self.bagModel:isIncludeState(obj, {'wear', 'lock'}) then
					table.insert(tabList, obj.uuid)
					table.insert(tabList, ';')
				end
			end
		end
	end
	if #tabList>0 then
		tabList[#tabList] = nil
		local uuids = table.concat(tabList)
		Dprint('uuids--', uuids)
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainBreakBatch(uuids)

		self:onClickClose()
	end
end

function FTBreakAllView:onClickClose( ... )
	-- 关闭
	PopupViewController:call("removePopupView", self)
end

function FTBreakAllView:onClickFilterBreak(  )
	-- 自动分解
	local nowSelects = nil
	local strAB = cc.UserDefault:getInstance():getStringForKey(AUTOBREAK_KEY, '')
	if strAB ~= '' then
		nowSelects = self.bagModel:parseAutoBreakToSelects(strAB)
	end

	local view = Drequire('game.formationTrain.bag.FTAutoBreakView'):create(function ( selects )
		-- selects筛选的结果
		local dataList = self.bagModel:getBagItems()
		local uuids = self.bagModel:getAutoBreakUUIDS(dataList, selects)
		-- dump(selects)
		-- Dprint('uuids--', uuids)
		if not string.isNilOrEmpty(uuids) then
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainBreakBatch(uuids)
		end
		local strAutoBreak = self.bagModel:parseAutoBreakToStr(selects)
		cc.UserDefault:getInstance():setStringForKey(AUTOBREAK_KEY, strAutoBreak)
		self:onClickClose()
	end, nowSelects)
	PopupViewController:addPopupView(view)
end

function FTBreakAllView:onEnter(  )
	-- body
end

function FTBreakAllView:onExit(  )
	-- body
end

return FTBreakAllView