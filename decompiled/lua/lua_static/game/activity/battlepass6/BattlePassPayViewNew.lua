--[[ 
	领主试炼奖励购买界面
 ]]
local BattlePassPayViewNew = class("BattlePassPayViewNew", function() return PopupBaseView:create() end)
local BattlePassController = require("game.activity.battlepass6.BattlePassControllerNew").getInstance()

function BattlePassPayViewNew.create()
    local view = BattlePassPayViewNew.new()
    Drequire("game.activity.battlepass6.BattlePassPayView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    view:initBullionDtata()
    view:initView(BattlePassController.isVipUnlock, BattlePassController.isSuperVipUnlock)
    return view
end
 
function BattlePassPayViewNew:initBullionDtata()
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    
    self.payButton1 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay1 ,hideNodeName = "m_pNodePay1",parent = self.ui})
    self.payButton2 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay2 ,hideNodeName = "m_pNodePay2",parent = self.ui})
end 

function BattlePassPayViewNew:initView(vipUnlockState, superVipUnlockState)
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local _giftId = {BattlePassController.exchangeId, BattlePassController.superExchangeId}
    local _isUnlock = {vipUnlockState, superVipUnlockState}
    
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

    for i = 1, 2 do
        local _giftInfo = _xmlGift[_giftId[i]]
        if _giftInfo then
            -- 名称
            self.ui["m_lableName" .. i]:setString(getLang(_giftInfo.name))

            -- 折扣
            if _giftInfo.off > 0 and _isUnlock[i]==false then
                self.ui["m_labelOff"..i]:setString(_giftInfo.off .. "%")
            else
                self.ui["m_nodeOff" .. i]:setVisible(false)
            end

            -- 描述
            local _richDesc = IFHyperlinkText:call("create", getLang(_giftInfo.dialog), cc.size(220, 30), true)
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
        else
            self.ui["m_nodeOff" .. i]:setVisible(false)
        end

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
function BattlePassPayViewNew:refreshVip(ref)
	local id = ref and ref:getCString()
	if id then
        local vipUnlockState = false
        local superVipUnlockState = false
		if id == BattlePassController.exchangeId then
            vipUnlockState = true
            superVipUnlockState = BattlePassController.isSuperVipUnlock
		elseif id == BattlePassController.superExchangeId then
			vipUnlockState = BattlePassController.isVipUnlock
            superVipUnlockState = true
		end
		self:initView(vipUnlockState, superVipUnlockState)
	end
end

function BattlePassPayViewNew:onEnter()
    registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
end

function BattlePassPayViewNew:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

-- 点击购买1
function BattlePassPayViewNew:onClickBtnVip1()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_btnVip1:setEnabled(false)
    LiBaoController.getInstance():callPayment(BattlePassController.exchangeId)
end

-- 点击购买2
function BattlePassPayViewNew:onClickBtnVip2()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_btnVip2:setEnabled(false)
    LiBaoController.getInstance():callPayment(BattlePassController.superExchangeId)
end

-- 点击关闭
function BattlePassPayViewNew:onClickBtnClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

function BattlePassPayViewNew:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function BattlePassPayViewNew:onTouchMoved(x, y)
end

function BattlePassPayViewNew:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return BattlePassPayViewNew