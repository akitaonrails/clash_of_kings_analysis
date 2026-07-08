

local AtlantisBossRaidSkillIcon = class("AtlantisBossRaidSkillIcon", cc.Layer)

function AtlantisBossRaidSkillIcon:create(skillId)
    local view = AtlantisBossRaidSkillIcon.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidSkillIcon_ui"):create(view, 0)
    if view:initView(skillId) then
        return view
    end
end

function AtlantisBossRaidSkillIcon:initView(skillId)
    self.skillId = skillId
    self:setAnchorPoint(0.5,0.5)
    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(skillId)
    local iconSpr = CCLoadSprite:createSprite(config.icon..".png")
    if iconSpr ~= nil then 
        iconSpr:setOpacity(50)
        iconSpr:setScale(0.9)
        self.ui.m_icon:addChild(iconSpr)
    end

    self.progressBar = cc.ProgressTimer:create(CCLoadSprite:createSprite(config.icon..".png"))
	self.progressBar:setType(kCCProgressTimerTypeRadial)
	self.progressBar:setPercentage(0)
    self.progressBar:setScale(0.9)
	-- self.progressBar:setRotation(-90)
    self.ui.m_icon:addChild(self.progressBar)


    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(false)
     registerScriptObserver(self, self.playSkill, "AtlantisBossRaid_PlaySkill")
    return true
end

function AtlantisBossRaidSkillIcon:playSkill()
	local data = RaidSystem.getInstance().skillData
    if data.skillId == self.skillId then 
        self:updateTime( tonumber(data.cdEndTime) )
    end
end

function AtlantisBossRaidSkillIcon:updateTime(cdEndTime)
    if self.leftTime~=nil and self.leftTime > 3 then return end
    self.leftTime = cdEndTime/1000 - getTimeStamp()
    if self.leftTime < 0 then 
        self.leftTime = 0
    end
    self.ui.m_name:setString(math.floor(self.leftTime).."s")
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end

    local action = cc.ActionFloat:create(self.leftTime,0, 100,function ( pro )
        self.progressBar:setPercentage(pro)
    end)
    self.progressBar:stopAllActions()
    self.progressBar:runAction(action)
    self.m_entry = scheduleLuaScriptFunc(self, self.updateView)
end

function AtlantisBossRaidSkillIcon:updateView()
    if self.leftTime==nil or self.leftTime <= 0 then 
        if self.m_entry ~= nil then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
            --dump("倒计时结束")
            CCSafeNotificationCenter:postNotification("AtlantisBossRaid_skill_cd_end")
        end
        return 
    end
    if self.leftTime < 0 then 
        self.leftTime = 0
    end
    self.ui.m_name:setString(math.floor(self.leftTime).."s")
    self.leftTime = self.leftTime - 1
end

function AtlantisBossRaidSkillIcon:onExit()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

function AtlantisBossRaidSkillIcon:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end
function AtlantisBossRaidSkillIcon:onTouchEnded(x,y)
    if self.touchPoint ~= nil and ccpDistance(self.touchPoint, ccp(x ,y)) < 10 then 
    	local view = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidSkillDes"):create(self.skillId)
	    PopupViewController:addPopupView(view)
    end
end

return AtlantisBossRaidSkillIcon