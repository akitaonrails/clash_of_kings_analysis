--boss(伊欧德)来袭 排行榜

local BossAttackRankView = class("BossAttackRankView", PopupBaseView)
function BossAttackRankView:ctor()
end

function BossAttackRankView:create()
    local view = BossAttackRankView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BossAttackRankView.ccbi",0,nil,true,{})
    view:initView()
    return view
end
function BossAttackRankView:initView()
    self:setTitleName(getLang("52527221"))
    self.ui.m_rankNode:removeAllChildren()
    local params = {
        name = "EightAnniversaryBossRank",
        id = "35366065",
        viewSize = self.ui.m_rankNode:getContentSize(),
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self:addChild(rankView)
    end
end

return BossAttackRankView