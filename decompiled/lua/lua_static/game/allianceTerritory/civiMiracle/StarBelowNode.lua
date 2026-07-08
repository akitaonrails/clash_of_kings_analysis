local StarBelowNode = class("StarBelowNode",
	function()
		return cc.Node:create()
	end
)

local iconWidth = 50

function StarBelowNode:create(starType, id)
	local node = StarBelowNode.new()
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleStarNode_below_ui"):create(node)
	if node:initNode(starType, id) then
		return node
	end
end

function StarBelowNode:initNode(starType, id)
	self.starType = starType or ALLIANCE_STAR_TYPE
	self.id = id
	self.civiManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
	self.cmdHelper = require("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper")
	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_addButton, getLang("250059"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_giveButton, getLang("250057"))

	self.ui.m_miracleNode:setVisible(true)

	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.m_miracleNode:setScale(0.6)
		self.ui.m_miracleNode:setPositionY(200)
	else
		self.ui.m_miracleNode:setScale(0.8)
		self.ui.m_miracleNode:setPositionY(210)
	end

	local miraclePath = string.format("wonder_%d_3_blur.png", self.civiManager.civiType)
	local miracleSp = CCLoadSprite:createSprite(miraclePath)
	miracleSp:setScale(0.18)
	self.ui.m_btnNode:addChild(miracleSp)

	local pointIndex = atoi(self.civiManager.pointIndex)
	if pointIndex > 0 then
		local pos = WorldController:call("getPointByIndex", pointIndex)
		local location = string.format("%d:%d", pos.x, pos.y)
		self.ui.m_btnTxt:setString(location)
	end

	return true
end

function StarBelowNode:setMiracleNodeVisible(visible)
	self.ui.m_miracleNode:setVisible(visible)
end

function StarBelowNode:onMiracleBtnClick()
	local pointIndex = atoi(self.civiManager.pointIndex)
	if pointIndex > 0 then
		WorldController:call("getInstance"):setProperty("openTargetIndex", pointIndex)

		local point = WorldController:call("getPointByIndex", pointIndex)
		if SceneController:call("getCurrentSceneId") == 11 then
			WorldMapView:call("gotoTilePoint", point)
		else
			local posIndex = WorldController:call("getIndexByPoint", point)
			SceneController:call("gotoScene", 11, false, true, pointIndex)
		end
		PopupViewController:call("forceClearAll", true)
	end
end

function StarBelowNode:showHand()
	self.hand = CCLoadSprite:createSprite('UI_hand.png')
	self.hand:setAnchorPoint(cc.p(0.5, 0.5))
	--self.hand:setRotation(90)
	local move1 = cc.MoveBy:create(0.5, cc.p(-20, -20))
	local move2 = cc.MoveBy:create(0.5, cc.p(20, 20))
	local seq = cc.Sequence:create(move1, move2)
	self.hand:runAction(cc.RepeatForever:create(seq))

	local x, y = self.ui.m_miracleNode:getPosition()
	local par = self.ui.m_miracleNode:getParent()
	self.hand:setPosition(x + 88, y + 88)
	par:addChild(self.hand)

	return self.hand
end

function StarBelowNode:refreshNode()
	self:removeWaitInterface()
	self:onEnterFrame()

	if self.starType == ALLIANCE_STAR_TYPE then
		self:setAlliNode()
	else
		self:setSoloNode()
	end	
end

function StarBelowNode:setStarTypeAndId(starType, id)
	self.starType = starType
	self.id = id
	self:refreshNode()
end

function StarBelowNode:setAlliNode()
	local stars = self.civiManager.getStarsByType(self.starType)
	local star = stars[self.id]
	if star == nil then return end

	self.canDonate = true
	self.ui.m_selfNode:setVisible(false)
	self.ui.m_allNode:setVisible(true)
	self.ui.m_aPhysNode:removeAllChildren()
	self.ui.m_getAlliNode1:setVisible(false)
	self.ui.m_getAlliNode2:setVisible(false)

	local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "desc")
	self.ui.m_aPhysLabel:setString(getLang(desc))

	local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "icon")
	local pType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "type"))
	if icon ~= "" then
		local icon = CCLoadSprite:createSprite(icon .. ".png")
		self.ui.m_aPhysNode:addChild(icon)

		if pType == SOLO_SKILL_STAR or pType == ALLI_SKILL_STAR then
			CCCommonUtilsForLua:setSpriteMaxSize(icon, 66, false)
		end
	end

	--非技能
	if pType == PROPERTY_STAR then
		local value = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "value")
		local value_type = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "value_type"))
		local slots = splitString(value, ";")
		local value = 0
		if #slots > 0 then value = atoi(slots[1]) end
		local valueStr = "+"
		if value_type == 0 then
			valueStr = valueStr .. string.format("%.1f%%", value)
		elseif value_type == 1 then
			valueStr = valueStr .. value
		end
		self.ui.m_aPhysNumLabel:setString(valueStr)
		self.ui.m_aPhysLabel:setDimensions(180, 50)
	else
		self.ui.m_aPhysNumLabel:setString("")
		self.ui.m_aPhysLabel:setDimensions(380, 50)
	end

	
	local np = atoi(star.np)
	local mp = atoi(star.mp)
	local percent = 0
	if mp ~= 0 then
		percent = np / mp
		percent = percent > 1 and 1 or percent
	end

	local scaleTo = cc.ScaleTo:create(0.2, percent, 1)
	self.ui.m_proSprite:stopAllActions()
	self.ui.m_proSprite:runAction(scaleTo)
	self.ui.m_proLabel:setString(CC_CMDITOA(np) .. "/" .. CC_CMDITOA(mp))

	local allianceres = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "allianceres")
	local slots = splitString(allianceres, "|")
	if #slots == 1 then
		self.ui.m_alliNode1:setVisible(true)
		self.ui.m_alliNode2:setVisible(false)
	else
		self.ui.m_alliNode1:setVisible(true)
		self.ui.m_alliNode2:setVisible(true)
	end

	local resTypes = {}
	local resNums = {}
	for index, value in ipairs(slots) do
		local st = splitString(value, ";")
		if #st == 2 then
			resTypes[#resTypes + 1] = st[1]
			resNums[#resNums + 1] = st[2]
		end
	end

	self.alliRes = {}
	for index = 1, #resTypes do
		local resType = atoi(resTypes[index]) 
		local resNum = atoi(resNums[index])

		local iconNode = self.ui["m_resNode" .. index]
		local numLabel = self.ui["m_resLabel" .. index]

		local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")

		if iconNode and numLabel then
			local resIcon = CCCommonUtilsForLua:call("getResourceIconByType", resType)
			local sp = CCLoadSprite:createSprite(resIcon)
			iconNode:removeAllChildren()
			iconNode:addChild(sp)
			CCCommonUtilsForLua:setSpriteMaxSize(sp, iconWidth, false)

			table.insert(self.alliRes, resType)

			local ownNum = 0
			if resType == WorldResourceType.Sandstone then
				ownNum = resourceInfo:getProperty("sandstone")
			elseif resType == WorldResourceType.Carbite then
				ownNum = resourceInfo:getProperty("carbite")
			elseif resType == WorldResourceType.Marble then
				ownNum = resourceInfo:getProperty("marble")
			elseif resType == WorldResourceType.Granite then
				ownNum = resourceInfo:getProperty("granite")
			elseif resType == WorldResourceType.Limestone then
				ownNum = resourceInfo:getProperty("limestone")
			end

			--numLabel:setString(CC_CMDITOA(resNum) .. "/" .. CC_CMDITOA(ownNum))
			numLabel:setString(CC_ITOA_K(ownNum) .. "/" .. CC_ITOA_K(resNum))

			if resNum > ownNum then
				self.canDonate = false
				numLabel:setColor(cc.c3b(255, 0, 0))
				if self.ui["m_getAlliNode" .. index] then self.ui["m_getAlliNode" .. index]:setVisible(true) end
			else
				numLabel:setColor(cc.c3b(34, 252, 255))
				if self.ui["m_getAlliNode" .. index] then self.ui["m_getAlliNode" .. index]:setVisible(false) end
			end
		end
	end

	self.ui.m_specialTxt:setVisible(true)
	self.ui.m_specialTxt:setString("")
	Dprint("star.lv, star.maxLv", star.lv, star.maxLv)
	if atoi(star.lv) == atoi(star.maxLv) then
		self.ui.m_giveButton:setVisible(false)
		self.ui.m_progressNode:setVisible(false)
		self.ui.m_specialTxt:setString(getLang("221094"))
		self.ui.m_alliNode1:setVisible(false)
		self.ui.m_alliNode2:setVisible(false)
	else
		local canUpgrade = self:getCanUpgrade()
		self.ui.m_giveButton:setVisible(canUpgrade)
		self.ui.m_cdTimeLabel:setVisible(canUpgrade)
		self.ui.m_progressNode:setVisible(true)
	end
end

function StarBelowNode:getCanUpgrade()
	local stars = self.civiManager.getStarsByType(self.starType)
	local star = stars[self.id]
	if star == nil then return false end

	local check 
	check = function(id)
		local ret = false
		if atoi(stars[id].lv) > 0 then ret = true end

		if self.starType == SOLO_STAR_TYPE then
			local pType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", id, "type"))
			if ret and pType == ALLI_SKILL_STAR then
				ret = false
				local before = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", id, "before")
				local slots = splitString(before, ";")
				for index = 1, #slots do
					if check(slots[index]) then
						ret = true
						break
					end
				end
			end
		end

		return ret
	end

	local before = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "before")
	if before == "30433100" then
		return true
	else
		local slots = splitString(before, ";")
		for index, value in ipairs(slots) do
			if stars[value] and check(value) then
				return true
			end
		end
	end

	return false
end

function StarBelowNode:setSoloNode( )
	local stars = self.civiManager.getStarsByType(self.starType)
	local star = stars[self.id]
	if star == nil then return end

	self.ui.m_selfNode:setVisible(true)
	self.ui.m_allNode:setVisible(false)
	self.ui.m_physUpLabel:setVisible(true)
	self.ui.m_getNode1:setVisible(false)
	self.ui.m_getNode2:setVisible(false)
	self.ui.m_physNode:removeAllChildren()

	self.canUpgrade = true

	local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "desc")
	self.ui.m_physLabel:setString(getLang(desc))

	local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "icon")
	local pType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "type"))
	if icon ~= "" then
		local icon = CCLoadSprite:createSprite(icon .. ".png")
		self.ui.m_physNode:addChild(icon)

		if pType == SOLO_SKILL_STAR or pType == ALLI_SKILL_STAR then
			CCCommonUtilsForLua:setSpriteMaxSize(icon, 66, false)
		end
	end

	--属性星象
	if pType == PROPERTY_STAR then
		local value = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "value")
		local value_type = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "value_type"))
		local slots = splitString(value, ";")
		local value = 0
		if #slots > 0 then value = atoi(slots[1]) end
		local valueStr = "+"
		local upStr = "+"
		if value_type == 0 then
			valueStr = valueStr .. string.format("%.1f%%", value * atoi(star.lv))
			upStr = upStr .. string.format("%.1f%%", value)
		elseif value_type == 1 then
			valueStr = valueStr .. (value * atoi(star.lv))
			upStr = upStr .. value
		end
		self.ui.m_physNumLabel:setString(valueStr)
		self.ui.m_physUpLabel:setString(upStr)
		self.ui.m_physLabel:setDimensions(160, 50)
	else
		self.ui.m_physLabel:setDimensions(380, 50)
		self.ui.m_physNumLabel:setString("")
		self.ui.m_physUpLabel:setString("")
	end	

	local item = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", self.id, "item")

	local slots = splitString(item, "|")
	if #slots == 1 then
		self.ui.m_itemNode1:setVisible(true)
		self.ui.m_itemNode2:setVisible(false)
	else
		self.ui.m_itemNode1:setVisible(true)
		self.ui.m_itemNode2:setVisible(true)
	end

	local items = {}
	local itemNums = {}
	for index, value in ipairs(slots) do
		local st = splitString(value, ";")
		if #st == 2 then
			items[#items + 1] = st[1]
			itemNums[#itemNums + 1] = st[2]
		end
	end

	for index = 1, #items do
		local itemId = atoi(items[index]) 
		local num = atoi(itemNums[index])

		local iconNode = self.ui["m_iconNode" .. index]
		local numLabel = self.ui["m_numLabel" .. index]
		if iconNode and numLabel then
			CCCommonUtilsForLua:call("createGoodsIcon", itemId, iconNode, CCSizeMake(iconWidth, iconWidth))
			iconNode:removeChildByTag(GOODS_BG_TAG)

			local tinfo = ToolController:call("getToolInfoForLua", itemId)
			if tinfo then
				local itemCnt = tinfo:call("getCNT")
				local costCnt = self.civiManager.getItemCostNum(SOLO_STAR_TYPE, num)
				--numLabel:setString(CC_CMDITOA(costCnt) .. "/" .. CC_CMDITOA(itemCnt))
				numLabel:setString(CC_ITOA_K(itemCnt) .. "/" .. CC_ITOA_K(math.floor(costCnt)))

				if costCnt > itemCnt then
					self.canUpgrade = false
					numLabel:setColor(cc.c3b(255, 0, 0))
					if self.ui["m_getNode" .. index] then self.ui["m_getNode" .. index]:setVisible(true) end
				else
					numLabel:setColor(cc.c3b(34, 252, 255))
					if self.ui["m_getNode" .. index] then self.ui["m_getNode" .. index]:setVisible(false) end
				end
			end
		end
	end

	local finalMaxLv = atoi(self.civiManager.allianceStars[self.id].maxLv)

	self.ui.m_specialTxt:setVisible(true)
	self.ui.m_specialTxt:setString("")

	if atoi(star.lv) == finalMaxLv then
		self.ui.m_addButton:setVisible(false)
		self.ui.m_physUpLabel:setVisible(false)
		self.ui.m_specialTxt:setString(getLang("221094"))
		self.ui.m_itemNode1:setVisible(false)
		self.ui.m_itemNode2:setVisible(false)
	elseif atoi(star.lv) == atoi(star.maxLv) and atoi(star.lv) > 0 then
		self.ui.m_addButton:setVisible(false)
		self.ui.m_physUpLabel:setVisible(false)
		self.ui.m_specialTxt:setString(getLang("221094"))
		self.ui.m_itemNode1:setVisible(false)
		self.ui.m_itemNode2:setVisible(false)
	elseif atoi(star.maxLv) == 0 then
		self.ui.m_addButton:setVisible(true)
		self.ui.m_specialTxt:setString(getLang("221092"))
		self.ui.m_physUpLabel:setVisible(true)
		self.ui.m_itemNode1:setVisible(false)
		self.ui.m_itemNode2:setVisible(false)
		self.gotoTag = true
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_addButton, getLang("221093"))
	else
		self.gotoTag = false
		local canUpgrade = self:getCanUpgrade()
		self.ui.m_addButton:setVisible(canUpgrade)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_addButton, getLang("250059"))
	end

end

function StarBelowNode:onEnterFrame( dt )
	if self.starType == ALLIANCE_STAR_TYPE then
		local stars = self.civiManager.getStarsByType(self.starType)
		local star = stars[self.id]
		if star == nil then return end

		local cdTime = self.civiManager.cdTime
		local cdHours = self.civiManager.cdHours
		if cdTime and cdHours then
			local now = GlobalData:call("getTimeStamp")
			local restTime = cdTime - now
			if restTime > 0 and atoi(star.lv) ~= atoi(star.maxLv) then
				self.ui.m_cdTimeLabel:setString(format_time(restTime))
				local btnVisible = self.ui.m_giveButton:isVisible()
				self.ui.m_cdTimeLabel:setVisible(btnVisible)
				if restTime > self.civiManager.cdHours * 60 * 60 then
					self.cdDone = false
					self.ui.m_cdTimeLabel:setColor(cc.c3b(255, 0, 0))
				else
					self.cdDone = true
					self.ui.m_cdTimeLabel:setColor(cc.c3b(34, 252, 255))
				end
			else
				self.cdDone = true
				self.ui.m_cdTimeLabel:setVisible(false)
			end
		else
			self.ui.m_cdTimeLabel:setVisible(false)
		end
	else
		self.ui.m_cdTimeLabel:setVisible(false)
	end
end

function StarBelowNode:removeWaitInterface()
    if self.m_waitInterface then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
end

function StarBelowNode:onEnter( ... )
	self:refreshNode()

    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))

    local function callback1() self:refreshNode() end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "civiMiracle.refreshStar")

	local function callback2() self:onEnterFrame() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "civiMiracle.donateCDD")
end

function StarBelowNode:onExit( ... )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.refreshStar")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.donateCDD") 
end

function StarBelowNode:onAddButtonClick()
	if self.gotoTag then
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(self.id), "starId")
		dict:setObject(CCString:create(tostring(ALLIANCE_STAR_TYPE)), "starType")
		CCSafeNotificationCenter:postNotification("civiMiracle.showStarMap", dict)
		return
	end

	if self.canUpgrade == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("164457"))
		return
	end

	self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_addButton)
	self.cmdHelper.upgradeStar(self.starType, self.id)
end

function StarBelowNode:onCostCDDonate(gold)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if gold > playerInfo:getProperty("gold") then
		YesNoDialog:call("gotoPayTips")
	else
		self.cmdHelper.clearCd()
	end
end

function StarBelowNode:onGiveButtonClick()
	if self.canDonate == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115163"))
		return
	end

	if self.cdDone == false then
		local lastTime = self.civiManager.cdTime - GlobalData:call("getTimeStamp")
		local time2gold = self.civiManager.time2gold or 500
		local gold = math.max(lastTime / time2gold, 1)
		local function callback() self:onCostCDDonate(gold) end
		local func = cc.CallFunc:create(callback)
		YesNoDialog:call("showButtonAndGold", getLang("115802"), func, getLang("115809"), gold)
		return
	end

	--加入联盟的时间小于24小时，不能捐献
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	local joinTime = allianceInfo:getProperty("joinTime")
	local passTime = worldTime - joinTime
	local secondsPerDay = 24 * 60 * 60
	if passTime < secondsPerDay then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("221099"))
		return
	end

	self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_giveButton)
	self.cmdHelper.upgradeStar(self.starType, self.id)
end

function StarBelowNode:onGetBtn1Click( ... )
	CCSafeNotificationCenter:postNotification("civiMiracle.showSacrifice")
end

function StarBelowNode:onGetBtn2Click( ... )
	CCSafeNotificationCenter:postNotification("civiMiracle.showSacrifice")
end

function StarBelowNode:onGetAlliBtn1Click( ... )
	local view = Drequire("game.CommonPopup.UseResToolView"):create(self.alliRes[1])
	PopupViewController:addPopupInView(view)
end

function StarBelowNode:onGetAlliBtn2Click( ... )
	local view = Drequire("game.CommonPopup.UseResToolView"):create(self.alliRes[2])
	PopupViewController:addPopupInView(view)
end

function StarBelowNode:onQijishiBtnClick( ... )
    local monthCardData = MonthCardController.getInstance():getSpecialMonthCardInfo()
    if monthCardData then
    	local view = Drequire("game.WelfareIntegrate.monthCard.MonthCardSpecialView"):create(monthCardData)
		PopupViewController:addPopupView(view)
    end
end

function StarBelowNode:setQijishiNodeState( state )
	--奇迹石月卡入口
	if MonthCardController.getInstance():checkSpecialMonthCardOpen() and state then
    	self.ui.node_qijishi:setVisible(true)
		-- self.ui.txt_qijishi:setString(getLang("9000049"))
		if self.ui.node_qijishi:getChildByTag(1) then
			self.ui.node_qijishi:removeChildByTag(1)
	    end
		if self.ui.node_qijishi:getChildByTag(2) then
			self.ui.node_qijishi:removeChildByTag(2)
	    end
		local bg = CCLoadSprite:createSprite("qijishi_FREE.png")
		bg:setTag(1)
		-- bg:setScale(0.5)
		bg:setPositionY(-50)
        self.ui.node_qijishi:addChild(bg)

        if self.civiManager.isQIJISHICanReward() then
			local redSpot = CCLoadSprite:createSprite("mail_unread_Icon.png")
			redSpot:setTag(2)
			redSpot:setPositionY(25)
			redSpot:setPositionX(25)
			redSpot:setScale(0.5)
	        self.ui.node_qijishi:addChild(redSpot)
	    end

    else
        self.ui.node_qijishi:setVisible(false)
    end
end

return StarBelowNode