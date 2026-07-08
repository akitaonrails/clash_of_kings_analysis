FestivalActivitiesNpcBox = class("FestivalActivitiesNpcBox",
	function()
		return cc.Layer:create()
	end
)
FestivalActivitiesNpcBox.__index = FestivalActivitiesNpcBox

local FestivalActivitiesCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()

function FestivalActivitiesNpcBox:create()
	local view = FestivalActivitiesNpcBox.new()
	if view:initView()then
		return view
	end
	return nil
end

function FestivalActivitiesNpcBox:initView()
	--点击区域

		dump("FestivalActivitiesNpcBoxfestivalId-0000---")
	self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(160, 160)
	self:addChild(self.touchnodeAngel)

	self.m_nodeBtn = cc.Node:create()
	self:addChild(self.m_nodeBtn)

	self.iconNode = cc.Node:create()
	self:addChild(self.iconNode)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)

	self:setLocalZOrder(2000)
	local x = 813
	local y = 1337
	self:setPosition(cc.p(x, y))
	self:updateUI()
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))

	return true
end

function FestivalActivitiesNpcBox:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.activity.init")
end

function FestivalActivitiesNpcBox:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.activity.init")
end

function FestivalActivitiesNpcBox:updateUI()
	local festivalId = FestivalActivitiesCtl:getOpenFestivalId()
	dump(festivalId,"FestivalActivitiesNpcBoxfestivalId----")
	if festivalId ~= "" then
		self:setVisible(true)
		local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
		CCLoadSprite:call("loadDynamicResourceByName", festivalConfig.dynamicRes)
		self.m_nodeBtn:removeAllChildren()

		--骨骼动画
		if festivalConfig.npc_json ~= "" and festivalConfig.npc_altas ~= "" then
			
			local downNode = cc.Node:create()
			self.m_nodeBtn:addChild(downNode)

			local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
			local json = rootPath .. festivalConfig.npc_json .. ".json"
			local atlas = rootPath .. festivalConfig.npc_altas .. ".atlas"
			if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
				
				local animationObj = IFSkeletonAnimation:call("create", json, atlas)
				if animationObj then
					local animationName =  festivalConfig.npc_spine_name == "" and "animation" or festivalConfig.npc_spine_name
					animationObj:setAnimation(0,  animationName, true)
					if #festivalConfig.npc_skeleton_pos >= 2 then

						local x = tonumber(festivalConfig.npc_skeleton_pos[1])
						local y = tonumber(festivalConfig.npc_skeleton_pos[2])
						animationObj:setPosition(cc.p(x, y))
					end
					self.m_nodeBtn:addChild(animationObj)
				end
			end

			local upNode = cc.Node:create()
			self.m_nodeBtn:addChild(upNode)

			local plistPath = rootPath .. festivalConfig.npc_particle_path .. "/"
			for index, value in pairs(festivalConfig.npc_particle) do
				local _particle = ParticleController:call("createParticleForLua", plistPath .. value)
	            if _particle then
	            	local pos = splitString(festivalConfig.npc_particle_pos[index], ";")
	                _particle:setPosition(atoi(pos[1]), atoi(pos[2]))
	                if festivalConfig.npc_particle_level[index] == "up" then
	                	upNode:addChild(_particle)
	                else
	                	downNode:addChild(_particle)
	                end
	            end
			end
		end

		if self.m_nodeBtn:getChildrenCount() == 0 then
			local iconFile = ""
			if festivalConfig then
				iconFile = festivalConfig.npc_icon .. ".png"
			end

			local icon = nil
			local sf = CCLoadSprite:call("getSF", iconFile)
			if sf then
				icon = CCLoadSprite:createSprite(iconFile)
			else
				icon = CCLoadSprite:createSprite("icon_equip.png")
			end
			if icon then
				if #festivalConfig.npc_icon_pos >= 2 then
					local x = tonumber(festivalConfig.npc_icon_pos[1])
					local y = tonumber(festivalConfig.npc_icon_pos[2])
					icon:setPosition(cc.p(x, y))
				end
				self.m_nodeBtn:addChild(icon)
			end
		end

		local x = 1140
		local y = 1450
		self.RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
		if self.RACE_TYPE == RACE_TYPE_LONG_YI and #festivalConfig.npc_position_longyi >= 2 then
			x = tonumber(festivalConfig.npc_position_longyi[1])
			y = tonumber(festivalConfig.npc_position_longyi[2])
		elseif self.RACE_TYPE == RACE_TYPE_WEI_JING and #festivalConfig.npc_position_weijing >= 2 then
			x = tonumber(festivalConfig.npc_position_weijing[1])
			y = tonumber(festivalConfig.npc_position_weijing[2])
		elseif self.RACE_TYPE == RACE_TYPE_DA_HE and #festivalConfig.npc_position_dahe >= 2 then
			x = tonumber(festivalConfig.npc_position_dahe[1])
			y = tonumber(festivalConfig.npc_position_dahe[2])
		elseif self.RACE_TYPE == RACE_TYPE_HUA_XIA and #festivalConfig.npc_position_huaxia >= 2 then
			x = tonumber(festivalConfig.npc_position_huaxia[1])
			y = tonumber(festivalConfig.npc_position_huaxia[2])
		elseif self.RACE_TYPE == RACE_TYPE_ARAB and #festivalConfig.npc_position_arab >= 2 then
			x = tonumber(festivalConfig.npc_position_arab[1])
			y = tonumber(festivalConfig.npc_position_arab[2])
		end
		self:setPosition(cc.p(x, y))
	else
		self:setVisible(false)
	end
end

function FestivalActivitiesNpcBox:onTouchBegan(x, y)
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if self:isVisible() and self.touchnodeAngel and isTouchInside(self.touchnodeAngel, x ,y) then
		return true
	end

	return false
end

function FestivalActivitiesNpcBox:onTouchEnded(x, y)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
		local festivalId = FestivalActivitiesCtl:getOpenFestivalId()
		if festivalId ~= "" then
			local showNodeIcon, actId = FestivalActivitiesCtl:isShowNodeIcon(festivalId)
			if showNodeIcon then
				local node = Drequire("game.FestivalActivities.Favorability.FavorabilityNodeIcons"):create(actId)

				

				node:setPositionY(-24)
				self.iconNode:removeAllChildren()
				self.iconNode:addChild(node)
			else
				require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festivalId)
			end
			LogController:sendUserBehaviorEvent("npc", 1, "festival")
			-- 数据统计
			if isCrossServerNow() then
				LuaController:flyHint("", "", getLang("164891")) --跨服状态,不能开启
				return
			end
			-- TODO
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
			self:updateUI()
		end
	end
end

return FestivalActivitiesNpcBox





