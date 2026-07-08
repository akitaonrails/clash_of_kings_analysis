local TreasureFamLevelView = class("TreasureFamLevelView", function() return PopupBaseView:call("create") end)

TreasureFamLevelView.__index = TreasureFamLevelView
ccb = ccb or {}
ccb["cloud"] = ccb["cloud"] or {}
local TreasureFamLevelRefreshCmd = class("TreasureFamLevelRefreshCmd", LuaCommandBase)
function TreasureFamLevelRefreshCmd.create()
    MyPrint("TreasureFamLevelRefreshCmd.create")
    local ret = TreasureFamLevelRefreshCmd.new()
    ret:initWithName("get.treasureFam.info")
    return ret
end

function TreasureFamLevelRefreshCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamLevelRefreshCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_main_refresh", params)
    return true
end
----------------------
local TreasureFamChangePageCmd = class("TreasureFamChangePageCmd", LuaCommandBase)
function TreasureFamChangePageCmd.create(page)
    MyPrint("TreasureFamChangePageCmd.create", page)
    local ret = TreasureFamChangePageCmd.new()
    ret:initWithName("get.treasureFam.mineArea.info")
    ret:putParam("page", CCInteger:create(page))
    return ret
end

function TreasureFamChangePageCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamChangePageCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_main_refresh", params)
    return true
end
----------------------
local GetTreasureMineInfoCmd = class("GetTreasureMineInfoCmd", LuaCommandBase)
function GetTreasureMineInfoCmd.create( mineId )
    MyPrint("GetTreasureMineInfoCmd.create", mineId)
    local ret = GetTreasureMineInfoCmd.new()
    ret:initWithName("get.treasureFam.mine.info")
    ret:putParam("mineID", CCInteger:create(mineId))
    return ret
end

function GetTreasureMineInfoCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("GetTreasureMineInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("set_treasure_mine_info", params)
    return true
end

-----
local TreasureFamReturnCmd = class("TreasureFamReturnCmd", LuaCommandBase)
function TreasureFamReturnCmd.create(name)
    MyPrint("TreasureFamReturnCmd.create")
    local ret = TreasureFamReturnCmd.new()
    ret:initWithName("cancel.treasureFam.collection")
    return ret
end

function TreasureFamReturnCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamReturnCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_return_callback", params)
    return true
end
-----
local TreasureFamToMyselfCmd = class("TreasureFamToMyselfCmd", LuaCommandBase)
function TreasureFamToMyselfCmd.create(name)
    MyPrint("TreasureFamToMyselfCmd.create")
    local ret = TreasureFamToMyselfCmd.new()
    ret:initWithName("to.myslf.treasureFam.mine")
    return ret
end

function TreasureFamToMyselfCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamToMyselfCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_main_refresh", params)
    return true
end
-------
local TreasureFamFindFreeCmd = class("TreasureFamFindFreeCmd", LuaCommandBase)
function TreasureFamFindFreeCmd.create(name)
    MyPrint("TreasureFamFindFreeCmd.create")
    local ret = TreasureFamFindFreeCmd.new()
    ret:initWithName("find.free.treasureFam")
    return ret
end

function TreasureFamFindFreeCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamFindFreeCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasurefam_find_free", params)
    return true
end
-------

function TreasureFamLevelView:create(info)
    local view = TreasureFamLevelView.new()
    Drequire("game.TreasureFam.TreasureFamLevelView_ui"):create(view, 0)
	if view:initView(info) == false then
		return nil
	end
  	return view
end

function TreasureFamLevelView:initView( info )
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "TreasureFam_face")
	dump(info, "TreasureFamLevelView:initView111")
	self.m_cloudNode = cc.Node:create()
    self:addChild(self.m_cloudNode, 1000)
	self.m_curIndex = 1
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer, -1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	self.m_mapData = {}
	self.m_nodeList = { }
	self.m_endTime = tonumber(info.endTime)
	self.m_selfEndTime = 0
	if info.collectionEndTime then 
		self.m_selfEndTime = tonumber(info.collectionEndTime)
	end
	TreasureFamManager:setCollectionEndTime(self.m_selfEndTime)
	self.m_info = info

	local myUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	for i = 1, #self.m_info.mineList do
		if self.m_info.mineList[i].uid == "" then
			self.m_info.mineList[i].mineState = "0"
		elseif self.m_info.mineList[i].uid == myUid then
			self.m_info.mineList[i].mineState = "1"
		else
			self.m_info.mineList[i].mineState = "2"
		end
	end

	if CCCommonUtilsForLua:isFunOpenByKey("New_Precious_Scene") and tonumber(self.m_info.currentLevel) ~= 1 then 
		self.ui.m_rankBtn:setVisible(true)
	else
		self.ui.m_rankBtn:setVisible(false)
	end

	self:setNodeList()
	self:refreshView(info)
	-- for k, v in ipairs(self.m_info.mineList) do
	-- end
	-- self.m_mapData[1] = self.m_info
	-- self.ui:setTableViewDataSource("m_mapTableView", self.m_mapData)

	self.ui.m_mapScrollView:setContentSize(cc.size(640, 1136))
end


function TreasureFamLevelView:setNodeList()
	self.m_nodeList[1] = self.ui.m_Node0
	self.m_nodeList[2] = self.ui.m_Node1
	self.m_nodeList[3] = self.ui.m_Node2
	self.m_nodeList[4] = self.ui.m_Node3
	self.m_nodeList[5] = self.ui.m_Node4
	self.m_nodeList[6] = self.ui.m_Node5
	self.m_nodeList[7] = self.ui.m_Node6
	self.m_nodeList[8] = self.ui.m_Node7
	self.m_nodeList[9] = self.ui.m_Node8
end

local mineState_free = "0"
function TreasureFamLevelView:refreshView( info )
	self.ui.m_exploreButton:setEnabled(not self:isDiggingNow())
	self.m_info.mineList = info.mineList

	local myUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	for i = 1, #self.m_info.mineList do
		if self.m_info.mineList[i].uid == "" then
			self.m_info.mineList[i].mineState = "0"
		elseif self.m_info.mineList[i].uid == myUid then
			self.m_info.mineList[i].mineState = "1"
		else
			self.m_info.mineList[i].mineState = "2"
		end
	end

	local count = 0
	self:setTitleName(getLang("4512016")) 
	if info.robTimes then
		self.m_info.robTimes = info.robTimes
		self.ui.m_attackLabel:setString(getLang("4512097")..self.m_info.robTimes)
	end
	if info.currentLevel then
		self.m_info.currentLevel = info.currentLevel
		self.m_curLevelId = TreasureFamManager:getLevelIdByLevel(self.m_info.currentLevel)
		self.m_maxPage = tonumber(CCCommonUtilsForLua:getPropById(self.m_curLevelId, "paging"))-1
		self.ui.m_curLevelNameLabel:setString(getLang(CCCommonUtilsForLua:getPropById(self.m_curLevelId, "name")))
	end
	if info.page then
		self.m_info.page = info.page
		-- self.m_curPage = self.m_info.page
		self.m_curPage = math.min(tonumber(self.m_info.page), self.m_maxPage)
		self.m_curPage = math.max(0, tonumber(self.m_curPage))
		self.ui.m_whereLabel:setString(tostring(self.m_curPage+1).."/"..tostring(self.m_maxPage+1))
	end
	
	
	-- self:createNeutralResourceTileCity(2)
	self:addGuidHand(false)
	if self.m_info.mineList then
		for k,v in pairs(self.m_info.mineList) do
			self:createNeutralResourceTileCity( tonumber(v.mineID))
		end
	end
	self:addGuidHand(true)
end

function TreasureFamLevelView:isDiggingNow()
	if self.m_selfEndTime and self.m_selfEndTime ~= 0 then
		local now = getTimeStamp()
		local remainTime = self.m_selfEndTime/1000 - now
		if remainTime > 0 then
			return true--已经在采矿中 
		end
	end
	return false
end

function TreasureFamLevelView:addGuidHand(bAdd)
	-- dump(bAdd,"TreasureFamLevelView:addGuidHand+++")
	if bAdd then 
		if self:isDiggingNow() then 
			return 
		end
		if not self.m_flyArrow and self.guidHandNodeParent then 
			self.m_flyArrow = CCLoadSprite:call("createSprite", "UI_hand.png")
		    self.m_flyArrow:setAnchorPoint(ccp(0, 0))
		    self.m_flyArrow:setRotation(90)
		    self.m_flyArrow:setPosition(ccp(60, 80))
			self.m_flyArrow:setVisible(true)
			self.guidHandNodeParent:addChild(self.m_flyArrow)

			local moveBy = cc.MoveBy:create(0.5, ccp(20, -30))
			local moveRBy = cc.MoveBy:create(0.5, ccp(-20, 30))
			local fadeAction = cc.Sequence:create(moveBy, moveRBy)
			local fadeForever = cc.RepeatForever:create(fadeAction)
			self.m_flyArrow:runAction(fadeForever)

			local node = cc.Node:create()
			self:addChild(node)
			performWithDelay(node, function() self:hideFlyArrow() end, 99999.0)
		end
	else
		self:hideFlyArrow()
	end
end

function TreasureFamLevelView:hideFlyArrow()
	self.guidHandNodeParent = nil
	if not self.m_flyArrow then 
		return
	end
	self.m_flyArrow:stopAllActions()
	self.m_flyArrow:removeFromParent()
	self.m_flyArrow = nil
end

function TreasureFamLevelView:createNeutralResourceTileCity( index )
	local node = self.ui.m_Node0
	if self.m_nodeList[index%9] then
		node = self.m_nodeList[index%9+1]
	end
	node:removeAllChildren()
	local pic = "0017.png"
	local picAdd = ""
    local range = 1
    local resId = TreasureFamManager:getMineIdByIndexAndLevel( index, tonumber(self.m_info.currentLevel) )
    local pic = CCCommonUtilsForLua:call("getPropById", resId, "icon")..".png"
    local mineType = CCCommonUtilsForLua:call("getPropById", resId, "type")
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScaleX(150/spr:getContentSize().width)
    spr:setScaleY(150/spr:getContentSize().height)
    spr:setAnchorPoint(cc.p(0 , 0))
    node:addChild(spr)
    if tonumber(self.m_info.mineList[index%9+1].mineState ) == 1 then 
    	local arrowPic = "world_occupy_self.png"
    	local arrowSpr = CCLoadSprite:call("createSprite", arrowPic)
    	arrowSpr:setAnchorPoint(cc.p(0.5, 0))
    	arrowSpr:setPosition(cc.p(75, 120))
    	arrowSpr:setScaleX(50/arrowSpr:getContentSize().width)
	    arrowSpr:setScaleY(80/arrowSpr:getContentSize().height)
    	node:addChild(arrowSpr)
	elseif tonumber(self.m_info.mineList[index%9+1].mineState) == 2 then 
		local arrowPic = "world_occupy_other.png"
    	local arrowSpr = CCLoadSprite:call("createSprite", arrowPic)
    	arrowSpr:setAnchorPoint(cc.p(0.5, 0))
    	arrowSpr:setPosition(cc.p(75, 120))
    	arrowSpr:setScaleX(50/arrowSpr:getContentSize().width)
	    arrowSpr:setScaleY(80/arrowSpr:getContentSize().height)
    	node:addChild(arrowSpr)

		-- name
		local nameBGSpr = CCLoadSprite:call("createScale9Sprite", "num_text_bg.png")
		nameBGSpr:setAnchorPoint(cc.p(0.5, 0.5))
		nameBGSpr:setPosition(cc.p(75, 60 - 8))
		nameBGSpr:setOpacity(200)
		node:addChild(nameBGSpr)

		local nameLabel = cc.Label:create()
		nameLabel:setString('(' .. self.m_info.mineList[index % 9 + 1].serverId .. ')' .. self.m_info.mineList[index % 9 + 1].name)
		nameLabel:setColor(cc.c3b(236, 220, 170))
		nameLabel:setSystemFontSize(18)
		nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
		nameLabel:setPosition(cc.p(75, 60 - 8))
		node:addChild(nameLabel)

		nameBGSpr:setScaleX((nameLabel:getContentSize().width + 10) / nameBGSpr:getContentSize().width)
		nameBGSpr:setScaleY((nameLabel:getContentSize().height + 5) / nameBGSpr:getContentSize().height)

		-- progress
		local now = getTimeStamp() * 1000
		local collectionStartTime = self.m_info.mineList[index % 9 + 1].collectionStartTime
		local collectionTime = CCCommonUtilsForLua:call("getPropById", resId, "collection_time") * 1000
		local progress = (now - collectionStartTime) / collectionTime
		if progress < 0 then progress = 0 end
		if progress > 1 then progress = 1 end

		local progressBGSpr = CCLoadSprite:call("createScale9Sprite", "PRO_diban01.png")
		progressBGSpr:setContentSize(cc.size(184, 18))
		progressBGSpr:setAnchorPoint(cc.p(0, 0.5))
		progressBGSpr:setPosition(cc.p(75 - 92, 30 - 4 - 2))
		node:addChild(progressBGSpr)

		local progressSpr = CCLoadSprite:call("createScale9Sprite", "PRO_lvse.png")
		progressSpr:setContentSize(cc.size(180, 14))
		progressSpr:setAnchorPoint(cc.p(0, 0.5))
		progressSpr:setPosition(cc.p(75 - 90, 30 - 4 - 2))
		node:addChild(progressSpr)

		progressSpr:setScaleX(progress)

    end
	local resName = CCCommonUtilsForLua:getPropById(resId, "name")
	local nameLabel =  CCLabelIF:call("create2", getLang(resName), 20)
	nameLabel:setPosition(cc.p(77,0))
	nameLabel:setColor(cc.c3b(76,188,251))
	node:addChild(nameLabel)

	if mineState_free == self.m_info.mineList[index%9+1].mineState and not self.guidHandNodeParent then
		self.guidHandNodeParent = node
	elseif mineState_free == self.m_info.mineList[index%9+1].mineState and mineType == "2" then 
		self.guidHandNodeParent = node
    end
end

function TreasureFamLevelView:update( dt )
	if self.m_endTime then 
		local now = getTimeStamp() 
		local remainTime = self.m_endTime/1000 - now
		if remainTime > 0 then
			self.ui.m_bDesLabel:setString(getLang("4512002", CC_SECTOA(remainTime)))
		end
	end
	if self.m_selfEndTime ~= 0 then
		self.ui.m_selfNode:setVisible(true)

		local now = getTimeStamp()
		MyPrint("1231231123", self.m_selfEndTime, now)
		local remainTime = self.m_selfEndTime/1000 - now
		if remainTime > 0 then 
			self.ui.m_timeLabel:setString(CC_SECTOA(remainTime))
			self.ui.m_selfNode:setVisible(true)
		else
			self.ui.m_selfNode:setVisible(false)
		end
	else
		self.ui.m_selfNode:setVisible(false)
	end
end

function TreasureFamLevelView:getCallback( params )
	local tbl = dictToLuaTable(params)
	dump(tbl, "TreasureFamLevelView:getCallback111")
	self.m_curPage = math.min(atoi(tbl.page), self.m_maxPage)
	self.m_curPage = math.max(0, atoi(tbl.page))
	self:refreshView(tbl)
end

function TreasureFamLevelView:openDetailView( params )
	local tbl = dictToLuaTable(params)
	if self.m_selfEndTime/1000 - getTimeStamp() <= 0 then 
		tbl.isMarched = false
	else
		tbl.isMarched = true
	end
	dump(tbl, "TreasureFamLevelView:openDetailView111")
	local view = Drequire("game.TreasureFam.TreasureFamDetailPopupView"):create(tbl, self.m_info.currentLevel, self.m_info.robTimes, self.m_info.buyRobTimes)
	PopupViewController:addPopupView(view)
end

function TreasureFamLevelView:getAttackCallback( params )
	local tbl = dictToLuaTable(params)
	dump(tbl, "TreasureFamLevelView:getAttackCallback1111")
	if tbl.otheruse then
        if tbl.otheruse == "1" then 
        	CCCommonUtilsForLua:call("flyHint", "", "", _lang("4512183"))
        	local view = Drequire("game.TreasureFam.TreasureFamDetailPopupView"):create(tbl, self.m_info.currentLevel, self.m_info.robTimes, self.m_info.buyRobTimes)
			PopupViewController:addPopupView(view)
        elseif tbl.otheruse == "2" then
        	CCCommonUtilsForLua:call("flyHint", "", "", _lang("4512183"))
        	local view = Drequire("game.TreasureFam.TreasureFamDetailPopupView"):create(tbl, self.m_info.currentLevel, self.m_info.robTimes, self.m_info.buyRobTimes)
			PopupViewController:addPopupView(view)
        end
    else
		if tbl.collectionEndTime then 
			self.m_selfEndTime = tonumber(tbl.collectionEndTime)
			TreasureFamManager:setCollectionEndTime(self.m_selfEndTime)
		end
		self:refreshView(tbl)
		if tbl.infoDic.uid ~= "" then
			local view = Drequire("game.TreasureFam.TreasureFamBattleResultView"):create(tbl)
			PopupViewController:addPopupView(view)
		end
	end
end

function TreasureFamLevelView:getReturnCallback( params )
	local tbl = dictToLuaTable(params)
	dump(tbl, "TreasureFamLevelView:getReturnCallback1111")
	self.m_selfEndTime = 0
	TreasureFamManager:setCollectionEndTime(self.m_selfEndTime)
	self:refreshView(tbl)
end

function TreasureFamLevelView:getBuyRobTimeCallback( params )
	local tbl = dictToLuaTable(params)
	self.m_info.buyRobTimes = tbl.buyRobTimes
	self.m_info.robTimes = tbl.robTimes
	self.ui.m_attackLabel:setString(getLang("4512097")..self.m_info.robTimes)
end

function TreasureFamLevelView:getTreasureChangedCallback( params )
	self.m_selfEndTime = 0
	TreasureFamManager:setCollectionEndTime(self.m_selfEndTime)
	local cmd = TreasureFamChangePageCmd.create(self.m_curPage)
	cmd:send()
end

function TreasureFamLevelView:getTreasureFindFreeCallback( params )
	local tbl = dictToLuaTable(params)
	if tbl.success == "1" then
		if tbl.page == tostring(self.m_curPage-1) then
			self:showCloud()
		end
		self:getCallback(params)
	else
		CCCommonUtilsForLua:call("flyText", getLang("E100324"))
	end
end

function TreasureFamLevelView:onEnter(  )
	self:setTitleName(getLang("4512016")) 
	self:onMailListChange()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	registerScriptObserver(self, self.getCallback, "treasure_fam_main_refresh")
	registerScriptObserver(self, self.openDetailView, "set_treasure_mine_info")
	registerScriptObserver(self, self.getAttackCallback, "treasure_fam_attack_callback")
	registerScriptObserver(self, self.getReturnCallback, "treasure_fam_return_callback")
	registerScriptObserver(self, self.getBuyRobTimeCallback, "buy_rob_times_complete")
	registerScriptObserver(self, self.getTreasureChangedCallback, "treasurefam_changed")
	registerScriptObserver(self, self.getTreasureFindFreeCallback, "treasurefam_find_free")
	registerScriptObserver(self, self.onMailListChange, "mailListChange")
	registerScriptObserver(self, self.onCollectTimeChanged, "treasurefam_collect_time_changed")
end

function TreasureFamLevelView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "treasure_fam_main_refresh")
	unregisterScriptObserver(self, "set_treasure_mine_info")
	unregisterScriptObserver(self, "treasure_fam_attack_callback")
	unregisterScriptObserver(self, "treasure_fam_return_callback")
	unregisterScriptObserver(self, "buy_rob_times_complete")
	unregisterScriptObserver(self, "treasurefam_changed")
	unregisterScriptObserver(self, "treasurefam_find_free")
	unregisterScriptObserver(self, "mailListChange")
	unregisterScriptObserver(self, "treasurefam_collect_time_changed")
end

function TreasureFamLevelView:onCollectTimeChanged()
	dump("TreasureFamLevelView:onCollectTimeChanged+++")
	local collectionEndTime = TreasureFamManager:getCollectionEndTime()
	self.m_selfEndTime = collectionEndTime
end

function TreasureFamLevelView:onMailListChange()
	local mailUnreadCount = MailController:call("getInstance"):call("getMailUnreadCountByChannelType", 16)
	if mailUnreadCount > 0 then
		if not self.m_mailUnreadNode then
			self.m_mailUnreadNode = cc.Node:create()
			self.m_mailUnreadNode:setPosition(cc.p(30, 30))
			if self.ui.m_battleReportButton and self.ui.m_battleReportButton:getParent() then
				self.ui.m_battleReportButton:getParent():addChild(self.m_mailUnreadNode)

				local unreadBGSpr = CCLoadSprite:call("createSprite", "info_green.png")
				self.m_mailUnreadNode:addChild(unreadBGSpr)

				self.m_unreadLabel = cc.Label:create()
				self.m_unreadLabel:setSystemFontSize(22)
				self.m_mailUnreadNode:addChild(self.m_unreadLabel)
			else
				self.m_mailUnreadNode = nil
			end
		end
		if self.m_mailUnreadNode then
			self.m_mailUnreadNode:setVisible(true)
		end
		if self.m_unreadLabel then
			local mailUnreadStr = tostring(mailUnreadCount)
			if mailUnreadCount > 99 then
				mailUnreadStr = "99+"
			end
			self.m_unreadLabel:setString(mailUnreadStr)
		end
	else
		if self.m_mailUnreadNode then
			self.m_mailUnreadNode:setVisible(false)
		end
	end
end

function TreasureFamLevelView:onTouchBegan( x,y )
	self:hideFlyArrow()
	self.m_touchPoint = ccp(x,y)
	return true	
end

function TreasureFamLevelView:onTouchMoved( x,y )
	
end

function TreasureFamLevelView:onTouchEnded( x,y )
	MyPrint("fdsfsdfgsgsdf", self.m_touchPoint.x - x, math.abs((self.m_touchPoint.y - y) / (self.m_touchPoint.x - x)))
	if self.m_touchPoint.x - x > 200 and math.abs((self.m_touchPoint.y - y) / (self.m_touchPoint.x - x)) < 0.5 then
		self:onRightButtonClick()
	elseif x - self.m_touchPoint.x > 200 and math.abs((self.m_touchPoint.y - y) / (self.m_touchPoint.x - x)) < 0.5 then
		self:onLeftButtonClick()
	end
	for i=1, #self.m_nodeList do
		if isTouchInside(self.m_nodeList[i],x,y) then
			MyPrint("touched IN !!!", i)
			local status = tonumber(self.m_info.mineList[i].mineState)
			if status == 0 then 
				local cmd = GetTreasureMineInfoCmd.create(self.m_info.mineList[i].mineID )
			    cmd:send()
			elseif status == 1 then 
				local cmd = GetTreasureMineInfoCmd.create(self.m_info.mineList[i].mineID )
			    cmd:send()
			elseif status == 2 then 
				local cmd = GetTreasureMineInfoCmd.create(self.m_info.mineList[i].mineID )
			    cmd:send()
			end
			break
		end
	end
end

function TreasureFamLevelView:onShopButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamShopView"):create()
	PopupViewController:addPopupInView(view)
end

function TreasureFamLevelView:onBattleReportButtonClick(  )
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("OnshowSecondChannelList"), "name")
	dict:setObject(CCString:create(17), "type")
    LuaController:call("openPopViewInLua", dict)
end

function TreasureFamLevelView:onGainButtonClick(  )
	local text = getLang("E100008") 
	YesNoDialog:show(text)
end

function TreasureFamLevelView:onSettingButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamSettingView"):create()
	PopupViewController:addPopupView(view)
end

function TreasureFamLevelView:onGoThisButtonClick()
	local cmd = TreasureFamToMyselfCmd.create()
	cmd:send()
end

function TreasureFamLevelView:onLeftButtonClick(  )
	self:showCloud()
	local nextPage = self.m_curPage-1
	if nextPage < 0 then 
		nextPage = self.m_maxPage
	end
	
	local cmd = TreasureFamChangePageCmd.create(nextPage)
	cmd:send()
end

function TreasureFamLevelView:onRightButtonClick(  )
	self:showCloud()
	local nextPage = self.m_curPage+1
	if nextPage > self.m_maxPage then 
		nextPage = 0
	end
	
	local cmd = TreasureFamChangePageCmd.create(nextPage)
	cmd:send()
end

-- function TreasureFamLevelView:showCloud()
	
-- end

function TreasureFamLevelView:showCloud(  )
	self.m_cloudNode:removeAllChildren()
	local proxy = cc.CCBProxy:create()
    local aniNode = CCBReaderLoad("CloudLua", proxy, self)
    self.m_cloudNode:addChild(aniNode)
	local function addCloudAndFadeIn(  )
		local winsize = cc.Director:getInstance():getIFWinSize()
		aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
		self.m_cloudNode:addChild(aniNode)
		local animationManager = ccb["cloud"]["mAnimationManager"]
		animationManager:runAnimationsForSequenceNamed("FadeIn")
	end

	local function cloudeFadeOut(  )
		MyPrint("cloudeFadeOut")
		ccb["cloud"]["mAnimationManager"]:runAnimationsForSequenceNamed("FadeOut")
	end

	local function removeCloud(  )
		MyPrint("removeCloud")
		self.m_cloudNode:removeAllChildren()
		self.m_isChangingScene = false
	end

	self.m_isChangingScene = true
	self:stopAllActions()
	local sequence = cc.Sequence:create(cc.CallFunc:create(addCloudAndFadeIn), 
		cc.DelayTime:create(1.0),
		cc.CallFunc:create(cloudeFadeOut),
		cc.DelayTime:create(0.17),
		cc.DelayTime:create(0.17),
		cc.CallFunc:create(removeCloud)
		)
	self:runAction(sequence)
end


function TreasureFamLevelView:onBuyRobButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamBuyRobTimesView"):create(self.m_info.buyRobTimes,0)
	PopupViewController:addPopupView(view)
end

function TreasureFamLevelView:onGoThisButtonClick(	)

	local cmd = TreasureFamToMyselfCmd.create()
	cmd:send()
end

function TreasureFamLevelView:onWhereButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamLevelPopupView"):create()
	PopupViewController:addPopupView(view)
end

function TreasureFamLevelView:onExploreButtonClick(  )
	local cmd = TreasureFamFindFreeCmd.create()
	cmd:send()
end

function TreasureFamLevelView:onRankBtnClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamLevelRankView"):create(self.m_info.currentLevel)
	PopupViewController:addPopupView(view)
end

return TreasureFamLevelView