local VoidBattlefieldTaskRewardCell = class("VoidBattlefieldTaskRewardCell", function()
    return cc.Layer:create()
end)


local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

VoidBattlefieldTaskRewardCell.__index = VoidBattlefieldTaskRewardCell
function VoidBattlefieldTaskRewardCell:create(idx)
    local ret = VoidBattlefieldTaskRewardCell.new()
    require("game.VoidBattlefield.VoidBattlefieldTaskRewardCell_ui"):create(ret)
    return ret
end

function VoidBattlefieldTaskRewardCell:refreshCell(info , idx)
    self.m_info = info
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_infoTTF:setString("")
	self.ui.m_numTTF:setString("")
	LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 57, self.ui.m_infoTTF, self.ui.m_numTTF)
end

function VoidBattlefieldTaskRewardCell:onEnterFrame()

end

function VoidBattlefieldTaskRewardCell:onEnter()
    
end

function VoidBattlefieldTaskRewardCell:onExit()
    
end

return VoidBattlefieldTaskRewardCell