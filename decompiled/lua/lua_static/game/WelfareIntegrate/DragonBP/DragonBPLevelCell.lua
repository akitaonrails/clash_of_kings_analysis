
--巨龙bp 等级
local DragonBPLevelCell = class("DragonBPLevelCell",Drequire("game.activity.battlepass6.BattlePassLevelCell"))


function DragonBPLevelCell:create()
    local cell = DragonBPLevelCell.new()
    Drequire("game.WelfareIntegrate.DragonBP.DragonBPLevelCell_ui"):create(cell)
    cell.controller = require("game.WelfareIntegrate.DragonBP.DragonBPController").getInstance()
    return cell	
end


function DragonBPLevelCell:refreshCell(info, idx)
    self.super.refreshCell(self,info, idx)
    self.ui.m_nodeReward2:setVisible(false)
end

-- 点击锁
function DragonBPLevelCell:onClickBtnLock()
    if self.controller.curTag < 0 then
        local view = Drequire("game.WelfareIntegrate.DragonBP.DragonBPPayView").create()
        PopupViewController:addPopupView(view) 
    end
end

return DragonBPLevelCell