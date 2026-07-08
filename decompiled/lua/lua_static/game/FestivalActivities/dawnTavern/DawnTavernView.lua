-- 酒馆建筑入口活动
local BaseView = Drequire('game.FestivalActivities.FestivalActDawnTavernNode')
local DawnTavernView = class('DawnTavernView', PopupBaseView, BaseView)

function DawnTavernView:create(actId)
    local ccb_ui = 'game.FestivalActivities.dawnTavern.DawnTavernView_ui'
	local view = DawnTavernView.new(actId, ccb_ui)
	if view:initView() then return view end
end

function DawnTavernView:initView()
    local res = self:initNode()

    return res
end

function DawnTavernView:onClickClose()
    self:call('closeSelf')
end

return DawnTavernView