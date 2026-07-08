local OverviewTypeDefine = require("game.CommonPopup.OverviewNew.OverviewTypeDefine")


local OverviewCell = class("PreviewOverviewCellRootCell", function()
    return cc.TableViewCell:create()
end)

function OverviewCell:create()
    local cell = OverviewCell.new()
    Drequire("game.CommonPopup.OverviewNew.OverviewCell_ui"):create(cell)
    return cell
end

function OverviewCell:setData(data)
    self.data = data
    local cellHeightAll = 75 * #self.data.subList + 15
    self.ui.m_titleNode:setPosition(0, cellHeightAll)
    self.ui.m_bgNode:setContentSize(cc.size(446, cellHeightAll + 16))
    self.ui.m_title:setString(getLang(self.data.name))
    self.ui.m_iconNode:removeAllChildren()
    if self.data.icon ~= "" then
        local icon = CCLoadSprite:call("createSprite", self.data.icon..".png")
        if icon then
            self.ui.m_iconNode:addChild(icon)
        end
    end

    self:setSubList()
end

function OverviewCell:setSubList()
    local function sortByOrder(a, b)
        if a.order == b.order then
            return a.order < b.order
        else
            return a.order < b.order
        end
    end
    table.sort(self.data.subList, sortByOrder)
    local num = #self.data.subList

    self.ui.m_listNode:removeAllChildren()  
    for i, subData in ipairs(self.data.subList) do
        local cell = Drequire("game.CommonPopup.OverviewNew.OverviewSubCell"):create()
        cell:setData(subData)
        self.ui.m_listNode:addChild(cell)
        cell:setPosition(0, (num - i) * 75)
    end 
end

return OverviewCell