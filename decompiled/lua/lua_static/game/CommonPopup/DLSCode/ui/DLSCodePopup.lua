
local DLSCodePopup = class("DLSCodePopup", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DLSCodeCell = class("DLSCodeCell",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeCell.__index = DLSCodeCell

local DragonConfig = require('game.NewDragon.DragonConfig')

local DLSCodeAttributeCell = class("DLSCodeAttributeCell",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeAttributeCell.__index = DLSCodeAttributeCell
function DLSCodeAttributeCell:create(config, idx)
	local node = DLSCodeAttributeCell.new()
	if (node:initNode(config, idx)) then
		return node
	end
end

function DLSCodeAttributeCell:initNode(config, idx)
	local ccbUri = "DLSCodeAttributeCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	self.m_addLab:setVisible(true)
	self.m_nameLab:setVisible(true)
    self:refreshCell(config, idx)
	self.m_nameLab:setColor(cc.c3b(182,158,119))
	self.m_addLab:setColor(cc.c3b(182,158,119))
	return true
end

function DLSCodeAttributeCell:refreshCell( config, idx )
    local arr = string.split(config,":")
    self.m_idx = idx
	local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(arr[1]))
	local value = DataController.LuaEffectController:getEffectFormatStr(arr[1],arr[2])
    self.m_nameLab:setString(desc)
	--self.m_valueLab:setString(config.effect_value.."%")
	self.m_addLab:setString(value)
	self.m_bg:setVisible(idx%2 == 0)
	self.m_bg:setPositionX(-15)
	self.m_addLab:setAnchorPoint(1,0.5)
	self.m_addLab:setPositionX(500)
end

------------------------DLSCodeCell-----------------------------

function DLSCodeCell:create(callback)
	local node = DLSCodeCell.new()
	if (node:initNode(callback)) then
		return node
	end
end

function DLSCodeCell:initNode(callback)
	local ccbUri = "DLSCodeCell1.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	local function onNodeEvent(event)
		Dprint("@@ DLSCodeView", event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		elseif event == "cleanup" then
			--self:onCleanup()
		 end
	end
	node:registerScriptHandler(onNodeEvent)
	self:addChild(node)

	self.m_callback = callback
	local nodeSize = node:getContentSize()
	self:setContentSize(nodeSize)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.m_usedLab:setString(getLang("52660824"))

	local bar = cc.ProgressTimer:create(CCLoadSprite:createSprite("longyu_jindutiao2.png"))
	bar:setMidpoint(cc.p(0.5, 0.5))
    bar:setPercentage(100)
    bar:setAnchorPoint(cc.p(0.5, 0.5))
    --self.m_barNode:setRotation(-180)
    self.m_barNode:addChild(bar)
    self.m_bar = bar
	return true
end

function DLSCodeCell:setData(data,idx,state)
	self.m_data = data
	self.m_idx = idx
	self.m_state = state

	self:setBookData()
	if data  then
		--local progress = math.floor((tonumber(data.curNum) / tonumber(data.maxNum))*100)
		--local per = string.format("%.2f",data.per)
		local progress = math.floor((tonumber(data.curLevel) / tonumber(data.maxLevel))*100)
		local name = data.name == "" and getLang("52660801")..data.index or data.name
		self.m_nameLab:setString(name)
		self.m_progressLab:setString(progress.."%")
		self.m_bar:setPercentage(progress)
	end
	self.m_dragonNode:setVisible(false)
	local dragonInfo = DragonController:call("getDragonInfoByUuid", data.putId)
	if dragonInfo and data.putId ~= "" then
		dragonInfo:call("getBaseId")
		local head_icon = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",dragonInfo:call("getBaseId"), "head_icon")       
		local headPic = head_icon .. '.png'
		local spritePic = CCLoadSprite:call("createSprite", headPic)
		if spritePic then
			spritePic:setScale(0.35)
			spritePic:setPosition(self.m_dragonNode:getContentSize().width/2,self.m_dragonNode:getContentSize().height/2)
			self.m_dragonNode:addChild(spritePic)
		end
		self.m_dragonNode:setVisible(true)
	end
	
end

function DLSCodeCell:setBookData()
	if table.isNilOrEmpty(self.m_data) then
		
	end
end

function DLSCodeCell:setUsedState(isUsed)
	self.m_useNode:setVisible(isUsed)
	if isUsed then
		self.m_dragonNode:setVisible(false)
	end
end

function DLSCodeCell:setSelect(isShow)
	self.m_selectBg2:setVisible(isShow)
	
end

function DLSCodeCell:getIsSelect()
	return self.m_selectBg2:isVisible()
end

function DLSCodeCell:getBookUuid()
	return self.m_data.uuid
end

function DLSCodeCell:onSelectClick()
	if self.m_callback then
		if self.m_dragonNode:isVisible() then
			LuaController:flyHint("", "", getLang("52660826"))
			return
		end
		self.m_selectBg2:setVisible(not self.m_selectBg2:isVisible())
		self.m_callback(self.m_idx)
	end
end

function DLSCodeCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if (isTouchInside(self.m_bg, x, y)) then
		return true
	end

	return false
end

function DLSCodeCell:onTouchMoved(x, y)
	
end

function DLSCodeCell:onTouchEnded(x, y)

	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end
	if (isTouchInside(self.m_bg, x, y)) then
		
	end
end

function DLSCodeCell:upDataBook(ref)
	local tbl = dictToLuaTable(ref)

	self:setData(tbl,self.m_idx)
end

function DLSCodeCell:onEnter()
	Dprint("@@ DLSCodeCell:onEnter")
	
	--registerScriptObserver(self, self.refreshData, "MSG_GET_BOOK_DATA")
	--local cmd = DLSCodeController:getInstance():getCmdManager()
	--cmd:reqBook()
end

function DLSCodeCell:onExit()
	Dprint("@@ DLSCodeCell:onExit")
	
	--unregisterScriptObserver(self, "MSG_GET_BOOK_DATA")
	
end


function DLSCodePopup:create(data)
    local view = DLSCodePopup.new()
    Drequire("game.CommonPopup.DLSCode.ui.DLSCodePopup_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function DLSCodePopup:ctor()
  
end

function DLSCodePopup:initView(data)
   
    self.ui.m_titleLabel:setString(getLang("52660821"))
    self:registerTouchFuncs()

    self.m_callback = callback
	self.m_uuid = data.uuid
	self.m_bookUid = data.boodUid
    self.m_select = -1
    self.m_cell = {}
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("52660815"))
    self:createTableView()
    
	--初始化ScrollView
	local viewSize = self.ui.m_optionListNode:getContentSize()
	self.m_scrollView = cc.ScrollView:create()
	self.m_scrollView:setViewSize(viewSize)
	self.m_scrollView:ignoreAnchorPointForPosition(true)
	self.m_scrollView:setPosition(cc.p(0,0))
	self.m_scrollView:setDirection(1)
	self.m_scrollView:setClippingToBounds(true)
	self.m_scrollView:setBounceable(true)
	self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.ui.m_optionListNode:addChild(self.m_scrollView)
	self.m_attributeArr = {}
	self.ui.m_attributeLab:setString(getLang("52660822"))
	self.ui.m_optionLab:setString(getLang("52660801"))
	self:refreshData()
    return true
end

function DLSCodePopup:refreshData()
	local model = DLSCodeController:getInstance():getModel()
	self.m_data = model:getBookData()

	self.ui.m_dumpNode:setVisible(#self.m_data == 0)
	self.ui.m_optionEmpLab:setVisible(#self.m_data == 0)
	
	self.ui.m_optionEmpLab:setString(getLang("52660825"))
	self.ui.m_attributeEmpLab:setString(getLang("52660823"))
	if self.m_scrollView and self.m_scrollView.getContainer then
		self.m_scrollView:getContainer():removeAllChildren()
	end
	self.m_cell = {}
	if #self.m_data <= 0 then
		self.ui.m_confirmBtn:setEnabled(false)
		return
	end
	table.sort(self.m_data,function(a,b)
		return tonumber(a.index) < tonumber(b.index)
	end)
	local maxBookNum = model:getBookMaxNum()
	local c_h = 180
	local count = math.max(maxBookNum, #self.m_data)
	local rowCount = math.ceil(count / 4)
	local height = rowCount * c_h + c_h / 2
	local y = height - c_h / 2 + 10
	local viewSize = self.m_scrollView:getViewSize()
	local callback = function(idx)
		
		for i = 1, #self.m_cell, 1 do
			local cell = self.m_cell[i]
			if cell and i ~= idx then
				cell:setSelect(false )
			end
		end
		self.m_select = idx
		--self:refreshOptionTool()
		self:showAttribute()
	end
	-- 列表
	for i = 1, #self.m_data, 1 do
		
		local cell = DLSCodeCell:create(callback)
		if cell then
			cell:setData(self.m_data[i],i)
			cell:setAnchorPoint(cc.p(0,0.5))
			local x = i%4 == 0 and 4 or i%4 
			local xx = x * (96/2)+15 + (x-1)*82
			cell:setPosition(cc.p(xx,y))
			if i%4 == 0 then
				y = y - c_h  
			end
			local used = self.m_data[i].uuid == self.m_bookUid
			cell:setUsedState(used)
			cell:setSelect(used)
			self.m_cell[i] = cell
			self.m_scrollView:addChild(cell)
			if used then
				self.m_select = i
			end
		end
	end
	self.m_scrollView:setContentSize(CCSize(viewSize.width,height))
    self.m_scrollView:setContentOffset(CCPoint(0,viewSize.height - height))
	self:showAttribute()
end



function DLSCodePopup:createTableView( parent, direction )
	self.m_tableView = cc.TableView:create(self.ui.m_attributeListNode:getContentSize())
	self.m_tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_attributeListNode:addChild(self.m_tableView)
   
end
function DLSCodePopup:showCodeView()

end


-- function DLSCodePopup:selectCallBack(idx)
--     for i = 1, #self.m_cell, 1 do
--         if self.m_cell[i] then
--             self.m_cell[i]:setSelect(idx == i)
--         end
--     end
--     self.m_select = idx
    
-- end

function DLSCodePopup:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return 0, 0
	end
    return 510, 39
end

function DLSCodePopup:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.m_attributeArr) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.m_attributeArr[idx]
	if cell then
		cell:refreshCell(tid, idx)
	else
		cell = DLSCodeAttributeCell:create(tid,idx)
	end
	return cell
end

function DLSCodePopup:numberOfCellsInTableView(table)
	return #self.m_attributeArr
end

function DLSCodePopup:showAttribute()
	if self.m_select <= 0 then
		self.ui.m_attributeEmpLab:setVisible(true)
		return
	end
	self.m_attributeArr = {}
	self.ui.m_attributeEmpLab:setVisible(false)
	local arr = string.split(self.m_data[self.m_select].effect,"|")
	for key, v in pairs(arr) do
		local value = string.split(v,":")
		if tonumber(value[2]) ~= 0 then
			table.insert(self.m_attributeArr,v)
		end
	end
    if #self.m_attributeArr >0 then
		--local upConfig = DLSCodeController:getInstance():getConfigModel():getUpConfigByLevel(data.configId,0)
		--local desc = getLang(DataController.LuaEffectController:getEffectDescStr(upConfig.effect_id))
		--self.ui.m_attributeName:setString(desc)
	end
	-- table.sort(self.m_attributeArr,function(d1, d2)
	-- 	-- body
	-- 	return tonumber(d1.level) < tonumber(d2.level)
	-- end)
	local bookUuid = self.m_cell[self.m_select]:getBookUuid()
	if self.m_cell[self.m_select]:getIsSelect() == false then
		self.m_attributeArr = {}
	end

	self.m_tableView:reloadData()
end

function DLSCodePopup:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function DLSCodePopup:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function DLSCodePopup:onTouchMoved(x, y)
end

function DLSCodePopup:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        --self:closeSelf()
    end
end

function DLSCodePopup:onCleanup()
end

function DLSCodePopup:onDumpClick()
	local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeView"):create()
    PopupViewController:addPopupInView(view)  
	self:closeSelf()
end

function DLSCodePopup:onConfirmClick()
    if self.m_select > 0 and self.m_select <= #self.m_cell then
        if not self.m_cell[self.m_select] then
			return
		end
        local bookUuid = self.m_cell[self.m_select]:getBookUuid()
        -- if self.m_callback then
        --     self.m_callback(itemId, count)
        -- end
		if bookUuid == self.m_bookUid and self.m_cell[self.m_select]:getIsSelect() == true then
			self:closeSelf()
			return
		end
		if bookUuid == self.m_bookUid and self.m_cell[self.m_select]:getIsSelect() == false then
			DLSCodeController:getInstance():getCmdManager():bookRemove(bookUuid)
		else
			DLSCodeController:getInstance():getCmdManager():bookEquip(bookUuid,self.m_uuid)
		end
    end
    self:closeSelf()
end

function DLSCodePopup:onCloseButtonClick()
    
    self:closeSelf()
end

function DLSCodePopup:onEnter()
	LuaScriptGuideController:getInstance():addUI("Jump_Dragon_Spell",self.ui.m_pControlButton20)

        -- 需拥有龙语神殿建筑(431000)，怀旧服额外判断开服时间，非怀旧服只判断功能开关
    if GlobalDataCtr.checkIsGreenServer() and CCCommonUtilsForLua:isFunOpenByKey("dragon_spell") and (tonumber(FunBuildController:call("getBuildLvByType", 431000)) or 0) > 0 then
        local scatter = require("unlock_system.UnlockConditionSettingStore").getScatterByName("dragon_spell_unlock_condition")
        local  shouldPushGuide = scatter ~= "" and require("unlock_system.UnlockController").getInstance():checkWithDetail({ scatter_spec_detail = scatter })
       
        if shouldPushGuide then
            --LuaScriptGuideController:getInstance():push("54073601")
        end
    end
end

function DLSCodePopup:onExit()
end

return DLSCodePopup