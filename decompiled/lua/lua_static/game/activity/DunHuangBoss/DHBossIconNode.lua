local DHBossIconNode = class("DHBossIconNode", Drequire("game.UIComponent.CommonTouchScaleNode"))

function DHBossIconNode.create(nodeSize, contentSize)
   
     local controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()
     dump("DHBossIconNode1.create-----------")
    if  not controller:checkOpen() then
        return false
    end
    CCLoadSprite:call("loadDynamicResourceByName", "DunHuangBoss_face")
    dump("DHBossIconNode.create-----------")
    local view = DHBossIconNode.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then --设置view的尺寸属性
        return view
    end

    return false
end

function DHBossIconNode:initView(nodeSize, contentSize) --view初始化函数
    
    self.controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()

    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width * 0.5, nodeSize.height * 0.5)
    bg:setScale(0.8)
    self:addChild(bg)
    -- CCLoadSprite:call("loadDynamicResourceByName", "VampireBoss_face")
    local sprBg = getSafeSprite("duanhuangboss-icon.png", "dragonBattleBtn.png")
    if sprBg then
        sprBg:setPosition(cc.p(nodeSize.width * 0.5, nodeSize.height * 0.5))
        sprBg:setScale(0.8)
        self:addChild(sprBg)
    end
    
    self.m_lbTime = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    if self.m_lbTime then
        self.m_lbTime:setColor(cc.c3b(255, 195, 90))
        self.m_lbTime:setPosition(cc.p(nodeSize.width * 0.5, 5))
        self:addChild(self.m_lbTime)
     --   self.m_lbTime:setString("敦煌boss") 
        self:initTimer()
    end
    --self:setVisible(false)

    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        -- body
        self:setVisible(true)
    else 
        self:setVisible(false)
    end
    return true
end


function DHBossIconNode:initTimer()  --计时器
    
    self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    
	local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.controller.activityId)

	if not self.v_scheduleId and endTime > getTimeStamp() then

		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime(dt)
    end
end

function DHBossIconNode:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end




function DHBossIconNode:updateTime(dt)
	
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
	end

	
	if self.m_leftTime <= 0 then
		if self.controller:checkOpen() then
			local now = getWorldTime()
			local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.controller.activityId)
			if startTime <= now and now < endTime then -- 进行中
				self.m_leftTime = endTime - now
				self.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
			elseif startTime < endTime and endTime <= now then -- 已结束
				self.m_lbTime:setString(getLang("4249604"))
				self:closeSchedule()
			else -- 未开始或者没有数据
				local langId = self.date or "4249603"
				self.m_lbTime:setString(getLang(langId))
				self:closeSchedule()
			end
		else -- 未开启
			self.m_lbTime:setString(getLang("4249603"))
			self:closeSchedule()
		end
	end

	
end

function DHBossIconNode:onEnter()
    registerScriptObserver(self, self.touchEventAction, "MSG_DHBOSS_OPENVIEW")
    registerScriptObserver(self, self.touchEvent, "MSG_DHBOSS_NOACTION_OPENVIEW")
end


function DHBossIconNode:onExit()
    -- body
    unregisterScriptObserver(self,"MSG_DHBOSS_OPENVIEW")
    unregisterScriptObserver(self,"MSG_DHBOSS_NOACTION_OPENVIEW")
    self:closeSchedule()
end

function DHBossIconNode:onCleanup()
    -- dump(" DHBossIconNode:onCleanup ~~~~")
end

function DHBossIconNode:checkVisible()
end

function DHBossIconNode:updateEvent()
end

function DHBossIconNode:onSceneChanged(sceneId)

    Dprint("DHBossIconNode:onSceneChanged = ",sceneId)
    self.sceneId = sceneId
    if sceneId == SCENE_ID_WORLD then

        if self.controller:checkOpen() then
            -- body
            self:setVisible(true)
        else 
            self:setVisible(false)
        end 

       
    else
        self:setVisible(false)
    end
end



function DHBossIconNode:touchEventAction()

    --这里缩放动画先注释掉 由
  --  self.controller:sendDHBossData(true)
    local action = cc.Sequence:create(cc.ScaleTo:create(0.1,1.2),cc.ScaleTo:create(0.1,1), cc.CallFunc:create(function ()
        if not CCLoadSprite:call("loadDynamicResourceByName", "DunHuangBoss_face")  then
            -- body
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"))
            return 	   
        end
        self.controller:sendDHBossData(true)
        LogController:postEventLog("dhBoss_openView", {TIME=getWorldTime(),ActId= self.controller.activityId})
    end))

    self:runAction(action) 
    
     --

end

function DHBossIconNode:touchEvent()
    if not CCLoadSprite:call("loadDynamicResourceByName", "DunHuangBoss_face")  then
		-- body
		   CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"))
		   return 	   
	end
    self.controller:sendDHBossData(true)
    LogController:postEventLog("dhBoss_openView", {TIME=getWorldTime(),ActId= self.controller.activityId})
end


return DHBossIconNode
