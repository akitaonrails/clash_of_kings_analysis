local CrownTopView = class("CrownTopView",
    function()
        return PopupBaseView:create()
    end
)
CrownTopView.__index = CrownTopView

local CrownManager = require("game.crown.CrownManager")

function CrownTopView:create(param)
    local view = CrownTopView.new()
    Drequire("game.crown.CrownTopView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function CrownTopView:initView(param)
    dump(param, "CrownTopView:initView+++",10)
    self:setTitleName(getLang("5600002"))

    if CrownManager.isOpenDominion() then
        local subView = Drequire("game.crown.CrownTopViewCell2023"):create(nil, self.ui.m_listNode)
        self.subView = subView
        self.ui.m_listNode:addChild(subView)
    else
        self:initScrollView()
    end
        
    return true
end

function CrownTopView:initScrollView()
    local scrollView = cc.ScrollView:create()
    self.ui.m_listNode:removeAllChildren()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    local subView = Drequire("game.crown.CrownTopViewCell"):create(nil, self.ui.m_listNode)
    self.subView = subView
    scrollView:addChild(subView)
    local contentSize = subView:getContentSize()
    scrollView:setContentSize(contentSize)
    scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
    if viewSize.height >= contentSize.height then
        scrollView:setTouchEnabled(false)
    end
end


function CrownTopView:onEnter()
end

function CrownTopView:onExit()
end

return CrownTopView