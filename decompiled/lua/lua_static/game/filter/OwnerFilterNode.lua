local OwnerFilterNode = class("OwnerFilterNode",
    function()
        return cc.Layer:create()
    end
)
OwnerFilterNode.__index = OwnerFilterNode

function OwnerFilterNode:create()
    CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
    local ret = OwnerFilterNode.new()
    Drequire("game.filter.OwnerFilterNode_ui"):create(ret)
    return ret
end

function OwnerFilterNode:refreshNode(data, modelCtrl)
	self.m_data = data
    self.m_modelCtrl = modelCtrl
    self.m_all = true

    if not self.m_scrollView then
        local scrollView = cc.ScrollView:create()
        scrollView:setViewSize(self.ui.m_nodeList:getContentSize())
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        self.ui.m_nodeList:addChild(scrollView) 
        self.m_scrollView = scrollView
    end
    
    local start = 0
    local pedding = 0
    local endp = 0
    local cell = nil
    local temp_array = {}
    for i, v in ipairs(data) do
        if not v.hide then
            local column = Drequire("game.filter.OwnerFilterColumn"):create()
            self.m_scrollView:addChild(column)
            column:refreshColumn(v, modelCtrl)
            table.insert(temp_array, column)
            cell = column
        end
    end
    local max_count = math.min(3,#temp_array)
    local list_size = self.ui.m_nodeList:getContentSize()
    local size = cc.size(0, list_size.height)
    size.width = start + pedding * (max_count - 1) + cell:getContentSize().width * max_count + endp
    local content_width = start + pedding * (#temp_array - 1) + cell:getContentSize().width * #temp_array + endp
    local size_big = cc.size(size.width, size.height)
    local bg_button_size = self.ui.m_bgBtn:getPreferredSize()
    bg_button_size.width = bg_button_size.width - list_size.width + size_big.width
    self.ui.m_bgBtn:setAnchorPoint(ccp(1, 1))
    self.ui.m_bgBtn:setPreferredSize(bg_button_size)
    self.ui.m_nodeList:setAnchorPoint(ccp(1, 1))
    self.ui.m_nodeList:setContentSize(size)
    self.m_scrollView:setViewSize(size)
    self.m_scrollView:setContentSize(cc.size(content_width,size.height))
    self.ui.m_bottom:setPositionX(-size.width/2 - 30)
    self.ui.m_bottom:setPositionY(-368.0)

    for i, v in ipairs(temp_array) do
        v:setPositionX(start + (v:getContentSize().width + pedding) * (i - 1))
        v:setPositionY(list_size.height - cell:getContentSize().height)
    end

    self:setAllSelect(modelCtrl:isAll())
end

function OwnerFilterNode:onClickAll()
    self.m_all = not self.m_all
    self.m_modelCtrl:setAll(self.m_all)
    self.ui.m_gemSelectAll:setVisible(self.m_all)
end

function OwnerFilterNode:setAllSelect(isAll)
    self.m_all = isAll
    self.ui.m_gemSelectAll:setVisible(self.m_all)
end

function OwnerFilterNode:setOnClickConfirmCallback(callback)
    self.m_onClickConfirmCallback = callback
end

function OwnerFilterNode:setOnClickBgCallback(callback)
    self.m_onClickBgCallback = callback
end

function OwnerFilterNode:onClickConfirm()
    if self.m_onClickConfirmCallback then
        self.m_onClickConfirmCallback()
    end
end

function OwnerFilterNode:onClickBg()
    if self.m_onClickBgCallback then
        self.m_onClickBgCallback()
    end
end

function OwnerFilterNode:onEnter()
    registerScriptObserver(self, self.onCheckAllSelect, "FilterModel:onValueSelectChange")
    registerScriptObserver(self, self.onCheckAllSelect, "FilterModel:onModelSelectChange")
end

function OwnerFilterNode:onExit()
    unregisterScriptObserver(self, "FilterModel:onModelSelectChange")
    unregisterScriptObserver(self, "FilterModel:onValueSelectChange")
end

function OwnerFilterNode:onCheckAllSelect()
    self:setAllSelect(self.m_modelCtrl:isAll())
end

return OwnerFilterNode