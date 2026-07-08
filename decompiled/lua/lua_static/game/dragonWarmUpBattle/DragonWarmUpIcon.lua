local DragonWarmUpIcon = class("DragonWarmUpIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function DragonWarmUpIcon.create(nodeSize, contentSize)
    if not CCCommonUtilsForLua:isFunOpenByKey("wa_arms_drill_field") then
        return false
    end

    local isDragonWarmUp = GlobalData:call("shared"):getProperty("isDragonWarmUp")
	if not isDragonWarmUp or GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE then
		return false
    end
    
    local view = DragonWarmUpIcon.new(nodeSize) --get Node
    Drequire("game.dragonWarmUpBattle.DragonWarmUpIcon_ui"):create(view)
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function DragonWarmUpIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)  
    -- self.ani:stopAllActions()
    self.nextGiftTime = 0
    self.rewardId = ""
    self.lock = false
    self:setVisible(false)

    return true
end

function DragonWarmUpIcon:updateEvent()
    if self.nextGiftTime == 0 then
        return
    end
    local now = getTimeStamp()
    if now <= self.nextGiftTime then
        self.ui.m_timeLabel:setString(format_time(self.nextGiftTime - now))
        self:setParticleVisible(false)
    else
        self.ui.m_timeLabel:setString(getLang("104974"))
        self:setParticleVisible(true)
    end
end


function DragonWarmUpIcon:touchEvent()  
    local now = getTimeStamp()
    if self.lock == false and self.nextGiftTime ~= 0 and self.rewardId ~= "" and now >= self.nextGiftTime then        
        DragonWarmUpManager:sendGetRewardCmd()
        self.lock = true
    else
        local view = Drequire("game.dragonWarmUpBattle.DragonWarmTimeRwdView"):create()
        PopupViewController:addPopupView(view)
    end
end


function DragonWarmUpIcon:onEnter(  )
    local function show(ref)
		self:updateIcon()
	end
	local handler = self:registerHandler(show)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.dragonWarmUpIcon.refresh")
end

function DragonWarmUpIcon:onExit(  )
    CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.dragonWarmUpIcon.refresh")
end

function DragonWarmUpIcon:updateIcon()
    local battleLimitInfo = DragonWarmUpManager:getBattleLimitInfo()
    self.nextGiftTime = battleLimitInfo.nextGiftTime or 0
    self.rewardId = battleLimitInfo.nextReward or "" 
    -- dump(self.nextGiftTime,"hxq nextTime is ")
    if self.nextGiftTime > 0 and self.rewardId ~= "" then
        self.nextGiftTime = self.nextGiftTime + 3 --3秒延迟处理
        self:setVisible(true)
        self.lock = false
        -- 加特效
        self:addParticle()
    else
        self.lock = true
        self:setVisible(false)
    end
end

function DragonWarmUpIcon:setParticleVisible(isVisible)
    self.ui.m_iconNode:setVisible(isVisible)
    self.ui.m_parNode:setVisible(isVisible)
end

function DragonWarmUpIcon:addParticle()
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_parNode:removeAllChildren()

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"
    local sprTbl = {
        spr1={bottom={"richangfulibaoxiang1fx1","richangfulibaoxiang1fx2"},top={"richangfulibaoxiang1_star"}}, 
        spr2={bottom={"richangfulibaoxiang2fx1", "richangfulibaoxiang2fx2"},top={"richangfulibaoxiang2_star","richangfulibaoxiang2fx4"}}, 
        spr3={bottom={"richangfulibaoxiang3fx1", "richangfulibaoxiang3fx2"}, top={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}}
    }

    for k,v in pairs(sprTbl.spr1) do
        if k == "bottom" then 
            for kb, vb in pairs(v) do
                local particle = ParticleController:call("createParticleForLua", rootPath..vb..".plist")
                if particle then 
                    self.ui.m_parNode:addChild(particle)
                end
            end
        elseif k == "top" then 
            for kt, vt in pairs(v) do
                local particle = ParticleController:call("createParticleForLua", rootPath..vt..".plist")
                if particle then 
                    self.ui.m_iconNode:addChild(particle)
                end
            end
        end 
    end
end

return DragonWarmUpIcon