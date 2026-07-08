---十大王国领主榜

local TenKingdomsLordRankNode = class("TenKingdomsLordRankNode", cc.Node)

function TenKingdomsLordRankNode:ctor(size)
   
   
    self.size = size
    self.curTag = 1
    self.layers = {}
end

function TenKingdomsLordRankNode:create(size)
    local view = TenKingdomsLordRankNode.new(size)
    Drequire("game.TenKingdoms.TenKingdomsLordRankNode_ui"):create(view, 0, size)
    view:initView()
    return view
end

function TenKingdomsLordRankNode:onClickBtn(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:initView()
        
    end
end
function TenKingdomsLordRankNode:initView()
    self.ui.m_rankNode:removeAllChildren()
    local size = self.ui.m_rankNode:getContentSize()
    local ids =  {"35366034","35366033"}
     local view  = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
        ids[self.curTag], "ten_kingdoms", size
      )    
      self.ui.m_rankNode:addChild(view)
    for i = 1, 2 do
         self.ui["m_btn"..i]:setEnabled(i ~= self.curTag)
     end
end

return TenKingdomsLordRankNode