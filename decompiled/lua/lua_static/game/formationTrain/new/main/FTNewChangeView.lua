-- @Author: yanwei
-- @Date: 2020-11-25 10:47:11
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-12-29 16:25:29
--阵法穿戴 更换界面
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewChangeView = class('FTNewChangeView', PopupBaseView)
function FTNewChangeView:create( page, pos )
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainNew_face")
	local view = FTNewChangeView.new()
	Drequire("game.formationTrain.new.main.FTNewChangeView_ui"):create(view, 1)
	if view:initView(page, pos) then
		return view
	end
end

function FTNewChangeView:initView( page, pos )
    --适配
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeList:getContentSize()
		self.ui.m_nodeList:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
    local FTNewChangeCell = Drequire('game.formationTrain.new.main.FTNewChangeCell')
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
    self.m_page = page
    self.m_selectPos = pos or 1 --选择的位置
    self.selects = {}
    self.m_topCell = FTNewChangeCell:create(page, {
        {type = 'upgrade', color = 'yellow', isup = true, title = getLang('9711839')},
        {type = 'dismount', color = 'red', title = getLang('9711857')},
        {type = 'compose', color = 'green', title = getLang('9711838')},
    })
    self.m_topCell:refreshCell(nil, -1)
    self.m_topCell:setLineVisible(false)
    self.ui.m_nodeTop:addChild(self.m_topCell)
    local ftPoses = FTIconBase:getArbicNums()
    for i, v in ipairs(ftPoses) do
        self.ui['m_lblTab'..i]:setString(getLang(v))
    end
    self.m_tableView = self:createTableView(self.ui.m_nodeList)
    
	return true
end

function FTNewChangeView:refreshView(stay)
    -- 刷新页面
    local pageData = self.bagModel:getFTPages()[self.m_page] or {}
    self.m_ftObj = pageData[self.m_selectPos]
    self.m_topCell:refreshCell(self.m_ftObj, -1)
    if self.m_ftObj then
        local upState = true
        if string.isNilOrEmpty(self.m_ftObj.nextEffect) then
            upState = false
        end
        self.m_topCell:setButtonEnableByType('upgrade', upState)
    end
    --table
    local allListTemp, allList = self.bagModel:getNotWornItems(self.m_selectPos,nil)
    local _1, _2, dataList = self.bagModel:getFilterObjs(allListTemp, self.selects)
    self.m_dataList = dataList
    if stay then
        local Utils = Drequire('game.formationTrain.utils.Utils')
        Utils.reloadData(self.m_tableView)
    else
        self.m_tableView:reloadData()
    end
    self:checkListNull()
end

function FTNewChangeView:checkListNull()
    if #self.m_dataList <= 0 then
        if not self.m_nodeListNull then
            self.m_nodeListNull = Drequire('game.formationTrain.new.main.FTNewJumpCell'):create()
            self.ui.m_nodeList:addChild(self.m_nodeListNull)
            local size = self.ui.m_nodeList:getContentSize()
            self.m_nodeListNull:setPosition(cc.p(size.width/2, size.height))
        end
        self.m_nodeListNull:setVisible(true)
    else
        if self.m_nodeListNull then
            self.m_nodeListNull:setVisible(false)
        end
    end
end

function FTNewChangeView:refreshTab()
    --刷新标签页
    local sprSel = CCLoadSprite:call("loadResource", 'BTN_yeqian01.png')
    local sprNor = CCLoadSprite:call("loadResource", 'BTN_yeqian02.png')
    for i = 1, 8 do
        local isSelect = (i == self.m_selectPos)
        self.ui['m_btnTab'..i]:setEnabled(not isSelect)
        if isSelect then
            self.ui['m_sprTab'..i]:setSpriteFrame(sprSel)
        else
            self.ui['m_sprTab'..i]:setSpriteFrame(sprNor)
        end
    end

    self:refreshView()
end

function FTNewChangeView:createTableView( parent, direction )
	local tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function FTNewChangeView:cellSizeForTable(tab, idx)
    local baseHight = 156
    local ftObj = self.m_dataList[idx+1]
    local pros = self.bagModel:getAllPros(ftObj)
    local height = #pros * 26
    height = math.max(height, baseHight)-baseHight
    return 580, 320+height
end

function FTNewChangeView:numberOfCellsInTableView(tab, idx)
    -- body
    return #self.m_dataList
end

function FTNewChangeView:tableCellAtIndex(tab, idx)
    -- body
    local cell = tab:dequeueCell()
    if not cell then
        local FTNewChangeCell = Drequire('game.formationTrain.new.main.FTNewChangeCell2')
        cell = FTNewChangeCell:create(self.m_page, {
            {type = 'change', color = 'yellow', title = getLang('111758')},
            {type = 'decompose', color = 'red', title = getLang('9711887')},
            {type = 'reset', color = 'green', title = getLang('9900160')},
        })
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function FTNewChangeView:onClickTab(pSender)
    local tag = pSender:getTag()
    self.m_selectPos = tonumber(tag)
    self:refreshTab()
end

function FTNewChangeView:onClickFAQ(  )
	FaqHelper:call("showSingleFAQ", "45301")
end

function FTNewChangeView:onClickFilter()
    -- 筛选
    local FTNewFilterView = Drequire('game.formationTrain.new.bag.FTNewFilterView')
	local view = FTNewFilterView:create('Change', self.selects, function(selects)
		self.selects = selects
		self:refreshView()
	end)
	PopupViewController:addPopupView(view)
end

function FTNewChangeView:onChange()
    -- 更换
    self:refreshView()
end

function FTNewChangeView:onBreak( goods, uuid )
    -- 分解完成
    self:refreshView(true)
	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTNewChangeView:onReset( goods, ball )
    -- 重置
    self:refreshView(true)
	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTNewChangeView:onLevelUp(uuid)
    -- 升级完成
    if self.m_ftObj.uuid == uuid then
        self.m_topCell:refreshCell(self.m_ftObj, -1)
    end
end

function FTNewChangeView:onEnter()
    gNotifierCenter:listen(Events.FormationTrainChange, self.onChange, self)--更换
    gNotifierCenter:listen(Events.FormationTrainBreak, self.onBreak, self) --分解
    gNotifierCenter:listen(Events.FormationTrainReset, self.onReset, self)--重置
    gNotifierCenter:listen(Events.FTNewLevelUpDone, self.onLevelUp, self) --升级

    self:refreshTab()
end

function FTNewChangeView:onExit()
    gNotifierCenter:ignoreScope(self)
end


return FTNewChangeView