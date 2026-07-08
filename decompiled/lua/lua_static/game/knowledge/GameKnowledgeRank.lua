-- 答题活动排行榜
local GameKnowledgeRank = class('GameKnowledgeRank', PopupBaseView)

function GameKnowledgeRank:create()
    local view = GameKnowledgeRank.new()
    Drequire("game.knowledge.GameKnowledgeRank_ui"):create(view, 1, viewSize)
    if view:initView() then
        return view
    end
end

function GameKnowledgeRank:initView()
    self.gkCtrl = require("game.knowledge.GameKnowledgeController").getInstance()
    self.rankView = nil
    self:initRankView()
    self:createScoreRewardView()
    return true
end

function GameKnowledgeRank:createScoreRewardView()
	local data = self.gkCtrl.boxRewardData
    self.ui.m_rewardNode:removeAllChildren()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end
end

function GameKnowledgeRank:initRankView()
    -- body
    local params = {
        name = "StudyPlan",
        id = "35366038",
        viewSize = self.ui.m_nodeList:getContentSize(),
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self.ui.m_nodeList:addChild(rankView)
        self.rankView = rankView
    end
end

function GameKnowledgeRank:onEnter()
	registerScriptObserver(self, self.createScoreRewardView, "MsgGameKnowledgeCreateScoreRewardView")
end

function GameKnowledgeRank:onExit()
    unregisterScriptObserver(self, "MsgGameKnowledgeCreateScoreRewardView")	
end

return GameKnowledgeRank