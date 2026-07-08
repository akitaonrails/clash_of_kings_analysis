--[[ 
	庇护所
 ]]
local Glory6NewArmyCureView = class("Glory6NewArmyCureView", function() return PopupBaseView:create() end )
Glory6NewArmyCureView.__index = Glory6NewArmyCureView

local Glory6NewArmyCureCell = class("Glory6NewArmyCureCell", function() return cc.Layer:create() end )
Glory6NewArmyCureCell.__index = Glory6NewArmyCureCell

local TYPE_NEWARMY_CURE = 18

local CURE_WITH_NONE = 0
local CURE_WITH_TIME_GOLD = 1
local CURE_WITH_RES_GOLD = 2

local glory6Manager = require("game.Glory6.Glory6Manager")

local CURE_NUM_CHANGE = "cure.num.change"

------------------Glory6NewArmyCureView------------------
function Glory6NewArmyCureView:create(buildId)
	local view = Glory6NewArmyCureView.new()
	if (view:initView(buildId)) then return view end
end

function Glory6NewArmyCureView:initView(buildId)
	if self:init(true, 0) then
		CCLoadSprite:call("doResourceByCommonIndex", 204, true)

		self:setIsHDPanel(true)
		self.m_buildId = buildId
		self.m_buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", buildId)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "Glory6NewArmyCureView.ccbi"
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
		self:call("changeBGMaxHeight", self.m_buildBG)
		self:setContentSize(node:getContentSize())

		local buildName = self.m_buildInfo:getProperty("name")
		local buildLevel = self.m_buildInfo:getProperty("level")
		local title = getLang(buildName) .. " " .. getLang("102272", buildLevel)

		self:setTitleName(title)
		self.m_yesSprite:setVisible(false)

		local dh = self:call("getExtendHeight")
		local originSize = self.m_listContainer:getContentSize()
		self.m_listContainer:setContentSize(cc.size(originSize.width, originSize.height + dh))
		self.m_downNode:setPositionY(self.m_downNode:getPositionY() - dh)

		local temp = self.m_renderBG:getContentSize()
		temp.height = temp.height + dh
		self.m_renderBG:setContentSize(temp)
		self.m_buildBG:setPositionY(self.m_buildBG:getPositionY() - dh / 2)

		self.m_healthLabel:setString(getLang("5000077"))
		self.m_healInstantBtnText:setString(getLang("5000095"))
		setMaxScaleXByWidth(self.m_healInstantBtnText, 240)
		self.m_selText:setString(getLang("102145"))
		self.m_selectLabel:setString(getLang("102145"))
		self.m_goldText:setString("0")
		self.m_noJnjureTxt:setString(getLang("5000076"))
		self.m_noJnjureTxt:setVisible(false)

		self.m_data = {}
		self.m_tableView = cc.TableView:create(self.m_listContainer:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_listContainer:addChild(self.m_tableView)
		
		self.m_orgTitleY = self.m_troopText:getPositionY()
		self.m_orgListY = self.m_listContainer:getPositionY()
		self.m_orgHeight = self.m_listContainer:getContentSize().height

		self.m_woodTouch = false
		self.m_foodTouch = false
		self.m_ironTouch = false
		self.m_stoneTouch = false
		self.m_itemTouch = false
		self.m_selectAll = false

		local newBgHeight = self.m_buildBG:getContentSize().height
		local bgCount = math.floor((newBgHeight - 80) / 100 + 1)
		for i = 0, bgCount, 1 do
			local pic = CCLoadSprite:call("createSprite", "technology_09.png")
			pic:setAnchorPoint(ccp(0, 0))
			self.m_bgNode:addChild(pic)
			pic:setPositionY(-i * 100)
			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				pic:setScaleX(2.4)
			end
		end

		self.m_needNode:setVisible(true)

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

function Glory6NewArmyCureView:cellSizeForTable(table)
	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		return 1410, 245
	end

	return 610, 140
end

function Glory6NewArmyCureView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end

	local cell = table:dequeueCell()
	local weakInfo = self.m_data[idx + 1]
	if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(weakInfo) end
	else
		local node = Glory6NewArmyCureCell:create(weakInfo)
		node:setTag(666)
		
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function Glory6NewArmyCureView:numberOfCellsInTableView(table)
	return #self.m_data
end

function Glory6NewArmyCureView:onEnter()
	local function callback1(pObj) self:refreshView(pObj) end
	local function callback2(pObj) self:refreshView(pObj) end
	local function callback3(pObj) self:refreshView(pObj) end
	local function callback4(pObj) self:gotoMainCity(pObj) end
	local function callback5(pObj) self:refreshCureNum(pObj) end

	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	local handler4 = self:registerHandler(callback4)
	local handler5 = self:registerHandler(callback5)
	
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, ARMY_NUM_CHANGE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_QUEUE_REMOVE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_QUEUE_ADD)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, "glory6.close.cure")
	CCSafeNotificationCenter:registerScriptObserver(self, handler5, CURE_NUM_CHANGE)

	self:refreshView()
	self.m_selectAll = false
end

function Glory6NewArmyCureView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, ARMY_NUM_CHANGE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_QUEUE_REMOVE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_QUEUE_ADD)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "glory6.close.cure")
	CCSafeNotificationCenter:unregisterScriptObserver(self, CURE_NUM_CHANGE)
end

function Glory6NewArmyCureView:onCleanup()

end

function Glory6NewArmyCureView:onTouchBegan(x, y)
	if (isTouchInside(self.m_woodTouchNode, x, y) and self.m_woodTouch) then
		return true
	elseif (isTouchInside(self.m_foodTouchNode, x, y) and self.m_foodTouch) then
		return true
	elseif (isTouchInside(self.m_ironTouchNode, x, y) and self.m_ironTouch) then
		return true
	elseif (isTouchInside(self.m_stoneTouchNode, x, y) and self.m_stoneTouch) then
		return true
	elseif (isTouchInside(self.m_itemTouchNode, x, y) and self.m_itemTouch) then
		return true
	end
 
	return false
end

function Glory6NewArmyCureView:onTouchEnded(x, y)
	local resType = -1
	if (isTouchInside(self.m_woodTouchNode, x, y) and self.m_woodTouch) then
		resType = WorldResourceType.Wood
	elseif (isTouchInside(self.m_foodTouchNode, x, y) and self.m_foodTouch) then
		resType = WorldResourceType.Food
	elseif (isTouchInside(self.m_ironTouchNode, x, y) and self.m_ironTouch) then
		resType = WorldResourceType.Iron
	elseif (isTouchInside(self.m_stoneTouchNode, x, y) and self.m_stoneTouch) then
		resType = WorldResourceType.Stone
	elseif (isTouchInside(self.m_itemTouchNode, x, y) and self.m_itemTouch) then
		self:openGetFineIronWayView()
		return 
	end

	if (resType > 0) then
		local view = require("game.CommonPopup.UseResToolView"):create(resType)
		PopupViewController:addPopupInView(view)
	end
end

function Glory6NewArmyCureView:openGetFineIronWayView()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:addPopupView(ItemGetMethodView:create(211508))
end

function Glory6NewArmyCureView:onSelectClick()
	if #self.m_data <= 0 then return end

	self.m_yesSprite:setVisible(not self.m_yesSprite:isVisible())

	if (not self.m_selectAll) then
		local total = glory6Manager.getCureSoilderWeakNum(true)--全部
		self.m_tableView:reloadData()
		self.m_selectAll = true
	else
		local total = glory6Manager.getCureSoilderWeakNum(false) --清零
		self.m_tableView:reloadData()
		self.m_selectAll = false
	end
end

function Glory6NewArmyCureView:onClickWoodIcon()
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Wood)
	PopupViewController:addPopupInView(view)
end

function Glory6NewArmyCureView:onClickFoodIcon()
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Food)
	PopupViewController:addPopupInView(view)
end

function Glory6NewArmyCureView:onClickIronIcon()
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Iron)
	PopupViewController:addPopupInView(view)
end

function Glory6NewArmyCureView:onClickStoneIcon()
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Stone)
	PopupViewController:addPopupInView(view)
end

function Glory6NewArmyCureView:onClickItemIcon()
	self:openGetFineIronWayView()
end

function Glory6NewArmyCureView:onAllClick()
	if #self.m_data <= 0 then return end

	self.m_yesSprite:setVisible(not self.m_yesSprite:isVisible())

	if (self.m_yesSprite:isVisible()) then
		local count = #self.m_data
		for i = 1, count, 1 do
			local weakInfo = self.m_data[i]
			weakInfo.prepareToCure = weakInfo.weakNum
		end
	else
		self:resetCureNum()
	end
	self.m_tableView:reloadData()
end

function Glory6NewArmyCureView:resetCureNum()
	local count = #self.m_data
	for i = 1, count, 1 do
		local weakInfo = self.m_data[i]
		weakInfo.prepareToCure = 0
	end

	if self.m_instantBtn then
		self.m_instantBtn:setEnabled(false)
	end

	if self.m_healthBtn then
		self.m_healthBtn:setEnabled(false)
	end
end

function Glory6NewArmyCureView:gotoMainCity(pObj)
	PopupViewController:call("removePopupView", self)
end

function Glory6NewArmyCureView:onInstantClick()
	self:cure(CURE_WITH_TIME_GOLD)
end

function Glory6NewArmyCureView:onHealthClick()
	self:cure(CURE_WITH_NONE)
end

function Glory6NewArmyCureView:checkEnoughFineIron()
	local needItem = 0
	for i = 1, #self.m_data, 1 do
		local weakInfo = self.m_data[i]
		local armyId = weakInfo.id
		local num = weakInfo.prepareToCure		
		needItem = needItem + glory6Manager.getCureItem(armyId, num)
	end

	local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508)
	local total_fine_iron = toolInfo:call("getCNT")
	return needItem <= total_fine_iron
end

function Glory6NewArmyCureView:cure(cureType)
	if (not self:checkEmptyQuene()) then
		CCCommonUtilsForLua:call("flyText", getLang("102152")) --提示队列已满
		return
	end

	if (not self:checkEnoughFineIron()) then
		local function callback() self:openGetFineIronWayView() end
		local callfunc = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("show", getLang("5000090"), callfunc, 0) --精铁不足
		dialog:call("setYesButtonTitle", getLang("105086"))
		return
	end

	local foodNum = 0
	local woodNum = 0
	local ironNum = 0
	local stoneNum = 0
	local totalNum = 0

	local count = #self.m_data
	for i = 1, count, 1 do
		local weakInfo = self.m_data[i]
		local id = weakInfo.id
		local num = weakInfo.prepareToCure
		foodNum = foodNum + glory6Manager.getCureFood(id, num)
		ironNum = ironNum + glory6Manager.getCureIron(id, num)
		woodNum = woodNum + glory6Manager.getCureWood(id, num)
		stoneNum = stoneNum + glory6Manager.getCureStone(id, num)
		totalNum = totalNum + num
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalFood = resourceInfo:call("totalFood")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")

	if (totalFood >= foodNum and totalWood >= woodNum
			and totalStone >= stoneNum and totalIron >= ironNum
				and totalNum > 0 and cureType == CURE_WITH_NONE) then

		self:sendCommand(CURE_WITH_NONE)
	elseif (cureType == CURE_WITH_TIME_GOLD) then
		local goldNum = atoi(self.m_goldText:getString())
		if (not CCCommonUtilsForLua:call("isLackOfGold", goldNum)) then
			self:instantCure()
		else
			YesNoDialog:call("gotoPayTips")
		end
	else
		local needWood = 0
		local needFood = 0
		local needSilver = 0
		local needStone = 0
		local needIron = 0
		local useGold = 0

		local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
		local totalFood = resourceInfo:call("totalFood")
		local totalWood = resourceInfo:call("totalWood")
		local totalStone = resourceInfo:call("totalStone")
		local totalIron = resourceInfo:call("totalIron")

		if (woodNum > totalWood) then
			needWood = woodNum - totalWood
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
		end

		if (stoneNum > totalStone) then
			needStone = stoneNum - totalStone
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
		end

		if (ironNum > totalIron) then
			needIron = ironNum - totalIron
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
		end

		if (foodNum > totalFood) then
			needFood = foodNum - totalFood
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
		end

		local function confirm() self:confirmCallback() end
        local handler = self:registerHandler(confirm) 
	  	local view = ConfirmDialogView:call("createForLua", needFood, needWood, needIron, needStone, needSilver, useGold, handler, "", getLang("5000077"))
        PopupViewController:call("addPopupView", view)
    end
end

function Glory6NewArmyCureView:confirmCallback()
	local count = #self.m_data
	dump(self.m_data, "self.m_data")
	local cureList = {}
	for i = 1, count, 1 do
		local weakInfo = self.m_data[i]
		local armyId = weakInfo.id
		local num = weakInfo.prepareToCure
		if num > 0 then
			cureList[#cureList + 1] = armyId .. ";" .. tostring(num)
		end
	end

	local armys = table.concat(cureList, "|")

	local command = require("game.command.Glory6CureWeaknessCmd").create(armys, CURE_WITH_RES_GOLD)
	command:send()

	if (self:getParent()) then
		self:resetCureNum()
		self.m_tableView:reloadData()
	end
end

function Glory6NewArmyCureView:checkEmptyQuene()
	local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
	local qInfo = allQueuesInfo[TYPE_NEWARMY_CURE]
	local ret = true
	if qInfo then
		local curTime = qInfo:call("getTime")
		local finishTime = qInfo:getProperty("finishTime")
		if (finishTime > curTime) then
			ret = false
		end
	end

	return ret
end

function Glory6NewArmyCureView:instantCure()
	self:sendCommand(CURE_WITH_TIME_GOLD)
end

function Glory6NewArmyCureView:sendCommand(cureType)
	MyPrint("Glory6NewArmyCureView:sendCommand", cureType)
	local count = #self.m_data
	dump(self.m_data, "self.m_data")
	local cureList = {}
	for i = 1, count, 1 do
		local weakInfo = self.m_data[i]
		local armyId = weakInfo.id
		local num = weakInfo.prepareToCure
		if num > 0 then
			cureList[#cureList + 1] = armyId .. ";" .. tostring(num)
		end
	end

	local armys = table.concat(cureList, "|")

	if sizen(cureList) > 0 then
		dump(cureList, "sendCommand")
		MyPrint("cureType, armys", cureType, armys)
		local command = require("game.command.Glory6CureWeaknessCmd").create(armys, cureType)
		command:send()
	end
end

function Glory6NewArmyCureView:refreshView()
	self:generateArr()
	self:setNumText()
	self.m_tableView:reloadData()
	self:refreshCureNum()
	self.m_noJnjureTxt:setVisible(#self.m_data <= 0)
end

function Glory6NewArmyCureView:generateArr()
	self.m_data = glory6Manager.getWeakListData()
end

function Glory6NewArmyCureView:setNumText()
	local currentNum = glory6Manager.getWeakTotalNum()

	local total = glory6Manager.getCureCapacity()
	self.m_troopText:setString(getLang("5000078") .. CC_CMDITOA(currentNum) .. "/" .. CC_CMDITOA(total))

	if (currentNum > total) then
		currentNum = total
	end

	if (currentNum == 0) then
		self.m_allBtn:setEnabled(false)
		self.m_instantBtn:setEnabled(false)
		self.m_healthBtn:setEnabled(false)
		self.m_goldText:setString("0")
		self.m_selectBtn:setEnabled(false)
	end
end

function Glory6NewArmyCureView:refreshCureNum()
	local needFood = 0
	local needWood = 0
	local needIron = 0
	local needStone = 0
	local needItem = 0
	local needTime = 0
	local totalNum = 0
	local useGold = 0
	self.m_totalTime = 0

	for i = 1, #self.m_data, 1 do
		local weakInfo = self.m_data[i]
		local armyId = weakInfo.id
		local num = weakInfo.prepareToCure
		needFood = needFood + glory6Manager.getCureFood(armyId, num)
		needIron = needIron + glory6Manager.getCureIron(armyId, num)
		needWood = needWood + glory6Manager.getCureWood(armyId, num)
		needStone = needStone + glory6Manager.getCureStone(armyId, num)
		needItem = needItem + glory6Manager.getCureItem(armyId, num)
		needTime = needTime + glory6Manager.getCureTime(armyId, num)
		totalNum = totalNum + num
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalFood = resourceInfo:call("totalFood")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508)
	local total_fine_iron = toolInfo:call("getCNT")
	MyPrint("total_fine_iron", total_fine_iron)

	if (needFood > totalFood) then
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood - totalFood)
		self.m_foodText:setColor(cc.c3b(255, 0, 0))
		self.m_foodTouch = true
		self.m_foodAddNode:setVisible(true)
	else
		self.m_foodText:setColor(cc.c3b(255, 255, 255))
		self.m_foodTouch = false
		self.m_foodAddNode:setVisible(false)
	end

	if (needIron > totalIron) then
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron - totalIron)
		self.m_ironText:setColor(cc.c3b(255, 0, 0))
		self.m_ironTouch = true
		self.m_ironAddNode:setVisible(true)
	else
		self.m_ironText:setColor(cc.c3b(255, 255, 255))
		self.m_ironTouch = false
		self.m_ironAddNode:setVisible(false)
	end

	if (needWood > totalWood) then
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood - totalWood)
		self.m_woodText:setColor(cc.c3b(255, 0, 0))
		self.m_woodTouch = true
		self.m_woodAddNode:setVisible(true)
	else
		self.m_woodText:setColor(cc.c3b(255, 255, 255))
		self.m_woodTouch = false
		self.m_woodAddNode:setVisible(false)
	end

	if (needStone > totalStone) then
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone - totalStone)
		self.m_stoneText:setColor(cc.c3b(255, 0, 0))
		self.m_stoneTouch = true
		self.m_stoneAddNode:setVisible(true)
	else
		self.m_stoneText:setColor(cc.c3b(255, 255, 255))
		self.m_stoneTouch = false
		self.m_stoneAddNode:setVisible(false)
	end

	if (needItem > total_fine_iron) then
		self.m_itemText:setColor(cc.c3b(255, 0, 0))
		self.m_itemTouch = true
		self.m_itemAddNode:setVisible(true)
	else
		self.m_itemText:setColor(cc.c3b(255, 255, 255))
		self.m_itemTouch = false
		self.m_itemAddNode:setVisible(false)
	end

	if (totalNum == 0) then
		self.m_instantBtn:setEnabled(false)
		self.m_healthBtn:setEnabled(false)
	else
		self.m_instantBtn:setEnabled(true)
		self.m_healthBtn:setEnabled(true)
	end

	self.m_totalTime = needTime
	self.m_timeText:setString(format_time(needTime))

	local totalGold = useGold + CCCommonUtilsForLua:call("getGoldByTime", needTime)
	self.m_goldText:setString(CC_ITOA(totalGold))
	-- self.m_foodText:setString(CC_ITOA_K(needFood))
	-- self.m_ironText:setString(CC_ITOA_K(needIron))
	-- self.m_woodText:setString(CC_ITOA_K(needWood))
	-- self.m_stoneText:setString(CC_ITOA_K(needStone))
	-- self.m_itemText:setString(CC_ITOA_K(needItem))

	-- self.m_foodLabel:setString("/" .. CC_ITOA_K(totalFood))
	-- self.m_ironLabel:setString("/" .. CC_ITOA_K(totalIron))
	-- self.m_woodLabel:setString("/" .. CC_ITOA_K(totalWood))
	-- self.m_stoneLabel:setString("/" .. CC_ITOA_K(totalStone))
	-- self.m_itemLabel:setString("/" .. CC_ITOA_K(total_fine_iron))

	self.m_foodText:setString(CC_ITOA_K(totalFood).."/")
	self.m_ironText:setString(CC_ITOA_K(totalIron).."/")
	self.m_woodText:setString(CC_ITOA_K(totalWood).."/")
	self.m_stoneText:setString(CC_ITOA_K(totalStone).."/")
	self.m_itemText:setString(CC_ITOA_K(total_fine_iron).."/")

	self.m_foodLabel:setString(CC_ITOA_K(needFood))
	self.m_ironLabel:setString(CC_ITOA_K(needIron))
	self.m_woodLabel:setString(CC_ITOA_K(needWood))
	self.m_stoneLabel:setString(CC_ITOA_K(needStone))
	self.m_itemLabel:setString(CC_ITOA_K(needItem))
end

function Glory6NewArmyCureView:onTipBtnClick()
	PopupViewController:addPopupView(TipsView:call("create", getLang("5000105")))
end
------------------Glory6NewArmyCureView------------------


------------------Glory6NewArmyCureCell------------------

function Glory6NewArmyCureCell:create(weakInfo)
	local node = Glory6NewArmyCureCell.new()
	if node:initNode(weakInfo) then return node end
end

function Glory6NewArmyCureCell:initNode(weakInfo)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "Glory6NewArmyCureCell.ccbi"
	local node =  CCBReaderLoad(ccbUri, proxy, self)

	self.m_data = weakInfo
	self:addChild(node)	
	self:setContentSize(node:getContentSize())

	local sliderBg = CCLoadSprite:call("createScale9Sprite", "huadongtiao3.png")
	sliderBg:setInsetBottom(5)
	sliderBg:setInsetLeft(5)
	sliderBg:setInsetRight(5)
	sliderBg:setInsetTop(5)
	sliderBg:setAnchorPoint(ccp(0.5, 0.5))
	sliderBg:setPosition(ccp(177, 25))
	sliderBg:setContentSize(cc.size(354, 18))

	local proSp = CCLoadSprite:call("createSprite", "huadongtiao4.png")
	local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")

	self.m_slider = CCSliderBar:call("createSlider", sliderBg, proSp, thuSp)
	self.m_slider:setMinimumValue(0.0)
	self.m_slider:setMaximumValue(1.0)
	self.m_slider:call("setProgressScaleX", 350 / proSp:getContentSize().width)
	self.m_slider:setTag(1)
	self.m_slider:call("setLimitMoveValueEx", 25)

	local function valueChanged(pSender)
        self:moveSlider()
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    self.m_sliderContainer:addChild(self.m_slider, 1)

    local editSize = self.m_editBoxNode:getContentSize()
    local editPic = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    editPic:setContentSize(editSize)
    editPic:setInsetBottom(1)
    editPic:setInsetTop(1)
    editPic:setInsetRight(1)
    editPic:setInsetLeft(1)

    self.m_editBox = CCEditBox:create(editSize, editPic)
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
	self.m_editBox:setMaxLength(12)
	self.m_editBox:setText("0")
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_editBox:setPosition(ccp(editSize.width / 2, editSize.height / 2))
	self.m_editBoxNode:addChild(self.m_editBox)
	self.m_numText:setVisible(false)
	-- self.m_fireSprite:setVisible(false)

	local function editCB (strEventName,pSender)  
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged()     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标

    self:refreshView()

	return true
end

function Glory6NewArmyCureCell:refreshView()
	self.m_armyIconContainer:removeAllChildren()

	if (self.m_data == nil) then
		self.m_bg:setVisible(false)
		self.m_slider:setEnabled(false)
	else
		self.m_bg:setVisible(true)

		local armyId = self.m_data.id
		local armyInfo = GlobalData:call("shared"):call("getArmyInfoById", armyId)
		if not armyInfo then return end

		local iconPath = armyInfo:call("getHeadIcon")
		local nameStr = armyInfo:call("getName")
		self.m_data.armyName = nameStr
		self.m_nameText:setString(nameStr)

		local starNum = ArmyController:call("getStarlvById", armyId)
		local icon = SoldierIconCell:call("create", iconPath, 100, armyId, true, starNum)
		self.m_armyIconContainer:addChild(icon)

		if (self.m_data.weakNum ~= 0) then
			local percent = self.m_data.prepareToCure / self.m_data.weakNum
			self.m_slider:call("setValueForLua", percent)
		end

		self.m_slider:setEnabled(true)
		self.m_slider:call("setLimitMoveValueEx", 25)

		if CCCommonUtilsForLua:getPropByIdGroup("arms",armyId,"arms_remould") == "1" then
			self.m_fireSprite:setPositionY(12)
		end
	end

	self.m_levelNode:removeAllChildren()

	local armyId = self.m_data.id
	local num1 = CCCommonUtilsForLua:call("getPropById", armyId, "level")
	MyPrint("levelNode", armyId, num1)
	local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
	self.m_levelNode:addChild(pic1)
end

function Glory6NewArmyCureCell:editBoxReturn()
	local value = tonumber(self.m_editBox:getText())
	if (value > self.m_data.weakNum) then
		value = self.m_data.weakNum
	elseif (value < 0) then
		value = 0
	end

	if (self.m_data.weakNum ~= 0) then
		self.m_slider:call("setValueForLua", value / self.m_data.weakNum)
	end
end

function Glory6NewArmyCureCell:setData(data)
	self.m_data = data
	self:refreshView()
end

function Glory6NewArmyCureCell:moveSlider( )
	self.m_data.prepareToCure = math.floor(self.m_slider:call("getValueForLua") * self.m_data.weakNum)
	self:refreshNum()
end

function Glory6NewArmyCureCell:refreshNum()
	local num = math.floor(self.m_slider:call("getValueForLua") * self.m_data.weakNum)
	self.m_numText:setString(tostring(num))
	self.m_editBox:setText(tostring(num))
	self.m_numMaxText:setString("/" .. tostring(self.m_data.weakNum))
	CCSafeNotificationCenter:postNotification(CURE_NUM_CHANGE)
end

function Glory6NewArmyCureCell:onAddClick()
	local prepareToCure = self.m_slider:call("getValueForLua") * self.m_data.weakNum + 1
	local value = math.min(prepareToCure, self.m_data.weakNum) / self.m_data.weakNum
	self.m_slider:call("setValueForLua", value)
end

function Glory6NewArmyCureCell:onSubClick()
	local prepareToCure = self.m_slider:call("getValueForLua") * self.m_data.weakNum - 1
	local value = math.max(prepareToCure, 0) / self.m_data.weakNum
	self.m_slider:call("setValueForLua", value)
end

function Glory6NewArmyCureCell:onInfoClick( ... )
	MyPrint("Glory6NewArmyCureCell:onInfoClick")
end

function Glory6NewArmyCureCell:onFireClick( ... )
	-- MyPrint("Glory6NewArmyCureCell:onFireClick")
	if CCCommonUtilsForLua:isFunOpenByKey("p6_week_dismiss")
	 and self.m_data ~= nil then
		local view = Drequire("game.Glory6.Glory6NewArmyFireView"):create(self.m_data)
		PopupViewController:addPopupView(view)
	end
	
end
------------------Glory6NewArmyCureCell------------------

return Glory6NewArmyCureView