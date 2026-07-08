
local SuperCampRewardCell = class("SuperCampRewardCell",
function()
    return cc.Layer:create()
end)

function SuperCampRewardCell:create()
    local view = SuperCampRewardCell.new()
    Drequire("game.CivFortress.Barrack.SuperCampRewardCell_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function SuperCampRewardCell:initView()

    return true
end

function SuperCampRewardCell:refreshCell(data, idx)
    self.ui.m_tagLabel1:setString(data.title)
    self.ui:setTableViewDataSource("m_listTableView1", data.rwdData)
end

return SuperCampRewardCell