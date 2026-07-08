local DragonStatementTipsView = class("DragonStatementTipsView", function()
    return cc.Layer:create()
end
)
DragonStatementTipsView.__index = DragonStatementTipsView


------------------------------------------ DragonStatementTipsView Start --------------------------------------------
function DragonStatementTipsView.create()
    dump("DragonStatementTipsView:create")
	local view = DragonStatementTipsView.new()
    Drequire("game.dragonBattle.DragonStatementTipsView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonStatementTipsView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReturn, getLang("138514"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, getLang("138513"))

    self:createLabelForIndex()
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_WORLD_UI)
    layer:addChild(self)

    return true
end

function DragonStatementTipsView:onEnter()
    dump("DragonStatementTipsView:onEnter")
end

function DragonStatementTipsView:onExit()
    dump("DragonStatementTipsView:onExit")
end

function DragonStatementTipsView:createLabelForIndex( )
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.node_scroll:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.node_scroll:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang("138515"), "Helvetica", 18, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(255, 255, 255))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight));
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight));
end

function DragonStatementTipsView:onTouchBegan(x, y)
    return true
    
end

function DragonStatementTipsView:onTouchMoved(x, y)
end

function DragonStatementTipsView:onTouchEnded(x, y)
end

function DragonStatementTipsView:onBtnReturnClick(  )
    self:checkButtonState(3)
end

function DragonStatementTipsView:onBtnNoClick(  )
    self:checkButtonState(4)
end

function DragonStatementTipsView:checkButtonState( btnIndex )
    if btnIndex == 4 then
        cc.UserDefault:getInstance():setIntegerForKey("dragon_state", ImperialSceneLuaManager.getInstance().dragon_state_version)
        CCSafeNotificationCenter:call("postNotification", "dragon_state_return")
    end
    self:removeFromParent()
end

return DragonStatementTipsView

