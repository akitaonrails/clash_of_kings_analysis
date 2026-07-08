--东大路 排行榜界面
local EastRoadRankNode = class("EastRoadRankNode", cc.Node)

function EastRoadRankNode:create(size,data)
    local view = EastRoadRankNode.new(data)
    Drequire("game.EastRoad.EastRoadRankNode_ui"):create(view, 0,size)
    if view:initView() then return view end
end

function EastRoadRankNode:ctor(data)
    self.data = data
end

function EastRoadRankNode:initView()
    -- 创建皮肤
    local skinId =   self.data.skinId
    self.aniName = CCCommonUtilsForLua:call("getPropByIdGroup", "donate_server_process_rank", skinId, "res_ani")
    
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(self:createSkinNode())
    
    --创建排行榜
    local params = {
        name = self.data.key,
        id = self.data.id,
        viewSize = self.ui.m_listNode:getContentSize(),
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    --local CommonRankRealTimeView = Drequire("game.TenKingdoms.TenKingdomsRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self.ui.m_listNode:addChild(rankView)
       
    end
    self.ui.m_descLabel:setString(getLang(self.data.desc))
  
    return true
end


function EastRoadRankNode:createSkinNode()
    local faceName = self.aniName
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(faceName)
    avatarShow:setScale(0.6)
    return avatarShow
end
function EastRoadRankNode:onClickPage(pSender, event)
   
end

return EastRoadRankNode
