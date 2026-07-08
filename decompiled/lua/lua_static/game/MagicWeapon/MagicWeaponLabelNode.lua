local MagicWeaponLabelNode = class("MagicWeaponLabelNode", function()
    return cc.Node:create()
end)

function MagicWeaponLabelNode:create()
    local view = MagicWeaponLabelNode.new()
    Drequire("game.MagicWeapon.MagicWeaponLabelNode_ui"):create(view)
    return view
end

function MagicWeaponLabelNode:setData(type, data, nextData)
    if type == 1 then
        self.ui.m_node2:setVisible(false)
        self.ui.m_attName:setString(getLang(data.attDes))
        self.ui.m_attNum:setString(self:getValueStr(data.value, data.type, data.sign))
    elseif type == 2 then
        self.ui.m_node1:setVisible(false)
        self.ui.m_attName2:setString(getLang(data.attDes))
        self.ui.m_att1:setString(self:getValueStr(data.value, data.type, data.sign))
        if nextData == nil then
            self.ui.m_arrow:setVisible(false)
            self.ui.m_att2:setString("")
        else
            self.ui.m_att2:setString(self:getValueStr(nextData.value + data.value, data.type, data.sign))
        end
    end
end

function MagicWeaponLabelNode:setType1FontSize(size)
    self.ui.m_attName:setSystemFontSize(size)
    self.ui.m_att1:setSystemFontSize(size)
end

function MagicWeaponLabelNode:getValueStr(value, type, sign)
    local prefix = sign == "1" and "-" or "+"
    if type == "0" then
        return prefix .. tostring(value) .. "%"
    end
    return prefix .. tostring(value)
end

function MagicWeaponLabelNode:setShowBg(index)
    self.ui.m_bg:setVisible(index % 2 == 0)
end

return MagicWeaponLabelNode
