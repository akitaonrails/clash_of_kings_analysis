
local DLSCodeToolPopup = class("DLSCodeToolPopup", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DLSCodeToolCell = class("DLSCodeToolCell",
	function()
		return cc.Layer:create() 
	end
)
local sliderMin = 1
DLSCodeToolCell.__index = DLSCodeToolCell
function DLSCodeToolCell:create(config, idx,callback,changeCallBack)
	local node = DLSCodeToolCell.new()
	if (node:initNode(config, idx,callback,changeCallBack)) then
		return node
	end
end

function DLSCodeToolCell:initNode(config, idx,callback,changeCallBack)
	local ccbUri = "DLSCodeToolCell.ccbi"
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
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	self.m_curNum = 1

	self.m_callback = callback
	self.m_changeCallBack = changeCallBack
    self:refreshCell(config, idx)
	return true
end

function DLSCodeToolCell:refreshCell( config, idx )
	self.m_config = config
    local arr = string.split(config,";")
    local itemId = arr[1]
    self.m_itemId = itemId
    self.m_idx = idx
    self:setTool()
    
	self.m_maxNum = tonumber(arr[2])
    --LibaoCommonFunc.createItemInfoShow(itemData, self.m_iconSpNode, 75, nil, self.m_iconNumLabel, nil, self.isReceive)
    self:initSolider()
    self.m_maxNumLab:setString("/"..self.m_maxNum)
end

function DLSCodeToolCell:setTool()
	local count = 0
	local tinfo = ToolController:call("getToolInfoForLua", atoi(self.m_itemId))
    if tinfo then
        local name = tinfo:call("getName")
        local desc = getLang(tinfo:getProperty("des"))
        self["m_desLab"]:setString(desc)
        self["m_nameLab"]:setString(name)
        count = tinfo:call("getCNT")
        local icon = tinfo:getProperty("icon") .. ".png"
        local color = tinfo:getProperty("color") 
        local color_bg = CCCommonUtilsForLua:call("getToolBgByColor", color)
        local sf = CCLoadSprite:call("getSF",icon)
        if sf then
            --self.m_cardSp:setSpriteFrame(sf)
        end
		
        self.m_colorSpr:setSpriteFrame(CCLoadSprite:call("getSF",color_bg))
    end
   
    self.m_iconSpNode:removeAllChildren()
    --self.m_iconSpNode:setVisible(false)
	self.m_iconNumLabel:setString("")
    local itemData = {}
    itemData.type = 0
    itemData.itemId = self.m_itemId
    itemData.desScale = 1
    itemData.num = count
    LibaoCommonFunc.createItemInfoShow(itemData,self.m_iconSpNode, 60, nil, self.m_iconNumLabel, nil, true)
	self.m_iconSpNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
end

function DLSCodeToolCell:initSolider()
    --文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.m_editNode:getContentSize().width / 2,self.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	--self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	-- self.m_editBox:setText("0")
	self.m_editBox:setPlaceHolder('1')
	if self.m_maxNum <= 0 then
		self.m_editBox:setPlaceHolder("1")
		self.m_maxNum = 0
		self.m_curNum = 0
		sliderMin = 0
			
	end
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
			-- sender:selectedAll() --光标进入，选中全部内容
		elseif tostring(pSender) == "ended" then
			-- 当编辑框失去焦点并且键盘消失的时候被调用
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用			
			if self.m_editBox:getText() ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_maxNum), sliderMin)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle()
			end
		elseif tostring(pSender) == "changed" then
			if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
				self.m_editBox:setText(self.m_editLastTime)
			end
			self.m_editLastTime = self.m_editBox:getText()
			if self.m_editLastTime == "0" then
				self.m_editLastTime = "1"
			end
			-- 输入内容改变时调用	
			if tonumber(self.m_editLastTime) ~= nil then
				local num = tonumber(self.m_editLastTime)
				num = math.max(math.min(num, self.m_maxNum), sliderMin)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle()
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.m_editNode:addChild(self.m_editBox)

    --滑动条
	local thunmImg = CCLoadSprite:createSprite("huadongtiao.png")
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	local size = self.m_barNode:getContentSize()
    m_sliderBg:setContentSize(self.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", 220 / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.m_barNode:getContentSize().width / 2,self.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 1)
	self.m_controlSlider:setMaximumValue( self.m_maxNum )
	--注册
  	local function valueChanged(pSender)
	    if nil == pSender then
	        return
	    end           
	    local pControl = pSender
	    local changedInt = math.ceil(pControl:getValue())
		if changedInt > self.m_maxNum then
			changedInt = self.m_maxNum
		end
	    --self.m_editBox:setText(tostring(changedInt));
	    self.m_curNum = changedInt
		self:changeTitle()
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.m_barNode:addChild(self.m_controlSlider)

end
function DLSCodeToolCell:changeTitle()
    self.m_editBox:setText(tostring(self.m_curNum));
    if self.m_curNum > 1 and self.m_selectBg:isVisible() == false then
		self:onSelectClick()
	end
	if  self.m_changeCallBack then
        self.m_changeCallBack(self.m_idx)
    end
end

function DLSCodeToolCell:onSubClick()
	--print("DLSCodeToolCell:onSubClick")
	local sliderValue = self.m_controlSlider:getValue() - 1
	sliderValue = math.max(sliderMin,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle()
end

function DLSCodeToolCell:onAddClick()
	--print("DLSCodeToolCell:onAddClick")
	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle()
end
function DLSCodeToolCell:onSelectClick()
    --self.m_selectBg:setVisible(not  self.m_selectBg:isVisible())
    if  self.m_callback then
        self.m_callback(self.m_idx)
    end
end

function DLSCodeToolCell:getValue()
    return self.m_curNum
end

function DLSCodeToolCell:setSelect(select)
	if not select then
		self.m_curNum = 1
		self.m_controlSlider:setValue(1)
	end
    self.m_selectBg:setVisible( select)
	self:changeTitle()
end

function DLSCodeToolCell:onClickConfirm()
    local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.m_itemId)
    PopupViewController:call("addPopupView", view)
end

function DLSCodeToolCell:onEnter()

	registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
end

function DLSCodeToolCell:onExit()

	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	
end

function DLSCodeToolCell:onPaySuccess()
	self:setTool()
end

function DLSCodeToolPopup:create(callback,pageId)
    local view = DLSCodeToolPopup.new()
    Drequire("game.CommonPopup.DLSCode.ui.DLSCodeToolPopup_ui"):create(view, 1)
    if view:initView(callback,pageId) then return view end
end

function DLSCodeToolPopup:ctor()
  
end

function DLSCodeToolPopup:initView(callback,pageId)
   
    self.ui.m_titleLabel:setString(getLang("52660814"))
    self:registerTouchFuncs()
   -- self:initTableView()
   -- self:setTableView()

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

    self.m_callback = callback
    local config = DLSCodeController:getInstance():getConfigModel():getDragonSpellPageById(pageId)
    self.m_tooArr = string.split(config.optional_items,"|")
    self.m_select = -1
    self.m_cell = {}
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("52660815"))
    self:createTableView()
    
    return true
end

function DLSCodeToolPopup:createTableView( parent, direction )
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end


function DLSCodeToolPopup:selectCallBack(idx)
	if self.m_select == idx then
		return
	end
	self.m_select = idx
    for i = 1, #self.m_cell, 1 do
        if self.m_cell[i] then
            self.m_cell[i]:setSelect(idx == i)
        end
    end
    

	
end

function DLSCodeToolPopup:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.m_tooArr) then
		return 0, 0
	end
    return 510, 153
end

function DLSCodeToolPopup:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.m_tooArr) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.m_tooArr[idx]
	if cell then
		cell:refreshCell(tid, idx)
	else
        local callback = function(idx)
          
            self:selectCallBack(idx)
        end
		local change_callback = function(idx)
            self:changeConsume(idx)
        end
		cell = DLSCodeToolCell:create(tid,idx,callback,change_callback)
	end
    self.m_cell[idx] = cell
	return cell
end

function DLSCodeToolPopup:numberOfCellsInTableView(table)
	return #self.m_tooArr
end


function DLSCodeToolPopup:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function DLSCodeToolPopup:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function DLSCodeToolPopup:onTouchMoved(x, y)
end

function DLSCodeToolPopup:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function DLSCodeToolPopup:onCleanup()
end

function DLSCodeToolPopup:changeConsume(idx)
	if idx ~= self.m_select then
		return
	end
	local arr = string.split(self.m_tooArr[idx],";")
	local itemId = arr[1]
	local count = self.m_cell[idx]:getValue()
    local config = DLSCodeController:getInstance():getConfigModel():getSpellItemById(itemId)
	local consume = tonumber(config.unlock_num)*count
	local des = config.type == "1" and "52660836" or "52660835"
	self.ui.m_xiaohaoLab:setString(getLang(des,consume))
end

function DLSCodeToolPopup:onConfirmClick()
	if self.m_select <= 0 then
		self:closeSelf()
		return
	end
    if self.m_select <= #self.m_tooArr then
        local arr = string.split(self.m_tooArr[self.m_select],";")
        local itemId = arr[1]
        local count = self.m_cell[self.m_select]:getValue()
        if self.m_callback then
            self.m_callback(itemId, count)
        end
    end
    self:closeSelf()
end

function DLSCodeToolPopup:onCloseButtonClick()
    
    self:closeSelf()
end

function DLSCodeToolPopup:onEnter()
end

function DLSCodeToolPopup:onExit()
end

return DLSCodeToolPopup