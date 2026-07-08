
local NewAllianceBossDonateView = class("NewAllianceBossDonateView", PopupBaseView)


local sliderMin = 1
function NewAllianceBossDonateView:create(data)
	local view = NewAllianceBossDonateView.new()
	
	Drequire("game.allianceBossNew.NewAllianceBossDonateView_ui"):create(view, 1)
	
    view:initView(data)
	return view
end

function NewAllianceBossDonateView:initView(data)
	self.ui.m_titleLabel:setString(getLang("52793269"))

	self.m_data = data
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
	Drequire('game.allianceBossNew.NewAllianceBossController')
	self.ctl = NewAllianceBossController.getInstance()

	local config = self.ctl:territoryConfigByIndex(self.m_data.index)
	local itemArr = string.split(config.donate_goods,";")

	local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemArr[1],"icon").. ".png"
	local description = luaXmlController:getPropByIdGroup("goods", itemArr[1], "description")
	local name = luaXmlController:getPropByIdGroup("goods", itemArr[1], "name")
	local color = CCCommonUtilsForLua:call("getPropByIdGroup","goods", itemArr[1], "color")
    local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color)))
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 108, true)
    self.ui.m_iconNode:addChild(iconBg)

	local frame = CCLoadSprite:call("createSprite", iconName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 108, true)
	self.ui.m_iconNode:addChild(frame)

	self.ui.m_itemName:setString(getLang(name))
	self.ui.m_itemDesLab:setString(getLang(description))
	
	self.m_maxNum = 0
	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(itemArr[1]))
    if toolInfo then	
		local count = toolInfo:call("getCNT")
		self.m_maxNum = math.floor(count/tonumber(itemArr[2]))
	end
	
	local exp_arr = string.split(config.trap_level,"|")
	self.m_maxNum = self.m_maxNum > tonumber(exp_arr[#exp_arr])/tonumber(config.donate_exp) and tonumber(exp_arr[#exp_arr])/tonumber(config.donate_exp) or self.m_maxNum
	self.m_curNum = self.m_maxNum > 1 and 1 or 0

	self:initSolider()
	
    return true
end

function NewAllianceBossDonateView:onDonateClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local c = self:getValue()
	if self.m_curNum <= 0 then
		 CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
		return
	end
	self.ctl:getCmdManager():reqDonate(self.m_data.id,self.m_curNum)

end

function NewAllianceBossDonateView:initSolider()
    --文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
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
	self.m_controlSlider:call("setProgressScaleX", 220 / progImg:getContentSize().width)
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

end
function NewAllianceBossDonateView:changeTitle()
    self.m_editBox:setText(tostring(self.m_curNum));
    if self.m_curNum > 1 then
		--self:onSelectClick()
	end
	if  self.m_changeCallBack then
        self.m_changeCallBack(self.m_idx)
    end
end

function NewAllianceBossDonateView:onSubClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	--print("DLSCodeToolCell:onSubClick")
	local sliderValue = self.m_controlSlider:getValue() - 1
	sliderValue = math.max(sliderMin,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle()
end

function NewAllianceBossDonateView:onAddClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	--print("DLSCodeToolCell:onAddClick")
	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle()
end

function NewAllianceBossDonateView:getValue()
    return self.m_curNum
end

function NewAllianceBossDonateView:onEnter()
	gNotifierCenter:listen("allianceNewBoss.scheduleInfo", self.onGetData, self)
	gNotifierCenter:listen("allianceNewBoss.donate", self.onDonate, self)

	--gNotifierCenter:listen("get_next_data", self.onSendCmd, self)
	
end

function NewAllianceBossDonateView:onExit()
	
	gNotifierCenter:ignore("allianceNewBoss.donate", self.onDonate, self)
	gNotifierCenter:ignore("allianceNewBoss.scheduleInfo", self.onGetData, self)
	
end

function NewAllianceBossDonateView:onDonate(params)
	self:closeSelf()
end

function NewAllianceBossDonateView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_pLayerColor37, x, y) then
        self.touchType = 1
        return true
    end
    return false
end

function NewAllianceBossDonateView:onTouchMoved(x, y)

end

function NewAllianceBossDonateView:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_pLayerColor37, x, y) then
       self:closeSelf()
    end
end

function NewAllianceBossDonateView:onCloseButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:closeSelf()
end

return NewAllianceBossDonateView