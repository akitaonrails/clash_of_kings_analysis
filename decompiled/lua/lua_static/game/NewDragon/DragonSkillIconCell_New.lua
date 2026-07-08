local DragonSkillIconCell_New = class("DragonSkillIconCell_New", function()
        return cc.Layer:create()
    end
)
DragonSkillIconCell_New.__index = DragonSkillIconCell_New

local Drequire = Drequire
------------------------------------------ DragonSkillIconCell_New Start --------------------------------------------

function DragonSkillIconCell_New:create(idx)
	local view = DragonSkillIconCell_New.new()
    Drequire("game.NewDragon.DragonSkillIconCell_New_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonSkillIconCell_New:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    return true
end

function DragonSkillIconCell_New:refreshCell(info, idx)
    self.info = info
    self.uuid = self.info.uuid
    self.rootView = self.info.rootView
    self.dragonUuid = self.info.dragonUuid
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:callLater(dt) end, 0.3+ idx * 0.05, false)
end

function DragonSkillIconCell_New:callLater(dt)

    self.ui.m_baseNode:setScale(0.8)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    if dragonInfo == nil then
        return
    end
    local dragonLevel = dragonInfo:call("getLevel")

    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.info.uuid)
    if skillInfo == nil then
        return
    end
    
    local skillItemId = skillInfo:call("getItemId")
    MyPrint("DragonSkillIconCell_New:refreshCell skillItemId is "..tostring(skillItemId))
    local pic = CCCommonUtilsForLua:call("getIcon", skillItemId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 99, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillItemId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 99, true)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(sprBg)
    self.ui.m_picNode:addChild(spr)

    local index = skillInfo:call("getIndex")
    if self.rootView.curSkill == "" and index == 0 then
        self.rootView.curSkill = self.uuid
        CCSafeNotificationCenter:call("postNotification", "dragonSkillIconCell_selected", CCString:create(self.uuid))
        MyPrint("DragonSkillIconCell_New:refreshCell postNotification")
    end

    self.ui.m_unlock:setVisible(false)
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
    if dragonLevel < skillUnlockLevel then
        self.ui.m_unlock:setVisible(true)
    end

    if self.uuid == self.rootView.curSkill then
        self.ui.m_baseNode:setScale(1.0)
        self.ui.m_lock:setVisible(false)
    end

    local parPath = "DragonSkill_1"
    if idx == 5 then
        parPath = "DragonSkill_0"
    else
        parPath = "DragonSkill_1"
    end
    if parPath ~= "" then
        local particle = ParticleController:call("createParticle", parPath)
        self.ui.m_picNode:addChild(particle)
        particle:setPosition(cc.p(-2, -2))
        particle:setContentSize(CCSize(9999, 9999))
    end

    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function DragonSkillIconCell_New:setSelect(ref)
    MyPrint("DragonSkillIconCell_New:setSelect")
    if ref == nil then
        return
    end

    local skillUuid = ref:getCString()
    MyPrint("DragonSkillIconCell_New:setSelect skillUuid is "..skillUuid)
    MyPrint("DragonSkillIconCell_New:setSelect self.uuid is "..self.uuid)
    if skillUuid == self.uuid then
        self.ui.m_baseNode:setScale(1.0)
        self.ui.m_lock:setVisible(false)
    else
        self.ui.m_baseNode:setScale(0.8)
        self.ui.m_lock:setVisible(true)
    end
end

function DragonSkillIconCell_New:onEnter()
    registerScriptObserver(self, self.setSelect, "dragonSkillIconCell_selected")
end

function DragonSkillIconCell_New:onExit()
    unregisterScriptObserver(self, "dragonSkillIconCell_selected")
end

function DragonSkillIconCell_New:onTouchBegan(x, y)
    if touchInside(self.ui.m_touch, x, y) then
        return true
    end
    return false
end

function DragonSkillIconCell_New:onTouchMoved(x, y)
end

function DragonSkillIconCell_New:onTouchEnded(x, y)
    if touchInside(self.ui.m_touch, x, y) then
        MyPrint("DragonSkillIconCell_New:onTouchEnded self.uuid is "..self.uuid)
        self.ui.m_baseNode:setScale(1.0)
        self.ui.m_lock:setVisible(false)
        CCSafeNotificationCenter:call("postNotification", "dragonSkillIconCell_selected", CCString:create(self.uuid))
    end
end

return DragonSkillIconCell_New







