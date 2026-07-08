--[[
    HeroRecommendEquipCell
]]

local HeroRecommendEquipCell = class("HeroRecommendEquipCell",function()
    return CCTableViewCell:new()
end)

function HeroRecommendEquipCell:create(param, parentView)
    local cell = HeroRecommendEquipCell.new()
    Drequire("game.hero.NewHeroGarrison.HeroRecommendEquipCell_ui"):create(cell, param.viewSize)
    if cell:initView(param, parentView) then
        return cell
    end
end

function HeroRecommendEquipCell:initView(param, parentView)
    self.m_equipNodeArr = {
        [1] = self.ui.m_equipNode1,
        [2] = self.ui.m_equipNode2,
        [3] = self.ui.m_equipNode3,
        [4] = self.ui.m_equipNode4,
        [5] = self.ui.m_equipNode5,
        [6] = self.ui.m_equipNode6,
    }

    self.m_itemData = param.itemData

    local suitName=  CCCommonUtilsForLua:getPropByIdGroup("suit", self.m_itemData.suitId, "suit_name") 
    self.ui.m_titleLabel:setString(getLang(suitName))

    for index, equipId in ipairs(self.m_itemData) do
        if equipId then
            local node = self.m_equipNodeArr[index]
            local itemData = {}
            itemData.type = 1 --装备
            itemData.itemId = equipId
            itemData.desScale = 0
            itemData.num = 1
            LibaoCommonFunc.createItemInfoShow(itemData, node, 70, nil, nil, 1, true)
        end
    end

    return true
end

function HeroRecommendEquipCell:refreshCell(info, idx)

end

return HeroRecommendEquipCell