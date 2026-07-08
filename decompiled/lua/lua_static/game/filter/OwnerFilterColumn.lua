local OwnerFilterColumn = class("OwnerFilterColumn",
    function()
        return cc.Layer:create()
    end
)
OwnerFilterColumn.__index = OwnerFilterColumn

function OwnerFilterColumn:create()
    local ret = OwnerFilterColumn.new()
    Drequire("game.filter.OwnerFilterColumn_ui"):create(ret)
    return ret
end

function OwnerFilterColumn:refreshColumn(data, modelCtrl)
	self.m_data = data
    self.m_modelCtrl = modelCtrl
    if not self.m_scrollView then
        local scrollView = cc.ScrollView:create()
        scrollView:setViewSize(self.ui.m_nodeList:getContentSize())
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        self.ui.m_nodeList:addChild(scrollView) 
        self.m_scrollView = scrollView
    end
    local cell = nil
    local array = {}
    for i, v in ipairs(data.m_values) do
        local row = Drequire("game.filter.OwnerFilterRow"):create()
        self.m_scrollView:addChild(row)
        row:refreshRow(v, modelCtrl)
        cell = row
        table.insert(array, cell)
    end

    if data.m_showAll then
        local row = Drequire("game.filter.OwnerFilterAllSelectRow"):create()
        self.m_scrollView:addChild(row)
        row:refreshRow(self, true)
        table.insert(array, row)
        self.m_allRow = row
    end

    local start = 5
    local pedding = 15
    local endp = 5
    local cellSize = cell:getContentSize()
    local size = self.ui.m_nodeList:getContentSize()
    local height = size.height
    local total_height = start + pedding * (#array - 1) + cellSize.height * #array + endp
    if total_height < size.height then
        total_height = size.height
    else
        size.height = total_height
    end
    self.m_scrollView:setContentSize(size)
    for i,v in ipairs(array) do
        v:setPosition(ccp(0, total_height - start - cellSize.height * i - pedding * (i - 1)))
        -- v:setPosition(ccp(0, total_height - start - cellSize.height))
    end
    self.m_scrollView:setContentOffset(CCPoint(0, height - size.height))

    self.ui.m_pMarquee:setString(_lang(data.title))

    self.m_array = array
    self:setAllSelect()
end

function OwnerFilterColumn:onEnter()
    registerScriptObserver(self, self.setValueAllSelect, "FilterModelCtrl:onModelCtrlSelectChange")
    registerScriptObserver(self, self.setAllSelect, "FilterModel:onValueSelectChange")
end

function OwnerFilterColumn:onExit()
    unregisterScriptObserver(self, "FilterModelCtrl:onModelCtrlSelectChange")
    unregisterScriptObserver(self, "FilterModel:onValueSelectChange")
end

function OwnerFilterColumn:setValueAllSelect()
    for i,v in ipairs(self.m_array) do
        v:setSelect(self.m_data:isAll())
    end
    if not self.m_allRow then
        return
    end
    self.m_allRow:setSelectWithData(self.m_data:isAll())
end

function OwnerFilterColumn:onClickAll(select)
    self.m_data:setAll(select)
    self:setValueAllSelect()
end

function OwnerFilterColumn:setAllSelect()
    if not self.m_allRow then
        return
    end
    self.m_allRow:setSelectWithData(self.m_data:isAll())
end

return OwnerFilterColumn