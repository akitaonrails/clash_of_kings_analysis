local UseItemSelectUI = class("UseItemSelectUI", function()
    return PopupBaseView:create()
end)
---传入数据
-- {
--     minNum = 0,
--     maxNum = 0,
--     okCallBack = nil,
--     cancelCallBack = nil
--     itemId = 0
 --       level =0

-- }



function UseItemSelectUI:ctor(data,ccb)
   self.data = data
   self.m_curNum = self.data.minNum
   dump(self.data,"UseItemSelectUI---self.data")
end
   

function UseItemSelectUI:create(data,ccb)
    local ccbi =  ccb == nil and "game.FestivalActivities.kingdomTrans.UseItemSelectUI_ui" or ccb
    local view = UseItemSelectUI.new(data,ccb)
    Drequire(ccbi):create(view, 0)
    if view:initView() then return view end
end
function UseItemSelectUI:onEnter()
   --registerScriptObserver(self, self.onCancelButtonClick, PAYMENT_COMMAND_RETURN)
end
function UseItemSelectUI:onExit()
   --unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
  
end


function UseItemSelectUI:initView()
    dump(self.actId,"UseItemSelectUI----")
  

    --文本框
    local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
    self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
    self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox:setFontSize(22)
    self.m_editBox:setFontColor(cc.c3b(255,255,255))
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox:setPlaceHolder(self.data.minNum)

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
                num = math.max(math.min(num, self.data.maxNum), self.data.minNum)
                self.m_curNum = num
                self.m_controlSlider:setValue(self.m_curNum)
                self:refreshText(self.m_curNum)
            end
        elseif tostring(pSender) == "changed" then
            if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
                self.m_editBox:setText(self.m_editLastTime)
            end
            self.m_editLastTime = self.m_editBox:getText()
            -- 输入内容改变时调用       
            if tonumber(self.m_editBox:getText()) ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.data.maxNum), self.data.minNum)
                self.m_curNum = num
                self.m_controlSlider:setValue(self.m_curNum)
                self:refreshText(self.m_curNum)
            end
        end
    end

    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    self.ui.m_editNode:addChild(self.m_editBox)
    
    ----滑动条--------
    local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png")
    local progImg = CCLoadSprite:createSprite( "PRO_lvse.png") 
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    m_sliderBg:setContentSize(self.ui.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
    self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
    self.m_controlSlider:call("setProgressScaleX", self.ui.m_barNode:getContentSize().width / progImg:getContentSize().width)
    self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
    self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
    self.m_controlSlider:setEnabled( true )
    self.m_controlSlider:setMinimumValue(self.data.minNum)
    self.m_controlSlider:setMaximumValue( tonumber(self.data.maxNum) )

    local function valueChanged(pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
        -- print("XXXXXXX:"..pControl:getValue())
        local changedInt = math.ceil(pControl:getValue())
        if changedInt > self.data.maxNum then
            changedInt = self.data.maxNum
        end
        self.m_editBox:setText(tostring(changedInt));
        self.m_curNum = changedInt
        self:refreshText(self.m_curNum)
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.ui.m_barNode:addChild(self.m_controlSlider)
      


    self:handleExtraUI()

    registerTouchHandler(self)
    return true
end

function UseItemSelectUI:handleExtraUI()

   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Btn1,   self.data.btn1Name)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Btn2, self.data.btn2Name)

        ---  道具数量

    self.ui.m_numMaxText:setString("/"..self.data.maxNum)
  
   
      self.ui.m_numinfo:setString("")
  
    self:refreshText(self.m_curNum)

end

function UseItemSelectUI:refreshText( num )
    if self.data.content  then
        if self.data.contentNum then
           self.ui.m_numinfo:setString(getLang(self.data.content,self.data.contentNum *  self.m_curNum))
           if self.data.itemName then
                self.ui.m_numinfo:setString(getLang(self.data.content, self.m_curNum, self.data.itemName))
            end
        else
             self.ui.m_numinfo:setString(getLang(self.data.content))
        end
    end 

end



function UseItemSelectUI:onClickBtn2()
   if self.data.okCallBack then
      self.data.okCallBack(self.m_curNum)
   end
   
end

function UseItemSelectUI:onClickBtn1()
    if self.data.cancelCallBack then
          self.data.cancelCallBack()
    end
   
    if  self.data.isSupportMaxBtn  then
        self:onClickBtnMax()
    end

    
   
end

function UseItemSelectUI:onClickBtnMax(  )
    self.m_curNum = self.data.maxNum
    self.m_controlSlider:setValue(self.m_curNum)
    self:refreshText(self.m_curNum)
end

function UseItemSelectUI:onSubClick()
    --print("ToolNumSelectView:onSubClick")
    local sliderValue = self.m_controlSlider:getValue() - 1
    sliderValue = math.max(self.data.minNum,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:refreshText(self.m_curNum)
end

function UseItemSelectUI:onAddClick()
    --print("ToolNumSelectView:onAddClick")
    local sliderValue = self.m_controlSlider:getValue() + 1
    sliderValue = math.min(self.data.maxNum,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:refreshText(self.m_curNum)
end

function UseItemSelectUI:onTouchBegan( x,y )
    if not touchInside(self.ui.m_touchNode, x, y) then
        return true
    end
    return false
end


function UseItemSelectUI:onTouchEnded( x,y )
    if not touchInside(self.ui.m_touchNode, x, y) then
          PopupViewController:call("removePopupView", self)
    end
end




return UseItemSelectUI
