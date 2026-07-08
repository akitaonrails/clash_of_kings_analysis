
--世界杯bp 等级
local S4BPLevelCell = class("S4BPLevelCell",Drequire("game.activity.battlepass6.BattlePassLevelCell"))


function S4BPLevelCell:create()
    local cell = S4BPLevelCell.new()
    Drequire("game.WelfareIntegrate.DragonBP.DragonBPLevelCell_ui"):create(cell)
    cell.controller = require("game.dragonWorldCup.S4.BattlePass.S4BPController").getInstance()
    return cell	
end

function S4BPLevelCell:refreshCell(info, idx)
    if info.rewards and #info.rewards==3 then
        info.rewards[3] = clone(info.rewards[2])
    end
    self.super.refreshCell(self,info, idx)
    self.ui.m_nodeReward2:setVisible(false)
    self.ui.m_btnLock3:setVisible(not self.controller.isVipUnlock)
    local showBuy = self.ui.m_btnLock3:isVisible() 
                    and (self.ui.m_nodeGet1:isVisible() 
                    or self.ui.m_nodeHasGet1:isVisible())
    self.ui.m_nodeLockSpec3:setVisible(showBuy)
    self.ui.m_btnLock3:setVisible(false)
end

-- 点击锁
function S4BPLevelCell:onClickBtnLock()
    if self.controller.curTag < 0 then
        local view = Drequire("game.dragonWorldCup.S4.BattlePass.S4BPPayView").create()
        PopupViewController:addPopupView(view) 
    end
end

-- 点击领取
function S4BPLevelCell:onClickBtnGet(pSender, event)
    if self.controller.curTag < 0 then
        local type = pSender:getTag()
        pSender:setEnabled(false)
        if type == 2 then
            type = 1
        end
        self.controller:reqGetLevelReward(1, self.v_level, type)
    end
end

return S4BPLevelCell