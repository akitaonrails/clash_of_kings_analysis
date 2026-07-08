local SamuraiLotteryNode = class("game.activity.SamuraiShodown.SamuraiLotteryNode", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

local ccb_ui = "game.activity.SamuraiShodown.SamuraiLotteryNode_ui"

function SamuraiLotteryNode:create(actId)
	CCLoadSprite:call("loadDynamicResourceByName", "SamuraiShodown_face")
	local node = SamuraiLotteryNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function SamuraiLotteryNode:initNode()
	self.ui.m_bgNode:setPosition(280,395)
	return true
end

function SamuraiLotteryNode:onEnter2( )
	self.m_entryId2 = self:getScheduler():scheduleScriptFunc(function(dt) self:showBoxParticle(dt) end, 5, false)
	dump(self.m_entryId2, "SamuraiLotteryNode:onEnter2+++")
end

function SamuraiLotteryNode:onExit2( )
	dump(self.m_entryId2, "SamuraiLotteryNode:onExit2+++")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId2)
	self.m_entryId2 = nil
end

function SamuraiLotteryNode:showBoxParticle( )
	if self.boxParticle then 
		self.boxParticle:setVisible(not self.boxParticle:isVisible())
	end
end

function SamuraiLotteryNode:createAni(json,atlas)
	local animationObj = nil
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath ..json
	local atlas = rootPath ..atlas
	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
		animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setToSetupPose()
		end
	end
	return animationObj
end

function SamuraiLotteryNode:changeAni(nextAniIndex,showZhuanChang)
    self.ui.m_aniNode:stopAllActions()
	self.currentAni = nil
    local function addZhuanChang()
    	self.ui.m_aniNode:removeAllChildren()
    	if showZhuanChang then 
		 	local ani = self:createAni("Samura_zhuanchang.json","sk_Samura_zhuanchang.atlas")
		 	if ani then 
				ani:setScale(2.5)
				ani:setPositionY(-60)
		 		self.ui.m_aniNode:addChild(ani)
				ani:setAnimation(0, "yanwu", false)
		 	end
		 end
    end
    local function addWuShi()
	 	local ani = self:createAni("Samura_wushi.json","sk_Samura_wushi.atlas")
	 	if ani then 
	 		self.ui.m_aniNode:addChild(ani)
	 		ani:setPositionX(-80)
			ani:setAnimation(0, "dj", true)
			self.currentAni = ani
			local particle1 = ParticleController:call("createParticle", "FingerHit")
			particle1:setPosition(ccp(60, 40))
			self.boxParticle = particle1
			self.ui.m_aniNode:addChild(particle1)
			
			local spr = CCLoadSprite:call("createSprite", "BTN_Samurai_RewardPreview_1.png")
			self.ui.m_nodeBtnAni:stopAllActions()
			self.ui.m_nodeBtnAni:removeAllChildren()
			self.ui.m_nodeBtnAni:addChild(spr)
			spr:setPosition(70,10)
			self.rwdPoolPic = spr
			local moveBy = cc.MoveBy:create(2, ccp(0, 25))
            local moveRBy = cc.MoveBy:create(2, ccp(0, -25))
            local forever = cc.RepeatForever:create(cc.Sequence:create(moveBy, moveRBy))
            spr:runAction(forever)
            self.ui.m_btnParticleNode:setPosition(340,320)
            self.ui.m_rewardPoolBtn:setPosition(-70,-130)
	 	end
    end
	local function addXiaoChou()
	 	local ani = self:createAni("Samura_xiaochou.json","sk_Samura_xiaochou.atlas")
	 	if ani then 
	 		self.ui.m_aniNode:addChild(ani)
			ani:setAnimation(0, "dj", true)
			self.currentAni = ani
			local particle1 = ParticleController:call("createParticle", "FingerHit")
			particle1:setPosition(ccp(110, 40))
			self.ui.m_aniNode:addChild(particle1)
			self.boxParticle = particle1

			local spr = CCLoadSprite:call("createSprite", "BTN_Samurai_RewardPreview_2.png")
			self.ui.m_nodeBtnAni:stopAllActions()
			self.ui.m_nodeBtnAni:removeAllChildren()
			self.ui.m_nodeBtnAni:addChild(spr)
			spr:setPositionX(70)
			self.rwdPoolPic = spr
			local moveBy = cc.MoveBy:create(2, ccp(0, 25))
            local moveRBy = cc.MoveBy:create(2, ccp(0, -25))
            local forever = cc.RepeatForever:create(cc.Sequence:create(moveBy, moveRBy))
            spr:runAction(forever)
            self.ui.m_btnParticleNode:setPosition(390,400)
            self.ui.m_rewardPoolBtn:setPosition(-80,-130)
	 	end
    end
	local delayTime1 = cc.DelayTime:create(showZhuanChang and 0.2 or 0)
	local zhuanChangCall = cc.CallFunc:create(addZhuanChang)
	local finalCall = cc.CallFunc:create(nextAniIndex==1 and addWuShi or addXiaoChou)
    self.ui.m_aniNode:runAction(cc.Sequence:create(zhuanChangCall,delayTime1,finalCall))
end

function SamuraiLotteryNode:onFestivalActivityData( )
	local data = self.lotteryCtl:getData(self.actId)
	if data then
		if data.currentBox and data.currentBox > 0 and data.oldBox ~= data.currentBox then 
			self:changeAni(data.currentBox,true)
		end
	end
end

--结束播放抽奖动画
function SamuraiLotteryNode:playAniEnd(  )
	self:addBtnPaticle()
	local data = self.lotteryCtl:getData(self.actId)
	if data.currentBox and data.currentBox > 0 and data.oldBox ~= data.currentBox then 
		self:changeAni(data.currentBox,true)
	else
		if self.currentAni then 
			self.currentAni:setAnimation(0, "dj", true)
		end
		local particle1 = ParticleController:call("createParticle", "FingerHit")
		particle1:setPosition(ccp(data.currentBox == 1 and 60 or 110, 40))
		self.boxParticle = particle1
		self.ui.m_aniNode:addChild(particle1)
	end
	self.ui.m_randomBtn:setEnabled(true)
	self.ui.m_randomBtnSmall:setEnabled(true)
end

-- 4250122=今日可抽取{0}次奖励
function SamuraiLotteryNode:updateUI2()
	local data = self.lotteryCtl:getData(self.actId)
	if data then
		-- dump(data,"SamuraiLotteryNode:updateUI2+++",10)
		self.ui.m_introLabel:setString(getLang("4250122", data.canRandomCount))
		local hasRwd = #data.randomReward > 0
		self.ui.m_getBtn:setEnabled(hasRwd)
	end
end

function SamuraiLotteryNode:onClickRandom2( )
	self:onClickRandom()
end

function SamuraiLotteryNode:onClickRandom( )
	local data = self.lotteryCtl:getData(self.actId)
	if data.canRandomCount and data.canRandomCount <= 0 then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4250123"))
		return
	end
	if data.randomReward and #data.randomReward >= 5 then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249770"))
		return
	end
	local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(self.itemId))
	if tInfo then
		local cnt = tInfo:call("getCNT")
		if cnt <= 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
			return
		end
	end 
	self.ui.m_randomBtn:setEnabled(false)
	self.ui.m_randomBtnSmall:setEnabled(false)
	if self.boxParticle then 
		self.boxParticle:removeFromParent()
		self.boxParticle = nil
	end
	if self.currentAni then 
		self.currentAni:setAnimation(0, "gj", false)
		if data.currentBox == 2 then
			local function addPart( ... )
				local tblParticle = {
				{"baoxiangboom_4", 80, 70},
				{"baoxiangboom_5", 80, 70},
				{"baoxiangboom_6", 80, 70},
				{"baoxiangboom_7", 80, 70},
				{"baoxiangboom_8", 80, 70},
				}
				for i,v in ipairs(tblParticle) do
					local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
					local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
					local particle = ParticleController:call("createParticleForLua", plistPath)
					if particle then
						particle:setPosition(80, 70)
						particle:setContentSize(999999,999999)
						self.ui.m_aniNode:addChild(particle)
					end
				end
			end
			self:runAction(cc.Sequence:create(cc.DelayTime:create(0.8), cc.CallFunc:create(addPart)))
		end
	end
	
	local function doReq( )
		self.lotteryCtl:reqRandom(self.actId)
	end
	local function earthquake( )
		local moveBy1 = cc.MoveBy:create(0.1, ccp(-10, 0))
        local moveBy2 = cc.MoveBy:create(0.1, ccp(10, 0))
        local moveBy3 = cc.MoveBy:create(0.1, ccp(0, -10))
        local moveBy4 = cc.MoveBy:create(0.1, ccp(0, 10))
        local anii = cc.Sequence:create(moveBy1, moveBy2, moveBy3, moveBy4)
        self.ui.m_bgNode:stopAllActions()
		self.ui.m_bgNode:runAction(anii)
	end
	self:runAction(cc.Sequence:create(cc.DelayTime:create(0.6), cc.CallFunc:create(earthquake),cc.DelayTime:create(0.2), cc.CallFunc:create(doReq)))
end

function SamuraiLotteryNode:refreshUI()
	local cardNum = 5
	local cardScale = 0.62
	local data = self.lotteryCtl:getData(self.actId)
	local cardNum = table.getn(data.randomReward or { })
	if cardNum > 0 then
		self.playAni = true
		self:playAniBegan()

		local flyNode = self:getFlyNode()
		self:addChild(flyNode)

		local src_x, src_y = self.ui.m_btnParticleNode:getPosition()
		local dst_x, dst_y = self["m_card" .. cardNum]:getPosition()
		
		local beziercofig = {}
		beziercofig[1] = ccp(src_x, src_y)
	    beziercofig[2] = ccp(dst_x, src_y)
	    beziercofig[3] = ccp(dst_x, dst_y)
	    local bezier = cc.BezierTo:create(1, beziercofig)
	    bezier = tolua.cast(bezier, "cc.ActionInterval")
	    local ease = cc.EaseSineIn:create(bezier) 
	    local function callback()
	    	flyNode:removeFromParent()
	    	local flip = cc.ScaleTo:create(0.3, 0, cardScale)
	    	local upfunc = cc.CallFunc:create(
		    	function() 
		    		self:updateUI()
		    		self:playAniEnd()
		    	end)
	    	local cSeq = cc.Sequence:create(flip, upfunc)
	    	self["m_card" .. cardNum]:stopAllActions()
	    	self["m_card" .. cardNum]:runAction(cSeq)
	    end
	    local func = cc.CallFunc:create(callback)
	   	local seq = cc.Sequence:create(ease, func)
	   	flyNode:setPosition(src_x, src_y)
	   	flyNode:runAction(seq)
	end
end

return SamuraiLotteryNode