local MonsterHuntingMethodView = class("MonsterHuntingMethodView", function ( )
    return PopupBaseView:create()
end)
local MonsterHuntingMethodCell = class("MonsterHuntingMethodCell", cc.TableViewCell)

function MonsterHuntingMethodView:create(data, viewSize) 
    local view = MonsterHuntingMethodView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"MonsterHuntingMethodView.ccbi",0,nil,true,{'onClickClose'})
    if view:initView(data) == false then
        return nil
    end
    return view
end

function MonsterHuntingMethodView:initView(data)
    if not data then return end

    self.data = data
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("53119820"))
    self.showData = self.data or {}
    self:initTableView()
    return true
end

function MonsterHuntingMethodView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function MonsterHuntingMethodView:cellSizeForTable(tab, idx)
    return 560,86
end 

function MonsterHuntingMethodView:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = MonsterHuntingMethodCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function MonsterHuntingMethodView:numberOfCellsInTableView()
    return #self.showData
end 

function MonsterHuntingMethodView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function MonsterHuntingMethodView:onTouchMoved(x, y)
end

function MonsterHuntingMethodView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function MonsterHuntingMethodView:onClickClose()
    self:call("closeSelf")
end

function MonsterHuntingMethodView:onEnter()
    registerScriptObserver(self, self.onClickClose, 'msg_close_MonsterHuntingMethod')
end

function MonsterHuntingMethodView:onExit()
    unregisterScriptObserver(self, "msg_close_MonsterHuntingMethod")
end

----------------------------------------------------------------
function MonsterHuntingMethodCell:create()
    local view = MonsterHuntingMethodCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"MonsterHuntingMethodCell.ccbi",0,nil,true,{'onClickBtnGo'})
	if view:init() then
		return  view
	end 
	return nil 
end  

function MonsterHuntingMethodCell:init()
	return true 
end 

function MonsterHuntingMethodCell:refreshCell( idx,info )
    self.m_data = info
    self.ui.m_lbDesc:setString(getLang(info.taskDesc,info.targetNum))
    self.ui.m_lbScore:setString(getLang("165224",info.reward))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("106228"))
end

function MonsterHuntingMethodCell:onClickBtnGo()
    if self.m_data.isJumpUI == "1" then
        CCSafeNotificationCenter:postNotification("msg_close_MonsterHuntingMethod")
    else
        PopupViewController:call("removeAllPopupView")
    end

    if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        if self.m_data.taskType == "154" then
            CCCommonUtilsForLua.jumpToTarget("167", "1")
            return
        elseif self.m_data.taskType == "156" then
        end
    end
    CCCommonUtilsForLua.jumpToTarget(self.m_data.goType, self.m_data.go)
end
----------------------------------------------------------------

return MonsterHuntingMethodView