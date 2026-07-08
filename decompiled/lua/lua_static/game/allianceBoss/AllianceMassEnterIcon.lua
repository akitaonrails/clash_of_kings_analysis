-- 联盟集结入口按钮
local AllianceMassEnterIcon = class("AllianceMassEnterIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function AllianceMassEnterIcon.create(nodeSize, contentSize)
    
    local view = AllianceMassEnterIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function AllianceMassEnterIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)
    self:addChild(bg)
    
    --头像
    self.m_icon = getSafeSprite("crossThroneEnum5.png", "allianceWar.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    self.m_icon:setScale(0.8)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    local aniNode = cc.Node:create()
    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(nodeSize.width * 0.5, nodeSize.height * 0.5)) 
			aniNode:addChild(particle)
		end
	end
    self:addChild(aniNode)

    self.sceneId = SceneController:call("getCurrentSceneId")
    self:setVisible(false)
    return true
end


function AllianceMassEnterIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(1, function()
        self:refreshTimeCounter()
    end)
end

function AllianceMassEnterIcon:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function AllianceMassEnterIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
end

function AllianceMassEnterIcon:refreshTimeCounter()
    local showMass = cc.UserDefault:getInstance():getBoolForKey(string.format("%s_ActBossShowAllianceMass", PlayerInfoController:getUid()), false)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local attPveTeam, attPvpTeam, defPveTeam, defPvpTeam = 0, 0, 0, 0
    if allianceInfo then
        attPveTeam = allianceInfo:getProperty("attPveTeam")
        attPvpTeam = allianceInfo:getProperty("attPvpTeam")
        defPveTeam = allianceInfo:getProperty("defPveTeam")
        defPvpTeam = allianceInfo:getProperty("defPvpTeam")
    end
    
    if playerInfo:call("isInAlliance") 
    and ((attPvpTeam > 0 
            or defPvpTeam > 0) 
        or (showMass 
            and (attPveTeam > 0 
                or defPveTeam > 0)))then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function AllianceMassEnterIcon:touchEvent()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceWarView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

return AllianceMassEnterIcon
