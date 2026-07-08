HolyLandFactionKingdomNode = class("HolyLandFactionKingdomNode", cc.Node)

function HolyLandFactionKingdomNode:create()
    local node = HolyLandFactionKingdomNode.new()
    Drequire("game.holyland.ui.HolyLandFactionKingdomNode_ui"):create(node, 0)
    return node
end

function HolyLandFactionKingdomNode:setData(data)
    self.ui.m_pKingdomName:setString(data.name)
    self.ui.m_pKingdomPoint:setString(CC_CMDITOA(data.power))
    self.ui.m_pKingdomIcon:setSpriteFrame(data.pic..".png")

    if data.uid == PlayerInfoController:getUid() then
        self.ui.m_pKingdomName:setColor(cc.c3b(0x2b, 0xef, 0x0a))
    end
end

return HolyLandFactionKingdomNode