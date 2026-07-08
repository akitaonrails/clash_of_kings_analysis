local ClashSettlementMethodView = class("ClashSettlementMethodView", function ( )
    return PopupBaseView:create()
end)
local ClashSettlementMethodCell = class("ClashSettlementMethodCell", cc.TableViewCell)

function ClashSettlementMethodView:create(data, viewSize) 
    local view = ClashSettlementMethodView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"ClashSettlementMethodView.ccbi",0,nil,true,{'onClickClose'})
    if view:initView(data) == false then
        return nil
    end
    return view
end

function ClashSettlementMethodView:initView(data)
    if not data then return end

    self.data = data
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("53119820"))
    self.showData = self.data or {}
    self:initTableView()
    return true
end

function ClashSettlementMethodView:initTableView()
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

function ClashSettlementMethodView:cellSizeForTable(tab, idx)
    return 560,86
end 

function ClashSettlementMethodView:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = ClashSettlementMethodCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function ClashSettlementMethodView:numberOfCellsInTableView()
    return #self.showData
end 

function ClashSettlementMethodView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function ClashSettlementMethodView:onTouchMoved(x, y)
end

function ClashSettlementMethodView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function ClashSettlementMethodView:onClickClose()
    self:call("closeSelf")
end

function ClashSettlementMethodView:onEnter()
    registerScriptObserver(self, self.onClickClose, 'msg_close_ClashSettlementMethod')
end

function ClashSettlementMethodView:onExit()
    unregisterScriptObserver(self, "msg_close_ClashSettlementMethod")
end

----------------------------------------------------------------
function ClashSettlementMethodCell:create()
    local view = ClashSettlementMethodCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"ClashSettlementMethodCell.ccbi",0,nil,true,{'onClickBtnGo'})
	if view:init() then
		return  view
	end 
	return nil 
end  

function ClashSettlementMethodCell:init()
    self.ctrl = require("game.WelfareIntegrate.ClashSettlement.ClashSettlementController").getInstance()
	return true 
end 

function ClashSettlementMethodCell:refreshCell( idx,info )
    self.m_data = info
    self.ui.m_lbDesc:setString(getLang(info.taskDesc))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("106228"))
end

function ClashSettlementMethodCell:onClickBtnGo()
    if self.m_data.isJumpUI == "1" then
        CCSafeNotificationCenter:postNotification("msg_close_ClashSettlementMethod")
    else
        PopupViewController:call("removeAllPopupView")
    end

    if self.ctrl.m_openFamousCity == "1" then
        local point = tonumber(self.ctrl.m_famousCityPoint)
        if point > 0 then
            CCCommonUtilsForLua.jumpToTarget(11, point)
            return
        end

        if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
            if self.m_data.taskType == "154" then
                CCCommonUtilsForLua.jumpToTarget("167", "1")
                return
            elseif self.m_data.taskType == "156" then
            end
        end
    end
    CCCommonUtilsForLua.jumpToTarget(self.m_data.goType, self.m_data.go)
end
----------------------------------------------------------------

return ClashSettlementMethodView