local AllianceScienceDonateView = class("AllianceScienceDonateView",
	function()
		return PopupBaseView:create() 
	end
)
AllianceScienceDonateView.__index = AllianceScienceDonateView

local MSG_SCIENCE_DONATE = "msg_science_donate"

function AllianceScienceDonateView:create(scienceId)
	local view = AllianceScienceDonateView.new()
	if view:initView(scienceId) then return view end
end

function AllianceScienceDonateView:initView(scienceId)
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)
		self:call("setModelLayerTouchPriority", 2)
		self.m_scienceId = scienceId or 0
		self.m_canDonate = true

		CCLoadSprite:call("doResourceByCommonIndex", 7, true) --加载common资源

		local proxy = cc.CCBProxy:create()
		local ccbUri = "AllianceScienceDonateView_lua.ccbi"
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

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)

		local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
		local info = sMap[self.m_scienceId]
		self.m_nameLabel:setString(getLang("115801")) 

		local icon = info:getProperty("icon") .. ".png"
		local iconSpr = CCLoadSprite:call("createSprite", icon)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 130, true)
		self.m_iconNode:removeAllChildren()
		self.m_iconNode:addChild(iconSpr)

		self.m_noticeLabel:setString(getLang("115805"))
		self.m_get1Label:setString(getLang("102148"))
		self.m_get2Label:setString(getLang("102148"))
		self.m_get3Label:setString(getLang("102148"))

		local dx = 80
		local width1 = self.m_get1Label:getContentSize().width
		local width2 = self.m_get2Label:getContentSize().width
		local width3 = self.m_get3Label:getContentSize().width

		if (width1 > dx) then
			local sx = dx / width1
			self.m_get1Label:setScaleX(sx)
		end

		if (width2 > dx) then
			local sx = dx / width2
			self.m_get2Label:setScaleX(sx)
		end

		if (width3 > dx) then
			local sx = dx / width3
			self.m_get3Label:setScaleX(sx)
		end

		local finishTime = info:getProperty("finishTime")
		local worldTime = GlobalData:call("shared"):call("getWorldTime")
		local level = info:getProperty("level")
		local maxLv = info:getProperty("maxLv")
		local curStar = info:getProperty("curStar")
		local sumStars = info:getProperty("sumStars")
		local currentPro = info:getProperty("currentPro")
		local needPro = info:getProperty("needPro")

		if (finishTime > worldTime or level == maxLv or 
			(curStar == sumStars and currentPro >= needPro)) then
			self.m_shortNode:setVisible(true)
			self.m_longNode:setVisible(false)

			local name = info:getProperty("name")
			self.m_nameLabel:setString(getLang(name))

			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() - 224)
			else
				self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() - 150)
			end
		else
			self.m_shortNode:setVisible(false)
			self.m_longNode:setVisible(true)
		end

		self.m_curDonate = currentPro
        self.m_sumDonate = needPro
        self.m_endDonate = currentPro
        self.m_preDonate = 1

        local scienceId = info:getProperty("scienceId")
        local des = info:getProperty("des")
        local destip = CCCommonUtilsForLua:call("getPropById", tostring(scienceId), "destip")
        self.m_desLabel:setString(getLang(des))
        self.m_curLabel:setString(getLang("115803"))

        if (not CCCommonUtilsForLua:isIosAndroidPad()) then
        	setMaxScaleXByWidth(self.m_curLabel, 200.0)
        else
        	local fw = self.m_curLabel:getContentSize().width
        	if (fw > 362.0) then --防爆框
        		self.m_curLabel:setScaleX(362 / fw)
        	end
        end

        local para2 = info:getProperty("para2")
        self.m_curNumLabel:setString(getLang(destip, para2))

        if (not CCCommonUtilsForLua:isIosAndroidPad()) then
        	setMaxScaleXByWidth(self.m_curNumLabel, 55.0)
        else
        	local fw = self.m_curNumLabel:getContentSize().width
        	if (fw > 110.0) then --防爆框
        		self.m_curNumLabel:setScaleX(110 / fw)
        	end
        end

        self.m_nextLabel:setString(getLang("115804"))

        if (not CCCommonUtilsForLua:isIosAndroidPad()) then
        	setMaxScaleXByWidth(self.m_nextLabel, 200.0)
        else
        	local fw = self.m_nextLabel:getContentSize().width
        	if (fw > 362.0) then --防爆框
        		self.m_nextLabel:setScaleX(362 / fw)
        	end
        end

        local nextPara2 = info:getProperty("nextPara2")
        self.m_nextNumLabel:setString(getLang(destip, nextPara2))
        if (not CCCommonUtilsForLua:isIosAndroidPad()) then
        	setMaxScaleXByWidth(self.m_nextNumLabel, 55.0)
        else
        	local fw = self.m_nextNumLabel:getContentSize().width
        	if (fw > 110.0) then --防爆框
        		self.m_nextNumLabel:setScaleX(110 / fw)
        	end
        end

        self.m_starBar = CCStarBar:call("createStarBar", sumStars)
        self.m_starNode:addChild(tolua.cast(self.m_starBar, "cc.Node"))

        self.m_clipNode = CCClipNode:call("create", 500, 60)
    	self.m_clipNode = tolua.cast(self.m_clipNode, "cc.Node")
    	self.m_clipNode:setAnchorPoint(ccp(0, 0))

    	if (CCCommonUtilsForLua:call("isFlip")) then
    		self.m_clipNode:setScaleX(-1)
    		self.m_clipNode:setAnchorPoint(ccp(1, 0))
    	end

    	self.m_clipBarNode:addChild(self.m_clipNode)

    	local bar = CCLoadSprite:call("createSprite", "VIP_jingdutiao.png")
    	bar:setAnchorPoint(ccp(0, 0))
    	bar:setPosition(ccp(0, 0))
    	bar:setScaleX(0.8)
    	self.m_clipNode:addChild(bar)

    	local bar1 = CCLoadSprite:call("createSprite", "VIP_jingdutiao.png")
    	bar1:setFlipX(true)
    	bar1:setAnchorPoint(ccp(0, 0))
    	bar1:setPosition(ccp(216, 0))
    	bar1:setScaleX(0.8)
    	self.m_clipNode:addChild(bar1)

    	self:updateInfo()

    	local level = info:getProperty("level")
		local maxLv = info:getProperty("maxLv")
		local sumStars = info:getProperty("sumStars")
    	if (level == maxLv) then
    		self.m_nextLabel:setString("")
    		self.m_nextNumLabel:setString("")
    		self.m_starBar:call("setProgress", sumStars, 1, true)
    	end

    	local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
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

    return false
end

function AllianceScienceDonateView:setFromTreeCell()
	local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = sMap[self.m_scienceId]
	local isRecommended = info:getProperty("isRecommended")
	local finishTime = info:getProperty("finishTime")
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	local level = info:getProperty("level")
	local maxLv = info:getProperty("maxLv")
	local curStar = info:getProperty("curStar")
	local sumStars = info:getProperty("sumStars")
	local currentPro = info:getProperty("currentPro")
	local needPro = info:getProperty("needPro")

	if (isRecommended == false and ((finishTime > worldTime) or level == maxLv
			or (curStar == sumStars and currentPro >= needPro))) then

	else
		self.m_longNode:setVisible(true)
		self.m_shortNode:setVisible(false)
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_longNodeBg:setPreferredSize(cc.size(1109, 950))
			self.m_longNodeBg:setContentSize(cc.size(1109, 950))
			self.m_longNodeBg0:setPreferredSize(cc.size(1140, 1120))
			self.m_longNodeBg0:setContentSize(cc.size(1140, 1120))
			self.m_longNodeBottom:setPositionY(self.m_longNodeBottom:getPositionY() + 280)

			local touchNodeSize = self.m_longTouchNode:getContentSize()
			self.m_longTouchNode:setContentSize(cc.size(touchNodeSize.width, touchNodeSize.height - 280))
			self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() - 140)
		else
			self.m_longNodeBg:setPreferredSize(cc.size(552, 520))
			self.m_longNodeBg:setContentSize(cc.size(552, 520))
			self.m_longNodeBg0:setPreferredSize(cc.size(570, 610))
			self.m_longNodeBg0:setContentSize(cc.size(570, 610))
			self.m_longNodeBottom:setPositionY(self.m_longNodeBottom:getPositionY() + 200)

			local touchNodeSize = self.m_longTouchNode:getContentSize()
			self.m_longTouchNode:setContentSize(cc.size(touchNodeSize.width, touchNodeSize.height - 200))
			self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() - 100)
		end

		self.m_guideNode:setVisible(true)
		self.m_selNode1:setVisible(false)
		self.m_selNode2:setVisible(false)
		self.m_selNode3:setVisible(false)
		self.m_coolNode:setVisible(false)

		if (isRecommended) then
			self.m_btn0Label:setString(getLang("cancel_btn_label"))
		else
			self.m_btn0Label:setString(getLang("115842"))
		end
	end
end

function AllianceScienceDonateView:onClickBtn0()
	local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = sMap[self.m_scienceId]
	local isRecommended = info:getProperty("isRecommended")
	if (isRecommended) then
		local cmd = require("game.command.RecScienceAllianceCmd").create(0, tostring(self.m_scienceId))
		cmd:send()
	else
		local cnt = ScienceController:call("getRecommendedSciCnt")
		if (cnt >= 2) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("115861"))
			return
		end

		local cmd = require("game.command.RecScienceAllianceCmd").create(1, tostring(self.m_scienceId))
		cmd:send()
	end

	self:closeSelf()
end

function AllianceScienceDonateView:updateInfo(obj)
	self:onRefreshData()
end

function AllianceScienceDonateView:scheduleUpdate()
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function AllianceScienceDonateView:unscheduleUpdate()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function AllianceScienceDonateView:onEnter()
	local function callback1(pObj) self:onRefreshData(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_SCIENCE_DONATE)
	self:scheduleUpdate()
end

function AllianceScienceDonateView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_SCIENCE_DONATE)
	self:unscheduleUpdate()
	if self.onPlayTextS then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.onPlayTextS)
		self.onPlayTextS = nil
	end
end

function AllianceScienceDonateView:onCleanup()
	-- body
end

function AllianceScienceDonateView:onTouchBegan(x, y)
	return true
end

function AllianceScienceDonateView:onTouchEnded(x, y)
	if (self.m_longNode:isVisible()) then
		if (self.m_selNode1:isVisible() and isTouchInside(self.m_touch1Node, x, y)) then
			return
		elseif (self.m_selNode2:isVisible() and isTouchInside(self.m_touch2Node, x, y)) then
			return
		elseif (self.m_selNode3:isVisible() and isTouchInside(self.m_touch3Node, x, y)) then
			return
		elseif (isTouchInside(self.m_longTouchNode, x, y)) then
			return
		end
	end

	if (self.m_shortNode:isVisible() and isTouchInside(self.m_shortTouchNode, x, y)) then
		return
	end

	PopupViewController:call("removePopupView", self)
end

function AllianceScienceDonateView:onClickBtn1()
	self:onSendDonate(1)
end

function AllianceScienceDonateView:onClickBtn2()
	self:onSendDonate(2)
end

function AllianceScienceDonateView:onClickBtn3()
	self:onSendDonate(3)
end

function AllianceScienceDonateView:onEnterFrame(dt)
	local curTime = GlobalData:call("shared"):call("getWorldTime")
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local donateAvailable = allianceInfo:getProperty("donateAvailable")
	local donateCDTime = allianceInfo:getProperty("donateCDTime")
	local joinTime = allianceInfo:getProperty("joinTime")
	local lastTime = donateCDTime - curTime
	local EndonateTime = curTime - joinTime
	local alliance_science_k3 = GlobalData:call("shared"):getProperty("alliance_science_k3")
	local alliance_science_k6 = GlobalData:call("shared"):getProperty("alliance_science_k6")
	local isfirstJoin = playerInfo:getProperty("isfirstJoin")
	
	if (EndonateTime < alliance_science_k3 and isfirstJoin == 0) then
		self.m_coolNode:setVisible(true)
		self.m_coolTimeLabel:setString(format_time(alliance_science_k3 - EndonateTime))
		self.m_coolTimeLabel:setColor(cc.c3b(255, 0, 0))
	elseif (lastTime > 0) then
		self.m_coolNode:setVisible(true)
		self.m_coolTimeLabel:setString(format_time(lastTime))

		if (lastTime >= alliance_science_k6 or donateAvailable == 0) then
			self.m_coolTimeLabel:setColor(cc.c3b(255, 0, 0))
		end
	else
		self.m_coolTimeLabel:setColor(cc.c3b(34, 252, 255))
		allianceInfo:setProperty("donateAvailable", 1)
		self.m_coolNode:setVisible(false)
	end
end

function AllianceScienceDonateView:onRefreshData(obj)
	if (not self.m_canDonate) then return end

	self.m_donate1Label:setColor(cc.c3b(255, 255, 255))
	self.m_donate2Label:setColor(cc.c3b(255, 255, 255))
	self.m_donate3Label:setColor(cc.c3b(255, 255, 255))
	self.m_btn1:setEnabled(true)
	self.m_btn2:setEnabled(true)
	self.m_btn3:setEnabled(true)

	local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = sMap[self.m_scienceId]
	local lowDonateNum = info:getProperty("lowDonateNum")
	local lowContribute = info:getProperty("lowContribute")
	local lowProgress = info:getProperty("lowProgress")
	local lowRes = info:getProperty("lowRes")

	self.m_donate1Label:setString(CC_CMDITOA(lowDonateNum))
	self.m_con1Label:setString(tostring(lowContribute))
	self.m_pro1Label:setString(CC_CMDITOA(lowProgress))
	self.m_resIcon1:removeAllChildren()

	local icon1 = CCCommonUtilsForLua:call("getResourceIconByType", lowRes)
	local iconSpr1 = CCLoadSprite:call("createSprite", icon1)
	self.m_resIcon1:addChild(iconSpr1)

	local enough = CCCommonUtilsForLua:call("isEnoughResourceByType", lowRes, lowDonateNum)
	if (not enough) then
		self.m_donate1Label:setColor(cc.c3b(255, 0, 0))
	end

	local midDonateNum = info:getProperty("midDonateNum")
	local midContribute = info:getProperty("midContribute")
	local midProgress = info:getProperty("midProgress")
	self.m_donate2Label:setString(CC_CMDITOA(midDonateNum))
	self.m_con2Label:setString(tostring(midContribute))
	self.m_pro2Label:setString(CC_CMDITOA(midProgress))
	self.m_resIcon2:removeAllChildren()

	local midRes = info:getProperty("midRes")
	local icon2 = CCCommonUtilsForLua:call("getResourceIconByType", midRes)
	local iconSpr2 = CCLoadSprite:call("createSprite", icon2)
	self.m_resIcon2:addChild(iconSpr2)

	local highDonateNum = info:getProperty("highDonateNum")
	local highContribute = info:getProperty("highContribute")
	local highProgress = info:getProperty("highProgress")

	self.m_donate3Label:setString(CC_CMDITOA(highDonateNum))
	self.m_con3Label:setString(tostring(highContribute))
	self.m_pro3Label:setString(CC_CMDITOA(highProgress))
	self.m_resIcon3:removeAllChildren()

	local highRes = info:getProperty("highRes")
	local icon3 = CCCommonUtilsForLua:call("getResourceIconByType", highRes)
	local iconSpr3 = CCLoadSprite:call("createSprite", icon3)
	self.m_resIcon3:addChild(iconSpr3)

	local currentPro = info:getProperty("currentPro")
	local needPro = info:getProperty("needPro")
	local curStar = info:getProperty("curStar")
	local sumStars = info:getProperty("sumStars")

	local tmpWidth = currentPro * 436 / needPro
	self.m_clipNode:setContentSize(cc.size(tmpWidth, 60))

	if (not CCCommonUtilsForLua:isIosAndroidPad()) then
		self.m_jianTouSpr:setPositionX(-145 + (curStar - 1) * 65)
	else
		self.m_jianTouSpr:setPositionX(-310 + (curStar -1) * 130)
	end
	self.m_barLabel:setString(CC_CMDITOA(currentPro) .. "/" .. CC_CMDITOA(needPro))

	local level = info:getProperty("level")
	local maxLv = info:getProperty("maxLv")
	if (level ~= maxLv) then
		if (currentPro >= needPro and curStar == sumStars) then
			self.m_starBar:call("setProgress", curStar, currentPro, true)
		else
			self.m_starBar:call("setProgress", curStar, currentPro)
		end
	end

	self.m_btn2:setEnabled(true)
	self.m_donate2Label:setColor(cc.c3b(169,149,101))
	self.m_pro2Label:setColor(cc.c3b(169,149,101))
	self.m_resIcon22:setColor(cc.c3b(255,255,255))
	iconSpr2:setColor(cc.c3b(255,255,255))

	self.m_btn3:setEnabled(true)
	self.m_donate3Label:setColor(cc.c3b(169,149,101))
	self.m_pro3Label:setColor(cc.c3b(169,149,101))
	self.m_resIcon23:setColor(cc.c3b(255,255,255))
	iconSpr3:setColor(cc.c3b(255,255,255))

	local enough = CCCommonUtilsForLua:call("isEnoughResourceByType", midRes, midDonateNum)
	if (not enough) then
		self.m_donate1Label:setColor(cc.c3b(255, 0, 0))
	end

	local enough = CCCommonUtilsForLua:call("isEnoughResourceByType", highRes, highDonateNum)
	if (not enough) then
		self.m_donate1Label:setColor(cc.c3b(255, 0, 0))
	end

	local midAvailable = info:getProperty("midAvailable")
	local highAvailable = info:getProperty("highAvailable")
	if (midAvailable == 0 and highAvailable == 0) then --只显示1
		self.m_selNode1:setVisible(true)
		self.m_btn2:setEnabled(false)
		self.m_donate2Label:setColor(cc.c3b(166, 166, 166))
		self.m_donate2Label:setString(getLang("115831"))

		iconSpr2:setColor(cc.c3b(166, 166, 166))
		iconSpr2:setVisible(false)
		self.m_btn3:setEnabled(false)
		self.m_donate3Label:setColor(cc.c3b(166, 166, 166))
		self.m_donate3Label:setString(getLang("115831"))

		iconSpr3:setColor(cc.c3b(166, 166, 166))
		iconSpr3:setVisible(false)
	elseif (midAvailable == 0 and highAvailable == 1) then--只显示1,3
		self.m_selNode1:setVisible(true)
		self.m_selNode3:setVisible(true)
		self.m_btn2:setEnabled(false)
		self.m_donate2Label:setColor(cc.c3b(166, 166, 166))
		self.m_donate2Label:setString(getLang("115831"))

		iconSpr2:setColor(cc.c3b(166, 166, 166))
		iconSpr2:setVisible(false)
	elseif (midAvailable == 1 and highAvailable == 0) then--只显示1,2
		self.m_selNode1:setVisible(true)
		self.m_selNode2:setVisible(true)
		self.m_btn3:setEnabled(false)
		self.m_donate3Label:setColor(cc.c3b(166, 166, 166))
		self.m_donate3Label:setString(getLang("115831"))

		iconSpr3:setColor(cc.c3b(166, 166, 166))
		iconSpr3:setVisible(false)
	else
		self.m_selNode1:setVisible(true)
		self.m_selNode2:setVisible(true)
		self.m_selNode3:setVisible(true)
	end

	self:onEnterFrame(0)
end

function AllianceScienceDonateView:onCostCDDonate()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local donateCDTime = allianceInfo:getProperty("donateCDTime")
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	local alliance_science_k4 = GlobalData:call("shared"):getProperty("alliance_science_k4")
	local lastTime = donateCDTime - worldTime
	local gold = math.max(lastTime / alliance_science_k4, 1)
	if (gold <= playerInfo:getProperty("gold")) then
		ScienceController:call("costCDDonate")
	else
		YesNoDialog:call("gotoPayTips")
	end
end

function AllianceScienceDonateView:onSendDonate(_type)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if (serverType >= ServerType.SERVER_BATTLE_FIELD) then
		YesNoDialog:show(getLang("138064")) 
		return
	end

	if (CCCommonUtilsForLua:call("isKuaFuWangZhan")) then
		MyPrint("Brooks was here")
		YesNoDialog:show(getLang("170048"))
		return
	end

	if (not self.m_canDonate) then return end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	local joinTime = allianceInfo:getProperty("joinTime")
	local passTime = worldTime - joinTime
	local alliance_science_k3 = GlobalData:call("shared"):getProperty("alliance_science_k3")
	local isfirstJoin = playerInfo:getProperty("isfirstJoin")
	if (passTime < alliance_science_k3 and isfirstJoin == 0) then --加入联盟的时间小于24小时，不能捐献
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115164"))
		return
	end

	local donateAvailable = allianceInfo:getProperty("donateAvailable")
	local donateCDTime = allianceInfo:getProperty("donateCDTime")

	if (donateAvailable == 0) then --不可以捐
		local lastTime = donateCDTime - worldTime
		local alliance_science_k4 = GlobalData:call("shared"):getProperty("alliance_science_k4")
		local gold = math.max(lastTime / alliance_science_k4, 1)
		local function callback() self:onCostCDDonate() end
		local func = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("showButtonAndGold", getLang("115802"), func, getLang("115809"), gold)
		dialog = tolua.cast(dialog, "cc.Node")
		dialog:setPositionY(dialog:getPositionY() + 200)
		return
	end

	local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local info = sMap[self.m_scienceId]
	local donateNum = 0
	local resType = -1
	local pro = 0
	local contrb = 0
	if (_type == 1) then
		donateNum = info:getProperty("lowDonateNum")
		resType = info:getProperty("lowRes")
		pro = info:getProperty("lowProgress")
		contrb = info:getProperty("lowContribute")
	elseif (_type == 2) then
		donateNum = info:getProperty("midDonateNum")
		resType = info:getProperty("midRes")
		pro = info:getProperty("midProgress")
		contrb = info:getProperty("midContribute")
	elseif (_type == 3) then
		donateNum = info:getProperty("highDonateNum")
		resType = info:getProperty("highRes")
		pro = info:getProperty("highProgress")
		contrb = info:getProperty("highContribute")
	end

	self.m_curDonate = info:getProperty("currentPro")
	self.m_endDonate = self.m_curDonate + pro
	self.m_sumDonate = info:getProperty("needPro")
	self.m_preDonate = math.max(math.ceil(pro / 10), 1)
	--CCCommonUtilsForLua:call("flyHint", "Contribution_icon.png", "", getLang("115808", tostring(contrb), tostring(contrb)), 3, 100)
	if (donateNum <= 0) then 
		return
	else
		local enough = CCCommonUtilsForLua:call("isEnoughResourceByType", resType, donateNum)
		if (enough) then
			self.m_btn1:setEnabled(false)
			self.m_btn2:setEnabled(false)
			self.m_btn3:setEnabled(false)

			self:onPlayDonate()
			ScienceController:call("startDonate", self.m_scienceId, _type)

			--todo
			local node = CCCommonUtilsForLua:call("flyHint", "Contribution_icon.png", "", getLang("115808", tostring(contrb), tostring(contrb)), 3, 600)
			node = tolua.cast(node, "cc.Node")
			node:setPositionY(node:getPositionY() + 500)

			local currentPro = info:getProperty("currentPro")
			local needPro = info:getProperty("needPro")
			if (currentPro + pro >= needPro) then --捐满了
				PopupViewController:call("removePopupView", self)
			end
		else
			if (resType == WorldResourceType.Wood or resType == WorldResourceType.Food
				or resType == WorldResourceType.Stone or resType == WorldResourceType.Iron) then
				GlobalData:call("shared"):setProperty("alscience_lackres", true)
				local view = require("game.CommonPopup.UseResToolView"):create(resType)
				PopupViewController:addPopupInView(view)
				PopupViewController:call("removePopupView", self)
			elseif (resType == WorldResourceType.Gold) then
				PopupViewController:call("removeAllPopupView")
				YesNoDialog:call("gotoPayTips")
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("115163"))
			end
		end
	end
end

function AllianceScienceDonateView:onPlayDonate()
	self.m_canDonate = false

	if self.onPlayTextS then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.onPlayTextS)
		self.onPlayTextS = nil
	end
	local function updatefunc(dt) self:onPlayText(dt) end 
	self.onPlayTextS = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 0, false)

	local node = cc.Node:create()
	self:addChild(node)
	local function callback() self:onHideDonate() end
	performWithDelay(node, callback, 0.6)
end

function AllianceScienceDonateView:onPlayText(_time)
	if (self.m_curDonate >= self.m_endDonate) then
		self.m_curDonate = self.m_endDonate
		if self.onPlayTextS then
			cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.onPlayTextS)
			self.onPlayTextS = nil
		end
	else
		self.m_curDonate = self.m_curDonate + self.m_preDonate
	end

	self.m_barLabel:setString(CC_CMDITOA(self.m_curDonate) .. "/" .. CC_CMDITOA(self.m_sumDonate))

	local tmpWidth = self.m_curDonate * 436 / self.m_sumDonate
	self.m_clipNode:setContentSize(cc.size(tmpWidth, 60))
end

function AllianceScienceDonateView:onHideDonate(dt)
	self.m_canDonate = true
	self:onRefreshData()
end

return AllianceScienceDonateView
