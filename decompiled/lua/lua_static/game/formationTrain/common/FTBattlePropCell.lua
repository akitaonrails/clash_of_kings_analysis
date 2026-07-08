-- @Author: haoyanwei
-- @Date:   2020-02-17 15:48:15
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-12 11:57:56
-- 选择出征界面属性cell
local FTBattlePropCell = class("FTBattlePropCell",function ( )
    return CCTableViewCell:new()
end)

function FTBattlePropCell:create()
    local cell = FTBattlePropCell.new()
    Drequire("game.formationTrain.common.FTBattlePropCell_ui"):create(cell)
    if cell:init() then
        return cell
    end
end

function FTBattlePropCell:init()
    self.ui.m_btn:setVisible(false)
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
    return true
end

function FTBattlePropCell:refreshCell(info, idx)
	local cfg = info.effectConfig
	local dialog = cfg.dialog
	self.ui.m_name:setString(getLang(dialog))
	local strValue = self.control:getValueByValueType(info.total, cfg.valuetype)
	self.ui.m_value:setString(strValue)
end

return FTBattlePropCell