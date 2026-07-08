local DragonSkillCell_New = class("DragonSkillCell_New", function()
        return cc.Layer:create()
    end
)
DragonSkillCell_New.__index = DragonSkillCell_New

local Drequire = Drequire
------------------------------------------ DragonSkillCell_New Start --------------------------------------------

function DragonSkillCell_New:create(idx)
	local view = DragonSkillCell_New.new()
    Drequire("game.NewDragon.DragonSkillCell_New_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonSkillCell_New:initView()
    MyPrint("DragonSkillCell_New:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    return true
end

function DragonSkillCell_New:refreshCell(info, idx)
    self.uuid            = info.uuid
    self.rootView        = info.rootView
    self.clickArea       = info.clickArea
    self.dragonUuid      = info.dragonUuid
    self.boost_condition = info.boost_condition
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:callLater(dt) end, 0.2, false)
end

function DragonSkillCell_New:callLater(dt)
     if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end


    local skillInfo = DragonController:call("getDragonSkillInfoByUuid",  self.uuid)
    if skillInfo == nil then
        return
    end
    
    self.ui.m_yes:setVisible(false)
    if self.rootView.selectSkill ~= nil and self.rootView.selectSkill[self.uuid] ~= nil then
        self.ui.m_yes:setVisible(true)
    end
    if self.ui.m_label_base ~= nil then 
        self.ui.m_label_base:removeAllChildren()
    end
   
    local skillItemId = skillInfo:call("getItemId")
    MyPrint("DragonSkillNodeWithUp:setData skillItemId is "..tostring(skillItemId))
    local pic = CCCommonUtilsForLua:call("getIcon", skillItemId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 70, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillItemId, "quality")
    local index = skillInfo:call("getIndex")
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 70, true)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(sprBg)
    self.ui.m_picNode:addChild(spr)

    local str_boost_condition = ""
    if self.boost_condition ~= "" then 
        str_boost_condition = "<c F9AD29ff>".."(".._lang("139246")..")".."<c ffe6afff>"
    end
    local str = CCCommonUtilsForLua:call("getNameById", skillItemId).." Lv."..tostring(skillInfo:call("getLevel"))..str_boost_condition.."\n"
    local descDialog = CCCommonUtilsForLua:call("getPropById", skillItemId, "desc")
    local descNum = DragonController:getDragonSkillDescValue(skillItemId, skillInfo:call("getLevel"))
    str ="<s 15><c ffe6afff>"..str..getLang(descDialog, tostring(descNum))
    -- self.ui.m_desLabel:setString(str)

    local dateLabel = IFHyperlinkText:call("create",str,cc.size(300,0))
    if dateLabel ~= nil then 
        self.ui.m_label_base:addChild(dateLabel)
        dateLabel:setAnchorPoint(cc.p(0,1))
    end
    
end

function DragonSkillCell_New:setSelect(ref)
    if ref == nil then
        return
    end

    local skillUuid = ref:getCString()
    if skillUuid == self.uuid then
        self.ui.m_yes:setVisible(true)
    end
end

function DragonSkillCell_New:setDeSelect(ref)
    if ref == nil then
        return
    end

    local skillUuid = ref:getCString()
    if skillUuid == "all" then
        self.ui.m_yes:setVisible(false)
    end
end

function DragonSkillCell_New:onEnter()
    registerScriptObserver(self, self.setSelect, "dragonSkill_cell_change")
    registerScriptObserver(self, self.setDeSelect, "dragonSkill_cell_deselect")
end

function DragonSkillCell_New:onExit()
    unregisterScriptObserver(self, "dragonSkill_cell_change")
    unregisterScriptObserver(self, "dragonSkill_cell_deselect")
end

function DragonSkillCell_New:onTouchBegan(x, y)
    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_select, x, y) then
        return true
    end
end

function DragonSkillCell_New:onTouchMoved(x, y)
end

function DragonSkillCell_New:onTouchEnded(x, y)
    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_select, x, y) then
        if self.ui.m_yes:isVisible() then
            self.ui.m_yes:setVisible(false)
            CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_deselect", CCString:create(self.uuid))
        else
            CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_select", CCString:create(self.uuid))
        end
    end
end

return DragonSkillCell_New







