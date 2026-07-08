-------------------------------------------- RoleMilitaryCapabilityCell Start --------------------------------------------
local RoleMilitaryCapabilityCell = class("RoleMilitaryCapabilityCell", function()
    return cc.Layer:create()
end)

function RoleMilitaryCapabilityCell:create(idx)
    local ret = RoleMilitaryCapabilityCell.new()
    Drequire("game.role.RoleMilitaryCapabilityCell_ui"):create(ret)
    return ret
end
function RoleMilitaryCapabilityCell:ctor()
    self.open = false

end

function RoleMilitaryCapabilityCell:refreshCell(info , idx)

    self.info =info
    self.idx =idx

    if self.info.type1 then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_arrowSp:setVisible(true)
        self.ui.m_bg1:setVisible(false)
        self.ui.m_bg2:setVisible(true)
        self.ui.m_titleLabel1:setVisible(true)
        local name =getLang(self.info.dailog)
        self.ui.m_titleLabel1:setString(name)
        self.ui.m_titleLabel2:setVisible(false)
    elseif self.info.type2 then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_arrowSp:setVisible(false)
        self.ui.m_bg1:setVisible(false)
        self.ui.m_bg2:setVisible(false)
        self.ui.m_titleLabel1:setVisible(false)
        self.ui.m_titleLabel2:setVisible(true)
        local name =getLang(self.info.dailog)
        self.ui.m_titleLabel2:setString(name)
        self.ui.m_titleLabel2:setPositionY(self.ui.m_titleLabel2:getContentSize().height+18)
    end
    

    if self.info.open ==1 then
        self.ui.m_arrowSp:setRotation(90)
    else
        self.ui.m_arrowSp:setRotation(0)
    end

end

function RoleMilitaryCapabilityCell:onEnter()
end

function RoleMilitaryCapabilityCell:onExit()
end

return RoleMilitaryCapabilityCell
-------------------------------------------- RoleMilitaryCapabilityCell End --------------------------------------------

