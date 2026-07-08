local UpdateAnnounceManager = require("game.updateAnnouncement.UpdateAnnounceManager")

UpdateAnnounceView = class("UpdateAnnounceView", function()
        return PopupBaseView:create()
    end
)
UpdateAnnounceView.__index = UpdateAnnounceView

local UpdateAnnounce_Cell_Height = 80
local UpdateAnnounce_Cell_Width = 320
------------------------------------------ UpdateAnnounceCell Start --------------------------------------------
local UpdateAnnounceCell = class("UpdateAnnounceCell", function()
    return cc.Layer:create()
end)

function UpdateAnnounceCell:create(dialog)
    local ret = UpdateAnnounceCell.new()
    if ret:init(dialog) == false then
        return nil
    end
    return ret
end

function UpdateAnnounceCell:init(dialog)
    local ccbiURL = ""
    ccbiURL = "ccbi/UpdateAnnounceCell.ccbi"
    local  proxy = cc.CCBProxy:create()
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("UpdateAnnounceCell loadccb error")
        return false
    end
    MyPrint("UpdateAnnounceCell create success")
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    --初始化界面
    self.m_tipLabel:setString(dialog)
    local height = self.m_tipLabel:getContentSize().height
    self.m_tipSpr:setPositionY(height)
    self:setContentSize(CCSizeMake(UpdateAnnounce_Cell_Width, height))
    MyPrint("UpdateAnnounceCell:init contentSize.height is "..tostring(height))
    return true
end

function UpdateAnnounceCell:getCellHeight()
    return self:getContentSize().height
end
------------------------------------------ UpdateAnnounceCell End --------------------------------------------

------------------------------------------ UpdateAnnounceView Start --------------------------------------------

function UpdateAnnounceView:create(params)
    local view = UpdateAnnounceView.new()
    if view:initView(params) == false then
        return nil
    end
    return view
end

function UpdateAnnounceView:initView(params)
    if self:init(true, 0) == false then
        MyPrint("UpdateAnnounceView init error")
        return false
    end
    MyPrint("UpdateAnnounceView init")
    self:setHDPanelFlag(true)
    
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/UpdateAnnounceView.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("UpdateAnnounceView loadccb error")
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

        MyPrint("UpdateAnnounceView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    self = tolua.cast(self,"PopupBaseView")

    local data = {}
    self.m_announceType = tostring(params.announceType)
    MyPrint("UpdateAnnounceView self.m_announceType is "..tostring(self.m_announceType))
    local showedAnnounce = UpdateAnnounceManager.getShowedAnnounceIdByType(self.m_announceType)
    local now = LuaController:call("getTimeStamp")
    self.willShowAnnounce = ""
    dump(UpdateAnnounceManager.showedAnnounce, "UpdateAnnounceView dump showedAnnounce ")
    MyPrint("UpdateAnnounceView showedAnnounce is "..showedAnnounce)

    local announceTotalVec = CCCommonUtilsForLua:getGroupByKey("pve_update")
    if announceTotalVec ~= nil then
        for k,v in pairs(announceTotalVec) do
            if self.m_announceType == v.type and string.find(showedAnnounce, k) == nil then
                if CCCommonUtilsForLua:call("checkVersion", tostring(v.version)) then
                    local startTime = tonumber(v.start_time)
                    local endTime = tonumber(v.end_time)
                    if now >= startTime and now <= endTime then
                        local dialog = tostring(v.dialog)
                        local dialogTbl = string.split(dialog, "|")
                        local para1 = v.para1
                        local para2 = v.para2
                        for i=1,#dialogTbl do
                            if para1 ~= nil and para1 ~= "" then
                                data[#data + 1] = getLang(dialogTbl[i], tostring(para1))
                            elseif para2 ~= nil and para2 ~= "" then
                                data[#data + 1] = getLang(dialogTbl[i], getLang(tostring(para2)))
                            else
                                data[#data + 1] = getLang(dialogTbl[i])
                            end
                        end
                        if self.willShowAnnounce == "" then
                            self.willShowAnnounce = self.willShowAnnounce..k
                        else
                            self.willShowAnnounce = self.willShowAnnounce..";"..k
                        end
                    end
                end
            end
        end
    end

    local title = ""
    if self.m_announceType == tostring(UpdateAnnounceType.DragonTower) then
        title = getLang("164971")
    elseif self.m_announceType == tostring(UpdateAnnounceType.HeroTower) then
        title = getLang("164972")
    end
    CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("confirm"))
    self.m_titleTTF:setString(title)

    local cH = self.m_infoList:getContentSize().height
    local height = 0
    local mainNode = cc.Node:create();
    for i=1,#data do
        local cell = UpdateAnnounceCell:create(data[i])
        mainNode:addChild(cell)
        height = height + cell:getCellHeight() + 10
        MyPrint("UpdateAnnounceView:create cell height is "..tostring(height))
        cell:setPosition(cc.p(0, 0 - height + 5))
    end

    if height > cH then
        local scrollView = cc.ScrollView:create()
        if scrollView ~= nil then
            scrollView:setViewSize(self.m_infoList:getContentSize())
            scrollView:setPosition(cc.p(0,0))
            scrollView:setScale(1.0)
            scrollView:ignoreAnchorPointForPosition(true)
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
            self.m_infoList:addChild(scrollView);
            scrollView:addChild(mainNode);
            mainNode:setPosition(cc.p(0, height))
            scrollView:setContentSize(CCSize(UpdateAnnounce_Cell_Width,height))
            scrollView:setContentOffset(CCPoint(0, cH - height))
            scrollView:setTouchEnabled(true)
        end
    else
        self.m_infoList:addChild(mainNode)
        mainNode:setPosition(cc.p(0, cH))
    end

    return true
end

function UpdateAnnounceView:onClickOkBtn()
    UpdateAnnounceManager.ShowAnnounce(self.m_announceType, self.willShowAnnounce)
    self:call("closeSelf")
end

function UpdateAnnounceView:onEnter()
end

function UpdateAnnounceView:onExit()
end

function UpdateAnnounceView:onTouchBegan(x, y)
    return true
end

function UpdateAnnounceView:onTouchMoved(x, y)
end

function UpdateAnnounceView:onTouchEnded(x, y)
    if touchInside(self.m_touchNode, x, y) == false then
        MyPrint("UpdateAnnounceView:onTouchEnded touchInside m_touchNode")
        UpdateAnnounceManager.ShowAnnounce(self.m_announceType, self.willShowAnnounce)
        self:call("closeSelf")
    end
end

return UpdateAnnounceView







