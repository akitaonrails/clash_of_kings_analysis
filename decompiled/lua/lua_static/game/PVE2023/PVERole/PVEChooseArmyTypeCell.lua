-- PVE选兵种cell
local PVEChooseArmyTypeCell = class("PVEChooseArmyTypeCell", function()
    return cc.Layer:create()
end
)

PVEChooseArmyTypeCell.__index = PVEChooseArmyTypeCell

function PVEChooseArmyTypeCell:create(idx)
    local ret = PVEChooseArmyTypeCell.new()
    require("game.PVE2023.PVERole.PVEChooseArmyTypeCell_ui"):create(ret)
    return ret
end

function PVEChooseArmyTypeCell:refreshCell(showArmyId, curArmyId, originArmyId)
    local picSpr1 = PVEDataCtl:getArmyTagIconById(showArmyId)
    local sf1 = utils.getSafeSpriteFrame(picSpr1, "blankFrame.png")
    self.ui.m_sprArmyType:setSpriteFrame(sf1)
    
    local picSpr2 = PVEDataCtl:getArmyPicById(showArmyId)
    local sf2 = utils.getSafeSpriteFrame(picSpr2, "blankFrame.png")
    self.ui.m_sprArmy:setSpriteFrame(sf2)

    self.ui.m_picBG1:setVisible(showArmyId == curArmyId)
    self.ui.m_nodeChoosed:setVisible(showArmyId == originArmyId)
    self.ui.m_btnChoose:setEnabled(showArmyId ~= curArmyId)
    self.ui.m_sprYes:setVisible(showArmyId == curArmyId)
    self.showArmyId = showArmyId
end

function PVEChooseArmyTypeCell:onClickChoose()
    gNotifierCenter:trigger("PVEChooseArmyTypeView:chooseArmy", self.showArmyId)
end

return PVEChooseArmyTypeCell
