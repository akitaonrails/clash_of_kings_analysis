local FestivalActivitiesIcon = class("FestivalActivitiesIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local FestivalActivitiesCtl = nil

function FestivalActivitiesIcon.create(nodeSize, contentSize)
	local view = FestivalActivitiesIcon.new(nodeSize)
	if view:initView(nodeSize, contentSize) then
		return view
	end
end

function FestivalActivitiesIcon:addBgIcon()
	local nodeSize = self:getContentSize()
	local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
	self.m_nodeBtn:addChild(bg)
end

function FestivalActivitiesIcon:initView(nodeSize, contentSize)
    self.request = false
	FestivalActivitiesCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	self:setContentSize(nodeSize)

	self.m_nodeBtn = cc.Node:create()
	self:addChild(self.m_nodeBtn)
	self:addBgIcon()

	-- 红点 begin

	self.m_redDotNode = cc.Node:create()
	self.m_redDotNode:setPosition(cc.p(72, 72))
	self:addChild(self.m_redDotNode, 1)

	local redDotSprite = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
	redDotSprite:setScale(0.5)
	self.m_redDotNode:addChild(redDotSprite)

	self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0, 0))
	self.m_redDotNode:addChild(self.m_redDotLabel)

	-- 红点 end

	self:updateUI()
	self:updateRedDot()

	return true
end

function FestivalActivitiesIcon:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.activity.init")
	local function callback2(ref)
		self:updateRedDot()
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
end

function FestivalActivitiesIcon:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.activity.init")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
end

function FestivalActivitiesIcon:updateUI()
	local festivalId = FestivalActivitiesCtl:getOpenFestivalId()
	if FunOpenController:isOpen(FUN_ICON_UI_Active) and festivalId ~= "" and FunOpenController:isShow("act_theme") then
		self:setVisible(true)
		self.m_nodeBtn:removeAllChildren()
		self:addBgIcon()

		local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
		local tblRes = string.split(festivalConfig.dynamicRes,";")
		if tblRes and #tblRes >= 1 then 
			for k,res in pairs(tblRes) do 
				CCLoadSprite:call("loadDynamicResourceByName", res)
			end
		end

		local coutryConfig = FestivalActivitiesCtl:getCountryAnimationConfig()
		if coutryConfig then
		--加载新资源	 
			CCLoadSprite:call("loadDynamicResourceByName", coutryConfig.dynamicRes)
		end
		-- 提前请求活动数据以显示小红点 只请求一次
		if self.request == false then
			local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
			festivalCmdHelper:reqOpenFestivalData()
			self.request = true
		end

		if festivalConfig then
			local nodeSize = self:getContentSize()
			local defautIconFile = "new_iconBg.png"
			local  isUseDefaultIcon  = true		   
		   local icon = coutryConfig == nil and festivalConfig.icon or coutryConfig.icon
			for _, v in pairs(icon) do
				local iconFile = v .. ".png"
				local sf = CCLoadSprite:call("getSF", iconFile)
				if sf then
					local icon = CCLoadSprite:createSprite(iconFile)
					icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
					if iconFile == defautIconFile then
						icon:setScale(0.8)
					end
					self.m_nodeBtn:addChild(icon)
					isUseDefaultIcon = false
				end
			end

			--添加spine动画
			--local iconSpine = festivalConfig.iconSpine
			local iconSpine = coutryConfig == nil and festivalConfig.iconSpine or coutryConfig.iconSpine
			if iconSpine and #iconSpine > 3 then
				local animation = self:createAnimation(iconSpine[1],iconSpine[2],iconSpine[3])
				if animation then
					self.m_nodeBtn:addChild(animation)
					local pos = string.split(iconSpine[4],",")
                    if #pos > 1  then
                    	animation:setPosition(pos[1], pos[2])
                    	if iconSpine[5] then
                    		animation:setScale(tonumber(iconSpine[5]))
                    	end
                    	
                    end
                    isUseDefaultIcon = false
					
				end				
			end

			if isUseDefaultIcon then
              
				local sf = CCLoadSprite:call("getSF", "ativity_icon_beiyong.png")			
				if not sf then	
				    CCLoadSprite:call("doResourceByCommonIndex", 506, true)
				end
				local  defaultIcon = CCLoadSprite:createSprite("ativity_icon_beiyong.png")			
				self.m_nodeBtn:addChild(defaultIcon)
				defaultIcon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
				defaultIcon:setScale(0.95)
			end

			local function delayBack( ... )
				local rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
				local iconParticle = coutryConfig  == nil and  festivalConfig.iconParticle or coutryConfig.iconParticle

				for index, value in ipairs(iconParticle) do
					local filePath = rootPath .. value .. ".plist"
					if not cc.FileUtils:getInstance():isFileExist(filePath) then
						filePath = rootPath .. "skinparticle/" .. value .. ".plist"
					end
					local par = ParticleController:call("createParticleForLua", filePath)
					if par then
						local iconParticlePos = coutryConfig  == nil and  festivalConfig.iconParticlePos or coutryConfig.iconParticlePos
						local pos = splitString(iconParticlePos[index], ";")
						if table.getn(pos) == 2 then
							par:setPosition(nodeSize.width*0.5 + atoi(pos[1]), nodeSize.height*0.5 + atoi(pos[2]))
						else
							par:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
						end
						self.m_nodeBtn:addChild(par)
					end 
				end
			end
			local delay = cc.DelayTime:create(1.0)
			local dealyFunc = cc.CallFunc:create(delayBack)
			local seq = cc.Sequence:create(delay, dealyFunc)
			self.m_nodeBtn:stopAllActions()
			self.m_nodeBtn:runAction(seq)
		end
	else
		self:setVisible(false)
	end
	if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE or isCrossServerNow()then
        self:setVisible(false)
    end
end

function FestivalActivitiesIcon:touchEvent()
	local festivalId = FestivalActivitiesCtl:getOpenFestivalId()
	if festivalId ~= "" then
		-- 数据统计
		require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festivalId)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
		self:updateUI()
	end
	LogController:sendBiEvent("PressFestivalActivitiesIcon")
	LogController:sendUserBehaviorEvent("right", 1, "festivalActivity")
end

function FestivalActivitiesIcon:updateRedDot()
	local redDotNum = 0
	-- 计算 红点 数量
	local festivalId = FestivalActivitiesCtl:getOpenFestivalId()
	if festivalId ~= "" then
		local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
		local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
		for _, v in pairs(festivalConfig.activity_id or {}) do
			local activityType = FestivalActivitiesCtl:getActivityTypeById(v)
			local activityCtl = festivalCmdHelper:getActivityControllerByType(activityType)
			if FestivalActivitiesCtl:isActivityOpenById(v) and activityCtl and activityCtl.getRedDotNum then
				redDotNum = redDotNum + activityCtl:getRedDotNum(v, activityType)
			end
		end
	end
	-- 更新 UI
	if redDotNum > 0 then
		self.m_redDotNode:setVisible(true)
		self.m_redDotLabel:setString(tostring(redDotNum))
	else
		self.m_redDotNode:setVisible(false)
	end
end

function FestivalActivitiesIcon:createAnimation( fileName,josnName,aniName )
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

	local json = rootPath .. josnName
	local atlas = rootPath .. fileName

	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then          
			animationObj:setAnimation(0, aniName, true)
			return animationObj
		end
	end

	return nil
end

function FestivalActivitiesIcon:onSceneChanged(sceneId)
	Dprint('UiCompoentLuaLayer FestivalActivitiesIcon:onSceneChanged')
	if self:isVisible() == false then
		self:updateUI()
	end
	-- 砍价王 分享功能 -- 切换场世界地图后
	if sceneId == SCENE_ID_WORLD then
		if FestivalActivitiesCtl:isActivityOpenById(57619) then
			require("game.FestivalActivities.BargainKing.BargainKingController").getInstance():startShareCmdOnChangeWorldMap()
		end
	end
end

return FestivalActivitiesIcon
