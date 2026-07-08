---十大王国 王国榜
local TenKingdomsRankNode = class("TenKingdomsRankNode", cc.Node)

function TenKingdomsRankNode:ctor(size)
    self.size = size
  
end
function TenKingdomsRankNode:create(size)
    local view = TenKingdomsRankNode.new(size)
  
    if view:initNode() then return view end
end
function TenKingdomsRankNode:initNode()
   
    local params = {
        name = "ten_kingdoms_server",
        id = "35366035",
        viewSize = self.size,
    }
    --local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local CommonRankRealTimeView = Drequire("game.TenKingdoms.TenKingdomsRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self:addChild(rankView)
       
    end
    self:setContentSize(self.size)

    return true
end

return TenKingdomsRankNode