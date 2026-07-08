-- 新海域阵营tableview
local SeaWarChooseTeamTable = class("SeaWarChooseTeamTable", function()
    return cc.Layer:create()
end)

function SeaWarChooseTeamTable:create(params)
    local view = SeaWarChooseTeamTable.new()
    Drequire("game.seaWar.team.SeaWarChooseTeamTable_ui"):create(view)
    view:initView(params)
    return view
end

function SeaWarChooseTeamTable:initView(params)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    local ownUnionId = params.unionId
    local data = {}
    for k=1, 7 do
        local tmp = {
            unionId = "fk_u_" .. k,
            muid = params.muid,
        }
        if ownUnionId ~= tmp.unionId then
            table.insert(data, tmp)
        end
    end
    for k, v in ipairs(data) do
        v.config = self.swCtrl.camConfig[k]
    end

	self.ui:setTableViewDataSource("m_tableView", data)
end

return SeaWarChooseTeamTable