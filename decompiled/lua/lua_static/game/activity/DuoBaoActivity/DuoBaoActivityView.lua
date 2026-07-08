
local DuoBaoActivityView = class("DuoBaoActivityView", 
	function()
    return PopupBaseView:create()
	end
	)
DuoBaoActivityView.__index =  DuoBaoActivityView

function DuoBaoActivityView:create()
 local view = DuoBaoActivityView.new()
    Drequire("game.activity.DuoBaoActivity.DuoBaoActivityView_ui"):create(view, 4)
    if view:initView() then
        return view
    end
    return false
end

function DuoBaoActivityView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "57273_face")
    self.DuoBaoActivityController = DuoBaoActivityController
    self.ui.m_picNode:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    local icon = CCLoadSprite:call("getSF", "czdb_ad188.png")
    if icon ~= nil then 
        spr = CCLoadSprite:call("createSprite","czdb_ad188.png")
    else
        -- dump("error:bg icon is not found+++")
        if spr then 
            spr:setPositionY(80)
        end
    end
    self.ui.m_picNode:addChild(spr)

    local ribbonSpr1 = CCLoadSprite:call("getSF", "bg_duobao_tel.png")
    if ribbonSpr1 then
        self.ui.m_newRibbonNode:removeAllChildren()
        self.ui.m_ribbonSpr:setVisible(false)
        local spr1 = CCLoadSprite:call("createSprite","bg_duobao_tel.png")
        local spr2 = CCLoadSprite:call("createSprite","bg_duobao_tel.png")
        spr2:setFlipX(true)
        spr1:setAnchorPoint(cc.p(0, 0.5)) 
        spr2:setAnchorPoint(cc.p(1, 0.5))
        self.ui.m_newRibbonNode:addChild(spr1) 
        self.ui.m_newRibbonNode:addChild(spr2) 
    end
    self:setTitleName(getLang("176343"))
    self.ui.m_tipLabel:setString(getLang("176344")) --176344=购买幸运礼包，赢取超级大奖！
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPastRewards, getLang("176350"))     --176350=往期开奖
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyRecordButton, getLang("176351"))    --176351=购买记录

    local itemData = {}
    itemData.actCtrl = self.DuoBaoActivityController
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    local subView = Drequire("game.activity.DuoBaoActivity.DuoBaoActivityCell"):create(itemData)
    self.subView = subView
    scrollView:addChild(subView)
    local contentSize = subView:getContentSize()
    scrollView:setContentSize(contentSize)
    scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
    return true
end

function DuoBaoActivityView:onEnter()
    -- dump("DuoBaoActivityView:onEnter+++") 
    UIComponent:call("showPopupView", 4)
end

function DuoBaoActivityView:onExit()
    -- dump("DuoBaoActivityView:onExit+++") 
end

function DuoBaoActivityView:onTouchBegan(x, y)
    return true
end

function DuoBaoActivityView:onTouchMoved(x, y)
end

function DuoBaoActivityView:onTouchEnded(x, y)
end

function DuoBaoActivityView:onPastRewardsButtonClick()
    local params = {}
    params.viewType = 1
    local view = Drequire("game.activity.DuoBaoActivity.DuoBaoActivityPopupView"):create(params)
    PopupViewController:addPopupView(view)
end

function DuoBaoActivityView:onBuyRecordButtonClick()
    local params = {}
    params.viewType = 2
    local view = Drequire("game.activity.DuoBaoActivity.DuoBaoActivityPopupView"):create(params)
    PopupViewController:addPopupView(view)
end


return DuoBaoActivityView



