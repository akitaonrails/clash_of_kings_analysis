--世界杯排名奖励页签
local DwcRankRewardNode = class("DwcRankRewardNode", Drequire("game.dragonBattle.PlayOffRankRewardNode"))

function DwcRankRewardNode:getData()
    self.sourceData = {}
    self.rewards = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wag_re_rank")
    for k,v in pairs(xmlData) do
        table.insert(self.sourceData, #self.sourceData+1, v)
    end
    table.sort(self.sourceData, function(a,b) 
        return atoi(a.rank) < atoi(b.rank)
    end)
    for k, v in ipairs(self.sourceData) do
        table.insert(self.rewards, #self.rewards+1, v.reward)
    end
    self:refreshRoundNode()
end

function DwcRankRewardNode:getSingleRoundData()
    self.showData = {}
    local rewardData = {}

    local function doRefresh()
        for k=1, #self.sourceData do
            local v1 = self.sourceData[k]
            local v2 = rewardData[k]
            table.insert(self.showData, { title2 = getLang(v1.name), open = self.showTitle == getLang(v1.name) })
            if self.showTitle == getLang(v1.name) then
                for _, reward in ipairs(v2.rwdData or {}) do
                    table.insert(self.showData, reward)
                end
            end

        end
        self.m_tabView:reloadData()
	end
    
	XEvtTimer:getMultiReward(self.rewards, function()
        for k, v in ipairs(self.sourceData or {}) do
        	XEvtTimer:getRewardById(self.rewards[k], function(rwdData)
                local perRwd = {
                    rank = v.rank,
                    rwdData = rwdData,
                }
                table.insert(rewardData, perRwd)

                if #self.sourceData == #rewardData then 
                    table.sort(rewardData, function(a,b) 
                        return atoi(a.rank) < atoi(b.rank)
                    end)
                    doRefresh()
                end
        	end)
        end
	end)
end

function DwcRankRewardNode:onEnter()
    
end

function DwcRankRewardNode:onExit()
    
end

return DwcRankRewardNode