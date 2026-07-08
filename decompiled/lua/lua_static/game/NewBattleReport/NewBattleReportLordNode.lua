local NewBattleReportEquipment = Drequire("game.NewBattleReport.NewBattleReportEquipment")
local NewBattleReportLordNode = class("NewBattleReportLordNode", function() return cc.Layer:create() end )

function NewBattleReportLordNode:create(parentView)
    local view = NewBattleReportLordNode.new()
    Drequire("game.NewBattleReport.NewBattleReportLordNode_ui"):create(view)
    if view:initView(parentView) then
        return view
    end
end

function NewBattleReportLordNode:initView(parentView)
    self.m_parentView = parentView
    return true
end

function NewBattleReportLordNode:setEquipList(equipList, index)
    for i=1,7 do
        local v = equipList[i]
        local nodePos = self.ui['m_nodePos_'..index..'_'..i]
        local node = nil
        if v then
            node = NewBattleReportEquipment:create(v, function(equipData)
                local pos = nodePos:getParent():convertToWorldSpace(cc.p(nodePos:getPosition()))
                self.m_parentView:showEquipEffect("Lord", equipData, pos, index, i%3)
            end)
        else
            node = NewBattleReportEquipment:create(v)
        end
        nodePos:addChild(node)
    end
end

function NewBattleReportLordNode:getHeight()
    return self.ui.m_nodeRoot:getContentSize().height
end

return NewBattleReportLordNode