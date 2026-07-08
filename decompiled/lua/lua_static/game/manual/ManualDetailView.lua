local ManualDetailView = class("ManualDetailView",
	function()
		return PopupBaseView:create() 
	end
)
ManualDetailView.__index = ManualDetailView

local ManualDetailCell = class("ManualDetailCell",
	function()
		return cc.Layer:create()
	end
)
ManualDetailCell.__index = ManualDetailCell

local manager = require("game.manual.ManualManager")

function ManualDetailView:create(data)
	local view = ManualDetailView.new()
	if view:initView(data) then return view end
end


function ManualDetailView:initView(data)
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		local addHeight = self:getExtendHeight()
		local winSize = cc.Director:sharedDirector():getIFWinSize()
		local bgBatch = CCCommonUtilsForLua:call("makeBatchBG", self, winSize, ccp(0, 0), 1)
		bgBatch:setPositionY(-addHeight)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "Manual_lua.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)
		MyPrint("addHeight ManualDetailView", addHeight)
		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		self.m_data = manager:getDetailConfig(data.id)
		self.m_detailListNode:setPositionY(self.m_detailListNode:getPositionY() - addHeight)
		self.m_titleTxt:setString(getLang("161000"))


		-- 加载动态资源
		local zipName = "manual"
		local plistName= "manual.plist"
		local icon = data.pic .. ".png"
		local iconSpr = createDynamicResSpr(zipName, plistName, icon, "Common/common506.plist", "57084_ad1.png")
		--local icon = CCLoadSprite:call("createSprite", "57084_ad1.png")
		local clipNode = CCClipNode:call("create", 640, 418)
		clipNode = tolua.cast(clipNode, "cc.Node")
		clipNode:setAnchorPoint(ccp(0, 0))
		--clipNode:ignoreAnchorPointForPosition(true)
		clipNode:addChild(iconSpr)
		iconSpr:setAnchorPoint(ccp(0, 0))
		iconSpr:setPosition(320, 238.5)
		--iconSpr:ignoreAnchorPointForPosition(true)
		--iconSpr:setPosition(320, 175)
		self.m_detailPicNode:addChild(clipNode)

		local name = data.name
		local desc = data.desc
		self.m_detailNameLabel:setString(getLang(name))
		self.m_detailDesLabel:setString(getLang(desc))
		self.m_detailDesLabel:setDimensions(500, 88)
		self.m_detailDesLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
		self.m_detailDesLabel:setVerticalAlignment(cc.TEXT_ALIGNMENT_CENTER)

		local oldSize = self.m_detailListNode:getContentSize()
		self.m_detailListNode:setContentSize(cc.size(oldSize.width, oldSize.height + addHeight))

		self.m_tableView = cc.TableView:create(self.m_detailListNode:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_detailListNode:addChild(self.m_tableView)

		return true
	end

	return false
end

function ManualDetailView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.m_tableView:reloadData()
	self.m_tableView:setTouchEnabled(false)
	self.m_tableView:setTouchEnabled(true)
end

function ManualDetailView:onExit()
	-- body
end

function ManualDetailView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		--return 1536, 432
	end

	return 640, 180
end

function ManualDetailView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end

	local cell = table:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.m_data[idx + 1])
	else
		cell = cc.TableViewCell:create()
		local node = ManualDetailCell:create(self.m_data[idx + 1])
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function ManualDetailView:numberOfCellsInTableView(table)
	MyPrint("ManualDetailView ", #self.m_data)
	return #self.m_data
end

function ManualDetailView:onTipBtnClick()
	FaqHelper:call("showSingleFAQ", "45260")
end

-----------------------ManualDetailCell--------------------------

function ManualDetailCell:create(data)
	local node = ManualDetailCell.new()
	if node:initNode(data) then
		return node 
	end
end

function ManualDetailCell:initNode(data)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "ManualDetailCell_lua.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	node:registerScriptHandler(onNodeEvent)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		--self:setScale(2.4)
	end

	self:addChild(node)
	self:setData(data)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	return true
end

function ManualDetailCell:setData(data)
	self.m_data = data

	--local icon = CCCommonUtilsForLua:call("getIcon", self.m_data.icon)
	MyPrint("icon", icon)
	local icon = self.m_data.icon .. ".png"
	--local icon = "item001.png"
	local iconSpr = CCLoadSprite:call("createSprite", icon)
	self.m_picNode:addChild(iconSpr)
	--图片特殊处理
	--龙晶
	if self.m_data.gotype == "4" then
		iconSpr:setPosition(10, 10)
		iconSpr:setScale(0.9)
	--巨龙
	elseif self.m_data.gotype == "5" then
		iconSpr:setScale(0.6)
	end

	local name = self.m_data.name
	local desc = self.m_data.desc
	self.m_nameLabel:setString(getLang(name))
	self.m_desLabel:setString(getLang(desc))
	self.m_tipBtn:setPositionY(142)

	local visible = manager:isSystemNewVisible(self.m_data.id)
	self.m_newNode:setVisible(visible)
end

function ManualDetailCell:onEnter()
	MyPrint("ManualDetailCell:onEnter")
	local calcId = self.m_data.calc_method
	local goType = self.m_data.gotype
	local stars = manager:getSystemStars(calcId, goType)
	--local stars = 3.5
	self:showStars(stars)
end

function ManualDetailCell:onExit()
	-- body
end

function ManualDetailCell:showStars(stars)
	local starsCeil = math.ceil(stars)
	local halfStar = false
	if starsCeil > stars then
		halfStar = true
	end
	--清理
	for i = 1, 5 do
		local starSp = self.m_starNode:getChildByTag(i)
		if (starSp) then
			starSp:removeAllChildren()
		end
	end

	for i = 1, starsCeil, 1 do
		local starSp = self.m_starNode:getChildByTag(i)
		if (starSp) then
			if (halfStar) then
				if (i == starsCeil) then
					local star = CCLoadSprite:call("createSprite", "icon_xingxing01.png")
					star:setAnchorPoint(ccp(0, 0))
					local clipNode = CCClipNode:call("create", 25, 50)
					clipNode = tolua.cast(clipNode, "cc.Node")
					clipNode:setAnchorPoint(ccp(0, 0))
					clipNode:addChild(star)
					starSp:addChild(clipNode)
				else
					local star = CCLoadSprite:call("createSprite", "icon_xingxing01.png")
					star:setAnchorPoint(ccp(0, 0))
					starSp:addChild(star)
				end
			else
				local star = CCLoadSprite:call("createSprite", "icon_xingxing01.png")
				star:setAnchorPoint(ccp(0, 0))
				starSp:addChild(star)
			end
		else
			--continue
		end
	end
end

function ManualDetailCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if isTouchInside(self.m_tipBtn, x, y) then
		return false
	end

	if isTouchInside(self.m_touchNode, x, y) then
		return true
	end

	return false
end

function ManualDetailCell:onTouchEnded(x, y)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 20) then
		return
	end

	manager:gotoSystem(self.m_data.gotype, self.m_data.id)
end

function ManualDetailCell:onTipBtnClick()
	PopupViewController:addPopupView(TipsView:call("create",_lang(self.m_data.tips)))
end

return ManualDetailView