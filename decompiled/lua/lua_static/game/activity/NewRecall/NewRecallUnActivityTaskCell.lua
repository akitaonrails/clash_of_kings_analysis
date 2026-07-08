-------------------------------------------- NewRecallUnActivityTaskCell Start --------------------------------------------
local NewRecallUnActivityTaskCell = class("NewRecallUnActivityTaskCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewRecallUnActivityTaskCell:create(idx)
    local ret = NewRecallUnActivityTaskCell.new()
    Drequire("game.activity.NewRecall.NewRecallUnActivityCell_ui"):create(ret)
    ret.ui.m_showLabel:setString(getLang("115306")) 
    return ret
end

-- curDay = tonumber(data.curDay),
-- todayGet = tonumber(data.todayGet),
-- dayIndex = i,
-- reward = rewards,
-- parent = self.ui.m_aListNode,
function NewRecallUnActivityTaskCell:refreshCell(info , idx)
    self.m_info = info

    self.ui.m_getButton:setVisible(false)
    if info.state == 0 then
        self.ui.m_yesSprite:setVisible(false)
        self.ui.m_showLabel:setVisible(true)
    else
        self.ui.m_yesSprite:setVisible(true)
        self.ui.m_showLabel:setVisible(false)
    end

    if info.data.quest_num ~= "" then
        self.ui.m_desLabel:setString(getLang(info.data.dialog, info.data.quest_num))
    else
        self.ui.m_desLabel:setString(getLang(info.data.dialog))
    end

    local itemTbl = string.split(info.data.item, ";")
    local numTbl = string.split(info.data.num, ";")
    local tbl = {}
    for i, itemId in pairs(itemTbl) do
        if itemId ~= "" and numTbl[i] ~= "" then
            local tmp = {type = 0, itemId = itemId, num = tonumber(numTbl[i])}
            tbl[#tbl + 1] = {
                reward = tmp,
                touchFunc = info.touchFunc,
                parent = info.parent,
            }
        end
    end
    -- dump(tbl, "tbl is: ", 10)
    self.ui:setTableViewDataSource("m_iconListTableView", tbl)

end

-------------------------------------------- NewRecallUnActivityTaskCell End --------------------------------------------

return NewRecallUnActivityTaskCell