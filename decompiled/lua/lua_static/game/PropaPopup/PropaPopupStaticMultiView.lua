
local superClass = Drequire("game.PropaPopup.PropaPopupStaticView")
local PropaPopupStaticMultiView = class("PropaPopupStaticMultiView", superClass)

local picWidth = 350
local picHeight = 300

function PropaPopupStaticMultiView:create(data)
    local view = PropaPopupStaticMultiView.new(data)
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:call("loadDynamicResourceByName", "MultiActPopUp_face")
    view.initView = self.initView
    view.confirmPopup = self.confirmPopup
    Drequire("game.PropaPopup.PropaPopupStaticMultiView_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function PropaPopupStaticMultiView:initView(data)
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("propa_crown.png")
    if not frame then 
        Dprint("PropaPopupStaticMultiView no propa_crown")
        return false 
    end
    
    -- local sf = CCLoadSprite:call("getSF", "mul_tan_0012.png")
    for k,v in ipairs(data) do
        CCLoadSprite:call("loadDynamicResourceByName", string.format("%s_face", v.id))

        if(v.isShowed == nil) then v.isShowed = false end
    end

    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2.0)
    end

    local mainTitleInfo = table.find(data,function ( cur )
        return not not cur.mainTitle
    end)

    if mainTitleInfo then
        self.ui.m_titleLabel:setString(getLang(mainTitleInfo.mainTitle))
    end

    self.ui:setTableViewDataSource("m_contentTable", data)
    -- if self.data.title then
    --     self.ui.m_titleLabel:setString(getLang(self.data.title))
    -- end

    -- if self.data.btnTitle then
    --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang(self.data.btnTitle))
    -- end

    -- if self.data.btnTitle and self.data.btnTitle ~= "" then
    --     self.ui.m_gotoBtn:setVisible(true)
    -- else
    --     self.ui.m_gotoBtn:setVisible(false)
    -- end

    -- if self.data.pic then
    --     local pic = CCLoadSprite:createSprite(self.data.pic .. ".png")
    --     pic:setPosition(picWidth / 2, picHeight / 2)
    --     local clipNode = CCClipNode:call("create", picWidth, picHeight)
    --     clipNode:setAnchorPoint(ccp(0.5, 0.5))
    --     clipNode:addChild(pic)
    --     self.ui.m_picNode:addChild(clipNode)
    -- end

    -- if self.data.content then
    --     local scrollView = cc.ScrollView:create()
    --     local viewSize = self.ui.m_dialogNode:getContentSize()
    --     scrollView:setViewSize(viewSize)
    --     scrollView:setPosition(cc.p(0,0))
    --     scrollView:setScale(1.0)
    --     scrollView:ignoreAnchorPointForPosition(true)
    --     scrollView:setDirection(1)
    --     scrollView:setClippingToBounds(true)
    --     scrollView:setBounceable(true)

    --     self.ui.m_dialogNode:addChild(scrollView)

    --     local msgLabel = cc.Label:createWithSystemFont(getLang(self.data.content), "Helvetica", 20, cc.size(viewSize.width, 0)) 
    --     msgLabel:setColor(cc.c3b(236, 220, 170))
    --     msgLabel:setAnchorPoint(cc.p(0, 0))
    --     msgLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    --     msgLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    --     scrollView:addChild(msgLabel)
    --     local msgHeight = msgLabel:getContentSize().height
    --     if msgHeight <= viewSize.height then
    --         scrollView:setTouchEnabled(false)
    --     end
    --     scrollView:setContentSize(CCSize(viewSize.width, msgHeight))
    --     scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
    -- end

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    
    -- LogController:postEventLog("PropaShowLog", {id = self.data.id})

    self:adaptData(data)
    return true
end

function PropaPopupStaticMultiView:getAdapatParam( dataLen )
    local isIpad = CCCommonUtilsForLua:isIosAndroidPad()
    if dataLen > 3 then
        return isIpad and {0.7,180,-100} or {1,0,0}
    elseif dataLen == 3 then
        return isIpad and {0.7,180,-100} or {0.85,97,-30}
    elseif dataLen == 2 then
        return {0.58,260,-130}
    else
        return {0.33,410,-160}
    end
end

function PropaPopupStaticMultiView:adaptData( data )
    local dataLen = #data
    local params = self:getAdapatParam(dataLen)
    self:_adaptData(unpack(params))
end

function PropaPopupStaticMultiView:_adaptData( sc1,tableViewOffY,ry )
    -- local isIpad = CCCommonUtilsForLua:isIosAndroidPad()
    -- if isIpad then
        -- bg scale
        local bgs = {self.ui.m_bgpic1,self.ui.m_bgpic2}
        for _,v in ipairs(bgs) do
            v:setScaleY(sc1)
        end


        -- tableview size
        -- local tableViewOffY = 180
        local tv = self.ui.m_contentTable
        local ts = tv:getViewSize()
        dump(ts,"adaptPad.,,,")
        tv:setViewSize(cc.size(ts.width,ts.height - tableViewOffY))
        tv:reloadData()
        self.ui.m_tableNode:setPositionY(self.ui.m_tableNode:getPositionY() + tableViewOffY)

        --root node
        -- local ry = -100
        self.ui.m_rootNode:setPositionY(self.ui.m_rootNode:getPositionY() + ry)
        self.ui.m_bgnode_bottom:setPositionY(self.ui.m_bgnode_bottom:getPositionY() + tableViewOffY)
        
        -- touch node size
        tv = self.ui.m_touchNode
        ts = tv:getContentSize()
        tv:setContentSize(cc.size(ts.width,ts.height - tableViewOffY))
    -- end
end

function PropaPopupStaticMultiView:confirmPopup()
    local r = {}
    for _,v in ipairs(self.data) do
        table.insert(r,v.id)
    end

    if not table.isNilOrEmpty(r) then
        require("game.PropaPopup.PropaPopupController").getInstance():confirmPopup(table.concat(r,';'))
    end
    CCSafeNotificationCenter:postNotification("PropaPopupController:close")
end

function PropaPopupStaticMultiView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

return PropaPopupStaticMultiView
