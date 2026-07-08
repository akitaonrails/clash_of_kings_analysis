local KingReturnLibaoView = class("KingReturnLibaoView", PopupBaseView)

function KingReturnLibaoView:create(paras)
    local view = KingReturnLibaoView.new(paras)
    Drequire("game.activity.toNewServer.KingReturnLiBaoView_ui"):create(view, 1)
    view:initView()
    return view
end

function KingReturnLibaoView:ctor(paras)
    self.paras = paras
end

function KingReturnLibaoView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.ui.m_nodeBuy:setVisible(self.paras.canGet or false)

    local showData = {}
    for _, data in ipairs(self.paras.sourceData) do
        table.insert(showData, {showType = "reward", infoReward = data})
    end
  
    if self.paras.type == "reward" then   
        self.ui.m_reduceNode:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, getLang("137702"))
    else
        self.ui.m_reduceNode:setVisible(true)
        -- 消费价格
        local oldPrice = LuaController:call("getDollarString", self.paras.oldprice, "")
        self.ui.m_oldDownPriceLabel:setString(oldPrice)
        local curPrice = LuaController:call("getDollarString", self.paras.dollar, self.paras.product_id)
        self.ui.m_newDownPriceLabel:setString(curPrice)
    end

    if self.paras.canGet then
        self.ui:setTableViewDataSource("m_tableView", showData)
    else
        self.ui:setTableViewDataSource("m_tableView2", showData)
    end

    self.ui.m_ListTitle:setString(getLang(self.paras.title))

    if self.paras.gold then
        self.ui.m_getGoldNumText:setString(tostring(self.paras.gold))
    else
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_item_new.png")
		if frame then
            self.ui.m_sprGoldTitle:setSpriteFrame(frame)
            self.ui.m_sprGoldTitle:setFlipX(false)
		end
    end
end

function KingReturnLibaoView:onEnter( ... )
    -- body
end

function KingReturnLibaoView:onExit( ... )
    -- body
end

function KingReturnLibaoView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_buildBG, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function KingReturnLibaoView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

function KingReturnLibaoView:onClickBuy()
    if self.paras.canGet and self.paras.callback then
        self:call("closeSelf", self)
        self.paras.callback()
    end
end

function KingReturnLibaoView:onClickClose( ... )
    PopupViewController:call("removePopupView", self)
end

return KingReturnLibaoView