

local DLSCodeChoiceView = class("DLSCodeChoiceView",
	function()
		return PopupBaseView:create() 
	end
)
DLSCodeChoiceView.__index = DLSCodeChoiceView
local control = NCPetController:getInstance()

local DLSCodeCell = class("DLSCodeCell",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeCell.__index = DLSCodeCell

local KnightTitleCell = class("KnightTitleCell",
	function()
		return cc.Layer:create() 
	end
)
KnightTitleCell.__index = KnightTitleCell


function DLSCodeChoiceView:create(callback,data,wordsId)
	local knightView = DLSCodeChoiceView.new()
	if knightView:initView(callback,data,wordsId) then return knightView end
end


function DLSCodeChoiceView:initView(callback,data,wordsId)
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		local ccbUri = "DLSCodeChoosePopup.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			Dprint("@@ DLSCodeChoiceView", event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		-- self.oldSize = self.m_infoList:getContentSize()
		-- self.m_tableView = cc.TableView:create(self.oldSize)
		-- self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		-- self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		-- self.m_tableView:setDelegate()
		-- self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		-- self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		-- self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		-- self.m_infoList:addChild(self.m_tableView)
		CCCommonUtilsForLua:setButtonTitle(self.m_useGoldBtn, getLang("52660815"))
		self.m_nameLab:setString(getLang("52660924"))
		self.m_waitInterface = nil
		self.m_callback = callback
		self.m_data = data
		self.m_wordsId = wordsId
		
		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)

		self.m_select = 0
		self.m_words = {}
		self.m_selectNode = {}
		for i = 1, 5, 1 do
			self["m_condiationNode"..i]:setVisible(false)
			self["m_selectBg"..i]:setVisible(false)
			if i<= #data.wordsArr and data.wordsArr[i].isMax == "0" then
				table.insert(self.m_words,data.wordsArr[i])
			end
		end
		for i = 1, #self.m_words, 1 do
			self["m_condiationNode"..i]:setVisible(true)
			self.m_selectNode[i] = self["m_selectBg"..i]
			local config = DLSCodeController:getInstance():getConfigModel():getWordsConfigById(self.m_words[i].configId)
			self["m_conditionLab"..i]:setString(getLang(config.name))
			if wordsId == self.m_words[i].configId then
				self.m_selectNode[i]:setVisible(true)
				self.m_select = i
			end
		end
		return true
	end

	return false
end

function DLSCodeChoiceView:onSelectClick(pSender, event)
	local tag = pSender:getTag()
	if tag == self.m_select then
		return
	end
	self.m_select = tag
	for i = 1, #self.m_selectNode, 1 do
		self.m_selectNode[i]:setVisible(tag == i)
	end
	--self.m_selectConfigId = self.m_data.wordsArr[tag].configId
end

function DLSCodeChoiceView:onUseClick()
	if self.m_callback and self.m_select > 0 then
		local wordsId = self.m_words[self.m_select].configId
		self.m_callback(wordsId)
	end
	self:closeSelf()
end

function DLSCodeChoiceView:onEnter()

	Dprint("@@ DLSCodeChoiceView:onEnter")	
	
end

function DLSCodeChoiceView:onExit()

end

function DLSCodeChoiceView:onCleanup()
	--self = nil
	self:closeSelf()
end


function DLSCodeChoiceView:onTouchBegan(x, y)
	local visible = self.m_touchNode:isVisible()
	local touch = isTouchInside(self.m_touchNode, x, y)
	if (visible and not touch) then
		return true
	end

	return false
end

function DLSCodeChoiceView:onTouchEnded(x, y)
	if not isTouchInside(self.m_touchNode,x,y) then
		--self:onUseClick()
		self:closeSelf()
	end
end

function DLSCodeChoiceView:cellSizeForTable(table, idx)
	if (idx >= #self.m_curList) then return 0, 0 end
	
	return 640, 70
end

function DLSCodeChoiceView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_curList) then return end

	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(self.m_curList[idx + 1], classOpenVec[idx + 1], idx + 1) end
	else
		cell = cc.TableViewCell:create()
		local node = DLSCodeCell:create(self.m_curList[idx + 1], classOpenVec[idx + 1], idx + 1, self.m_infoList)
		node:setTag(666)
		cell:addChild(node)
	end

	return cell
end

function DLSCodeChoiceView:numberOfCellsInTableView(table)
	return #self.m_curList or 0
end

------------------------DLSCodeCell-----------------------------

function DLSCodeCell:create(itemId, idx)
	local node = DLSCodeCell.new()
	if (node:initNode(itemId, idx)) then
		return node
	end
end

function DLSCodeCell:initNode(itemId, idx)
	local ccbUri = "DLSCodeCell_lua.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)

	self:setData(itemId, idx)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end


function DLSCodeCell:setData(itemId, idx)
	self.m_itemId = itemId
	self.m_type = _type
	self.m_idx = idx

	

end

function DLSCodeCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if (not isTouchInside(self.m_touchNode, x, y)) then
		return false
	end

	
	return false
end

function DLSCodeCell:onTouchMoved(x, y)
	
end

function DLSCodeCell:onTouchEnded(x, y)
	
	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end


end

function DLSCodeCell:onClickOpen(ration)
	
end

return DLSCodeChoiceView