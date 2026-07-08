-- 贤者祝福购买界面

local SagaBlessPayView = class("SagaBlessPayView", function() return PopupBaseView:create() end)

function SagaBlessPayView.create()
    CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")
    local view = SagaBlessPayView.new()
    Drequire("game.civilization.Blessing.AncestorsBlessingPayView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    view:initBullionDtata()
    view:initView()
    return view
end
 
function SagaBlessPayView:initBullionDtata()
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    
  
    self.payButton1 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay1 ,hideNodeName = "m_pNodePay1",parent = self.ui})
    self.payButton2 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay2 ,hideNodeName = "m_pNodePay2",parent = self.ui})
end 
function SagaBlessPayView:initView( )

   
    
    self.sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local _giftId = {self.sbCtrl.highExchangeId, self.sbCtrl.superExchangeId}
    local _isUnlock = {self.sbCtrl.isHighUnlock, self.sbCtrl.isSuperUnlock}
    
    self.ui.m_labelTitle:setString(getLang(self.sbCtrl:getPayViewTitle()))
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

    local giftNameArr = self.sbCtrl:getSubTabNameArr(self.sbCtrl.m_curTab)
    local giftDesArr = self.sbCtrl:getPayViewDesArr()
    local numArr = self.sbCtrl:getPayViewNumArr()

    for i = 1, 2 do
        -- 名称
        self.ui["m_lableName" .. i]:setString(getLang(giftNameArr[i+1]))
        -- 描述
        local _richDesc = IFHyperlinkText:call("create", getLang(giftDesArr[i], numArr[i][3]), cc.size(220, 30), true)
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

        local nodeRd = cc.Node:create()
        self.ui["m_nodeRd" .. i]:addChild(nodeRd)
        local itemData = {}
        itemData.type = 0 --道具
        itemData.itemId = numArr[i][4]
        itemData.num = atoi(numArr[i][1])
        local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
        self.ui["m_nodeRd" .. i]:addChild(itemNumLabel)
        itemNumLabel:setColor(cc.c3b(251, 255, 134))
        itemNumLabel:setAnchorPoint(1, 0.5)
        itemNumLabel:setPosition(cc.p(40,-82))
        LibaoCommonFunc.createItemInfoShow(itemData, nodeRd, 75, nil, itemNumLabel, nil, true)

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
function SagaBlessPayView:refreshVip(ref)
	local id = ref and ref:getCString()
	if id then
		if id == self.sbCtrl.highExchangeId then
			self.sbCtrl.isHighUnlock = true
		elseif id == self.sbCtrl.superExchangeId then
			self.sbCtrl.isSuperUnlock = true
		end
        self:initView()
        CCSafeNotificationCenter:postNotification("MsgSagaBlessGetRewardCommand")
	end
end

function SagaBlessPayView:onEnter()
    registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
end

function SagaBlessPayView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
 end

-- 点击购买1
function SagaBlessPayView:onClickBtnVip1()
    self.ui.m_btnVip1:setEnabled(false)
    if self.sbCtrl.highRewardIsGet == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164237"))
    else
        LiBaoController.getInstance():callPayment(self.sbCtrl.highExchangeId)
    end
end

-- 点击购买2
function SagaBlessPayView:onClickBtnVip2()
    self.ui.m_btnVip2:setEnabled(false)
    if self.sbCtrl.superRewardIsGet == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164237"))
    else
        LiBaoController.getInstance():callPayment(self.sbCtrl.superExchangeId)
    end
end

-- 点击关闭
function SagaBlessPayView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function SagaBlessPayView:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function SagaBlessPayView:onTouchMoved(x, y)
end

function SagaBlessPayView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return SagaBlessPayView