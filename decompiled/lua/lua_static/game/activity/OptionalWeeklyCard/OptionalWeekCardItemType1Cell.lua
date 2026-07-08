--[[
Author: zhaibin
Date: 2021-09-06 10:43:09
LastEditTime: 2021-09-06 10:43:23
LastEditors: zhaibin
Description: 
--]]

local OptionalWeekCardItemType1Cell = class("OptionalWeekCardItemType1Cell", cc.TableViewCell)
function OptionalWeekCardItemType1Cell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalWeekCardItemType1Cell.ccbi",0,nil,true)
    self:initCell()
end

function OptionalWeekCardItemType1Cell:initCell()
    local itemprefab = Drequire("game.activity.OptionalWeeklyCard.OptionalWeekCardItemPrefab")
    self.m_itemArry = {};
    for k = 1, 3 do
        local itemNode = itemprefab.new()
        self.ui["m_item" .. k]:addChild(itemNode)
        itemNode:setPosition(0, 0)
        self.m_itemArry[k] = itemNode        
    end
end

function OptionalWeekCardItemType1Cell:refreshCell(info, idx)
    self.m_idx = idx
    for k = 1, 3 do
        self.m_itemArry[k]:setItemTypeAndIndex(1, idx * 3 + k)
    end
end

return OptionalWeekCardItemType1Cell
