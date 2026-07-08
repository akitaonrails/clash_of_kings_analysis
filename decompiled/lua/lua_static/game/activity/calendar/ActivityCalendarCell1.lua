local ActivityCalendarCell1 = class("ActivityCalendarCell1", cc.TableViewCell)

function ActivityCalendarCell1:create()
    local cell = ActivityCalendarCell1.new()
    return cell
end

function ActivityCalendarCell1:ctor()
    Drequire("game.activity.calendar.ActivityCalendarCell1_ui"):create(self, 0)
end

function ActivityCalendarCell1:refreshCell(info, idx)
    self.info = info

    local slots = splitString(info.date, ";")
    self.ui.m_dayTxt:setString(string.lstrip(slots[2],'0') .. "." .. slots[3])
    self.ui.m_weekDayTxt:setString(ActivityCalendarCtrlInst:getWeekdayDesc(slots[4]))
    self.ui.m_highBg:setVisible(idx == 0)
    -- local actId = info.actId
    -- local bg = "calendar_green"
    -- if actId == "57002" or actId == "57337" or actId == "57338" then
    --     bg = "calendar_blue"
    -- elseif actId == "57155" then
    --     bg = "calendar_red"
    -- end

    -- local bgIcon = CCLoadSprite:createSprite(bg .. ".png")
    -- self.ui.m_bgNode:removeAllChildren()
    -- self.ui.m_bgNode:addChild(bgIcon)
    
    -- self.ui.m_iconNode:removeAllChildren()
    -- local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "name"))
    -- local icon = "calendar_" .. actId
    -- if actId == "57000" then
    --     icon = "Ativity_iconLogo_1"
    -- elseif actId == "57337" then
    --     icon = "Ativity_iconLogo_16"
    -- elseif actId == "57338" then
    --     icon = "Ativity_iconLogo_17"
    --     name = getLang("103961")
    -- elseif actId == "57002" then
    --     icon = "Ativity_iconLogo_3"
    --     name = getLang("133003", getLang("4249831"))
    -- elseif actId == "57155" then
    --     icon = "Ativity_iconLogo_18"
    -- elseif actId == "57386" then
    --     icon = "Ativity_iconLogo_12"
    -- end 
    
    -- local iconSp = CCLoadSprite:createSprite(icon .. ".png")
    -- self.ui.m_iconNode:addChild(iconSp)
    -- CCCommonUtilsForLua:call("setSpriteMaxSize", iconSp, 94, true)
    -- self.ui.m_actTitle:setString(name)

    -- self:setIdx(idx)

    -- if info.selectCb(self) then
    --    self:select()
    -- else
    --     self:unSelect()
    -- end

    -- if info.newCb and info.newCb(actId) then
    --     self.ui.m_newIcon:setVisible(true)
    --     self.ui.m_newIcon:stopAllActions()
    --     local fadeout = cc.FadeOut:create(0.8)
    --     local fadein = cc.FadeIn:create(0.8)
    --     local delay = cc.DelayTime:create(0.8)
    --     local seq = cc.Sequence:create(fadeout, fadein, delay)
    --     self.ui.m_newIcon:runAction(cc.RepeatForever:create(seq))
    -- else
    --     self.ui.m_newIcon:setVisible(false)
    -- end
end

function ActivityCalendarCell1:runAnimation(para)
    -- local finalEnum = dictToLuaTable(para)
    -- local pos = finalEnum[self.info.actId]
    -- if pos then
    --     local moveTo = cc.MoveTo:create(1, ccp(pos * 135, 0))
    --     self:stopAllActions()
    --     self:runAction(moveTo)
    -- end
end

function ActivityCalendarCell1:onEnter()
    registerScriptObserver(self, self.runAnimation, "calendar.runAnimation")
end

function ActivityCalendarCell1:onExit()
    unregisterScriptObserver(self, "calendar.runAnimation")
end

function ActivityCalendarCell1:select()
    self.ui.m_iconNode:setScale(1.2)
    self.ui.m_bgNode:setScale(1.2)
end

function ActivityCalendarCell1:unSelect()
    self.ui.m_iconNode:setScale(1.0)
    self.ui.m_bgNode:setScale(1.0)
end

function ActivityCalendarCell1:getActId()
    return self.info.actId
end

return ActivityCalendarCell1