FestivalActivitiesNpcBoxByActId = class("FestivalActivitiesNpcBoxByActId",
	function()
		return cc.Layer:create()
	end
)
--FestivalActivitiesNpcBoxByActId.__index = FestivalActivitiesNpcBoxByActId


local FestivalActivitiesCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
local  nodeIconsTbl = {
	["57562"] = "game.FestivalActivities.Favorability.FavorabilityNodeIcons",
	["57563"] = "game.FestivalActivities.kingdomTrans.KingdomTransNodeIcons"

}

function FestivalActivitiesNpcBoxByActId:create(actId)
	
	local view = FestivalActivitiesNpcBoxByActId.new(actId)
	if view:initView()then
		return view
	end
	return nil
end
function FestivalActivitiesNpcBoxByActId:ctor(actId)
	-- body
	self.m_actId = actId 
	
end

function FestivalActivitiesNpcBoxByActId:initView()
	--点击区域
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
	self:setSwallowsTouches(true)

	self:setLocalZOrder(2000)
	local x = 813
	local y = 1337
	self:setPosition(cc.p(x, y))
	self:updateUI()
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))

	return true
end

function FestivalActivitiesNpcBoxByActId:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.activity.init")
	 registerScriptObserver(self, self.openNodeIcon, "FestivalActivitiesNpcBoxByActId_openIconNode")
end

function FestivalActivitiesNpcBoxByActId:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.activity.init")
	unregisterScriptObserver(self, "FestivalActivitiesNpcBoxByActId_openIconNode")
end

function FestivalActivitiesNpcBoxByActId:updateUI()
	--判断活动是否开启
    if FestivalActivitiesCtl:isActivityOpenById(self.m_actId) then
    		self.m_nodeBtn:removeAllChildren()
    		local jsonName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_json") 
    		local atlasName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_altas") 
    		local npc_skeleton_pos = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_skeleton_pos"),",")
    		local npc_position_longyi = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_position_longyi") ,",")
    		local npc_position_weijing = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_position_weijing") ,",")
    		local npc_position_dahe = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_position_dahe") ,",")
    		local npc_position_huaxia = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_position_huaxia"),",")
            --dump(jsonName,"jsonName---")
              --dump(atlasName,"atlasName---")

           if jsonName ~= "" and atlasName ~= "" then
           	    local downNode = cc.Node:create()
				self.m_nodeBtn:addChild(downNode)

				local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
				local json = rootPath .. jsonName .. ".json"
				local atlas = rootPath .. atlasName .. ".atlas"
				if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
					local animationObj = IFSkeletonAnimation:call("create", json, atlas)
					if animationObj then
						
						animationObj:setAnimation(0, "animation", true)
						if #npc_skeleton_pos >= 2 then
							local x = tonumber(npc_skeleton_pos[1])
							local y = tonumber(npc_skeleton_pos[2])
							animationObj:setPosition(cc.p(x, y))
						end
						self.m_nodeBtn:addChild(animationObj)
					end
				end

				local npc_particle_path = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_particle_path") 
                local npc_particle = string.split( CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_particle") ,"|")
                local npc_particle_pos = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_particle_pos"),"|")
                local npc_particle_level = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "npc_particle_level"),"|")

				local upNode = cc.Node:create()
				self.m_nodeBtn:addChild(upNode)

				local plistPath = rootPath .. npc_particle_path .. "/"
				for index, value in pairs(npc_particle) do
					local _particle = ParticleController:call("createParticleForLua", plistPath .. value)
		            if _particle then
		            	local pos = splitString(npc_particle_pos[index], ";")
		                _particle:setPosition(atoi(pos[1]), atoi(pos[2]))
		                if npc_particle_level[index] == "up" then
		                	upNode:addChild(_particle)
		                else
		                	downNode:addChild(_particle)
		                end
		            end 
				end
           end

			local x = 1140
			local y = 1450
			self.RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
			if self.RACE_TYPE == RACE_TYPE_LONG_YI and #npc_position_longyi >= 2 then
				x = tonumber(npc_position_longyi[1])
				y = tonumber(npc_position_longyi[2])
			elseif self.RACE_TYPE == RACE_TYPE_WEI_JING and #npc_position_weijing >= 2 then
				x = tonumber(npc_position_weijing[1])
				y = tonumber(npc_position_weijing[2])
			elseif self.RACE_TYPE == RACE_TYPE_DA_HE and #npc_position_dahe >= 2 then
				x = tonumber(npc_position_dahe[1])
				y = tonumber(npc_position_dahe[2])
			elseif self.RACE_TYPE == RACE_TYPE_HUA_XIA and #npc_position_huaxia >= 2 then
				x = tonumber(npc_position_huaxia[1])
				y = tonumber(npc_position_huaxia[2])
			end
		
			
			self:setPosition(cc.p(x, y))
			
			
		
	else

	  self:setVisible(false)
	end
	
end

function FestivalActivitiesNpcBoxByActId:onTouchBegan(x, y)
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if self:isVisible() and self.touchnodeAngel and isTouchInside(self.touchnodeAngel, x ,y) then
		return true
	end

	return false
end

function FestivalActivitiesNpcBoxByActId:onTouchEnded(x, y)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	 -- dump(self.m_actId,"FestivalActivitiesNpcBoxByActId:onTouchEnded")
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
        
          --活动是否开启
       if  FestivalActivitiesCtl:isActivityOpenById(self.m_actId) then
       	 
            if not nodeIconsTbl[self.m_actId] then
            	local festivalId = FestivalActivitiesCtl:getOpenFestivalId()
            	if festivalId ~= "" then
            		require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festivalId)

            	end 
            	
            else
            	Dprint("nodeIconsTbl[self.m_actId]",nodeIconsTbl[self.m_actId],self.m_actId)
            	local node =  Drequire(nodeIconsTbl[self.m_actId]):create(self.m_actId)		
				node:setPositionY(-24)
				self.iconNode:removeAllChildren()
				self.iconNode:addChild(node)

            end		

				-- 数据统计
			if isCrossServerNow() then
				LuaController:flyHint("", "", getLang("164891")) --跨服状态,不能开启
				return
			end

       else
       	  CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
			self:updateUI()
       end

		
	end
end



function FestivalActivitiesNpcBoxByActId:openNodeIcon(dict)
		 local actId = ""
		if dict then
			local data = dictToLuaTable(dict)
		    actId = data.actId
		end
	   if actId ~= "" and actId == self.m_actId and  FestivalActivitiesCtl:isActivityOpenById(actId) and nodeIconsTbl[actId]  then
	   	   local node =  Drequire(nodeIconsTbl[actId]):create(actId)		
			node:setPositionY(-24)
			self.iconNode:removeAllChildren()
			self.iconNode:addChild(node)

	   end

      

end


return FestivalActivitiesNpcBoxByActId





