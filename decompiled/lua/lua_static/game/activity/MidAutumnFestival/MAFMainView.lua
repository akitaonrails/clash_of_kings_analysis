local MAFMainView = class("MAFMainView", function()
	return PopupBaseView:create()
end)

local MAFMainController = require("game.activity.MidAutumnFestival.MAFMainController")

local MAFActivityTbl = {
	[MAFActivity.JadeRabbit]  = {title = "4249735", tips = nil}, -- 4249735=玉兔
	[MAFActivity.Answer]      = {title = "4249732", tips = "4249759"}, -- 4249732=答题 4249759=10.3-10.7
	[MAFActivity.Mooncake]    = {title = "4249709", tips = "4249757"}, -- 4249709=月饼 4249757=9.26-10.10
	[MAFActivity.HeavenlyDog] = {title = "4249727", tips = "4249758"}  -- 4249727=天狗 4249758=10.3-10.10
}

function MAFMainView:create(index)
	local view = MAFMainView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "MidAutumnFestival_face")
	Drequire("game.activity.MidAutumnFestival.MAFMainView_ui"):create(view, 0)
	if view:initView(index) then
		return view
	end
end

function MAFMainView:initView(index)
	self.ui.m_titleLbl:setString(getLang("151091")) -- 151091=中秋节

	self.m_activityNode = {}

	self.m_index = index or MAFMainController.getOpenActivityIndex()
	self:updateUI()

	local tblSkeleton = {
		{parent = self.ui.m_actionNode_0, json = "zhongqiu", position = cc.p(0, 88)},
		{parent = self.ui.m_actionNode_1, json = "zhongqiu_denglong", position = cc.p(-250, -36)},
		{parent = self.ui.m_actionNode_1, json = "zhongqiu_denglong", position = cc.p(250, -36)},
	}
	for _, v in pairs(tblSkeleton) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local json = rootPath .. v.json .. ".json"
		local atlas = rootPath .. "sk_zhongqiu.atlas"
		if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if animationObj then
				animationObj:setAnimation(0, "animation", true)
				animationObj:setPosition(v.position)
				v.parent:addChild(animationObj)
			end
		end
	end

	local tblParticle = {
		-- 顶部
		{"zhongqiu_star1", -120, 472},
		{"zhongqiu_star2", 120, 468},
		{"zhongqiu_hua1", -180, 348},
		{"zhongqiu_hua2", 180, 360},
		-- 灯笼
		{"zhongqiu_deng1", -250, 242},
		{"zhongqiu_deng1", 250, 242},
		-- 底部
		{"zhongqiu_hua3", -232, -358},
		{"zhongqiu_guang1", -232, -358},
		{"zhongqiu_hua4", 160, -364},
		{"zhongqiu_guang2", 160, -364},
		{"zhongqiu_hua5", 225, -354},
		{"zhongqiu_guang3", 235, -344},
	}
	for _, v in pairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_particleNode:addChild(particle)
		end
	end

	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self.ui.m_root:setScale(2 / 2.4)
	end

	return true
end

function MAFMainView:updateUI()
	local MAFActivityData = {}
	for i = 1, #MAFActivityTbl do
		MAFActivityData[i] = {
			index = i,
			title = MAFActivityTbl[i].title,
			tips = MAFActivityTbl[i].tips,
			isSeleted = (i == self.m_index),
			isEnd = (i == #MAFActivityTbl),
			callback = function()
				self.m_index = i
				self:updateUI()
			end
		}
	end
	self.ui:setTableViewDataSource("m_listTableView", MAFActivityData)

	-- 调整标签页的位置
	if 1 <= self.m_index and self.m_index <= #MAFActivityTbl then
		local offsetX = (450 - 180) / 2 - (self.m_index - 1) * 180 -- 默认居中
		if self.m_index == 1 then
			offsetX = 0 - (self.m_index - 1) * 180 -- 第一个靠左
		elseif self.m_index == #MAFActivityTbl then
			offsetX = 450 - (self.m_index * 180) -- 最后一个靠右
		end
		self.ui.m_listTableView:setContentOffset(cc.p(offsetX, 0))
	else
		self.ui.m_listTableView:setContentOffset(cc.p(0, 0))
	end

	for k, _ in pairs(self.m_activityNode) do
		if self.m_activityNode[k] then 
			self.m_activityNode[k]:removeFromParent()
		end
		self.m_activityNode[k] = nil
	end

	local view = nil
	if MAFMainController.isActivityOpenByIndex(self.m_index) then
		if self.m_index == MAFActivity.JadeRabbit then
			view = Drequire("game.activity.MidAutumnFestival.MAFJadeRabbitView"):create()
		elseif self.m_index == MAFActivity.Mooncake then
			view = Drequire("game.activity.MidAutumnFestival.MoonCakeView"):create()
		elseif self.m_index == MAFActivity.HeavenlyDog then
			view = Drequire("game.activity.MidAutumnFestival.MAFHeavenlyDogView"):create()
		elseif self.m_index == MAFActivity.Answer then
			view = Drequire("game.activity.MidAutumnFestival.MAFQuizView"):create()
		end
	end
	if view then
		self.m_activityNode[self.m_index] = view
		self.ui.m_panelNode:addChild(view)
	end
end

function MAFMainView:onClickClose()
	PopupViewController:call("removePopupView", self)
end

return MAFMainView