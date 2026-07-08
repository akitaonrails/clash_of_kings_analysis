-- @Author: yanwei
-- @Date: 2021-07-19 15:35:17
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 15:35:17
-- 宠物列表Cell
local NCPetListCell = class('NCPetListCell', cc.TableViewCell)

function NCPetListCell:create()
    local cell = NCPetListCell.new()
    CCBLoadFile('NCPetListCell', cell)
    cell:initCell()
    return cell
end

function NCPetListCell:initCell()
    -- init
    self.m_itemList = {}
    local NCPetListItem = Drequire('game.NightCity.nightPet.view.NCPetListItem')
    for i = 1, 4 do
        local item = NCPetListItem:create()
        self['m_nodeItem'..i]:addChild(item)
        self.m_itemList[#self.m_itemList+1] = item
    end
end

function NCPetListCell:refreshCell(info, idx)
    -- refresh
    local tpe = info.tpe
    self.m_nodeTitle:setVisible(tpe == 1)
    self.m_nodeItems:setVisible(tpe == 2)
    self.m_nodeEmpty:setVisible(tpe == 3)
    if tpe == 1 then
        self.m_lblTitle:setString(getLang(info.dialog))
        self.m_sprTitle:setOpacity(255)
        if info.opacity then
            self.m_sprTitle:setOpacity(info.opacity)
        end
    elseif tpe == 2 then
        -- content
        local data = info.data
        for i = 1, 4 do
            local itemData = data[i]
            self['m_nodeItem'..i]:setVisible(itemData~=nil)
            if itemData then
                self.m_itemList[i]:refreshItem(itemData, i)
            end
        end
    elseif tpe == 3 then
        self.m_lblEmpty:setString(getLang(info.dialog))
    end
end

return NCPetListCell