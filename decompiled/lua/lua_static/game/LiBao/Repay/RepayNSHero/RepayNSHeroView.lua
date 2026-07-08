-- @Author:fenghaibin 
-- @Date: 2021-06-11
-- @Description: 新服累充英雄向 主页面

local RepayNSHeroView = class("RepayNSHeroView", PopupBaseView)
function RepayNSHeroView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"RepayNSHeroView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onBtnTouch"})
	self:initView()
end

function RepayNSHeroView:initView()
    self.ui.m_bottomNode:setVisible(false)
    self:getMgrIns():getEvent('refreshView'):add(self.refreshView,self)
    self:getMgrIns():requestInfo()
    return true
end

function RepayNSHeroView:refreshView(data)
    self.m_data = data

    local exchangeData = self:getMgrIns():getCurLibaoData()
    if not table.isNilOrEmpty(exchangeData) then
        -- 支付价格
        self.ui.m_bottomNode:setVisible(true)
        local newPrice = LuaController:call("getDollarString", exchangeData.dollar, exchangeData.product_id)
        self.ui.m_newDownPriceLabel:setString(newPrice)
        local oldPrice = LuaController:call("getDollarString", exchangeData.oldprice, "")
        self.ui.m_oldDownPriceLabel:setString(oldPrice)
        -- 名称
        self.ui.m_titleLabel:setString(getLang(exchangeData.name))
    else
        self.ui.m_bottomNode:setVisible(false)
        local oriSize = self.ui.m_viewLayer:getContentSize()
        local oriPosY = self.ui.m_viewLayer:getPositionY()
        self.ui.m_viewLayer:setContentSize(cc.size(oriSize.width, oriSize.height + 195))
    end
    self.m_exchangeData = exchangeData
    local path = "game.LiBao.Repay.RepayNSHero.RepayNSHeroViewLayer"
    local view = Drequire(path):create(self:getMgrIns():getActId())
    self.ui.m_viewLayer:removeAllChildren()
    self.ui.m_viewLayer:addChild(view)
end

function RepayNSHeroView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.LiBao.Repay.RepayNSHero.RepayNSHeroMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function RepayNSHeroView:onCleanup()
    self:getMgrIns():getEvent('refreshView'):remove(self.refreshView,self)
end

function RepayNSHeroView:onEnter()
    UIComponent:call("showPopupView", 1)
    local id = self:getMgrIns():getActId()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", id, "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "351252"   --351252=累计充值送英雄
    end
    self.ui.m_labelTitle:setString(getLang(nameId))
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
end

function RepayNSHeroView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function RepayNSHeroView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("133249")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function RepayNSHeroView:onBtnTouch()
    if table.isNilOrEmpty(self.m_exchangeData) then
        return
    end
    local moreView = Drequire("game.LiBao.LuaGoldExchangeMoreListView"):create(self.m_exchangeData, false)
    PopupViewController:addPopupView(moreView)
end

function RepayNSHeroView:onPayFinished()
    self:getMgrIns():requestInfo()
end

return RepayNSHeroView
