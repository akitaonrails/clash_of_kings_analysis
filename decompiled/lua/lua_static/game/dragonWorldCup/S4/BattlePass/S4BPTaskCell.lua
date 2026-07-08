---世界杯任务cell
local DragonBPTaskCell = class("BattlePassTaskCell", Drequire("game.activity.battlepass6.BattlePassTaskCell"))

function DragonBPTaskCell:create()
	local cell = DragonBPTaskCell.new()
    Drequire("game.activity.battlepass6.BattlePassTaskCell_ui"):create(cell)
    cell.controller = require("game.dragonWorldCup.S4.BattlePass.S4BPController").getInstance()
    return cell	
end

function DragonBPTaskCell:refreshCell(info, idx)
    self.super.refreshCell(self,info,idx)
    self.ui.m_btnGo:setVisible(info.process < info.target and self.jump_type ~= "" and self.jumpTarget ~= "")
end

-- 点击领取
function DragonBPTaskCell:onClickBtnGet()
    self.controller:reqGetTaskReward(2, self.taskId)
end


return DragonBPTaskCell