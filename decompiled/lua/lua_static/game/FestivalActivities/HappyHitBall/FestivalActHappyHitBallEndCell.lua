--珍宝森林  珍宝列表cell

local FestivalActHappyHitBallEndCell = class("FestivalActHappyHitBallEndCell", function()
    return CCTableViewCell:new()
end)



local default_ccb_ui = "game.FestivalActivities.TreasureForest.FestivalActHappyHitBallEndCell_ui"

function FestivalActHappyHitBallEndCell:create()
    local cell = FestivalActHappyHitBallEndCell.new()   
    Drequire("game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallEndCell_ui"):create(cell, 0)
 
    return cell
end
function FestivalActHappyHitBallEndCell:ctor()
   
end
function FestivalActHappyHitBallEndCell:refreshCell(rewards, idx)
   if not rewards then return end
  
   local num = self.ui.m_nodeItem:getChildrenCount()
  
   for i = 1, num do
       self.ui["m_itemNode"..i]:setVisible(rewards[i] ~= nil)
       if rewards[i] then
          self.ui["m_iconNode"..i]:removeAllChildren()
          local size = self.ui["m_bg"..i]:getContentSize()
          local itemData = {itemId = rewards[i].value.itemId, type = 0,num = tonumber(rewards[i].value.rewardAdd)}
          LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_iconNode"..i], size.height, nil, self.ui["m_numLabel"..i], nil, true)
        
       end
   end
end
return FestivalActHappyHitBallEndCell