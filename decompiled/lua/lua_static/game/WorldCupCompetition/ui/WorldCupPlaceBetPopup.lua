
local WorldCupPlaceBetPopup = class("WorldCupPlaceBetPopup", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
local WorldCupPlaceBetCell = class("WorldCupPlaceBetCell", function()
    return cc.TableViewCell:new()
end)

local function getStateText(state)
    if state == "HOME" then
        return getLang("53171905")
    elseif state == "DRAW" then
        return getLang("53171906")
    elseif state == "AWAY" then
        return getLang("53171907")
    end
    return tostring(state or "")
end

local EDITBOX_FONT_SIZE_BASE = 18
local EDITBOX_FONT_SIZE_MIN = 10

local function calcNumericEditBoxFontSize(text)
    local len = string.len(tostring(text or ""))
    if len <= 4 then
        return EDITBOX_FONT_SIZE_BASE
    end
    return math.max(EDITBOX_FONT_SIZE_MIN, math.floor(EDITBOX_FONT_SIZE_BASE * 4 / len))
end



function WorldCupPlaceBetCell:create(data, idx)
    local cell = WorldCupPlaceBetCell.new()
	Drequire("game.WorldCupCompetition.ui.WorldCupPlaceBetCell_ui"):create(cell)
   
    cell:initView()
    cell:refreshCell(data, idx)
    return cell
end

function WorldCupPlaceBetCell:initView()


    
end

function WorldCupPlaceBetCell:refreshCell(data, idx)
    self.m_data = data or {}
    self.m_idx = idx

    local state = self.m_data.state or self.m_data.m_state or ""

	local homeName = WorldCupCompetitionCtl:getInstance():getNameByCode(data.key.homeCode) 
	local awayName = WorldCupCompetitionCtl:getInstance():getNameByCode(data.key.awayCode) 
	self.ui.m_abbreviationL:setString(getLang(homeName.nameid))
	self.ui.m_abbreviationR:setString(getLang(awayName.nameid))
   
	local nationL = WorldCupCompetitionCtl:getInstance().getTeamFlagFrameName(data.key.homeCode)
    local nationR = WorldCupCompetitionCtl:getInstance().getTeamFlagFrameName(data.key.awayCode)

    self.ui.m_stateLab:setString(getStateText(data.select))

	self.ui.m_colorBg:setVisible(idx%2 == 0 and false or true)
	local sf = CCLoadSprite:call("getSF",nationL..".png")
	if sf then 
        self.ui.m_nationL:setSpriteFrame(sf)
    end
    sf = CCLoadSprite:call("getSF",nationR..".png")
	if sf then 
        self.ui.m_nationR:setSpriteFrame(sf)
    end
	self.ui.m_pLabelTTF41:setString("VS")
end

function WorldCupPlaceBetPopup:create(data,oddMap)
    local view = WorldCupPlaceBetPopup.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupPlaceBetPopup_ui"):create(view, 1)
    if view:initView(data,oddMap) then return view end
end

function WorldCupPlaceBetPopup:ctor()
  
end

function WorldCupPlaceBetPopup:initView(data,oddData)
   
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


    self.m_data = data
	local odd = {}
    local oddMultiply = 1
    for key, v in pairs(data) do
		local value = (oddData.oddMa and oddData.oddMap[key]) and oddData.oddMap[key] or oddData.oddDefualt
        local numValue = tonumber(value) or 1
		table.insert(odd, numValue)
        oddMultiply = oddMultiply * numValue
	end
    self.m_oddList = odd
    self.m_oddMultiply = oddMultiply
	
	
	self.m_maxNum = 0
    self.m_cell = {}
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("52660815"))
    self:createTableView()
    self:initSolider()
    return true
end


function WorldCupPlaceBetPopup:initSolider()
    --文本框
	
	local toolInfo = ToolController:call("getToolInfoForLua", atoi("36014026"))
    if toolInfo then
        local count = toolInfo:call("getCNT")
		local max = 1000000
		self.m_maxNum = count > max and max or count
	end
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(16)
	self.m_editBox:setMaxLength(12)
	--self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	-- self.m_editBox:setText("0")
	self.m_editBox:setPlaceHolder('1')
	local sliderMin = 1
	self.m_curNum = 1
	if self.m_maxNum <= 0 then
		self.m_editBox:setPlaceHolder("0")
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
	self.ui.m_editNode:addChild(self.m_editBox)
  

    --滑动条
	local thunmImg = CCLoadSprite:createSprite("huadongtiao.png")
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	local size = self.ui.m_barNode:getContentSize()
    m_sliderBg:setContentSize(self.ui.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", 380 / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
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
	self.ui.m_barNode:addChild(self.m_controlSlider)
	self:changeTitle()
end
function WorldCupPlaceBetPopup:changeTitle()
    local text = tostring(self.m_curNum)
    if self.m_editBox and not tolua.isnull(self.m_editBox) then
        self.m_editBox:setFontSize(calcNumericEditBoxFontSize(text))
	    self.m_editBox:setText(text)
    end
  
    --if self.m_curNum >= 1 then
		self.ui.m_getReward:setString(tostring(self.m_curNum*self.m_oddMultiply))
	--end
	local w = self.ui.m_getReward1:getContentSize().width + self.ui.m_toolIcon:getContentSize().width * 0.3 + 5 + self.ui.m_getReward:getContentSize().width
	self.ui.m_labNode:setContentSize(cc.size(w,30))
end

function WorldCupPlaceBetPopup:onSubClick()
	--print("DLSCodeToolCell:onSubClick")
	local sliderValue = self.m_controlSlider:getValue() - 1 
 	if sliderValue <= 0 then
		sliderValue = 1
	end
	--sliderValue = math.max(sliderMin,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle()
end

function WorldCupPlaceBetPopup:onAddClick()
	--print("DLSCodeToolCell:onAddClick")
	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle()
end

function WorldCupPlaceBetPopup:createTableView( parent, direction )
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


function WorldCupPlaceBetPopup:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.m_data) then
		return 0, 0
	end
    return 529, 78
end

function WorldCupPlaceBetPopup:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.m_data) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.m_data[idx]
	if cell then
		cell:refreshCell(tid, idx)
	else
       
		cell = WorldCupPlaceBetCell:create(tid,idx)
	end
    self.m_cell[idx] = cell
	return cell
end

function WorldCupPlaceBetPopup:numberOfCellsInTableView(table)
	return #self.m_data
end


function WorldCupPlaceBetPopup:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function WorldCupPlaceBetPopup:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function WorldCupPlaceBetPopup:onTouchMoved(x, y)
end

function WorldCupPlaceBetPopup:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function WorldCupPlaceBetPopup:onCleanup()
end


function WorldCupPlaceBetPopup:onConfirmClick()
	local toolInfo = ToolController:call("getToolInfoForLua", atoi("36014026"))
	local count = 0
    if toolInfo then
        count = toolInfo:call("getCNT")
		if count < 1 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("683373"))
			return
		end
	end
	
	local function confirm()
		local data = {}
		for k, v in pairs(self.m_data) do
			data[v.key.matchId] = v.select
		end
        WorldCupCompetitionCtl:getInstance():getCmd():reqMatchGuess(self.m_curNum,data)
    end
	local reward = self.m_curNum*self.m_oddMultiply
	--local content = getLang("53171826",self.m_curNum,reward)
	--local content = table.concat({'<s 20><c FFFFFFFF>',getLang('53171826'), self.m_curNum,'<c d52b2bff>', reward, '<c FFFFFFFF>'}, '')
	 
	local nameRich = '<s 20><c FFFFFFFF>' .. tostring(self.m_curNum or '') .. '<s 20><c FFFFFFFF>'
    local itemRich = '<s 20><c d52b2bff>' .. tostring(reward) .. '<s 20><c FFFFFFFF>'
    local content = table.concat({ '<s 22><c FFFFFFFF>', getLang('53171826', nameRich, itemRich) })

	local view = Drequire("game.WorldCupCompetition.ui.WorldCupPlaceBetConfirmDlg"):create(content,confirm)
	PopupViewController:addPopupView(view)

end
function WorldCupPlaceBetPopup:onMarchGuess(param)
	if param.flag then
		self:closeSelf()
	end
end

function WorldCupPlaceBetPopup:onCloseButtonClick()
    
    self:closeSelf()
end

function WorldCupPlaceBetPopup:onEnter()
	gNotifierCenter:listen("fifa2026WorldCupGuess.match_guess", self.onMarchGuess, self)
end

function WorldCupPlaceBetPopup:onExit()
	gNotifierCenter:ignore("fifa2026WorldCupGuess.match_guess", self.onMarchGuess, self)
end

return WorldCupPlaceBetPopup