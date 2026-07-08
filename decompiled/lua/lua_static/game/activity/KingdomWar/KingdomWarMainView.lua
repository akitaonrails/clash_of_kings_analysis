local KingdomWarMainView = class("KingdomWarMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

function KingdomWarMainView:create(festivalId)
	 local ccb_ui = "game.activity.KingdomWar.KingdomWarMainView_ui"
	local view = KingdomWarMainView.new(festivalId,ccb_ui)
	if view:initView() then return view end
end

function KingdomWarMainView:initView()
	-- 分享
	self:setActFile("57361", "game.activity.KingdomWar.KingdomWarShareNode")
	-- 虚空战场
	self:setActFile("57362", "game.FestivalActivities.FestivalActivitiesVoidBattlefieldNode")

	-- 虚空精灵
	self:setActFile("57363", "game.FestivalActivities.FestivalActivitiesVoidDonateNode")
	-- 扔骰子
	self:setActFile("57360", "game.FestivalActivities.FestivalActivitiesDiceNode")

	--battlepass
	self:setActFile("57369", "game.activity.KingdomWar.KingdomWarBattlePass")

	--创建动画
	local animation = self:createAnimation("sk_kingdomWar_spine.atlas","guozhan.json","animation")	
	if animation then
	 	self.ui.m_aniNode:addChild(animation,2000)
	end  

	--添加特效 
   self:addEffect()

	
	return true
end

function KingdomWarMainView:addEffect()
    --上部分特效
    local topParams = {}
	topParams.tblParticles = {"xkzc_effect_01.plist","xkzc_effect_02.plist","xkzc_effect_03.plist","xkzc_effect_04.plist","xkzc_effect_05.plist",
	"xkzc_effect_06.plist",	"xkzc_effect_07.plist","xkzc_effect_08.plist","xkzc_effect_09.plist","xkzc_effect_10.plist","xkzc_effect_10_1.plist",
	"xkzc_effect_11.plist","xkzc_effect_12.plist","xkzc_effect_13.plist","xkzc_effect_14.plist"}

	topParams.tblPositions = {cc.p(-150,241),cc.p(62,110),cc.p(80,110),cc.p(126,103),cc.p(154,90),cc.p(154,90),cc.p(154,90),cc.p(203,61),cc.p(203,61),cc.p(203,61),
	cc.p(203,61),cc.p(287,97),cc.p(287,97),cc.p(287,97),cc.p(287,97)}
	topParams.isCreateNewParNode=true
	self.ui.m_aniNode:addChild(createParticlesNode(topParams))

    ---下部分特效
	local bottomParams = {}
	bottomParams.tblParticles = {"xkzc_effect_15_0.plist","xkzc_effect_15.plist","xkzc_effect_16.plist","xkzc_effect_17.plist"}
	bottomParams.tblPositions = {cc.p(-288,42),cc.p(-111,-27),cc.p(27,33),cc.p(149,-17)}
	bottomParams.isCreateNewParNode=true
	self.ui.m_nodeBottomEffect:addChild(createParticlesNode(bottomParams))

    ---传送门  特效
	local params = {}
	params.tblParticles = {"effect_chuansongmenlizi.plist"}
	params.tblPositions = {cc.p(70,183)}
	params.isCreateNewParNode=true
	self.ui.m_aniNode:addChild(createParticlesNode(params))

end


function KingdomWarMainView:createAnimation( fileName,josnName,aniName )
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

	local json = rootPath .. josnName
	local atlas = rootPath .. fileName

	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then          
			animationObj:setAnimation(0, aniName, true)
			return animationObj
		end
	end

	return nil
end


return KingdomWarMainView