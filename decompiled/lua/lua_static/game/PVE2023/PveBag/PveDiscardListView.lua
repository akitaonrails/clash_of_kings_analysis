--PVE 战败损失 展示
local NUM_CELLS = 4

local CELL_WIDTH = 125
local CELL_HEIGHT = 120
local PveDiscardListView = class("PveDiscardListView", function( )
	  return PopupBaseView:create()
end)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function PveDiscardListView:ctor(data,type,ccbi)
    self.type = type
    self.m_data = data.infos  
    self.params = data
end

function PveDiscardListView:create(data,type,ccbi)
	ccbi = ccbi or "PveDiscardListView.ccbi"
	local view = PveDiscardListView.new(data,type,ccbi)
	utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,true, {"onClickOKBtn","onClickCancelBtn"})
	if view:initNode() then return view end
end

function PveDiscardListView:initNode( )
    registerTouchHandler(self)	  
    if not self.params then
    	return false
	end
	--标题
    if self.params.title then
        self.ui.m_lbTitle:setString(self.params.title)
    end
	--描述
	local viewSize = self.ui.m_nodeDesc:getContentSize()
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView)
	local text =  self.params.desc or ""
	local contentLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(0.0,0))
    contentLabel:setAnchorPoint(cc.p(0,0))
    scrollView:addChild(contentLabel)
    contentLabel:setDimensions(viewSize.width, 0)
    if self.type == -1 then
        contentLabel:setColor(cc.c3b(134, 125, 125))
    end
    
	local labelSize = contentLabel:getContentSize()
	local contentSize = self.ui.m_nodeDesc:getContentSize()
    scrollView:setContentSize(cc.size(contentSize.width, labelSize.height))
    local viewSize = scrollView:getViewSize()
    if labelSize.height < contentSize.height then
        scrollView:setTouchEnabled(false)
    else
        scrollView:setTouchEnabled(true)
    end
    scrollView:setContentOffset(CCPoint(0, viewSize.height - labelSize.height))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("101274"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("108532"))
	--tableview
	self:initTableView()
    self.ui.m_btn2:setVisible(false)
    return true
end
function PveDiscardListView:initTableView()
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_listNode:addChild(self.m_tableView)

    self.m_tableView:reloadData()
end
function PveDiscardListView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.PVE2023.PveBag.PveDiscardListCell"):create() 
    end
    local params = {
        data = self.m_data[luaIdx],
        type = self.type ~= -1 and self.type or self.m_data[luaIdx].type
    } 
    cell:refreshCell(params, idx)
    return cell
end

function PveDiscardListView:numberOfCellsInTableView()
    return self.m_data and math.ceil(#self.m_data / NUM_CELLS) or 10
end

function PveDiscardListView:numberOfGridsInCell()
    return NUM_CELLS
end

function PveDiscardListView:gridSizeForTable(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end
function PveDiscardListView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end

function PveDiscardListView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		self:closeSelf()
	end
end
function PveDiscardListView:onClickOKBtn( ... )
    if self.params.okCallBack then
        self.params.okCallBack()
    end
    self:closeSelf()
end 
function PveDiscardListView:onClickCancelBtn( ... )
    self:closeSelf()
end 
function PveDiscardListView:setCancelBtn()
    self.ui.m_btn2:setVisible(true)
    self.ui.m_btn2:setPositionX(150)
    self.ui.m_btn1:setPositionX(-150)
end

function PveDiscardListView:closeSelf( ... )
    PopupViewController:call("removePopupView", self)
end 

function PveDiscardListView:onEnter( ... )
end
function PveDiscardListView:onExit( ... )
end


return PveDiscardListView