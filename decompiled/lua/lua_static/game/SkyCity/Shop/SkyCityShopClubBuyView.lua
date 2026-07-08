
local SkyCityShopClubBuyView = class("SkyCityShopClubBuyView", 
function() 
    return PopupBaseView:create()
end
)

function SkyCityShopClubBuyView:create(data, callback)
    local view = SkyCityShopClubBuyView.new()
    Drequire("game.SkyCity.Shop.SkyCityShopClubBuyView_ui"):create(view, 0)
	if view:initView(data, callback) == false then
		return nil
	end
  	return view
end

function SkyCityShopClubBuyView:initView(data, callback)
    self.m_isOpen = 1
    self.data = data
    self.callback = callback

    self.ctl = Drequire("game.SkyCity.Shop.SkyCityShopController").getInstance()
    self.ui.m_title:setString(getLang("52237600"))

    self.ui.m_des2:setString( getLang("52691804", self.data.buyNum.."/"..self.data.maxBuyNum))
    local size = self.ui.m_des2:getContentSize()
    self.ui.m_des3:setString( getLang("52691804", ""))
    self.ui.m_des3:setPositionX(-size.width/2)
    local size2 = self.ui.m_des3:getContentSize()
    self.ui.m_des4:setPositionX(-size.width/2 + size2.width + 5)
    self.ui.m_des4:setString(self.data.buyNum.."/"..self.data.maxBuyNum)
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.data.itemId))
	if toolInfo then
		local itemType = toolInfo:getProperty("type")
        self.m_isOpen = itemType==116
        self.ui.m_spOpenNode:setVisible(itemType==116)
	end
    -- local goodsctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
    -- local goodsData = goodsctl:findConfigById(self.data.itemId)

    -- local goodsItemData = {}
    -- goodsItemData.uidata = {}
	-- goodsItemData.uidata.selected = false
	-- goodsItemData.itemId = data.itemId
    -- local goodsItemView = Drequire("game.SkyCity.Bag.SkyCityGoodItem"):create()
	-- goodsItemView:updateData(goodsItemData)
    -- goodsItemView:setAnchorPoint(ccp(0.5, 0.5))
	-- self.ui.m_iconNode:addChild(goodsItemView)

    -- local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.data.itemId,"icon")..".png"
	-- local _iconSpr = CCLoadSprite:createSprite(_iconName, RewardTypeConfig.R_GOODS)
	-- self.ui.m_iconNode:addChild(_iconSpr)
    LibaoCommonFunc.createItemInfoShow({type=0, itemId=self.data.itemId,num=tonumber(self.data.itemNum)}, self.ui.m_iconNode, 95, nil, nil, nil, true)

    local dialogId = CCCommonUtilsForLua:getPropByIdGroup("goods",self.data.itemId,"name")
    self.ui.m_des:setString(getLang(dialogId))


    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, getLang("52237600"))

    if self.data.costType == "2" then
        self.ui.m_buyIcon:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, "")
        local iconName = CCCommonUtilsForLua:call("getResourceIconByType", 5)
        local pic = CCLoadSprite:call("createSprite", iconName)
        self.ui.m_costNode:addChild(pic)
        self.ui.m_nodeCoin:setVisible(true)
        self.ui.m_buyBtn:setPositionY(self.ui.m_nodeCoin:getPositionY())
        self.ui.coinNumber:setString("0")
    else
        --道具图标
        local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(self.data.costItemId), "icon")..".png"
        frame = CCLoadSprite:call('getSF', iconStr)
        if frame then
            self.ui.keySprite:setSpriteFrame(frame)		
        end
        CCCommonUtilsForLua:setSpriteMaxSize(self.ui.keySprite, 65, true)
    end

    self:createSlider()

    return true
end

---增加道具
function SkyCityShopClubBuyView:onClickAddBtn()
	if self.data and self.data.costItemId then		
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(self.data.costItemId))
	end
end

function SkyCityShopClubBuyView:onBuyClick()
    self.ctl:reqClubBuy(self.data, self.m_currNum, self.m_isOpen, function(tbl)
        self:call("closeSelf")
        if self.callback then 
            self.callback(tbl, self.m_currNum)
            if self.m_isOpen == 1 then
                ToolController:call("useTool", atoi(tbl.itemId), self.m_currNum, true)
            end
        end
    end)
end

function SkyCityShopClubBuyView:refreshNeedItemNumText()
    --道具数量		
    if self.data.costType == "2" then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    local cnt = playerInfo:getProperty("gold")
        local num = self.m_currNum * self.data.costItemNum
        self.ui.coinNumber:setString(tostring(num))
        self.ui.coinNumber:setColor(cnt < num and cc.c3b(222,25,25) or cc.c3b(255,225,0))
    else
        local toolInfo = ToolController:call("getToolInfoForLua",tonumber(self.data.costItemId))
	    local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
        self.ui.keyNumber:setColor(cnt < tonumber(self.data.costItemNum) and cc.c3b(222,25,25) or cc.c3b(255,255,255))
	    self.ui.keyNumber:setString(tostring(cnt).."/"..self.m_currNum)
    end
    -- local itemNum = tonumber(self.data.itemNum) * self.m_currNum
    -- self.ui.m_iconNumLabel:setString(tostring(itemNum))
end

function SkyCityShopClubBuyView:createSlider()
    --最大数量、当前数量
    self.m_maxNum = tonumber(self.data.maxBuyNum) - tonumber(self.data.buyNum)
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

    self:refreshNeedItemNumText()
end

function SkyCityShopClubBuyView:valueChange(pSender)
    local value = self.m_slider:getValue()
    value = math.round(value)

    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self:updateScore()

    self:refreshNeedItemNumText()
end

-- 开始编辑
function SkyCityShopClubBuyView:editBoxEditingDidBegin(editBox)
    -- CCSafeNotificationCenter:postNotification("msg_close_challengePopView")
end

function SkyCityShopClubBuyView:editBoxReturn()
    local value = tonumber(self.m_editBox:getText())
    value = tonumber(value)
    self:checkValue(value)
end

function SkyCityShopClubBuyView:checkValue(value)
    value = math.max(0, math.min(value, self.m_maxNum))
    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self.m_slider:setValue(self.m_currNum)
    self:updateScore()
end

function SkyCityShopClubBuyView:updateScore()
    
end

function SkyCityShopClubBuyView:onAddClick()
    self:checkValue(self.m_currNum+1)
end

function SkyCityShopClubBuyView:onSubClick()
    self:checkValue(self.m_currNum-1)
end

function SkyCityShopClubBuyView:onCloseClick()
    self:call("closeSelf")
end

function SkyCityShopClubBuyView:onClickOpen()
    self.ui.m_spOpen:setVisible(not self.ui.m_spOpen:isVisible())
    self.m_isOpen = self.ui.m_spOpen:isVisible() and 1 or 0
end

return SkyCityShopClubBuyView