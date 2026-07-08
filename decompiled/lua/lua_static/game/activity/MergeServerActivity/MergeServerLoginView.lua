local MergeServerLoginView =
    class(
    "MergeServerLoginView",
    function()
        return PopupBaseView:create()
    end
)

function MergeServerLoginView:create()
    MyPrint("MergeServerLoginView:create")
    local view = MergeServerLoginView.new()
    Drequire("game.activity.MergeServerActivity.MergeServerLoginView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function MergeServerLoginView:initView()
    self.m_clickCount = 0
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer, -1)
    CCLoadSprite:call("loadDynamicResourceByName", "57374_face")

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)
    self.ui.m_nameLabel:setString(getLang("168536"))
    self.ui.m_msgLabel:setString(getLang("561076", GlobalData:call("getPlayerInfo"):getProperty("name")))
end

function MergeServerLoginView:onEnter()
end

function MergeServerLoginView:onExit()
end

function MergeServerLoginView:onTouchBegan(x, y)
    if self.m_clickCount >= 1 then
        local view = Drequire("game.activity.MergeServerActivity.MergeServerMainView"):create()
        PopupViewController:addPopupView(view)
        self:call("closeSelf")
    elseif self.m_clickCount == 0 then
        local fadeout = cc.FadeOut:create(0.4)
        local function callback()
            self.ui.m_msgLabel:setString(getLang("561078"))
        end
        local callfunc = cc.CallFunc:create(callback)
        local fadein = cc.FadeIn:create(0.4)
        local seq = cc.Sequence:create(fadeout, callfunc, fadein)
        self.ui.m_msgLabel:runAction(seq)
        self.m_clickCount = 1
    end
    return true
end
function MergeServerLoginView:onTouchMoved(x, y)
end

function MergeServerLoginView:onTouchEnded(x, y)
end

return MergeServerLoginView
