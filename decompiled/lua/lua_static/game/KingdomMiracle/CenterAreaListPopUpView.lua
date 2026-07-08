CenterAreaListPopUpView = class("CenterAreaListPopUpView", function()
        return PopupBaseView:create()
    end
)
CenterAreaListPopUpView.__index = CenterAreaListPopUpView

------------------------------------------ CenterAreaListPopUpView Start --------------------------------------------

function CenterAreaListPopUpView:create(serverId)
    local view = CenterAreaListPopUpView.new()
    if view:initView(serverId) == false then
        return nil
    end
    return view
end

function CenterAreaListPopUpView:initView(serverId)
    if self:init(true, 1) == false then
        MyPrint("CenterAreaListPopUpView init error")
        return false
    end
    MyPrint("CenterAreaListPopUpView init succese!")
--加载动态资源
    -- CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    self:setHDPanelFlag(true)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/CenterAreaListPopUpView.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/CenterAreaListPopUpView.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("CenterAreaListPopUpView loadccb error")
        return false
    end
    self:setContentSize(nodeccb:getContentSize())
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
    local addHeight = self:call("getExtendHeight")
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
        MyPrint("CenterAreaListPopUpView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
        touchif:comFunc("setTouchEnabled", dic1)
    end
    self.m_serverId = serverId

    CCCommonUtilsForLua:call("setButtonTitle", self.m_listBtn, getLang(""))
    CCCommonUtilsForLua:call("setButtonTitle", self.m_intoBtn, getLang(""))
    -- if 1 then     --cjytest 是否有权限查看
    --     self.m_listBtn:setVisible(false)
    --     self.m_intoBtn:setPositionY((self.m_intoBtn:getPositionY() + self.m_listBtn:getPositionY()) / 2)
    -- end
    return true
end

function CenterAreaListPopUpView:onEnter()
    MyPrint("CenterAreaListPopUpView:onEnter")
end

function CenterAreaListPopUpView:onExit()
end

function CenterAreaListPopUpView:onTouchBegan(x, y)
    return true
end

function CenterAreaListPopUpView:onTouchMoved(x, y)
end

function CenterAreaListPopUpView:onTouchEnded(x, y)
    if not isTouchInside(self.m_bg, x, y) then
        self:call("closeSelf")
    end
end

function CenterAreaListPopUpView:onIntoClick( )
    
end
function CenterAreaListPopUpView:onListClick( )
    
end
return CenterAreaListPopUpView







