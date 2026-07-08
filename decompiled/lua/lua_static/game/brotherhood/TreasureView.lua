local tipFlag = false

--兄弟会宝藏界面
local  MSG_FBFriendsList	=	"MFBFriendsList"
local  MSG_FBLoginSucess	=	"MFBLoginSucess"
local  MSG_FBRequestResult	=	"MFBRequestResult"
local  MSG_FBAskForHelpResult	=	"MFBAskForHelpResult"
local  MSG_FBIviteFriends	=	"MFBInviteFriends"
local  MSG_FBFeedDialogResult	=	"MFBFeedDialogResult"
local  MSG_WBFeedDialogResult	=	"WeiBoFeedDialogResult"
local  MSG_FACEBOOK_FRIEND_HELP_CHANGE = "msg_facebook_help_change"
local  MSG_FBFans	=	"MFBFans"
local  MSG_USER_BIND_OK = "UserBindOK" 
local  FB_USERID    =	"facebookUserID"
local  FB_USERNAME	=	"FaceBook_Name"
local  FB_RequestResult	=	"FB_RequestResult"
local  FB_RequestID =	"FB_RequestId"
local  FB_REFRESH_FRIEND_DATA   =   "FB_refresh_friend_data"
local  FB_REQUEST_USER_ID       =	"FB_request_user_id"
local  FB_OPEN_INVITE_VIEW      =	"FB_open_invite_view"
local  FB_APP_FriendsList       =	"FB_app_request_FriendsList"
local  FB_ACCEPT_APP_REQUEST    =	"FB_accetp_app_request"

TreasureView = class("TreasureView",
	function()
		return PopupBaseView:create() 
	end
	)
TreasureView.__index = TreasureView

TreasureLuaView = TreasureLuaView or {}
ccb["TreasureLuaView"] = TreasureLuaView

function TreasureView:getTipFlag()
	return tipFlag
end

function TreasureView:create(panelType)
	local view = TreasureView.new()
	if (view:initView(panelType)) then
		return view
	end
end

function TreasureView:initView(panelType)
	if FunOpenController:isUnlock("fun_friendTreasure", true) and (self:init(true, 0)) then
		self.m_panelType = panelType
		self:setHDPanelFlag(true)
		GlobalData:call("shared"):setProperty("installFriendsInfo", "")
		GlobalData:call("shared"):setProperty("inviteFriendsInfo", "")
		CCUserDefault:sharedUserDefault():setStringForKey("installFriendsInfo", "")
		CCUserDefault:sharedUserDefault():setStringForKey("inviteFriendsInfo", "")
		CCUserDefault:sharedUserDefault():flush()

		CCLoadSprite:call("doResourceByCommonIndex", 207, true)
		CCLoadSprite:call("doResourceByCommonIndex", 306, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "BaozangView_v2.ccbi"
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
	  	self:registerScriptHandler(onNodeEvent)

	  	self:addChild(node)
	  	self:setContentSize(node:getContentSize())

	  	local prev = self.m_viewBg:getContentSize().height
	  	self:changeBGHeight(self.m_viewBg)

	  	self.m_introNode:setContentSize(self.m_viewBg:getContentSize())
	  	self.m_data = CCArray:create()
	  	self.m_friendDatas = CCArray:create()
	  	self.m_inviteDatas = CCArray:create()
	  	self.m_installDatas = CCArray:create()
	  	self.m_data:retain()
	  	self.m_friendDatas:retain()
	  	self.m_inviteDatas:retain()
	  	self.m_installDatas:retain()

	  	local viewSize = self.m_friendNode:getContentSize()
	  	self.m_tableView = cc.TableView:create(viewSize)
	  	self.m_friendNode:addChild(self.m_tableView)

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
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		self.m_tableView:setDelegate()
  		self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
  		self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
  		self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)

  		local add = self.m_viewBg:getContentSize().height - prev
  		if (CCCommonUtilsForLua:isIosAndroidPad()) then
  			self.m_friendNode:setPositionY(self.m_friendNode:getPositionY() + 10)
  		else
  			self.m_friendNode:setPositionY(self.m_friendNode:getPositionY() - 20)
  			self.m_buttomNode:setPositionY(self.m_buttomNode:getPositionY() - add)
  			self.m_bgNode:setPositionY(self.m_bgNode:getPositionY() - add / 2)
  			self.m_helpNode:setPositionY(self.m_helpNode:getPositionY() - add)
  			self.m_fbLoginNode:setPositionY(self.m_fbLoginNode:getPositionY() - add)
  			self.m_lockNode:setPositionY(self.m_lockNode:getPositionY() - add / 2)
  		end

  		self.m_newtips1:setString(getLang("132271")) -- 点击有叹号标记的好友头像，即可帮助他。
  		self.m_newtips2:setString(getLang("132272")) -- 您将可能获得以上奖励
  		self.m_helpDesc:setVisible(true)
		self.m_newtips2:setVisible(false)

		if CCCommonUtilsForLua:isFunOpenByKey("treasure") then
			self:initTableViewOfRewardList()
		else
			self:rewardShow()
		end
  		CCCommonUtilsForLua:setButtonTitle(self.m_btnCallHelp, getLang("107057"))
  		CCCommonUtilsForLua:setButtonTitle(self.m_btnRecord, getLang("107065"))

		self:initGoldHelpBtn()

  		self.m_loginBtnTxt:setString(getLang("105287"))
  		self.m_loginDesc:setString(getLang("107051"))



  		local xml_miner = SocialController:call("getInstance"):getProperty("xml_miner")
  		local miner = SocialController:call("getInstance"):getProperty("miner")

  		self.m_helpDesc:setString(getLang("107056", tostring(xml_miner - miner))) -- 你还需要{0}位好友的帮助才能打开宝藏。
  		self.m_cdTxt:setString(getLang("107063"))
  		self.m_titleTxt:setString(getLang("107050"))
  		self:setTitleName(getLang("107050"))

  		local len = miner / xml_miner
  		if (len > 1) then len = 1.0 end
  		self.m_progress:setContentSize(CCSizeMake(len * 408, 22))

  		local numStr = tostring(miner)
  		numStr = numStr .. "/" .. tostring(xml_miner)
  		self.m_lvTxt:setString(numStr)

  		local glodMine_fb_k4 = GlobalData:call("shared"):getProperty("glodMine_fb_k4")
  		local xml_lv = SocialController:call("getInstance"):getProperty("xml_lv")
  		local lv = math.min(glodMine_fb_k4, xml_lv)
  		if (lv <= 0) then lv = 1 end
  		CCCommonUtilsForLua:setButtonTitle(self.m_btnLv, getLang("107005", tostring(lv)))

  		require "game.particle.ParticleFireAni"
  		local par = ParticleFireAni:create()
  		self.m_fireNode1:addChild(par)

  		local par2 = ParticleFireAni:create()
  		self.m_fireNode2:addChild(par2)

  		self.m_helpNode:setVisible(false)
  		self.m_helpTipNode:setVisible(false)
  		self.m_btnCallHelp:setVisible(false)
  		self.m_reLoginFb = false
  		self.m_requestFb = false

  		self.m_fbUid = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERID, "")
  		MyPrint("self.m_fbUid", self.m_fbUid)
  		if (self.m_fbUid ~= "") then
  			self.m_reLoginFb = true
  			self.m_loginBtnTxt:setString(getLang("107001"))
  			self.m_boxOpen:setVisible(false)
  			self.m_boxClose:setVisible(true)
  			self.m_btnRecord:setVisible(false)
  			self.m_lockNode:setVisible(false)
  			self.m_buttomNode:setVisible(true)
  			if (FBUtiliesInLua:call("fbIsLogin")) then
  				self.m_fbLoginNode:setVisible(false)
  				GameController:call("getInstance"):call("showWaitInterface")
  				FBUtiliesInLua:call("requestForMeInfo")
  			else
  				self.m_fbLoginNode:setVisible(true)
  			end
  		else
  			self.m_loginBtnTxt:setString(getLang("105287"))
  			self.m_boxOpen:setVisible(false)
  			self.m_boxClose:setVisible(true)
  			self.m_btnRecord:setVisible(false)
  			self.m_lockNode:setVisible(false)
  			self.m_buttomNode:setVisible(true)
  			self.m_fbLoginNode:setVisible(true)
  		end

  		self.m_timeCount = 0
  		GlobalData:call("shared"):setProperty("inviteFriendsInfo", "")
  		self.m_haveClick = false
  		tipFlag = false

  		local callback = function()
  			self:showFriendNode()
  		end
  		local delayS = function()
  			self:delayShow()
  		end

  		self.animationManager = ccb["TreasureLuaView"]["mAnimationManager"]
  		self.animationManager:setAnimationCompletedCallback(callback)
  		self.animationManager:runAnimationsForSequenceNamed("FadeIn")
  		performWithDelay(self.m_lvTxt, delayS, 0.1)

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

		local function afterGetFriendsInfo(ref) self:afterGetFriendsInfo(ref) end
		local function loginSuccess(ref) self:loginSuccess(ref) end
		local function bindSuccess(ref) self:bindSuccess(ref) end
		local function faceHelpChange(ref) self:faceHelpChange(ref) end
		local function requestShareHandle(ref) self:requestShareHandle(ref) end
		local function FbRequestUserId(ref) self:FbRequestUserId(ref) end
		local function getInviteFriends(ref) self:getInviteFriends(ref) end
		local function openInviteFriends(ref) self:openInviteFriends(ref) end
		local function askForHelpHandle(ref) self:askForHelpHandle(ref) end

		local t = tolua.cast(self, "cc.Node")
		local handler1 = t:registerHandler(afterGetFriendsInfo)
		local handler2 = t:registerHandler(loginSuccess)
		local handler3 = t:registerHandler(bindSuccess)
		local handler4 = t:registerHandler(faceHelpChange)
		local handler5 = t:registerHandler(requestShareHandle)
		local handler6 = t:registerHandler(FbRequestUserId)
		local handler7 = t:registerHandler(getInviteFriends)
		local handler8 = t:registerHandler(openInviteFriends)
		local handler9 = t:registerHandler(askForHelpHandle)

		CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_FBFriendsList)
		CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_FBLoginSucess)
		CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_USER_BIND_OK)
		CCSafeNotificationCenter:registerScriptObserver(self, handler4, MSG_FACEBOOK_FRIEND_HELP_CHANGE)
		CCSafeNotificationCenter:registerScriptObserver(self, handler5, MSG_FBFeedDialogResult)
		CCSafeNotificationCenter:registerScriptObserver(self, handler6, FB_REQUEST_USER_ID)
		CCSafeNotificationCenter:registerScriptObserver(self, handler7, MSG_FBIviteFriends)
		CCSafeNotificationCenter:registerScriptObserver(self, handler8, FB_OPEN_INVITE_VIEW)
		CCSafeNotificationCenter:registerScriptObserver(self, handler9, MSG_FBAskForHelpResult)

  		return true
	end
	return false
end

function TreasureView:onEnter()
	MyPrint("TreasureView:onEnter")
	UIComponent:call("getInstance"):call("showPopupView",1)

	registerScriptObserver(self, self.refreshRewardList, MSG_GET_REWARD_DETAIL_BACK)
end

function TreasureView:onExit()
	MyPrint("TreasureView:onExit")
	GlobalData:call("shared"):setProperty("isBind", false)
	GameController:call("getInstance"):call("removeWaitInterface")

	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function TreasureView:cleanup()
	MyPrint("TreasureView:cleanup")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_FBFriendsList)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_FBIviteFriends)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_FBLoginSucess)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_USER_BIND_OK)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_FACEBOOK_FRIEND_HELP_CHANGE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_FBFeedDialogResult)
	CCSafeNotificationCenter:unregisterScriptObserver(self, FB_REQUEST_USER_ID)
	CCSafeNotificationCenter:unregisterScriptObserver(self, FB_OPEN_INVITE_VIEW)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_FBAskForHelpResult)

	if (self.checkFriendSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkFriendSchedule)
	end

	if self.checkBaoZangSchedule then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkBaoZangSchedule)
	end

	if (self.openRewardViewSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.openRewardViewSchedule)
	end

	if (self.showCDSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.showCDSchedule)
	end

	if (self.playRewardAniSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.playRewardAniSchedule)
	end

	if (self.m_panelType == 1) then
		local dict = CCDictionary:create()
    	dict:setObject(CCString:create("VIPActiveView"), "name")
    	LuaController:call("openPopViewInLua", dict)
	end

	self.m_data:removeAllObjects()
  	self.m_friendDatas:removeAllObjects()
  	self.m_inviteDatas:removeAllObjects()
  	self.m_installDatas:removeAllObjects()
  	self.m_data:release()
  	self.m_friendDatas:release()
  	self.m_inviteDatas:release()
  	self.m_installDatas:release()
  	self = nil
end

function TreasureView:initGoldHelpBtn()

	self.m_pGoldHelpText:setString(getLang("176273"))
	if CCCommonUtilsForLua:isFunOpenByKey("treasure") then 
		self.m_btnGoldHelp:setVisible(true)
		self.m_btnLv:setVisible(false)

		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.m_btnCallHelp:setPositionX(-384)
			self.m_btnGoldHelp:setPositionX(384)
		else
			self.m_btnCallHelp:setPositionX(-160)
			self.m_btnGoldHelp:setPositionX(160)
		end


		local cmd = Drequire("game/brotherhood/TreasureGoldOpenCmd"):create(function (tbl)


			--Dprint("@@ TreasureGoldOpenCmd rev")
			self.m_pGoldHelpText:setString(getLang("176273") .." ".. tbl.needGold)
			self.m_xml_miner = tonumber(tbl.helper)	

			local xml_miner = self.m_xml_miner
	  		local miner = SocialController:call("getInstance"):getProperty("miner")

	  		local len = miner / xml_miner
	  		if (len > 1) then len = 1.0 end
	  		self.m_progress:setContentSize(CCSizeMake(len * 408, 22))

	  		local numStr = tostring(miner)
	  		numStr = numStr .. "/" .. tostring(xml_miner)
	  		self.m_lvTxt:setString(numStr)

			self.m_rewardId = tbl.rewardId
			--self.m_rewardId = "251468"
			self:setRewardList()

		end)
		cmd:sendAndRelease()
	else
		self.m_btnGoldHelp:setVisible(false)
		self.m_btnLv:setVisible(true)
	end

end

function TreasureView:setRewardList()
	if not self.m_rewardId then
		return
	end

	local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
	self.rwdData = arrayToLuaTable(rwd)
	if #self.rwdData == 0 then
		GlobalData:call("checkAndRequestRewardData", self.m_rewardId)
	else
		self:refreshRewardList()
	end
end


function TreasureView:refreshRewardList()

	--"@@ refreshRewardList" = {
	--	1 = {
	--		"type" = "7"
	--		"value" = {
	--		"id" = "200304"
	--		"num" = "2"
	--		}
	--	}
	--	2 = {
	--		"type" = "7"
	--		"value" = {
	--		"id" = "200334"
	--		"num" = "2"
	--		}
	--	}
	--}


	if not CCCommonUtilsForLua:isFunOpenByKey("treasure") then
		return
	end

	if not self.m_rewardId then
		return
	end


	local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
	self.rwdData = arrayToLuaTable(rwd)
	if self.rwdData and self.m_tableView1 then
		self.m_tableView1:reloadData()

		self.m_newtips2:setVisible(true)
	else
		self.m_newtips2:setVisible(false)
	end

end

function TreasureView:initTableViewOfRewardList()

	local scale = 1
	if CCCommonUtilsForLua:isIosAndroidPad() then
		scale = 2
	end

	self.m_tableView1 = cc.TableView:create(CCSize(self:getContentSize().width - 40 * scale,80 * scale))
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:setAnchorPoint(cc.p(0, 0))
	self.m_tableView1:setSwallowsTouches(true)
	self.m_tableView1:setPosition(cc.p(20* scale,-40* scale))
	self.m_rewardShowNode:addChild(self.m_tableView1)

	local function cellSizeForTable1( view, idx )
		return self:cellSizeForTable1(view, idx)
	end

	local function tableCellAtIndex1( view, idx )
		return self:tableCellAtIndex1(view, idx)
	end

	local function numberOfCellsInTableView1( view )
		return self:numberOfCellsInTableView1(view)
	end

	self.m_tableView1:registerScriptHandler(cellSizeForTable1,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(tableCellAtIndex1,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(numberOfCellsInTableView1,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	self.m_tableView1:reloadData()

	self.m_newtips2:removeFromParent()
	self.m_rewardShowNode:addChild(self.m_newtips2)
	self.m_newtips2:setPositionY(-60)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self.m_newtips2:setPositionY(-120)
	end

	local x = cc.Director:sharedDirector():getIFWinSize().width / 2
	self.m_newtips2:setPositionX(x)
end

function TreasureView:cellSizeForTable1(view, idx)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		return 160,160
	end
	return 80, 80
end

function TreasureView:tableCellAtIndex1(view, idx)

	idx = idx+1
	if idx > #self.rwdData then
		return nil
	end
	local cell = view:dequeueCell()
	if cell ~= nil then
		cell:setData(self.rwdData[idx])
	else
		cell = Drequire("game.brotherhood.BaoZangRewardCell"):create(self.rwdData[idx])
	end
	return cell
end

function TreasureView:numberOfCellsInTableView1(view, idx)

	if self.rwdData then
		return #self.rwdData
	end
	return 0
end


function TreasureView:askForHelpHandle(data)
	self:showTipHandle(0.0)
end

function TreasureView:openInviteFriends(data)
	MyPrint("TreasureView:openInviteFriends")
	GlobalData:call("shared"):setProperty("isBind", true)
	local arr = CCArray:create()
	MyPrint("m_inviteDatas, m_installDatas", self.m_inviteDatas, self.m_installDatas)

	arr:addObjectsFromArray(self.m_inviteDatas)
	arr:addObjectsFromArray(self.m_installDatas)
	
	MyPrint("arr count", arr:count())
	if (arr:count() > 0) then
		local dict = CCDictionary:create()
    	dict:setObject(CCString:create("FacebookInviteView"), "name")
    	dict:setObject(arr, "param")
    	LuaController:call("openPopViewInLua", dict)
    else
    	FBUtiliesInLua:call("postFBSelectedFriendList", arr, getLang("107077"))
    end

    SocialController:call("getInstance"):setProperty("call", 1)

    if (not self.m_haveClick) then
    	local uid = ""
    	local server = ""
    	local fbName = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERNAME, "")

    	local num = self.m_friendDatas:count()
    	for i = 0, num - 1, 1 do
    		local fbInfo1 = self.m_friendDatas:objectAtIndex(i)
    		if (fbInfo1 == nil or fbInfo1:getProperty("gUid") == "") then
    			--continue
    		else
    			if (uid ~= "") then
    				uid = uid .. "|"
    			end
    			uid = uid .. fbInfo1:getProperty("gUid")

    			if (server ~= "") then
    				server = server .. "|"
    			end
    			server = server .. tostring(fbInfo1:getProperty("server"))
    		end
    	end

    	require "game.command.FBMineCallHelpCmd"
    	local cmd = FBMineCallHelpCmd.create(uid, server, fbName)
		cmd:send()

		self.m_haveClick = true
	end
end

function TreasureView:FbRequestUserId( param )
	MyPrint("TreasureView:FbRequestUserId")
	local callback = function()
		self:delayCheck()
	end
	performWithDelay(self, callback, 0.4)
end

function TreasureView:getInviteFriends( param )
	if (self:getParent() == nil) then return end

	local friendArr = param
	self.m_inviteDatas:removeAllObjects()
	if (friendArr) then
		self.m_inviteDatas:addObjectsFromArray(friendArr)
	else
		local callback = function()
			self:delayParseInvite()
		end
		performWithDelay(self.m_newtips1, callback, 0.2)
	end
end

function TreasureView:delayParseInvite( )
	local info = CCUserDefault:sharedUserDefault():getStringForKey("inviteFriends", "")
	GlobalData:call("shared"):setProperty("inviteFriendsInfo", info)
	--test
	--info = "{\n    \"people\":[\n        {\"firstName\":\"Brett\",\"lastName\":\"McLaughlin\",\"email\":\"aaaa\"},\n        {\"firstName\":\"Jason\",\"lastName\":\"Hunter\",\"email\":\"bbbb\"},\n        {\"firstName\":\"Elliotte\",\"lastName\":\"Harold\",\"email\":\"cccc\"}\n    ]\n\t}"
	if ( info ~= "" ) then
		local json = require("CommonLib.dkjson")
		MyPrint("json module", json)
		local data = json.decode(info)
		local size = #data
		dump(data, "json data")
		--MyPrint("lastName", data.people[1].lastName)
		for i = 1, size, 1 do
			local item = data[i]
			local name = item.name or ""
			local id = item.id or ""
			local url = ""
			local picture = item.picture
			if (picture) then
				local pictureData = picture.data
				if (pictureData) then
					url = pictureData.url
				end
			end

			local friendInfo = CCDictionary:create()
			friendInfo:setObject(CCString:create(id), "id")
			friendInfo:setObject(CCString:create(name), "name")
			friendInfo:setObject(CCString:create(url), "picture")
			friendInfo:setObject(CCString:create("0"), "flag")
			self.m_inviteDatas:addObject(tolua.cast(friendInfo, "cc.Ref"))
		end
	end
end

function TreasureView:delayCheck()
	MyPrint("TreasureView:delayCheck")
	local fbId = CCUserDefault:sharedUserDefault():getStringForKey(FB_REQUEST_USER_ID, "")
	GameController:call("getInstance"):call("removeWaitInterface")
	MyPrint("TreasureView:delayCheck", self.m_fbUid, fbId)
	if (self.m_fbUid == fbId) then
		GlobalData:call("shared"):setProperty("installFriendsInfo", "")
		self.m_reLoginFb = false
		self:bindSuccess()
	else
		self.m_reLoginFb = true
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("107078"))
		FBUtiliesInLua:call("fbLogout") --不是同一个号
	end
end

function TreasureView:afterGetFriendsInfo(param)
	MyPrint("TreasureView:afterGetFriendsInfo")
	GameController:call("getInstance"):call("removeWaitInterface")
	local friends = param
	MyPrint("friends", friends)
	if (friends) then
		self.m_data:removeAllObjects()
		self.m_friendDatas:removeAllObjects()
		self.m_installDatas:removeAllObjects()

		local num = friends:count()
		MyPrint("num", num)
		local ids = ""
		for i = 0, num - 1, 1 do
			local dic = friends:objectAtIndex(i)
			if (dic) then
				dic:setObject(CCString:create("1"), "flag")
				--todo FBFriendInfo
				local info = FBFriendInfo:call("create")
				local id = dic:valueForKey("id"):getCString()
				local name = dic:valueForKey("name"):getCString()
				local url = string.format("https://graph.facebook.com/%s/picture?type=square", id)
				info:setProperty("id", id)
				info:setProperty("name", name)
				info:setProperty("url", url)

				self.m_data:addObject(tolua.cast(info, "cc.Ref"))
				self.m_friendDatas:addObject(tolua.cast(info, "cc.Ref"))

				if (ids ~= "") then ids = ids .. "," end
				ids = ids .. id

				self.m_installDatas:addObject(tolua.cast(dic, "cc.Ref"))
			end
		end

		local gapNum = 5 - self.m_data:count()
		if (gapNum < 0) then gapNum = 1 end

		for i = 0, gapNum - 1, 1 do
			local info = FBFriendInfo:call("create")
			info:setProperty("id", tostring(12241111 + i))
			info:setProperty("name", "")
			info:setProperty("url", "")
			info:setProperty("add", true)
			self.m_data:addObject(tolua.cast(info, "cc.Ref"))
		end

		local baozangHelpArr = ActivityController:call("getInstance"):getProperty("baozangHelpArr")
		if (ids ~= "" and baozangHelpArr and baozangHelpArr:count() <= 0) then
			local callback = function(dict)
				self:updateServerData(dict)
			end
			require "game.command.FBMineFriendsCmd"
			local cmd = FBMineFriendsCmd.create(ids, callback)
			cmd:send()
		end		
	end

	if (self.m_friendDatas:count() > 0) then
		self:refreshHelpData()
	else
		self.m_tableView:reloadData()
	end
end

function TreasureView:loginSuccess(param)
	local callback = function()
		self:delayUseData()
	end
	performWithDelay(self.m_titleTxt, callback, 0.2)
end

function TreasureView:delayUseData(dt)
	MyPrint("delayUseData called", self.m_reLoginFb)
	local facebookUid = CCUserDefault:sharedUserDefault():getStringForKey("tmpFaceBook_uid", "")
	if (facebookUid == "") then return end

	local preuid = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERID, "")
	local preuName = CCUserDefault:sharedUserDefault():getStringForKey("tmpFaceBook_Name", "")
	local facebookName = CCUserDefault:sharedUserDefault():getStringForKey("tmpFaceBook_Name", "")
	local accessToken = CCUserDefault:sharedUserDefault():getStringForKey("tmpFaceBook_token", "")
	
	if (not self.m_reLoginFb) then
		local tbl = {}
		tbl.googlePlay = ""
		tbl.facebook = facebookUid
		tbl.device = ""
		tbl.mail = ""
		tbl.pass = ""
		tbl.optType = 1
		tbl.preUid = preuid
		tbl.googlePlayName = ""
		tbl.facebookName = facebookName
		tbl.preName = preuName
		tbl.bindPf = ""
		tbl.bindId = ""
		tbl.bindName = ""
		tbl.inputCode = ""
		tbl.accessToken = accessToken

		require "game.command.UserBindCmd"
		local cmd = UserBindCmd.create(tbl)
		cmd:send()

		self.m_reLoginFb = false
		GameController:call("getInstance"):call("showWaitInterface")
	else
		self.m_reLoginFb = false
		if (self.m_fbUid ~= facebookUid) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("107078"))
			self.m_reLoginFb = true
			FBUtiliesInLua:call("fbLogout")
		else
			GlobalData:call("shared"):setProperty("installFriendsInfo", "")
			self:bindSuccess()
		end
	end					
end

function TreasureView:afterGetRequestResult( )
	-- body
end

function TreasureView:bindSuccess(param)
	MyPrint(__FUNC__)
	GameController:call("getInstance"):call("removeWaitInterface")
	local _fbUid = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERID, "")
	if (_fbUid ~= "") then
		self.m_lockNode:setVisible(false)
		self.m_helpNode:setVisible(true)
		self.m_helpTipNode:setVisible(true)
		self.m_buttomNode:setVisible(true)
		self.m_fbLoginNode:setVisible(false)
		self.m_btnRecord:setVisible(true)
	else
		self.m_lockNode:setVisible(false)
		self.m_helpNode:setVisible(false)
		self.m_helpTipNode:setVisible(false)
		self.m_bottomNode:setVisible(false)
		self.m_fbLoginNode:setVisible(true)
		self.m_btnRecord:setVisible(false)
	end

	local installFriendsInfo = GlobalData:call("shared"):getProperty("installFriendsInfo")
	if (installFriendsInfo == "") then
		if (not self.m_requestFb) then
			self.m_requestFb = true
			FBUtiliesInLua:call("getFBFriendList")
			FBUtiliesInLua:call("inviteFriends")
		end
	end

	if self.checkFriendSchedule then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkFriendSchedule)	
	end

	local function checkFriends()
		self:checkFriendsData()
	end
	self.checkFriendSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(checkFriends, 1, false)

	if self.checkBaoZangSchedule then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkBaoZangSchedule)
	end

	local function checkTreasure()
		self:checkBaoZang()
	end
	self.checkBaoZangSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(checkTreasure, 1, false)

	self:checkFriendsData(0)
	self:checkBaoZang(0)
end

function TreasureView:cellSizeForTable(table)
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		return 264, 279
	end
	return 110, 155
end

function TreasureView:tableCellAtIndex(table, idx)
	if (idx >= self.m_data:count()) then
		return
	end

	local cell = table:dequeueCell()
	if (cell == nil) then
		cell = cc.TableViewCell:create()
		require "game.brotherhood.FacebookFriendCell"
		local node = FacebookFriendCell:create()
		node:setTag(666)
		cell:addChild(node)
	end

	local info = self.m_data:objectAtIndex(idx)
	local node = cell:getChildByTag(666)
	node:setData(info, self.m_friendNode)
	return cell
end

function TreasureView:numberOfCellsInTableView(table)
	--print("TreasureView:numberOfCellsInTableView", self.m_data:count())
	return self.m_data:count()
end

function TreasureView:onFBInfoBtnClick(pSender, pCCControlEvent)
	local view = TipsView:call("create", getLang("107014"), 0)
	PopupViewController:addPopupView(view)
end

function TreasureView:onGoldHelpClick(pSender, pCCControlEvent)

	GameController:call("getInstance"):call("showWaitInterface")
	local cmd = Drequire("game/brotherhood/TreasureGoldHelpCmd"):create(function (tbl)

		GameController:call("getInstance"):call("removeWaitInterface")
		if tbl then
			if tbl.nextNeedGold then
				self.m_pGoldHelpText:setString(getLang("176273") .." ".. tbl.nextNeedGold)
			end
			
			if tbl.userMiner then
				local social = SocialController:call("getInstance")
				social:setProperty("miner", tonumber(tbl.userMiner.miner))
				social:setProperty("call", tonumber(tbl.userMiner.call))
				social:setProperty("xml_exp", tonumber(tbl.userMiner.exp))
				social:setProperty("itemId", tonumber(tbl.userMiner.itemId))
				social:setProperty("xml_lv", tonumber(tbl.userMiner.level))
				social:setProperty("xml_miner", tonumber(tbl.userMiner.mineTime))
				social:setProperty("xml_exp", tonumber(tbl.userMiner.xml_exp))
				social:setProperty("xml_miner", tonumber(tbl.userMiner.xml_miner))

				self:checkBaoZang(0)
			end
		end
			
	end)
	cmd:sendAndRelease()
end

function TreasureView:onCallHelpClick(pSender, pCCControlEvent)
	if (tipFlag) then
		return
	end

	GlobalData:call("shared"):setProperty("isBind", true)
	self:openInviteFriends()
end

function TreasureView:onfriendInfoClick(pSender, pCCControlEvent)
	local view = TipsView:call("create", getLang("107014"), 0)
	PopupViewController:addPopupView(view)
end

function TreasureView:onExpHelpClick(pSender, pCCControlEvent)
	local view = TipsView:call("create", getLang("107007"), 0)
	PopupViewController:addPopupView(view)
end

function TreasureView:onRecordClick(pSender, pCCControlEvent)
	--todo openViewInLua
	require "game.brotherhood.FBHelpRecordView"
	local view = FBHelpRecordView:create()
	PopupViewController:addPopupView(view)
end

function TreasureView:onLvClick(pSender, pCCControlEvent)
	local tip = getLang("107055")
	tip = tip .. "\n"

	local exp = SocialController:call("getInstance"):getProperty("exp")
	local xml_exp = SocialController:call("getInstance"):getProperty("xml_exp")
	tip = tip .. getLang(107006, tostring(exp), tostring(xml_exp))

	local view = TipsView:call("create", tip, 0)
	PopupViewController:addPopupView(view)
end

function TreasureView:onHelpClick(pSender, pCCControlEvent)
	if (not tipFlag) then
		self.m_parVec = nil
		local layer = cc.RenderTexture:create(640, self.m_introNode:getContentSize().height)
		local ccb1 = layer:getSprite():getBlendFunc()
		ccb1.src = 0x0302
		ccb1.dst = 0x0303
		layer:getSprite():setBlendFunc(ccb1)
		layer:clear(0, 0, 0, 0.7)
		layer:setAnchorPoint(ccp(0, 0))
		layer:setPosition(ccp(320, self.m_introNode:getContentSize().height / 2))
		self.m_introNode:addChild(layer, -20)
		layer:removeAllChildren()
		layer:begin()

		local size = self.m_helpBtn:getContentSize()
		local frieNode = CCNode:create()
		frieNode:setAnchorPoint(ccp(0.5, 0.5))
		frieNode:setTag(999)
		self.m_helpBtn:addChild(frieNode)
		self:addParticle(frieNode, ccp(0, 0), size, false)

		local startPos = ccp(235, self.m_introNode:getContentSize().height - 250)
		local pos = ccp(100, startPos.y + 120)
		local size = CCSizeMake(455, 110)
		Drequire "game.brotherhood.FBIntroTip"
		if (self.m_fbLoginNode:isVisible()) then
			--todo shp FBIntroTip
			local loginIntro = FBIntroTip:create(false, ccp(300, -17.0), getLang("107082"))
			loginIntro:setPosition(ccp(20, 285))
			self.m_introNode:addChild(loginIntro)

			pos = ccp(170, 180)
			size = CCSizeMake(320, 80)
			self:addParticle(self.m_introNode, pos, size)

			local intro1layer = cc.LayerColor:create()
			intro1layer:setOpacity(255)
			intro1layer:setColor(cc.c3b(255, 255, 255))
			intro1layer:setContentSize(size)
			intro1layer:setPosition(pos)

			local cbf = intro1layer:getBlendFunc()
			cbf.src = 0
			cbf.dst = 0x0303

			intro1layer:setBlendFunc(cbf)
			intro1layer:visit()
		else
			--todo shp FBIntroTip
			local intro1 = FBIntroTip:create(true, ccp(300, 103), getLang("107085"))
			intro1:setPosition(ccp(20, self.m_introNode:getContentSize().height - 250))
			self.m_introNode:addChild(intro1)
			pos = ccp(100, startPos.y + 120)
			size = CCSizeMake(455, 110)
			self:addParticle(self.m_introNode, pos, size)

			pos = ccp(87, startPos.y + 150)
			local intro1layer = cc.LayerColor:create()
			intro1layer:setOpacity(255)
			intro1layer:setColor(cc.c3b(255, 255, 255))
			intro1layer:setContentSize(size)
			intro1layer:setPosition(pos)

			local cbf = intro1layer:getBlendFunc()
			cbf.src = 0
			cbf.dst = 0x0303
			intro1layer:setBlendFunc(cbf)
			intro1layer:visit()

			--todo shp FBIntroTip
			local intro2 = FBIntroTip:create(false, ccp(260, -17.0), getLang("107084"))
			intro2:setPosition(ccp(20, 140))
			self.m_introNode:addChild(intro2)

			pos = ccp(30, 0)
			size = CCSizeMake(580, 150)
			self:addParticle(self.m_introNode, pos, size)

			pos = ccp(30, 0)
			size = CCSizeMake(580, 150)

			local intro2layer = cc.LayerColor:create()
			intro2layer:setOpacity(255)
			intro2layer:setColor(cc.c3b(255, 255, 255))
			intro2layer:setContentSize(size)
			intro2layer:setPosition(pos)

			local cbf = intro2layer:getBlendFunc()
			cbf.src = 0
			cbf.dst = 0x0303
			intro2layer:setBlendFunc(cbf)
			intro2layer:visit()

			--todo shp FBIntroTip
			local intro3 = FBIntroTip:create(false, ccp(180, -17), getLang("107086") .. "\n" .. getLang("176274"))
			intro3:setPosition(ccp(170, 320))
			self.m_introNode:addChild(intro3)

			pos = ccp(230, 230)
			size = CCSizeMake(185, 50)
			self:addParticle(self.m_introNode, pos, size)

			local intro3layer = cc.LayerColor:create()
			intro3layer:setOpacity(255)
			intro3layer:setColor(cc.c3b(255, 255, 255))
			intro3layer:setContentSize(size)
			intro3layer:setPosition(pos)

			local cbf = intro3layer:getBlendFunc()
			cbf.src = 0
			cbf.dst = 0x0303
			intro3layer:setBlendFunc(cbf)
			intro3layer:visit()
		end

		layer:endToLua()
		tipFlag = true
	else
		tipFlag = false
		self.m_helpBtn:removeChildByTag(999, true)
		self.m_introNode:removeAllChildren()
	end
end

function TreasureView:addParticle(node, pos, size, addBatch)
	MyPrint("addParticle", node, pos, size, addBatch)
	if (node == nil) then return end

	local tmpStart = "ShowFire_"
	local tmpStart1 = "ShowFireUp_"
	for i = 1, 5, 1 do
		local name = string.format("%s%d", tmpStart, i)
		local particle = ParticleController:call("createParticle", name)
		particle:setPosition(ccp(pos.x + size.width / 2, pos.y - 3))
		particle:setPosVar(ccp(size.width / 2, 0))

		if (addBatch) then
			self:addParticleToBatch(node, particle)
		else
			node:addChild(particle)
		end

		local pname = string.format("%s%d", tmpStart, i)
		local particle1 = ParticleController:call("createParticle", pname)
		particle1:setPosition(ccp(pos.x + size.width / 2, pos.y + size.height - 3))
		particle1:setPosVar(ccp(size.width / 2, 0))

		if (addBatch) then
			self:addParticleToBatch(node, particle1)
		else
			node:addChild(particle1)
		end

		local pname2 = string.format("%s%d", tmpStart1, i)
		local particle2 = ParticleController:call("createParticle", pname2)
		particle2:setPosition(ccp(pos.x, pos.y + size.height / 2))
		particle2:setPosVar(ccp(0, size.height/2))

		if (addBatch) then
			self:addParticleToBatch(node, particle2)
		else
			node:addChild(particle2)
		end

		local name3 = string.format("%s%d", tmpStart1, i)
		local particle3 = ParticleController:call("createParticle", name3)
		particle3:setPosition(ccp(pos.x + size.width, pos.y + size.height / 2))
		particle3:setPosVar(ccp(0, size.height / 2))

		if (addBatch) then
			self:addParticleToBatch(node, particle3)
		else
			node:addChild(particle3)
		end
	end	
end	

function TreasureView:addParticleToBatch(node, particle)
	for batchCount = #self.m_parVec, 1, -1 do
		local batch = self.m_parVec[batchCount]
		if (batch) then
			local batchBlend = batch:getBlendFunc()
			local particleBlend = particle:getBlendFunc()
			if (batchBlend.src == particleBlend.src and batchBlend.dst == particleBlend.dst) then
				batch:addChild(particle)
				return
			end
		end
	end

	local newBatch = ParticleController:call("createParticleBatch")
	node:addChild(newBatch, -10)
	newBatch:addChild(particle)
	self.m_parVec[#self.m_parVec + 1] = newBatch
end

function TreasureView:onLoginClick(pSender, pCCControlEvent)

	if (FBUtiliesInLua:call("fbIsLogin")) then
		FBUtiliesInLua:call("fbLogout")
	end

	GlobalData:call("shared"):setProperty("isBind", true)
	local flag = FBUtiliesInLua:call("fbLogin")
	local str = getLang("107080")
	if (not flag) then
		GlobalData:call("shared"):setProperty("isBind", false)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("107080"))
	end
end

function TreasureView:rewardShow()
	MyPrint("TreasureView:rewardShow")
	self.m_newtips2:setVisible(false)
	local itemId = SocialController:call("getInstance"):getProperty("itemId")
	MyPrint("itemId", itemId, self.m_rewardShowNode)
	if (itemId == 0) then
		return
	end

	if (self.m_rewardShowNode == nil) then
		return
	end

	local rewardStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "k1")
	MyPrint("rewardStr", rewardStr)

	if(rewardStr == "") then
		return
	end

	local vecTemp = string.split(rewardStr, "|")
	if (#vecTemp == 0) then return end

	local i = 1
	local countPerRow = #vecTemp
	if (countPerRow > 6) then countPerRow = 6 end

	local gap = cc.Director:sharedDirector():getIFWinSize().width
	if (countPerRow > 0) then
		gap = cc.Director:sharedDirector():getIFWinSize().width / countPerRow
	end

	while (i <= countPerRow) do
		local itemId = vecTemp[i]
		local w = 100
		local node = cc.Node:create()
		node:setScale(0.8)
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			node:setScale(1.6)
		end

		local bg = CCLoadSprite:call("createSprite", "icon_kuang.png")
		CCCommonUtilsForLua:setSpriteMaxSize(bg, w, false)
		node:addChild(bg)
		CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemId), node, CCSizeMake(90, 90))
		
		local startX = cc.Director:sharedDirector():getIFWinSize().width / 2
		if (countPerRow == 2)then
			startX = startX + (-0.5 + (i - 1)) * gap
		elseif (countPerRow == 3) then
			startX = startX + (-1 + (i - 1)) * gap
		elseif (countPerRow == 4) then
			startX = startX + (-1.5 + (i - 1)) * gap
		elseif (countPerRow == 5) then
			startX = startX + (-2.0 + (i - 1)) * gap
		elseif (countPerRow == 6) then
			startX = startX + (-2.5 + (i - 1)) * gap
		else
			--do nothing
		end	

		node:setPosition(ccp(startX, 0))
		self.m_rewardShowNode:addChild(node)

		i = i + 1
	end		

	self.m_newtips2:removeFromParent()
	self.m_rewardShowNode:addChild(self.m_newtips2)
	self.m_newtips2:setVisible(true)
	self.m_newtips2:setPositionY(-60)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self.m_newtips2:setPositionY(-120)
	end

	local x = cc.Director:sharedDirector():getIFWinSize().width / 2
	self.m_newtips2:setPositionX(x)
end

function TreasureView:checkBaoZang(dt)
	MyPrint(__FUNC__)
	self.m_timeCount = self.m_timeCount - 1
	local _fbUid = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERID, "")
	if (_fbUid == "" or (not FBUtiliesInLua:call("fbIsLogin")))	then return end

	local mineTime = SocialController:call("getInstance"):getProperty("mineTime")
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	MyPrint("mineTime, worldTime", mineTime, worldTime)
	mineTime = mineTime - worldTime
	MyPrint("mineTime", mineTime)


	if (mineTime > 0) then
		self.m_timeTxt:setString(format_time(mineTime))
		self.m_lockNode:setVisible(true)
		self.m_helpNode:setVisible(false)
		self.m_helpTipNode:setVisible(false)
	else
		self.m_lockNode:setVisible(false)
		if (not self.m_fbLoginNode:isVisible()) then
			local miner = SocialController:call("getInstance"):getProperty("miner")
			local xml_miner = SocialController:call("getInstance"):getProperty("xml_miner")

			if CCCommonUtilsForLua:isFunOpenByKey("treasure") then 
				if self.m_xml_miner then
					xml_miner = self.m_xml_miner
				end
			end

			local len = miner / xml_miner
			if (len > 1) then len = 1.0 end
			self.m_progress:setContentSize(CCSizeMake(len * 408, 22))

			local current = miner
			if (miner >= xml_miner) then
				current = xml_miner
			end

			local numStr = tostring(current)
			numStr = numStr .. "/" .. tostring(xml_miner)
			self.m_lvTxt:setString(numStr)

			self.m_buttomNode:setVisible(true)
			self.m_helpNode:setVisible(true)
			self.m_helpTipNode:setVisible(true)

			if (miner ~= 0 and miner >= xml_miner) then
				self.m_boxOpen:setVisible(true)
				self.m_boxClose:setVisible(false)
				self.m_helpDesc:setString(getLang("107058")) -- 宝藏已经开启
			else
				self.m_helpDesc:setString(getLang("107056", tostring(xml_miner - miner))) -- 你还需要{0}位好友的帮助才能打开宝藏。
			end

			if (xml_miner > miner) then
				self.m_btnCallHelp:setVisible(true)
				if CCCommonUtilsForLua:isFunOpenByKey("treasure") then 
					self.m_btnGoldHelp:setVisible(true)
				end
			else
				self.m_btnCallHelp:setVisible(false)
				self.m_btnGoldHelp:setVisible(false)
			end
		end
	end
end

function TreasureView:checkFriendsData(_time)
	MyPrint("TreasureView:checkFriendsData")
	local installFriendsInfo = CCUserDefault:sharedUserDefault():getStringForKey("installFriendsInfo", "")
	GlobalData:call("shared"):setProperty("installFriendsInfo", installFriendsInfo)
	if (self.m_friendDatas:count() > 0) then
		if self.checkFriendSchedule then
			cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkFriendSchedule)	
		end
	end

	MyPrint("installFriendsInfo", installFriendsInfo)
	if (installFriendsInfo ~= "") then
		local json = require("CommonLib.dkjson")
		local data = json.decode(installFriendsInfo)
		local ids = ""
		if (#data > 0) then
			self.m_data:removeAllObjects()
			self.m_friendDatas:removeAllObjects()
			self.m_installDatas:removeAllObjects()

			local size = #data
			for i = 1, size, 1 do
				local item = data[i]
				local name = item.name
				local id = item.id
				if (ids ~= "") then
					ids = ids .. ","
				end
				ids = ids + id

				local info = FBFriendInfo:call("create")
				info:setProperty("id", id)
				info:setProperty("name", name)

				local url = string.format("https://graph.facebook.com/%s/picture?type=square", id)
				info:setProperty("url", url)
				
				self.m_data:addObject(tolua.cast(info, "cc.Ref"))
				self.m_friendDatas:addObject(tolua.cast(info, "cc.Ref"))

				local friendInfo = CCDictionary:create()
				friendInfo:setObject(CCString:create(id), "id")
				friendInfo:setObject(CCString:create(name), "name")
				friendInfo:setObject(CCString:create(url), "picture")
				friendInfo:setObject(CCString:create("1"), "flag")
				self.m_installDatas:addObject(tolua.cast(friendInfo, "cc.Ref"))
			end

			local gapNum = 5- self.m_data:count()
			if (gapNum <= 0) then gapNum = 1 end
			for i = 0, gapNum - 1, 1 do
				local info = FBFriendInfo:call("create")
				info:setProperty("id", tostring(12241111 + i))
				info:setProperty("name", "")
				info:setProperty("url", "")
				info:setProperty("add", true)
				self.m_data:addObject(tolua.cast(info, "cc.Ref"))
			end
		end

		local baozangHelpArr = ActivityController:call("getInstance"):getProperty("baozangHelpArr")
		if (ids ~= "" and baozangHelpArr and baozangHelpArr:count() <= 0) then
			local callback = function(dict)
				self:updateServerData(dict)
			end
			require "game.command.FBMineFriendsCmd"
			local cmd = FBMineFriendsCmd.create(ids, callback)
			cmd:send()
		end
	end

	if (self.m_friendDatas:count() > 0) then
		self:refreshHelpData()
	end		
end

function TreasureView:updateServerData(dict)
	MyPrint("TreasureView:updateServerData")
	if (type(dict) == "boolean") then
		MyPrint("cmd callback is boolean")
		return
	end

	local friendList = dict:objectForKey("friendList")
	if (friendList) then
		local baozangHelpArr = ActivityController:call("getInstance"):getProperty("baozangHelpArr")
		baozangHelpArr:addObjectsFromArray(friendList)
	else
		MyPrint("param friendList error")
	end
	self:refreshHelpData()
end

function TreasureView:refreshHelpData()
	MyPrint("TreasureView:refreshHelpData")
	local friendList = ActivityController:call("getInstance"):getProperty("baozangHelpArr")
	MyPrint("friendList", friendList)
	if (friendList) then
		local num = friendList:count()
		MyPrint("friendList num", num)
		for i = 0, num - 1, 1 do
			local oneInfo = friendList:objectAtIndex(i)
			if (oneInfo) then
				local id = oneInfo:valueForKey("fId"):getCString()
				local gUid = oneInfo:valueForKey("gUid"):getCString()
				local server = oneInfo:valueForKey("server"):intValue()
				local help = oneInfo:valueForKey("help"):intValue()
				local count = self.m_friendDatas:count()
				for j = 0, count - 1, 1 do
					local fbInfo = self.m_friendDatas:objectAtIndex(j)
					local fbInfoId = fbInfo:getProperty("id")
					local fbInfoHelp = fbInfo:getProperty("help")
					MyPrint("help fbInfoHelp", help, fbInfoHelp)
					if (fbInfo and fbInfoId == id and help >= fbInfoHelp) then
						fbInfo:setProperty("server", server)
						fbInfo:setProperty("help", help)
						fbInfo:setProperty("gUid", gUid)
						break
					end
				end
			end
		end
	end

	self.m_data:removeAllObjects()
	self.m_data:addObjectsFromArray(self.m_friendDatas)

	local count = self.m_data:count()
	for i = 0, count - 1, 1 do
		local fbInfo1 = self.m_data:objectAtIndex(i)
		if (fbInfo1:getProperty("help") == 1) then
			for j = 0, i - 1, 1 do
				local fbInfo2 = self.m_data:objectAtIndex(j)
				if (fbInfo2:getProperty("help") == 0) then
					self.m_data:swap(i, j)
					break
				end
			end
		end
	end

	local gapNum = 5 - self.m_data:count()
	if (gapNum <= 0) then gapNum = 1 end

	for i = 0, gapNum - 1, 1 do
		local info = FBFriendInfo:call("create")
		info:setProperty("id", tostring(12241111 + i))
		info:setProperty("name", "")
		info:setProperty("url", "")
		info:setProperty("add", true)
		self.m_data:addObject(tolua.cast(info, "cc.Ref"))
	end
	self.m_tableView:reloadData()		
end

function TreasureView:faceHelpChange(param)
	MyPrint("TreasureView:faceHelpChange", param)
	local dic = param
	if (dic) then
		local fbid = dic:valueForKey("fId"):getCString()
		local count = self.m_friendDatas:count()
		local flag = false
		for i = 0, count - 1, 1 do
			local fbInfo = self.m_friendDatas:objectAtIndex(i)
			local fbInfoId = fbInfo:getProperty("id")
			if (fbid == fbInfoId) then
				fbInfo:setProperty("help", 1)
				flag = true
				break
			end
		end

		if (flag) then
			self.m_data:removeAllObjects()
			self.m_data:addObjectsFromArray(self.m_friendDatas)

			local count = self.m_data:count()
			for i = 0, count - 1, 1 do
				local fbInfo1 = self.m_data:objectAtIndex(i)
				if (fbInfo1:getProperty("help") == 1) then
					for j = 0, i - 1, 1 do
						local fbInfo2 = self.m_data:objectAtIndex(j)
						if (fbInfo2:getProperty("help") == 0) then
							self.m_data:swap(i, j)
							break
						end
					end
				end
			end

			local gapNum = 5 - self.m_data:count()
			if (gapNum <= 0) then gapNum = 1 end

			for i = 0, gapNum - 1, 1 do
				local info = FBFriendInfo:call("create")
				info:setProperty("id", tostring(12241111 + i))
				info:setProperty("name", "")
				info:setProperty("url", "")
				info:setProperty("add", true)
				self.m_data:addObject(tolua.cast(info, "cc.Ref"))
			end

			self.m_tableView:reloadData()
		end
	end
end

function TreasureView:requestShareHandle(param)
	MyPrint("TreasureView:requestShareHandle")
	local callback = function()
		self:showTipHandle()
	end
	performWithDelay(self.m_newtips2, callback, 0.1)
end

function TreasureView:showTipHandle(dt)
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("107081"))
	local p = CCArray:create()
	local d = CCArray:create()
	-- require "game.command.DataRecordCmd"
	-- local cmd = DataRecordCmd.create(OpenPanelType.FB_SHARE_FEED, p, d)
	-- cmd:send()
end

function TreasureView:delayShow( _time  )
	local _fbUid = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERID, "")
	local installFriendsInfo = GlobalData:call("shared"):getProperty("installFriendsInfo")
	MyPrint("_fbUid, installFriendsInfo", _fbUid, installFriendsInfo, self.m_reLoginFb)
	if (installFriendsInfo == "" and _fbUid ~= "") then
		if(self.m_reLoginFb) then

		else
			if (not self.m_requestFb) then
				FBUtiliesInLua:call("getFBFriendList")
				FBUtiliesInLua:call("inviteFriends")
				self.m_requestFb = true
			end
			self.m_reLoginFb = false
		end
	end

	if self.checkFriendSchedule then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkFriendSchedule)	
	end

	local function checkFriends()
		self:checkFriendsData()
	end
	self.checkFriendSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(checkFriends, 1, false)
	self:checkFriendsData(0)
	self.m_friendNode:setVisible(false)

	if (self.m_data:count() <= 0) then
		for i = 0, 4, 1 do
			local info = FBFriendInfo:call("create")
			info:setProperty("id", tostring(12241111 + i))
			info:setProperty("name", "")
			info:setProperty("url", "")
			info:setProperty("add", true)
			self.m_data:addObject(tolua.cast(info, "cc.Ref"))
		end
		self.m_tableView:reloadData()
	end
end

function TreasureView:showFriendNode()
	self.m_friendNode:setVisible(true)
end

function TreasureView:onTouchBegan(x, y)


	if self.rwdData then
		for k,v in ipairs(self.rwdData) do
			local cell = self.m_tableView1:cellAtIndex(k - 1)

			if cell and cell:isTouched(x,y) then

				if cell.itemId then
					local name = CCCommonUtilsForLua:call("getNameById", tostring(cell.itemId))
					local desc = CCCommonUtilsForLua:call("getPropById", tostring(cell.itemId), "description")
					desc = getLang(desc)

					local scale = 1
					if not self.m_descNode then
						self.m_descNode = CommonItemDescNode:call("create", name, desc, false)
						if CCCommonUtilsForLua:isIosAndroidPad() then
							self.m_descNode:setScale(2.4)
							scale = 2.4
						end
					end

					self:addChild(self.m_descNode)
					local p = self:convertToNodeSpace(cc.p(x,y))
					if p.x - self.m_descNode:getContentSize().width * scale / 2 <= 0 then
						p.x = self.m_descNode:getContentSize().width * scale / 2 + 40
					end

					if p.x + self.m_descNode:getContentSize().width * scale  / 2 >= self:getContentSize().width then
						p.x = self:getContentSize().width - self.m_descNode:getContentSize().width * scale  / 2 - 40
					end

					self.m_descNode:setPosition(p)


					return true
				end
			end
		end
	end


	return true
end

function TreasureView:onTouchEnded(x, y)


	if self.m_descNode then
		self.m_descNode:removeFromParent()
		self.m_descNode = nil
	end

	if (tipFlag) then
		tipFlag = false
		self.m_helpBtn:removeChildByTag(999, true)
		self.m_introNode:removeAllChildren()
		return
	end

	if (isTouchInside(self.m_btnLv, x, y) and self.m_btnLv:isVisible() ) then
		self:onLvClick()
	elseif (isTouchInside(self.m_clickRewardArea, x, y) and self.m_timeCount <= 0) then
		local miner = SocialController:call("getInstance"):getProperty("miner")
		local xml_miner = SocialController:call("getInstance"):getProperty("xml_miner")
		--test
		--miner = 10

		if CCCommonUtilsForLua:isFunOpenByKey("treasure") then
			if self.m_xml_miner then
				xml_miner = self.m_xml_miner
			end
		end

		if (miner ~= 0 and miner >= xml_miner) then
			--todo FBMineDigCmd
			GameController:call("getInstance"):call("showWaitInterface")
			require "game.command.FBMineDigCmd"
			local function successCallback(param)
				self:digMineSuccess(param)
			end
			local function failCallback()
				self:digFail()
			end
			local cmd = FBMineDigCmd.create(successCallback, failCallback)
			cmd:send()

			-- SocialController:call("getInstance"):setProperty("miner", 0)
			self.m_timeCount = 4

			local shake3 = CCShake:call("createWithStrength", 0.4, 16, 13)
			self.m_boxNode:stopAllActions()
			self.m_boxNode:runAction(shake3)
			GameController:call("getInstance"):call("showWaitInterface")
		else
			local shake = CCShake:call("createWithStrength", 0.7, 15, 6)
			self.m_loginTipNode:stopAllActions()
			self.m_loginTipNode:runAction(shake)

			local shake2 = CCShake:call("createWithStrength", 0.7, 15, 6)
			self.m_helpTipNode:stopAllActions()
			self.m_helpTipNode:runAction(shake2)
			self.m_timeCount = 1

			local shake3 = CCShake:call("createWithStrength", 0.7, 18, 15)
			self.m_boxNode:stopAllActions()
			self.m_boxNode:runAction(shake3)
		end
	end
end

function TreasureView:digFail(param)
	GameController:call("getInstance"):call("removeWaitInterface")
end

function TreasureView:playRewardAni(_time)
	MyPrint("TreasureView:playRewardAni")
	if (self.playRewardAniSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.playRewardAniSchedule)
	end
	
	if (self.m_mutiGold > 1) then
		local png = string.format("scrifice_hint_%d.png", self.m_mutiGold)
		local spr = CCLoadSprite:call("createSprite", png)
		spr:setScale(1.5)
		self.m_boxEffectNode:addChild(spr)

		local sc3 = cc.ScaleTo:create(0.7, 1, 1.4)
		local sc4 = cc.ScaleTo:create(0.07, 1, 0.8)
		local sc5 = cc.ScaleTo:create(0.06, 1, 1.3)
		local sc6 = cc.ScaleTo:create(0.15, 1, 0.7)
		local sc7 = cc.ScaleTo:create(0.15, 1, 1.1)
		local fadeout = cc.FadeOut:create(0.5)

		local function playParAni()
			self:playParAni()
		end 
		local fun = cc.CallFunc:create(playParAni)
		local sc = cc.Sequence:create(sc3, fun, sc4, sc5, sc6, sc7, cc.DelayTime:create(0.5), fadeout)
		spr:runAction(sc)
	else
		if (self.openRewardViewSchedule) then
			cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.openRewardViewSchedule)
		end

		local function schedule()
			self:openRewardView()
		end
		self.openRewardViewSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(schedule, 1.2, false)
	end	
end

function TreasureView:playParAni()
	for i = 1, 8, 1 do
		local rname = string.format("ScienceOut_%d", i)
		local particle = ParticleController:call("createParticle", rname)
		self.m_boxEffectNode:addChild(particle)
	end

	if (self.m_mutiGold == 10) then
		for i = 1, 4, 1 do
			if (i == 2 or i == 4) then
				--continue
			else
				local resname = string.format("LevelUp_%d", i)
				local particle = ParticleController:call("createParticle", resname)
				self.m_boxEffectNode:addChild(particle)
			end
		end
	end
	if (self.openRewardViewSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.openRewardViewSchedule)
	end

	local function schedule()
		self:openRewardView()
	end
	self.openRewardViewSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(schedule, 1.5, false)
end

function TreasureView:openRewardView(_time)
	if (self.openRewardViewSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.openRewardViewSchedule)
	end
	--todo TreasureRewardView

	if CCCommonUtilsForLua:isFunOpenByKey("treasure") then 
		GCMRewardController:call("getInstance"):call("retReward2", self.m_rewardDic:objectForKey("reward"), true)
	else
		require "game.brotherhood.TreasureRewardView"
		local rewardView = TreasureRewardView:create(self.m_rewardDic)
		PopupViewController:call("addPopupView", rewardView, false, false)
	end
	if (self.checkBaoZangSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkBaoZangSchedule)
	end

	if (self.showCDSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.showCDSchedule)
	end
	local function showCD()
		self:showCD()
	end	
	self.showCDSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(showCD, 2.4, false)
end

function TreasureView:showCD(_time)
	if (self.showCDSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.showCDSchedule)
	end
	local exp = SocialController:call("getInstance"):getProperty("exp")
	local xml_exp = SocialController:call("getInstance"):getProperty("xml_exp")
	local len = exp / xml_exp
	if (len > 1) then len = 1 end
	self.m_progress:setContentSize(CCSizeMake(len * 408, 22))

	local glodMine_fb_k4 = GlobalData:call("shared"):getProperty("glodMine_fb_k4")
	local xml_lv = SocialController:call("getInstance"):getProperty("xml_lv")
	local lv = math.min(glodMine_fb_k4, xml_lv)
	if (lv <= 0) then lv = 1 end
	self.m_lvTxt:setString(getLang("107005", tostring(lv)))
	self.m_lockNode:setVisible(true)
	self.m_boxClose:setVisible(true)
	self.m_boxOpen:setVisible(false)

	if (self.checkBaoZangSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkBaoZangSchedule)
	end

	local function checkTreasure()
		self:checkBaoZang()
	end
	self.checkBaoZangSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(checkTreasure, 1, false)
	self:checkBaoZang(0)
end

function TreasureView:onTouchMoved(x, y)
	-- body
end

function TreasureView:digMineSuccess(dict)
	GameController:call("getInstance"):call("removeWaitInterface")
	self.m_timeCount = 0
	local helpInfo = ""
	self.m_mutiGold = 0
	if (dict) then
		self.m_rewardDic = dict
		self.m_rewardDic:retain()
		
		if (self.m_rewardDic:objectForKey("userMine")) then
			local userMine = self.m_rewardDic:objectForKey("userMine")
			SocialController:call("getInstance"):call("parse", userMine)
		end

		if (self.m_rewardDic:objectForKey("gold")) then
			local goldDic = self.m_rewardDic:objectForKey("gold")
			self.m_mutiGold = goldDic:valueForKey("multiple"):intValue()
		end
	end

	if (self.checkBaoZangSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkBaoZangSchedule)
	end

	self.m_boxClose:setVisible(false)
	self.m_boxOpen:setVisible(true)
	self.m_helpNode:setVisible(false)
	self.m_helpTipNode:setVisible(false)

	local sc1 = cc.ScaleTo:create(0.07, 1, 1.5)
	local sc2 = cc.ScaleTo:create(0.08, 1, 0.8)
	local sc3 = cc.ScaleTo:create(0.05, 1, 1.0)
	local sc = cc.Sequence:create(sc1, sc2, sc3, cc.DelayTime:create(0.15))
	self.m_boxNode:stopAllActions()
	self.m_boxNode:runAction(sc)

	require "game.animation.FBOpenBoxAni"
	local ani = FBOpenBoxAni:create(self.m_mutiGold)
	self:addChild(ani)

	if (self.playRewardAniSchedule) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.playRewardAniSchedule)
	end

	local function playRewardAni()
		self:playRewardAni()
	end
	self.playRewardAniSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(playRewardAni, 0.2, false)

	if CCCommonUtilsForLua:isFunOpenByKey("treasure") then
		local tbl = dictToLuaTable(dict)
		self.m_xml_miner = tonumber(tbl.helper)
		self.m_rewardId = tbl.rewardId
		self:setRewardList()
	end

end