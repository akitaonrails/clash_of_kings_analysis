

local AtlantisBossRaidEnterDialog = class("AtlantisBossRaidEnterDialog",
function()
    return PopupBaseView:create()
end
)


function AtlantisBossRaidEnterDialog:create(title, label1, label2, okcallback)
    local view = AtlantisBossRaidEnterDialog.new()
    Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidEnterDialog_ui"):create(view)
    if view:initView(title, label1, label2, okcallback) then
        return view
    end
end

function AtlantisBossRaidEnterDialog:initView(title, label1, label2, okcallback)
    CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")

    self.ui.m_title:setString( title )
    self.ui.m_label1:setString( label1 )
    self.ui.m_label2:setString( label2 )

    self.v_okCallback = okcallback

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("52585052"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("52585053"))

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchlayer:setTouchEnabled(true)
    self.ui.m_touchlayer:setSwallowsTouches(false)

    return true
end

function AtlantisBossRaidEnterDialog:onClickBtnOK()
    if self.v_okCallback then
		self.v_okCallback()
	end
	self:closeSelf()
end

function AtlantisBossRaidEnterDialog:onClickBtnCancel(  )
	self:closeSelf()
end

function AtlantisBossRaidEnterDialog:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function AtlantisBossRaidEnterDialog:onTouchBegan(x, y)
	self.onTouch = nil
    if isTouchInside(self.ui.m_touchlayer2,x,y) then
        return false
    end
    if isTouchInside(self.ui.m_touchlayer,x,y) then
        self.onTouch = ccp(x,y)
        return true
    end
    return false
end

function AtlantisBossRaidEnterDialog:onTouchEnded(x, y)
    if self.onTouch and ccpDistance(self.onTouch,ccp(x,y)) < 20 then
        self:closeSelf()
    end
end

return AtlantisBossRaidEnterDialog