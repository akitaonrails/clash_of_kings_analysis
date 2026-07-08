--珍宝森林  珍宝列表cell

local FestivalActHappyHitBallCell = class("FestivalActHappyHitBallCell", function()
    return CCTableViewCell:new()
end)



local default_ccb_ui = "game.FestivalActivities.TreasureForest.FestivalActHappyHitBallCell_ui"

function FestivalActHappyHitBallCell:create()
   
    local cell = FestivalActHappyHitBallCell.new()   
    Drequire("game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallCell_ui"):create(cell, 0)
  
    return cell
end

function FestivalActHappyHitBallCell:refreshCell(info, idx)
    if not info then return end
    local rewards = info.reward
    self.ui.m_iconNode:removeAllChildren()
   
    local pic =  info.pic
        
    self.ui.m_iconNode:addChild(CCLoadSprite:createSprite(pic))
    self.rewardId = info.reward
    self:getRewardBack()
   
  

end
function FestivalActHappyHitBallCell:getRewardBack(ref)
	if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
	else
		
        local rewardData = arrayToLuaTable(reward)
		if next(rewardData) ~= nil then
            for i = 1, 3 do
                -- body
                local v = rewardData[i]
                self.ui["m_itemNode"..i]:setVisible(v ~= nil)
                if v then
                    self.ui["m_iconNode"..i]:removeAllChildren()
                    LibaoCommonFunc.createRewardItemInfo(v, self.ui["m_iconNode"..i], 96, nil, self.ui["m_numLabel"..i], nil, true)
                 end
            end
        end
    end
end
    
function FestivalActHappyHitBallCell:onEnter()
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end
function FestivalActHappyHitBallCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return FestivalActHappyHitBallCell