
local integrateSignInChest = class("integrateSignInChest",
	function() 
		return cc.Node:create() 
	end
)
integrateSignInChest.__index = integrateSignInChest

DailyActiveBoxInfoCellOwner = DailyActiveBoxInfoCellOwner or {}
ccb["DailyActiveBoxInfoCellOwner"] = DailyActiveBoxInfoCellOwner

function integrateSignInChest:create (ctl, idx)
	local node = integrateSignInChest.new(ctl, idx)
	if node:initNode() then
		return node
	end
end

function integrateSignInChest:ctor (ctl, idx)
	self.ctl = ctl
	self.idx = idx
    local month = self.ctl.getMonth()
	self.cfg = _signInMonthChestCfg[month][self.idx]
	self.day = self.cfg.day
end

function integrateSignInChest:initNode ()
	local ccbUri = "DailyActiveBoxInfoCell_lua.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanup()
        end
    end

    node:registerScriptHandler(onNodeEvent)
	self:addChild(node)
	self.animationManager = ccb["DailyActiveBoxInfoCellOwner"]["mAnimationManager"]

	self:setContentSize(node:getContentSize())
	self:setAnchorPoint(ccp(0.5, 0.5))

	self.m_btnTTF:setVisible(false)
	self.m_btnTTF:setString(getLang("133107"))

	self.m_sprType = sprType or 0
	--self.m_rewardSp:setScale(0.6)

	local month = self.ctl.getMonth()
	-- dump(_signInMonthChestCfg, 'integrateSignInChest:initNode')
	
	self.m_particleNode:setVisible(true)
	self.m_pointTTF:setString(self.day)
	self.m_spr:setVisible(true)
	-- self.m_rewardNode:setScale(0.8)

	self:refresh()
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end

	--添加主要物品图标
	
	 if self.ctl.mainItems  and  self.ctl.mainItems[tostring(self.day)] then
        local sprTag = 1000
        if  self.m_rewardSp:getChildByTag(sprTag) then
            
            self.m_rewardSp:removeChildByTag(sprTag)
        end
		local pic = CCCommonUtilsForLua:call("getIcon", self.ctl.mainItems[tostring(self.day)])
		if CCLoadSprite:call("getSF", pic) then
			local spr = CCLoadSprite:call("createSprite", pic)
			spr:setTag(sprTag)
			spr:setAnchorPoint(cc.p(1, 0))
			spr:setPosition(cc.p(self.m_rewardSp:getContentSize().width-5, 0))
			CCCommonUtilsForLua:setSpriteMaxSize(spr, 60, true)
			self.m_rewardSp:addChild(spr)
		end
	 	
	 end
	
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end

function integrateSignInChest:refresh ()
    local totalDay = #self.ctl.signedDays

    if self.ctl.claimedChests[self.day] then
		self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangkaijin.png"))
    else
		self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangjin.png"))
        if totalDay < self.day then
            CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSp, true)
        end
	end
	-- self.m_rewardSp:setScale(0.7)
	-- CCCommonUtilsForLua:setSpriteMaxSize(self.m_rewardSp, 40)

	self:updateInfo()

end

function integrateSignInChest:updateInfo ()
	self.m_particleNode:removeAllChildren()
	self.m_particleNode2:removeAllChildren()
	self.m_btnTTF:setVisible(false)
	self.m_rewardSp:stopAllActions()

	if self.ctl and self.ctl.signedDays and self.ctl.claimedChests and self.day then 
		local totalDay = #self.ctl.signedDays
	    if totalDay >= self.day and not self.ctl.claimedChests[self.day] then
	    	local prefix = "Feedback_"
			local count = 4
			for i = 2, count do
				local particle = ParticleController:call("createParticle", prefix .. i)
				particle:setPositionType(1)
				self.m_particleNode:addChild(particle)
			end

			local particle2 = ParticleController:call("createParticle", "Feedback_1")
			particle2:setPositionType(1)
			self.m_particleNode2:addChild(particle2)
			self.animationManager:runAnimationsForSequenceNamed("Action")
		else
			self.animationManager:runAnimationsForSequenceNamed("Default")
	    end
	end
end

function integrateSignInChest:loadRwdFinish(ref)
	if nil == ref then
		return
	end
	local rewardId = ref:getCString()
	if not rewardId or rewardId == "" then 
		return
	end
	Dprint("rewardId:"..rewardId..",self.cfg.reward:"..self.cfg.reward)
	if rewardId == self.cfg.reward then
		unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
		self:toSignInBoxRewardView()
	end
end
function integrateSignInChest:toSignInBoxRewardView()
	local boxInfoView = Drequire("game.WelfareIntegrate.signIn.integrateSignInRewardView"):create(self.cfg.reward)
	PopupViewController:call("addPopupView", boxInfoView)
end

function integrateSignInChest:onTouchBegan (x, y)
	MyPrint('integrateSignInChest:onTouchBegan')
	if isTouchInside(self.m_rewardSp, x, y) then
		self.m_touchPoint = ccp(x, y)

		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.m_rewardSp:setScale(1.0)
		else
			self.m_rewardSp:setScale(0.5)
		end
		return true
	end

	return false
end

function integrateSignInChest:onTouchEnded(x, y)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.m_rewardSp:setScale(1.2)
	else
		self.m_rewardSp:setScale(0.6)
	end

    if self.ctl.claimedChests[self.day] then
		CCCommonUtilsForLua:call('flyHint', '', '', getLang('164317'))
    else
	    local totalDay = #self.ctl.signedDays
        if totalDay >= self.day then
        	-- claim reward
        	self.ctl:chest(self.day)
		else
			-- show reward
			local data = GlobalData:call("getCachedRewardData", self.cfg.reward)
			if not data then
				registerScriptObserver(self, self.loadRwdFinish, 'MSG_GET_REWARD_DETAIL_BACK')
				-- MyPrint('integrateSignInController:sendGetRewardDetail', reward_id)
				GlobalData:call("checkAndRequestRewardData", self.cfg.reward)
			else
				self:toSignInBoxRewardView()
			end
			
        end
    end
end

function integrateSignInChest:onEnter()
    local function onRefresh (ref)
        self:refresh()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'integrateSignInChest:refresh')

end

function integrateSignInChest:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'integrateSignInChest:refresh')
end

function integrateSignInChest:onCleanup()
	-- body
end

return integrateSignInChest

