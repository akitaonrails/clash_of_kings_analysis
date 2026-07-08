local ActivityBlessingPayView = class("ActivityBlessingPayView", function() return PopupBaseView:create() end)

function ActivityBlessingPayView.create(params)
    CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")
    local view = ActivityBlessingPayView.new()
    Drequire("game.civilization.BlessingNew.ActivityBlessingPayView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    view:refreshView(params)
    return view
end

function ActivityBlessingPayView:refreshView(params)

    local size =    self:getContentSize()
    local func = function()
        self:onClickBtnClose()
    end
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66), func)
    
    self.payButton1 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay1 ,hideNodeName = "m_pNodePay1",parent = self.ui})
    self.payButton2 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay2 ,hideNodeName = "m_pNodePay2",parent = self.ui})

    self.exchangeId1 = params[1].exchangeId
    self.exchangeId2 = params[2].exchangeId
    self.isBuy1 = params[1].isBuy ~= "0"
    self.isBuy2 = params[2].isBuy ~= "0"
    self.rate1 = params[1].discount and tonumber(params[1].discount) or nil
    self.rate2 = params[1].discount and tonumber(params[1].discount) or nil
 
    self.m_params = params
    if params[1].isHide then
        self.ui.m_pNode2:setVisible(false)
        self.ui.m_pNode47:setPositionX(-130)
    end
    self:initView()
end
 
function ActivityBlessingPayView:initView()
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local _giftId = {self.exchangeId1, self.exchangeId2}
    local _isUnlock = {self.isBuy1, self.isBuy2}
    
    self.ui.m_labelTitle:setString(getLang("52689938"))
    self.ui.m_nodeDesc:removeAllChildren()
    local _scrollView = cc.ScrollView:create()
    local _viewSize = self.ui.m_nodeDesc:getContentSize()
    _scrollView:setViewSize(_viewSize)
    _scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(_scrollView) 
    local _height = 0
    local _nodeMain = cc.Node:create()

    local rate = {self.rate1, self.rate2}
    local name = {"52689939", "52689940"}
    local desc = {"52689941", "52689942"}
    local _richDescArr = {}
    for i = 1, 2 do
        local _giftItem = GoldExchangeList[_giftId[i]]
        local percent = (_giftItem and _giftItem.percent) and atoi(_giftItem.percent)/100 or nil
        local rateNum = (rate[i] or percent) or 0
        -- 名称
        self.ui["m_lableName" .. i]:setString(getLang(name[i]))
        self.ui["m_labelOff" .. i]:setString(math.floor(rateNum*100) .. "%")

        
        local newRate = ""
        if _isUnlock[i] then
            self.ui["m_nodeBtnDesc" .. i]:setVisible(false)
            self.ui["m_btnVip" .. i]:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnVip" .. i], getLang("169108")) --169108=已购买
        else
            if _giftItem then
                -- 价格
                local _oldPrice = LuaController:call("getDollarString", _giftItem.oldprice, "")
                local _newPrice = LuaController:call("getDollarString", _giftItem.dollar, _giftItem.product_id)
                
                --self.ui["m_labelPriceA" .. i]:setString(_oldPrice)
                self.ui["m_labelPriceB" .. i]:setString(_newPrice)
                if self["payButton".. i] then 
                    self["payButton".. i]:setString( math.ceil(tonumber( _giftItem.dollar or 0)))
                end 
                
                newRate = tostring(math.floor(tonumber(_giftItem.dollar)*rateNum))
            end
        end

         -- 描述
        local dec = getLang(desc[i], newRate)
        local _richDesc = IFHyperlinkText:call("create", dec, cc.size(220, 30), true)
        _richDesc:setAnchorPoint(cc.p(0.5, 1))
        if i == 1 then
            _richDesc:setPositionX(130)
        else
            _richDesc:setPositionX(420)
        end
        _nodeMain:addChild(_richDesc)
        if _richDesc:getContentSize().height > _height then
            _height = _richDesc:getContentSize().height
        end
        table.insert(_richDescArr,_richDesc)
       
    end

    
    _scrollView:addChild(_nodeMain)
    _nodeMain:setPosition(cc.p(0, _height))
    _nodeMain:setAnchorPoint(cc.p(0, 1))
    _scrollView:setContentSize(cc.size(_viewSize.width, _height))
    _scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
    if _height < _viewSize.height then
        _scrollView:setTouchEnabled(false)
    end

    -- 寒霜战场要求只显示一个
    if self.m_params[1].isHide then
        _richDescArr[1]:setVisible(false)
        _richDescArr[2]:setPositionX(280)
    end
end

-- 更新vip状态
function ActivityBlessingPayView:refreshVip(ref)
	local id = ref and ref:getCString()
	if id then
		if id == self.exchangeId1 then
			self.isBuy1 = true
		elseif id == self.exchangeId2 then
			self.isBuy2 = true
		end
        self:initView()
        CCSafeNotificationCenter:postNotification("MsgActivityBlessingPaySucc")
	end
end

function ActivityBlessingPayView:onEnter()
    registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
end

function ActivityBlessingPayView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
 end

-- 点击购买1
function ActivityBlessingPayView:onClickBtnVip1()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_btnVip1:setEnabled(false)
    if self.isBuy1 == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164237"))
    else
        LiBaoController.getInstance():callPayment(self.exchangeId1)
    end
end

-- 点击购买2
function ActivityBlessingPayView:onClickBtnVip2()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_btnVip2:setEnabled(false)
    if self.isBuy2 == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164237"))
    else
        LiBaoController.getInstance():callPayment(self.exchangeId2)
    end
end

-- 点击关闭
function ActivityBlessingPayView:onClickBtnClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

function ActivityBlessingPayView:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function ActivityBlessingPayView:onTouchMoved(x, y)
end

function ActivityBlessingPayView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return ActivityBlessingPayView