local SelectInNView = class("SelectInNView",
	function()
		return PopupBaseView:create()
	end
)
SelectInNView.__index = SelectInNView

local SelectInNViewBigCell = class("SelectInNViewBigCell",
	function()
		return cc.Layer:create()
	end
)
SelectInNViewBigCell.__index = SelectInNViewBigCell

local SelectInNViewRewardCell = class("SelectInNViewRewardCell",
	function()
		return cc.Layer:create()
	end
)
SelectInNViewRewardCell.__index = SelectInNViewRewardCell

function SelectInNView:create(itemId)
	local view = SelectInNView.new()
	Drequire("game.CommonPopup.SelectInNView_ui"):create(view)
	if view:initView(itemId) then
		return view
	end
end

function SelectInNView:initView(itemId)
	if self:init(true, 0) then

		self:setHDPanelFlag(true)

		self.config = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "convert"))
		self.itemId = tostring(itemId)
		self.itemInfo = ToolController:call("getToolInfoForLua", itemId)
		self.convertId = CCCommonUtilsForLua:getPropByIdGroup("goods", self.itemId, "para1")
		self.m_toolNum = self.itemInfo:call("getCNT")
		local para1 = self.itemInfo:getProperty("para1")
		CCLoadSprite:call("loadDynamicResourceByName", "science")


		-- local rewardIds = self.config[para1] and self.config[para1].reward or ""
		-- local rewardIcons = self.config[para1] and self.config[para1].icon or ""
		-- local rewardNames = self.config[para1] and self.config[para1].name or ""
		-- local desc = self.config[para1] and self.config[para1].desction or ""

		self.maxSelectNum = tonumber(CCCommonUtilsForLua:getPropByIdGroup("convert", self.convertId, "count"))

		-- local ids = string.split(rewardIds, ";")
		-- local icons = string.split(rewardIcons, ";")
		-- local names = string.split(rewardNames, ";")

		self.rewardInfo = {}

		-- for index = 1, #ids do
		-- 	self.rewardInfo[#self.rewardInfo + 1] = {
		-- 		id = ids[index],
		-- 		name = names[index],
		-- 		icon = icons[index],
		-- 		open = false,
		-- 		selected = false,
		-- 		count = 0,
		-- 	}
		-- end
        
		
		local equipmentVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("convert", self.convertId, "equipment"),"|")
		local goodsVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("convert", self.convertId, "goods"),"|")
		local dragonSkillVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("convert", self.convertId, "dragonSkill"),"|")
		local heroBadgeVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("convert", self.convertId, "hero_badge"),"|")
		local  formationVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("convert", self.convertId, "formation"),"|")

		for k,v in pairs(equipmentVec) do 
			local tmpVec = string.split(v, ";")
			if #tmpVec == 2 then
				self.rewardInfo[#self.rewardInfo+1] = {id = tmpVec[1], num = tmpVec[2], selected = false, open = false}
			end
		end
		for k,v in pairs(goodsVec) do 
			local tmpVec = string.split(v, ";")
			if #tmpVec == 2 then
				self.rewardInfo[#self.rewardInfo+1] = {id = tmpVec[1], num = tmpVec[2], selected = false, open = false}
			end
		end

        if #dragonSkillVec > 0 then
        	 CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
             CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
            for k,v in pairs(dragonSkillVec) do 
				local tmpVec = string.split(v, ";")
				if #tmpVec == 2 then
					self.rewardInfo[#self.rewardInfo+1] = {id = tmpVec[1], num = tmpVec[2], selected = false, open = false,itemType = 3}
				end
			end
		end

		--R英雄信物
		local hasHeroBadge = false
		for k,v in pairs(heroBadgeVec) do 
			local tmpVec = string.split(v, ";")
			if #tmpVec == 2 then
				hasHeroBadge = true
				self.rewardInfo[#self.rewardInfo+1] = {id = tmpVec[1], num = tmpVec[2], selected = false, open = false,itemType = 4}
			end
		end
		if hasHeroBadge then
			HeroBadgeController:getInstance():loadBadgeRes()
		end
		-- 阵法
		for k,v in pairs(formationVec) do 
			local tmpVec = string.split(v, ";")
			if #tmpVec == 2 then
				self.rewardInfo[#self.rewardInfo+1] = {id = tmpVec[1], num = tmpVec[2], selected = false, open = false,itemType = 5}
			end
		end
		if not table.isNilOrEmpty(formationVec) then
			CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
			CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
			CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainNew_face")
		end

		dump(self.rewardInfo,"self.rewardInfo")
		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.ui.nodeccb:setScale(2)
		end

		self.selectNum = 0
		self.selectQueue = {}
		self.selectCell = {}
		self.ui.m_titleLabel:setString(getLang("175200"))
		local desc = CCCommonUtilsForLua:getPropByIdGroup("convert", self.convertId, "desction")
		self.ui.m_desLabel:setString(getLang(desc))
		self.ui.m_numLabel:setString(getLang("175201", tostring(self.selectNum), tostring(self.maxSelectNum)))
		self.ui.m_okButton:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("confirm"))

		local listSize = self.ui.m_listNode:getContentSize()
		self.m_tableView = cc.TableView:create(listSize)
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setAnchorPoint(ccp(0, 0))
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.ui.m_listNode:addChild(self.m_tableView)
		self.m_tableView:reloadData()

		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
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

function SelectInNView:onTouchBegan(x, y)
	self.startPoint = ccp(x, y)
	return true
end

function SelectInNView:onTouchEnded(x, y)
	if ccpDistance(self.startPoint, ccp(x, y)) > 30 then return end

	if not isTouchInside(self.ui.m_clickArea, x, y) then
		PopupViewController:call("removePopupView", self)
	end
end

function SelectInNView:refreshView(open, count)
	local originOffset = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()
	self.m_tableView:setContentOffset(originOffset)
	local addHeight
	if open then 
		addHeight = -56
	else 
		addHeight = 0
	end
	local mindy = self.m_tableView:minContainerOffset().y
	local maxdy = self.m_tableView:maxContainerOffset().y
	local dy = self.m_tableView:getContentOffset().y + addHeight
	self.m_tableView:setContentOffset(ccp(0, dy))

	if (dy < mindy) then
		self.m_tableView:setContentOffset(ccp(0, mindy))
	end


	if (dy > maxdy) then
		self.m_tableView:setContentOffset(ccp(0, maxdy))
	end
end

function SelectInNView:updateSelect(rewardId)
	local selectNum = 0
	local cancelId = ""
	for index = 1, #self.rewardInfo do
		local reward = self.rewardInfo[index]
		if reward.id == rewardId then
			reward.selected = not reward.selected
			self.selectCell[rewardId]:updateSelectState(reward.selected)
			if reward.selected then
				self.selectQueue[#self.selectQueue + 1] = rewardId
			else
				cancelId = rewardId
			end
			break
		end
	end

	local selectNum = #self.selectQueue
	if cancelId ~= "" then
		for i = 1, selectNum do
			local id = self.selectQueue[i]
			if cancelId == id then
				table.remove(self.selectQueue, i)
				break
			end
		end
	end

	if selectNum > self.maxSelectNum then
		local firstId = table.remove(self.selectQueue, 1)
		for index = 1, #self.rewardInfo do
			local reward = self.rewardInfo[index]
			if reward.id == firstId then
				reward.selected = false
				self.selectCell[firstId]:updateSelectState(false)
				break
			end
		end
	end

	if #self.selectQueue == self.maxSelectNum then
		self.ui.m_okButton:setEnabled(true)
	else
		self.ui.m_okButton:setEnabled(false)
	end

	self.ui.m_numLabel:setString(getLang("175201", tostring(#self.selectQueue), tostring(self.maxSelectNum)))
end

function SelectInNView:scrollViewDidScroll()
	local mindy = self.m_tableView:minContainerOffset().y
	local dy = self.m_tableView:getContentOffset().y
	if (dy < mindy) then
		self.m_tableView:setContentOffset(ccp(0, mindy))
	end
end

function SelectInNView:cellSizeForTable(tab, idx)
	local rewardInfo = self.rewardInfo[idx + 1]
	local open = rewardInfo.open
	-- local count = rewardInfo.count or 0
	if open then
		return 560, 90 + 56
	else
		return 560, 90
	end
end

function SelectInNView:tableCellAtIndex(tab, idx)
	local reward = self.rewardInfo[idx + 1]
	local node = SelectInNViewBigCell:create(reward, self)
	node:setTag(666)
	
	self.selectCell[reward.id] = node
	--self.roomCells[idx + 1] = node

	local cell = cc.TableViewCell:create()
	cell:addChild(node)
	return cell
end

function SelectInNView:numberOfCellsInTableView(tab)
	return type(self.rewardInfo) == "table" and #self.rewardInfo or 0
end

function SelectInNView:doClose(  )
	self:call("closeSelf")
end

function SelectInNView:onEnter()
-- 	local function callback1(param) self:closeSelf() end
-- 	local handler1 = self:registerHandler(callback1)
	registerScriptObserver(self, self.doClose, MSG_REFREASH_TOOL_DATA)
	registerScriptObserver(self, self.onUseToolSelectBack, "SelectInNView_UseItemSelect")
end

function SelectInNView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "SelectInNView_UseItemSelect")
end

function SelectInNView:onUseToolSelectBack( dict )
	local tbl = dictToLuaTable(dict)
	if tbl.id and tbl.num then
		local rewardIds = table.concat(self.selectQueue, ";")
		ToolController:call("useTool", tonumber(self.itemId), tonumber(tbl.num), true, false, rewardIds)
		self.waitInterface = GameController:call("showWaitInterface1", self.ui.m_okButton)
	end
end

function SelectInNView:closeSelf(param)
	local pInt = tolua.cast(param, "CCInteger")
	if pInt then
		local itemId= pInt:getValue()
		if itemId ~= self.itemId then return end
		PopupViewController:call("removePopupView", self)
	end
end

function SelectInNView:onOkButtonClick()
	if self.m_toolNum > 0 then
		local tpe = self.itemInfo:getProperty('type')
		if tpe == 93 then
			-- 阵法锦盒，下一步选择
			self:doClose()
			local view = Drequire('game.formationTrain.common.FTSelectInPros'):create(self.selectQueue[1], self.itemId)
			PopupViewController:addPopupView(view)
			return
		end
		if self.m_toolNum > 1 then
			local params = {}
			params.itemId = tonumber(self.itemId)
			params.maxNum = self.m_toolNum
			params.messagePosted = "SelectInNView_UseItemSelect"
			local UseItemSelectView = Drequire("game.CommonPopup.UseItemSelectView")
		    local view = UseItemSelectView:create(params)
			PopupViewController:addPopupView(view)
		else
			local rewardIds = table.concat(self.selectQueue, ";")
			ToolController:call("useTool", tonumber(self.itemId), 1, true, false, rewardIds)
			self.waitInterface = GameController:call("showWaitInterface1", self.ui.m_okButton)
		end
	end
end

-----------------------SelectInNViewBigCell-----------------------
function SelectInNViewBigCell:create(rewardInfo, par)
	local cell = SelectInNViewBigCell.new()
	Drequire("game.CommonPopup.SelectInNCell_ui"):create(cell, 1)
	if cell:initCell(rewardInfo, par) then
		return cell
	end
end

function SelectInNViewBigCell:initCell(rewardInfo, par)
	
	self.rewardInfo = rewardInfo
	self.par = par
	self.ui.m_yesSprite:setVisible(self.rewardInfo.selected)
	self.ui.m_chanceLabel:setVisible(self.rewardInfo.open)
	self.ui.m_arrowsSprite:setRotation(self.rewardInfo.open and 90 or -90)
	if self.rewardInfo.open then
		self.ui.m_mainNode:setPosition(0, 146)
		local originSize = self.ui.m_bgSprite:getContentSize()
		self.ui.m_bgSprite:setContentSize(cc.size(originSize.width, originSize.height + 46))
	else 
		self.ui.m_mainNode:setPosition(0,90)
		local originSize = self.ui.m_bgSprite:getContentSize()
		self.ui.m_bgSprite:setContentSize(cc.size(originSize.width, originSize.height))
	end
	self.request = false

	local name = CCCommonUtilsForLua:getPropById(self.rewardInfo.id, "name")
	local icon = CCCommonUtilsForLua:getPropById(self.rewardInfo.id, "icon") .. ".png"
	local color = CCCommonUtilsForLua:getPropById(self.rewardInfo.id, "color")
	local desc = CCCommonUtilsForLua:getPropById(self.rewardInfo.id,"description")

	self.ui.m_itemNumLabel:setVisible(true)
	local goods = ToolController:call("getToolInfoForLua", tonumber(self.rewardInfo.id))
	local equips = EquipmentController:getMyEquipsByEquipIdNotOn(tostring(self.rewardInfo.id))
	local GemNum = require("game.equipment.gem.EquipmentGemController").getInstance():getGemsNums(tostring(self.rewardInfo.id))
	if goods then
		
		self.ui.m_itemNumLabel:setString(getLang(104907,goods:call("getCNT")))--崔家豪，当前碎片道具数量
	elseif equips then
		self.ui.m_itemNumLabel:setString(getLang(104907,tostring(#equips)))
	elseif GemNum then
		self.ui.m_itemNumLabel:setString(getLang(104907,tostring(GemNum)))
	else
		self.ui.m_itemNumLabel:setString(getLang(104907,tostring(0)))
	end
    self.ui.m_boxNameLabel:setString(getLang(name))
	self.ui.m_boxNameLabel:setPositionY(40)
	self.ui.m_chanceLabel:setString(getLang(desc))
	self.ui.m_numLabel:setString(self.rewardInfo.num)
	self.ui.m_numLabel:setVisible(true)
	self.ui.m_numBg:setVisible(true)



  	local colorBg = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color))

  	if self.rewardInfo.itemType and  self.rewardInfo.itemType == 3 then
		--龙技能

        local desc = CCCommonUtilsForLua:call("getPropById", self.rewardInfo.id, "desc_long")
        local descNum = tonumber(CCCommonUtilsForLua:call("getPropById",  self.rewardInfo.id, "desc_num"))
        local descNumMax = tonumber(CCCommonUtilsForLua:call("getPropById",  self.rewardInfo.id, "desc_num_max")) or 0
        --是否显示百分比
        local descPercent = tonumber(CCCommonUtilsForLua:call("getPropById",  self.rewardInfo.id, "desc_num_percent")) or 0
     
         local percentStr = descPercent == 0 and "" or "%"
       
        local content1 = getLang(desc, string.format("%.2f", descNum)..percentStr)
        local content2 = descNumMax ~= 0 and "(max"..string.format("%.2f", descNumMax)..percentStr..")" or ""
        desc = content1..content2


        local quality = CCCommonUtilsForLua:call("getPropById", self.rewardInfo.id, "quality")
         colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))  
         dump(desc,"self.rewardInfo-----")
         self.ui.m_chanceLabel:setString(desc)  
	end



    local bg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:setSpriteMaxSize(bg, 53, true)
    if bg then 
    	self.ui.m_iconNode:addChild(bg) 
    end
	local sf = CCLoadSprite:call("createSprite", icon)
	CCCommonUtilsForLua:setSpriteMaxSize(sf, 57, true)
	if sf then 
		self.ui.m_iconNode:addChild(sf) 
	end
	if self.rewardInfo.itemType == 4 then
		--R英雄信物
		local HeroBadgeRewardItem = Drequire('game.hero.badge.HeroBadgeRewardItem')
		local item = HeroBadgeRewardItem:create()
		item:refreshCellById(self.rewardInfo.id, 0)
		item:setItemSize(53)
		self.ui.m_iconNode:addChild(item)

		local control = HeroBadgeController:getInstance()
		local configModel = control:getConfigModel()
		local config = configModel:getBadgeBaseByHeroBadgeGoodsId(self.rewardInfo.id)
		name = getLang(config.name)
		desc = getLang(config.desc)
		self.ui.m_boxNameLabel:setString(name)
		self.ui.m_chanceLabel:setString(desc)
	elseif self.rewardInfo.itemType == 5 then
		-- 阵法
		local FTSelectInNode = Drequire('game.formationTrain.common.FTSelectInNode')
		local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
		local item = FTSelectInNode:create()
		item:refreshByBasicId(self.rewardInfo.id)
		item:setItemSize(53)
		self.ui.m_iconNode:removeAllChildren()
		self.ui.m_iconNode:addChild(item)

		local control = FormationTrainCtr:getInstance()
		local configModel = control:getConfigModel()
		local config = configModel:getFTBasicConfigById(self.rewardInfo.id)
		FTIconBase:setFTNamePos(self.ui.m_boxNameLabel, config)
		FTIconBase:setFTNamePos(self.ui.m_chanceLabel, config)
	end
	-- self.rewardInfo.rewardArr = self.rewardInfo.rewardArr or {}
	--MyPrint("self.rewardInfo.rewardArr ", #self.rewardInfo.rewardArr )

	local height = 0
	-- for index = 1, self.rewardInfo.count do
	-- 	local reward = self.rewardInfo.rewardArr[index]
	-- 	local rewardCell = SelectInNViewRewardCell:create(reward)
	-- 	rewardCell:setPosition(0, height)
	-- 	self:addChild(rewardCell)
	-- 	height = height + 46
	-- end

	height = (height == 0 and height or height + 10)
	self.ui.nodeccb:setPosition(0, height)

	local originSize = self.ui.m_bgSprite:getContentSize()
	self.ui.m_bgSprite:setContentSize(cc.size(originSize.width, originSize.height + height))

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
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



function SelectInNViewBigCell:onEnter()

end

function SelectInNViewBigCell:onExit()
	
end

function SelectInNViewBigCell:onTouchBegan(x, y)
	self.touchPoint = ccp(x, y)
	if self.request then return false end
	if isTouchInside(self.par.ui.m_listNode, x, y) then return true end
end

function SelectInNViewBigCell:onTouchEnded(x, y)
	if ccpDistance(self.touchPoint, ccp(x, y)) > 20 then return end
	if isTouchInside(self.ui.m_yesBg, x, y) then 
		self:select()
	elseif isTouchInside(self.ui.m_bgSprite, x, y) then 
		self:open() 
	end
end

function SelectInNViewBigCell:select()
	self.par:updateSelect(self.rewardInfo.id)
end

function SelectInNViewBigCell:updateSelectState(selected)
	self.ui.m_yesSprite:setVisible(selected)
end

function SelectInNViewBigCell:open()
	self.rewardInfo.open = not self.rewardInfo.open
	if self.rewardInfo.open then
		-- local rwd = GlobalData:call("getCachedRewardData", self.rewardInfo.id)
		-- self.rewardInfo.rewardArr = arrayToLuaTable(rwd)
		
		-- local count = #self.rewardInfo.rewardArr 
		-- if count == 0 then
		-- 	self.request = true
		-- 	GlobalData:call("checkAndRequestRewardData", self.rewardInfo.id)
		-- else
		-- 	self.rewardInfo.count = count
			self.par:refreshView(true, 1)
		-- end
	else
		self.rewardInfo.count = 0
		self.par:refreshView(false, 0)
	end
end

-----------------------SelectInNViewBigCell-----------------------

return SelectInNView