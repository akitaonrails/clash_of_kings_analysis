--珍宝森林  珍宝列表cell

local FestivalActHappyHitBallCellNew = class("FestivalActHappyHitBallCellNew", function()
    return CCTableViewCell:new()
end)

function FestivalActHappyHitBallCellNew:create()
   
    local cell = FestivalActHappyHitBallCellNew.new()   
    Drequire("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallCellNew_ui"):create(cell, 0)
  
    return cell
end

function FestivalActHappyHitBallCellNew:refreshCell(info, idx)
    if not info then return end
    local rewards = info.reward
    self.ui.m_iconNode:removeAllChildren()
   
    local pic =  info.pic
        
    self.ui.m_iconNode:addChild(CCLoadSprite:createSprite(pic))
    self.rewardId = info.reward
    self:getRewardBack()
   
  

end
function FestivalActHappyHitBallCellNew:getRewardBack(ref)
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
    
function FestivalActHappyHitBallCellNew:onEnter()
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end
function FestivalActHappyHitBallCellNew:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return FestivalActHappyHitBallCellNew