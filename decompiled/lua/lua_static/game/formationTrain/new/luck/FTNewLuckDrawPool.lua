-- @Author: yanwei
-- @Date: 2020-12-01 18:02:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-12-01 18:02:16
-- 奖池预览
local FTNewLuckDrawPool = class('FTNewLuckDrawPool', PopupBaseView)
local FTQuality = {
	2,3,4,5
}
local FTPosition = {
	1,2,3,4,5,6,7,8
}
local FTGroup = {
    1,2,3,4
}
function FTNewLuckDrawPool:create( ... )
	local view = FTNewLuckDrawPool.new()
	Drequire("game.formationTrain.new.luck.FTNewLuckDrawPool_ui"):create(view)
	if view:initView() then
		return view
	end
end

function FTNewLuckDrawPool:initView( ... )
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
    self.configModel = self.control:getConfigModel()
    self.m_selects = {group = 1, position = 1, quality = 2}
    self:refreshGroupTab()
    self:refreshPositionTab()
    self:refreshQualityTab()
    self.m_tableView = self:createTableView(self.ui.m_listNode)
    self.totalList = {}
    self:refreshView()
	return true
end

function FTNewLuckDrawPool:createTableView( parent )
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

function FTNewLuckDrawPool:refreshView()
    self.totalList = self.configModel:getFTEffectByPros(self.m_selects)
    self.m_tableView:reloadData()
end

function FTNewLuckDrawPool:cellSizeForTable( tab, idx )
	return 550, 40
end

function FTNewLuckDrawPool:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if not cell then
		local FTListCell = Drequire('game.formationTrain.new.luck.FTNewLuckDrawPoolCell')
		cell = FTListCell:create()
	end
	local info = self.totalList[idx+1]
	cell:refreshCell(info, idx, self.m_selects)
	return cell
end

function FTNewLuckDrawPool:numberOfCellsInTableView( tab, idx )
	return #self.totalList
end

function FTNewLuckDrawPool:refreshGroupTab()
    local value = self.m_selects['group']
    for i, v in ipairs(FTGroup) do
        local isSelect = value == v
        self.ui['m_btnGroup'..i]:setEnabled(true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui['m_sprGroup'..i], not isSelect)
    end
end

function FTNewLuckDrawPool:refreshPositionTab()
    local value = self.m_selects['position']
    local sprSel = CCLoadSprite:call("loadResource", 'BTN_yeqian01.png')
    local sprNor = CCLoadSprite:call("loadResource", 'BTN_yeqian02.png')
    for i, v in ipairs(FTPosition) do
        local isSelect = value == v
        self.ui['m_btnTabGroup'..i]:setEnabled(true)
        local frame = sprNor
        if isSelect then
            frame = sprSel
        end
        self.ui['m_sprTabGroup'..i]:setSpriteFrame(frame)
    end
end

function FTNewLuckDrawPool:refreshQualityTab()
    local value = self.m_selects['quality']
    for i, v in ipairs(FTQuality) do
        local isSelect = value == v
        self.ui['m_btnQuality'..i]:setEnabled(true)
        self.ui['m_qualityNor'..i]:setVisible(not isSelect)
        self.ui['m_qualitySel'..i]:setVisible(isSelect)
    end
end

function FTNewLuckDrawPool:onClickClose()
    self:call("closeSelf")
end

function FTNewLuckDrawPool:onClickGroup(pSender)
    --group
    local tag = pSender:getTag()
    self.m_selects.group = FTGroup[tag]
    self:refreshGroupTab()
    self:refreshView()
end

function FTNewLuckDrawPool:onClickTabGroup(pSender)
    --position
    local tag = pSender:getTag()
    self.m_selects.position = FTPosition[tag]
    self:refreshPositionTab()
    self:refreshView()
end

function FTNewLuckDrawPool:onClickQuality(pSender)
    --quality
    local tag = pSender:getTag()
    self.m_selects.quality = FTQuality[tag]
    self:refreshQualityTab()
    self:refreshView()
end

return FTNewLuckDrawPool