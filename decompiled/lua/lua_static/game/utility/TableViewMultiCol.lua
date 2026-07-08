-- //
-- //  TableViewMultiCol.lua
-- //  IF
-- //
-- //  Created by suhongping on 16-12-06.
-- //
-- //

local TableViewMultiCol = class("TableViewMultiCol", 
	function()
    	return CCNode:create()
	end
)

function TableViewMultiCol:ctor(viewSize)
	self.m_tableView = CCTableView:create(viewSize)
	self:addChild(self.m_tableView)
	self.viewSize = viewSize
	self.m_pGridsFreed = {}

	local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
	local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
	local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	local scrollViewDidScroll = function(tab) return self:scrollViewDidScroll(tab) end

	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		elseif event == "cleanup" then
			self:onCleanup()
		end
	end
  	self:registerScriptHandler(onNodeEvent)
end

function TableViewMultiCol:touchInside(x, y)
    if self:getParent() == nil then
        return false
    end

    local pos = self:getParent():convertToNodeSpace(cc.p(x,y))
    local rect = self.m_tableView:getBoundingBox()
    if cc.rectContainsPoint(rect, pos) == true then
        return true
    end

    return false
end

function TableViewMultiCol:onEnter()
	-- body
end

function TableViewMultiCol:onExit()
	-- body
end

function TableViewMultiCol:onCleanup()
	self = nil
end

function TableViewMultiCol:setDirection(direction)
	self.direction = direction
	self.m_tableView:setDirection(direction)
end

function TableViewMultiCol:setVerticalFillOrder(order)
	self.m_tableView:setVerticalFillOrder(order)
end

function TableViewMultiCol:setTouchEnabled(enable)
	self.m_tableView:setTouchEnabled(enable)
end

function TableViewMultiCol:setSwallowsTouches( ... )
	self.m_tableView:setSwallowsTouches(...)
end

function TableViewMultiCol:setBounceable(bounce)
	if self.m_tableView and self.m_tableView.setBounceable then
		self.m_tableView:setBounceable(bounce)
	end
end

function TableViewMultiCol:setContentOffset( ... )
	self.m_tableView:setContentOffset(...)
end

function TableViewMultiCol:setContentSize(size)
	self.viewSize = size
	self.m_tableView:setViewSize(size)
	self.m_tableView:setContentSize(size)
end

function TableViewMultiCol:setDelegate(delegate)
	self.delegate = delegate
end

function TableViewMultiCol:reloadData()
	self.m_tableView:reloadData()
end

function TableViewMultiCol:getContainer()
	return self.m_tableView:getContainer()
end

function TableViewMultiCol:getContentSize(  )
	return self.m_tableView:getContentSize()
end

function TableViewMultiCol:cellSizeForTable(tab, idx)
	if (not self.delegate) then return end

	local width, height = self.delegate.gridSizeForTable(self, idx)
	if (self.direction == kCCScrollViewDirectionHorizontal) then
		height = height * self.delegate.numberOfGridsInCell(self)
	else
		width =  width * self.delegate.numberOfGridsInCell(self)
	end

	return width, height
end

function TableViewMultiCol:tableCellAtIndex(tab, idx)
	if (not self.delegate) then return end
	local numberOfCells = self.delegate.numberOfCellsInTableView(self)
	local numberOfGridsInCell = self.delegate.numberOfGridsInCell(self)

	local cell = tab:dequeueCell()
	if (not cell) then
		cell = cc.TableViewCell:create()
	else
		local childTable = cell:getChildren()
		for i=1,#childTable do
			local child = childTable[i]
			if child then 
				--MyPrint("child count", child:getReferenceCount())
				child:retain()
				self.m_pGridsFreed[#self.m_pGridsFreed + 1] = child   
			end
		end
		cell:removeAllChildren()
	end

	local gridSizeW, gridSizeH = self.delegate.gridSizeForTable(self, idx)
	local cellSizeW, cellSizeH = self:cellSizeForTable()
	cell:setContentSize(CCSizeMake(cellSizeW, cellSizeH))

	local startIndex = idx * numberOfGridsInCell
	local colIdx = 0
	for gridIdx = startIndex, numberOfGridsInCell + startIndex - 1 do
		local grid = self.delegate.gridAtIndex(self, gridIdx)
		if (grid) then
			if grid.setIdx then
				grid:setIdx(gridIdx)
			end
			grid:setTag(gridIdx)
			grid:setAnchorPoint(ccp(0, 0))

			if (self.direction == kCCScrollViewDirectionHorizontal) then
				local _vordering = self.m_tableView:getVerticalFillOrder()
				if (_vordering == cc.TABLEVIEW_FILL_TOPDOWN) then
					grid:setPosition(ccp(0, gridSizeH * (numberOfGridsInCell - colIdx - 1)))
				else
					grid:setPosition(ccp(0, gridSizeH * colIdx))
				end
			else
				grid:setPosition(ccp(gridSizeW * colIdx, 0))
			end

			cell:addChild(grid)
		end

		colIdx = colIdx + 1
	end
	return cell
end

function TableViewMultiCol:numberOfCellsInTableView(tab)
	if (not self.delegate) then return 0 end
	
	return self.delegate.numberOfCellsInTableView(tab)
end

function TableViewMultiCol:scrollViewDidScroll(tab)
	if self.delegate and self.delegate.scrollViewDidScroll then
		self.delegate.scrollViewDidScroll(tab)
	end
end

function TableViewMultiCol:dequeueGrid()
	local cell
	if (#self.m_pGridsFreed == 0) then
		cell = nil
	else
		cell = table.remove(self.m_pGridsFreed, 1)
		cell:autorelease()
	end

	return cell
end

function TableViewMultiCol:getGrideAtIndex(idx)
	-- 获取gride cell
	local numberOfGridsInCell = self.delegate.numberOfGridsInCell(self)
	local tabIdx = math.floor(idx/numberOfGridsInCell)
	local cell = self.m_tableView:cellAtIndex(tabIdx)
	if cell then
		return cell:getChildByTag(idx)
	end
end

function TableViewMultiCol:getContentOffset()
   return self.m_tableView:getContentOffset()
end

function TableViewMultiCol:setContentOffset( ... )
  self.m_tableView:setContentOffset(...)
end

function TableViewMultiCol:minContainerOffset()
   return self.m_tableView:minContainerOffset()
end

function TableViewMultiCol:maxContainerOffset()
	return self.m_tableView:maxContainerOffset()
end

--- 纵向滚动时，内容是否超出可视高度（未超出则无需内层滑动，可把滑动交给外层列表）
function TableViewMultiCol:hasVerticalScrollRange()
	if not self.m_tableView then
		return false
	end
	if self.direction == kCCScrollViewDirectionHorizontal then
		return false
	end
	local minOff = self.m_tableView:minContainerOffset()
	local maxOff = self.m_tableView:maxContainerOffset()
	if not minOff or not maxOff then
		return false
	end
	return math.abs(minOff.y - maxOff.y) > 1
end

return TableViewMultiCol