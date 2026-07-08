local ChineseNewYearLanternNode = class("ChineseNewYearLanternNode", Drequire("game.FestivalActivities.FestivalActivitiesBattlePassNode"))

function ChineseNewYearLanternNode:create(actId)
    local node = ChineseNewYearLanternNode.new(actId)
	if node:initNode() then return node end
end

function ChineseNewYearLanternNode:initNode()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "ChineseNewYear_Lantern.json"
	local atlas = rootPath .. "sk_ChineseNewYear_Lantern.atlas"
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if self.animationObj then
            self.ui.m_aniNode:addChild(self.animationObj)
		end
    end
    
    return true
end

function ChineseNewYearLanternNode:showAni()
    if self.animationObj then
        local showAni = self.showMap[self.level] or "1"
        self.animationObj:setAnimation(0, "denglong" .. showAni, true)
    end
end

function ChineseNewYearLanternNode:showUpPar()
    self.ui.m_parNode:removeAllChildren()
    local tmpStart = "ScienceOut_"
    local count = 9
    for i = 1, count - 1, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i)
        self.ui.m_parNode:addChild(particle)
    end
end

--打点
function ChineseNewYearLanternNode:showFunc()
end

return ChineseNewYearLanternNode