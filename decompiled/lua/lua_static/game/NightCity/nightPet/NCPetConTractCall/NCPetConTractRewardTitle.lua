--宠物召唤奖励标题cell

local NCPetConTractCallCtl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl")
local NCPetConTractRewardTitle = class("NCPetConTractRewardTitle", function()
    return CCTableViewCell:new() 
end)
function NCPetConTractRewardTitle:initCell()
  
end
function NCPetConTractRewardTitle:create()
    local view = NCPetConTractRewardTitle.new()
    Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractRewardTitle_ui"):create(view, 0)
    view:initCell()
    return view
end
function NCPetConTractRewardTitle:initCell( ... )
   
end
function NCPetConTractRewardTitle:refreshCell( info, idx )
   
    self.ui.m_activityTitle:setString(info.title)
    self.ui.m_selectSp:setVisible(info.isSelect)
    --首次解锁红点
    local ctrl = NCPetConTractCallCtl:getInstance()
    local hasFirstUnlock = ctrl.firstUnlockLookup and ctrl.firstUnlockLookup[tostring(info.itemId)] == true
    self.ui.m_redPoint:setVisible(hasFirstUnlock)
end

function  NCPetConTractRewardTitle:onEnter()
    
end
function NCPetConTractRewardTitle:onExit()
  
end

return NCPetConTractRewardTitle                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                
