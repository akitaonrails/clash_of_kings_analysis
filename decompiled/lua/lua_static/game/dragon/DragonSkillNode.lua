local DragonSkillNode = class("DragonSkillNode", function()
    return cc.Layer:create()
end)

DragonSkillNode.__index = DragonSkillNode

function DragonSkillNode:create(param)
    local ret = DragonSkillNode.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function DragonSkillNode:init(param)
	--初始化界面
	MyPrint("DragonSkillNode init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonSkillNode.ccbi"

  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonSkillNode loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    nodeccb:registerScriptHandler(onNodeEvent)

	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

	MyPrint("DragonSkillNode m_skillId is "..param.skillId)
	self.m_skillId = param.skillId --技能配置id
    self.m_skillUuid = param.skillUuid -- 技能uuid
    self.m_dragonUuid = param.dragonUuid --龙uuid 可能为nil
    self.m_lockShow = param.lock -- 是否显示遮罩 显示遮罩时需要获取技能信息和龙信息
    self.m_select:setVisible(false)
	self:setData()

	return true
end

function DragonSkillNode:setData()
    MyPrint("DragonSkillNode setData start")
    local pic = CCCommonUtilsForLua:call("getIcon", self.m_skillId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
    local quality = CCCommonUtilsForLua:call("getPropById", self.m_skillId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
    self.m_picNode:addChild(sprBg)
    self.m_picNode:addChild(spr)

    self.m_lock:setVisible(false)
    if self.m_lockShow then
        if self.m_skillUuid == nil then
            MyPrint("DragonSkillNode:setData skillUuid is nil")
            return
        end

        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillUuid))
        if skillInfo == nil then
            MyPrint("DragonSkillNode:setData skillInfo is nil")
            return
        end
        local index = skillInfo:call("getIndex")

        if self.m_dragonUuid == nil then
            MyPrint("DragonSkillNode:setData dragonUuid is nil")
            return
        end

        local dragonInfo = DragonController:call("getDragonInfoByUuid", tostring(self.m_dragonUuid))
        if dragonInfo == nil then
            MyPrint("DragonSkillNode:setData dragonInfo is nil")
            return
        end

        if index ~= -1 then
            local dragonLevel = dragonInfo:call("getLevel")
            local unLockLevel = dragonInfo:call("getSkillUnlockLevel", index)
            if dragonLevel < unLockLevel then
                self.m_lock:setVisible(true)
            end

            local dragonBaseId = dragonInfo:call("getBaseId")
            local slotQuality = CCCommonUtilsForLua:call("getPropById", dragonBaseId, "skill_slot_quality")
            local slotQualityTbl = string.split(slotQuality, "|")
            MyPrint("DragonSkillNodeWithUp:setData slotQuality is "..tostring(slotQuality))
            MyPrint("DragonSkillNodeWithUp:setData index is "..tostring(index))
            if slotQualityTbl[index + 1] ~= nil then
                local slotQ = tonumber(slotQualityTbl[index + 1])
                MyPrint("DragonSkillNodeWithUp:setData slotQ is "..tostring(slotQ))
                local parPath = ""
                if slotQ == 3 then
                    parPath = "DragonSkill_1"
                elseif slotQ >= 4 then
                    parPath = "DragonSkill_0"
                end

                if parPath ~= "" then
                    local particle = ParticleController:call("createParticle", parPath)
                    self.m_picNode:addChild(particle)
                    particle:setPosition(cc.p(-2, -2))
                    particle:setContentSize(CCSize(9999, 9999))
                    MyPrint("DragonSkillNodeWithUp:setData add particle")
                end
            end
        end
    end
end

function DragonSkillNode:onEnter()
    self:register()
end

function DragonSkillNode:register()
    local function onHandleSelect( ref )
        if ref == nil then
            return;
        end

        -- ref = tolua.cast(ref, "CCString")
        local skillId = ref:getCString()
        local compareId = self.m_skillId
        if self.m_lockShow then
            compareId = self.m_skillUuid
        end
        if skillId == compareId then
            self.m_select:setVisible(true)
        else
            self.m_select:setVisible(false)
        end
    end
    t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onHandleSelect)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragon_skill_node_touched")
    MyPrint("HeroSkillView:onEnter registerScriptObserver")
end

function DragonSkillNode:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon_skill_node_touched")
end

function DragonSkillNode:onTouchBegan(x, y)
    if touchInside(self.m_touchNode, x, y)then
        return true
    end
    return false
end

function DragonSkillNode:onTouchMoved(x, y)
end

function DragonSkillNode:onTouchEnded(x, y)
    if touchInside(self.m_touchNode, x, y)then
        local postMsg = self.m_skillId
        if self.m_lockShow then
            postMsg = self.m_skillUuid
        end
        CCSafeNotificationCenter:call("postNotification", "dragon_skill_node_touched", CCString:create(postMsg))
    end
end

return DragonSkillNode