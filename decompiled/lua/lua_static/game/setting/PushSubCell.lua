--[[
    PushSubCell
    消息通知界面每条设置Cell
]]

local PushSubCell = class("PushSubCell", cc.Layer)

function PushSubCell:create(idx)
    local view = PushSubCell.new()
    Drequire("game.setting.PushSubCell_ui"):create(view)
    view:initView()
    return view
end

function PushSubCell:onEnter()

end

function PushSubCell:onExit()

end

function PushSubCell:initView()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    return true
end

function PushSubCell:refreshCell(setting, idx)
    self.m_setting = setting
    self:refreshView()
end

function PushSubCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if isTouchInside(self.ui.m_touchBtnBg, x, y) or (self.ui.m_soundOffSpr:isVisible() and isTouchInside(self.ui.m_soundOffSpr, x, y)) or (self.ui.m_soundOnSpr:isVisible() and isTouchInside(m_soundOnSpr, x, y)) then
        return true
    end

    return false
end

function PushSubCell:onTouchEnded(x, y)
    local status = self.m_setting:getProperty("status")
    if self.ui.m_soundOffSpr:isVisible() and isTouchInside(self.ui.m_soundOffSpr, x, y) and status == 1 then -- 打开音效 (推送通知打开的情况下才能打开)
        self.m_setting:setProperty("sound", 1)
    elseif self.ui.m_soundOnSpr:isVisible() and isTouchInside(self.ui.m_soundOnSpr, x, y) then  -- 关闭音效
        self.m_setting:setProperty("sound", 0)
    else
        if status == 0 then  -- 打开
            self.m_setting:setProperty("status", 1)
            self.m_setting:setProperty("sound", 1)
            status = 1
        elseif status==1 then  -- 关闭
            self.m_setting:setProperty("status", 0)
            self.m_setting:setProperty("sound", 0)
            status = 0
        else
            return
        end

        -- ECGNativeCocos2dx::changePushStatus(m_info->type, m_info->status);
        GlobalData:call("changePushSettingStatus", self.m_setting:getProperty("type"), status)
    end
    
    self:refreshView()

    local type = self.m_setting:getProperty("type")
    local cmd = Drequire("game.command.PushSettingCommand").create(type, status, self.m_setting:getProperty("sound"))
    cmd:send()
    
    if type == 1 then
        QueueController:call("getInstance"):call("ResetNoticeParam", status, self.m_setting:getProperty("sound"))
    end
end

function PushSubCell:resetSwitch()
    if self.m_setting:getProperty("status") == 0 then
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtnBg, true)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn1, true)
        self.ui.m_touchBtn:setPositionX(-29)
        self.ui.m_touchBtn1:setPositionX(-29)
    else
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtnBg, false)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_touchBtn1, false)
        self.ui.m_touchBtn:setPositionX(29)
        self.ui.m_touchBtn1:setPositionX(29)
    end
end

function PushSubCell:refreshView()
    self:resetSwitch()

    local key = "pushsetting_" .. tostring(self.m_setting:getProperty("type"))
    local des = getLang(CCCommonUtilsForLua:getPropByIdGroup("pushsetting", key, "des"))
    self.ui.m_desText:setString(des)
end

return PushSubCell