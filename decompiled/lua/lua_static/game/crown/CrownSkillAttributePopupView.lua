local CrownSkillAttributePopupView = class("CrownSkillAttributePopupView", 
    function()
        return PopupBaseView:create()            
    end
)

local CrownManager = require("game.crown.CrownManager")

function CrownSkillAttributePopupView:create(idx, dominionIndex)
    local ret = CrownSkillAttributePopupView.new()
    if ret:initView(idx, dominionIndex) == false then
      return nil
    end
    return ret
end

function CrownSkillAttributePopupView:initView(idx, dominionIndex)
    if (self:init(true, 0) == false) then
        return false
    end

    self:setHDPanelFlag(true)
    self.dominionIndex = dominionIndex
    self.m_idx = idx
    self.sourceList = CrownManager.crown_list
    if CrownManager.isOpenDominion() then
        self.sourceList = CrownManager.getCrownListByDominionIdx(dominionIndex)
    end
    MyPrint("CrownSkillAttributePopupView:initView", self.m_idx, "dominionIndex:", dominionIndex)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CrownSkillAttributePopupView.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        tmpCCB:setScale(2.0)
    end
    self:setContentSize(CCDirector:sharedDirector():getIFWinSize())

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.m_listNode:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_listNode:addChild(scrollView)
    self.m_scrollView = scrollView

    self.m_tabLabel1:setString(getLang("5600231"))
    self.m_tabLabel2:setString(getLang("5600232"))
    self.m_titleLabel:setString(getLang("5600234"))

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:updateView()
    
    return true
end

function CrownSkillAttributePopupView:addPropTitle(propTitle, curY)
    local title1 = cc.Label:createWithSystemFont(propTitle, "Helvetica", 20, cc.size(0,0))
    title1:setColor(cc.c3b(236, 220, 170))
    title1:setAnchorPoint(cc.p(20, 0))
    title1:setPosition(ccp(0, curY))
    self.m_scrollView:addChild(title1)
end

function CrownSkillAttributePopupView:updateView()
    -- self.m_upBtn:setTouchEnabled(true)
    local max_class = CCCommonUtilsForLua:getPropById(self.sourceList[self.m_idx].crownId, "max_class")
    local max_desc = CCCommonUtilsForLua:getPropById(max_class, "desc")
    local max_value = CCCommonUtilsForLua:getPropById(max_class, "value")
    local maxDesc = self.sourceList[self.m_idx].maxLvDesc
    local maxValues = self.sourceList[self.m_idx].maxLvValue

    local maxDesc,maxValues = CrownManager.delSameBufDesc(maxDesc,maxValues, max_desc, max_value)
    local tbl1 = string.split(maxDesc, "|")
    local tbl2 = string.split(maxValues, "|")
    local node = cc.Node:create()
    if #tbl1 ~= #tbl2 then
        return node
    end
    local tblDescValueTbl = CrownManager.sortTblAllDesValues(self.dominionIndex, tbl1, tbl2)
    if table.isNilOrEmpty(tblDescValueTbl) then
        return node
    end

    local curY = 0
    for k,v in pairs(tblDescValueTbl) do 
        local msg1 = cc.Marquee:createFull(getLang(v.desc), {x=0, y=0, width=350, height=30}, 20, 26, cc.MARQUEE_STYLE_LEFT, cc.c3b(189, 189, 189), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
        msg1:setPosition(ccp(0,  curY))
        msg1:setAnchorPoint(ccp(0, 0.5))
        local cHeight = 40 
        if tonumber(k)%2 == 0 then 
            local itembg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
            if itembg then
                itembg:setContentSize(cc.size(475, cHeight))
                itembg:setAnchorPoint(cc.p(0,0))
                itembg:setPosition(ccp(0, curY-20))
                itembg:setOpacity(60)
                node:addChild(itembg)
            end
        end
        node:addChild(msg1)

        local msg2 = cc.Label:createWithSystemFont(v.value, "Helvetica", 20, cc.size(0,0))
        msg2:setColor(cc.c3b(189, 189, 189))
        msg2:setAnchorPoint(cc.p(1, 0.5))
        msg2:setDimensions(0, 0)
        msg2:setPosition(ccp(460, curY))
        node:addChild(msg2)
        curY = curY+cHeight
    end
    node:setContentSize(cc.size(500, curY+10))

    self.m_scrollView:addChild(node)
    local nodeHeight = node:getContentSize().height

    local contentSize = self.m_listNode:getContentSize()
    self.m_scrollView:setContentSize(cc.size(contentSize.width, nodeHeight))
    local viewSize = self.m_scrollView:getViewSize()
    if nodeHeight < viewSize.height then
        self.m_scrollView:setTouchEnabled(false)
    else
        self.m_scrollView:setTouchEnabled(true)
    end
    self.m_scrollView:setContentOffset(CCPoint(0, viewSize.height - nodeHeight))

end

function CrownSkillAttributePopupView:onEnter()
    self:setTouchEnabled(true)
end

function CrownSkillAttributePopupView:onExit()
    self:setTouchEnabled(false)
end

function CrownSkillAttributePopupView:onTouchBegan(x, y)
    self.m_touchPoint = ccp(x,y)
    return true
end

function CrownSkillAttributePopupView:onTouchEnded(x, y)
end

function CrownSkillAttributePopupView:onCloseButtonClick(  )
    self:call("closeSelf")
end

return CrownSkillAttributePopupView