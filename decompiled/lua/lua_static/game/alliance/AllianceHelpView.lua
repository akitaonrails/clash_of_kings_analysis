local FUN_BUILD_STABLE = 402000
local CELL_SIZE = {width = 620, height = 130}
local CELL_SIZE_HD = {width = 1450, height = 330}

local MSG_ALLIACNE_HELP_NUM_CHANGE = "msg_alliance_help_num_change"
local MSG_UPDATE_ALLIANCE_HELP_DATA = "msg_update_alliance_help_data"
local MSG_ALLIACNE_NEW_HELP = "msg_alliance_new_help"
local MSG_ALLIACNE_HELP_ONE_NUM = "msg_alliance_help_one_num"
local ALLIANCE_AL_HELPDATA_BACK = "al.helpdata.back"
local MSG_POPUP_REMOVE = "msg_popup_remove"

local AllianceHelpView = class("AllianceHelpView",
	function()
		return PopupBaseView:create() 
	end
)
AllianceHelpView.__index = AllianceHelpView

local AllianceHelpViewCell = class("AllianceHelpViewCell",
	function()
		return cc.Layer:create()
	end
)
AllianceHelpViewCell.__index = AllianceHelpViewCell

function AllianceHelpView:create()
	local view = AllianceHelpView.new()
	if (view:initView()) then return view end
end

function AllianceHelpView:initView()
	if FunOpenController:isUnlock("alliance_help", true) and self:init(true, 0) then
		self:setIsHDPanel(true)
		CCLoadSprite:call("doResourceByCommonIndex", 8, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "AllianceHelpView_lua.ccbi"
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
		self:setContentSize(node:getContentSize())

		if CCCommonUtilsForLua:call("checkBeIphoneX") then
			self.m_buttonNode:setPositionY(self.m_buttonNode:getPositionY() + Cocos_iPhoneXBottomSpace)
			self.m_infoList:setPositionY(self.m_infoList:getPositionY() + Cocos_iPhoneXBottomSpace)
				
			local listSize = self.m_infoList:getContentSize()
			self.m_infoList:setContentSize(cc.size(listSize.width, listSize.height - Cocos_iPhoneXBottomSpace))
		end
		-- local addHeight = self:getExtendHeight()
		-- local listSize = self.m_infoList:getContentSize()
		-- self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
		-- self.m_infoList:setContentSize(cc.size(listSize.width, listSize.height + addHeight))
		-- self.m_buttonNode:setPositionY(self.m_buttonNode:getPositionY() - addHeight)
		-- self.m_bgNode:setPositionY(self.m_bgNode:getPositionY() - addHeight)

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		-- CCCommonUtilsForLua:call("makeBatchBG", self.m_bgNode, winSize, ccp(0, 0), 1)

		local scrollAreaHeight = self.m_infoList:getContentSize().height
		self.m_tableView = cc.TableView:create(self.m_infoList:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setAnchorPoint(ccp(0, 0))
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		
		local cellH = CELL_SIZE.height
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			cellH = CELL_SIZE_HD.height
		end

		self.m_allianceHelps = {}

		local contentHeight =  cc.size(winSize.width, cellH * #self.m_allianceHelps)
		self.m_tableView:setContentOffset(ccp(0, scrollAreaHeight - contentHeight.height))
		self.m_tableView:setContentSize(contentHeight)
		self.m_infoList:addChild(self.m_tableView)

		CCCommonUtilsForLua:setButtonTitle(self.m_helpAll, getLang("115079"))
		self.m_tipTxt:setString(getLang("115091"))

		local bid = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_STABLE)
		if (bid == 0) then
			self.m_tipTxt:setString(getLang("115676"))
		end
		self.m_tipTxt:setVisible(false)

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		if (playerInfo:call("isInAlliance")) then
			self.m_noAllianeNode:setVisible(false)
			self.m_buttonNode:setVisible(true)

			local cmd = require("game.command.AllianceShowHelpCmd").create()
			cmd:send()

			self:addLoadingAni()
		else
			self.m_buttonNode:setVisible(false)
			self.m_noAllianeNode:setVisible(true)
			self.m_noAllianceTip:setString(getLang("115096"))
			CCCommonUtilsForLua:setButtonTitle(self.m_btnJoin, getLang("115068"))
		end

		self.m_helpAll:setEnabled(false)

		-- require "game.particle.ParticleFireAni"
  -- 		local par = ParticleFireAni:create()
  -- 		self.m_fireNode1:addChild(par)

  -- 		local par2 = ParticleFireAni:create()
  -- 		self.m_fireNode2:addChild(par2) 


		return true
	end

	return false
end

function AllianceHelpView:GetHelpsData(idx)
	local index = idx + 1
	if (index < 1 or idx > #self.m_allianceHelps) then
		return
	else
		return self.m_allianceHelps[index]
	end
end

function AllianceHelpView:scrollViewDidScroll(view)
	local mindy = self.m_tableView:minContainerOffset().y
	local dy = self.m_tableView:getContentOffset().y
	if (dy < mindy) then
		self.m_tableView:setContentOffset(ccp(0, mindy))
	end
end

function AllianceHelpView:cellSizeForTable(table)
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		return CELL_SIZE_HD.width, CELL_SIZE_HD.height
	end

	return CELL_SIZE.width, CELL_SIZE.height
end

function AllianceHelpView:tableCellAtIndex(table, idx)
	local node = AllianceHelpViewCell:create()
	node:bind(self, idx)
	node:setTag(666)
	
	local cell = cc.TableViewCell:create()
	cell:addChild(node)
	return cell
end

function AllianceHelpView:numberOfCellsInTableView(table)
	return #self.m_allianceHelps
end

function AllianceHelpView:openJoinAlliance()
 	PopupViewController:call("removeAllPopupView")
	LuaController:call("openJoinAllianceView")
end

function AllianceHelpView:onHelpBtnClick()
	if (not isIOS()) then
		GlobalData:call("shared"):setProperty("isBind", true)
	end
	FaqHelper:call("showSingleFAQ", "45206")
end

function AllianceHelpView:onClickHellpAll()
	local num = #self.m_allianceHelps
	self.m_helpAll:setEnabled(num > 0)
	if (num <= 0) then return end

	for i = num, 1, -1 do
		local helpInfo = self.m_allianceHelps[i]
		if (helpInfo.stats == 1) then
			table.remove(self.m_allianceHelps, i)
		end
	end

	self.m_tableView:reloadData()

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	allianceInfo:setProperty("helpcount", 0)
	AllianceManager:call("sendHelpAllToServer")
	self.m_tipTxt:setString(getLang("115091"))

	local bid = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_STABLE)
	if (bid == 0) then
		self.m_tipTxt:setString(getLang("115676"))
	end

	self.m_tipTxt:setVisible(#self.m_allianceHelps <= 0)
	self.m_helpAll:setEnabled(false)
	CCSafeNotificationCenter:postNotification(MSG_ALLIACNE_HELP_NUM_CHANGE)
	ActivityController:call("facebookPostMethod", "alliance_help_all")
	-- SocialShareController:call("share", SocialShareTriggerType.eSocialShareTrigger_AlianceHelp)
	--AdjustII:AllianceHelpAll
	local param = {amount = num}
	sendAdjustStatistic("AllianceHelpAll", param)
end

function AllianceHelpView:addLoadingAni()
	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))

	local cSize = self.m_infoList:getContentSize()
	self.m_loadingIcon:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateto1 = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateto1)
	self.m_loadingIcon:runAction(rotateForever)
	self.m_infoList:addChild(self.m_loadingIcon, 1000000)
end

function AllianceHelpView:updateData(param)
	if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if (not playerInfo:call("isInAlliance")) then return end

	self.m_allianceHelps = {}

	local dict = tolua.cast(param, "CCDictionary")
	if (not dict:objectForKey("helps")) then return end

	local members = tolua.cast(dict:objectForKey("helps"), "CCArray")
	local helpCount = 0
	if (members) then
		local count = members:count()
		for i = 0, count - 1 do
			local member = members:objectAtIndex(i)
			local name = member:valueForKey("name"):getCString()
			local itemId = member:valueForKey("itemId"):getCString()
			local allianceId = member:valueForKey("allianceId"):getCString()
			local currentHelp = member:valueForKey("nowcount"):intValue()
			local amount = member:valueForKey("maxcount"):intValue()
			local isValid = member:valueForKey("isValid"):boolValue()
			local level = member:valueForKey("level"):intValue()
			local starNum = member:valueForKey("star"):intValue()
			local progress = member:valueForKey("progress"):intValue()
			local qType = member:valueForKey("qType"):intValue()
			local stats = member:valueForKey("stats"):intValue()
			local helpId = member:valueForKey("helpId"):getCString()
			local senderId = member:valueForKey("senderId"):getCString()
			local pic = member:valueForKey("pic"):getCString()
			local picVer = member:valueForKey("picVer"):intValue()

			if shouldForceChangePic(pic) then pic = "g044" end
			local buildingName = CCCommonUtilsForLua:call("getNameById", itemId)

			local helpInfo = {}
			helpInfo.progress = progress
			helpInfo.name = name
			helpInfo.isValid = isValid
			helpInfo.currentHelp = currentHelp
			helpInfo.amount = amount
			helpInfo.qType = qType
			helpInfo.level = level
			helpInfo.starNum = starNum
			helpInfo.buildingName = buildingName
			helpInfo.senderId = senderId
			helpInfo.allianceId = allianceId
			helpInfo.stats = stats
			helpInfo.helpId = helpId
			helpInfo.pic = pic
			helpInfo.picVer = picVer

			--可以帮别人的
			if (stats == 1) then
				helpCount = helpCount + 1
				self.m_allianceHelps[#self.m_allianceHelps + 1] = helpInfo
			else
				table.insert(self.m_allianceHelps, 1, helpInfo)
			end

		end
	end

	local allianceInfo = playerInfo:getProperty("allianceInfo")
	allianceInfo:setProperty("helpcount", helpCount)
	CCSafeNotificationCenter:postNotification(MSG_ALLIACNE_HELP_NUM_CHANGE)
	self.m_tableView:reloadData()
	self.m_tipTxt:setVisible(#self.m_allianceHelps <= 0)
	self.m_helpAll:setEnabled(helpCount > 0)
end

function AllianceHelpView:addOneHelp(param)
	local member = tolua.cast(param, "CCDictionary")
	if not member then return end

	local name = member:valueForKey("name"):getCString()
	local itemId = member:valueForKey("itemId"):getCString()
	local allianceId = member:valueForKey("allianceId"):getCString()
	local currentHelp = member:valueForKey("nowcount"):intValue()
	local amount = member:valueForKey("maxcount"):intValue()
	local isValid = member:valueForKey("isValid"):boolValue()
	local level = member:valueForKey("level"):intValue()
	local starNum = member:valueForKey("star"):intValue()
	local qType = member:valueForKey("qType"):intValue()
	local helpId = member:valueForKey("helpId"):getCString()
	local senderId = member:valueForKey("senderId"):getCString()
	local pic = member:valueForKey("pic"):getCString()
	local picVer = member:valueForKey("picVer"):intValue()

	if shouldForceChangePic(pic) then pic = "g044" end

	local stats = 0
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local uid = playerInfo:getProperty("uid")
	if (senderId ~= uid) then
		stats = 1
	else
		stats = 0
	end

	local buildingName = CCCommonUtilsForLua:call("getNameById", itemId)

	local helpInfo = {}
	helpInfo.progress = 0
	helpInfo.name = name
	helpInfo.isValid = isValid
	helpInfo.currentHelp = currentHelp
	helpInfo.amount = amount
	helpInfo.qType = qType
	helpInfo.level = level
	helpInfo.starNum = starNum
	helpInfo.buildingName = buildingName
	helpInfo.senderId = senderId
	helpInfo.allianceId = allianceId
	helpInfo.stats = stats
	helpInfo.helpId = helpId
	helpInfo.pic = pic
	helpInfo.picVer = picVer

	if (stats == 1) then
		self.m_allianceHelps[#self.m_allianceHelps + 1] = helpInfo
	else
		table.insert(self.m_allianceHelps, 1, helpInfo)
	end
	self.m_tableView:reloadData()
	self.m_tipTxt:setVisible(#self.m_allianceHelps <= 0)

	local num = #self.m_allianceHelps
	local helpCount = 0
	for i = 1, num do
		local helpInfo = self.m_allianceHelps[i]
		if helpInfo.stats == 1 then
			helpCount = helpCount + 1
		end
	end

	self.m_helpAll:setEnabled(helpCount > 0)
end

function AllianceHelpView:removeOneHelp(param)
	local strHelpId = tolua.cast(param, "CCString")
	if not strHelpId then return end

	local helpId = strHelpId:getCString()
	local count = #self.m_allianceHelps
	for i = 1, count do
		local helpInfo = self.m_allianceHelps[i]
		if (helpInfo.helpId == helpId and helpInfo.stats == 1) then
			table.remove(self.m_allianceHelps, i)
			break
		end
	end

	self.m_tableView:reloadData()
	self.m_tipTxt:setVisible(#self.m_allianceHelps <= 0)

	local count = #self.m_allianceHelps
	local helpCount = 0
	for i = 1, count do
		local helpInfo = self.m_allianceHelps[i]
		if helpInfo.stats == 1 then
			helpCount = helpCount + 1
		end
	end

	self.m_helpAll:setEnabled(helpCount > 0)
end

function AllianceHelpView:updateHelpData(param)
	local dict = tolua.cast(param, "CCDictionary")
	if (dict and dict:objectForKey("helpId")) then
		local helpId = dict:valueForKey("helpId"):getCString()
		local count = #self.m_allianceHelps
		for i = 1, count do
			local helpInfo = self.m_allianceHelps[i]
			if helpInfo.helpId == helpId then
				local current = dict:valueForKey("nowCount"):intValue()
				if helpInfo.amount > current then
					helpInfo.currentHelp = current
				elseif helpInfo.stats == 1 then
					table.remove(self.m_allianceHelps, i) --不是自己的，当前值等于最大值时删除
				end
				break
			end
		end

		self.m_tableView:reloadData()
		self.m_tipTxt:setVisible(#self.m_allianceHelps <= 0)

		local count = #self.m_allianceHelps
		local helpCount = 0
		for i = 1, count do
			local helpInfo = #self.m_allianceHelps[i]
			if helpInfo.stats == 1 then
				helpCount = helpCount + 1
			end
		end

		self.m_helpAll:setEnabled(helpCount > 0)
		CCSafeNotificationCenter:postNotification(MSG_ALLIACNE_HELP_NUM_CHANGE)
	end
end

function AllianceHelpView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.m_titleTxt:setString(getLang("115077"))

	local function callback1(pObj) self:removeOneHelp(pObj) end
	local function callback2(pObj) self:addOneHelp(pObj) end
	local function callback3(pObj) self:updateHelpData(pObj) end
	local function callback4(pObj) self:updateData(pObj) end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	local handler4 = self:registerHandler(callback4)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_UPDATE_ALLIANCE_HELP_DATA)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_ALLIACNE_NEW_HELP)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_ALLIACNE_HELP_ONE_NUM)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, ALLIANCE_AL_HELPDATA_BACK)
end

function AllianceHelpView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_UPDATE_ALLIANCE_HELP_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_ALLIACNE_NEW_HELP)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_ALLIACNE_HELP_ONE_NUM)
	CCSafeNotificationCenter:unregisterScriptObserver(self, ALLIANCE_AL_HELPDATA_BACK)
end

function AllianceHelpView:onCleanup()
	if (IsQuitGame() == false) then
		CCSafeNotificationCenter:postNotification(MSG_POPUP_REMOVE, CCString:create(tostring(3)))
	end
end


---------------------AllianceHelpViewCell----------------------

function AllianceHelpViewCell:create()
	local node = AllianceHelpViewCell.new()
	if node:initNode() then return node end
end

function AllianceHelpViewCell:initNode()
	local proxy = cc.CCBProxy:create()
	local ccbUri = "AllianceHelpViewCell_lua.ccbi"
	local node =  CCBReaderLoad(ccbUri, proxy, self)

	self:addChild(node)
	self:setContentSize(node:getContentSize())

	CCCommonUtilsForLua:setButtonTitle(self.m_helpBtn, getLang("115078"))

	return true
end

function AllianceHelpViewCell:onHelpClick()
	local helpInfo = self:GetHelpData()
	if (helpInfo == nil) then return end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local helperName = playerInfo:getProperty("name")

	local cmd = require("game.command.AllianceRenderHelpCmd").create(helpInfo.helpId)
	cmd:send()

	self.m_helpBtn:setEnabled(false)

	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local helpcount = allianceInfo:getProperty("helpcount")
	if (helpcount -1 <= 0) then
		allianceInfo:setProperty("helpcount", 0)
	else
		allianceInfo:setProperty("helpcount", helpcount - 1)
	end

	CCSafeNotificationCenter:postNotification(MSG_ALLIACNE_HELP_NUM_CHANGE)
	CCSafeNotificationCenter:postNotification(MSG_UPDATE_ALLIANCE_HELP_DATA, CCString:create(helpInfo.helpId))
end

function AllianceHelpViewCell:GetHelpData()
	if (self.m_sfHelpView and self.m_helpIdx) then
		return self.m_sfHelpView:GetHelpsData(self.m_helpIdx)
	else
		return
	end
end

function AllianceHelpViewCell:bind(allianceHelpView, idx)
	self.m_sfHelpView = allianceHelpView
	self.m_helpIdx = idx

	local helpInfo = self:GetHelpData()
	if helpInfo == nil then return end

	if (helpInfo.qType == QueueType.TYPE_BUILDING) then
		local building_Miracle_open = FunBuildController:call("getInstance"):getProperty("building_Miracle_open")
		if (building_Miracle_open) then
			if helpInfo.level > 30 then
				local process = math.floor(helpInfo.progress / 10 + 1)
				if (progress >= 1 and progress <= 10) then
					self.m_descTxt:setString(getLang("115943", tostring(helpInfo.starNum + 1), helpInfo.buildingName, tostring(process)))
				else
					self.m_descTxt:setString(getLang("160031", tostring(helpInfo.starNum + 1), helpInfo.buildingName))
				end
			else
				self.m_descTxt:setString(getLang("115082", tostring(helpInfo.level), helpInfo.buildingName))
			end
		else
			self.m_descTxt:setString(getLang("115082", tostring(helpInfo.level), helpInfo.buildingName))
		end
	elseif (helpInfo.qType == QueueType.TYPE_SCIENCE) then
		self.m_descTxt:setString(getLang("115080", helpInfo.buildingName))
	elseif (helpInfo.qType == QueueType.TYPE_FORGE) then
		self.m_descTxt:setString(getLang("115080", helpInfo.buildingName))
	elseif (helpInfo.qType == QueueType.TYPE_HOSPITAL) then
		self.m_descTxt:setString(getLang("115081"))
	elseif (helpInfo.qType == 19) then
		self.m_descTxt:setString(getLang("123692"))
	--此表已被删除
	-- elseif (helpInfo.qType >= 200) then
	-- 	--todo
	-- 	local helpInfos = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "alliancehelp"))

	else
		self.m_descTxt:setString(string.format("type%d", helpInfo.qType))
	end

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		setMaxScaleXByWidth(self.m_descTxt, 800)
	else
		setMaxScaleXByWidth(self.m_descTxt, 380)
	end
	self.m_picNode:removeAllChildren()

	local portrait = nil
	if (helpInfo.pic == "" or helpInfo.pic == "0") then
		portrait = CCLoadSprite:call("createSprite", "g044.png", CCLoadSpriteType_HEAD_ICON)
	else
		local pic = helpInfo.pic .. ".png"
		portrait = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType_HEAD_ICON)
	end

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		CCCommonUtilsForLua:setSpriteMaxSize(portrait, 200, false)
	else
		CCCommonUtilsForLua:setSpriteMaxSize(portrait, 95, false)
	end

	self.m_picNode:addChild(portrait)

	local m_headImgNode = HFHeadImgNode:call("create")
	if (CCCommonUtilsForLua:call("isUseCustomPic", helpInfo.picVer)) then
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			m_headImgNode:call("initHeadImgUrl2", self.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", helpInfo.senderId, helpInfo.picVer), 1.0, 200, true)
		else
			m_headImgNode:call("initHeadImgUrl2", self.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", helpInfo.senderId, helpInfo.picVer), 1.0, 95, true)
		end
	end
	self.m_nameLabel:setString(helpInfo.name)

	local str = getLang("115078") .. " " .. tostring(helpInfo.currentHelp) .. "/" .. tostring(helpInfo.amount)
	self.m_progressTxt:setString(str)

	local len = helpInfo.currentHelp / helpInfo.amount
	len = math.min(len, 1)
	len = math.max(len, 0)
	self.m_progress:setPreferredSize(cc.size(286 * len, 16))

	if (helpInfo.stats == 1) then
		self.m_helpBtn:setVisible(true)
	else
		self.m_helpBtn:setVisible(false)
	end
end

function AllianceHelpViewCell:getRealTxt(para)
	local helpInfo = self:GetHelpData()
	if allianceInfo == nil then return "" end

	if (para == "buildingName") then
		return helpInfo.buildingName
	elseif (para == "level") then
		return tostring(helpInfo.level)
	elseif (para == "amount") then
		return tostring(helpInfo.amount)
	else
		return helpInfo.name
	end
end

return AllianceHelpView