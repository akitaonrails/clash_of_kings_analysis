local SkyCityTradeNumConfirm = class("SkyCityTradeNumConfirm", 
function()
    return PopupBaseView:create()
end
)

function SkyCityTradeNumConfirm:create(data, idx)
    local view = SkyCityTradeNumConfirm.new()
    Drequire("game.SkyCity.Trade.SkyCityTradeNumConfirm_ui"):create(view, 0)
	if view:initView(data,idx) == false then
		return nil
	end
  	return view
end

function SkyCityTradeNumConfirm:initView(data,idx)
    self.data = data
    self.choosePosIdx = idx
    if not data then return false end
    self.ctl = Drequire("game.SkyCity.Trade.SkyCityTradeController").getInstance()
    
    self.curItemCount = 0
    self.curItemId = ""
    self:updateItem(data)
    self:createSlider()
    registerTouchHandler(self)
    return true
end

function SkyCityTradeNumConfirm:updateItem(data)
    local itemData = {scItemType=data.scItemType}
    if data.scItemType == self.ctl.SCTradeItemType.Good then
        self.curItemId = data.id
        local toolInfo = ToolController:call("getToolInfoForLua", tonumber(data.id))
        if toolInfo then
            local name = toolInfo:getProperty("name")
            self.ui.m_nameLabel:setString(getLang(name))
            self.curItemCount = toolInfo:call("getCNT")
        end
        itemData.id = data.id
    elseif data.scItemType == self.ctl.SCTradeItemType.Ornament then
        self.curItemId = data.configId
        self.ui.m_nameLabel:setString(getLang(data.config.name))
        self.curItemCount = data.count or 1
        itemData.id = data.configId
        itemData.config = data.config
        itemData.level = data.level
    end
    self.tCfgData = data.transactionCfg

    local node = Drequire("game.SkyCity.Trade.SkyCityTradeItem"):create(itemData)
    local nodeSize = node:getContentSize()
    node:setPosition(cc.p(-nodeSize.width*0.5,-nodeSize.height*0.5))
	self.ui.m_itemNode:addChild(node)
end

function SkyCityTradeNumConfirm:createSlider()
    local sendLimit = self.tCfgData and atoi(self.tCfgData.limit) or 0
    local maxNum = self.curItemCount < sendLimit and self.curItemCount or sendLimit
    --最大数量、当前数量
    self.m_maxNum = maxNum
    local preShowNumCount = 1 
    self.m_currNum = math.min(preShowNumCount, maxNum) 
    local progressWidth = self.ui.m_progressBg:getContentSize().width
    self.ui.m_numMaxText:setString("/"..tostring(self.m_maxNum))
    --滑动条、输入框
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(progressWidth/2,26))
    m_sliderBg:setContentSize(CCSize(progressWidth,26))
    
    local proSp = CCLoadSprite:call("createSprite", "Common666_1tili.png")
    local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")
    local a = proSp:getContentSize()
    self.m_slider = CCSliderBar:call("createSlider", m_sliderBg, proSp, thuSp)
    self.m_slider:setProperty("isPrecies", true)
    self.m_slider:setMinimumValue( self.m_currNum )
    self.m_slider:setMaximumValue( self.m_maxNum )
    self.m_slider:call("setProgressScaleX", progressWidth/proSp:getContentSize().width)
    self.m_slider:setTag(1)
    self.m_slider:call("setLimitMoveValueEx", 25)
    self.m_slider:addHandleOfControlEvent(function(pSender) self:valueChange(pSender) end, CCControlEventValueChanged)
    self.ui.m_sliderNode:addChild(self.m_slider)

    local editSize = self.ui.m_editNode:getContentSize()
    self.m_editBox = CCEditBox:create(editSize, CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png"))
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setText(tostring(self.m_currNum))
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_editNode:addChild(self.m_editBox)

    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
        elseif tostring(pSender) == "ended" then

        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB)

    self.ui.m_subBtn:setSwallowsTouches(false)
    self.ui.m_addBtn:setSwallowsTouches(false)
end

function SkyCityTradeNumConfirm:valueChange(pSender)
    local value = self.m_slider:getValue()
    value = math.round(value)

    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
end

function SkyCityTradeNumConfirm:editBoxReturn()
    local value = self.m_editBox:getText()
    value = tonumber(value)
    self:checkValue(value)
end

function SkyCityTradeNumConfirm:checkValue(value)
    value = math.max(0, math.min(value, self.m_maxNum))
    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self.m_slider:setValue(self.m_currNum)
end

function SkyCityTradeNumConfirm:onAddClick()
    self:checkValue(self.m_currNum+1)
end

function SkyCityTradeNumConfirm:onSubClick()
    self:checkValue(self.m_currNum-1)
end

function SkyCityTradeNumConfirm:onClickConfirm()
    self.data.consume = self.tCfgData.consume
    gNotifierCenter:trigger("SCTradeNumConfirm", self.choosePosIdx, self.data, self.curItemId, self.m_currNum)
    self:call("closeSelf")
end

function SkyCityTradeNumConfirm:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SkyCityTradeNumConfirm:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SkyCityTradeNumConfirm:onCloseButtonClick()
    self:call("closeSelf")
end

return SkyCityTradeNumConfirm