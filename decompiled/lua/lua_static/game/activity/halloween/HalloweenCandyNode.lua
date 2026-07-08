local HalloweenCandyNode = class("HalloweenCandyNode", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

function HalloweenCandyNode:create(actId)
	local node = HalloweenCandyNode.new(actId)
	if node:initNode() then return node end
end

--特殊特效动画在这里添加
function HalloweenCandyNode:initNode( ... )
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "halloweenPumpkin.json"
	local atlas = rootPath .. "halloweenAni_face.atlas"
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if self.animationObj then
			local function CallBack(event)
            	if event.animation == "kaichang" and event.type == "complete" then
            		self.animationObj:setAnimation(0, "daiji", true)
            	end
            end
            self.animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
			self.animationObj:setAnimation(0, "kaichang", false)
			self.ui.m_aniNode:addChild(self.animationObj)
		end
	end

	return true
end

--切页显示回调
function HalloweenCandyNode:showFunc()
	if self.animationObj then
		self.animationObj:setAnimation(0, "kaichang", false)
	end
end

function HalloweenCandyNode:playAniBegan( )
	--点击糖果包

	if self.animationObj then
		self.animationObj:setAnimation(0, "dianji", false)
	end
end

function HalloweenCandyNode:playAniEnd( ... )
	if self.animationObj then
		self.animationObj:setAnimation(0, "daiji", true)
	end
end

return HalloweenCandyNode