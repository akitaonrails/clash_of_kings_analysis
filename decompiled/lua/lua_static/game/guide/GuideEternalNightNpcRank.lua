-- 永夜城引导龙击杀排行榜
local GuideEternalNightNpcRank = class('GuideEternalNightNpcRank', PopupBaseView)

function GuideEternalNightNpcRank:create()
    local view = GuideEternalNightNpcRank.new()
    Drequire("game.guide.GuideEternalNightNpcRank_ui"):create(view, 1, viewSize)
    if view:initView() then
        return view
    end
end

function GuideEternalNightNpcRank:initView()
    self.rankView = nil
    self:initRankView()
    return true
end

function GuideEternalNightNpcRank:initRankView()
    local params = {
        name = "annua_rank",
        id = "35366047",
        viewSize = self.ui.m_nodeList:getContentSize(),
    }
    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(params.id,params.name,params.viewSize)
    
    if rankView then
        self.ui.m_nodeList:addChild(rankView)
        self.rankView = rankView
    end
end

function GuideEternalNightNpcRank:onEnter()
	registerScriptObserver(self, self.createScoreRewardView, "MsgGameKnowledgeCreateScoreRewardView")
end

function GuideEternalNightNpcRank:onExit()
    unregisterScriptObserver(self, "MsgGameKnowledgeCreateScoreRewardView")	
end

return GuideEternalNightNpcRank