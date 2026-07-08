local FriendsView = class("FriendsView",
	function()
		return PopupBaseView:create() 
	end
)
FriendsView.__index = FriendsView


local FriendsCell = class("FriendsCell", function() return cc.Layer:create() end)
FriendsCell.__index = FriendsCell

local FriendPopupView = class("FriendPopupView",
	function()
		return PopupBaseView:create()		
	end
)
FriendPopupView.__index = FriendPopupView

local FriendChangeDesView = class("FriendChangeDesView",
	function()
		return PopupBaseView:create()
	end
)
FriendChangeDesView.__index = FriendChangeDesView


local FRIEND_NONE = 0 --啥都不是 0
local FRIEND_FRIEND = 1 --好友关系 1
local FRIEND_FAVO = 2 --星标好友（单向）2
local FRIEND_APPLYING = 3 --申请中 3 我请求加他为好友
local FRIEND_AUDITING = 4 --审核申请中 4 请求加我为好友
local FRIEND_FACEBOOK = 5 --facebook好友 5

local FRIEND_MAX_COUNT = 0
local FRIEND_AUDITING_MAX_COUNT = 0
local cur_friend_count = nil


local FRIEND_TITLE_TOUCHED = "FRIEND_TITLE_TOUCHED"
local DELETE_FRIEND_SUC = "DELETE_FRIEND_SUC"
local REJECT_APPLY_SUC = "REJECT_APPLY_SUC"
local ACCEPT_FRIEND_APPLY_SUC = "ACCEPT_FRIEND_APPLY_SUC"
local UP_FRIEND_STAR_SUC = "UP_FRIEND_STAR_SUC"
local DOWN_FRIEND_NORMAL_SUC = "DOWN_FRIEND_NORMAL_SUC"
local FRIEND_DESC_CHANGE_SUC = "FRIEND_DESC_CHANGE_SUC"
local RECEIVE_MY_APPLY_ACCEPTED_PUSH = "RECEIVE_MY_APPLY_ACCEPTED_PUSH"
local RECEIVE_APPLY_PUSH = "RECEIVE_APPLY_PUSH"
local RECEIVE_ME_DELETED_PUSH = "RECEIVE_ME_DELETED_PUSH"
local MSG_FBFriendsList = "MFBFriendsList"
local APPLY_FRIEND_SEND_SUC = "APPLY_FRIEND_SEND_SUC"
local RECEIVE_FRINED_AUDITING_MAX_NUM = "RECEIVE_FRINED_AUDITING_MAX_NUM"

--------------------------- 获取好友申请上限 Start---------------------------
local GetFriendAuditingMaxNumCmd = class("GetFriendAuditingMaxNumCmd", LuaCommandBase)
function GetFriendAuditingMaxNumCmd.create()
    local ret = GetFriendAuditingMaxNumCmd.new()
    ret:initWithName("contact.apply.max")
    return ret
end

function GetFriendAuditingMaxNumCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump("GetFriendAuditingMaxNumCmdtbl")
    -- dump(tbl)

    if tbl.friend_apply_max and tbl.friend_apply_max ~= "" then
	    FRIEND_AUDITING_MAX_COUNT = tonumber(tbl.friend_apply_max)
	    CCSafeNotificationCenter:call("postNotification", RECEIVE_FRINED_AUDITING_MAX_NUM)
	end

    return true
end
--------------------------- 获取好友申请上限 End---------------------------

local function sortByOnlineAndName(s1, s2)
	local dic = FriendsController:call("getInstance"):getProperty("m_data")
	local temp1 = s1
	local temp2 = s2
	if (dic == nil or temp1 == "" or temp2 == "") then
		return false
	end

	if (s1 == "" or s2 == "" or (not dic:objectForKey(s1)) or (not dic:objectForKey(s2))) then
		return true
	end

	if (dic:objectForKey(s1) and dic:objectForKey(s2)) then return false end

	local info1 = dic:objectForKey(s1)
	local info2 = dic:objectForKey(s2)

	if (info1 == nil or info2 == nil) then return false end

	local info1kingnum = info1:getProperty("serverId")
	local info2kingnum = info2:getProperty("serverId")
	if (info1kingnum > info2kingnum) then
		return false
	else
		return true
	end
end

function FriendsView:create()
	local view = FriendsView.new()
	if (view:initView()) then
		return view
	end
end

function FriendsView:initView()
	if FunOpenController:isUnlock("fun_friend", true) and (self:init(true, 0)) then
		MyPrint("init start")
		self:setHDPanelFlag(true)
		
		self.m_numMap = {}
		self.m_data = {}
		self.m_bOpenMap = {}

		self.m_bOpenMap[FRIEND_FACEBOOK] = CCUserDefault:sharedUserDefault():getBoolForKey("FriendsViewCellOpen1",false)
		self.m_bOpenMap[FRIEND_FRIEND] = CCUserDefault:sharedUserDefault():getBoolForKey("FriendsViewCellOpen2",true)
		self.m_bOpenMap[FRIEND_FAVO] = CCUserDefault:sharedUserDefault():getBoolForKey("FriendsViewCellOpen3",true)
		self.m_bOpenMap[FRIEND_AUDITING] = CCUserDefault:sharedUserDefault():getBoolForKey("FriendsViewCellOpen5",true)

		CCLoadSprite:call("doResourceByCommonIndex", 6, true)

		FriendsController:call("getInstance"):setProperty("m_isHasFriendsViewPop", true)

		local ccbUri = "FriendsListView_v2.ccbi"
		local proxy = cc.CCBProxy:create()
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

	  	FRIEND_MAX_COUNT = FriendsController:call("getInstance"):getProperty("m_friendMaxNum")

		local nodeSize = node:getContentSize()
		self:addChild(node)
		self:setContentSize(nodeSize)

		local winSize = cc.Director:getInstance():getIFWinSize()
		local add = winSize.height - nodeSize.height
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			add = add / 2.4
		end

		self:setTitleName(getLang("132103"))
		self.m_bgNode:setPositionY(self.m_bgNode:getPositionY() - add)
		self.m_listNode:setPositionY(self.m_listNode:getPositionY() - add)

		local listSize = self.m_listNode:getContentSize()
		local newSize = CCSizeMake(listSize.width, listSize.height + add)
		self.m_listNode:setContentSize(newSize)
		MyPrint("init middle")
		local frame = CCLoadSprite:call("loadResource", "FriendsList-bg.png")
		local tBatchNode = CCSpriteBatchNode:createWithTexture(frame:getTexture())
		MyPrint("init middle1")
		local height = 0
		local theight = winSize.height

		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			theight = theight / 2.4
		end

		while (height < theight) do
			local spr1 = CCLoadSprite:createSprite("FriendsList-bg.png")
			spr1:setAnchorPoint(ccp(1, 0))
			spr1:setScaleX(1.04)
			spr1:setPositionX(0)
			spr1:setPositionY(height)
			tBatchNode:addChild(spr1)

			local spr2 = CCLoadSprite:createSprite("FriendsList-bg.png")
			spr2:setAnchorPoint(ccp(0, 0))
			spr2:setFlipX(true)
			spr2:setScaleX(1.04)
			spr2:setPositionX(0)
			spr2:setPositionY(height)
			tBatchNode:addChild(spr2)

			height = height + spr2:getContentSize().height * spr2:getScaleY() - 3
		end
		MyPrint("init middle2")
		self.m_bgNode:addChild(tBatchNode)

		self.m_label1:setString(getLang(""))
		self.m_label2:setString(getLang(""))
		self.m_label3:setString(getLang(""))

		self.m_tableView = cc.TableView:create(newSize)
		self.m_listNode:addChild(self.m_tableView)

		local scrollViewDidScroll = function(view)
			return self:scrollViewDidScroll(view)
		end
		local cellSizeForTable = function(tab, idx)
			return self:cellSizeForTable(tab, idx)
		end
		local tableCellAtIndex = function(tab, idx)
			return self:tableCellAtIndex(tab, idx)
		end
		local numberOfCellsInTableView = function(tab)
			return self:numberOfCellsInTableView(tab)
		end
		MyPrint("init middle3")
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
  		self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
  		self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
  		self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)

  		--获取facebook好友
  		self:getFBFriendList()

  		--获取好友申请上限
	    local cmd = GetFriendAuditingMaxNumCmd:create()
	    cmd:send()

  		--关闭搜索按钮
  		self.m_addFriendBtn:setVisible(false)
  		MyPrint("init end")
		return true
	end
	return false
end

function FriendsView:onEnter()
	local function callback1(param) self:onGetTitleTouchMsg(param) end
	local function callback2(param) self:onGetMsgDeleteFriend(param) end
	local function callback3(param) self:onGetMsgRejectApply(param) end
	local function callback4(param) self:onGetMsgAcceptApply(param) end
	local function callback5(param) self:onGetMsgFavoFriend(param) end
	local function callback6(param) self:onGetMsgCacelFavaoFriend(param) end
	local function callback7(param) self:onGetMsgChangeDesc(param) end
	local function callback8(param) self:onGetMsgAcceptedPush(param) end
	local function callback9(param) self:onGetMsgApplyMePush(param) end
	local function callback10(param) self:onGetMsgDeletedPush(param) end
	local function callback11(param) self:afterGetFriendsInfo(param) end
	local function callback12(param) self:getFriendLastTalk(param) end
	local function callback13(param) self:RefreshFriendLastTalk(param) end
	local function callback14(param) self:onGetFriendAuditingMaxNum(param) end

	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	local handler2 = t:registerHandler(callback2)
	local handler3 = t:registerHandler(callback3)
	local handler4 = t:registerHandler(callback4)
	local handler5 = t:registerHandler(callback5)
	local handler6 = t:registerHandler(callback6)
	local handler7 = t:registerHandler(callback7)
	local handler8 = t:registerHandler(callback8)
	local handler9 = t:registerHandler(callback9)
	local handler10 = t:registerHandler(callback10)
	local handler11 = t:registerHandler(callback11)
	local handler12 = t:registerHandler(callback12)
	local handler13 = t:registerHandler(callback13)
	local handler14 = t:registerHandler(callback14)

	CCSafeNotificationCenter:registerScriptObserver(self, handler1, FRIEND_TITLE_TOUCHED)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, DELETE_FRIEND_SUC)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, REJECT_APPLY_SUC)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, ACCEPT_FRIEND_APPLY_SUC)
	CCSafeNotificationCenter:registerScriptObserver(self, handler5, UP_FRIEND_STAR_SUC)
	CCSafeNotificationCenter:registerScriptObserver(self, handler6, DOWN_FRIEND_NORMAL_SUC)
	CCSafeNotificationCenter:registerScriptObserver(self, handler7, FRIEND_DESC_CHANGE_SUC)
	CCSafeNotificationCenter:registerScriptObserver(self, handler8, RECEIVE_MY_APPLY_ACCEPTED_PUSH)
	CCSafeNotificationCenter:registerScriptObserver(self, handler9, RECEIVE_APPLY_PUSH)
	CCSafeNotificationCenter:registerScriptObserver(self, handler10, RECEIVE_ME_DELETED_PUSH)
	CCSafeNotificationCenter:registerScriptObserver(self, handler11, MSG_FBFriendsList)
	CCSafeNotificationCenter:registerScriptObserver(self, handler12, "FriendsLastMailInfoUpdeta")
	CCSafeNotificationCenter:registerScriptObserver(self, handler13, "FriendsViewBackFromMail")
	CCSafeNotificationCenter:registerScriptObserver(self, handler14, RECEIVE_FRINED_AUDITING_MAX_NUM)

	FriendsController:call("getInstance"):call("resetLocalSeenApply")
	UIComponent:call("showPopupView", 1)
	--好友列表
	self.m_titleTxt:setString(getLang("132103"))
	self:refreshView()
	--得到聊天最后一句话
	self:RefreshFriendLastTalk()
	if (FriendsController:call("getInstance"):getProperty("m_bOpen")) then
		if (FriendsController:call("getInstance"):getProperty("m_isDataInit")) then
			FriendsController:call("getInstance"):call("checkHasNewApplyForMe")
		else
			FriendsController:call("getInstance"):call("startGetFriendsData")
		end
	end
end

function FriendsView:onExit()
	CCUserDefault:sharedUserDefault():setBoolForKey("FriendsViewCellOpen1", self.m_bOpenMap[FRIEND_FACEBOOK])
    CCUserDefault:sharedUserDefault():setBoolForKey("FriendsViewCellOpen2", self.m_bOpenMap[FRIEND_FRIEND])
    CCUserDefault:sharedUserDefault():setBoolForKey("FriendsViewCellOpen3", self.m_bOpenMap[FRIEND_FAVO])
    CCUserDefault:sharedUserDefault():setBoolForKey("FriendsViewCellOpen5", self.m_bOpenMap[FRIEND_AUDITING])
    CCUserDefault:sharedUserDefault():flush()

    CCSafeNotificationCenter:unregisterScriptObserver(self, FRIEND_TITLE_TOUCHED)
	CCSafeNotificationCenter:unregisterScriptObserver(self, DELETE_FRIEND_SUC)
	CCSafeNotificationCenter:unregisterScriptObserver(self, REJECT_APPLY_SUC)
	CCSafeNotificationCenter:unregisterScriptObserver(self, ACCEPT_FRIEND_APPLY_SUC)
	CCSafeNotificationCenter:unregisterScriptObserver(self, UP_FRIEND_STAR_SUC)
	CCSafeNotificationCenter:unregisterScriptObserver(self, DOWN_FRIEND_NORMAL_SUC)
	CCSafeNotificationCenter:unregisterScriptObserver(self, FRIEND_DESC_CHANGE_SUC)
	CCSafeNotificationCenter:unregisterScriptObserver(self, RECEIVE_MY_APPLY_ACCEPTED_PUSH)
	CCSafeNotificationCenter:unregisterScriptObserver(self, RECEIVE_APPLY_PUSH)
	CCSafeNotificationCenter:unregisterScriptObserver(self, RECEIVE_ME_DELETED_PUSH)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_FBFriendsList)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "FriendsLastMailInfoUpdeta")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "FriendsViewBackFromMail")
	CCSafeNotificationCenter:unregisterScriptObserver(self, RECEIVE_FRINED_AUDITING_MAX_NUM)

	if (self.checkFriendSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkFriendSchedule)
		self.checkFriendSchedule = nil
	end	
end

function FriendsView:cleanup()
	FriendsController:call("getInstance"):setProperty("m_isHasFriendsViewPop", true)
	CCLoadSprite:call("doResourceByCommonIndex", 6, false)
	self = nil
end

function FriendsView:scrollViewDidScroll(view)
	local mindy = self.m_tableView:minContainerOffset().y
	local dy = self.m_tableView:getContentOffset().y
	if (dy < mindy) then
		self.m_tableView:setContentOffset(ccp(0, mindy))
	end
end

function FriendsView:cellSizeForTable(table, idx)
	if (idx > #self.m_data) then
        return 0, 0
    end
    local vec = string.split(self.m_data[idx + 1], ";")
    if (#vec > 1) then
        return 640, 50
    else 
        return 640, 138
    end
end

function FriendsView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then
		return
	end

	local cell = table:dequeueCell()
	
	local _type = 0
	local dataUid = self.m_data[idx + 1]
	local data = FriendsController:call("getInstance"):getProperty("m_data")
	local fbData = FriendsController:call("getInstance"):getProperty("m_fbData")
	if (data:objectForKey(dataUid) == nil and fbData:objectForKey(dataUid)) then
		_type = 1
	end

	if (cell) then
		local node = cell:getChildByTag(666)
		node:setData(dataUid, _type)
	else
		cell = cc.TableViewCell:create()
		local node = FriendsCell:create(dataUid, self.m_listNode, _type)
		node:setTag(666)
		cell:addChild(node)
	end
	return cell
end

function FriendsView:numberOfCellsInTableView(table)
	MyPrint("numberOfCellsInTableView", #self.m_data)
	return #self.m_data
end

function FriendsView:onClickSearchBtn(pSender, CCControlEvent)

end

function FriendsView:onAddFriendBtnClick(pSender, CCControlEvent)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("FriendSearchView"), "name")
	LuaController:call("openPopViewInLua", dict)
end

function FriendsView:onGetTitleTouchMsg(obj)
	local cs = tolua.cast(obj, "CCString")
	local _type = cs:intValue()
	self.m_bOpenMap[_type] = not self.m_bOpenMap[_type]
	self:refreshView()
	--得到聊天最后一句话
	self:RefreshFriendLastTalk()
end

function FriendsView:onGetMsgDeleteFriend( obj )
	self:refreshView()
end

function FriendsView:onGetMsgRejectApply( obj )
	self:refreshView()
end

function FriendsView:onGetMsgAcceptApply( obj )
	self:refreshView()
end

function FriendsView:onGetMsgFavoFriend( obj )
	self:refreshView()
end

function FriendsView:onGetMsgCacelFavaoFriend( obj )
	self:refreshView()
end

function FriendsView:onGetMsgChangeDesc( obj )
	self:refreshView()
end

function FriendsView:onGetMsgDeletedPush( obj )
	self:refreshView()
end

function FriendsView:onGetMsgAcceptedPush( obj )
	self:refreshView()
end

function FriendsView:onGetMsgApplyMePush( obj )
	self:refreshView()
end

function FriendsView:goToGroup( _type )
	if (_type ~= FRIEND_FRIEND and _type ~= FRIEND_FAVO and _type ~= FRIEND_AUDITING) then
		return
	end

	local locaInAll = 0
	local locaInTitle = 0
	local titleCnt = 0
	local tStr = tostring(_type)
	tStr = tStr .. ";"

	local totalCnt = #self.m_data
	for i = 1, totalCnt, 1 do
		if (string.find(self.m_data[i], ";" ) ~= nil) then
			titleCnt = titleCnt + 1
			if (string.find(self.m_data[i], tStr) == 1) then
				locaInTitle = titleCnt
				locaInAll = i
			end 
		end
	end

	if (totalCnt > 0 and locaInTitle > 0) then
		local viewSizeHeight = self.m_tableView:getViewSize().height
		local allLen = self.m_tableView:getContainer():getContentSize().height
		local toShowLength = (titleCnt - locaInTitle + 1) * 50 + 138 * (totalCnt - locaInAll - (titleCnt - locaInTitle))
		if (toShowLength < viewSizeHeight) then
			if (allLen > viewSizeHeight) then
				self.m_tableView:setContentOffset(ccp(0, 0))
			else
				self.m_tableView:setContentOffset(ccp(0, viewSizeHeight - toShowLength))
			end
		end
	end
end

function FriendsView:refreshView()
	self:refreshData()

	local dy1 = self.m_tableView:getContentOffset().y
	local minDy1 = self.m_tableView:minContainerOffset().y
	self.m_tableView:reloadData()

	local minDy2 = self.m_tableView:minContainerOffset().y
	local addDy = minDy2 - minDy1
	self.m_tableView:setContentOffset(ccp(0, dy1 + addDy))

	local cnt = 0
	for i, v in pairs(self.m_numMap) do
		i = tonumber(i)
		if (i == FRIEND_FRIEND or i == FRIEND_FAVO or i == FRIEND_AUDITING or i == FRIEND_FACEBOOK) then
			cnt = cnt + v[2]
		end
	end

	if (cnt <= 0) then
		self.m_tipLabel:setString(getLang("132116"))
	else
		self.m_tipLabel:setString("")
	end
end

function FriendsView:refreshData()
	self.m_data = {}
	self.m_numMap = {}
	cur_friend_count = nil
	local tmpMap = {}
	local dict = FriendsController:call("getInstance"):getProperty("m_data")

	local allKeys = dict:allKeys()
	local data = arrayToLuaTable(allKeys)
	local cnt = #data
	for i = 1,cnt, 1 do
		local key = data[i]
		local info = dict:objectForKey(key)
		if (info) then
			if (info:getProperty("uid") ~= "") then
				local relation = info:getProperty("relation")
				if (relation == FRIEND_FRIEND or relation == FRIEND_FAVO or relation == FRIEND_AUDITING or relation == FRIEND_FACEBOOK) then
					tmpMap[tostring(relation)] = tmpMap[tostring(relation)] or {}
					tmpMap[tostring(relation)][#tmpMap[tostring(relation)] + 1] = info:getProperty("uid")
					self.m_numMap[tostring(relation)] = self.m_numMap[tostring(relation)] or {0, 0}
					self.m_numMap[tostring(relation)][2] = self.m_numMap[tostring(relation)][2] + 1
					if (info:getProperty("online") > 0) then
						self.m_numMap[tostring(relation)][1] = self.m_numMap[tostring(relation)][1] + 1
					end
				end
			end
		end
	end

	tmpMap[tostring(FRIEND_FRIEND)] = tmpMap[tostring(FRIEND_FRIEND)] or {}
	tmpMap[tostring(FRIEND_AUDITING)] = tmpMap[tostring(FRIEND_AUDITING)] or {}

	for i = 0, 5, 1 do
		local k = tostring(i)
		local v = tmpMap[k]
		if (v) then
			local bStr = self.m_bOpenMap[tonumber(k)] and "1" or "0"
			local a = k .. ";" .. bStr
			local onlineNum = 0
			local totalNum = 0
			if (self.m_numMap and self.m_numMap[k]) then
				onlineNum = self.m_numMap[k][1]
				totalNum = self.m_numMap[k][2]
			end

			a = a .. ";" .. tostring(onlineNum) .. ";" .. tostring(totalNum)
			self.m_data[#self.m_data + 1] = a

			if (self.m_bOpenMap[tonumber(k)]) then
				MyPrint("m_bOpenMap", #v)
				if (#v > 0) then
					table.sort(v, sortByOnlineAndName)
				end

				for index, str in ipairs(v) do
					self.m_data[#self.m_data + 1] = str
				end
			end
		end
	end

	local tmpFbMap = {}
	local fbDic = FriendsController:call("getInstance"):getProperty("m_fbData")

	local allKeys = fbDic:allKeys()
	local data = arrayToLuaTable(allKeys)
	local cnt = #data
	for i = 1, cnt, 1 do
		local key = data[i]
		local fbInfo = fbDic:objectForKey(key)
		if (fbInfo) then
			if (fbInfo:getProperty("uid") ~= "") then
				local hasIt = false

				local dic = FriendsController:call("getInstance"):getProperty("m_data")
				local allKeys = dic:allKeys()
				local keyTbl = arrayToLuaTable(allKeys)
				local count = #keyTbl
				for j = 1, count, 1 do
					local info = dic:objectForKey(keyTbl[j])
					if (info:getProperty("uid") == fbInfo:getProperty("uid")) then
						hasIt = true
						break
					end
				end

				if (fbInfo:getProperty("fbUid") ~= "" and hasIt == false) then
					tmpFbMap[tostring(FRIEND_FACEBOOK)] = tmpFbMap[tostring(FRIEND_FACEBOOK)] or {}
					tmpFbMap[tostring(FRIEND_FACEBOOK)][#tmpFbMap[tostring(FRIEND_FACEBOOK)] + 1] = fbInfo:getProperty("uid")
					self.m_numMap[tostring(FRIEND_FACEBOOK)] = self.m_numMap[tostring(FRIEND_FACEBOOK)] or {0, 0}
					self.m_numMap[tostring(FRIEND_FACEBOOK)][2] = self.m_numMap[tostring(FRIEND_FACEBOOK)][2] + 1
					if (fbInfo:getProperty("online") > 0) then
						self.m_numMap[tostring(FRIEND_FACEBOOK)][1] = self.m_numMap[tostring(FRIEND_FACEBOOK)][1] + 1
					end
				end
			end
		end
	end

	for k, v in pairs(tmpFbMap) do
		local bStr = self.m_bOpenMap[tonumber(k)] and "1" or "0"
		local a = k .. ";" .. bStr
		local onlineNum = 0
		local totalNum = 0
		if (self.m_numMap[k]) then
			onlineNum = self.m_numMap[k][1]
			totalNum = self.m_numMap[k][2]
		end

		a = a .. ";" .. tostring(onlineNum) .. ";" .. tostring(totalNum)
		self.m_data[#self.m_data + 1] = a
		if (self.m_bOpenMap[tonumber(k)]) then
			for index, str in ipairs(v) do
				self.m_data[#self.m_data + 1] = str
			end
		end
	end
	dump(self.m_data, "self.m_data is:")
end

function FriendsView:getFBFriendList()
	MyPrint("FriendsView:getFBFriendList")
	local fbData = FriendsController:call("getInstance"):getProperty("m_fbData")
	local isFaceBookOpen = FriendsController:call("getInstance"):call("isFaceBookOpen")
	if (fbData:count() == 0 and isFaceBookOpen)	then
		if (FBUtiliesInLua:call("fbIsLogin")) then
			FBUtiliesInLua:call("getFBFriendList")
			if (isAndroid()) then
				if (self.checkFriendSchedule) then
					cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkFriendSchedule)
					self.checkFriendSchedule = nil
				end	
				local function checkFriendsData() self:checkFriendsData() end
				self.checkFriendSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(checkFriendsData, 1, false)
				self:checkFriendsData(0)
			end
		end
	end		
end 

function FriendsView:afterGetFriendsInfo(param)
	if (isIOS()) then
		local friends = tolua.cast(param, "CCArray")
		if (friends) then
			local uids = ""
			local num = friends:count()
			local tmpTbl = {}
			for i = 0, num - 1, 1 do
				local dic = friends:objectAtIndex(i)
				if (dic) then
					dic:setObject(CCString:create("1"), "flag")
					local idStr = dic:valueForKey("id"):getCString()
					local nameStr = dic:valueForKey("name"):getCString()
					tmpTbl[idStr] = nameStr
					if (not FriendsController:call("getInstance"):call("isfbUidAddToFamily", idStr)) then
						uids = uids .. idStr
						if (i < num - 1) then
							uids = uids .. "|"
						end
					end
				end
			end
			FriendsController:call("getInstance"):setProperty("fbInfo", tmpTbl)
			FriendsController:call("getInstance"):call("startGetFbFriends", uids)
		end
	end
end

function FriendsView:checkFriendsData(dt)
	local installFriendsInfo = CCUserDefault:sharedUserDefault():getStringForKey("installFriendsInfo", "")
	GlobalData:call("shared"):setProperty("installFriendsInfo", installFriendsInfo)
	if (installFriendsInfo ~= "") then
		if (self.checkFriendSchedule) then
			cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkFriendSchedule)
			self.checkFriendSchedule = nil
		end

		local uids = ""
		local json = require("CommonLib.dkjson")
		local data = json.decode(installFriendsInfo) or {}
		local size = #data
		local tmpTbl = {}
		for i = 1, size, 1 do
			local item = data[i]
			local nameStr = item.name or ""
			local idStr = item.id or ""
			tmpTbl[tostring(idStr)] = nameStr

			if (not FriendsController:call("getInstance"):call("isfbUidAddToFamily", idStr)) then
				uids = uids .. idStr
				if (i < size) then
					uids = uids .. "|"
				end
			end
		end
		FriendsController:call("getInstance"):setProperty("fbInfo", tmpTbl)
		FriendsController:call("getInstance"):call("startGetFbFriends", uids)
	end
end

function FriendsView:getFriendLastTalk( obj )
	self:refreshView()
end

function FriendsView:RefreshFriendLastTalk( obj )
	MailController:call("getInstance"):call("getFriendMailByUids", self.m_data)
end

function FriendsView:onGetFriendAuditingMaxNum( obj )
	self:refreshView()
end


--FriendsCell

function FriendsCell:create(uid, touchNode, _type)
	local node = FriendsCell.new()
	if (node:initNode(uid, touchNode, _type)) then
		return node
	end
end

function FriendsCell:initNode(uid, touchNode, _type)
	self.m_uid = uid
	self.m_touchNode = touchNode
	self.cellType = _type

	CCLoadSprite:call("doResourceByCommonIndex", 6, true)

	local proxy = cc.CCBProxy:create()
	local ccbUri = "FriendsListCell_v2.ccbi"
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

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	CCCommonUtilsForLua:setButtonTitle(self.m_acceptBtn, getLang("132112"))
	CCCommonUtilsForLua:setButtonTitle(self.m_cancelBtn, getLang("132113"))
	self:setData(self.m_uid, self.cellType)
	return true
end

function FriendsCell:setData(uid, _type)
	self.m_infoNode:setVisible(false)
	self.m_titleNode:setVisible(false)
	self.m_numLabel:setString("")
	self.m_onlineLabel:setString("")
	self.m_applyBtn:setVisible(false)
	self.m_facebook_icon:setVisible(false)
	self.m_moreLabel:setVisible(false)

	self.m_uid = uid
	self.cellType = _type

	local bOpen = true
	local bTitle = true
	local tv = string.split(uid, ";")
	if (#tv > 1) then
		self.m_uid = tv[1]
		bOpen = (tonumber(tv[2]) == 1) and true or false
		bTitle = true
	else
		bTitle = false
	end

	if (bTitle) then
		self:setContentSize(CCSizeMake(640, 50))
		self.m_titleNode:setVisible(true)
		self.m_infoNode:setVisible(false)

		local titleType = tonumber(self.m_uid)
		if (titleType == FRIEND_FRIEND) then
			self.m_groupLabel:setString(getLang("132106"))
		elseif (titleType == FRIEND_FAVO) then
			self.m_groupLabel:setString(getLang("132105"))
		elseif (titleType == FRIEND_AUDITING) then
			self.m_groupLabel:setString(getLang("132104"))
		elseif (titleType == FRIEND_FACEBOOK) then
			self.m_groupLabel:setString(getLang("105786"))
		end

		if (bOpen) then
			self.m_arrowSpr:setRotation(0)
		else
			self.m_arrowSpr:setRotation(-90)
		end

		local onlineNum = 0
		local totalNum = 0
		if (#tv == 4) then
			onlineNum = tonumber(tv[3])
			totalNum = tonumber(tv[4])
		end

		local str = "" .. CC_CMDITOA(totalNum)
		if (titleType == FRIEND_FRIEND and FRIEND_MAX_COUNT > 0 and CCCommonUtilsForLua:isFunOpenByKey("friend_num"))then
			str = str .."/"..FRIEND_MAX_COUNT
			cur_friend_count = totalNum
		end
		if (titleType == FRIEND_AUDITING and FRIEND_AUDITING_MAX_COUNT > 0)then
			str = str .."/"..FRIEND_AUDITING_MAX_COUNT
		end
		self.m_numLabel:setString(str)

		local param1 = self.m_groupLabel:getContentSize().width * self.m_groupLabel:getScaleX() + self.m_numLabel:getContentSize().width * self.m_numLabel:getScaleX()
		local param2 = math.abs(self.m_numLabel:getPositionX() - self.m_groupLabel:getPositionX())
		if (param1 > param2) then
			local width = math.abs(self.m_numLabel:getPositionX() - self.m_groupLabel:getPositionX() - self.m_numLabel:getContentSize().width * self.m_numLabel:getScaleX())
			self.m_groupLabel:setContentSize(CCSizeMake(width, 0))
		else
			self.m_groupLabel:setDimensions(0, 0)
		end
		
		self.m_dise:retain()
		self.m_dise:removeFromParent()
        self.m_titleNode:addChild(self.m_dise, -1)
        self.m_dise:release()
        
        self.m_arrowSpr:retain()
        self.m_arrowSpr:removeFromParent()
        self.m_titleNode:addChild(self.m_arrowSpr)
        self.m_arrowSpr:release()
    else
    	self:setContentSize(CCSizeMake(640, 138))
    	self.m_titleNode:setVisible(false)
    	self.m_infoNode:setVisible(true)
    	self.m_iconNode:removeAllChildren()

    	local dic = FriendsController:call("getInstance"):getProperty("m_data")
    	if (self.cellType == 1) then
    		dic = FriendsController:call("getInstance"):getProperty("m_fbData")
    	end

    	if (self.m_uid ~= "") then
    		if (dic:objectForKey(self.m_uid)) then
    			local info = dic:objectForKey(self.m_uid)
    			local name = ""
    			local fbUid = info:getProperty("fbUid")
    			local fbInfo = FriendsController:call("getInstance"):toTable("fbInfo")
    			fbInfo = fbInfo["fbInfo"]
    			if (fbUid ~= "" and fbInfo and fbInfo[fbUid]) then
    				local fbName = ""
    				local abbr = info:getProperty("abbr")
    				if (abbr ~= "") then
    					name = name .. "(" .. abbr .. ")"
    				end

    				local infoName = info:getProperty("name")
    				local serverId = info:getProperty("serverId")
    				name = name .. infoName .. " #" .. tostring(serverId)
    				self.m_fbNameLabel:setString(name)
    				
    				setMaxScaleXByWidth(self.m_fbNameLabel, 500)

    				local fbNameStr = fbInfo[fbUid]
    				self.m_nameLabel:setString(fbNameStr)
    				--self.m_nameLabel:setFontSize(22)
    				self.m_nameLabel:setPositionX(self.m_facebook_icon:getPositionX() + 5)
    				self.m_facebook_icon:setVisible(true)
    			else
    				self.m_fbNameLabel:setString("")
    				--self.m_nameLabel:setFontSize(26)
    				self.m_nameLabel:setPositionX(self.m_facebook_icon:getPositionX() - 30)

    				local description = info:getProperty("description")
    				if (description == "") then
    					local abbr = info:getProperty("abbr")
    					if (abbr ~= "") then
    						name = name .. "(" .. abbr .. ")"
    					end
    					local infoName = info:getProperty("name")
    					local serverId = info:getProperty("serverId")
    					name = name .. infoName .. " #" .. tostring(serverId)
    					self.m_nameLabel:setString(name)
    				else
    					self.m_nameLabel:setString(description)
    				end
    			end

    			local mainBuildingLevel = info:getProperty("mainBuildingLevel")
    			if (mainBuildingLevel > 0 and mainBuildingLevel <= 100) then
    				self.m_levelTxt:setString(getLang("115515", tostring(mainBuildingLevel)))
    			end

    			self.m_moreLabel:setVisible(false)

    			local lastMailMap = FriendsController:call("getInstance"):toTable("lastMailMap")
    			lastMailMap = lastMailMap["lastMailMap"]
    			if (lastMailMap and lastMailMap[self.m_uid]) then
    				self.m_onlineLabel:setString(lastMailMap[self.m_uid])

    				local width = self.m_onlineLabel:getContentSize().width
    				self.m_onlineLabel:setWidth(400)
    				if (width > 400) then
    					self.m_moreLabel:setString("...")
    					self.m_moreLabel:setVisible(true)
    				else
    					self.m_moreLabel:setVisible(false)
    				end

    				self.m_onlineLabel:setLineBreakWithoutSpace(false)
    				--self.m_onlineLabel:setFontSize(20)
    				self.m_onlineLabel:setColor(cc.c3b(168, 151, 127))
    			end

    			self.m_iconNode:removeAllChildren()

    			local picPath = info:getProperty("pic")
    			if (picPath == "") then
    				picPath = "g044.png"
    			else
    				picPath = picPath .. ".png"
    			end

    			local icon = CCLoadSprite:call("createSprite", picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    			CCCommonUtilsForLua:setSpriteMaxSize(icon, 104, true)
    			self.m_iconNode:addChild(icon)

    			local picVer = info:getProperty("picVer")
    			if (CCCommonUtilsForLua:call("isUseCustomPic", picVer)) then
    				self.m_headImgNode = HFHeadImgNode:call("create")

    				local uid = info:getProperty("uid")
    				local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
    				self.m_headImgNode:call("initHeadImgUrl2", self.m_iconNode, picUrl, 1.0, 104, true)
    			end

    			if (FriendsController:call("getInstance"):call("isApplyingMe", self.m_uid)) then
    				self.m_acceptBtn:setVisible(true)
    				self.m_cancelBtn:setVisible(true)
    				self.m_acceptBtn:setEnabled(true)
    				self.m_cancelBtn:setEnabled(true)
    			else
    				self.m_acceptBtn:setVisible(false)
    				self.m_cancelBtn:setVisible(false)
    			end

    			local relation = info:getProperty("relation")
    			if (relation == FRIEND_FACEBOOK) then
    				self.m_acceptBtn:setVisible(false)
    				self.m_cancelBtn:setVisible(false)
    				self.m_applyBtn:setVisible(false)

    				local uid = info:getProperty("uid")

    				if (FriendsController:call("getInstance"):call("isBeingAppliedByMe", uid)) then
    					self.m_applyBtn:setEnabled(false)
    					CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("132101"))
    				elseif (FriendsController:call("getInstance"):call("isMyFriend", uid)) then
    					self.m_applyBtn:setEnabled(false)
    					CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("132102"))
    				else
    					self.m_applyBtn:setEnabled(true)
    					CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("132100"))
    				end
    			end

    			self.m_newIcon:setVisible(false)
    			if (info:getProperty("isNew")) then
    				self.m_newIcon:setVisible(true)
    				info:setProperty("isNew", false)
    			end
    		end
    	end
    end
end

function FriendsCell:onTouchBegan(x, y)
	self.touchPoint = ccp(x, y)
	if (isTouchInside(self.m_touchNode, x, y)) then
		if (string.len(self.m_uid) == 1) then
			if (isTouchInside(self.m_touchNode2, x, y)) then
				return true
			else
				return false
			end
		else
			if (isTouchInside(self.m_touchNode1, x, y)) then
				if (luaIsIphoneVersionOk()) then		
					local dic = FriendsController:call("getInstance"):getProperty("m_data")
					if (self.cellType == 1) then
						dic = FriendsController:call("getInstance"):getProperty("m_fbData")
					end

					if (dic:objectForKey(self.m_uid)) then
						if (isTouchInside(self.m_iconTouchNode, x, y)) then
							GlobalData:call("shared"):setProperty("peekPageType", "player_info")
							ThreeDTouchController:call("getInstance"):call("sendGetUserInfoCommand", self.m_uid)
						end
					end
				end

				return true
			else
				return false
			end
		end
	end

	return false
end

function FriendsCell:onTouchEnded(x, y)
	self.m_newIcon:setVisible(false)

	if (ccpDistance(self.touchPoint, ccp(x, y)) < 10) then
		if (string.len(self.m_uid) == 1) then
			CCSafeNotificationCenter:call("postNotification", FRIEND_TITLE_TOUCHED, CCString:create(self.m_uid))
		else
			local dic = FriendsController:call("getInstance"):getProperty("m_data")
			if (self.cellType == 1) then
				dic = FriendsController:call("getInstance"):getProperty("m_fbData")
			end

			if (dic:objectForKey(self.m_uid)) then
				if (isTouchInside(self.m_iconTouchNode, x, y)) then
					local peekPageType = GlobalData:call("shared"):getProperty("peekPageType")
					--todo 一个值怎么可能同时等于两个常量
					if (peekPageType == "peek" and peekPageType == "pop") then
						return
					end

					local info = dic:objectForKey(self.m_uid)
					if (FriendsController:call("getInstance"):call("isMyFriend", self.m_uid)) then
						PopupViewController:addPopupView(FriendPopupView:create(self.m_uid))
					else
						local dict = CCDictionary:create()
					    dict:setObject(CCString:create("RoleInfoView"), "name")
					    dict:setObject(CCString:create(self.m_uid), "uid")
					    LuaController:call("openPopViewInLua", dict)
					end
				else
					if (FriendsController:call("getInstance"):call("isMyFriend", self.m_uid)) then
						local info
						local dic = FriendsController:call("getInstance"):getProperty("m_data")
						if (dic and (not dic:objectForKey(self.m_uid))) then
							dic = FriendsController:call("getInstance"):getProperty("m_fbData")
							if (not dic:objectForKey(self.m_uid)) then
								return
							end
						end

						info = dic:objectForKey(self.m_uid)
						if (not info) then return end

						local name = info:getProperty("name")
						MailController:call("getInstance"):call("openMailDialogViewFirst", name, self.m_uid)
					end
				end
			end
		end
	end
end

function FriendsCell:onTouchMoved(x, y)
	
end

function FriendsCell:onClickAcceptBtn(pSender, event)
	dump(cur_friend_count, "onClickAcceptBtn cur_friend_count is: ")
	dump(FRIEND_MAX_COUNT, "onClickAcceptBtn FRIEND_MAX_COUNT is: ")
	if cur_friend_count and cur_friend_count >= FRIEND_MAX_COUNT then
		LuaController:flyHint("", "", getLang(112188, FRIEND_MAX_COUNT))
		return
	end
	FriendsController:call("getInstance"):call("startAcceptApply", self.m_uid)
	self.m_acceptBtn:setEnabled(false)
end

function FriendsCell:onClickCancelBtn(pSender, event)
	FriendsController:call("getInstance"):call("startRejectApply", self.m_uid)
	self.m_cancelBtn:setEnabled(false)
end

function FriendsCell:onClickApplyBtn(pSender, event)
	self.m_applyBtn:setEnabled(false)
	-- CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("132101"))
	FriendsController:call("getInstance"):call("startApplyFriend", self.m_uid)
end

function FriendsCell:onGetMsgApplySuc(obj)
	if (not obj) then return end
	local cs = tolua.cast(obj, "CCString")
	if (not cs) then return end

	local uid = cs:getCString()
	if (uid ~= self.m_uid) then return end

	if (FriendsController:call("getInstance"):call("isMyFriend", uid)) then
		self.m_applyBtn:setEnabled(false)
		--已是好友
		CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("132102"))
	elseif (FriendsController:call("getInstance"):call("isBeingAppliedByMe", uid)) then
		self.m_applyBtn:setEnabled(false)
		--已申请
		CCCommonUtilsForLua:setButtonTitle(self.m_applyBtn, getLang("132101"))
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("132101"))
	end
end

function FriendsCell:onEnter()
	local function callback() self:onGetMsgApplySuc() end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, APPLY_FRIEND_SEND_SUC)
end

function FriendsCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, APPLY_FRIEND_SEND_SUC)
end

function FriendsCell:cleanup()
	-- body
end


FriendPopupViewOwner = FriendPopupViewOwner or {}
ccb["FriendPopupViewOwner"] = FriendPopupViewOwner

function FriendPopupView:create(uid)
	local view = FriendPopupView.new()
	if (view:initView(uid)) then
		return view
	end
end

function FriendPopupView:initView(uid)
	if (self:init(true, 0)) then
		self.m_uid = uid
		self:setHDPanelFlag(true)
		CCLoadSprite:call("doResourceByCommonIndex", 6, true)
		CCLoadSprite:call("doResourceByCommonIndex", 307, true)

		if (self.m_uid == "") then return false end
		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "FriendPopUpView2_v2.ccbi"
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

	  	local dic = FriendsController:call("getInstance"):getProperty("m_data")
	  	if (dic and not (dic:objectForKey(self.m_uid))) then
	  		dic = FriendsController:call("getInstance"):getProperty("m_fbData")
	  		if (not dic:objectForKey(self.m_uid)) then return false end
	  	end
	  	self.m_picNode:removeAllChildren()

	  	local info = dic:objectForKey(self.m_uid)
	  	local relation = info:getProperty("relation")
	  	if (relation ~= 1 and relation ~= 2 and relation ~= 5) then
	  		return false
	  	end

	  	local path = info:getProperty("pic")
	  	-- if GeneralManager:call("isSpeIcon", path) then path = "g044" end
		-- path = path .. "_middle.png"
		path = CCCommonUtilsForLua:call("getGeneralMiddleIcon", path)

	  	local spr = CCLoadSprite:createSprite(path, CCLoadSpriteType_HEAD_ICON_MIDDLE)
	  	self.m_picNode:addChild(spr)

	  	local description = info:getProperty("description")
	  	if (description ~= "") then
	  		self.m_nameLabel1:setString(description)
	  	else
	  		self.m_nameLabel1:setString("")
	  	end

	  	local str = ""
	  	local allianceId = info:getProperty("allianceId")
	  	local abbr = info:getProperty("abbr")
	  	local name = info:getProperty("name")
	  	local serverId = info:getProperty("serverId")
	  	if (allianceId ~= "" and abbr ~= "") then
	  		str = str .. "(" .. abbr .. ")"
	  	end
	  	str = str .. name .. " #" .. tostring(serverId)
	  	self.m_nameLabel2:setString(str)

	  	local isMyPutongFriend = FriendsController:call("getInstance"):call("isMyPutongFriend", self.m_uid)
	  	local isMyPutongFBFriend = FriendsController:call("getInstance"):call("isMyPutongFBFriend", self.m_uid)

	  	if (isMyPutongFriend or isMyPutongFBFriend) then
	  		local t1 = CCLoadSprite:createSprite("FriendsList-bt-xingbiao.png")
	  		self.m_iconNode1:addChild(t1)
	  		self.m_label1:setString(getLang("132107"))
	  	else
	  		local t1 = CCLoadSprite:createSprite("FriendsList-bt-xingbiao1.png")
	  		self.m_iconNode1:addChild(t1)
	  		self.m_label1:setString(getLang("132108"))
	  	end

	  	local t2 = CCLoadSprite:createSprite("FriendsList-bt-xiugaibizhu.png")
	  	self.m_iconNode2:addChild(t2)
	  	self.m_label2:setString(getLang("132109"))

	  	local t3 = CCLoadSprite:createSprite("tile_pop_icon2.png")
	  	self.m_iconNode3:addChild(t3)
	  	self.m_label3:setString(getLang("108721"))

	  	local spr = CCLoadSprite:createSprite("FriendsList-bt-zengsongliwu.png")
	  	if (spr) then
	  		local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
	  		local isCrossServerSendGiftValid = GlobalData:call("shared"):getProperty("isCrossServerSendGiftValid")
	  		if (serverId ~= selfServerId and not isCrossServerSendGiftValid) then
	  			CCCommonUtilsForLua:call("setSpriteGray", spr, true)
	  		end
	  		self.m_iconNode4:addChild(spr)
	  	end

	  	self.m_label4:setString(getLang("101380"))

	  	local t1 = CCLoadSprite:createSprite("FriendsList-bt-sanchuhaoyou.png")
	  	self.m_iconNode5:addChild(t1)
	  	self.m_label5:setString(getLang("132110"))

	  	self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)

		local function touchHandle( eventType, x, y )
			MyPrint("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
				self:onTouchMoved(x, y)
			else
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		return true
	end
	return false
end

function FriendPopupView:onEnter()
	local animationManager = ccb["FriendPopupViewOwner"]["mAnimationManager"]
	animationManager:runAnimationsForSequenceNamed("FadeIn")
end

function FriendPopupView:onExit()
	
end

function FriendPopupView:cleanup()
	CCLoadSprite:call("doResourceByCommonIndex", 307, false)
    CCLoadSprite:call("doResourceByCommonIndex", 6, false)
end

function FriendPopupView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FriendPopupView:onTouchMoved(x, y)
	-- body
end

function FriendPopupView:onTouchEnded(x, y)
	local info
	local dic = FriendsController:call("getInstance"):getProperty("m_data")
	if (dic and (not dic:objectForKey(self.m_uid))) then
		dic = FriendsController:call("getInstance"):getProperty("m_fbData")
		if (not dic:objectForKey(self.m_uid)) then return end
	end

	info = dic:objectForKey(self.m_uid)
	if (not info) then return end
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) < 10) then
		if (isTouchInside(self.m_nodeClick1, x, y)) then
			local isMyPutongFriend = FriendsController:call("getInstance"):call("isMyPutongFriend", self.m_uid)
			local isMyStarFriend = FriendsController:call("getInstance"):call("isMyStarFriend", self.m_uid)
			local isMyPutongFBFriend = FriendsController:call("getInstance"):call("isMyPutongFBFriend", self.m_uid)
			if (isMyPutongFriend) then
				FriendsController:call("getInstance"):call("startUpToStarFriend", self.m_uid)
			elseif (isMyStarFriend) then
				FriendsController:call("getInstance"):call("startDownToNormalFriend", self.m_uid)
			elseif (isMyPutongFBFriend) then
				local fbUid = info:getProperty("fbUid")
				local fbInfo = FriendsController:call("getInstance"):toTable("fbInfo")
				fbInfo = fbInfo["fbInfo"]
				local fbNameStr = fbInfo[fbUid]
				FriendsController:call("getInstance"):call("startFBUpToStarFriend", self.m_uid, fbUid, fbNameStr)
			end	
			self:call("closeSelf")
		elseif (isTouchInside(self.m_nodeClick2, x, y)) then
			self:retain()
			self:call("closeSelf")
			PopupViewController:addPopupView(FriendChangeDesView:create(self.m_uid))
			self:release()
		elseif (isTouchInside(self.m_nodeClick3, x, y)) then
			self:retain()
			self:call("closeSelf")
			local dict = CCDictionary:create()
		    dict:setObject(CCString:create("RoleInfoView"), "name")
		    dict:setObject(CCString:create(self.m_uid), "uid")
		    LuaController:call("openPopViewInLua", dict)
			self:release()
		elseif (isTouchInside(self.m_nodeClick4, x, y)) then
			local serverId = info:getProperty("serverId")
			local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
			local isCrossServerSendGiftValid = GlobalData:call("shared"):getProperty("isCrossServerSendGiftValid")
			if (selfServerId ~= serverId and not isCrossServerSendGiftValid) then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("101102"))	
				return
			end
			self:retain()
			self:call("closeSelf")
			local name = info:getProperty("name")
			local dict = CCDictionary:create()
			dict:setObject(CCString:create("MailWritePopUpView"), "name")
			dict:setObject(CCString:create(name), "param")
			dict:setObject(CCString:create("-1"),"giftId")
			LuaController:call("openPopViewInLua", dict)
			self:release()
		elseif (isTouchInside(self.m_nodeClick5, x, y)) then
			self:retain()
			self:call("closeSelf")
			local fbUid = info:getProperty("fbUid")
			if (fbUid ~= "") then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("105791"))	
			else
				FriendsController:call("getInstance"):call("startDeleteFriend", self.m_uid)
			end
			self:release()
		elseif (not isTouchInside(self.m_touchNode, x, y)) then
			local animationManager = ccb["FriendPopupViewOwner"]["mAnimationManager"]
			animationManager:setAnimationCompletedCallback(function() self:call("closeSelf") end)
			animationManager:runAnimationsForSequenceNamed("FadeOut")
		end
	end	
end

function FriendsController:onTouchMoved(x, y)
	
end

function FriendChangeDesView:create(uid)
	local view = FriendChangeDesView.new()
	if (view:initView(uid)) then
		return view
	end
end

function FriendChangeDesView:initView(uid)
	if (self:init(true, 0)) then
		self.m_uid = uid
		self:setHDPanelFlag(true)
		CCLoadSprite:call("doResourceByCommonIndex", 502, true)

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)

		local ccbUri = "FriendChangeDesView_v2.ccbi"
		local proxy = cc.CCBProxy:create()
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

	  	local dic = FriendsController:call("getInstance"):getProperty("m_data")
	  	if (dic and not dic:objectForKey(self.m_uid)) then
	  		dic = FriendsController:call("getInstance"):getProperty("m_fbData")
	  		if (not dic:objectForKey(self.m_uid)) then return false end
	  	end

	  	CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("132109"))

	  	local size = self.m_nameNode:getContentSize()
		self.m_editBox = InputFieldMultiLine:call("create", size, "01_24.png", 30)
		self.m_editBox:call("setAddH", 5)
		self.m_editBox:call("setMaxChars", 30)
		self.m_editBox:call("setLineNumber", 1)
		self.m_editBox:call("setFontColor", ccBLACK)	
		self.m_editBox:call("setSwallowsTouches", true)
		self.m_editBox:call("setMoveFlag", true)
		self.m_editBox:call("setcalCharLen", true)
		self.m_editBox:call("setOnlySingleLine", true)
		tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
		tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))

		local nameTip = ""
		nameTip = nameTip .. getLang("105214")
		tolua.cast(self.m_editBox, "InputFieldMultiLine"):call("setPlaceHolder", nameTip)
		self.m_nameNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))

		self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)

		local function touchHandle( eventType, x, y )
			MyPrint("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
				self:onTouchMoved(x, y)
			else
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		return true
	end
	return false
end

function FriendChangeDesView:checkNameFun(dt)
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	local str = self.m_editBox:call("getText")
	local len = string.len(str)
	if (len == 0) then
		self.m_okBtn:setEnabled(false)
	else
		self.m_okBtn:setEnabled(true)
	end
end	  

function FriendChangeDesView:onEnter()
	local function scedule() self:checkNameFun() end
	self.checkScedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(scedule, 1, false)
end	

function FriendChangeDesView:onExit()
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkScedule)
end

function FriendChangeDesView:cleanup()
	-- body
end

function FriendChangeDesView:onTouchBegan(x, y)
	return true
end

function FriendChangeDesView:onTouchMoved(x, y)
	-- body
end

function FriendChangeDesView:onTouchEnded(x, y)
	if (not isTouchInside(self.m_bg, x, y)) then
		self:call("closeSelf")
	end
end

function FriendChangeDesView:onOkBtnClick(pSender, event)
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	local str = self.m_editBox:call("getText")
	if (string.len(str) > 0) then
		FriendsController:call("getInstance"):call("startChangeDescription", self.m_uid, str)
	end
	self:call("closeSelf")
end

return FriendsView
