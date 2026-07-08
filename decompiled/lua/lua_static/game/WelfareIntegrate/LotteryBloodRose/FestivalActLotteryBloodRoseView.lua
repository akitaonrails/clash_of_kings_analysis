--[[
    血色蔷薇
    --COK-1511 【活动】血色蔷薇界面移植-前端
	该活动移植自 FestivalActLotteryBloodRoseNode
    author:zhangxinlei
    time:2022-04-22 11:26:41
]]

local cardNum = 5

local FestivalActLotteryBloodRoseView = class("FestivalActLotteryBloodRoseView", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

function FestivalActLotteryBloodRoseView:create(viewSize)
	CCLoadSprite:call("loadDynamicResourceByName", "lotteryBloodRose_face")
	local node = FestivalActLotteryBloodRoseView.new('57450',"game.WelfareIntegrate.LotteryBloodRose.FestivalActLotteryBloodRoseView_ui")

	if node:initNode() then return node end
end

--特殊特效动画在这里添加
function FestivalActLotteryBloodRoseView:initNode( ... )
	--添加界面效果以及动画
	self.ui.m_bgNode:removeAllChildren()
	local para6 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6")
	--local para6 = "step_4_loop;step_3_loop;step_2_loop;step_1_loop"
	self.aniNames = string.split(para6,";")
	local para7 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para7")
	--para7 = "5;4;3;1"
	self.states = string.split(para7,";")
	
    local size = self.ui.m_bgNode:getContentSize()
	self.clipNode = CCClipNode:call("create", size.width, size.height)
	self.clipNode  = tolua.cast(self.clipNode , "cc.Node")
	self.ui.m_bgNode:addChild(self.clipNode)

	local layerSize = self:getContentSize();
	self.ui.btnGroup:setPosition(cc.p(layerSize.width/2, (layerSize.height-1080)/2))

	return true
end
function FestivalActLotteryBloodRoseView:updateUI2()
	if not self.clipNode then return end
	local data = self.lotteryCtl:getData(self.actId)
	if not data then return end
    if not self.aniState then
		self.aniState = self:createAnimation("sk_lotteryBloodRose2.atlas","lotteryBloodRose2.json")
		if not self.aniState then return end
		
		self.clipNode:addChild(self.aniState)
		self.aniState:setPosition(cc.p(self.clipNode:getContentSize().width/2,self.clipNode:getContentSize().height/2))
	end
    --data.totalReward = 5
	self.aniState:setAnimation(0, self:getStateAni(data.totalReward), true)

	---小手引导逻辑
	if not self.isPlayGuide then
		--进入界面道具数量>0 &&剩余领奖次数>0 &&抽奖次数<5  出现，若点击抽奖小手消失
        --8秒钟后，没有点击抽奖，再次出现小手，小手逻辑结束
		self.isPlayGuide = true
		performWithDelay(self, function()
			self:playGuide(data)
	    end, 8)
	    self:playGuide(data)
	end
end

function FestivalActLotteryBloodRoseView:playGuide(data)
	if 	not self.randomCount  then
		self.randomCount = #data.randomReward
	end
    if self.randomCount ==  #data.randomReward then
		local cnt = getToolCount(self.itemId)
		if cnt > 0 and data.canRewardCount > 0 and #data.randomReward < 5 then
			self:playHandGuide()
		end
    end
	if 	self.randomCount ~= #data.randomReward then
		self.randomCount = #data.randomReward
	end
end
function FestivalActLotteryBloodRoseView:playHandGuide()

	if not self.hand then
		self.hand = CCLoadSprite:call("createSprite", "UI_hand.png")
		
		self.hand:setRotation(tonumber(90) )
		
		self:addChild(self.hand)
	end
	self.hand:setVisible(true)
	local x,y = self.ui.m_randomBtn:getPositionX()+ 30,self.ui.m_randomBtn:getPositionY() - 40
	self.hand:setPosition(ccp(x,y))
	--动作
	
	local moveBy = cc.MoveBy:create(0.5, ccp(-20, 30))
	local moveRBy = cc.MoveBy:create(0.5,ccp(20, -30) )
	local fadeAction = cc.Sequence:create(moveBy, moveRBy)
	local repeatAction = cc.Repeat:create(fadeAction,3)
	local callFunc = cc.CallFunc:create(function ()
		 self.hand:setVisible(false)
		 self.hand:stopAllActions()
	end)
	self.hand:stopAllActions()
	self.hand:runAction(cc.Sequence:create(repeatAction, callFunc))
end
--根据全服领奖次数获得相应状态
function FestivalActLotteryBloodRoseView:getStateAni(totalReward)
 
	---从大到小排序
	local animation = ""
	if totalReward ~= nil and #self.states > 0 and #self.aniNames == #self.states then
		table.sort(
			self.states,
			function(a, b)
				return tonumber(a) > tonumber(b)
			end
		)
        for i, v in ipairs(self.states) do
			 -- body
			 if totalReward >= tonumber(v) then
				if #self.aniNames >= i then
					animation = self.aniNames[i]
				end
				break
			end
		end
	end
	return animation
end

--切页显示回调
function FestivalActLotteryBloodRoseView:showFunc()

end

function FestivalActLotteryBloodRoseView:playAniBegan( )
	--播放掉木头	
	if not self.aniDrop then
		self.aniDrop = self:createAnimation("sk_lotteryBloodRose2.atlas","lotteryBloodRose2.json")
		if not self.aniDrop then return end
		self.clipNode:addChild(self.aniDrop)
		self.aniDrop:setPosition(cc.p(self.clipNode:getContentSize().width/2,self.clipNode:getContentSize().height/2))
	end
	self.aniDrop:setAnimation(0, "drop_over", false)
	local function animationCallBack( event )
        if  event ~= nil and  event.animation == "drop_over" and event.type == "complete" then
			self:updateUI()			
			self.clickedRandom = 0
		end
	end
    self.aniDrop:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
end
function FestivalActLotteryBloodRoseView:clickAction()
	if not self.clickAni  then
		self.clickAni = self:createAnimation("sk_lotteryBloodRose2.atlas","lotteryBloodRose2.json")
		if not self.clickAni then return end
		self.ui.m_aniNode:addChild(self.clickAni)
	end
	self.clickAni:setAnimation(0, "click_light", false)
	if  self.hand then
		self.hand:setVisible(false)
		self.hand:stopAllActions()
	end
end

function FestivalActLotteryBloodRoseView:createAnimation( fileName,jsonName)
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

--[[
	下面逻辑用于刷新活动时间文本，进行实时倒计时显示
]]

function FestivalActLotteryBloodRoseView:onEnter2()
	self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))
end

function FestivalActLotteryBloodRoseView:onExit2()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function FestivalActLotteryBloodRoseView:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_activityTips:setString(CC_SECTOA(self.m_leftTime))
	end
	if self.m_leftTime <= 0 then
		self:initActivityLeftTime()
	end
end

function FestivalActLotteryBloodRoseView:initActivityLeftTime()
	self.m_leftTime = 0
	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	local now = getWorldTime()
	local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime('57450')
	if startTime <= now and now < endTime then -- 进行中
		self.m_leftTime = endTime - now
		self.ui.m_activityTips:setString(CC_SECTOA(self.m_leftTime))
	elseif startTime < endTime and endTime <= now then -- 已结束
		self.ui.m_activityTips:setString(getLang("4249604"))
	else -- 未开始或者没有数据
		self.ui.m_activityTips:setString(getLang("4249603"))
	end
end

function FestivalActLotteryBloodRoseView:initCards(xspace, cardPosY, cardScale)
	local lxpace = (self:getContentSize().width-70*cardNum)/2
	local cardPosY = self.ui.m_listTableView:getPositionY() + 45
	for index = 1, cardNum do
		self["m_card" .. index] = CCLoadSprite:createSprite(self.cardPic[1] .. ".png")
		self["m_card" .. index]:setPosition(140 + (index - 1) * 90, cardPosY)
		self["m_card" .. index]:setScale(cardScale)
		self:addChild(self["m_card" .. index])
	end
end

return FestivalActLotteryBloodRoseView