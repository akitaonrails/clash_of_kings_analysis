-- 新版总览界面

local OverviewMainView = class("OverviewMainView", 
    function()
        return cc.Layer:create()            
    end
)

local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController").getInstance()

local function sortEditByOrder(a, b)
    if a.tempVisible == true and b.tempVisible == false then
        return true
    end
    if a.tempVisible == false and b.tempVisible == true then
        return false
    end

    local orderA = tonumber(a.tempOrder) or 0
    local orderB = tonumber(b.tempOrder) or 0
    
    return orderA < orderB
end

function OverviewMainView:ctor()
    self.m_editTableData = {}
    self.m_allData = OverviewController:getAllData()
    self.m_isEdit = false
    OverviewController:requestServerData()
end

function OverviewMainView:onEnter( )
	self:onEnterAction(1)
	registerScriptObserver(self, self.onClickClose, "overview.goto")
    registerScriptObserver(self, self.onRefresh, "overview.refresh")
end

function OverviewMainView:onExit()
    unregisterScriptObserver(self, "overview.goto")
    unregisterScriptObserver(self, "overview.refresh")
    OverviewController:onCheckAllRed()
    OverviewController:clearTroopList()
    self:stopAllActions()
end

function OverviewMainView:onRefresh()
    self:refreshShowView()
end

function OverviewMainView:create(dict)	
	local view = OverviewMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "overview_icons_face")
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 520, true)
	Drequire("game.CommonPopup.OverviewNew.OverviewMainView_ui"):create(view,0)
	if view:initView(dict) then
		return view
	end
end

--type:1 进场  2:退场
function OverviewMainView:onEnterAction(type)
	local contentSize = self.ui.m_rootNode:getContentSize()
	local _delay = cc.DelayTime:create(0)
	local _move = cc.MoveTo:create(0.2,ccp(-6, contentSize.height * -0.5))	
	local _moveOut = cc.MoveTo:create(0.2,ccp(contentSize.width * -1, contentSize.height * -0.5))
	local callfun = cc.CallFunc:create(function()
		if self.UISpr then
			self.UISpr:setVisible(true)
		end
		self:removeFromParent()
	end)
	if type == 1 then
		local _seq = cc.Sequence:create(_delay, _move)
		self:runAction(_seq)
	elseif type == 2 then
		local _seq = cc.Sequence:create(_delay, _moveOut, callfun)
		self:runAction(_seq)
	end
end

function OverviewMainView:initView(dict)
	self.parentNode = dict:objectForKey("Node") or nil
	self.UISpr = self.parentNode:getChildByTag(1) or nil
	if self.UISpr then
		self.UISpr:setVisible(false)
	end

	self.touchlayer = cc.Layer:create()
	local function touchHandle(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  

        else  
            return self:onTouchEnded(x, y)  
        end
	end

    self.ui.m_sprCloseRoot:setUseTouchScale(true)
	self.ui.m_touchNode:addChild(self.touchlayer)
	self.touchlayer:registerScriptTouchHandler(touchHandle)
    self.touchlayer:setTouchEnabled(true)
	self.touchlayer:setSwallowsTouches(true)
	
	local size = self.ui.m_rootNode:getContentSize()
	self:setPosition(ccp(size.width * -1, size.height * -0.5))

	self.m_tab = 0
    self:initTableView()
    self:refreshShowView(true)
    local params = {
        tab = 0
    }
    LogController:sendBiEvent("OverviewNew_tab", params)

    if isAndroid() then -- 安卓背景图太透了 多叠一层
        local sp9 = CCLoadSprite:call("createScale9Sprite", "overview_bg_zonglan.png")
        if sp9 then
            self.ui.m_rootNode:addChild(sp9)
            sp9:setAnchorPoint(cc.p(0, 0))
            sp9:setContentSize(self.ui.m_rootNode:getContentSize())
            sp9:setPosition(0, -5)
            sp9:setLocalZOrder(-1)
        end
    end
	return true
end

function OverviewMainView:refreshInfoData()
    local infoDataList = OverviewController:getShowData()
    self.m_infoTabelData = {}
    for k, data in pairs(infoDataList) do
        if self.m_tab == 0 and data.isWorld == "0" then -- 城内
            table.insert(self.m_infoTabelData, data)
        elseif self.m_tab == 1 and data.isWorld == "1" then -- 城外
            table.insert(self.m_infoTabelData, data)
        end
    end
    local function sortByOrder(a,b)
        if tonumber(a.viewOrder) == tonumber(b.viewOrder) then
            return a.viewOrder < b.viewOrder
        else
            return a.viewOrder < b.viewOrder
        end
    end
    table.sort(self.m_infoTabelData, sortByOrder)
end

function OverviewMainView:refreshEditData()
    self.m_editTableData = {}
    for k, data in pairs(self.m_allData) do
        if data.canEdit == "1" then 
            data.tempOrder = data.viewOrder -- 编辑状态的临时顺序
            data.tempVisible = data.localVisible
            if self.m_tab == 0 and data.isWorld == "0" then -- 城内
                table.insert(self.m_editTableData, data)
            elseif self.m_tab == 1 and data.isWorld == "1" then -- 城外
                table.insert(self.m_editTableData, data)
            end
        end
    end

    table.sort(self.m_editTableData, sortEditByOrder) 
end

function OverviewMainView:initTableView()
    self.m_infoTableView = cc.TableView:create(self.ui.m_tableNode1:getContentSize())
	self.m_infoTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)       
	self.m_infoTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_infoTableView:setDelegate()
	self.m_infoTableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_infoTableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_infoTableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_tableNode1:addChild(self.m_infoTableView)

    self.m_editTableView = cc.TableView:create(self.ui.m_tableNode2:getContentSize())
	self.m_editTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)                                         
	self.m_editTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_editTableView:setDelegate()
	self.m_editTableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable2(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_editTableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex2(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_editTableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView2(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_tableNode2:addChild(self.m_editTableView)
end

function OverviewMainView:refreshShowView(notRefresh)
    self.m_isEdit = false
    self.ui.m_saveSetBtn:setVisible(false)
    self.ui.m_resetBtn:setVisible(false)
    self.ui.m_backSpr:setVisible(false)
    self.ui.m_resetSpr:setVisible(true)

    self.ui.m_tableNode1:setVisible(true)
    self.ui.m_tableNode2:setVisible(false)

    if notRefresh == nil or notRefresh ~= true then
        self:refreshTab(self.m_tab)
    end
end

function OverviewMainView:refreshTab(tab)
    self.m_tab = tab
    if self.m_tab == 0 then
        self.ui.m_tabBtn1:setEnabled(false)
        self.ui.m_tabBtn2:setEnabled(true)
    else
        self.ui.m_tabBtn1:setEnabled(true)
        self.ui.m_tabBtn2:setEnabled(false)
    end
    if not self.m_isEdit then
        OverviewController:clearTroopList()
        self:refreshInfoData()
        self.m_infoTableView:reloadData()
    else 
        self:refreshEditData()
        self.m_editTableView:reloadData()
    end
end

function OverviewMainView:enterEditView()
    self.m_isEdit = true
    self.ui.m_saveSetBtn:setVisible(true)
    self.ui.m_resetBtn:setVisible(true)
    self.ui.m_backSpr:setVisible(true)
    self.ui.m_resetSpr:setVisible(false)

    self.ui.m_tableNode1:setVisible(false)
    self.ui.m_tableNode2:setVisible(true)

    self.m_changeEditData = {}
    self.m_tempMaxOrder = OverviewController:getMaxOrder(self.m_tab)

    self:refreshEditData()
    self.m_editTableView:reloadData()
end

function OverviewMainView:cellSizeForTable1(tabView, idx)
    idx = idx + 1
    if (idx > #self.m_infoTabelData) then
		return 0, 0
	end
    local subList = self.m_infoTabelData[idx].subList
    local subListNum = #subList
    return 446, subListNum * 75 + 40
end

function OverviewMainView:tableCellAtIndex1(tab, idx)
    if idx >= #self.m_infoTabelData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.CommonPopup.OverviewNew.OverviewCell"):create()
    end
    cell:setData(self.m_infoTabelData[idx + 1])
    return cell
end

function OverviewMainView:numberOfCellsInTableView1(tab)
    return #self.m_infoTabelData
end

function OverviewMainView:cellSizeForTable2(tab, idx)
    return 464, 85
end

function OverviewMainView:tableCellAtIndex2(tab, idx)
    if idx >= #self.m_editTableData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.CommonPopup.OverviewNew.OverviewSelectCell"):create()
    end
    cell:setData(self.m_editTableData[idx + 1], self)
    return cell
end

function OverviewMainView:numberOfCellsInTableView2(tab)
    return #self.m_editTableData
end

function OverviewMainView:onTouchBegan(x, y)
	self.onClickType = 1	
	if not isTouchInside(self.ui.m_touchNode,x,y) or isTouchInside(self.ui.m_sprClose,x,y) then
		self.onClickType = 0
        self.ui.m_sprCloseRoot:setTouchScaled(true)
	end

	if self.ui.m_resetSpr:isVisible(true) and isTouchInside(self.ui.m_resetSpr,x,y) then
		self:onClickEdit()
		return true
	end

	if self.ui.m_backSpr:isVisible(true) and isTouchInside(self.ui.m_backSpr,x,y) then
		self:refreshShowView()
		return true
	end

	return true
end

function OverviewMainView:onTouchEnded(x, y)
	if not isTouchInside(self.ui.m_touchNode,x,y) and self.onClickType == 0 then
		self:onClickClose()		
	end
	if isTouchInside(self.ui.m_sprClose,x,y) and self.onClickType == 0 then
        self.ui.m_sprCloseRoot:setTouchScaled(false)
		self:onClickClose()
	end
end

function OverviewMainView:onClickClose()
    self:onEnterAction(2)
end

function OverviewMainView:onClickTab1()
    self:refreshTab(0)
    local params = {
        tab = 0
    }
    LogController:sendBiEvent("OverviewNew_tab", params)
end 

function OverviewMainView:onClickTab2()
    self:refreshTab(1)
    local params = {
        tab = 1
    }
    LogController:sendBiEvent("OverviewNew_tab", params)
end 

function OverviewMainView:onClickEdit()
    self:enterEditView()
end

function OverviewMainView:onClickReset()
    self.m_changeEditData = {}
    self:refreshShowView()
end

function OverviewMainView:onClickSaveSet()
    if not self.m_changeEditData then
        return
    end
    local visibleType = ""
    local notVisibleType = ""
    for _, data in pairs(self.m_changeEditData) do
        data.viewOrder = data.tempOrder
        data.localVisible = data.tempVisible
        OverviewController:setTypeViewOrder(data.type, data.viewOrder)
        OverviewController:setTypeVisible(data.type, data.localVisible)

        if data.localVisible then
            visibleType = visibleType..tostring(data.type)..","
        else 
            notVisibleType = notVisibleType..tostring(data.type)..","
        end
    end

    local params = {
        visibleType = visibleType,
        notVisibleType = notVisibleType
    }
    LogController:sendBiEvent("OverviewNew_select", params)

    OverviewController:setMaxOrder(self.m_tempMaxOrder, self.m_tab)
    self.m_changeEditData = {}
    self:refreshShowView()
end

function OverviewMainView:onSelectCellChange(data, visible)
    local offset = self.m_editTableView:getContentOffset()
    data.tempVisible = visible 
    if visible and data.tempOrder ~= self.m_tempMaxOrder then
        data.tempOrder = self.m_tempMaxOrder + 1
        self.m_tempMaxOrder = self.m_tempMaxOrder + 1
    end
    self.m_changeEditData[data.type] = data
    table.sort(self.m_editTableData, sortEditByOrder) 

    self.m_editTableView:reloadData()
    self.m_editTableView:setContentOffset(offset)
end


return OverviewMainView
