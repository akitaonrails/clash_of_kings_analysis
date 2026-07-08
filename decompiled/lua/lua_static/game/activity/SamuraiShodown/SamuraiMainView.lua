--[[ 
	2019.1.19	Awen
 ]]

local SamuraiMainView = class("SamuraiMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

local ccb_ui = "game.activity.SamuraiShodown.SamuraiMainView_ui"
local FestivalActivitiesCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()

function SamuraiMainView:create(festivalId)
	local view = SamuraiMainView.new(festivalId, ccb_ui, "SamuraiShodown_face")
	if view:initView() then return view end
end

function SamuraiMainView:initTableViewByOwner()
	dump("SamuraiMainView:initTableViewByOwner ~~~~~~")
	local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:createView(self.ui, "m_listTableView", "game.activity.SamuraiShodown.SamuraiMainCell", 0, 4, "SamuraiMainCell")
end

function SamuraiMainView:initView()
	Dprint("SamuraiMainView:initView")
	-- 主界面头图 区分国内版和国外版
	local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
	local special_area = festivalConfig.special_area
	if special_area then
		local headSpr_cn = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("BG_Samurai_head_2_CH.png")
		if headSpr_cn then
			self.ui.m_headSpr:setSpriteFrame(headSpr_cn)
		end
	else
		local headSpr_common = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("BG_Samurai_head_2.png")
		if headSpr_common then
			self.ui.m_headSpr:setSpriteFrame(headSpr_common)
		end
	end

	-- spine 动画
	local tblSkeleton = {
		{parent = self.ui.m_leftLanternNode, json = "SamuraiShodown_Lantern.json", atlas = "sk_SamuraiShodown_Lantern.atlas", animation = "L"},
		{parent = self.ui.m_rightLanternNode, json = "SamuraiShodown_Lantern.json", atlas = "sk_SamuraiShodown_Lantern.atlas", animation = "R"},
		{parent = self.ui.m_leftYunNode, json = "SamuraiShodown_Lantern.json", atlas = "sk_SamuraiShodown_Lantern.atlas", animation = "yun"},
		{parent = self.ui.m_rightYunNode, json = "SamuraiShodown_Lantern.json", atlas = "sk_SamuraiShodown_Lantern.atlas", animation = "yun2"},
		{parent = self.ui.m_middleYunNode, json = "SamuraiShodown_Lantern.json", atlas = "sk_SamuraiShodown_Lantern.atlas", animation = "yun3"}
	}
	for _, v in pairs(tblSkeleton) do
		if v.parent then
			local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
			local json = rootPath .. v.json
			local atlas = rootPath .. v.atlas
			if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
				local animationObj = IFSkeletonAnimation:call("create", json, atlas)
				if animationObj then
					animationObj:setToSetupPose()
					animationObj:setAnimation(0, v.animation, true)
					v.parent:addChild(animationObj)

				end
			end
		end
	end

	-- 萤火虫粒子特效
	self.ui.m_particleNode1:removeAllChildren()
	self.ui.m_particleNode2:removeAllChildren()
	local particle1 = ParticleController:call("createParticle", "ui_yinghua_1")
	particle1:setPositionType(1)
	self.ui.m_particleNode1:addChild(particle1)
	local particle2 = ParticleController:call("createParticle", "ui_yinghua_2")
	particle1:setPositionType(1)
	self.ui.m_particleNode2:addChild(particle2)

	-- 樱花树
	self:setActFile("57345", "game.activity.SakuraTree.SakuraTreeBlessNode")
	-- 侍魂分享 国内外两版
	self:setActFile("57348", "game.activity.SamuraiShodown.SamuraiShareNode")
	self:setActFile("57355", "game.activity.SamuraiShodown.SamuraiShareNode")
	-- 街机宝箱
	self:setActFile("57349", "game.activity.SamuraiShodown.SamuraiLotteryNode")
	-- 急速杀怪
	self:setActFile("57353", "game.activity.SamuraiShodown.SamuraiKillMonsterNode")
	--养鹰
	self:setActFile("57350", "game.activity.SamuraiShodown.SamuraiBattlePassNode")
	
	local FestivalActivitiesLotteryController = require("game.FestivalActivities.FestivalActivitiesLotteryController").getInstance()
	if not FestivalActivitiesLotteryController.hasReqSamuraiLotteryData then 
		FestivalActivitiesLotteryController.hasReqSamuraiLotteryData = true
		FestivalActivitiesLotteryController:reqData("57349")
	end
	return true
end

return SamuraiMainView