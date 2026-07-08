-- @Author:fenghaibin 
-- @Date: 2022-07-05
-- @Description: 不稳定智慧商店layer

local UnstableShopLayer = class("UnstableShopLayer", function() 
    return cc.Layer:create() 
end)

function UnstableShopLayer:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"UnstableShopLayer.ccbi",0,param.viewSize,true)
    self.m_cellClass = param.cellClass
	self:initView(param)
end

function UnstableShopLayer:initView(param)
    self:initTableView()
    self:refreshView(param)
end

function UnstableShopLayer:refreshView(param)
	if not table.isNilOrEmpty( param.data ) then
        local data = param.data
		self.m_data = data
        local offset = self.m_tableView:getContentOffset()
        self.m_tableView:reloadData()
        if not self.m_hadInit then
            self.m_hadInit = true
        else
            self.m_tableView:setContentOffset(offset)
        end    
	end
end

function UnstableShopLayer:switchPageData(param)
    if not table.isNilOrEmpty( param.data ) then
        local data = param.data
		self.m_data = data
        self.m_tableView:reloadData()  
	end
end

function UnstableShopLayer:initTableView( )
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
end

function UnstableShopLayer:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        if self.m_cellClass then
            cell = self.m_cellClass:create()
        else
            cell = Drequire("game.activity.luckycat.LuckyCatShopCell"):create()
        end
        if cell.setMessagePosted then
            cell:setMessagePosted("on_unstable_shop_buy")
        end
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function UnstableShopLayer:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 3) or 3
end

function UnstableShopLayer:numberOfGridsInCell()
    return 3
end

function UnstableShopLayer:gridSizeForTable()
    return 208, 260
end

return UnstableShopLayer