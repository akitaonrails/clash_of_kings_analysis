-- @Author: yanwei
-- @Date: 2022-07-25 14:39:30
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-25 14:39:30
-- 新手boss 排行
local TutorialBossRank = class('TutorialBossRank', PopupBaseView)

function TutorialBossRank:create(control)
    local view = TutorialBossRank.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TutorialBossRank.ccbi",0,nil,true,{})
    if view:initView(control) then
        return view
    end
end

function TutorialBossRank:initView(control)
    self.control = control or TutorialBossController:getInstance()
    self:setTitleName(getLang("52575394"))
    self.ui.m_rankNode:removeAllChildren()
    local params = {
        name = self.control:getInnerCfgByKey('rank_name'),
        id = self.control:getInnerCfgByKey('rank_id'),
        viewSize = self.ui.m_rankNode:getContentSize(),
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self:addChild(rankView)
    end
    return true
end

return TutorialBossRank