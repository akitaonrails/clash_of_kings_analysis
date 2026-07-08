KingRightsIconTipLuaView  = KingRightsIconTipLuaView or {}
ccb["KingRightsIconTipLuaView"] = KingRightsIconTipLuaView

local KingRightsIconTipView = class("KingRightsIconTipView", function() return PopupBaseView:comFunc("create", 0) end )
KingRightsIconTipView.__index = KingRightsIconTipView

function KingRightsIconTipView:create(path,sid)
    local view = KingRightsIconTipView.new()
    if view:initView(path,sid) == true then
        return view
    end
    return nil
end
function KingRightsIconTipView:initView(path,sid)
    --print("KingRightsIconTipView:initView____1")
    self.rootPath = path
    self.skillid = sid
    -- if self:init(true,0) == false then
    local dic0 = CCDictionary:create()
    dic0:setObject(CCBool:create(true), "1")
    dic0:setObject(CCInteger:create(0), "2")
    if self:comFunc("init", dic0):getValue() == false then
        return false
    end
    --print("KingRightsIconTipView:initView____2")
    -- self:setHDPanelFlag(true)
    local dic1 = CCDictionary:create()
    dic1:setObject(CCBool:create(true), "1")
    self:comFunc("setHDPanelFlag", dic1)
    -- loadLuaResource(self.rootPath  .. "/resources/kingrights.plist")
    -- local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    local isPad = CCCommonUtilsForLua:comFunc("isIosAndroidPad", 0):getValue()
    --print("KingRightsIconTipView:initView____3")
    local  proxy = cc.CCBProxy:create()

    --print("KingRightsIconTipView:initView____4")
    local ccbiURL = "KingRightsIconTipLuaView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy,KingRightsIconTipLuaView)
    if nodeccb == nil then
        return false
    end
    --print("KingRightsIconTipView:initView____5")
    if nil ~= KingRightsIconTipLuaView["m_buildBG"] then
        self.m_buildBG = tolua.cast(KingRightsIconTipLuaView["m_buildBG"],"ccui.Scale9Sprite")
    end
    if nil == self.m_buildBG then
        return false
    end
    --print("KingRightsIconTipView:initView____6")
    if nil ~= KingRightsIconTipLuaView["m_buildBG2"] then
        self.m_buildBG2 = tolua.cast(KingRightsIconTipLuaView["m_buildBG2"],"ccui.Scale9Sprite")
    end
    if nil == self.m_buildBG2 then
        return false
    end
    --print("KingRightsIconTipView:initView____7")
    if nil ~= KingRightsIconTipLuaView["m_msgLabel"] then
        self.m_msgLabel = tolua.cast(KingRightsIconTipLuaView["m_msgLabel"],"cc.Label")
    end
    if nil == self.m_msgLabel then
        return false
    end
    --print("KingRightsIconTipView:initView____8")
    if nil ~= KingRightsIconTipLuaView["m_titleLabel"] then
        self.m_titleLabel = tolua.cast(KingRightsIconTipLuaView["m_titleLabel"],"cc.Label")
    end
    if nil == self.m_titleLabel then
        return false
    end
    --print("KingRightsIconTipView:initView____9")
    --print("KingRightsIconTipView:initView____11")
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    local screenSize = cc.Director:getInstance():getIFWinSize()
    local versionDict = CCDictionary:create()
    versionDict:setObject(CCString:create(tostring("5.19.0")), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", versionDict):getValue() then
        screenSize = getWinSize()
    end
    self:setContentSize(screenSize)
    nodeccb:setPositionY((screenSize.height - nodeccb:getContentSize().height)*0.5)

    --print("KingRightsIconTipView:initView____12")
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
        -- touchif:setTouchEnabled(true)
        dic1:setObject(CCBool:create(true), "1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end
    --print("KingRightsIconTipView:initView____13")

    --print("KingRightsIconTipView:initView____14")
    local sName,sTip = self.ctrl:getKingRightsSkillTip(self.skillid,true)
    -- self.m_titleLabel:setString(LuaController:getLang(sName))
    dic1:setObject(CCString:create(tostring(sName)), "1")
    self.m_titleLabel:setString(LuaController:comFunc("getLang", dic1):getCString())
    self.m_msgLabel:setString(sTip)
    self:autoLayout()
    return true
end

function KingRightsIconTipView:onTouchBegan(x, y)
    return true
end
function KingRightsIconTipView:onTouchMoved(x, y)
end
function KingRightsIconTipView:onTouchEnded(x, y)
    if nil ~= self.m_buildBG:getParent() then
        local pos = self.m_buildBG:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_buildBG:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == false then
            --print("KingRightsIconTipView:touchInside__3")
            -- self:closeSelf()
            self:comFunc("closeSelf", 0)
            return
        end
    end
    --print("KingRightsIconTipView:onTouchEnded")
end
function KingRightsIconTipView:autoLayout()
    -- body
    local tH = self.m_titleLabel:getContentSize().height
    local cH = self.m_msgLabel:getContentSize().height
    local addH = 0
    if tH > 25 then
        addH = tH - 25
    end
    if cH > 20 then
        addH = addH + cH - 20
    end
    --print("KingRightsIconTipView:autoLayout",tH,cH)
    if addH > 0 then 
        self.m_buildBG:setContentSize(cc.size(self.m_buildBG:getContentSize().width,150+addH))
    end
end
function KingRightsIconTipView:onExit()
    local chechV = "2.0.13"
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(chechV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
        local targetPlatform = cc.Application:getInstance():getTargetPlatform()
        if (3 == targetPlatform) then
            releaseLuaResourceForAndroid(self.rootPath .. "/resources/" , "kingrights")
        else
            releaseLuaResource(self.rootPath .. "/resources/kingrights")
        end
    end
    
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        -- touchif:setTouchEnabled(true)
        dic1:setObject(CCBool:create(true), "1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:unregisterScriptTouchHandler()
    end
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
end

return KingRightsIconTipView