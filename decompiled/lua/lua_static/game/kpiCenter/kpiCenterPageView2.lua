--[[ 
    kpi整合界面 月卡
 ]]
local kpiCenterPageView2 = class("kpiCenterPageView2",
    function()
        return cc.Layer:create()
    end
)
kpiCenterPageView2.__index = kpiCenterPageView2


function kpiCenterPageView2:create(params,viewSize)
    local view = kpiCenterPageView2.new(params,viewSize)
    Drequire("game.kpiCenter.kpiCenterPageView2_ui"):create(view,1,viewSize)
    if view:initView() then
        return view
    end
    return ret
end

function kpiCenterPageView2:ctor(params,viewSize)
    self.initParams = params
    self.viewSize = viewSize
end

function kpiCenterPageView2:initView()
    if self:init() == false then
        cclog("kpiCenterPageView2 init error")
        return false
    end

    local layer = kpiCenterIntegrateMonthCardController:createView(self.viewSize)
    self.ui.m_contentNode:addChild(layer)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pTypeBtn1, getLang("52676905"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pTypeBtn2, getLang("683843"))

    self.ui.m_pTypeBtn1:setEnabled(false)
    self.ui.m_pTypeBtn2:setEnabled(true)
    self:showTips()
    return true
end

function kpiCenterPageView2:makeRedDot1()
    if self.m_redDotNode1 then
        return self.m_redDotNode1
    end

    self.m_redDotNode1 = cc.Node:create()
    self.m_redDotNode1:setScale(3)
    self.ui.m_pRedPot1:addChild(self.m_redDotNode1, 1)

    local redDotSprite = CCLoadSprite:call("createSprite", "Ui_shuzi_frame.png")
    redDotSprite:setScale(0.5)
    self.m_redDotNode1:addChild(redDotSprite)

    self.m_redDotLabel1 = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
    self.m_redDotLabel1:setScale(0.5)
    self.m_redDotLabel1:setColor(cc.c3b(255, 220, 160))
    self.m_redDotLabel1:setPositionY(1)
    self.m_redDotNode1:addChild(self.m_redDotLabel1)

    self.m_redDotNode1:setVisible(false)

    return self.m_redDotNode1
end

function kpiCenterPageView2:makeRedDot2()
    if self.m_redDotNode2 then
        return self.m_redDotNode2
    end

    self.m_redDotNode2 = cc.Node:create()
    self.m_redDotNode2:setScale(3)
    self.ui.m_pRedPot2:addChild(self.m_redDotNode2, 1)

    local redDotSprite = CCLoadSprite:call("createSprite", "Ui_shuzi_frame.png")
    redDotSprite:setScale(0.5)
    self.m_redDotNode2:addChild(redDotSprite)

    self.m_redDotLabel2 = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
    self.m_redDotLabel2:setScale(0.5)
    self.m_redDotLabel2:setColor(cc.c3b(255, 220, 160))
    self.m_redDotLabel2:setPositionY(1)
    self.m_redDotNode2:addChild(self.m_redDotLabel2)

    self.m_redDotNode2:setVisible(false)

    return self.m_redDotNode2
end

function kpiCenterPageView2:showTips()
    local _, count30, count7 = kpiCenterIntegrateMonthCardController:getTipsCount()

    -- dump(count30, "count30")
    -- dump(count7, "count7")

    local redDotNode1 = self:makeRedDot1()
    if count30 and count30 > 0 then
        redDotNode1:setVisible(true)
        self.m_redDotLabel1:setString(tostring(count30))
    else
        redDotNode1:setVisible(false)
    end

    local redDotNode2 = self:makeRedDot2()
    if count7 and count7 > 0 then
        redDotNode2:setVisible(true)
        self.m_redDotLabel2:setString(tostring(count7))
    else
        redDotNode2:setVisible(false)
    end
end

function kpiCenterPageView2:onEnter()

    if   self.initParams and   self.initParams.subIndex then
        local index = tonumber(self.initParams.subIndex or 1)
        local funcName = "onTypeBtn"..index.."Click"
        if self[funcName] then
           self[funcName](self)
        end
        
   end

    registerScriptObserver(self, self.showTips, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.showTips, GOLDEXCHANGE_SHOW_COMMAND)

end

function kpiCenterPageView2:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
end

function kpiCenterPageView2:onTouchBegan(x, y)
    return false
end

function kpiCenterPageView2:onTouchMoved(x, y)

end

function kpiCenterPageView2:onTouchEnded(x, y)

end

function kpiCenterPageView2:onTypeBtn1Click()
    cclog("kpiCenterMainView:onTypeBtn1Click")
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    self.ui.m_pTypeBtn1:setEnabled(false)
    self.ui.m_pTypeBtn2:setEnabled(true)

    self:showTips()

    CCSafeNotificationCenter:postNotification("kpiCenterPageView2:onTypeBtnClick", CCInteger:create(1))
end

function kpiCenterPageView2:onTypeBtn2Click()
    cclog("kpiCenterMainView:onTypeBtn2Click")
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    self.ui.m_pTypeBtn1:setEnabled(true)
    self.ui.m_pTypeBtn2:setEnabled(false)

    self:showTips()

    CCSafeNotificationCenter:postNotification("kpiCenterPageView2:onTypeBtnClick", CCInteger:create(2))
end

return kpiCenterPageView2

