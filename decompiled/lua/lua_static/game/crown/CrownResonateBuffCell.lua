--[[
    CrownResonateBuffCell
    神器共鸣-Cell
]]

local Utils = Drequire('game.formationTrain.utils.Utils')

local CrownResonateBuffCell = class("CrownResonateBuffCell", cc.Layer)

function CrownResonateBuffCell:create(idx)
    local view = CrownResonateBuffCell.new()
    Drequire("game.crown.CrownResonateBuffCell_ui"):create(view, 0)
    if view and view:initView() then
        return view
    end
end

function CrownResonateBuffCell:initView()
    self.m_crownManager = require("game.crown.CrownManager")

    return true
end

function CrownResonateBuffCell:refreshCell(param, idx)
    self.ui.m_name:setString(getLang(param.name))
    self.ui.m_curValue:setString(param.curValue)
    self.ui.m_changeValue:setString(param.changeValue)
end

function CrownResonateBuffCell:onEnter()

end

function CrownResonateBuffCell:onExit()

end

return CrownResonateBuffCell