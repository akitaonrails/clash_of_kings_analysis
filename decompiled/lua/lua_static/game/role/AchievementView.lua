

local CELL_HEIGHT = 250
local CELL_OPEN_HEIGHT = 395
local ACHIEVEMENT_VISIBLE_STATE_CHANGE = "achievementVisibleChange"
local ACHIEVEMENT_STATE_CHAGE = "achievementStateChange"
local ACHIEVEMENT_MEDAL_GET = "ACHIEVEMENT_MEDAL_GET"
local ACHIEVEMENTNEWVIEW_CELL_CLICK = "achievementnewview_cell_click"

local AchieveNodeView = class("AchieveNodeView",
	function()
		return cc.Node:create()
	end
)
AchieveNodeView.__index = AchieveNodeView

local AchieveNodeViewCell = class("AchieveNodeViewCell",
	function()
		return cc.Layer:create()
	end
)
AchieveNodeViewCell.__index = AchieveNodeViewCell

function AchieveNodeView:create()
	local node = AchieveNodeView.new()
	if (node:initNode()) then
		return node
	end
end

function AchieveNodeView:initNode()
	CCLoadSprite:call("doResourceByCommonIndex", 8, true)
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	CCLoadSprite:call("doResourceByCommonIndex", 500, true)
	CCLoadSprite:call("doResourceByCommonIndex", 503, true)
	CCLoadSprite:call("loadDynamicResourceByName", "medal")
    CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
	
	self:setContentSize(CCSizeMake(640, 660))
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self:setContentSize(CCSizeMake(1536, 1350))
		self:setAnchorPoint(ccp(0.5, 0.5))
	end

	local winSize = getWinSize()
	local extH = winSize.height - 852
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		extH = winSize.height - 2048
	end

	self.m_listNode = cc.Node:create()
	self.m_listNode:setAnchorPoint(ccp(0, 1))
	self.m_listNode:setContentSize(CCSizeMake(640, 640 + extH))
	--self.m_listNode:setPosition(ccp(0, 650))
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self.m_listNode:setContentSize(CCSizeMake(1536, 1685 + extH))
		self.m_listNode:setPosition(ccp(0, 1350))
	end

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

	local viewSize = self.m_listNode:getContentSize()
	self.m_tableView = cc.TableView:create(viewSize)
	self.m_listNode:addChild(self.m_tableView)
	self:addChild(self.m_listNode)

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

	--todo AchievementController
	local isDataBack = AchievementController:call("getInstance"):getProperty("isDataBack")
	MyPrint("isDataBack", isDataBack)
	if (isDataBack) then
		self:refreshView(CCString:create("1"))
	else
		self:getData()
	end

	return true
end

function AchieveNodeView:getData()
	AchievementController:call("getInstance"):call("getDataFromServer")
end

function AchieveNodeView:refreshView(pObj)
	local rewardIdx = -1

	if (self.m_data) then self.m_data:release() end
	self.m_data = AchievementController:call("getInstance"):call("getSortedAchievement")
	self.m_data:retain()
	MyPrint("m_data count", self.m_data:count())
	local infos = AchievementController:call("getInstance"):toTable("m_infos")
	infos = infos["m_infos"]

	dump(infos, "infos")
	
	local count = self.m_data:count()
	for i = 0, count - 1, 1 do
		local id = self.m_data:objectAtIndex(i):getCString()
		if (infos[id]) then
			local info = infos[id]
			info:call("setOpen", false)

			local state = info:getProperty("state")
			if (state == 1 and rewardIdx == -1) then
				rewardIdx = i
				info:call("setOpen", true)
			end
		else
			--continue
		end
	end

	local p = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()

	if (rewardIdx > 0) then
		local offSetY = self.m_listNode:getContentSize().height
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			offSetY = (count - rewardIdx + 1) * CELL_HEIGHT * 2.4
		else
			offSetY = (count - rewardIdx + 1) * CELL_HEIGHT
		end

		p.y = self.m_listNode:getContentSize().height - offSetY
		self.m_tableView:setContentOffset(p)
	end
end

function AchieveNodeView:cellSizeForTable(table, idx)
	if (idx >= self.m_data:count()) then return 0, 0 end

	local itemId = self.m_data:objectAtIndex(idx):getCString()
	local infos = AchievementController:call("getInstance"):toTable("m_infos")
	infos = infos["m_infos"]
	if (infos[itemId] == nil) then return 0, 0 end

	local info = infos[itemId]
	local height = 0
	if (info:call("getOpen")) then
		height = CELL_OPEN_HEIGHT
	else
		height = CELL_HEIGHT
	end

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		return 634 * 2.4, height * 2.4
	end

	return 634, height
end

function AchieveNodeView:tableCellAtIndex(table, idx)
	if (idx >= self.m_data:count()) then return end

	local itemId = self.m_data:objectAtIndex(idx):getCString()
	local infos = AchievementController:call("getInstance"):toTable("m_infos")
	infos = infos["m_infos"]
	if (infos[itemId] == nil) then return end

	local info = infos[itemId]
	local cell = table:dequeueCell()
	if (cell == nil) then
		local node = AchieveNodeViewCell:create(info, itemId)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	else
		local node = cell:getChildByTag(666)
		node:setData(info, itemId)
	end
	return cell
end

function AchieveNodeView:numberOfCellsInTableView(table)
	--MyPrint("numberOfCellsInTableView", self.m_data:count())
	return self.m_data:count()
end

function AchieveNodeView:onCellClick(ref)
	local id = tolua.cast(ref, "CCString")
	MyPrint("AchieveNodeView:onCellClick", id)
	if (id) then
		local itemId = id:getCString()
		local infos = AchievementController:call("getInstance"):toTable("m_infos")
		infos = infos["m_infos"]
		MyPrint("itemId info", itemId, infos[itemId])
		if (infos[itemId] == nil) then return end

		local info = infos[itemId]
		local open = info:call("getOpen")
		MyPrint("getOpen", open)
		info:call("setOpen", not open)
		MyPrint("setOpen", not open)

		local cur = self.m_tableView:getContentOffset()
		local max = self.m_tableView:maxContainerOffset()
		local min = self.m_tableView:minContainerOffset()
		self.m_tableView:reloadData()

		cur.y = cur.y + self.m_tableView:minContainerOffset().y - min.y
		self.m_tableView:setContentOffset(cur)
	end
end

function AchieveNodeView:onEnter()
	local function callback1(pObj) self:refreshView(pObj) end
	local function callback2(pObj) self:onCellClick(pObj) end
	local function callback3(pObj) self:refreshView(pObj) end

	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	local handler2 = t:registerHandler(callback2)
	local handler3 = t:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, ACHIEVEMENT_VISIBLE_STATE_CHANGE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, ACHIEVEMENTNEWVIEW_CELL_CLICK)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, ACHIEVEMENT_STATE_CHAGE)
end

function AchieveNodeView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, ACHIEVEMENT_VISIBLE_STATE_CHANGE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, ACHIEVEMENTNEWVIEW_CELL_CLICK)
	CCSafeNotificationCenter:unregisterScriptObserver(self, ACHIEVEMENT_STATE_CHAGE)
end

function AchieveNodeView:onCleanup()
	MyPrint("AchieveNodeView:cleanup")
	CCLoadSprite:call("doResourceByCommonIndex", 8, false)
	CCLoadSprite:call("doResourceByCommonIndex", 305, false)
	CCLoadSprite:call("doResourceByCommonIndex", 500, false)
	CCLoadSprite:call("doResourceByCommonIndex", 503, false)
	
	self.m_data:release()
	self:unregisterScriptHandler()
end

----------------------------AchieveNodeViewCell--------------------------


function AchieveNodeViewCell:create(info, itemId)
	local layer = AchieveNodeViewCell.new()
	if (layer:initLayer(info, itemId)) then
		return layer
	end
end

function AchieveNodeViewCell:initLayer(info, itemId)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "AchieveNodeViewCell_v2.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		elseif event == "cleanup" then
			self:cleanup()
		end
	end
	node:registerScriptHandler(onNodeEvent)
	self:addChild(node)

	local size = node:getContentSize()
	self:setContentSize(size)
	CCCommonUtilsForLua:setButtonTitle(self.m_rewardbBtn, getLang("107516"))
	self.m_waitInterface = nil
	self:setData(info, itemId)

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

	return true
end

function AchieveNodeViewCell:setData(info, itemId)
	self.m_achieveInfo = info
	self.m_strItemId = itemId
	
	if (not info) then return end
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	local showOrder = self.m_achieveInfo:getProperty("showOrder")
	local base = 137053 + showOrder
	if (showOrder >= 16) then
		base = 137070 + showOrder - 16
	end

	local name = self.m_achieveInfo:getProperty("name")
	local description = self.m_achieveInfo:getProperty("description")
	self.m_titleLabel:setString(name .. getLang(tostring(base)))
	self.m_rdMsgLabel:setString(description)

	local medalId = self.m_achieveInfo:getProperty("medalId")
	local picName = CCCommonUtilsForLua:getPropById(medalId, "icon_main")
	-- local picName = CCCommonUtilsForLua:getPropByIdGroup("achievement",medalId, "icon_main")

	picName = picName .. ".png"

	local spr = CCLoadSprite:call("createSprite", picName)
	self.m_picNode:removeAllChildren()
	self.m_picNode:addChild(spr)

	self.m_proNode:setVisible(false)
	self.m_comLabel:setVisible(false)

	local open = self.m_achieveInfo:call("getOpen")
	MyPrint("open", open)
	if (open) then
		self.m_bg2:setVisible(true)
		self.m_bg1:setVisible(false)
		self.m_top2Node:setPositionY(145)
		self.m_rewardbBtn:setVisible(true)
		self.m_rwdBg:setVisible(true)
		self.m_rewardNode0:setVisible(false)
		self.m_rewardNode1:setVisible(false)

		local state = self.m_achieveInfo:getProperty("state")
		if (state ~= 2) then
			local rewardArr = self.m_achieveInfo:getProperty("reward")
			local count = rewardArr:count()
			count = (count > 2) and 2 or count

			for i = 0, count - 1, 1 do
				local dict = rewardArr:objectAtIndex(i)
				local node = self.m_top2Node:getChildByTag(11 + i)
				self:displayReward(dict, node)
				if (node) then node:setVisible(true) end
			end

			if (count == 1) then
				self.m_rewardNode0:setPositionX(0)
			elseif (count == 2) then
				self.m_rewardNode0:setPositionX(-125)
				self.m_rewardNode1:setPositionX(125)
			end
		end
	else
		self.m_bg2:setVisible(false)
		self.m_bg1:setVisible(true)
		self.m_top2Node:setPositionY(0)
		self.m_rewardbBtn:setVisible(false)
		self.m_rwdBg:setVisible(false)
		self.m_rewardNode0:setVisible(false)
		self.m_rewardNode1:setVisible(false)
	end

	local ratate = open and 90 or 0
	self.m_arrow:setRotation(ratate)

	local state = self.m_achieveInfo:getProperty("state")
	if (state == 1) then
		self.m_rewardbBtn:setEnabled(true)
	elseif (state == 0) then
		self.m_proNode:setVisible(true)
		self.m_rewardbBtn:setEnabled(false)
	elseif (state == 2) then
		self.m_comLabel:setVisible(true)
		self.m_comLabel:setString(getLang("137404"))
		self.m_comLabel:setColor(cc.c3b(246, 195, 96))
	end

	local currentNum = self.m_achieveInfo:getProperty("currentNum")
	local totalNum = self.m_achieveInfo:getProperty("totalNum")
	local str = CC_CMDITOA(currentNum > totalNum and totalNum or currentNum)
	str = str .. "/" .. CC_CMDITOA(totalNum)

	if (totalNum ~= 0) then
		local pro = currentNum / totalNum
		pro = pro > 1 and 1 or pro
		self.m_progress:setScaleX(pro)
	end
	self.m_progressTxt:setString(str)

	local series = self.m_achieveInfo:getProperty("series")
	--龙韵石融合
	if (series == 31) then
		str = CC_CMDITOA(currentNum >= totalNum and 1 or 0)
		str = str .. "/" .. "1"
		if (totalNum ~= 0) then
			local pro = currentNum >= totalNum and 1 or 0
			self.m_progress:setScaleX(pro)
		end
		self.m_progressTxt:setString(str)
	--远古排名
	elseif (series == 37) then
		str = CC_CMDITOA((currentNum <= totalNum and currentNum > 0) and 1 or 0)
		str = str .. "/" .. "1"
		if (totalNum ~= 0) then
			self.m_progress:setScaleX((currentNum <= totalNum and currentNum > 0) and 1 or 0)	
		end
		self.m_progressTxt:setString(str)
	end


	self.finishTime = self.m_achieveInfo:getProperty("end")
	
	local now = GlobalData:call("getTimeStamp")
	self.remaintime = self.finishTime - now
	-- 成就没有配截止时间时后端发送Long.MAX_VALUE =  9223372036854776作为截止时间
	if (tonumber(self.finishTime) ~= 9223372036854776) then --该成就有截止时间
		self.m_timeLabel:setVisible(true)
	else 
		self.m_timeLabel:setVisible(false)
	end
	if self.remaintime < 0 then
		self.m_timeLabel:setVisible(false)
	end
	self:resetStarNode()
end

function AchieveNodeViewCell:resetStarNode()
	if (not self:getIsAchieveInfoFindAndReset() or not self.m_achieveInfo) then return end
	MyPrint("AchieveNodeViewCell:resetStarNode")
	local showOrder = self.m_achieveInfo:getProperty("showOrder")
	local series = self.m_achieveInfo:getProperty("series")
	if ((series == 1 or series == 2) and showOrder > 5) then
		local state = self.m_achieveInfo:getProperty("state")
		if (showOrder == 6 and state ~= 2) then
			self:initNormalStarNode()
		else
			self:initSpeStarNode()
		end
	else
		self:initNormalStarNode()
	end
end

function AchieveNodeViewCell:initSpeStarNode()
	if (not self:getIsAchieveInfoFindAndReset() or not self.m_achieveInfo) then return end

	local showOrder = self.m_achieveInfo:getProperty("showOrder")
	self.m_starNode:setVisible(false)
	self.m_speStarNode:setVisible(true)

	local speStarStr = "X"
	local state = self.m_achieveInfo:getProperty("state")
	if (state ~= 2) then
		showOrder = showOrder - 1
	end
	speStarStr = speStarStr .. tostring(showOrder)
	self.m_speStarTTF:setString(speStarStr)
end

function AchieveNodeViewCell:initNormalStarNode()
	if (not self:getIsAchieveInfoFindAndReset() or not self.m_achieveInfo) then return end
	MyPrint("AchieveNodeViewCell:initNormalStarNode")
	local showOrder = self.m_achieveInfo:getProperty("showOrder")
	local state = self.m_achieveInfo:getProperty("state")
	self.m_starNode:setVisible(true)
	self.m_speStarNode:setVisible(false)

	local partNode = self.m_starNode:getChildByTag(5)
	if partNode then partNode:removeAllChildren() end

	for i = 0, 4, 1 do
		local starSp = self.m_starNode:getChildByTag(i)
		if (starSp) then
			starSp:stopAllActions()
			starSp:setOpacity(255)

			if ( (i < showOrder - 1) or ((i == showOrder - 1)  and (state == 2)) ) then
				local frame = CCLoadSprite:call("loadResource", "icon_xingxing01.png")
				starSp:setSpriteFrame(frame)
			elseif ( (i == showOrder - 1) and (state == 1)) then
				local frame = CCLoadSprite:call("loadResource", "icon_xingxing01.png")
				starSp:setSpriteFrame(frame)

				local praticle1 = ParticleController:call("createParticle", "UIGlowLoop_1")
				praticle1:setAnchorPoint(ccp(0.5, 0.5))
				partNode:addChild(praticle1)

				local praticle2 = ParticleController:call("createParticle", "UIGlowLoop_2")
				praticle2:setAnchorPoint(ccp(0.5, 0.5))
				partNode:addChild(praticle2)

				local fadeout = cc.FadeOut:create(1)
				local fadein = cc.FadeIn:create(1)
				local rotate = cc.Sequence:create(fadeout, fadein)
				local rotateforever = cc.RepeatForever:create(rotate)
				starSp:runAction(rotateforever)
				partNode:setPosition(starSp:getPosition())
			else
				local frame = CCLoadSprite:call("loadResource", "icon_xingxing02.png")
				starSp:setSpriteFrame(frame)
			end
		else
			--continue
		end
	end
end

function AchieveNodeViewCell:displayReward(dict, rewardNode)
	if (dict == nil or rewardNode == nil) then return end

	local _type = dict:valueForKey("type"):intValue()
	local iconStr = ""
	local num = 0
	local itemNameId = _type
	if (_type == RewardTypeConfig.R_GOODS) then
		local typeDict = dict:objectForKey("value")
		if (typeDict) then
			num = typeDict:valueForKey("num"):intValue()
			local itemId = typeDict:valueForKey("id"):getCString()
			itemNameId = tonumber(itemId)
			iconStr = RewardController:call("getInstance"):call("getPicByType", _type, itemNameId)
		end
	else
		num = dict:valueForKey("value"):intValue()
		iconStr = RewardController:call("getInstance"):call("getPicByType", _type, num)
	end

	local pSpr = rewardNode:getChildByTag(0)
	if (pSpr) then
		local frame = CCLoadSprite:call("loadResource", iconStr)
		pSpr:setSpriteFrame(frame)
	end

	CCCommonUtilsForLua:setSpriteMaxSize(pSpr, 50)

	local para = CCCommonUtilsForLua:getPropById(tostring(itemNameId), "para")
	num = num * tonumber(para)

	local str = tostring(num)
	local name = str .. " " .. getLang("107518")
	local pLabel = rewardNode:getChildByTag(1)
	if (pLabel) then pLabel:setString(name) end
end

function AchieveNodeViewCell:onRewardClick(pSender, pCCControlEvent)
	if (not self:getIsAchieveInfoFindAndReset() or not self.m_achieveInfo) then return end
	self.m_rewardbBtn:setEnabled(false)
	self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_rewardbBtn)
	MyPrint("self.m_waitInterface", self.m_waitInterface)

	local currentItemId = self.m_achieveInfo:getProperty("currentItemId")
	AchievementController:call("getInstance"):call("getReward", currentItemId)

	local itemId = tonumber(currentItemId)
	if (self.m_achieveInfo and itemId >= 9213 and itemId <= 9228) then
		local param1 = CCCommonUtilsForLua:getPropById(currentItemId, "para1")
		-- local param1 = CCCommonUtilsForLua:getPropByIdGroup("achievement",currentItemId, "para1")
		local arr = CCArray:create()
		if (itemId >= 9213 and itemId <= 9218) then
			arr:addObject(CCString:create("medal2"))
		end
		if (itemId >= 9219 and itemId <= 9223) then
			arr:addObject(CCString:create("medal3"))
		end
		if (itemId >= 9224 and itemId <= 9228) then
			arr:addObject(CCString:create("medal4"))
		end

		local showOrder = self.m_achieveInfo:getProperty("showOrder")
		arr:addObject(CCString:create(tostring(showOrder)))
		arr:addObject(CCString:create(param1))
		ActivityController:call("getInstance"):call("facebookPostMethod", "achievement", arr)

		--AdjustII:AcceptAchievementReward
	    local param = {itemId = itemId, param1 = param1, showOrder = showOrder}
	    sendAdjustStatistic("AcceptAchievementReward", param)
	end
end

function AchieveNodeViewCell:getParentTouchNode( )
	local mainView = WallOfHonor:getInstance()
	if (mainView) then return mainView.m_achieveNodeView.m_listNode end
end

function AchieveNodeViewCell:onTouchBegan( x, y )
	-- local node = self:getParentTouchNode()
	-- if (node == nil) then return false end

	self.m_touchPos = ccp(x, y)
	return isTouchInside(self.m_touchArea, x, y) 
end

function AchieveNodeViewCell:onTouchEnded( x, y )
	local state = self.m_achieveInfo:getProperty("state")
	if ((state ~= 2) and math.abs(y - self.m_touchPos.y) < 30) then
		MyPrint("AchieveNodeViewCell:onTouchEnded")
		local groupId = self.m_achieveInfo:getProperty("groupId")
		CCSafeNotificationCenter:call("postNotification", ACHIEVEMENTNEWVIEW_CELL_CLICK, CCString:create(groupId))
	end
end

function AchieveNodeViewCell:onEnter()
	self:resetStarNode()
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
end

function AchieveNodeViewCell:onExit()
	-- body
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function AchieveNodeViewCell:cleanup()
	-- body
end

function AchieveNodeViewCell:getIsAchieveInfoFindAndReset()
	local infos = AchievementController:call("getInstance"):toTable("m_infos")
	infos = infos["m_infos"]
	if (self.m_strItemId ~= "" and infos[self.m_strItemId]) then
		self.m_achieveInfo = infos[self.m_strItemId]
		return true
	end
	self.m_achieveInfo = nil
	return false
end

function AchieveNodeViewCell:onEnterFrame(dt)
	if dt == nil then
		return 
	end
	MyPrint("AchieveNodeViewCell:onEnterFrame")
	local series = self.m_achieveInfo:getProperty("series")
	-- 成就没有配截止时间时后端发送Long.MAX_VALUE =  9223372036854776作为截止时间
	if (tonumber(self.finishTime) ~= 9223372036854776) then --该成就有截止时间
		self.m_timeLabel:setVisible(true)
		local now = GlobalData:call("getTimeStamp")
		self.remaintime = self.finishTime - now
		-- MyPrint("self.end", self.remaintime)
		if self.remaintime < 0 then
			self.m_timeLabel:setVisible(false)
		end
		MyPrint("self.end, now:",self.finishTime, now)
		local timestr = format_time(self.remaintime)
		text = getLang("105805",timestr)
		self.m_timeLabel:setString(text)
		self.m_timeLabel:setColor(cc.c3b(0, 255, 0))
	else 
		self.m_timeLabel:setVisible(false)
	end
end

return AchieveNodeView
