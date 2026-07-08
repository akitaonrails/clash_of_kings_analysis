-----批量选择node
local superClass = Drequire("game.FestivalActivities.SixAnniversary.FestivalActBatchSelectNode")
local NCPetConTractBatchSelect = class("NCPetConTractBatchSelect", superClass)

-- data = {
--    minNum = 1,
--    maxNum = 10,

--    editBg = "",
--    editFontSize =22,
--    editFontColor = cc.c3b(255,255,255),
--    sliderThumbPic = "",
--    sliderPogressPic = "",
--    sliderBg = "",
-- }



function NCPetConTractBatchSelect:create(data, ccbi)
	local node = NCPetConTractBatchSelect.new(data, ccbi)
	if node:initNode() then return node end

end

function NCPetConTractBatchSelect:initNode( )
	--文本框
    local img = CCLoadSprite:call("createScale9Sprite", self.data.editBg or  "frame_text2.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.editBox = cc.EditBox:create(self.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
    self.editBox:setPosition(self.m_editNode:getContentSize().width / 2,self.m_editNode:getContentSize().height / 2)
    self.editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.editBox:setFontSize(tonumber(self.data.editFontSize) or 22)
    self.editBox:setFontColor(self.data.editFontColor or cc.c3b(255,255,255))
    self.editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.editBox:setPlaceHolder(self.data.minNum or "")
    self.curNum = self.data.curNum or self.data.minNum
    self.editLastTime = "0"--控制数字输出

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            -- sender:selectedAll() --光标进入，选中全部内容
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用            
            if self.editBox:getText() ~= nil then
                local num = tonumber(self.editBox:getText())
                num = math.max(math.min(num, self.data.maxNum), self.data.minNum)
                self.curNum = num
                self.controlSlider:setValue(self.curNum)
                self:refreshText(self.curNum)
            end
        elseif tostring(pSender) == "changed" then
            if string.len(self.editBox:getText()) > 0 and tonumber(self.editBox:getText()) == nil then
                self.editBox:setText(self.editLastTime)
            end
            self.editLastTime = self.editBox:getText()
            -- 输入内容改变时调用       
            if tonumber(self.editBox:getText()) ~= nil then
                local num = tonumber(self.editBox:getText())
                num = math.max(math.min(num, self.data.maxNum), self.data.minNum)
                self.curNum = num
                self.controlSlider:setValue(self.curNum)
                self:refreshText(self.curNum)
            end
        end
    end

    self.editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    self.m_editNode:addChild(self.editBox)
    
    ----滑动条--------
    local thunmImg = CCLoadSprite:createSprite(self.data.sliderThumbPic or "ICON_huakuai.png")
    local progImg = CCLoadSprite:createSprite( self.data.sliderPogressPic or "PRO_lvse.png") 
    local sliderBg = CCLoadSprite:call("createSprite", self.data.sliderBg or "prestige_jindutiao_bg2.png")
    sliderBg:setContentSize(self.m_barNode:getContentSize())
    
    --progImg:setScaleY((self.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
    self.controlSlider =  cc.ControlSlider:create(sliderBg,progImg,thunmImg)
    self.controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
    self.controlSlider:setPosition(CCPoint(self.m_barNode:getContentSize().width / 2,self.m_barNode:getContentSize().height / 2))
    self.controlSlider:setEnabled( true )
    self.controlSlider:setMinimumValue(tonumber(self.data.minNum) )
    self.controlSlider:setMaximumValue( tonumber(self.data.maxNum)  )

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
        self.editBox:setText(tostring(changedInt));
        self.curNum = changedInt
        self:refreshText(self.curNum)
    end
    self.controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.m_barNode:addChild(self.controlSlider)
      
    self.m_numMaxText:setString("/"..self.data.maxNum)

	return true
end


return NCPetConTractBatchSelect