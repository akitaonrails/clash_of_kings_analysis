--[[ 
    装备宝石：精炼单元格
    @author: Awen
    @date: 2021-03-18
 ]]
local EquipmentGemInlaySuitCell = class("EquipmentGemInlaySuitCell", cc.TableViewCell)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemInlaySuitCell:create(data, index)
    local ret = EquipmentGemInlaySuitCell.new()
    Drequire("game.equipment.gem.EquipmentGemInlaySuitCell_ui"):create(ret)
    ret:initView(data, index)
    return ret
end

function EquipmentGemInlaySuitCell:initView(data, index)
   self:setData(data,index)
end

function EquipmentGemInlaySuitCell:setData(data, index)
    self.ui.m_lbNum:setString("x"..data.value)
    local map = EquipmentGemController:getGemSuitConfig()
    local info = map[data.index]
    self.ui.m_soIcon:setSpriteFrame(CCLoadSprite:call("loadResource", info.pic..".png"))
end

return EquipmentGemInlaySuitCell