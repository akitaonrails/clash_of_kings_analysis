-- @Author: yanwei
-- @Date: 2021-12-21 11:28:22
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-12-21 11:31:43
-- 购买令牌
local BPPayView = class('BPPayView', PopupBaseView)

function BPPayView:create(unlockInfo)
    local view = BPPayView.new()
    Drequire("game.activity.BP2021.view.BPPayView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:initBullionDtata()
    view:initView(unlockInfo)
    return view
end
 
function BPPayView:initBullionDtata()
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    self.payButton1 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay1 ,hideNodeName = "m_pNodePay1",parent = self.ui})
    self.payButton2 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay2 ,hideNodeName = "m_pNodePay2",parent = self.ui})
end 
function BPPayView:initView(unlockInfo )
    
    self.m_unlockInfo = unlockInfo
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()

    -- 读取礼包的前端配置
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("battlepass_token")
    local _xmlGift = {}
    for k,v in pairs(_xmlData or {}) do
        _xmlGift[v.gift_id] = {name = v.name, dialog = v.dialog, off = atoi(v.discount)}
    end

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

    for i = 1, #unlockInfo do
        local info = unlockInfo[i]
        local exchange = info.exchange
        -- 名称
        self.ui["m_lableName" .. i]:setString(getLang(exchange.name))

        -- 折扣
        if not info.buy then
            self.ui["m_labelOff"..i]:setString(exchange.percent .. "%")
        else
            self.ui["m_nodeOff" .. i]:setVisible(false)
        end

        -- 描述
        local _richDesc = IFHyperlinkText:call("create", getLang(exchange.m_slogan), cc.size(220, 30), true)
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

        if info.buy then
            self.ui["m_nodeBtnDesc" .. i]:setVisible(false)
            self.ui["m_btnVip" .. i]:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnVip" .. i], getLang("169108")) --169108=已购买
        else
            local _giftItem = GoldExchangeList[info.id]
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
function BPPayView:refreshVip(ref)
	local id = ref and ref:getCString()
	if id then
		for i,v in ipairs(self.m_unlockInfo) do
            if id == v.id then
                v.buy = true
                break
            end
        end
		self:initView(self.m_unlockInfo)
	end
end

function BPPayView:setTitleName(titleName)
    self.ui.m_labelTitle:setString(titleName)
end

function BPPayView:onEnter()
    registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
end

function BPPayView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
 end

-- 点击购买1
function BPPayView:onClickBtnVip1()
    self.ui.m_btnVip1:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_unlockInfo[1].id)
end

-- 点击购买2
function BPPayView:onClickBtnVip2()
    self.ui.m_btnVip2:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_unlockInfo[2].id)
end

-- 点击关闭
function BPPayView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function BPPayView:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function BPPayView:onTouchMoved(x, y)
end

function BPPayView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return BPPayView