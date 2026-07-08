local QuestDetailView = class("QuestDetailView", 
	function()
		return PopupBaseView:create() 
	end
)
QuestDetailView.__index = QuestDetailView

--文明相关任务，特殊处理0/1
function checkIsShowSpecial(num_show , curValue , maxValue , m_progressTxt , m_progress)
	if num_show and num_show == 1 then
		if curValue >= maxValue then
			m_progressTxt:setString("1/1")
			m_progress:setScaleX(1)
		else
			m_progressTxt:setString("0/1")
			m_progress:setScaleX(0)
		end
	end
end

function QuestDetailView:create(quest)
	local view = QuestDetailView.new()
	if view:initView(quest) then
		return view
	end
end

function QuestDetailView:initView(quest)
	Dprint("QuestDetailView:initView")
	local ret = false
	if (self:init(true, 0)) then
		local proxy = cc.CCBProxy:create()
    	local ccbiUrl = "QuestDetailsInfo.ccbi"
		local bg = CCBReaderLoad(ccbiUrl, proxy, self)
		self:addChild(bg)
		self:setContentSize(getWinSize())
		
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_baseNode:setScale(2.4)
		end


		if (bg == nil) then
			return false
		end

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			end
		end
	  	bg:registerScriptHandler(onNodeEvent)

		self.m_info = quest
		self:setHDPanelFlag(true)
		self:setTitleName(getLang("107500"))
		self.m_rewardTitle:setString(getLang("107516"))

		--local preHeight = self.m_buildBG:getContentsize().height
		--self:changeBGHeight(self.m_buildBG)

		-- local dh = self.m_buildBG:getContentsize().height - preHeight
		-- if (dh > 0) then
		-- 	local num = dh / 177 + 1
		-- 	for i = 0, num - 1, 1 do
		-- 		local pic1 = CCLoadSprite:createSprite("brown_bg4.png")
		-- 		pic1:setAnchorPoint(ccp(0.5, 1.0))
		-- 		pic1:setPositionY((i - 1) * 170)

		-- 		local pic2 = CCLoadSprite:createSprite("brown_bg4.png")
		-- 		pic2:setAnchorPoint(ccp(0.5, 1.0))
		-- 		pic2:setPositionY((i - 1) * 177)
		-- 	end

		-- 	local size = self.m_rewardListNode:getContentsize()
		-- 	local newSize = CCSizeMake(size.width, size.height + dh)
		-- 	self.m_rewardListNode:setContentSize(newSize)
		-- end

		-- local newY = self.m_downNode:getPositionY() - dh
		-- self.m_downNode:setPositionY(newY)

		local name = self.m_info:getProperty("name")
		local desc = self.m_info:getProperty("description")
		self.m_nameTxt:setString(name)
		self.m_descTxt:setString(desc)

		local curValue = self.m_info:getProperty("curValue")
		local maxValue = self.m_info:getProperty("maxValue")
		local str = (curValue > maxValue) and maxValue or curValue
		str = tostring(str) .. "/" .. tostring(maxValue)

		self.m_progressTxt:setString(str)

		local max = maxValue
		max = math.max(max, curValue)

		local scale = curValue / max
		scale = math.min(scale, 1)
		self.m_progress:setScaleX(scale)
		checkIsShowSpecial(self.m_info:getProperty("num_show") , curValue , maxValue , self.m_progressTxt , self.m_progress)

		local viewSize = self.m_infoList:getContentSize()
		self.m_tabView = cc.TableView:create(viewSize)
		self.m_infoList:addChild(self.m_tabView)

		local cellSizeForTable = function(tab, idx)
			return self:cellSizeForTable(tab, idx)
		end
		local tableCellAtIndex = function(tab, idx)
			return self:tableCellAtIndex(tab, idx)
		end
		local numberOfCellsInTableView = function(tab)
			return self:numberOfCellsInTableView(tab)
		end

		self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tabView:setDelegate()
  		self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
  		self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
  		self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)

  		self:refreshView()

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

  		ret = true
  	end

  	return ret
end

function QuestDetailView:onRewardBtnClick( pSender, pCCControlEvent )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	--【Awen】如果未完成可前往就跳转
	if CCCommonUtilsForLua:isFunOpenByKey("normaltasks_jump") and self.v_isGoto and self.m_info then
		PopupViewController:call("removeAllPopupView")
		QuestController:call("goToQuestTarget", self.m_info)	
		return
	end

	local itemId = self.m_info:getProperty("itemId")
	local state = self.m_info:getProperty("state")
	Dprint("itemId state", itemId, state)
	if ( (itemId == "2900102" or itemId == "2900101") and state == QuestState.ACCEPT ) then
		local para = 1
		if (itemId == "2900102") then
			para = 2
			GameController:call("getInstance"):call("gotoFaceBookLike")
		else
			para1 = 1
			GameController:call("getInstance"):call("updateVersion")
		end

		--todo
		require("game.command.FSTaskCmd")
		local cmd = FSTaskCmd.create(para)
		cmd:send()

		if (itemId == "2900102") then
			CCCommonUtilsForLua:call("setButtonTitle", self.m_rewardBtn, getLang("133109"))	--133109=完成
		else
			CCCommonUtilsForLua:call("setButtonTitle", self.m_rewardBtn, getLang("107516"))	--107516=领奖
		end
		
		PopupViewController:comFunc("removeLastPopupView", 0)
		return
	end

	if (itemId == "2900103" and state == QuestState.ACCEPT) then
		PopupViewController:comFunc("removeLastPopupView", 0)
		
		local dict = CCDictionary:create()
    	dict:setObject(CCString:create("GoldExchangeView_NEW"), "name")
    	LuaController:call("openPopViewInLua", dict)
		return
	end

	--任务未完成 点击OK按钮关闭页面
	if (state == QuestState.ACCEPT) then
		-- print("QuestDetailView:onRewardBtnClick OKBtn")
		PopupViewController:comFunc("removeLastPopupView", 0)
		return
	end

	local r_type = -1
	local rewardshow = self.m_info:getProperty("rewardshow")
	if (rewardshow == "wood") then
		r_type = RewardTypeConfig.R_WOOD
	elseif (rewardshow == "food") then
		r_type = RewardTypeConfig.R_FOOD
	elseif (rewardshow == "iron") then
		r_type = RewardTypeConfig.R_IRON
	elseif (rewardshow == "stone") then
		r_type = RewardTypeConfig.R_STONE
	elseif (rewardshow == "gold") then
		r_type = RewardTypeConfig.R_GOLD
	end

	if (r_type > -1) then
		--todo
		require "game.animation.DropRdAni"
		local dropCCB = DropRdAni:create(r_type)
		if CCCommonUtilsForLua:isIosAndroidPad() then
			dropCCB:setScale(2.0)
		end
		self:addChild(dropCCB)
	end

	m_changeIndex = self.m_index
	self.m_rewardClick = true
	QuestController:call("getInstance"):call("getReward", itemId)
	CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("AC_reward"))	

	PopupViewController:comFunc("removeLastPopupView", 0)
end

function QuestDetailView:refreshView( obj )
	local _type = self.m_info:getProperty("type")

	if (_type == 1) then
		self.m_titleTxt:setString(getLang("107528"))
	elseif (_type == 2) then
		self.m_titleTxt:setString(getLang("107529"))
	end

	local pic1
	local icon1 = self.m_info:getProperty("icon1")
	local icon2 = self.m_info:getProperty("icon2")
	if (icon1 ~= "") then
		local _picname = icon1
		pic1 = CCLoadSprite:call("createSprite", _picname, CCLoadSpriteType.CCLoadSpriteType_QUEST)
		self.m_aIcon:addChild(pic1)
		pic1:setAnchorPoint(ccp(0.5, 0.5))
	end

	CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("107516"))			--107516=领奖

	local curValue = self.m_info:getProperty("curValue")
	local maxValue = self.m_info:getProperty("maxValue")
	Dprint("QuestDetailView:refreshView curValue, maxValue", curValue, maxValue)
	--【Awen】是否可前往 
	if CCCommonUtilsForLua:isFunOpenByKey("normaltasks_jump") then
		self.v_isGoto = false
		self.m_rewardBtn:setEnabled(true)
		if (curValue < maxValue) then
			local _go = self.m_info:getProperty("go")
			local _goType = self.m_info:getProperty("gotype")
			Dprint("QuestDetailView:refreshView _go, _goType", _go, _goType)
			if _go > 0 and _goType > 0 then
				CCCommonUtilsForLua:call("setButtonSprite", self.m_rewardBtn, "BTN_huanganniu.png")
				self.v_isGoto = true
				CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("2000214"))	--2000214=前往
			else
				CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("confirm"))	--confirm=确定
			end
		end
	else
		if (curValue >= maxValue) then
			self.m_rewardBtn:setEnabled(true)
		else
			--self.m_rewardBtn:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("confirm"))
		end
	end	

	self.m_tabView:reloadData()

	local itemId = self.m_info:getProperty("itemId")
	if (itemId == "2900101" or itemId == "2900102" or itemId == "2900103") then
		self.m_rewardBtn:setEnabled(true)
		if (state == QuestState.ACCEPT) then
			CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("2000214"))--2000214=前往
		elseif (itemId == "2900102" and state == QuestState.COMPLETE) then
			CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("133109"))	--133109=完成
		end
	end
end

function QuestDetailView:cellSizeForTable(table)
	return 540, 70
end

function QuestDetailView:tableCellAtIndex(table, idx)
	local num = self.m_info:getProperty("reward"):count()
	if (idx >= num) then return end

	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if (node) then node:setData(self.m_info, idx) end
	else
		local node = QuestDetailViewCell:create(self.m_info, idx)
		node:setTag(666)
		cell = cc.TableViewCell:new()
    	cell:addChild(node)
    end

    return cell
end

function QuestDetailView:numberOfCellsInTableView(table)
	local reward = self.m_info:getProperty("reward")
	if (reward == nil) then return 0 end

	local num = reward:count()
	return num
end

function QuestDetailView:onEnter()
	local function refresh(ref)
		self:refreshView(ref)
	end

	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(refresh)

	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "questStateUpdate")

	self:refreshView()
end

function QuestDetailView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "questStateUpdate")
	
	self = nil
end

function QuestDetailView:onTouchBegan( x, y )
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function QuestDetailView:onTouchEnded( x, y )
	local distance = math.sqrt(math.pow(self.touchBeganX - x, 2) + math.pow(self.touchBeganY - y, 2))
	if (not isTouchInside(self.m_touchNode, x, y) and distance < 20) then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_cancle)
		--self:call("closeSelf")
		PopupViewController:comFunc("removeLastPopupView", 0)
	end
end

QuestDetailViewCell = class("QuestDetailViewCell",
	function()
		return cc.Layer:create()
	end
)
QuestDetailViewCell.__index = QuestDetailViewCell

function QuestDetailViewCell:create(info, idx)
	local layer = QuestDetailViewCell:new()
	if (layer:initView(info, idx)) then
		return layer
	end
end

function QuestDetailViewCell:initView(info, idx)
	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "QuestCellInfoTaskReward_v2.ccbi"
	local bg = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(bg)
	self:setContentSize(bg:getContentSize())

	self.m_info = info
	self.m_index = idx

	self:setData(info, idx)
	return true
end

function QuestDetailViewCell:setData(info, idx)
	self.m_info = info
	self.m_index = idx

	local reward = self.m_info:getProperty("reward")
	local rwdData = arrayToLuaTable(reward)
	local rewardData = rwdData[self.m_index+1]
	local _type = atoi(rewardData.type)
	local itemId = 0
	local value = rewardData.value
	local itemNum = 0
	if value and (type(value) == "number" or type(value) == "string") then
		itemNum = value
	end
	if value and type(value) == 'table' then
		if value.id then
			itemId = tonumber(value.id)
		end
		if value.num then
			itemNum = value.num
		end
	end
	
	if (_type == RewardTypeConfig.R_EQUIP) then
		if (itemId == 0) then return end

		local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", itemId)
		if (not eInfo) then return end

		local eqName = eInfo:call("getName")
		local eqLevel = eInfo:call("getLevel")
		local eqColor = eInfo:call("getColor")
		local name = getLang(eqName) .. getLang("102203") .. eqLevel
		local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", eqColor)
		local iconBg = CCLoadSprite:call("createSprite", bgPath)
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 60, true)	
		self.m_picNode:addChild(iconBg)

		local picStr = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
		local icon = CCLoadSprite:call("createSprite", picStr, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 55, true)

		self.m_picNode:addChild(icon)
		self.m_nameText:setString(name)
		self.m_numText:setString(tostring(itemNum))
	elseif (_type == RewardTypeConfig.R_GOODS) then
		if (itemId == 0) then return end

		local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", itemId)
		local name = toolInfo:call("getName")
		local toolColor = toolInfo:getProperty("color")
		local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", toolColor)
		local iconBg = CCLoadSprite:call("createSprite", bgPath)
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 60, true)	
		self.m_picNode:addChild(iconBg)

		local picStr = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
		local icon = CCLoadSprite:call("createSprite", picStr, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 55, true)

		self.m_picNode:addChild(icon)
		self.m_nameText:setString(name)
		self.m_numText:setString(tostring(itemNum))
	else
		local _value = atoi(value)
		local path = RewardController:call("getInstance"):call("getPicByType", _type, _value)
		local icon = CCLoadSprite:call("createScale9Sprite", path)
		self.m_picNode:addChild(icon)
		icon:setAnchorPoint(ccp(0.5, 0.5))

		local name = RewardController:call("getInstance"):call("getNameByType", _type, _value)
		self.m_nameText:setString(name)
		self.m_numText:setString(tostring(_value))
	end
end

return QuestDetailView