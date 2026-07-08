local PVETouchTipsView = class("PVETouchTipsView", function()
    return cc.Layer:create()
end)

function PVETouchTipsView:create(params)
    local view = PVETouchTipsView.new()
    Drequire("game.PVE2023.PVERole.PVETouchTipsView_ui"):create(view)
    view:initView(params)
    return view
end

function PVETouchTipsView:initView(params)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.ui.m_lblTitle:setString(getLang(params.title))
    self.ui.m_lblContent:setString(getLang(params.content))
    local size = self.ui.m_layerContent:getContentSize()

    if params.extData then
        self.ui.m_lblContent:setVisible(false)
        self.ui.m_sprBg1:setPreferredSize(cc.size(476, 230+#params.extData * 30))
        self.ui.m_pMarquee:setVisible(true)
        self.ui.m_pMarquee:setString(getLang(params.content))
        self.ui.m_layerContent:setVisible(true)

        self.ui:setTableViewDataSource("m_tableView", params.extData)
        self.ui.m_tableView:reloadData()
    end
end

function PVETouchTipsView:setOffsetX(offsetX)
    self.ui.m_sprBg2:setPositionX(offsetX)
end

return PVETouchTipsView