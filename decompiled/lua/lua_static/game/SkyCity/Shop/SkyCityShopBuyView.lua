
local SkyCityShopBuyView = class("SkyCityShopBuyView", 
function() 
    return cc.Layer:create()
end
)

function SkyCityShopBuyView:create(data)
    local view = SkyCityShopBuyView.new()
    Drequire("game.SkyCity.Shop.SkyCityShopBuyView_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function SkyCityShopBuyView:initView(data)
    self.ctl = Drequire("game.SkyCity.Shop.SkyCityShopController").getInstance()
    self.ui.m_title:setString(getLang("672504"))

    self.data = data
    if data.shopType == "1" or data.shopType == "2" then 
        local bctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
        local config = bctl:findConfigById(data.buyItemId)
        if config ~= nil then 
            local icon = CCLoadSprite:createSprite(config.icon .. ".png")
            self.ui.m_iconNode:addChild(icon)
            self.ui.m_title:setString(getLang(config.name))
            self.ui.m_desLabel:setString(getLang(config.description))
        end
    end

    if data.shopType == "3" then 
        local bctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
        local config = bctl:findConfigById(data.buyItemId)
        if config ~= nil then 
            local icon = CCLoadSprite:createSprite(config.img .. ".png")
            self.ui.m_iconNode:addChild(icon)
            self.ui.m_title:setString(getLang(config.name))
            self.ui.m_desLabel:setString(getLang(config.description))
        end
    end

    if data.shopType == "1" then 
        self.ui.m_sliderNode:setVisible(false)
        self.ui.m_editNode:setVisible(false)
    else
        self:createSlider()
    end

    self:updateScore()
    return true
end

function SkyCityShopBuyView:onBuyClick()
    self.ctl:reqIntegralBuy(self.data.productId,  self.m_currNum, function()
        self:call("closeSelf")
    end)
end

function SkyCityShopBuyView:createSlider()
    --最大数量、当前数量
    self.m_maxNum = tonumber(self.data.configBuyLimit) - tonumber(self.data.buyLimit)
    self.m_currNum = 1
    local progressWidth = 210
    --滑动条、输入框
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(progressWidth/2,26))
    m_sliderBg:setContentSize(CCSize(progressWidth,26))
    
    local proSp = CCLoadSprite:call("createSprite", "Common666_1tili.png")
    local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")
    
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
    self.m_editBox:setText("1")
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_editNode:addChild(self.m_editBox)

    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            self:editBoxEditingDidBegin()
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

function SkyCityShopBuyView:valueChange(pSender)
    local value = self.m_slider:getValue()
    value = math.round(value)

    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self:updateScore()
end

-- 开始编辑
function SkyCityShopBuyView:editBoxEditingDidBegin(editBox)
    -- CCSafeNotificationCenter:postNotification("msg_close_challengePopView")
end

function SkyCityShopBuyView:editBoxReturn()
    local value = tonumber(self.m_editBox:getText())
    value = tonumber(value)
    self:checkValue(value)
end

function SkyCityShopBuyView:checkValue(value)
    value = math.max(0, math.min(value, self.m_maxNum))
    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self.m_slider:setValue(self.m_currNum)
    self:updateScore()
end

function SkyCityShopBuyView:updateScore()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, tostring(self.m_currNum*tonumber(self.data.applyItemNum)))
    -- self.m_info.current = self.m_currNum
    -- gNotifierCenter:trigger(Events.NewYearDinnerUpdateDonateScore)
end

function SkyCityShopBuyView:onAddClick()
    self:checkValue(self.m_currNum+1)
end

function SkyCityShopBuyView:onSubClick()
    self:checkValue(self.m_currNum-1)
end

function SkyCityShopBuyView:onCloseClick()
    self:call("closeSelf")
end

return SkyCityShopBuyView