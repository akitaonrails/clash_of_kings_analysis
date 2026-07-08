-- @Author:fenghaibin 
-- @Date: 2020-04-27
-- @Description: 幸运直购主页面
local LuckyDirectPurchaseView = class("LuckyDirectPurchaseView", PopupBaseView)

function LuckyDirectPurchaseView:create()
	local view = LuckyDirectPurchaseView.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyDirectPurchaseView.ccbi",0,viewSize,true,
        {"onSwitch1Click","onSwitch2Click","onClickBtnTip"})

    view.ctl = require("game.activity.LuckyDirectPurchase.LuckyDirectPurchaseController").getInstance()
	if view:initView() then 
    	return view 
    end
end

function LuckyDirectPurchaseView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang('9461380'))    --9461380=幸运直购
	-- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function LuckyDirectPurchaseView:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function LuckyDirectPurchaseView:onCleanup()
	self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
end

function LuckyDirectPurchaseView:closeSelf()
	PopupViewController:call("removePopupView", self)
end

function LuckyDirectPurchaseView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    self.ui.m_switchLabel1:setString(getLang("9461382"))
    self.ui.m_switchLabel2:setString(getLang("9461383"))
    self:onSwitch1Click()

	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl:requestInfo()
    utils.attachBackFrom(self,self.ctl:getActId())
	return true
end

function LuckyDirectPurchaseView:onDataBack( tbl )
    self.m_data = tbl
    if self.m_data then
        self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
        local viewSize = self.ui.m_rootNode:getContentSize()
        local viewHeight = viewSize.height

        self.ui.m_content1:removeAllChildren()
        local buyView = Drequire("game.activity.LuckyDirectPurchase.LuckyDirectPurchaseBuyView"):create(self.ui.m_content1:getContentSize())
        local buyViewHeight = buyView:getContentSize().height
        buyView:setPositionY(viewHeight - buyViewHeight - 160)
        self.ui.m_content1:addChild(buyView)

        self.ui.m_content2:removeAllChildren()
        local lotteryView = Drequire("game.activity.LuckyDirectPurchase.LuckyDirectPurchaseLotteryView"):create(self.ui.m_content2:getContentSize())
        local lotteryViewHeight = lotteryView:getContentSize().height
        lotteryView:setPositionY(viewHeight - lotteryViewHeight - 160)
        self.ui.m_content2:addChild(lotteryView)
    end
end

function LuckyDirectPurchaseView:onSwitch1Click( )
    self.ui.m_switchBtn1:setHighlighted(true)
    self.ui.m_switchBtn2:setHighlighted(false)
    self.ui.m_content1:setVisible(true)
    self.ui.m_content2:setVisible(false)
end

function LuckyDirectPurchaseView:onSwitch2Click( )
    self.ui.m_switchBtn1:setHighlighted(false)
    self.ui.m_switchBtn2:setHighlighted(true)
    self.ui.m_content1:setVisible(false)
    self.ui.m_content2:setVisible(true)
end

function LuckyDirectPurchaseView:onClickBtnTip()
    local maxLuckyNum = self.ctl.m_curData.maxLuckyNum
    local desTxt = getLang("9461391", maxLuckyNum, self.ctl.bigRwdName)
    utils.showHelp(desTxt, getLang("9711730"))
end

return LuckyDirectPurchaseView