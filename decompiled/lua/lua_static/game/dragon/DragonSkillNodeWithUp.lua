local DragonSkillNodeWithUp = class("DragonSkillNodeWithUp", function()
    return cc.Layer:create()
end)

DragonSkillNodeWithUp.__index = DragonSkillNodeWithUp

function DragonSkillNodeWithUp:create(param)
    local ret = DragonSkillNodeWithUp.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function DragonSkillNodeWithUp:init(param)
	--初始化界面
	MyPrint("DragonSkillNodeWithUp init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonSkillNodeWithUp.ccbi"

  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonSkillNodeWithUp loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)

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

	MyPrint("DragonSkillNodeWithUp m_skillId is "..param.skillUuid)
    self.m_skillUuid = param.skillUuid -- 技能uuid
    self.m_dragonUuid = param.dragonUuid --龙uuid 可能为nil
	self:setData()

	return true
end

function DragonSkillNodeWithUp:setData()
    MyPrint("DragonSkillNodeWithUp setData start")
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillUuid))
    if skillInfo == nil then
        MyPrint("DragonSkillNodeWithUp:setData skillInfo is nil")
        return
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", tostring(self.m_dragonUuid))
    if dragonInfo == nil then
        MyPrint("DragonSkillNodeWithUp:setData dragonInfo is nil")
        return
    end
    local skillItemId = skillInfo:call("getItemId")
    MyPrint("DragonSkillNodeWithUp:setData skillItemId is "..tostring(skillItemId))
    self.m_skillType = tonumber(CCCommonUtilsForLua:call("getPropById", skillItemId, "type"))
    MyPrint("DragonSkillNodeWithUp:setData m_skillType is "..tostring(self.m_skillType))
    local pic = skillInfo:call("getPic")
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
    local quality = skillInfo:call("getQuality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
    self.m_picNode:addChild(sprBg)
    self.m_picNode:addChild(spr)

    local index = skillInfo:call("getIndex")
    local dragonLevel = dragonInfo:call("getLevel")
    local unLockLevel = dragonInfo:call("getSkillUnlockLevel", index)
    local maxLevel = skillInfo:call("getMaxLv")
    local level = skillInfo:call("getLevel")
    self.m_level:setString(tostring(level))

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
        MyPrint("DragonSkillNodeWithUp:setData parPath is "..tostring(parPath))
        if parPath ~= "" then
            local particle = ParticleController:call("createParticle", parPath)
            self.m_picNode:addChild(particle)
            particle:setPosition(cc.p(-2, -2))
            particle:setContentSize(CCSize(9999, 9999))
            MyPrint("DragonSkillNodeWithUp:setData add particle")
        end
    end
    
    if dragonLevel < unLockLevel then
        self.m_lock:setVisible(true)
    else
        self.m_lock:setVisible(false)
    end

    if level >= maxLevel or CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_skill_levelup") == false or dragonLevel < unLockLevel then
        self.m_up:setVisible(false)
    else
        self.m_up:setVisible(true)
    end
end

function DragonSkillNodeWithUp:onTouchBegan(x, y)
    if touchInside(self.m_touchNode, x, y) then
        return true
    elseif touchInside(self.m_up, x, y) then
        return true
    end
    return false
end

function DragonSkillNodeWithUp:onTouchMoved(x, y)
end

function DragonSkillNodeWithUp:onTouchEnded(x, y)
    if touchInside(self.m_touchNode, x, y) then
        MyPrint("DragonSkillNodeWithUp:onTouchEnded self.m_skillType is "..tostring(self.m_skillType))
        if self.m_skillType == 2 then -- 特殊技能不能更换
            LuaController:flyHint("", "", getLang("164828"))
            return
        end
        if self.m_lock:isVisible() then
            LuaController:flyHint("", "", getLang("164831"))
            return
        end

        self:replaceSkill()
    elseif touchInside(self.m_up, x, y) and self.m_up:isVisible() then
        if self.m_lock:isVisible() then
            LuaController:flyHint("", "", getLang("164832"))
        else
            self:upSkill()
        end
    end
end

function DragonSkillNodeWithUp:replaceSkill()
    if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_skill_learn") == false then
        LuaController:flyHint("", "", getLang("164560"))
        return
    end
  
    local path = "game.dragon.DragonChangeSkillView"
    package.loaded[path] = nil
    require(path)
    PopupViewController:addPopupView(DragonChangeSkillView:create(self.m_skillUuid, self.m_dragonUuid))
end

function DragonSkillNodeWithUp:upSkill()
    if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_skill_levelup") == false then
        LuaController:flyHint("", "", getLang("164560"))
        return
    end

    local path = "game.dragon.DragonUpgradeSkillView"
    package.loaded[path] = nil
    require(path)
    PopupViewController:addPopupView(DragonUpgradeSkillView:create(self.m_skillUuid, self.m_dragonUuid))
end

return DragonSkillNodeWithUp