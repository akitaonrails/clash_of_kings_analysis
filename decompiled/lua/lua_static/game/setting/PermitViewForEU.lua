local PermitViewForEU = class("PermitViewForEU", function()
    return cc.Layer:create()
end
)
PermitViewForEU.__index = PermitViewForEU

------------------------------------------ PermitViewForEU Start --------------------------------------------
function PermitViewForEU.create()
    dump("PermitViewForEU:create")
	local view = PermitViewForEU.new()
    Drequire("game.setting.PermitViewForEU_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function PermitViewForEU:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_title1:setString(getLang("4001007"))
    self.ui.m_title2:setString(getLang("4001011"))
    self.ui.m_title3:setString(getLang("4001014"))

    self.m_labelTopIndex = "m_labelTopIndex"
    self.m_labelMiddleIndex = "m_labelMiddleIndex"
    self.m_labelBottomIndex = "m_labelBottomIndex"

    self:createLabelForIndex()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang("4001008"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang("4001008"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn3, getLang("4001008"))

    self.ui.m_viewContainer1:setVisible(false)

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
    return true
end

function PermitViewForEU:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    dump("PermitViewForEU:onEnter")
end

function PermitViewForEU:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    dump("PermitViewForEU:onExit")
end

function PermitViewForEU:onTouchBegan(x, y)
    return true
    
end

function PermitViewForEU:onTouchMoved(x, y)
end

function PermitViewForEU:onTouchEnded(x, y)
end

function PermitViewForEU:createLabelForIndex( )
    for i=1,3 do
        local node = nil
        local hyperNode = nil
        local tempText = ""
        local name = ""
        if i == 1 then
            node = self.ui.m_viewContainer1
            hyperNode = self.ui.node_topPriLabel
            name = getLang("")
            tempText = getLang("4001007")
        elseif i == 2 then
            node = self.ui.m_viewContainer2
            hyperNode = self.ui.node_middlePriLabel
            name = getLang("4001009")
            tempText = getLang("4001010")
        elseif i == 3 then
            node = self.ui.m_viewContainer3
            hyperNode = self.ui.node_bottomPriLabel
            name = getLang("4001012")
            tempText = getLang("4001013")
        end

        local scrollView = cc.ScrollView:create()
        local viewSize = node:getContentSize()
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(1)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)

        node:addChild(scrollView)

        local msgLabel = cc.Label:createWithSystemFont(tempText, "Helvetica", 18, cc.size(viewSize.width,0)) 
        msgLabel:setColor(cc.c3b(255, 255, 255))
        msgLabel:setAnchorPoint(cc.p(0, 0))
        scrollView:addChild(msgLabel)
        local msgHeight = msgLabel:getContentSize().height
        if msgHeight <= viewSize.height then
            scrollView:setTouchEnabled(false)
        end
        scrollView:setContentSize(CCSize(viewSize.width,msgHeight));
        scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight));
        
        -- privacy
        if i ~= 1 then
            local hyperText = "<s 26><c 2cafd4ff><h "..name.."@".. i .."><c ca965dff>"
            local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(200,0),true)
            dateLabel:setAnchorPoint(cc.p(0.5,0.5))
            hyperNode:addChild(dateLabel)
            local function onRegisterHyper(rf)
                self:onClickInfo(rf)
            end
            local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
            dateLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
        end
    end
end

--信息
function PermitViewForEU:onClickInfo(rf)
    if rf == "1" then
        LuaController:call("showFAQ","45251")
    elseif rf == "2" then
        LuaController:call("showFAQ","45292")
    elseif rf == "3" then
        LuaController:call("showFAQ","45293")
    end
end  

function PermitViewForEU:onBtn1Click(  )
    self.ui.m_btn1:setEnabled(false)
    self:checkButtonState(1)
    -- self.ui.m_btn2:setEnabled(true)
    -- self.ui.m_btn3:setEnabled(true)
end

function PermitViewForEU:onBtn2Click(  )
    self.ui.m_btn2:setEnabled(false)
    self:checkButtonState(2)
end

function PermitViewForEU:onBtn3Click(  )
    self.ui.m_btn3:setEnabled(false)
    self:checkButtonState(3)
end

function PermitViewForEU:checkButtonState( btnIndex )
    if not self.ui.m_btn1:isEnabled() and not self.ui.m_btn2:isEnabled() and not self.ui.m_btn3:isEnabled() then
        cc.UserDefault:getInstance():setStringForKey("user_EU_commit", "EU")
        cc.UserDefault:getInstance():flush()
        CCSafeNotificationCenter:call("postNotification", "user_choose_area")
        self:removeFromParent()
    end
end

return PermitViewForEU

