-- @Author: yanwei
-- @Date: 2022-09-02 17:12:31
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-02 17:12:31
-- 排行
local DHDragonRankView = class('DHDragonRankView', PopupBaseView)

function DHDragonRankView:create()
    local view = DHDragonRankView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TutorialBossRank.ccbi",0,nil,true,{})
    if view:initView() then
        return view
    end
end

function DHDragonRankView:initView()
    self:setTitleName(getLang("52573002"))--52573002=空罗
    self.ui.m_rankNode:removeAllChildren()
    local params = {
        name = "DunhuangDragon",
        id = "35366079",
        viewSize = self.ui.m_rankNode:getContentSize(),
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self:addChild(rankView)
    end
    return true
end

return DHDragonRankView