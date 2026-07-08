-- 庇护所解雇界面
local Glory6NewArmyFireView = class("Glory6NewArmyFireView",
	function()
		return PopupBaseView:create()
	end
)

function Glory6NewArmyFireView:create(params)
	local view = Glory6NewArmyFireView.new()
	Drequire("game.Glory6.Glory6NewArmyFireView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function Glory6NewArmyFireView:initView(params)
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

	self.armyId = params.id
	self.ui.m_fireLabel:setString(getLang("102377", params.armyName))
	self.m_curNum = 0
	self.ui.m_fireBtn:setEnabled(self.m_curNum > 0)
	self.m_maxNum = atoi(params.weakNum)
	self.ui.m_numMaxText:setString("/" .. self.m_maxNum)
	self.m_controlSlider = self:initSliderBar(self.ui.m_sliderContainer, 0, self.m_maxNum, self.m_editBox)
    self.m_editBox = self:initEditBox(self.ui.m_editBoxNode, 1, self.m_controlSlider, self.ui.m_fireBtn)

    local function valueChanged (pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
		local changedInt = math.ceil(pControl:getValue())
		self.m_curNum = changedInt
		self.ui.m_fireBtn:setEnabled(self.m_curNum > 0)
        self.m_editBox:setText(tostring(changedInt))
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256)

	return true
end

function Glory6NewArmyFireView:initEditBox(editNode, inputType, sliderBar, btn)
    editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
	sprite9:setInsetBottom(1)
	sprite9:setInsetLeft(1)
	sprite9:setInsetRight(1)
	sprite9:setInsetTop(1)
    local editBox = CCEditBox:create(editSize, sprite9)
    local inputLen = 20
    if inputType == 1 then -- 数字
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    elseif inputType == 2 then -- 邮箱
        inputLen = 40
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR)
    else
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    end
	-- editBox:setText(getLang(""))
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontColor(cc.c3b(255, 255, 255))
	editBox:setFontSize(20)
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
			
        elseif tostring(pSender) == "changed" then
            
            -- 输入内容改变时调用
            editBox:setFontColor(cc.c3b(255, 255, 255))
            editBox:setText(editBox:getText())

            if btn and editBox:getText() == "" then
                btn:setEnabled(false)
            end
            
            if sliderBar then
                sliderBar:setValue(editBox:getText())
            end
		end
	end
    editBox:registerScriptEditBoxHandler(editCB) 
    return editBox
end

function Glory6NewArmyFireView:initSliderBar(barNode, minNum, maxNum, editBox)
    barNode:removeAllChildren()
    --滑动条
    local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
    local progImg = CCLoadSprite:createSprite( "huadongtiao2.png") 
    local bgImg =  CCLoadSprite:createSprite( "huadongtiao3.png") 
    progImg:setScaleY((barNode:getContentSize().height - 6) / progImg:getContentSize().height)
    bgImg:setContentSize(barNode:getContentSize())
    bgImg:setVisible(false)
    local controlSlider = cc.ControlSlider:create(bgImg,progImg,thunmImg)
    controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
    controlSlider:setPosition(CCPoint(barNode:getContentSize().width / 2,barNode:getContentSize().height / 2))
    controlSlider:setEnabled( true )
    controlSlider:setMinimumValue(minNum)
    controlSlider:setMaximumValue( tonumber(maxNum) )
    --注册
    local function valueChanged(pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
        local changedInt = math.ceil(pControl:getValue())
        if editBox then
            editBox:setText(tostring(changedInt))
        end
    end
    controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    barNode:addChild(controlSlider)
    return controlSlider
end

function Glory6NewArmyFireView:onAddClick()
    if self.m_curNum < self.m_maxNum then
        self.m_curNum = self.m_curNum + 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

function Glory6NewArmyFireView:onSubClick()
	if self.m_curNum > 0 then
        self.m_curNum = self.m_curNum - 1
        self.m_editBox:setText(tostring(self.m_curNum))
        self.m_controlSlider:setValue(self.m_curNum)
    end
end

function Glory6NewArmyFireView:onFireBtnClick()
	if self.m_curNum > 0 then
		local function fun0()
			utils.requestServer('weakness.fire', 
			{{"armyId",CCString:create(self.armyId)}, 
			 {"num",CCInteger:create(self.m_curNum)}}, nil, function ( tbl )
					dump(tbl, "weakness.fire", 10)
					require("game.Glory6.Glory6Manager").syncWeakArmyByDismiss(tbl)
					CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
					CCSafeNotificationCenter:postNotification(MSG_TROOPS_CHANGE)
					self:call("closeSelf")
			end )
			
		end

		YesNoDialog:call("show", getLang("102376"), cc.CallFunc:create(fun0))
	end
end

function Glory6NewArmyFireView:onEnter( )

end

function Glory6NewArmyFireView:onExit( )
	
end

function Glory6NewArmyFireView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_sprBG, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function Glory6NewArmyFireView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function Glory6NewArmyFireView:onCloseButtonClick()
	self:call("closeSelf")
end

return Glory6NewArmyFireView