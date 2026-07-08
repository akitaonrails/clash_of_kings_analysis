require("lua_static.initLib")
require ("game.revive2.ReviveSoldierCellPlus")
--
-- ReviveSoldierViewPlus
--

ReviveSoldierLuaView  = ReviveSoldierLuaView or {}
ccb["ReviveSoldierLuaView"] = ReviveSoldierLuaView

ReviveSoldierViewPlus = class("ReviveSoldierViewPlus",
    function()
        return PopupBaseView:comFunc("create", 0)
    end
)
ReviveSoldierViewPlus.__index = ReviveSoldierViewPlus
function ReviveSoldierViewPlus:create(param)
    local view = ReviveSoldierViewPlus.new()
    if view:initView(param) == true then
        return view
    end
    return nil
end
function ReviveSoldierViewPlus:initView(param)
    local dict = CCDictionary:create()
    local path = cc.FileUtils:getInstance():getWritablePath()
    self.rootPath = path
    self.param = param
    
    dict:setObject(CCBool:create(true),"1")
    dict:setObject(CCInteger:create(0),"2")
    if self:comFunc("init",dict):getValue() == false then
    -- if self:init(true,0) == false then
        return false
    end

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 204, true)
    -- dict = CCDictionary:create()
    -- dict:setObject(CCInteger:create(204),"2")
    -- dict:setObject(CCBool:create(true),"1")
    -- LuaController:comFunc("doResourceByCommonIndex",dict)
    -- LuaController:doResourceByCommonIndex(208,true)

    dict:setObject(CCBool:create(true),"1")
    self:comFunc("setHDPanelFlag",dict)
    -- self:setHDPanelFlag(true)
    -- local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    local isPad = false--CCCommonUtilsForLua:comFunc("isIosAndroidPad",0):getValue()

    local  proxy = cc.CCBProxy:create()

    local ccbiURL = ""
    if isPad == true then
        ccbiURL = "ReviveSoldierLuaViewPad_v2.ccbi"
    else
        ccbiURL = "ReviveSoldierLuaView_v2.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy,ReviveSoldierLuaView)
    if nodeccb == nil then
        return false
    end

    if false == self:onAssignCCBMemberVariable() then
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
        dic1:setObject(CCBool:create(true), "1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end
    
    local  dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring("145054")),"1")--145054=通过“忠诚的战士”活动，您无偿召回了以下的流亡者
    local temp1 = LuaController:comFunc("getLang",dict):getCString()
    self.m_msgLabel:setString(temp1)

    dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring("145053")),"1")--145053=召回的流亡者
    temp1 = LuaController:comFunc("getLang",dict):getCString()
    self.m_title:setString(temp1)

    if nil ~= self.m_listNode then        
        local size = self.m_listNode:getContentSize()
        local scrollView1 = cc.ScrollView:create()
        if nil ~= scrollView1 then
            scrollView1:setViewSize(self.m_listNode:getContentSize())
            scrollView1:setPosition(CCPoint(0,0))
            scrollView1:setScale(1.0)
            scrollView1:ignoreAnchorPointForPosition(true)
            scrollView1:setDirection(1)
            scrollView1:setClippingToBounds(true)
            scrollView1:setBounceable(true)
            local offsetY = 0
            if true then
                local i = 1
                for k,v in pairs(param["reviveObject"]) do
                    MyPrint("player.click.revive " .. k .. " , " .. v)
                    if tonumber(v) > 0 then
                        local sprite =  ReviveSoldierCellPlus:create(self.rootPath,k,v)
                        scrollView1:addChild(sprite)
                        sprite:setPositionY(offsetY)
                        if i%2==0 then
                            sprite:setPositionX(280)
                            offsetY = offsetY + 130
                        else
                            sprite:setPositionX(20)
                            
                        end
                        i = i + 1
                    end
                end
                if i%2 ~= 0 then
                    offsetY = offsetY + 130
                end
            else
                for i=1,5 do
                    local sprite =  ReviveSoldierCellPlus:create(self.rootPath,107109,7811)
                    scrollView1:addChild(sprite)
                    sprite:setPositionY(offsetY)
                    if i%2==0 then
                        sprite:setPositionX(280)
                    else
                        sprite:setPositionX(20)
                        offsetY = offsetY + 130
                    end
                end
            end
            scrollView1:setContentSize(CCSize(450,offsetY))
            local cH = self.m_listNode:getContentSize().height
            scrollView1:setContentOffset(CCPoint(0, cH - offsetY))
            self.m_listNode:addChild(scrollView1);
        end
    end
    return true
end

function ReviveSoldierViewPlus:onTouchBegan(x, y)
    self.close=false
    if nil ~= self.m_buildBG:getParent() then
        local pos = self.m_buildBG:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_buildBG:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == false then
            self.close=true
        end
    end
    return true
end
function ReviveSoldierViewPlus:onTouchMoved(x, y)
end
function ReviveSoldierViewPlus:onTouchEnded(x, y)
    if nil ~= self.m_buildBG:getParent() then
        local pos = self.m_buildBG:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_buildBG:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == false and self.close then
            -- self:closeSelf()
            self:comFunc("closeSelf", 0)
            return
        end
    end
end

function ReviveSoldierViewPlus:onEnter()
end
function ReviveSoldierViewPlus:onExit()
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true), "1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:unregisterScriptTouchHandler()
    end
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
end

function ReviveSoldierViewPlus:onAssignCCBMemberVariable()
    if nil ~= ReviveSoldierLuaView["m_buildBG"] then
        self.m_buildBG = tolua.cast(ReviveSoldierLuaView["m_buildBG"],"ccui.Scale9Sprite")
    end
    if nil == self.m_buildBG then
        return false
    end
    if nil ~= ReviveSoldierLuaView["m_title"] then
        self.m_title = tolua.cast(ReviveSoldierLuaView["m_title"],"cc.Label")
    end
    if nil == self.m_title then
        return false
    end
    if nil ~= ReviveSoldierLuaView["m_msgLabel"] then
        self.m_msgLabel = tolua.cast(ReviveSoldierLuaView["m_msgLabel"],"cc.Label")
    end
    if nil == self.m_msgLabel then
        return false
    end
    if nil ~= ReviveSoldierLuaView["m_listNode"] then
        self.m_listNode = tolua.cast(ReviveSoldierLuaView["m_listNode"],"cc.Label")
    end
    if nil == self.m_listNode then
        return false
    end

    return true
end

function ReviveSoldierViewPlus:CMDCallbackForLua(cmdname,data)
    -- body
end
function ReviveSoldierViewPlus:NotificationCallbackForLua(cmdname)
    -- body
end
function ReviveSoldierViewPlus:NotificationCallbackForLuaWithParams(cmdname,object)
    -- body
end