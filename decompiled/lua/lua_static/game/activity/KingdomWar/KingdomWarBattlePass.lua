local KingdomWarBattlePass = class("KingdomWarBattlePass", Drequire("game.FestivalActivities.FestivalActivitiesBattlePassNode"))

local ccb_ui = "game.activity.KingdomWar.KingdomWarBattlePass_ui"

function KingdomWarBattlePass:create(actId)
    local node = KingdomWarBattlePass.new(actId,ccb_ui)
	if node:initNode() then return node end
end

function KingdomWarBattlePass:initNode()

	dump("KingdomWarBattlePass")
     self.effect = {
                    {"zhuzao_RockGolem_5_1.plist"},
	                {"zhuzao_RockGolem_2.plist","zhuzao_RockGolem_3.plist","zhuzao_RockGolem_4.plist","zhuzao_RockGolem_5.plist"},
	                {"zhuzao_RockGolem_2.plist","zhuzao_RockGolem_3.plist","zhuzao_RockGolem_4.plist","zhuzao_RockGolem_5.plist"},
	                {"zhuzao_RockGolem_2.plist","zhuzao_RockGolem_3.plist","zhuzao_RockGolem_4.plist","zhuzao_RockGolem_5.plist","zhuzao_RockGolem_5_1.plist","zhuzao_RockGolem_7.plist"}
                   }
	return true
end


function KingdomWarBattlePass:showAni()
    ---添加粒子
   
    self.super.showAni(self)
    local showAni = tonumber(self.showMap[self.level] or "1")  

    self:addEffectBYLevel(showAni)
   
   
end

function  KingdomWarBattlePass:addEffectBYLevel(level)
	self.ui.m_nodeSwordEffect:removeAllChildren()
    local params = {}
	params.tblParticles =  self.effect[level]
	params.tblPositions = {cc.p(0,0)}
	params.isCreateNewParNode=true
	self.ui.m_nodeSwordEffect:addChild(createParticlesNode(params))
end




return KingdomWarBattlePass