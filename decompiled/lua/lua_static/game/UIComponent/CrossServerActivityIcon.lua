local CrossServerActivityIcon = class("CrossServerActivityIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local crossServerActivityIds = {"57155", "57259", "57131"}

function CrossServerActivityIcon.create(iconSize, contentSize)
	if require("game.worldCraft.battle.WorldCraftController").getInstance():isInBattleServer() then
		return false
	end
	local view = CrossServerActivityIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function CrossServerActivityIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)

	self.initTime = 0

	local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	self:addChild(bg)
	bg:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))

	self.m_crossServer_pic_node = cc.Node:create()
	self:addChild(self.m_crossServer_pic_node)

	local timeNode = cc.Node:create()
	self:addChild(timeNode)
	timeNode:setPosition(cc.p(iconSize.width*0.5, 0))
	local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
	bg:setContentSize(cc.size(136, 24))
	timeNode:addChild(bg)
	local label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
	label:setAnchorPoint(0,0.5)
	label:setPositionX(-45)
	self.m_crossServer_timeLabel = label
	timeNode:addChild(label)
	self.m_crossServer_timeNode = timeNode
	self.m_curCrossServerActId = "0"

	self.m_crossServer_pNode = cc.Node:create()
	self.m_crossServer_pNode:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
	self:addChild(self.m_crossServer_pNode)
	local particle = ParticleController:call("createParticle", "zhanchangrukou")
	self.m_crossServer_pNode:addChild(particle)
	self.m_crossServer_pNode:setVisible(false)

	self.m_crossServer_tip = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
	self:addChild(self.m_crossServer_tip)
	self.m_crossServer_tip:setTag(666)
	self.m_crossServer_tip:setScale(0.7)
	self.m_crossServer_tip:setVisible(false)
	self.m_crossServer_tip:setPosition(iconSize.width * 0.75, iconSize.height * 0.815)

	self.m_crossServerActIdx = 0
	self:update_CrossServer_Node()
     
	local islevelLimit = true 

     
	if isFunOpenByKey("special_building_unlock") then
		local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","special_building",tostring(SPE_BUILD_HD),"open"))
		if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
			islevelLimit = false
		end
	end

	local funOpen = FunOpenController:isOpen(FUN_ICON_UI_CrossServer)
	self:setVisible(funOpen and islevelLimit)
     
	

	return true
end

function CrossServerActivityIcon:update_CrossServer_Node()
	local iconSize = self:getContentSize()

	local serverActId = self.m_curCrossServerActId
	local serverActIdx = self.m_crossServerActIdx
	local nowtime = tonumber(GlobalData:call("getWorldTime"))
	for i,v in ipairs(crossServerActivityIds) do
		local obj = ActivityController:call("getActObj", v)
		if obj then
			local sT = 0
			if obj:getProperty("startTime") then
				sT = tonumber(obj:getProperty("startTime"))
			end
			local eT = 0
			if obj:getProperty("endTime") then
				eT = tonumber(obj:getProperty("endTime"))
			end
			if serverActId==nil or serverActIdx==nil or (serverActId ~= v and i > serverActIdx) then --nowtime>=sT and nowtime<eT and 
				if nowtime~=nil and eT~=nil and sT~=nil then
					if nowtime>=sT and nowtime<eT then
						serverActId = v
						serverActIdx = i
						break
					end
				end
			end
		end
	end

	if serverActIdx == self.m_crossServerActIdx then
		self.m_crossServerActIdx = 0
	else
		self.m_crossServerActIdx = serverActIdx
	end

	if serverActId == "0" then
		serverActId = "57155"
	end

	if serverActId ~= self.m_curCrossServerActId then
		self.m_curCrossServerActId = serverActId
		local obj = ActivityController:call("getActObj", self.m_curCrossServerActId)
		local sprPath = "Dragon_icon.png"
		local sf = nil
		if obj then
			if "57155" == self.m_curCrossServerActId then
				obj:requestActivityDetail()
			end
			sf = obj:getIconFrame()
		end
		local iconSpr = nil
		if (sf) then
			iconSpr = cc.Sprite:createWithSpriteFrame(sf)
		else
			if "57155" == self.m_curCrossServerActId then
				sprPath = "activity_57155_list_cell_head_new.png"
			end
			if "57131" == self.m_curCrossServerActId then
				sprPath = "activity_57131_list_cell_head_new.png"
			end

			if CCLoadSprite:call("getSF", sprPath) == nil then
				sprPath = "icon_liansheng.png"
			end
			iconSpr = CCLoadSprite:createSprite(sprPath)
			CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 72)
		end

		if iconSpr then
			self.m_crossServer_pic_node:removeAllChildren()
			self.m_crossServer_pic_node:addChild(iconSpr)
			iconSpr:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
			CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, 60, true)

			-- local stage = FortressController.getInstance():getCurStage()
			-- if stage > 2 and FortressController.getInstance():isHasRewardNotGet() then
			--     local par1 = ParticleController:call("createParticle", "QueueGlow_1")
			--     local par2 = ParticleController:call("createParticle", "QueueGlow_2")
			--     self.m_17_wkNode:addChild(par1)
			--     self.m_17_wkNode:addChild(par2)
			--     par1:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
			--     par2:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
			-- end

			 self:setScaleX(1)
			local scaleTo1 = cc.ScaleTo:create(0.5,0.1,1)
			local scaleTo2 = cc.ScaleTo:create(0.5,1,1)
			local sequence = cc.Sequence:create(scaleTo1,scaleTo2)
			self:runAction(sequence)
		end

		if require("game.crossThrone.CrossServerBattleManager"):isInFight(serverActId) then
			self.m_crossServer_pNode:setVisible(true)
		else
			self.m_crossServer_pNode:setVisible(false)
		end 

		if require("game.crossThrone.CrossServerBattleManager"):showFightTip() then
			self.m_crossServer_tip:setVisible(true)
		else
			self.m_crossServer_tip:setVisible(false)
		end

		if obj then
			local now = GlobalData:call("getWorldTime")
			local target = obj:getProperty("endTime")
			local left = target - now
			self.m_crossServerTime = left
			left = math.max(0, left)
			self.m_crossServer_timeLabel:setString(format_time(left))
			self.m_crossServer_timeNode:setVisible(true)
		else
			self.m_crossServer_timeNode:setVisible(false)
		end
	end
end

function CrossServerActivityIcon:touchEvent()

	if isFunOpenByKey("special_building_unlock") then
		local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","special_building",tostring(SPE_BUILD_HD),"open"))
		if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
			 CCCommonUtilsForLua:call("flyHint","","", getLang("169900", CC_ITOA(levelLimit)))
			return
		end
	end

	self.m_crossServer_tip:setVisible(false)
	require("game.crossThrone.CrossServerBattleManager"):signTomorrowTip()

	if CCCommonUtilsForLua:isFunOpenByKey("battlefield_activity_merge") then
		local view = Drequire("game.activityCenter.ActivityAndCrossServerView"):create(1)
		PopupViewController:call("addPopupInView", view)
	else
		if GlobalDataCtr.checkIsGreenServer() then
			local view = Drequire("game.activityCenter.ActivityListView_New"):create()
			PopupViewController:call("addPopupInView", view)
		else
			local view = Drequire("game.crossThrone.CrossServerListView"):create()
			PopupViewController:call("addPopupInView", view)
		end
	end
	LogController:sendUserBehaviorEvent("cityLeft", 1, "crossServer")
end

function CrossServerActivityIcon:onSceneChanged(sceneId)

	local islevelLimit = true 

     
	if isFunOpenByKey("special_building_unlock") then
		local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","special_building",tostring(SPE_BUILD_HD),"open"))
		if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
			islevelLimit = false
		end
	end

	self:setVisible(sceneId ~= SCENE_ID_WORLD and FunOpenController:isOpen(FUN_ICON_UI_CrossServer) and islevelLimit)
end

function CrossServerActivityIcon:updateEvent()
	if self:isVisible() then
		if self.initTime % 15 == 0 then
			self:update_CrossServer_Node()
		end

		if self.m_crossServerTime and self.m_crossServer_timeLabel then
			self.m_crossServerTime = math.max(0, self.m_crossServerTime-1)
			self.m_crossServer_timeLabel:setString(format_time(self.m_crossServerTime))
		end

		self.initTime = self.initTime+1
	end
end

return CrossServerActivityIcon