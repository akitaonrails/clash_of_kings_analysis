local Max_cell_size = 12
local ArmsDrillBoxRewardCell = Drequire("game.anniversary11.ArmsDrill.ArmsDrillBoxRewardCell")
local ArmsDrillBoxRewardView = class('ArmsDrillBoxRewardView', PopupBaseView)

function ArmsDrillBoxRewardView:create(rewardArr, dataList, baseView)
	local view = ArmsDrillBoxRewardView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillBoxRewardView_ui"):create(view, 0)
    if view:initView(rewardArr, dataList, baseView) == false then
        return nil
    end
    return view
end

function ArmsDrillBoxRewardView:initView(rewardArr, dataList, view)
	self.m_view = view
	self.m_rewardArr = rewardArr
	self.m_dataList = dataList
    self:registerTouchFuncs()
	self:setData(dataList)
    self:showAnimBg()
    return true
end

-- 生成奖励项
function ArmsDrillBoxRewardView:setData( dataList )
	local max_size = Max_cell_size
	self.itemSize = 0			-- 奖品数量
	if dataList then
		-- 解析物品
		self.itemSize = math.min(#dataList, max_size)
		self.itemSize2 = self.itemSize
		for i=1,self.itemSize do
			local item = dataList[i]
			local cell = ArmsDrillBoxRewardCell:create(item)
			cell:setView(self)
			cell:setTag(i)
			cell:setScale(0.8)
			cell:setPosition(self:getCellPosition(i))
			self.ui.m_bg:addChild(cell)
		end

		-- 如果最终只抽到一个奖品，则将奖品居中显示
		if self.itemSize == 1 then
			local cell = self.ui.m_bg:getChildByTag(1)
			if cell then
				local sizeBg = self.ui.m_bg:getContentSize()
				local sizeCell = cell:getContentSize()
				cell:setScale(1)
				cell:setPosition((sizeBg.width -sizeCell.width)/ 2, (sizeBg.height - sizeCell.height)/ 2)
			end

			self.ui.m_labelGet:setString(getLang('169846'))	--169846=恭喜获得
		else
			self.m_items = dataList
		end
	else
		Dprint("ArmsDrillBoxRewardViewCell:setData dict is nil")
	end
end

function ArmsDrillBoxRewardView:initGrid()
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	local size = self.ui.m_bg:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
	self.m_tableView:setAnchorPoint(cc.p(0,0))
    self.ui.m_bg2:addChild(self.m_tableView)
end

-- 获取单元格位置
function ArmsDrillBoxRewardView:getCellPosition( index )
	index = atoi(index)
	local startX = 55
	local startY = 400
	local idx1 = math.floor((index-1)/3)
	local idx2 = (index-1)%3
	return ccp(startX+150*idx2, startY-140*idx1)
end

-- 背景动画
function ArmsDrillBoxRewardView:showAnimBg(  )
	local delay = 0
	if self.ui.m_sprBg then
		local scaleTo1 = cc.ScaleTo:create(0.2, 8)
		local scaleTo2 = cc.ScaleTo:create(0.1, 8, 7.5)
		local scaleTo3 = cc.ScaleTo:create(0.1, 8, 8)

		local function callback() self:showAnimCell() end
    	local call = cc.CallFunc:create(callback)
		local sequence = cc.Sequence:create(scaleTo1, scaleTo2, scaleTo3, call)
		self.ui.m_sprBg:runAction(sequence)
	else
		self:showAnimCell()
	end
end

-- 奖励项动画
function ArmsDrillBoxRewardView:showAnimCell(  )
	if self.ui.m_lineLeft then
		self.ui.m_lineLeft:setVisible(true)
	end
	if self.ui.m_lineRight then
		self.ui.m_lineRight:setVisible(true)
	end

	self.itemIndex = 1
	local delt = 0.1
	if self.itemSize <= 1 then
		delt = 0
	end
	self.m_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateItem() end, delt, false)
end

-- 奖励物品逐个显示
function ArmsDrillBoxRewardView:updateItem(  )
	if self.itemIndex <= self.itemSize then
		local cell = self.ui.m_bg:getChildByTag(self.itemIndex)
		if cell then
			cell:showAnim(self.itemSize)
		end
	    if self.itemIndex == self.itemSize then
            self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
        end
    end
    self.itemIndex = self.itemIndex + 1
end

function ArmsDrillBoxRewardView:cellAniEnd()
	self.itemSize2 = self.itemSize2 - 1
	if self.m_items and #self.m_items > Max_cell_size and self.itemSize2 <= 0 then
		self.ui.m_bg:setVisible(false)
		self:initGrid()
	end
end

function ArmsDrillBoxRewardView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function ArmsDrillBoxRewardView:onTouchMoved(x, y)
end

function ArmsDrillBoxRewardView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_baseNode, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		-- PopupViewController:call("removePopupView", self)
		self:onClickBtnOK()
	end
end

function ArmsDrillBoxRewardView:onClickBtnOK()
	self.m_view:flyBoxReward(self.m_rewardArr, self.m_dataList)
    PopupViewController:call("removePopupView", self)
end

function ArmsDrillBoxRewardView:onEnter()
    
end

function ArmsDrillBoxRewardView:onExit()
    if self.m_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.m_scheduleId)
    end
end

function ArmsDrillBoxRewardView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_items then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self.m_items[luaIdx]

    if not cell then 
        cell = ArmsDrillBoxRewardCell:create(itemData)
    end
	cell:refreshItem(itemData)
	return cell
end

function ArmsDrillBoxRewardView:numberOfCellsInTableView()
    return math.ceil(#self.m_items/3)
end

function ArmsDrillBoxRewardView:numberOfGridsInCell()
    return 3
end

function ArmsDrillBoxRewardView:gridSizeForTable()
    return 150, 140
end

return ArmsDrillBoxRewardView