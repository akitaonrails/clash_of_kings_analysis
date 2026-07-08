local NewDragonSkillCell_New = class("NewDragonSkillCell_New", function()
        return cc.Layer:create()
    end
)
NewDragonSkillCell_New.__index = NewDragonSkillCell_New

local Drequire = Drequire
------------------------------------------ NewDragonSkillCell_New Start --------------------------------------------

function NewDragonSkillCell_New:create(idx)
	local view = NewDragonSkillCell_New.new()
    Drequire("game.NewDragon.NewDragonSkillCell_New_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function NewDragonSkillCell_New:initView()
    MyPrint("NewDragonSkillCell_New:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    return true
end

function NewDragonSkillCell_New:refreshCell(info, idx)
    self.uuid            = info.uuid
    self.rootView        = info.rootView
    self.clickArea       = info.clickArea
    self.dragonUuid      = info.dragonUuid
    self.boost_condition = info.boost_condition
    self.lock            = info.lock
    self.parent          = info.parent
    -- self.m_switch = true
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:callLater(dt) end, 0.2, false)
end

function NewDragonSkillCell_New:callLater(dt)
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end


    local skillInfo = DragonController:call("getDragonSkillInfoByUuid",  self.uuid)
    if skillInfo == nil then
        return
    end
    
    self.ui.m_yes:setVisible(false)
    self.ui.m_select:setVisible(true)
    if self.lock == 1 then 
        self.ui.m_yes:setVisible(true)
        self.ui.m_select:setVisible(false)
    end
    if self.rootView.selectSkill ~= nil and self.rootView.selectSkill[self.uuid] ~= nil then
        self.ui.m_yes:setVisible(true)
        self.ui.m_select:setVisible(false)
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
    local dataConfig = DragonController:call("getDragonDataConfig")
    local expEatPro = 1
    if #dataConfig >= 13 then
        expEatPro = tonumber(dataConfig[13])
    end
    local descDialog = "139281"
    local addSkillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    -- local addExp = addSkillInfo:call("getTotalExp")
    local descNum = tostring(addSkillInfo:call("getTotalExp") * expEatPro)
    -- MyPrint("qqqqqqqqqq",descNum)
    str ="<s 15><c b8ac84ff>"..str..getLang(descDialog, tostring(descNum))
    -- self.ui.m_desLabel:setString(str)

    local dateLabel = IFHyperlinkText:call("create",str,cc.size(300,0))
    if dateLabel ~= nil then 
        self.ui.m_label_base:addChild(dateLabel)
        dateLabel:setAnchorPoint(cc.p(0,1))
    end

    
end

-- function NewDragonSkillCell_New:switchChange( params )
--     local tbl = dictToLuaTable(params)
--     Dprint('abcddde NewDragonSkillCell_New:switchChange',tbl.type)
--     if tonumber(tbl.type) == 1 then 
--         self.m_switch = true
--     elseif tonumber(tbl.type) == 2 then
--         self.m_switch = false
--     end
-- end

function NewDragonSkillCell_New:onEnter()
    -- registerScriptObserver(self, self.switchChange, "on_click_upgrade_switch")
    -- registerScriptObserver(self, self.switchChange, "on_click_skill_change_switch")
end

function NewDragonSkillCell_New:onExit()
    -- unregisterScriptObserver(self, "on_click_upgrade_switch")
    -- unregisterScriptObserver(self, "on_click_skill_change_switch")
end

function NewDragonSkillCell_New:onTouchBegan(x, y)
    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_select, x, y) and self.parent and self.parent:isVisible() then
        return true
    end
end

function NewDragonSkillCell_New:onTouchMoved(x, y)
end

function NewDragonSkillCell_New:onTouchEnded(x, y)
    if touchInside(self.clickArea, x, y) and touchInside(self.ui.m_select, x, y) and self.parent and self.parent:isVisible() then
        if self.ui.m_yes:isVisible() then
            self.ui.m_yes:setVisible(false)
            self.ui.m_select:setVisible(true)
            CCSafeNotificationCenter:postNotification("dragonSkill_cell_deselect", CCString:create(self.uuid))
        else
            self.ui.m_yes:setVisible(true)
            self.ui.m_select:setVisible(false)
            CCSafeNotificationCenter:postNotification("dragonSkill_cell_select", CCString:create(self.uuid))
        end
    end
end

return NewDragonSkillCell_New







