--宠物召唤奖励cell


local NCPetConTractRewardCell = class("NCPetConTractRewardCell", function()
    return CCTableViewCell:new() 
end)
function NCPetConTractRewardCell:initCell()
   
end
function NCPetConTractRewardCell:create()
    local view = NCPetConTractRewardCell.new()
    Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractRewardCell_ui"):create(view, 0)
    view:initCell()
    return view
end
function NCPetConTractRewardCell:initCell( ... )
   
end
function NCPetConTractRewardCell:refreshCell( info, idx )
   
     self.ui.m_lbRate:setString(info.rate.."%")
     self.ui.m_lbTitle:setString(getLang(info.name))
    
     local color = string.split(info.color,",")
     self.ui.m_lbTitle:setColor(ccc3(unpack(color)))
    self.ui:setTableViewDataSource("m_tbReward",info.rewards)
end


function  NCPetConTractRewardCell:onEnter()
   
end
function NCPetConTractRewardCell:onExit()
   
end

return NCPetConTractRewardCell                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                
