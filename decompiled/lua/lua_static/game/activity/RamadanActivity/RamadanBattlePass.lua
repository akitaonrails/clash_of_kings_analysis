local RamadanBattlePass = class("RamadanBattlePass", Drequire("game.FestivalActivities.FestivalActivitiesBattlePassNode"))

local ccb_ui = "game.activity.RamadanActivity.RamadanBattlePass_ui"

function RamadanBattlePass:create(actId)
    local node = RamadanBattlePass.new(actId,ccb_ui)
	if node:initNode() then return node end
end

function RamadanBattlePass:initNode()
    self.effect = {"L1","L2","L3","L4"}    
    if DynamicResourceController2:call("checkDynamicResource", "Ramadan_face") == true then
        self.ui.m_sprBeiyong:setVisible(false)
    end
	return true
end


function RamadanBattlePass:showAni()
    local level = tonumber(self.showMap[self.level] or "1")      
    self:addEffectBYLevel(level)
end

function  RamadanBattlePass:addEffectBYLevel(level)
	self.ui.m_aniNode:removeAllChildren()
    local animationObj = nil
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .."ramadan_lamp.json"
	local atlas = rootPath .."sk_Ramadan_lamp.atlas"
	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
		animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
            animationObj:setToSetupPose()
            animationObj:setPosition(ccp(28,45))
            local aniName = self.effect[level] or "L1"
            animationObj:setAnimation(0,aniName,true)
            self.ui.m_aniNode:addChild(animationObj)
		end
    end    	
end




return RamadanBattlePass