-- @Author: yanwei
-- @Date: 2021-10-11 17:41:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-10-11 17:41:51
-- 宠物之力属性条目
local NCPetPowerCell = class('NCPetPowerCell', CCTableViewCell)
---------------NCPetPowerCell-----------------
function NCPetPowerCell:create()
    local cell = NCPetPowerCell.new()
    CCBLoadFile('NCPetPowerCell', cell)
    cell:initCell()
    return cell
end

function NCPetPowerCell:initCell()
    
end

function NCPetPowerCell:refreshCell(info, idx)
    -- refresh
    self.m_info = info
    self.m_lblName:setString(getLang(info.des))
    self.m_lblValue:setString('+'..info.showvalue)
    -- color
    local color1 = cc.c3b(179, 207, 254)
    local color2 = cc.c3b(179, 207, 254)
    if info.isNew then
        color1 = cc.c3b(0, 255, 0)
        color2 = cc.c3b(0, 255, 0)
    end
    if info.isAdd then
        color2 = cc.c3b(0, 255, 0)
    end
    self.m_lblName:setColor(color1)
    self.m_lblValue:setColor(color2)
end
return NCPetPowerCell