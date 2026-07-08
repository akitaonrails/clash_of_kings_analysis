--珍宝森林  珍宝列表cell

local FestivalActivitiesDiceNodeNewCell = class("FestivalActivitiesDiceNodeNewCell", function()
    return CCTableViewCell:new()
end)



local default_ccb_ui = "game.FestivalActivities.TreasureForest.FestivalActivitiesDiceNodeNewCell_ui"

function FestivalActivitiesDiceNodeNewCell:create()
    local cell = FestivalActivitiesDiceNodeNewCell.new()   
    Drequire(default_ccb_ui):create(cell, 0)  
   
    return cell
end
function FestivalActivitiesDiceNodeNewCell:ctor()
    self.controller = require("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceControllerNew").getInstance()
end
function FestivalActivitiesDiceNodeNewCell:refreshCell(indexs, idx)
    --if not info then return end
  
   local info = self.controller:getData(self.controller.actId)
   if not info then
      return
   end
  
   for i=1,5 do
    local index = indexs[i] or ""
    local reward = info.rewards[index]
   
    self.ui["m_itemNode"..i]:setVisible(reward ~= nil)
        if reward then
            self.ui["m_iconNode"..i]:removeAllChildren()
            self.ui["m_sprGet"..i]:setVisible(reward.status == "1")
            local rwdData = GlobalData:call("getCachedRewardData",reward.rewardId)
            rwdData = arrayToLuaTable(rwdData)  
           
            if rwdData and #rwdData > 0 then
                local item = {itemId = rwdData[1].value.id,num = rwdData[1].value.num,type = 0 }
                LibaoCommonFunc.createItemInfoShow(item, self.ui["m_iconNode"..i], 80, nil, nil, nil, true) 
                self.ui["m_numLabel"..i]:setString(item.num)
                
            end
        end
    end
end
return FestivalActivitiesDiceNodeNewCell