local MagicWeaponBookView = class("MagicWeaponBookView", function()
    return PopupBaseView:create()
end)

function MagicWeaponBookView:create()
    local view = MagicWeaponBookView.new()
    Drequire("game.MagicWeapon.MagicWeaponBookView_ui"):create(view, 1)
    view:initView()
    return view
end

function MagicWeaponBookView:initView()
    --self:initScrollView()
    self:refreshList()
    registerTouchHandler(self)
end

function MagicWeaponBookView:initScrollView()
    self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(self.ui.m_cellList:getContentSize())
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_cellList:addChild(self.m_scrollView)
end

function MagicWeaponBookView:refreshList()
    local xmlData = luaXmlController:getGroupByKey("luaxml_magic_weapon_illustrated")
    local cloneData = luaXmlController:getCloneLuaXml(xmlData)

    local arr = {}
    for _, data in pairs(cloneData) do
        if data.show == "1" then
            data.parent = self
            table.insert(arr, data)
        end
    end

    table.sort(arr, function(a, b)
        return tonumber(a.order) < tonumber(b.order)
    end
    )

    self.ui:setTableViewDataSource("m_tableView", arr)

    -- local cellHeight = 320
    -- local height = #arr * cellHeight
    -- local viewSize = self.ui.m_cellList:getContentSize()
    -- if height < viewSize.height then
    --     height = viewSize.height
    -- end

    -- self.m_scrollView:setContentSize(cc.size(viewSize.width, height))

    -- for i, data in ipairs(arr) do
    --     local cell = Drequire("game.MagicWeapon.MagicWeaponBookListCell"):create(data, self)
    --     cell:setPosition(cc.p(0, height - (i - 1) * cellHeight - 305))
    --     self.m_scrollView:addChild(cell)
    -- end

    -- self.m_scrollView:setTouchEnabled(height > viewSize.height)
    -- self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
end

function MagicWeaponBookView:refreshTips(data, worldPos)
    if not self.m_tipsNode then
        self.m_tipsNode = Drequire("game.MagicWeapon.MagicWeaponBookTipsNode"):create()
        self.ui.m_node:addChild(self.m_tipsNode)
    end
    self.m_tipsNode:setData(data)
    self.m_tipsNode:setVisible(true)

    local pos = self.ui.m_node:convertToNodeSpace(worldPos)
    local arrow = self.m_tipsNode:getArrow()

    local height = cc.Director:getInstance():getIFWinSize().height
    if worldPos.y > height / 2 then
        self.m_tipsNode:setPositionY(pos.y - 185 - 60) -- 185是tips的一半高度 60是cell的一半高度
        arrow:setRotation(180)
        arrow:setPositionY(188)
    else
        self.m_tipsNode:setPositionY(pos.y + 185 + 60)
        arrow:setRotation(0)
        arrow:setPositionY(-188)
    end

    arrow:setPositionX(pos.x)
end

function MagicWeaponBookView:onClickClose()
    self:closeSelf()
end

function MagicWeaponBookView:onTouchBegan()
    return true
end

function MagicWeaponBookView:onTouchEnded()
    if self.m_tipsNode then
        self.m_tipsNode:setVisible(false)
    end
end

return MagicWeaponBookView
