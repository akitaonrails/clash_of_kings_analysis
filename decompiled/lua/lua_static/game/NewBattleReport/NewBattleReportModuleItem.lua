local NewBattleReportModuleItem = class("NewBattleReportModuleItem", function() return CCNode:create() end)

function NewBattleReportModuleItem:create(data)
    local view = NewBattleReportModuleItem.new()
    Drequire("game.NewBattleReport.NewBattleReportModuleItem_ui"):create(view)
    if view:initView(data) then
        return view
    end
end

function NewBattleReportModuleItem:initView(data)
    self.m_data = data
    local iconFrame = CCLoadSprite:call("getSF", string.format("NewBattleReport_%s.png", data.key or ""))
    if iconFrame then
        self.ui.m_spIcon:setSpriteFrame(iconFrame)
    end
    return true
end

function NewBattleReportModuleItem:onClickBtn()
    local posBtn = cc.p(self.ui.m_nodeRoot:getParent():getPosition())
    if posBtn.x < 0 then
        posBtn.x = 640 + posBtn.x
    end
    local posBtn2 = cc.p(self.ui.m_nodeRoot:getPosition())
	local nodePos = self.ui.m_nodeRoot:getParent():convertToWorldSpace(posBtn2)
    nodePos.y = nodePos.y - 55
    self.m_data.parentView:showModuleEffect(self.m_data.key, self.m_data.index1, self.m_data.index2, posBtn, nodePos)
end

return NewBattleReportModuleItem