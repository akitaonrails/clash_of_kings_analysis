local DragonStatementView = class("DragonStatementView", function()
    return cc.Layer:create()
end
)
DragonStatementView.__index = DragonStatementView

------------------------------------------ DragonStatementView Start --------------------------------------------
function DragonStatementView.create()
    dump("DragonStatementView:create")
	local view = DragonStatementView.new()
    Drequire("game.dragonBattle.DragonStatementView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonStatementView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self:createLabelForIndex()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnYes, getLang("115125"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, getLang("138513"))

    self.ui.m_title:setString(getLang("138516"))

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_WORLD_UI)
    layer:addChild(self)

    return true
end

function DragonStatementView:onEnter()
    registerScriptObserver(self, self.closeView, "dragon_state_return")
    dump("DragonStatementView:onEnter")
end

function DragonStatementView:onExit()
    unregisterScriptObserver(self, "dragon_state_return")
    dump("DragonStatementView:onExit")
end

function DragonStatementView:onTouchBegan(x, y)
    return true
    
end

function DragonStatementView:onTouchMoved(x, y)
end

function DragonStatementView:onTouchEnded(x, y)
end

function DragonStatementView:createLabelForIndex( )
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

    local msgLabel = cc.Label:createWithSystemFont(getLang("138517"), "Helvetica", 18, cc.size(viewSize.width,0)) 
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

function DragonStatementView:onBtnYesClick(  )
    self:checkButtonState(1)
end

function DragonStatementView:onBtnNoClick(  )
    self:checkButtonState(2)
end

function DragonStatementView:checkButtonState( btnIndex )
    if btnIndex == 2 then
        local view = Drequire("game.dragonBattle.DragonStatementTipsView"):create()
        PopupViewController:addPopupInView(view)
    elseif btnIndex == 1 then
        cc.UserDefault:getInstance():setIntegerForKey("dragon_state", ImperialSceneLuaManager.getInstance().dragon_state_version)
        self:removeFromParent()
    end
end

function DragonStatementView:closeView(  )
    self:removeFromParent()
end

return DragonStatementView
