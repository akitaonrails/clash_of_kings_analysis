--@author: mm
--@date: 2017-01-22

--pre decl
-- local math = math
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local WorldResourceType = WorldResourceType
-- local tonumber = tonumber
-- local pairs = pairs
-- local ipairs = ipairs
-- local table = table
-- local PopupViewController = PopupViewController
-- local tostring = tostring

local WorldMineHowCell = Drequire("game.city.WorldMineHowCell")

--class
local WorldMineHowView = class("WorldMineHowView",
    function()
        return PopupBaseView:create()
    end
)

--fields
WorldMineHowView.m_data = nil --dictTable
WorldMineHowView.m_dataCount = 0
WorldMineHowView.m_titleLabel = nil
WorldMineHowView.m_beganPoint = cc.p(0, 0)
WorldMineHowView.m_tabView = nil --tableview

--functions
function WorldMineHowView:create(introDialogId) --view|void
    local view = WorldMineHowView.new()
    if view:initView(introDialogId) == false then
        return nil
    end
    return view
end

function WorldMineHowView:initView(introDialogId)
    if self:init(true) == false then
        Dprint("WorldMineHowView init error")
        return false
    end

    self:setIsHDPanel(true)

    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/WorldMineHowView_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("WorldMineHowView loadccb error")
        return false
    else
        Dprint("WorldMineHowView loadccb done")
    end

    if m_bIsPad then
        nodeccb:setScale(2.0)
    end
    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())

    self.m_titleLabel:setString(_lang("165226")) --如何获取积分
    
    local  scrollView = cc.ScrollView:create()
    local viewSize = self.m_listNode:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_listNode:addChild(scrollView)  
    local text = introDialogId and _lang(introDialogId) or ( _lang("165227").."\n\n".._lang("165228").."\n\n".._lang("165229"))

    local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 22, cc.size(viewSize.width,0))
    desLabel:setColor(cc.c3b(66, 42, 0))
    scrollView:addChild(desLabel)
    scrollView:setContentSize(desLabel:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - desLabel:getContentSize().height))
    
    registerNodeEventHandler(self)
    registerTouchHandler(self)
end

function WorldMineHowView:onEnter()
    self:setTouchEnabled(true)
end

function WorldMineHowView:onExit()
    self:setTouchEnabled(false)
end




function WorldMineHowView:onTouchBegan(x, y)
    Dprint("WorldMineHowView:onTouchBegan!")
    if isTouchInside(self.m_touchNode1, x, y) == false then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end

function WorldMineHowView:onTouchEnded(x, y)
    Dprint("WorldMineHowView:onTouchEnded!")
    if ccpDistance(ccp(x, y), self.m_touchPoint) > 10 then return end
    
    if isTouchInside(self.m_touchNode1, x, y) == false then
        self:closeSelf()
    end
end

return WorldMineHowView



