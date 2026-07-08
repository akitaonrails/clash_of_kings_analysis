--[[ 
    kpi整合界面
 ]]
local kpiCenterMainView = class("kpiCenterMainView",
    function()
        return PopupBaseView:create()
    end
)
kpiCenterMainView.__index = kpiCenterMainView

local kpiCenterActivityPageController = require("game.kpiCenter.ActivityPage.kpiCenterActivityPageController").getInstance()
function kpiCenterMainView:create(params)
    local view = kpiCenterMainView.new(params)

    
	local path = "game.kpiCenter.kpiCenterMainView_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,3,GlobalDataCtr.getContentSizeByCokPayment(view),75,"m_RootNode")
    GlobalDataCtr.setViewCokPaymentNoConsize(true)
    if view:initView() then
        return view
    end
  	return ret
end

function kpiCenterMainView:ctor(params)
    self.initParams = params
end

function kpiCenterMainView:initView()
    if self:init(true, 0) == false then
		cclog("kpiCenterMainView init error")
    	return false
	end

    self:setTitleName(getLang("52676901"))
     
   -- self.ui.m_labelTitle:setString(getLang("52676901"))

    self._pageView1 = nil
    self._pageView2 = nil
    self._pageView3 = nil
    self.pagePosArr = {cc.p(110, 70), cc.p(320, 70), cc.p(530, 70)}

    self.ui.m_pPageName1:setString(getLang("52676902"))
    self.ui.m_pPageName2:setString(getLang("52676903"))
    self.ui.m_pPageName3:setString(getLang("52676904"))

    -- self.viewTitle = getLang("4250198")

    if self.initParams and self.initParams.index then
        --跳转到某个页签
        local index = tonumber(self.initParams.index or 1)
        local funcName = "onPageBtn"..index.."Click"
        if self[funcName] then
            self[funcName](self)
        end
       
        return true
    end

    -- 第一个页签-超值活动
    self.pageStatus_1 = kpiCenterActivityPageController:isShowActivityPage(1)
    -- 第二个页签-月卡商城
    -- self.pageStatus_2 = kpiCenterIntegrateMonthCardController:isShowIntegrateMonthCardPage()
    -- 第三个页签-日常福利
    -- self.pageStatus_3 = kpiCenterActivityPageController:isShowActivityPage(2)
    self:setPageVisbleAndPos()
    self:showTips()
    self:showTipAnis()


    return true
end

function kpiCenterMainView:setPageVisbleAndPos()
    if not self.pageStatus_1 then
        self.ui.m_pageNode1:setVisible(false)
        self.ui.m_pageNode2:setPosition(self.pagePosArr[1])
        self.ui.m_pageNode3:setPosition(self.pagePosArr[2])
        self:onPageBtn2Click()
    else
        self:onPageBtn1Click()
    end
end

function kpiCenterMainView:showTip1()
    self.ui.m_questTipNode1:setVisible(kpiCenterActivityPageController:activityPageHasTip())
end

function kpiCenterMainView:showTip2()
    local count, _, _ = kpiCenterIntegrateMonthCardController:getTipsCount()

    if count and count > 0 then
        self.ui.m_questTipNode2:setVisible(true)
    else
        self.ui.m_questTipNode2:setVisible(false)
    end
end

function kpiCenterMainView:showTip3()
    self.ui.m_questTipNode3:setVisible(kpiCenterActivityPageController:dailyPageHasTip())
end

function kpiCenterMainView:showTips()
    self:showTip1()
    self:showTip2()
    self:showTip3()
end

function kpiCenterMainView:update(dt)
    self:showTip1()
    self:showTip3()
end

function kpiCenterMainView:showTipAni(tipNode)
    local easeInAction1 = cc.EaseExponentialIn:create(cc.MoveBy:create(0.2, ccp(0, 10)));
    local easeInAction1Revers = cc.MoveBy:create(0.2, ccp(0, -10));
    
    local easeInAction2 = cc.EaseExponentialIn:create(cc.MoveBy:create(0.2, ccp(0, -10)));
    local easeInAction2Revers = cc.MoveBy:create(0.2, ccp(0, 10));

    local repeatAction = cc.Repeat:create(cc.Sequence:create(easeInAction1, easeInAction1Revers, easeInAction2, easeInAction2Revers, nil), 3);
    tipNode:runAction(
        cc.Sequence:create(repeatAction, 
        cc.DelayTime:create(5.0), 
        cc.CallFunc:create(function(tipNode)
                self:showTipAni(tipNode)
            end), 
        nil))
end

function kpiCenterMainView:showTipAnis()
    self:showTipAni(self.ui.m_questTipNode1)
    self:showTipAni(self.ui.m_questTipNode2)
    self:showTipAni(self.ui.m_questTipNode3)
end

function kpiCenterMainView:onEnter()
    self:setTitleName(getLang("52676901"))

    registerScriptObserver(self, self.showTip2, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.showTip2, GOLDEXCHANGE_SHOW_COMMAND)

    self.m_entryId = self:getScheduler():scheduleScriptFunc(
        function(dt) 
            if not tolua.isnull(self) then
                self:update(dt) 
            end
        end,
        1, false)

        GlobalDataCtr.setGoldButtonByBullionPaymement(true)
end

function kpiCenterMainView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)

    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    
    GlobalDataCtr.setGoldButtonByBullionPaymement(false)
   -- self.bullionPaymentTitle:removeFromParent()
end

function kpiCenterMainView:onTouchBegan(x, y)
    return false
end

function kpiCenterMainView:onTouchMoved(x, y)

end

function kpiCenterMainView:onTouchEnded(x, y)

end

function kpiCenterMainView:hideAllPageView()
    if self._pageView1 ~= nil then 
        -- cclog("self._pageView1:setVisible(false) ")
        self._pageView1:setVisible(false) 
    end
    if self._pageView2 ~= nil then 
        -- cclog("self._pageView2:setVisible(false) ")
        self._pageView2:setVisible(false) 
    end
    if self._pageView3 ~= nil then 
        -- cclog("self._pageView3:setVisible(false) ")
        self._pageView3:setVisible(false) 
    end

    self.ui.m_pPageIcon1:setSpriteFrame(CCLoadSprite:call("loadResource", "Com9_kpi_icon11.png"))
    self.ui.m_pPageIcon2:setSpriteFrame(CCLoadSprite:call("loadResource", "Com9_kpi_icon21.png"))
    self.ui.m_pPageIcon3:setSpriteFrame(CCLoadSprite:call("loadResource", "Com9_kpi_icon31.png"))

    self.ui.m_pPageName1:setColor(cc.c3b(255, 255, 255))
    self.ui.m_pPageName2:setColor(cc.c3b(255, 255, 255))
    self.ui.m_pPageName3:setColor(cc.c3b(255, 255, 255))
end


function kpiCenterMainView:onCleanup()
     GlobalDataCtr.setViewCokPaymentNoConsize(false)
end 
function kpiCenterMainView:showPageView(_view, _viewPath)
    -- cclog("kpiCenterMainView:showPageView")

    self:hideAllPageView()

    if _view ~= nil then
        -- cclog("kpiCenterMainView:showPageView 1")
        
        _view:setVisible(true)

        return _view
    else
        -- cclog("kpiCenterMainView:showPageView 2")
        local contentNodeSize = self.ui.m_contentNode:getContentSize()
        local _layer = Drequire(_viewPath):create(self.initParams,contentNodeSize)
        self.ui.m_contentNode:addChild(_layer)

        return _layer
    end
end

function kpiCenterMainView:onPageBtn1Click()
    -- cclog("kpiCenterMainView:onPageBtn1Click")
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    self._pageView1 = self:showPageView(self._pageView1, "game.kpiCenter.kpiCenterPageView1")

    -- self.viewTitle = getLang("52676902")
    -- self:setTitleName(self.viewTitle)

    self.ui.m_pPageIcon1:setSpriteFrame(CCLoadSprite:call("loadResource", "Com9_kpi_icon12.png"))
    self.ui.m_pPageName1:setColor(cc.c3b(255, 255, 10))
end

function kpiCenterMainView:onPageBtn2Click()
    -- cclog("kpiCenterMainView:onPageBtn2Click")
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    self._pageView2 = self:showPageView(self._pageView2, "game.kpiCenter.kpiCenterPageView2")

    -- self.viewTitle = getLang("52676903")
    -- self:setTitleName(self.viewTitle)

    self.ui.m_pPageIcon2:setSpriteFrame(CCLoadSprite:call("loadResource", "Com9_kpi_icon22.png"))
    self.ui.m_pPageName2:setColor(cc.c3b(255, 255, 10))
end

function kpiCenterMainView:onPageBtn3Click()
    -- cclog("kpiCenterMainView:onPageBtn3Click")
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    self._pageView3 = self:showPageView(self._pageView3, "game.kpiCenter.kpiCenterPageView3")

    -- self.viewTitle = getLang("52676904")
    -- self:setTitleName(self.viewTitle)
    
    self.ui.m_pPageIcon3:setSpriteFrame(CCLoadSprite:call("loadResource", "Com9_kpi_icon32.png"))
    self.ui.m_pPageName3:setColor(cc.c3b(255, 255, 10))
end

return kpiCenterMainView

