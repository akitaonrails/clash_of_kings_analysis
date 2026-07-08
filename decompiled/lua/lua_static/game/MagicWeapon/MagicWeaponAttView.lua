local MagicWeaponAttView = class("MagicWeaponAttView", function()
    return PopupBaseView:create()
end)

local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()

local ROW_HEIGHT = 40
local EDGE_PADDING = 8

function MagicWeaponAttView:create()
    local view = MagicWeaponAttView.new()
    Drequire("game.MagicWeapon.MagicWeaponAttView_ui"):create(view, 1)
    view:initView()
    return view
end

function MagicWeaponAttView:initView()
    self.m_tab = 1
    self.m_tabDataList1 = MagicWeaponController:getAllWeaponAttList()
    self.m_tabDataList2 = MagicWeaponController:getAllRuneAttList()

    self:initScrollView()
    self:refreshTabState()
    self:refreshList()
end

function MagicWeaponAttView:refreshTabState()
    self.ui.m_btnLeft:setEnabled(self.m_tab ~= 1)
    self.ui.m_btnRight:setEnabled(self.m_tab ~= 2)
end

function MagicWeaponAttView:getCurrentListData()
    if self.m_tab == 1 then
        return self.m_tabDataList1 
    end
    return self.m_tabDataList2
end

function MagicWeaponAttView:initScrollView()
    self.m_scrollView = cc.ScrollView:create()
    self.m_listViewSize = self.ui.m_attList:getContentSize()
    self.m_scrollView:setViewSize(self.m_listViewSize)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_attList:addChild(self.m_scrollView)
end

function MagicWeaponAttView:refreshList()
    self.m_scrollView:getContainer():removeAllChildren()

    local listData = self:getCurrentListData()
    local viewSize = self.ui.m_attList:getContentSize()

    local cellHeight = 40
    local height = #listData * cellHeight
    local viewSize = self.ui.m_attList:getContentSize()
    if height < viewSize.height then
        height = viewSize.height
    end

    for i, data in ipairs(listData) do
        local cell = Drequire("game.MagicWeapon.MagicWeaponLabelNode"):create()
        cell:setData(1, data)
        cell:setPosition(cc.p(0, height - (i - 1) * 40 - 40))
        cell:setShowBg(i)
        self.m_scrollView:addChild(cell)
    end

    self.m_scrollView:setContentSize(cc.size(viewSize.width, height))
    self.m_scrollView:setTouchEnabled(height > viewSize.height)
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
end

function MagicWeaponAttView:onClickClose()
    self:closeSelf()
end

function MagicWeaponAttView:onLeftClick()
    if self.m_tab == 1 then
        return
    end

    self.m_tab = 1
    self:refreshTabState()
    self:refreshList()
end

function MagicWeaponAttView:onRightClick()
    if self.m_tab == 2 then
        return
    end

    self.m_tab = 2
    self:refreshTabState()
    self:refreshList()
end

return MagicWeaponAttView
