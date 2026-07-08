local RamadanLotteryNode = class("RamadanLotteryNode", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

local ccb_ui = "game.activity.RamadanActivity.RamadanLotteryNode_ui"

function RamadanLotteryNode:create(actId)
	local node = RamadanLotteryNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function RamadanLotteryNode:initNode()
	self.ui.m_bgNode:setPosition(280,395)
	return true
end

function RamadanLotteryNode:onEnter2( )
	self:addFireParticle()
	self.m_entryId2 = self:getScheduler():scheduleScriptFunc(function(dt) self:showBoxParticle(dt) end, 5, false)	
end

function RamadanLotteryNode:onExit2( )	
	self:getScheduler():unscheduleScriptEntry(self.m_entryId2)
	self.m_entryId2 = nil
end

function RamadanLotteryNode:showBoxParticle( )
	if self.boxParticle then 
		self.boxParticle:setVisible(not self.boxParticle:isVisible())
	end
end

function RamadanLotteryNode:createAni(json,atlas)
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

function RamadanLotteryNode:changeAni(nextAniIndex,showZhuanChang)
    self.ui.m_aniNode:stopAllActions()
	self.currentAni = nil   				
	local ani = self:createAni("ramadan_boxAni.json","sk_Ramadan_box.atlas")
	if ani then 
		self.ui.m_aniNode:addChild(ani)			
		self.currentAni = ani
		local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(self.itemId))
		local cnt = 0
		if tInfo then
			cnt = tInfo:call("getCNT")			
		end
		--道具是否为0
		local particle1 = ParticleController:call("createParticle", "FingerHit")
		if cnt > 0 then	
			self.currentAni:setAnimation(0,"dj",true)			
			particle1:setPosition(ccp(0, 40))
			self.ui.m_aniNode:addChild(particle1)
			self.boxParticle = particle1
		else	
			self.currentAni:setAnimation(0,"dj",false)	
			particle1:setScale(0.7)			
			self.ui.m_addToolParNode:addChild(particle1)
			self.boxParticle = particle1
		end
		
		local spr = CCLoadSprite:call("createSprite", "BTN_Ramadan_RewardPreview.png")
		self.ui.m_nodeBtnAni:stopAllActions()
		self.ui.m_nodeBtnAni:removeAllChildren()
		self.ui.m_nodeBtnAni:addChild(spr)
		spr:setPosition(20,10)
		self.rwdPoolPic = spr
		local moveBy = cc.MoveBy:create(2, ccp(0, 25))
		local moveRBy = cc.MoveBy:create(2, ccp(0, -25))
		local forever = cc.RepeatForever:create(cc.Sequence:create(moveBy, moveRBy))
		spr:runAction(forever)
		self.ui.m_btnParticleNode:setPosition(280,320)
		-- self.ui.m_rewardPoolBtn:setPosition(-70,-130)
	end
   

end

function RamadanLotteryNode:onFestivalActivityData( )
	local data = self.lotteryCtl:getData(self.actId)
	if data then
		dump(data,"hxq data is ")
		if data.currentBox and data.currentBox > 0 and data.oldBox ~= data.currentBox then 
			self:changeAni(data.currentBox,true)
		end
	end
end

--结束播放抽奖动画
function RamadanLotteryNode:playAniEnd(  )
	self:addBtnPaticle()
	local data = self.lotteryCtl:getData(self.actId)
	if data.currentBox and data.currentBox > 0 and data.oldBox ~= data.currentBox then 
		self:changeAni(data.currentBox,true)
	else
		if self.currentAni then 
			self.currentAni:setAnimation(0, "dj", true)
		end
		local particle1 = ParticleController:call("createParticle", "FingerHit")
		particle1:setPosition(ccp(0, 40))
		self.boxParticle = particle1
		self.ui.m_aniNode:addChild(particle1)
	end
	self.ui.m_randomBtn:setEnabled(true)
end

-- 4250122=今日可抽取{0}次奖励
function RamadanLotteryNode:updateUI2()
	local data = self.lotteryCtl:getData(self.actId)
	if data then
		-- dump(data,"RamadanLotteryNode:updateUI2+++",10)
		self.ui.m_introLabel:setString(getLang("4250122", data.canRandomCount))
		local hasRwd = #data.randomReward > 0
		self.ui.m_getBtn:setEnabled(hasRwd)
	end
end


function RamadanLotteryNode:onClickRandom( )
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
	if self.boxParticle then 
		self.boxParticle:removeFromParent()
		self.boxParticle = nil
	end
	if self.currentAni then 
		self.currentAni:setAnimation(0, "gj", false)
		if data.currentBox == 2 then
			local function addPart( ... )
				local tblParticle = {
				{"baoxiangboom_4", 0, 70},
				{"baoxiangboom_5", 0, 70},
				{"baoxiangboom_6", 0, 70},
				{"baoxiangboom_7", 0, 70},
				{"baoxiangboom_8", 0, 70},
				}
				for i,v in ipairs(tblParticle) do
					local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
					local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
					local particle = ParticleController:call("createParticleForLua", plistPath)
					if particle then
						particle:setPosition(0, 70)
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

function RamadanLotteryNode:refreshUI()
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

function RamadanLotteryNode:onClickInfo()
	local view = Drequire("commonView.commonTipsView"):create({text = getLang(self.desc_info)})
    PopupViewController:addPopupView(view)
end

function RamadanLotteryNode:addFireParticle()
	self.ui.m_fireNode1:removeAllChildren()
	self.ui.m_fireNode2:removeAllChildren()
	local parName = "zhaiyue_Fire_"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
	for index=1,2 do
		for i=2,5 do		
			local plistPath = rootPath .. parName .. i..".plist"
			local particle = ParticleController:call("createParticleForLua", plistPath)
			if particle then
				particle:setPositionY(20)
				self.ui["m_fireNode"..index]:addChild(particle)
			end
		end
	end
end

return RamadanLotteryNode