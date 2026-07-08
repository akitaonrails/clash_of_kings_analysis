-- 先祖祝福购买界面

local AncestorsBlessingPayView = class("AncestorsBlessingPayView", function() return PopupBaseView:create() end)

function AncestorsBlessingPayView.create()
    CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")
    local view = AncestorsBlessingPayView.new()
    Drequire("game.civilization.Blessing.AncestorsBlessingPayView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    view:initBullionDtata()
    view:initView()
    return view
end
 
function AncestorsBlessingPayView:initBullionDtata( )
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    self.payButton1 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay1 ,hideNodeName = "m_pNodePay1",parent = self.ui})
    self.payButton2 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay2 ,hideNodeName = "m_pNodePay2",parent = self.ui})
end 
function AncestorsBlessingPayView:initView( )

   

    self.abCtrl = require("game.civilization.Blessing.AncestorsBlessingController").getInstance()
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local _giftId = {self.abCtrl.highExchangeId, self.abCtrl.superExchangeId}
    local _isUnlock = {self.abCtrl.isHighUnlock, self.abCtrl.isSuperUnlock}
    
    self.ui.m_labelTitle:setString(getLang(self.abCtrl:getPayViewTitle()))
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

    local giftNameArr = self.abCtrl:getSubTabNameArr(self.abCtrl.m_curTab)
    local giftDesArr = self.abCtrl:getPayViewDesArr()
    local numArr = self.abCtrl:getPayViewNumArr()

    for i = 1, 2 do
        -- 名称
        self.ui["m_lableName" .. i]:setString(getLang(giftNameArr[i+1]))
        -- 描述
        local _richDesc = IFHyperlinkText:call("create", getLang(giftDesArr[i]), cc.size(220, 30), true)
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

        local rewardItemId = "" --"212069" -- 道具212069暂不产出,默认显示令牌
        self.ui["m_nodeRd" .. i]:setVisible(not string.isNilOrEmpty(rewardItemId))
        if string.isNilOrEmpty(rewardItemId) then
            -- 默认令牌
        else
            local nodeRd = cc.Node:create()
            self.ui["m_nodeRd" .. i]:addChild(nodeRd)
            local itemData = {}
            itemData.type = 0 --道具
            itemData.itemId = rewardItemId
            itemData.num = atoi(numArr[i][1])
            local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
            self.ui["m_nodeRd" .. i]:addChild(itemNumLabel)
            itemNumLabel:setColor(cc.c3b(251, 255, 134))
            itemNumLabel:setAnchorPoint(1, 0.5)
            itemNumLabel:setPosition(cc.p(40,-82))
            LibaoCommonFunc.createItemInfoShow(itemData, nodeRd, 75, nil, itemNumLabel, nil, true)  
        end

        self.ui["m_labelOff" .. i]:setString(numArr[i][2] .. "%")

        if _isUnlock[i] then
            self.ui["m_nodeBtnDesc" .. i]:setVisible(false)
            self.ui["m_btnVip" .. i]:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnVip" .. i], getLang("169108")) --169108=已购买
        else
            local _giftItem = GoldExchangeList[_giftId[i]]
            if _giftItem then
                -- 价格
                local _oldPrice = LuaController:call("getDollarString", _giftItem.oldprice, "")
                local _newPrice = LuaController:call("getDollarString", _giftItem.dollar, _giftItem.product_id)
                
                self.ui["m_labelPriceA" .. i]:setString(_oldPrice)
                self.ui["m_labelPriceB" .. i]:setString(_newPrice)
                if self["payButton".. i] then 
                    self["payButton".. i]:setString( math.ceil(tonumber( _giftItem.dollar or 0)))
                end 
            end
        end
    end

    _scrollView:addChild(_nodeMain)
    _nodeMain:setPosition(cc.p(0, _height))
    _nodeMain:setAnchorPoint(cc.p(0, 1))
    _scrollView:setContentSize(cc.size(_viewSize.width, _height))
    _scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
    if _height < _viewSize.height then
        _scrollView:setTouchEnabled(false)
    end
end

-- 更新vip状态
function AncestorsBlessingPayView:refreshVip(ref)
	local id = ref and ref:getCString()
	if id then
		if id == self.abCtrl.highExchangeId then
			self.abCtrl.isHighUnlock = true
		elseif id == self.abCtrl.superExchangeId then
			self.abCtrl.isSuperUnlock = true
		end
        self:initView()
        CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingGetRewardCommand")
	end
end

function AncestorsBlessingPayView:onEnter()
    registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
end

function AncestorsBlessingPayView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
 end

-- 点击购买1
function AncestorsBlessingPayView:onClickBtnVip1()
    self.ui.m_btnVip1:setEnabled(false)
    if self.abCtrl.highRewardIsGet == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164237"))
    else
        LiBaoController.getInstance():callPayment(self.abCtrl.highExchangeId)
    end
end

-- 点击购买2
function AncestorsBlessingPayView:onClickBtnVip2()
    self.ui.m_btnVip2:setEnabled(false)
    if self.abCtrl.superRewardIsGet == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164237"))
    else
        LiBaoController.getInstance():callPayment(self.abCtrl.superExchangeId)
    end
end

-- 点击关闭
function AncestorsBlessingPayView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function AncestorsBlessingPayView:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function AncestorsBlessingPayView:onTouchMoved(x, y)
end

function AncestorsBlessingPayView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return AncestorsBlessingPayView