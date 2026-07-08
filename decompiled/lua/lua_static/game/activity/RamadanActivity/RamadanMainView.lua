local RamadanMainView = class("RamadanMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

function RamadanMainView:create(festivalId)
	 local ccb_ui = "game.activity.RamadanActivity.RamadanMainView_ui"
	local view = RamadanMainView.new(festivalId,ccb_ui)
	if view:initView() then return view end
end

function RamadanMainView:initView()
	-- 分享
	--self:setActFile("57361", "game.activity.KingdomWar.KingdomWarShareNode")

	--创建动画
	local animation = self:createAnimation("sk_Ramadan_spine.atlas","ramadonSpine.json","animation")	
	if animation then
	 	self.ui.m_aniNode:addChild(animation)
	end  
	--斋月宝藏
	self:setActFile("57378", "game.activity.RamadanActivity.RamadanLotteryNode")
	--造灯
	self:setActFile("57380","game.activity.RamadanActivity.RamadanBattlePass")
	-- 手抓饭
	self:setActFile("57379", "game.activity.RamadanActivity.RamadanMakePilafNode")
	

	return true
end




return RamadanMainView
