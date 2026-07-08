-- @Author: yanwei
-- @Date:   2020-01-03 21:25:30
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-10 17:15:25
-- 阵法页选择
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTMainPageSelectNode = class('FTMainPageSelectNode', cc.Node)

function FTMainPageSelectNode:create(  )
	local view = FTMainPageSelectNode.new()
	if view:initView() then
		return view
	end
end

function FTMainPageSelectNode:initView(  )
	CCBLoadFile('FTMainPageSelectNode', self)
	self:setAnchorPoint(ccp(0.5, 1))
	local selfSize = self:getContentSize()
	self.ccbNode:setPosition(ccp(selfSize.width/2, selfSize.height))
	self:registerSelfEvent()

    self.m_data = {}
    self:createList()

    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()

    self.m_pLabelTTF14:setString(getLang('9711868'))
	return true
end

function FTMainPageSelectNode:refreshView( selectPage )
    self:setVisible(true)
    self.m_touchLayer:setTouchEnabled(true)
    --刷新数据
    self.selectPage = selectPage
    self.m_data = self.bagModel:getPageData()
    self.m_tableView:reloadData()
end

function FTMainPageSelectNode:createList(  )
    if not self.m_tableView then
        local tableSize = self.m_nodeList:getContentSize()
        self.m_tableView = cc.TableView:create(tableSize)
        local cellSizeForTable = function(tab, idx)
            return self:cellSizeForTable(tab, idx)
        end
        local tableCellAtIndex = function(tab, idx)
            return self:tableCellAtIndex(tab, idx)
        end
        local numberOfCellsInTableView = function(tab)
            return self:numberOfCellsInTableView(tab)
        end
        local tableCellTouched = function(tab, cell) 
            self:tableCellTouched(tab, cell) 
        end

        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)

        self.m_nodeList:addChild(self.m_tableView)
    end
end

function FTMainPageSelectNode:cellSizeForTable(tab, idx)
    -- body
    return 260, 80
end

function FTMainPageSelectNode:tableCellAtIndex(tab, idx)
    if idx+1 > #self.m_data then
        return nil
    end
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.formationTrain.main.FTMainPageSelectCell"):create()
    end
    cell:refreshCell(self.m_data[idx+1], idx, self.selectPage)

    return cell
end

function FTMainPageSelectNode:numberOfCellsInTableView(tab)
    return #self.m_data
end

function FTMainPageSelectNode:tableCellTouched(tab, cell)
    cell:cellTouched()
    local idx = cell.idx
    local oldCell = self.m_tableView:cellAtIndex(self.selectPage-1)
    if oldCell and idx ~= self.selectPage-1 then
        oldCell:setSelected(false)
    end
    self.selectPage = idx+1
end

function FTMainPageSelectNode:registerSelfEvent(  )
	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:setSwallowsTouches(true)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function FTMainPageSelectNode:onClickUnlock(  )
    -- 解锁更多
    local cost = self.bagModel:getPageUnLockCost()
    if cost then
        local function doUnlock(  )
            -- 点击解锁
            local cmdManager = self.control:getCmdManager()
            cmdManager:reqFormationTrainNewPage()
        end
        local yesfunc = cc.CallFunc:create(function() doUnlock() end)
        cost = tonumber(cost)
        YesNoDialog:call("showResCost", getLang("9711866", cost), yesfunc, getLang("9711867"), false, cost, WorldResourceType.Gold)
    else
    end
end

function FTMainPageSelectNode:selfClose(  )
	self:setVisible(false)
    self.m_touchLayer:setTouchEnabled(false)
end

function FTMainPageSelectNode:onTouchBegan( x,y )
    return true
end

function FTMainPageSelectNode:onTouchMoved( x,y )
	
end

function FTMainPageSelectNode:onTouchEnded( x,y )
	if not isTouchInside(self.m_touchLayer,x,y) then
        self:selfClose()
    end
end

function FTMainPageSelectNode:onNewPage( pageIdx )
    self:refreshView(self.selectPage)
end

function FTMainPageSelectNode:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainNewPage, self.onNewPage, self)
end

function FTMainPageSelectNode:onExit(  )
	gNotifierCenter:ignore(Events.FormationTrainNewPage, self.onNewPage, self)
end

return FTMainPageSelectNode