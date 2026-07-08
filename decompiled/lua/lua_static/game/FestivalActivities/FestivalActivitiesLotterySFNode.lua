------------------
---抽奖 春节活动
-------------------
local FestivalActivitiesLotterySFNode = class("FestivalActivitiesLotterySFNode", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

function FestivalActivitiesLotterySFNode:create(actId)
	CCLoadSprite:call("loadDynamicResourceByName", "lottery_face")
	local node = FestivalActivitiesLotterySFNode.new(actId,"game.FestivalActivities.FestivalActivitiesLotterySFNode_ui")
	self.actId = actId
	if node:initNode() then return node end
end

--特殊特效动画在这里添加
function FestivalActivitiesLotterySFNode:initNode( ... )	
	--添加界面效果以及动画
	--local para6 = "sk_lottery.atlas|lottery.json|loop;click|-272,-70"
	local para6 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6")
	local aniStr = string.split(para6,"|")
	if #aniStr > 2 then
		
		self.animation = self:createAnimation(aniStr[1],aniStr[2])
		if self.animation then
			local aniName = string.split(aniStr[3],";")
			self.aniName = aniName
			
			if #aniName >= 1 then
				self.animation:setAnimation(0, aniName[1], true)
			end 
			local pos = string.split(aniStr[4],",")
			if #pos > 1 then
				self.animation:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
			end
			self.ui.m_aniNode:addChild(self.animation)			
		end
	end
	return true
end

--切页显示回调
function FestivalActivitiesLotterySFNode:showFunc()
	if self.animation and self.aniName then
		self.animation:setAnimation(0, self.aniName[1], false)
	end
end

function FestivalActivitiesLotterySFNode:playAniBegan( )
	--点击糖果包	
	if self.animation and self.aniName then
		self.animation:setAnimation(0, self.aniName[2], false)
	end
end
function FestivalActivitiesLotterySFNode:playcardAction()
	local data = self.lotteryCtl:getData(self.actId)
	local cardNum = table.getn(data.randomReward or { })	
	if not self["cardAnimation"..cardNum]then
		self["cardAnimation"..cardNum] = self:createAnimation("sk_fuzi.atlas","fuzi.json")
		if not self["cardAnimation"..cardNum] then
			return	
		end	
		self:addChild(self["cardAnimation"..cardNum]) 		
	end	
	self["cardAnimation"..cardNum]:setPosition(self["m_card" .. cardNum]:getPosition())
	self["cardAnimation"..cardNum]:setVisible(false)

    self["m_card" .. cardNum]:setVisible(false)
	self["cardAnimation"..cardNum]:setVisible(true)	
	self["cardAnimation"..cardNum]:stopAllActions()
	self["cardAnimation"..cardNum]:setAnimation(0, "animation", false)
	runTimeDelayFunc(self,function ()
		self:updateUI()			
	    self.clickedRandom = 0
	end,0.4)	
end
function FestivalActivitiesLotterySFNode:createAnimation( fileName,jsonName)
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName
	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end


return FestivalActivitiesLotterySFNode