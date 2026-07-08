-- @Author: yanwei
-- @Date:   2020-11-20 12:03:19
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-22 09:33:18
-- 背包
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTDetailView = Drequire('game.formationTrain.new.main.FTNewDetailView')
local FTNewBagView = class('FTNewView', cc.Node)
function FTNewBagView:create( contenSize )
	local view = FTNewBagView.new()
	Drequire("game.formationTrain.new.bag.FTNewBagView_ui"):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTNewBagView:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.configModel = self.control:getConfigModel()
	self.selects = self.bagModel:getBagFilters()--筛选条件
	self.m_tabIdx1 = 0
	self.m_tabIdx2 = 0
	self.m_dataPos = nil --选中的item的下表
	self.m_tvTotal = self:createTableView(self.ui.m_nodeList)
	self.bagMax = self.configModel:getBagMax()
	--多语言
	local groupNames = {
		[1] = '108522',--108522=全部
		[2] = '9712276',
		[3] = '9712277',
		[4] = '9712278',
		[5] = '9712279',
	}
	for i = 0, 4 do
		self.ui['m_lblTab'..i]:setString(getLang(groupNames[i+1]))
	end
	local posNames = {
		[1] = '108522',--108522=全部
		[2] = '137054',--I
		[3] = '137055',--II
		[4] = '137056',
		[5] = '137057',
		[6] = '137058',
		[7] = '137059',
		[8] = '137060',
		[9] = '137061',
	}
	for i = 0, 8 do
		self.ui['m_lblTabGroup'..i]:setString(getLang(posNames[i+1]))
	end
	return true
end

function FTNewBagView:refreshView(  )
	--切换页签刷新
	self.dataList = self.bagModel:getBagItems()
	self:refreshTab1()
	self:refreshTab2()
	self:refreshFilter()
end


function FTNewBagView:refreshTab1()
	-- 兵种
    local sprSel = CCLoadSprite:call("loadResource", 'BTN_yeqian01.png')
    local sprNor = CCLoadSprite:call("loadResource", 'BTN_yeqian02.png')
    for i = 0, 4 do
        local isSelect = (i == self.m_tabIdx1)
        self.ui['m_btnTab'..i]:setEnabled(not isSelect)
        if isSelect then
            self.ui['m_sprTab'..i]:setSpriteFrame(sprSel)
        else
            self.ui['m_sprTab'..i]:setSpriteFrame(sprNor)
        end
	end
end

function FTNewBagView:refreshTab2()
	-- 位置
	local sprSel = CCLoadSprite:call("loadResource", 'BTN_yeqian01.png')
    local sprNor = CCLoadSprite:call("loadResource", 'BTN_yeqian02.png')
    for i = 0, 8 do
        local isSelect = (i == self.m_tabIdx2)
        self.ui['m_btnTabGroup'..i]:setEnabled(not isSelect)
        if isSelect then
            self.ui['m_sprTabGroup'..i]:setSpriteFrame(sprSel)
        else
            self.ui['m_sprTabGroup'..i]:setSpriteFrame(sprNor)
        end
	end
end

function FTNewBagView:refreshFilter(stay)
	-- 刷新筛选数据
	self.selects['combination'] = {}
	if self.m_tabIdx1 ~= 0 then
		self.selects['combination'][self.m_tabIdx1] = true
	end
	self.selects['position'] = {}
	if self.m_tabIdx2 ~= 0 then
		self.selects['position'][self.m_tabIdx2] = true
	end
	self.totalList, self.totalNum = self.bagModel:getFilterObjs(self.dataList, self.selects, {collect = true})
	local Utils = Drequire('game.formationTrain.utils.Utils')
	if not stay then
		self.m_tvTotal:reloadData()
	else
		Utils.reloadData(self.m_tvTotal)
	end
	self.ui.m_lblTotalNum:setString(getLang('9711879', table.concat({'(', self.totalNum, '/', self.bagMax, ')'}, '')))--9711879=全部{0}
end

function FTNewBagView:createTableView( parent )
	local tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function FTNewBagView:cellSizeForTable( tab, idx )
	return 640, 150
end

function FTNewBagView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if not cell then
		local FTListCell = Drequire('game.formationTrain.new.bag.FTNewBagCell')
		cell = FTListCell:create()
	end
	local info = self.totalList[idx+1]
	cell:refreshCell(info, idx)
	return cell
end

function FTNewBagView:numberOfCellsInTableView( tab, idx )
	return #self.totalList
end

function FTNewBagView:onClickTab(pSender)
	-- 兵种
	self.m_tabIdx1 = pSender:getTag()
	self:refreshTab1()
	self:refreshFilter()
end

function FTNewBagView:onClickTabGroup(pSender)
	-- 位置
	self.m_tabIdx2 = pSender:getTag()
	self:refreshTab2()
	self:refreshFilter()
end

function FTNewBagView:onClickItem( dataPos )
	self.m_dataPos = dataPos
	local ftObj = self.totalList[dataPos.x][dataPos.y]
	local view = FTDetailView:create(ftObj, {btns = {{title = getLang('9711887'), close = false, callBack = function ( _ftObj )
		--分解
		local group = _ftObj.baseConfig.group
		local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
		local name = FTIconBase:getFTName(group)
		--9711869=是否确定分解{0}？
		YesNoDialog:show(getLang('9711869', getLang(name)), function ( ... )
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainBreak(_ftObj.uuid)
		end)
	end},{title = getLang('111732'), close = true, callBack = function ( _ftObj )
		--重置
		local lv = tonumber(_ftObj.lv) or 1
		if lv<=1 then
			LuaController:flyHint("", "", getLang("52034851"))--52034851=未升级阵法重置后无法获得升级道具
			return
		end
		local dialog = YesNoDialog:call("showYesDialog", getLang('9711937'),false,cc.CallFunc:create(function() 
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainReset(_ftObj.uuid)
		end ), false)
	end}, {title = getLang('9711838'), close = true, callBack = function ( _ftObj )
		--合成
		if not self.control:canMerge(_ftObj) then
			return;
		end
		local FTNewMergeView = Drequire('game.formationTrain.new.main.FTNewMergeView')
		PopupViewController:addPopupInView(FTNewMergeView:create(_ftObj))
	end}}, title = getLang('9711885')})
	view:showArrow(self.totalList)
	PopupViewController:addPopupView(view)
end

function FTNewBagView:onClickFilter()
	-- 筛选
	local FTNewFilterView = Drequire('game.formationTrain.new.bag.FTNewFilterView')
	local view = FTNewFilterView:create('Bag', self.selects, function(selects)
		self.selects = selects
		self.bagModel:setBagFilters(selects)
		self:refreshFilter()
	end)
	PopupViewController:addPopupView(view)
end

function FTNewBagView:onClickBreakAll()
	-- 全部分解
	local FTBreakAllView = Drequire('game.formationTrain.bag.FTBreakAllView')
	local view = FTBreakAllView:create(self.totalList)
	PopupViewController:addPopupView(view)
end

function FTNewBagView:onClickSuit(  )
	-- 套装属性
	local view = Drequire('game.formationTrain.new.bag.FTNewSuitView'):create()
	PopupViewController:addPopupView(view)
end

function FTNewBagView:onBreakBatch( goods,uuid )
	-- 批量分解
	self.dataList = self.bagModel:getBagItems()
	self:refreshFilter()

	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTNewBagView:onBreak( goods, uuid )
	-- 分解
	self.dataList = self.bagModel:getBagItems()
	self:refreshFilter(true)

	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTNewBagView:onReset( goods, ball )
    -- 重置
	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTNewBagView:onEnter(  )
	gNotifierCenter:listen(Events.FTBagItemSelect, self.onClickItem, self) --选择某一个Item
	gNotifierCenter:listen(Events.FormationTrainBreakBatch, self.onBreakBatch, self) --批量分解
	gNotifierCenter:listen(Events.FormationTrainBreak, self.onBreak, self)
	gNotifierCenter:listen(Events.FormationTrainReset, self.onReset, self)--重置
end

function FTNewBagView:onExit(  )
	gNotifierCenter:ignoreScope(self)
	for i,v in ipairs(self.dataList)do
		for i2,v2 in ipairs(v) do
			self.bagModel:setNewState(v2, false)
		end
	end
end

return FTNewBagView