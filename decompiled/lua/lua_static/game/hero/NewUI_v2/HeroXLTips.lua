HeroXLTips = class("HeroXLTips", function()
        return PopupBaseView:create()
    end
)
HeroXLTips.__index = HeroXLTips

------------------------------------------ HeroXLTips Start --------------------------------------------

function HeroXLTips:create()
    local view = HeroXLTips.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function HeroXLTips:initView()
    if self:init(true, 0) == false then
        MyPrint("HeroXLTips init error")
        return false
    end
    MyPrint("HeroXLTips init")
    self:setHDPanelFlag(true)
    
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/HeroXLTips.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("HeroXLTips loadccb error")
        return false
    end

    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_bIsPad then
        nodeccb:setScale(2.0)
    else
        nodeccb:setScale(1.0)
    end
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
    self:addChild(nodeccb)

    self.ccbNode = nodeccb
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        MyPrint("HeroXLTips:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    self.m_nameLabel:setString(getLang("107527"))
    self.m_msgLabel:setString(getLang("169808"))
    self.m_shareLab:setString(getLang("169809"))
    self.m_checkBox:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("110031"))

    self.m_isChecked = false
    return true
end

function HeroXLTips:onEnter()

end

function HeroXLTips:onExit()
end

function HeroXLTips:onTouchBegan(x, y)
    return true
end

function HeroXLTips:onTouchMoved(x, y)
end

function HeroXLTips:onTouchEnded(x, y)
    if isTouchInside(self.node_checkTips,x,y) then
        if self.m_isChecked then
            self.m_isChecked = false
            self.m_checkBox:setVisible(false)
        elseif not self.m_isChecked then
            self.m_isChecked = true
            self.m_checkBox:setVisible(true)
        end
    end
    if isTouchInside(self.m_bg, x, y) == false then
        MyPrint("HeroXLTips:onTouchEnded not touchInside m_touchNode")
        self = tolua.cast(self,"PopupBaseView")
        self:call("closeSelf")
    end
    return true
end

function HeroXLTips:onOkBtnClick(  )
    --勾选今日不再提醒
    if self.m_isChecked then
        local nextTime = getWorldTime() + 24 * 60 * 60
        cc.UserDefault:getInstance():setStringForKey("HERO_XL_TIPS", tostring(nextTime))
    end 
    CCSafeNotificationCenter:call("postNotification", "hero_info_onBackPost")
    self = tolua.cast(self,"PopupBaseView")
    self:call("closeSelf")
    MyPrint("HeroXLTips:closeSelf")
end

return HeroXLTips







