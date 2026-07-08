--珍宝森林  珍宝列表cell

local FestivalActHappyHitBallEndCellNew = class("FestivalActHappyHitBallEndCellNew", function()
    return CCTableViewCell:new()
end)

function FestivalActHappyHitBallEndCellNew:create()
    local cell = FestivalActHappyHitBallEndCellNew.new()   
    Drequire("game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallEndCellNew_ui"):create(cell, 0)
 
    return cell
end
function FestivalActHappyHitBallEndCellNew:ctor()
   
end
function FestivalActHappyHitBallEndCellNew:refreshCell(rewards, idx)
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
return FestivalActHappyHitBallEndCellNew