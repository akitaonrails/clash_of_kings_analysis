QuestRewardInfoView = class("QuestRewardInfoView", 
	function() 
		return PopupBaseView:create() 
	end
)
QuestRewardInfoView.__index = QuestRewardInfoView

local actRewardConfig = {
	["57771"]={
		icon="item_36014056.png",
		name="53120006",
		field="trial_point",
		bg="Common666_wupin_BG_jin.png",
		scale=0.8
	}
}
function QuestRewardInfoView:create(data)
	local view = QuestRewardInfoView.new()

	if view:initView(data) == false then
		return nil
	end

	return view
end

function QuestRewardInfoView:initView(data)
	if self:init(true, 0) == false then
		return false
	end

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01_ext5")

	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "DailyActiveBoxInfoView_v2.ccbi"
	local bg = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(bg)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	bg:registerScriptHandler(onNodeEvent)

	local size = cc.Director:sharedDirector():getIFWinSize()
	self:setContentSize(size)

	self.m_congratureNode:setVisible(false)

	local extH = self:call("getExtendHeight")
	self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() + extH / 2)
	self.m_titleTTF:setString(getLang("102139"))
	self.m_congratuTTF:setString(getLang("102139"))

	self.m_callbackTarget = nil
    self.m_callbackFunc = nil

    self.m_data = data

    self.touchBeganX = 0
    self.touchBeganY = 0

    if (self.m_data == nil) then
    	self.m_data = CCArray:create()
    end

    self.m_tableView = CCTableView:create(self.m_listNode:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()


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

	self.m_listNode:addChild(self.m_tableView)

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

	GameController:call("callXCApi", "action=questStageRd_pop")
	--todo
	FBUtiliesInLua:call("addEvent_questStageRd_pop")

	return true
end

function QuestRewardInfoView:onEnter()
	self.m_tableView:reloadData()
end

function QuestRewardInfoView:onExit()
	self = nil
end

function QuestRewardInfoView:setCallback(callback, btnName, msg)
	CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, btnName)
	self.m_msgLabel:setString(msg)
	self.callback = callback
end

function QuestRewardInfoView:showTitle()
	self.m_congratureNode:setVisible(true)
	self.m_titleTTF:setVisible(false)
end

function QuestRewardInfoView:EnableBtn(bEnable)
	if (not bEnable) then
		self.m_okBtn:setColor(cc.c3b(166, 166, 166))
	end
end

function QuestRewardInfoView:onOkClick(pSender, pCCControlEvent)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.callback then
		self.callback()
	end
	self:call("closeSelf")
end

function QuestRewardInfoView:cellSizeForTable( table )
	return 530, 100
end

function QuestRewardInfoView:tableCellAtIndex(table, idx)
	if (idx >= self.m_data:count()) then
		return
	end

	--todo BoxInfoCell
	local dict = self.m_data:objectAtIndex(idx)
	local cell = table:dequeueCell()

	if cell then
		cell:setData(dict)
	else
		cell = QuestRewardInfoCell:create(dict)
	end

	return cell
end

function QuestRewardInfoView:numberOfCellsInTableView(table)
	return self.m_data:count()
end

function QuestRewardInfoView:onTouchBegan( x, y )
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function QuestRewardInfoView:onTouchEnded( x, y )
	local distance = math.sqrt(math.pow(self.touchBeganX - x, 2) + math.pow(self.touchBeganY - y, 2))
	if (not isTouchInside(self.m_touchNode, x, y) and distance < 20) then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		self:call("closeSelf")
	end
end

QuestRewardInfoCell = class("QuestRewardInfoCell",
	function()
		return cc.Layer:create()
	end
)
QuestRewardInfoCell.__index = QuestRewardInfoCell

function QuestRewardInfoCell:create(dict)
	local view = QuestRewardInfoCell.new(dict)
	if view:initView(dict) then
		return view
	end
	return nil
end

function QuestRewardInfoCell:initView(dict)
	local ccbiUrl = "BoxInfoCell_v2"
	local proxy = cc.CCBProxy:create()
	local bg = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(bg)
	self:setContentSize(bg:getContentSize())
	self:setData(dict)
	return true
end

function QuestRewardInfoCell:setData(dict)
	local num = "X"
	local _type = dict:valueForKey("type"):intValue()

	local icon = "" 
	local toolBgIcon = ""
	if _type == 48 then
		local data = dictToLuaTable(dict)
		local actId = tostring(data.value["activityId"])
		local config = actRewardConfig[actId]
		if config then
			toolBgIcon = config.bg
			icon = config.icon
			self.m_infoTTF:setString(getLang(config.name))
			num = tostring(data.value[config.field])
		end
	elseif (_type == 7) then
		local value = dict:objectForKey("value")
		local itemId = tostring(value:valueForKey("id"):getCString())
		local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(itemId))
		icon = toolInfo:getProperty("icon") .. ".png"
		self.m_infoTTF:setString(toolInfo:call("getName"))
		num = num .. tostring(value:valueForKey("num"):intValue())
		toolBgIcon = CCCommonUtilsForLua:call("getToolBgByColor", toolInfo:getProperty("color"))
	elseif _type == RewardTypeConfig.R_EQUIP then
		local value = dict:objectForKey("value")
		local itemId = tostring(value:valueForKey("id"):getCString())
		-- 装备
    	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", tonumber(itemId)) --EquipmentInfo
        if not eInfo then
            return
        end

        local ei_name = eInfo:call("getName")
        local ei_color = eInfo:call("getColor")
        local thisColor = tonumber(ei_color)

        local nameStr = getLang(ei_name)
        toolBgIcon = CCCommonUtilsForLua:call("getToolBgByColor", ei_color)
        icon = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
		self.m_infoTTF:setString(nameStr)
		num = num .. tostring(value:valueForKey("num"):intValue())
	else
		num = num .. tostring(dict:valueForKey("value"):intValue())
		icon = RewardController:call("getInstance"):call("getPicByType", _type, 0)
		toolBgIcon = CCCommonUtilsForLua:call("getToolBgByColor", 4)

		local name = RewardController:call("getInstance"):call("getNameByType", _type)
		self.m_infoTTF:setString(name)	
	end
	local icon = CCLoadSprite:call("createSprite", icon)
	CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 55, true)
	local bg = CCLoadSprite:call("createSprite", toolBgIcon)
	local iconX, iconY = self.m_icon:getPosition()
	local par = self.m_icon:getParent()
	local bgX, bgY = self.m_colorBg:getPosition()
	icon:setPosition(ccp(iconX, iconY))
	bg:setPosition(ccp(bgX, bgY))
	bg:setScale(0.6)
	par:addChild(bg)
	par:addChild(icon)
	self.m_icon:setVisible(false)
	self.m_colorBg:setVisible(false)
	self.m_numTTF:setString(num)
end

return QuestRewardInfoView