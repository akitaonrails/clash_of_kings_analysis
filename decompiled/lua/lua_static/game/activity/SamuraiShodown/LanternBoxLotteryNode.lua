local LanternBoxLotteryNode =
	class("LanternBoxLotteryNode", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

function LanternBoxLotteryNode:create(actId)
	CCLoadSprite:call("loadDynamicResourceByName", "lantern_box_new_face")
	local node = LanternBoxLotteryNode.new(actId)
	if node:initNode() then
		return node
	end
end

--特殊特效动画在这里添加
function LanternBoxLotteryNode:initNode(...)
	--添加界面效果以及动画
	self.aniNode = Drequire("game.activity.SamuraiShodown.LanternBoxNewAni"):create()
	if self.aniNode then
		self.ui.m_aniNode:addChild(self.aniNode)
		self.aniNode:setScaleX(1.05)
		-- self.aniNode:setScaleY(0.9)
		self.aniNode:setPosition(ccp(42, 145))
	end

	-- self.aniNode:lighten()
	return true
end

--切页显示回调
function LanternBoxLotteryNode:showFunc()
	
end

function LanternBoxLotteryNode:beforePlayAni(onFinish)
	if self.aniNode then
		-- self.aniNode:lightenSomeOne(function(last, i)
		-- 	if last == 0 then
		-- 		self.aniNode:openBoxAni()
		-- 	end
		-- 	onFinish()
		-- end)
		self.aniNode:resetAll()
		self.aniNode:lighten(onFinish)
	end
end

function LanternBoxLotteryNode:onFestivalActivityData()
	-- local data = self.lotteryCtl:getData(self.actId)
	-- self.aniNode:setLightenState(#data.randomReward)
end

return LanternBoxLotteryNode
