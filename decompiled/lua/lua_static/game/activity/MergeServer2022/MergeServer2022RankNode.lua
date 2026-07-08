--合服活动2022 排行榜
local MergeServer2022RankNode = class("MergeServer2022RankNode", cc.Node)

function MergeServer2022RankNode:ctor(size)
    self.size = size
  
end
function MergeServer2022RankNode:create(size)
    local view = MergeServer2022RankNode.new(size)
  
    if view:initNode() then return view end
end
function MergeServer2022RankNode:initNode()
   
    local params = {
        name = "CombinedServiceBPRank",
        id = "35366070",
        viewSize = self.size,
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
   
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self:addChild(rankView)
       
    end
    self:setContentSize(self.size)

    return true
end

return MergeServer2022RankNode