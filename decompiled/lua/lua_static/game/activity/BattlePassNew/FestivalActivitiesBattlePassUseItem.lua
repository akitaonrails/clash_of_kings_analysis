local FestivalActivitiesBattlePassUseItem = class("FestivalActivitiesBattlePassUseItem", function()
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



function FestivalActivitiesBattlePassUseItem:ctor(data,ccb)
   self.data = data
   self.m_curNum = self.data.minNum
end
   

function FestivalActivitiesBattlePassUseItem:create(data,ccb)
        CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    local ccbi =  ccb == nil and "game.activity.BattlePassNew.FestivalActivitiesBattlePassUseItem_ui" or ccb
    local view = FestivalActivitiesBattlePassUseItem.new(data,ccb)
    Drequire(ccbi):create(view, 0)
    if view:initView() then return view end
end
function FestivalActivitiesBattlePassUseItem:onEnter()
   --registerScriptObserver(self, self.onCancelButtonClick, PAYMENT_COMMAND_RETURN)
end
function FestivalActivitiesBattlePassUseItem:onExit()
   --unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
  
end


function FestivalActivitiesBattlePassUseItem:initView()
  

    --文本框
    local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")  
    img:setAnchorPoint(0.5, 0.5)
    -- self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
    -- self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
    -- self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
    -- self.m_editBox:setFontSize(22)
    -- self.m_editBox:setFontColor(cc.c3b(255,255,255))
    -- self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    -- self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    -- self.m_editBox:setPlaceHolder(self.data.minNum)

    self.m_editLastTime = "0"--控制数字输出

    -- local function editCB (strEventName,pSender)
    --     if tostring(pSender) == "began" then
    --         -- sender:selectedAll() --光标进入，选中全部内容
    --     elseif tostring(pSender) == "ended" then
    --         -- 当编辑框失去焦点并且键盘消失的时候被调用
    --     elseif tostring(pSender) == "return" then
    --         -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用            
    --         if self.m_editBox:getText() ~= nil then
    --             local num = tonumber(self.m_editBox:getText())
    --             num = math.max(math.min(num, self.data.maxNum), self.data.minNum)
    --             self.m_curNum = num
    --             self.m_controlSlider:setValue(self.m_curNum)
    --             self:refreshText(self.m_curNum)
    --         end
    --     elseif tostring(pSender) == "changed" then
    --         if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
    --             self.m_editBox:setText(self.m_editLastTime)
    --         end
    --         self.m_editLastTime = self.m_editBox:getText()
    --         -- 输入内容改变时调用       
    --         if tonumber(self.m_editBox:getText()) ~= nil then
    --             local num = tonumber(self.m_editBox:getText())
    --             num = math.max(math.min(num, self.data.maxNum), self.data.minNum)
    --             self.m_curNum = num
    --             self.m_controlSlider:setValue(self.m_curNum)
    --             self:refreshText(self.m_curNum)
    --         end
    --     end
    -- end

    --self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    --self.ui.m_editNode:addChild(self.m_editBox)
    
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
        --self.m_editBox:setText(tostring(changedInt));
        self.m_curNum = changedInt
        self:refreshText(self.m_curNum)
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.ui.m_barNode:addChild(self.m_controlSlider)
      


    self:handleExtraUI()

    registerTouchHandler(self)
    return true
end

function FestivalActivitiesBattlePassUseItem:handleExtraUI()

    self.ui.m_lbCutLevel:setString(getLang("350296",self.data.level))
    self.ui.m_desL:setString(getLang("350295"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Btn1,   self.data.btn1Name)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Btn2, self.data.btn2Name)

        ---  道具数量

    self.ui.m_numMaxText:setString("/"..self.data.maxNum)
    self.ui.m_lbLordNum:setString(self.data.itemNum)
    self.ui.m_numinfo:setString(getLang("350294",getLang("350271")))

  
    self:refreshText(self.m_curNum)

end

function FestivalActivitiesBattlePassUseItem:refreshText( num )
    if not self.data.level then
     return
    end
    Dprint("refreshText-----",self.data.level,num,self.data.maxNum)
    local level = tonumber(self.data.level) + tonumber(num)
    --self.ui.m_lbNextLvStr:setString(getLang("350297",level))   
    --self.ui.m_lbNextLv:setString("LV."..level)
    local needCost = num-self.data.minNum
    self.ui.m_numSelectText:setColor(self.data.itemNum >= needCost and cc.c3b(0, 255, 0) or cc.c3b(255, 0, 0))
    self.ui.m_numSelectText:setString(tostring(needCost))
    self:createIFHyperText(num)
end

function FestivalActivitiesBattlePassUseItem:createIFHyperText( level )
    self.ui.m_nextNode:removeAllChildren()
    local str = "<s 18><c e8d999ff>" .. getLang("350297","<s 20><c e66e6eff>"..level.."<s 18><c e8d999ff>")
    local text = IFHyperlinkText:call("create",str,cc.size(300,0),false,false)
    text:setAnchorPoint(cc.p(0, 0.5))
    self.ui.m_nextNode:addChild(text)
end

function FestivalActivitiesBattlePassUseItem:onClickBtn2()
   local needCost = self.m_curNum - self.data.minNum
   if self.data.itemNum < needCost  then
    self:onClicklLibaoBtn()
    return
   end
   if needCost <= 0 then
    return
   end
    self.data.okCallBack(needCost)
end

function FestivalActivitiesBattlePassUseItem:onClickBtn1()
    
    self.data.cancelCallBack()
   
end

function FestivalActivitiesBattlePassUseItem:onSubClick()
    --print("ToolNumSelectView:onSubClick")
    local sliderValue = self.m_controlSlider:getValue() - 1
    sliderValue = math.max(self.data.minNum,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:refreshText(self.m_curNum)
end

function FestivalActivitiesBattlePassUseItem:onAddClick()
    --print("ToolNumSelectView:onAddClick")
    local sliderValue = self.m_controlSlider:getValue() + 1
    sliderValue = math.min(self.data.maxNum,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:refreshText(self.m_curNum)
end


function FestivalActivitiesBattlePassUseItem:onClicklLibaoBtn()
   
   self:removeFromParent()
   local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.data.itemId))
    PopupViewController:call("addPopupView", view)
  
end





return FestivalActivitiesBattlePassUseItem
