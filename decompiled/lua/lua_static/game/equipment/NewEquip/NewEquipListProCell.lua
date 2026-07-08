-- 装备套装属性条目展示

local NewEquipListProCell = class('NewEquipListProCell', CCTableViewCell)

function NewEquipListProCell:create(idx)
    local ret = NewEquipListProCell.new()
    Drequire("game.equipment.NewEquip.NewEquipListProCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function NewEquipListProCell:initView(idx )

    return true
end

function NewEquipListProCell:refreshCell(info , idx)
    self.m_info = info
    self.m_idx = idx

    --特殊装备改造 中,有的套装无任何默认继承的套装，所以显示默认的文本
    if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_advance") and info.para == nil then
        self.ui.m_effectLabel:setString(table.concat({getLang("190002"), "(", info.value,")", ":"}, ''))
        self.ui.m_effNumLabelOrange:setString(getLang(info.show))

        local color = EquipmentController:getEquipShowColor(tonumber(info.equipColor-1))
        self.ui.m_effNumLabelOrange:setColor(color)
        self.ui.m_effNumLabelGold:setVisible(false)
        return
    end

    local value = info.value -- 几件装备
    local para = info.para --作用号
    local num = info.num --作用号值
    local show = info.show --dialog
    local equipColor = info.equipColor --装备颜色

    self.ui.m_effectLabel:setString(table.concat({getLang("190002"), "(", value,")", ":"}, ''))

    self.ui.m_effNumLabelOrange:setString(getLang(show))
    para = string.split(para, '|')[1]
    local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para))
    local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para))
    local effectNum = format1 .. string.format("%.2f", tostring(tonumber(num))) .. format2
    self.ui.m_effNumLabelGold:setString(effectNum)

    local color = EquipmentController:getEquipShowColor(tonumber(equipColor-1))
    self.ui.m_effNumLabelOrange:setColor(color)
    self.ui.m_effNumLabelGold:setColor(color)
    self.ui.m_effNumLabelGold:setVisible(true)
end

return NewEquipListProCell