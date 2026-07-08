local GoldGroupBuyConfirmDialog = class("GoldGroupBuyConfirmDialog",
    function()
        return PopupBaseView:create()
    end
)
GoldGroupBuyConfirmDialog.__index = GoldGroupBuyConfirmDialog

local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
-- functionOn pay_user_reward
function GoldGroupBuyConfirmDialog.create(param)
    local view = GoldGroupBuyConfirmDialog.new()
    Drequire("game.activity.GoldGroupBuy.GoldGroupBuyConfirmDialog_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function GoldGroupBuyConfirmDialog:initView(param)
    self.m_shopData = param.shopData
    self.m_couponData = param.couponData
    self.m_rate = param.rate or 100
    self._buyConfirm = param.buyConfirm
    self:registerTouchFuncs()
    local touchNodeSize = self.ui.m_touchNode:getContentSize()
    self.hasCoupon = true
    if self.m_couponData == nil or table_is_empty(self.m_couponData) then
        self.hasCoupon = false
    end
    -- self.hasCoupon = true
    if self.hasCoupon == false then
        local offsize = self.ui.m_allListNode:getContentSize()
        self.ui.m_allListNode:setVisible(false)
        self.ui.m_bgNode2:setVisible(false)
        self.ui.m_touchNode:setContentSize(cc.size(touchNodeSize.width, touchNodeSize.height - offsize.height))
        self.ui.m_upNode:setPositionY(self.ui.m_upNode:getPositionY() - offsize.height/2)
        self.ui.m_belowNode:setPositionY(self.ui.m_belowNode:getPositionY() + offsize.height/2)
    else
        self.ui.m_bgNode1:setVisible(false)
    end

    local itemId = self.m_shopData.m_item_id
    local name = CCCommonUtilsForLua:getPropById(itemId, "name")
    local content = CCCommonUtilsForLua:getPropById(itemId, "description")
    self.ui.m_titleLabel:setString(getLang(name))
    self.ui.m_desLabel:setString(getLang(content))
    self.ui.m_confirmLabel:setString(getLang("104919"))
    
    local createType = 0
    if self.m_shopData.m_type2 == 2 then --装备
        createType = 1
    end
    local itemData = {
        type = createType,
        itemId = self.m_shopData.m_item_id,
        num = 1,
    }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 110)

    self.myGold = GlobalDataCtr.getPlayerGold()
    self.m_max = self.m_shopData:getBuyCount()
    if self.m_max > 10000 then
        self.m_max = 10000
    end
    self.m_min = 1
    self.m_discountRate = 100

    self.ui.m_barNode:removeAllChildren()
    local barSize = self.ui.m_barNode:getContentSize()
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite","huadongtiao3.png");
    m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setContentSize(barSize)
    local proSp = CCLoadSprite:call("createSprite","UI_jindutiao.png")
    local thuSp = CCLoadSprite:call("createSprite","huadongtiao1.png");
    self.m_slider = CCSliderBar:call("createSlider",m_sliderBg, proSp, thuSp)
    -- self.m_slider:setMinimumValue(self.m_min/self.m_max)
    self.m_slider:setMinimumValue(0.0)
    self.m_slider:setMaximumValue(1.0)
    self.m_slider:call("setProgressScaleX",barSize.width/proSp:getContentSize().width)
    self.m_slider:setTag(1)
    self.m_slider:setPosition(cc.p(barSize.width/2, barSize.height/2))
    -- self.m_slider:call("setLimitMoveValueEx",0)

    local function valueChanged(pSender)
        self:sliderCallBack(pSender)
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    self.ui.m_barNode:addChild(self.m_slider)

    self.m_editBox = self.ui.m_pEditBox28
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setPlaceHolder("0")
    self.m_editBox:setText(self.m_min)
    self.m_editBox:setMaxLength(6)
    self.m_editBox:setFontSize(20)
    self.m_editBox:setFontColor(cc.c3b(255, 255, 255))
    self.m_editBox:setPlaceholderFontColor(cc.c3b(255, 255, 255))
    
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(self.m_editBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            -- self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    self.m_selectNum = 1
    self:refreshNum()

    -- 折扣券
    if self.hasCoupon then
        self:initCouponData()
    end
    return true
end

function GoldGroupBuyConfirmDialog:initCouponData()
    local function _touchFunc(cell, idx)
        idx = idx + 1
        local data = self.m_sortCouponData[idx] 
        if data then
            if data.beSelect == true then
                data.beSelect = false
                self.m_selectCouponIndex = nil
            else
                data.beSelect = true
                if self.m_selectCouponIndex and self.m_sortCouponData[self.m_selectCouponIndex] then
                    self.m_sortCouponData[self.m_selectCouponIndex].beSelect = false
                    local oldCell = self.ui.m_listTableView:cellAtIndex(self.m_selectCouponIndex - 1)
                    if oldCell then 
                        oldCell:refreshSelect()
                    end
                end
                self.m_selectCouponIndex = idx
            end
            cell:refreshSelect()
        end

        
        if self.m_selectCouponIndex then
            self.m_discountRate = (100 - data.value)
        else
            self.m_discountRate = 100
        end
        self:refreshNum()
    end

    local tbl = {}
    for itemId, coupon in pairs(self.m_couponData) do
        local data = {}
        data.type = 0       -- 近为方便调用通用函数
        data.itemId = itemId
        data.num = coupon.num
        data.value = coupon.value
        data.beSelect = false
        data.touchFuc = _touchFunc
        tbl[#tbl + 1] = data
    end

    table.sort(tbl, function(a, b)
            return a.value > b.value
        end)

    self.m_sortCouponData = tbl
    self.m_selectCouponIndex = nil

    self.ui:setTableViewDataSource("m_listTableView", tbl)
end

function GoldGroupBuyConfirmDialog:editBoxReturn(text)
    local num = tonumber(text)
    if num then
        if num < self.m_min then
            num = self.m_min
        end
        if num > self.m_max then
            num = self.m_max
        end
        self.m_selectNum = num
        self:setSliderValue()
    end
end

function GoldGroupBuyConfirmDialog:setSliderValue()
    local value = (self.m_selectNum - self.m_min) / (self.m_max - self.m_min)
    self.beSetSlider = true
    self.m_slider:call("setValueForLua", value)
    self.beSetSlider= false
    self:refreshNum()
end

function GoldGroupBuyConfirmDialog:onEnter()
    
end

function GoldGroupBuyConfirmDialog:onExit()

end


function GoldGroupBuyConfirmDialog:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = -1
        return true
    end
end

function GoldGroupBuyConfirmDialog:onTouchMoved(x, y)

end

function GoldGroupBuyConfirmDialog:onTouchEnded(x, y)
    if self.touchType == -1 
        and not touchInside(self.ui.m_touchNode, x, y) 
        then
        self:call("closeSelf")
    end
end

function GoldGroupBuyConfirmDialog:onCloseButtonClick()
    self:call("closeSelf")
end

function GoldGroupBuyConfirmDialog:sliderCallBack()
    -- dump(self.m_slider:call("getValueForLua"), "222222")
    if not self.beSetSlider then
        local value = self.m_slider:call("getValueForLua")
        self.m_selectNum = math.floor(value * (self.m_max-self.m_min))+self.m_min
        self:refreshNum()
    end
end

function GoldGroupBuyConfirmDialog:refreshNum()
    -- dump(" GoldGroupBuyConfirmDialog:refreshNum m_selectNum is: "..tostring(self.m_selectNum))
    if self.m_selectNum == nil then
        return
    end
    self.m_editBox:setText(tostring(self.m_selectNum))
    local value = self.m_shopData.m_value1
    self.m_value = value
    local allCount = value * self.m_selectNum
    self.ui.m_beforeLabel:setString(tostring(allCount))

    local rateCount = math.floor(self.m_rate * self.m_discountRate*allCount/10000)

    self.ui.m_laterLabel:setString(tostring(rateCount))
    local size = self.ui.m_beforeLabel:getContentSize()
    self.ui.m_lineSprite:setContentSize(cc.size(size.width+10, 2))
end

function GoldGroupBuyConfirmDialog:onSubButtonClick()
    if self.m_selectNum > self.m_min then
        self.m_selectNum = self.m_selectNum - 1
        self:setSliderValue()
    end
end

function GoldGroupBuyConfirmDialog:onAddButtonClick()
    if self.m_selectNum < self.m_max then
        self.m_selectNum = self.m_selectNum + 1
        self:setSliderValue()
    end
end

function GoldGroupBuyConfirmDialog:onBuyButtonClick()
    local finalGold = math.floor(self.m_selectNum * self.m_value * self.m_rate * self.m_discountRate / 10000)
    if self.myGold < finalGold then
        LuaController:flyHint("", "", getLang("104912"))
        return
    end
    -- dump(self.m_shopData, "on onBuyButtonClick ~~~~~")
    local itemId = self.m_shopData.m_item_id
    local shopId = self.m_shopData.m_id
    local name = getLang(CCCommonUtilsForLua:getPropById(itemId, "name")).."X"..tostring(self.m_selectNum)
    -- 暂定使用这个，应该是使用是否点击优惠券来确定
    local text = ""
    local couponId = nil
    if self.m_selectCouponIndex and self.m_sortCouponData[self.m_selectCouponIndex] then
        local data = self.m_sortCouponData[self.m_selectCouponIndex]
        couponId = data.itemId
        local itemName = getLang(CCCommonUtilsForLua:getPropById(couponId, "name"))
        text = getLang("9440020", itemName, name)
    else
        text = getLang("104954", name)
    end

    local function fun(  )
        self._buyConfirm(shopId, self.m_selectNum, couponId)
        self:call("closeSelf")
    end
    local dia = YesNoDialog:call("show", text, cc.CallFunc:create(fun))
    dia:call("showCancelButton")
end

return GoldGroupBuyConfirmDialog



