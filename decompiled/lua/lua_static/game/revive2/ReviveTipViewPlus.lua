require("lua_static.initLib")

--
-- ReviveTipView
--

ReviveTipLuaView  = ReviveTipLuaView or {}
ccb["ReviveTipLuaView"] = ReviveTipLuaView

ReviveTipView = class("ReviveTipView",
    function()
        return PopupBaseView:comFunc("create", 0)
    end
)
ReviveTipView.__index = ReviveTipView
function ReviveTipView:create()
    local view = ReviveTipView.new()
    if view:initView() == true then
        return view
    end
    return nil
end
function ReviveTipView:initView()
    local dict = CCDictionary:create()
    local path = cc.FileUtils:getInstance():getWritablePath()
    self.rootPath = path
    
    dict:setObject(CCBool:create(true),"1")
    dict:setObject(CCInteger:create(0),"2")
    if self:comFunc("init",dict):getValue() == false then
    -- if self:init(true,0) == false then
        return false
    end
    dict:setObject(CCBool:create(true),"1")
    self:comFunc("setHDPanelFlag",dict)
    -- self:setHDPanelFlag(true)
    -- local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.isPad = false-- CCCommonUtilsForLua:comFunc("isIosAndroidPad",0):getValue()

    local  proxy = cc.CCBProxy:create()

    local ccbiURL = ""
    if isPad == true then
        ccbiURL = "ReviveTipLuaViewPad.ccbi"
    else
        ccbiURL = "ReviveTipLuaView.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy,ReviveTipLuaView)
    if nodeccb == nil then
        return false
    end
    if nil ~= ReviveTipLuaView["m_buildBG"] then
        self.m_buildBG = tolua.cast(ReviveTipLuaView["m_buildBG"],"ccui.Scale9Sprite")
    end
    if nil == self.m_buildBG then
        return false
    end

    if nil ~= ReviveTipLuaView["m_msgLabel"] then
        self.m_msgLabel = tolua.cast(ReviveTipLuaView["m_msgLabel"],"cc.Label")
    end
    if nil == self.m_msgLabel then
        return false
    end
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    local screenSize = cc.Director:getInstance():getWinSize()
    local versionDict = CCDictionary:create()
    versionDict:setObject(CCString:create(tostring("3.9.0")), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", versionDict):getValue() then
        screenSize = cc.Director:getInstance():getIFWinSize()
    end
    self:setContentSize(screenSize)
    nodeccb:setPositionY((screenSize.height - nodeccb:getContentSize().height)*0.5)

    local function onNodeEvent(event)
        if event == "enter" then
            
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
        dic1:setObject(CCBool:create(true), "1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end
    local totaldead = 0
    local needCnt = 0
    local curCnt = 0
    if CEMETERY_INFO ~= nil then
        if CEMETERY_INFO["KINGDOM"] ~= nil then
            if CEMETERY_INFO["KINGDOM"]["totaldead"] ~= nil then
                totaldead = tonumber(CEMETERY_INFO["KINGDOM"]["totaldead"])
            end
            if CEMETERY_INFO["KINGDOM"]["needcontributionsum"] ~= nil then
                needCnt = tonumber(CEMETERY_INFO["KINGDOM"]["needcontributionsum"])
            end
            if CEMETERY_INFO["KINGDOM"]["totalcontribution"] ~= nil then
                curCnt = tonumber(CEMETERY_INFO["KINGDOM"]["totalcontribution"])
            end
        end
    end 
    local  dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring("145011")),"1")
    local temp1 = LuaController:comFunc("getLang",dict):getCString()
   
    dict:setObject(CCString:create(tostring("145040")),"1")
    local temp2 = LuaController:comFunc("getLang",dict):getCString()

    dict:setObject(CCString:create(tostring("145041")),"1")
    local temp3 = LuaController:comFunc("getLang",dict):getCString()
    local sTip = temp1 .. "\n\n" .. temp2 .. "\n" .. tostring(totaldead) .. "\n" .. temp3 .. "\n" .. tostring(curCnt) .. "/" .. tostring(needCnt)
    --local sTip = LuaController:getLang("145011") .. "\n\n" .. LuaController:getLang("145040") .. "\n" .. tostring(totaldead) .. "\n" .. LuaController:getLang("145041") .. "\n" .. tostring(curCnt) .. "/" .. tostring(needCnt)
    
    self.m_msgLabel:setString(sTip)
    self:autoLayout()
    return true
end

function ReviveTipView:onTouchBegan(x, y)
    return true
end
function ReviveTipView:onTouchMoved(x, y)
end
function ReviveTipView:onTouchEnded(x, y)
    if nil ~= self.m_buildBG:getParent() then
        local pos = self.m_buildBG:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_buildBG:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == false then
            -- self:closeSelf()
            self:comFunc("closeSelf", 0)
            return
        end
    end
end
function ReviveTipView:autoLayout()
    -- body
    local cH = self.m_msgLabel:getContentSize().height
    local addH = 0
    if cH > 80 then
        addH = addH + cH - 80
    end
    if addH > 0 then 
        self.m_buildBG:setContentSize(cc.size(self.m_buildBG:getContentSize().width,150+addH))
    end
end
function ReviveTipView:onExit()
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        -- touchif:setTouchEnabled(true)
        touchif:unregisterScriptTouchHandler()
    end
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
end
function ReviveTipView:CMDCallbackForLua(cmdname,data)
    -- body
end
function ReviveTipView:NotificationCallbackForLua(cmdname)
    -- body
end
function ReviveTipView:NotificationCallbackForLuaWithParams(cmdname,object)
    -- body
end