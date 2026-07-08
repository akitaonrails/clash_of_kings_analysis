local NewBattleReportModuleItem = Drequire("game.NewBattleReport.NewBattleReportModuleItem")
local NewBattleReportModuleNode = class("NewBattleReportModuleNode", function() return cc.Layer:create() end )

function NewBattleReportModuleNode:create(parentView)
    local view = NewBattleReportModuleNode.new()
    Drequire("game.NewBattleReport.NewBattleReportModuleNode_ui"):create(view)
    if view:initView(parentView) then
        return view
    end
end

function NewBattleReportModuleNode:initView(parentView)
    self.m_parentView = parentView
    self.m_y = 0
    return true
end

function NewBattleReportModuleNode:setData(data1, data2, effectArray)
    if not effectArray then
        effectArray = {}
    end
    local offset_y = self.ui.m_nodePos_1_1:getPositionY() - self.ui.m_nodePos_1_4:getPositionY()
    local top_y = self.ui.m_nodePos_1_1:getPositionY()
    local fun = function(currentData, currentIndex, parentNode, strPos, nodeEmpty)
        local isReset = false
        local num = 1
        for index, value in ipairs(effectArray) do
            local temp = currentData[value.type]
            if temp then
                local temp_data = {
                    key = value.type,
                    data = temp,
                    index1 = currentIndex,
                    index2 = num,
                    parentView = self.m_parentView
                }
                local node = NewBattleReportModuleItem:create(temp_data)
                parentNode:addChild(node)
                local x_index = num % 3
                if x_index == 0 then
                    x_index = 3
                end
                local x = self.ui[strPos..x_index]:getPositionX()
                local col = math.floor(num / 4)
                local y = top_y - offset_y * col
                node:setPosition(cc.p(x, y))
                num = num + 1
                self.m_y = math.min(self.m_y, y)

                nodeEmpty:setVisible(false)

                isReset = true
            end
        end
        return isReset
    end
    local isReset = fun(data1, 1, self.ui.m_nodeLeft, "m_nodePos_1_", self.ui.m_nodeEmpty1)
    local isReset2 = fun(data2, 2, self.ui.m_nodeRight, "m_nodePos_2_", self.ui.m_nodeEmpty2)

    if isReset or isReset2 then
        local height = self.ui.m_nodeRoot:getContentSize().height
        local newHeight = self:getHeight()
        if newHeight > height then
            self.m_parentView:refresh(newHeight - height)
        end
    end
end

function NewBattleReportModuleNode:getHeight()
    local height = math.abs(self.m_y) + 50
    return math.max(height, self.ui.m_nodeRoot:getContentSize().height)
end

return NewBattleReportModuleNode