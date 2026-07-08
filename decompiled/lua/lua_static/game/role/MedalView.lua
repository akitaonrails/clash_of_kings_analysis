---------------------------AchieveNodeViewCell--------------------------
local selectMedalId = ""
local medalType_My = 0
local medalType_Other = 1

local MedalNewNode = class("MedalNewNode",
	function()
		return cc.Node:create()
	end
)
MedalNewNode.__index = MedalNewNode

local MedalCell = class("MedalCell",
	function()
		return cc.Layer:create()
	end
)
MedalCell.__index = MedalCell

function MedalNewNode:create(_type)
	local node = MedalNewNode.new()
	if (node:initNode(_type)) then
		return node
	end
end

function MedalNewNode:initNode(_type)
	CCLoadSprite:call("doResourceByCommonIndex", 310, true)
	CCLoadSprite:call("loadDynamicResourceByName", "medal")
	self.m_type = _type or medalType_My

	local height = (_type == 0) and 0 or 100
	local proxy = cc.CCBProxy:create()
	local ccbUri = "MedalNewNode_v2.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)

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

	self:addChild(node)

	local size = node:getContentSize()
	self:setContentSize(size)
	node:setAnchorPoint(ccp(0, 1))

	local winSize = getWinSize()
	local extH = winSize.height - 852
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		extH = winSize.height - 2048
	end

	local listSize = self.m_listNode:getContentSize()
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self.m_listNode:setContentSize(CCSizeMake(1536, listSize.height + height + extH))
	else
		self.m_listNode:setContentSize(CCSizeMake(640, listSize.height + height + extH))
	end
	self.m_rdMsgLabel:setString(getLang("137405"))

	local sy = self.m_rdMsgLabel:getScaleY()
	local msgH = self.m_rdMsgLabel:getContentSize().height * sy
	local msgSize = self.m_msgNode:getContentSize()
	if (msgH > msgSize.height) then
		local scrollView = cc.ScrollView:create(msgSize)
		self.m_msgNode:addChild(scrollView)

		self.m_rdMsgLabel:retain()
		self.m_rdMsgLabel:removeFromParent()
		scrollView:addChild(self.m_rdMsgLabel)
		self.m_rdMsgLabel:setPosition(ccp(0, 0))
		scrollView:setContentSize(CCSizeMake(msgSize.width, msgH))
		scrollView:setContentOffset(ccp(0, msgSize.height - msgH))
	end

	selectMedalId = ""

	local viewSize = self.m_listNode:getContentSize()
	self.m_tableView = cc.TableView:create(viewSize)
	self.m_listNode:addChild(self.m_tableView)

	local cellSizeForTable = function(tab, idx)
		return self:cellSizeForTable(tab, idx)
	end
	local tableCellAtIndex = function(tab, idx)
		return self:tableCellAtIndex(tab, idx)
	end
	local numberOfCellsInTableView = function(tab)
		return self:numberOfCellsInTableView(tab)
	end

	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)

	return true
end

function MedalNewNode:cellSizeForTable(table, idx)
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		return 1536, 456
	end
	return 640, 228
end

function MedalNewNode:tableCellAtIndex(table, idx)
	local cell = table:dequeueCell()
	local index = idx * 3
	local arr = CCArray:create()
	for i = 0, 2, 1 do
		if (index + i < self.m_data:count()) then
			arr:addObject(self.m_data:objectAtIndex(index + i))
		end
	end

	if (cell == nil) then
		local node = MedalNewNodeCell:create(arr, self.m_type, self)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	else
		local node = cell:getChildByTag(666)
		node:setData(arr, self.m_type, self)
	end

	return cell
end

function MedalNewNode:numberOfCellsInTableView( table )
	return math.ceil(self.m_data:count() / 3)
end

function MedalNewNode:onEnter()
	CCLoadSprite:call("doResourceByCommonIndex", 503, true)
	selectMedalId = ""
	if (self.m_type == medalType_Other) then
		self.m_data = AchievementController:call("getInstance"):call("getOtherMedalInfo")
		self.m_data:retain()
	else
		self.m_data = AchievementController:call("getInstance"):call("getMyMedalInfo")
		self.m_data:retain()
	end
	self.m_tableView:reloadData()
end

function MedalNewNode:onExit()
	CCLoadSprite:call("doResourceByCommonIndex", 503, false)
	local medalid = GlobalData:call("shared"):getProperty("medalid")
	if (selectMedalId ~= "" and selectMedalId ~= medalid) then
		GlobalData:call("shared"):setProperty("medalid", selectMedalId)
		AchievementController:call("getInstance"):call("changePlayerMedalId")
	end
end

function MedalNewNode:onCleanup()
	CCLoadSprite:call("doResourceByCommonIndex", 310, true)
	self.m_data:release()
	self:unregisterScriptHandler()
end

--------------------------------------------------------------------------

MedalNewNodeCell = class("MedalNewNodeCell",
	function()
		return cc.Layer:create() 
	end
)
MedalNewNodeCell.__index = MedalNewNodeCell

function MedalNewNodeCell:create(arr, _type, medalViewNode)
	local node = MedalNewNodeCell.new()
	if (node:initNode(arr, _type, medalViewNode)) then
		return node
	end
end

function MedalNewNodeCell:initNode(arr, _type, medalViewNode)
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self:setContentSize(CCSizeMake(1536, 456))
	else
		self:setContentSize(CCSizeMake(640, 208))
	end

	local bg0 = CCLoadSprite:call("createSprite", "KIng_picture_05.png")
	local bg1 = CCLoadSprite:call("createSprite", "KIng_picture_05.png")

	bg0:setPosition(ccp(160, 20))
	bg1:setPosition(ccp(480, 20))

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		bg0:setAnchorPoint(ccp(0, 0))
		bg1:setAnchorPoint(ccp(0, 0))
		bg0:setPosition(ccp(0, 0))
		bg1:setPosition(ccp(768, 0))

		local scalex = 768 / 320
		bg0:setScaleX(scalex)
		bg1:setScaleX(scalex)

		local scaley = 2
		bg0:setScaleY(scaley)
		bg1:setScaleY(scaley)
	end

	bg0:setZOrder(0)
	bg1:setZOrder(0)
	self:addChild(bg0)
	self:addChild(bg1)
	self:setData(arr, _type, medalViewNode)

	return true
end

function MedalNewNodeCell:setData(arr, _type, medalViewNode)
	local medalId = ""
	for i = 0, 2, 1 do
		if (i < arr:count()) then
			medalId = arr:objectAtIndex(i):getCString()
		end

		if (self:getChildByTag(i) == nil) then
			local cell = MedalCell:create("", _type, medalViewNode)
			cell:setTag(i)
			cell:setPosition(ccp(210 * i, 0))
			if CCCommonUtilsForLua:isIosAndroidPad() then
				cell:setPosition(ccp(490 * i + 90, 0))
			end
			cell:setZOrder(100)
			self:addChild(cell)
		end

		if (i < arr:count()) then
			local cell = self:getChildByTag(i)
			cell:setData(medalId, _type, medalViewNode)
			cell:setVisible(true)
		else
			self:getChildByTag(i):setVisible(false)
		end
	end
end

--------------------------------------------------------
local MEDAL_RED = 0
local MEDAL_BULE = 1
local MEDAL_PURPLE = 2


function MedalCell:create(medalId, _type, medalViewNode)
	local node = MedalCell.new()
	if (node:initNode(medalId, _type, medalViewNode)) then
		return node
	end
end

function MedalCell:initNode(medalId, _type, medalViewNode)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "MedalCell_v2.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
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
	self:ignoreAnchorPointForPosition(false)
	self:setAnchorPoint(ccp(0, 0))

	local size = node:getContentSize()
	self:setContentSize(size)
	self.m_rectSp:setVisible(false)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.medalViewNode = medalViewNode

	return true
end



function MedalCell:setData(medalId, _type)
	self.m_type = _type
	self.m_rectSp:setVisible(false)
	self.m_hasMedal = false
	if (_type == medalType_My) then
		local medalInfos = AchievementController:call("getInstance"):toTable("m_myMedalInfos")
		medalInfos = medalInfos["m_myMedalInfos"]
		if (medalInfos[medalId]) then
			self.m_medalInfo = medalInfos[medalId]
			local medalId1 = self.m_medalInfo:getProperty("medalId")
			local medalId2 = GlobalData:call("shared"):getProperty("medalid")
			if (medalId1 == tonumber(medalId2)) then
				self.m_rectSp:setVisible(true)
			end
			self.m_hasMedal = true
		end
	else
		local otherMedalInfos = AchievementController:call("getInstance"):toTable("m_otherMedalInfos")
		otherMedalInfos = otherMedalInfos["m_otherMedalInfos"]
		if (otherMedalInfos[medalId]) then
			self.m_medalInfo = otherMedalInfos[medalId]
			self.m_hasMedal = true
		end
	end

	if (not self.m_hasMedal) then return end

	local frameName = self.m_medalInfo:getProperty("icon_main")
	if (CCLoadSprite:call("getSF", frameName) == nil) then
		frameName = "medal_1.png"
	end

	local frame = CCLoadSprite:call("loadResource", frameName)
	self.m_medalIcon:setSpriteFrame(frame)

	local hasGet = self.m_medalInfo:getProperty("hasGet")
	if (hasGet) then
		CCCommonUtilsForLua:setSpriteGray(self.m_medalIcon, false)
		self.m_nameTTF:setString(self.m_medalInfo:getProperty("name"))
		if (not CCCommonUtilsForLua:isIosAndroidPad()) then
			if (self.m_nameTTF:getContentSize().height > 60) then
				self.m_nameTTF:setPositionY(self.m_nameTTF:getPositionY() - 10)
			end
		end
		self:addParticle()
	else
		CCCommonUtilsForLua:setSpriteGray(self.m_medalIcon, true)
		self.m_nameTTF:setString(getLang("137406"))
	end

	local starSp
	local nameStr = ""
	local level = self.m_medalInfo:getProperty("level")
	if (level > 5) then
		self.m_starNode:setVisible(false)
		self.m_speStarNode:setVisible(true)
		local speStarStr = "X"
		speStarStr = speStarStr .. tostring(level)
		self.m_speStarTTF:setString(speStarStr)
		return
	end

	self.m_speStarNode:setVisible(false)
	self.m_starNode:setVisible(true)

	for i = 0, 4, 1 do
		nameStr = (i < level and hasGet) and "icon_xingxing01.png" or "icon_xingxing02.png"
		starSp = self.m_starNode:getChildByTag(i)
		if (starSp) then
			local frame = CCLoadSprite:call("loadResource", nameStr)
			starSp:setSpriteFrame(frame)
		end
	end
end

function MedalCell:getMedalIconColor()
	local medalId = self.m_medalInfo:getProperty("medalId")
	local colorMap = {}
	local myMedalInfos = AchievementController:call("getInstance"):toTable("m_myMedalInfos")
	myMedalInfos = myMedalInfos["m_myMedalInfos"]
	if (myMedalInfos[tostring(medalId)] == nil) then return end

	local medal = myMedalInfos[tostring(medalId)]
	local color1 = ""
	local color2 = ""

	local icon_color = medal:getProperty("icon_color")
	if (icon_color == MEDAL_RED) then
		color1 = "255,100,0,100,0,0,0,0"
        color2 = "200,50,0,100,5,0,10,0"
    elseif (icon_color == MEDAL_BULE) then
    	color1 = "0,150,255,100,0,0,5,0"
        color2 = "0,150,255,100,0,0,5,0"
    elseif (icon_color == MEDAL_PURPLE) then
    	color1 = "100,50,255,100,0,0,0,0"
        color2 = "55,35,255,100,0,0,10,0"
    else
    	color1 = "255,100,0,100,0,0,0,0"
        color2 = "200,50,0,100,5,0,10,0"
    end

    local strVec = string.split(color1, ",")
    local floVec = {}
    for i = 0, #strVec - 1, 1 do
    	floVec[#floVec + 1] = tonumber(strVec[i + 1]) / 255
    end

    colorMap[1] = floVec

    local strVec = string.split(color2, ",")
    local floVec2 = {}
    for i = 0, #strVec - 1, 1 do
    	floVec2[#floVec2 + 1] = tonumber(strVec[i + 1]) / 255
    end

    colorMap[2] = floVec2

    return colorMap
end

function MedalCell:addParticle()
	self.m_touchNode:removeAllChildren()

	if (not self.m_medalInfo) then return end
	local hasGet = self.m_medalInfo:getProperty("hasGet")
	if (not self.m_hasMedal or not hasGet) then return end

	local touchSize = self.m_touchNode:getContentSize()
	for i = 1, 2, 1 do
		local colorMap = self:getMedalIconColor()
		local pname = string.format("Achievement_%d", i)
		local particle = ParticleController:call("createParticle", pname)
		particle:setAnchorPoint(ccp(0.5, 0.5))
		particle:setPosition(ccp(touchSize.width / 2, touchSize.height / 2))

		local v = colorMap[i]
		if (#v ~= 8) then return end

		local sColor = cc.c4f(v[1], v[2], v[3], v[4])
		particle:setStartColor(sColor)

		local eColor = cc.c4f(v[5], v[6], v[7], v[8])
		particle:setEndColor(eColor)
		particle:setScale(1.3)

		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			particle:setScale(2.6)
		end
		self.m_touchNode:addChild(particle)
	end
end

function MedalCell:getParentTouchNode()
	local mainView = WallOfHonor:getInstance()
	if (mainView) then return mainView.m_achieveNodeView.m_tableView end
end

function MedalCell:onTouchBegan(x, y)
	-- local node = self:getParentTouchNode()
	-- if (node == nil) then return false end
	self.m_touchPoint = ccp(x, y)
	MyPrint("onTouchBegan1", isTouchInside(self.m_touchNode, x, y))
	-- MyPrint("onTouchBegan2", isTouchInside(node, x, y))
	-- local pos = node:getParent():convertToNodeSpace(cc.p(x, y))
 --    local rect = node:getBoundingBox()
    --MyPrint("pos", pos.x, pos.y)
    --MyPrint("rect", rect.x, rect.y, rect.width, rect.height)
	--return isTouchInside(self.m_touchNode, x, y) and isTouchInside(node, x, y)
	return isTouchInside(self.m_touchNode, x, y) and (self.medalViewNode and self.medalViewNode:isVisible())
end

function MedalCell:onTouchEnded(x, y)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	local info = ""
	if (self.m_medalInfo and self.m_medalInfo:getProperty("hasGet")) then
		local name = self.m_medalInfo:getProperty("name")
		info = getLang("137407", name)
		if (self.m_type == medalType_My) then
			local medalId = self.m_medalInfo:getProperty("medalId")
			selectMedalId = tostring(medalId)
		end
		if (self.m_type == medalType_Other) then
			local achievement = self.m_medalInfo:getProperty("achievement")
			local langKey = CCCommonUtilsForLua:getPropById(achievement, "type")
			info = getLang("137408", getLang(langKey))
		end
		if (self.m_type == medalType_My) then
			CCSafeNotificationCenter:call("postNotification", "MEDALCELL_TOUCH")
			self.m_rectSp:setVisible(true)
		end
	else
		local achievement = self.m_medalInfo and self.m_medalInfo:getProperty("achievement") or ""
		--MyPrint("achievement", achievement)
		local langKey = CCCommonUtilsForLua:getPropById(achievement, "type")
		--MyPrint("langKey", langKey)
		info = getLang("137408", getLang(langKey))
	end
	CCCommonUtilsForLua:call("flyHint", "", "", info)
end

function MedalCell:touchCallBack(pObj)
	self.m_rectSp:setVisible(false)
end

function MedalCell:onEnter()
	local function callback(pObj) self:touchCallBack(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MEDALCELL_TOUCH")
	self:addParticle()
end

function MedalCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MEDALCELL_TOUCH")
end

function MedalCell:onCleanup()
	-- body
end

return MedalNewNode