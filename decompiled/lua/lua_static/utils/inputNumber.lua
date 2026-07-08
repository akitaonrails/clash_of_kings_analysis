-- @Author: tangwen
-- @Desc:   输入数字控件
-- @Note:   None

local inputNumber = class("inputNumber",cc.Node)
utils.inputNumber = inputNumber

function inputNumber:ctor( number_range, ccbi_path, cur_num, params)
    number_range = number_range or {0,100}
    self.m_minNum,self.m_maxNum = unpack(number_range)
    self.m_minNum = self.m_maxNum == 0 and 0 or self.m_minNum
    self.m_curNum = cur_num
    ccbi_path = ccbi_path or 'ccbi/InputNumber.ccbi'
    utils.loadCCB( self, ccbi_path )

    if params then
        self.m_thumbImg =  params.thumbImg
        self.m_progImg =  params.progImg
        self.m_bgImg =  params.bgImg
        self.m_editImage =  params.editImage
        self.m_addImg =  params.addImg
        self.m_subImg =  params.subImg
        if params.editSize then
            self.m_editNode:setContentSize(params.editSize)
        end
    end
    self:initEditBox()
end

function inputNumber:initEditBox(  )
    --文本框
    local img = CCLoadSprite:call("createScale9Sprite", self.m_editImage or "frame_text2.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.m_editBox = cc.EditBox:create(self.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
    self.m_editBox:setPosition(self.m_editNode:getContentSize().width / 2,self.m_editNode:getContentSize().height / 2)
    self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox:setFontSize(22)
    self.m_editBox:setFontColor(cc.c3b(255,255,255))
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
    self.m_editBox:setPlaceHolder(tostring(self.m_minNum))
    if self.m_maxNum <= 0 then
        self.m_editBox:setPlaceHolder("0")
    end
    self.m_editLastTime = "0"--控制数字输出
    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
        elseif tostring(pSender) == "ended" then
        elseif tostring(pSender) == "return" then
            if self.m_editBox:getText() ~= nil then
                local num = atoi(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxNum), self.m_minNum)
                self.m_curNum = num
                self.m_controlSlider:setValue(self.m_curNum)
                self:changeTitle(self.m_curNum)
            end
        elseif tostring(pSender) == "changed" then
            if string.len(self.m_editBox:getText()) >= 0 and tonumber(self.m_editBox:getText()) == nil then
                self.m_editBox:setText(self.m_editLastTime)
            end
            self.m_editLastTime = self.m_editBox:getText()
            if tonumber(self.m_editBox:getText()) ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxNum), self.m_minNum)
                self.m_curNum = num
                self.m_controlSlider:setValue(self.m_curNum)
                self:changeTitle(self.m_curNum)
            end
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB)
    self.m_editBox:setText(self.m_minNum < 1 and 1 or self.m_minNum)
    self.m_editNode:addChild(self.m_editBox)
    --滑动条
    local thunmImg = CCLoadSprite:createSprite(self.m_thumbImg or "huadongtiao1.png")
    local progImg = CCLoadSprite:createSprite(self.m_progImg or "huadongtiao2.png") 
    local bgImg =  CCLoadSprite:createSprite(self.m_bgImg or "huadongtiao3.png") 
    bgImg:setContentSize(self.m_barNode:getContentSize())
    bgImg:setVisible(false)
    self.m_controlSlider = cc.ControlSlider:create(bgImg,progImg,thunmImg)
    self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
    self.m_controlSlider:setPosition(CCPoint(self.m_barNode:getContentSize().width / 2,self.m_barNode:getContentSize().height / 2))
    self.m_controlSlider:setEnabled( true )
    self.m_controlSlider:setMinimumValue( self.m_minNum < 0 and 0 or self.m_minNum )
    self.m_controlSlider:setMaximumValue( tonumber(self.m_maxNum) )
    --注册
    local function valueChanged(pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
        local changedInt = math.ceil(pControl:getValue())
        self.m_editBox:setText(tostring(changedInt))
        self.m_curNum = changedInt
        self:changeTitle(self.m_curNum)
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.m_barNode:addChild(self.m_controlSlider)
    if self.m_curNum then
        local num = math.max(math.min(self.m_curNum, self.m_maxNum), self.m_minNum)
        self.m_controlSlider:setValue(num)
    end

    if self.m_addImg then
        local picFrame = utils.getSafeSpriteFrame( self.m_addImg, "blankFrame.png" )
        if picFrame then
            self.m_addSpr:setSpriteFrame(picFrame)
        end
    end
    if self.m_subImg then
        local picFrame = utils.getSafeSpriteFrame( self.m_subImg, "blankFrame.png" )
        if picFrame then
            self.m_subSpr:setSpriteFrame(picFrame)
        end
    end
end

function inputNumber:getNumberChangeEvent(  )
    local numChangeEvent = self.m_numChangeEvent
    if not numChangeEvent then
        numChangeEvent = utils.getEventClass(  ):create()
        self.m_numChangeEvent = numChangeEvent
    end
    return numChangeEvent
end

function inputNumber:changeTitle(  )
    self:getNumberChangeEvent():emit(self.m_curNum)
end

function inputNumber:getNumber(  )
    return self.m_curNum or self.m_minNum
end

function inputNumber:onSubClick()
    local sliderValue = self.m_controlSlider:getValue() - 1
    sliderValue = math.max(self.m_minNum,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:changeTitle(self.m_curNum)
end

function inputNumber:onAddClick()
    local sliderValue = self.m_controlSlider:getValue() + 1
    sliderValue = math.min(self.m_maxNum,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:changeTitle(self.m_curNum)
end

function inputNumber:moveEditToSubBtnPos(  )
    self.m_editNode:setPosition( cc.p(-175,4) )
    self.m_subBtn:setVisible( false )
    self.m_subbtn:setVisible( false )
end

return inputNumber