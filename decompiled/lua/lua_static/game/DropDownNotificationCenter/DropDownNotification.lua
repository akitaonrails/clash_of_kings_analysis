DropDownNotification = class("DropDownNotification", cc.Node)

-- icon:推送的图标
-- title:推送的标题
-- text:推送的内容
-- type:推送的类型 
    -- 0:只显示一个固定的文字
    -- 1:显示带有倒计时的文字
-- ts:时间戳
-- goType:点击后跳转到哪里
function DropDownNotification:ctor(icon, text, type, ts, goType, showTime)
    CCLoadSprite:call("loadDynamicResourceByName", "DropDownNotification")
    Drequire("game.DropDownNotificationCenter.DropDownNotification_ui"):create(self)
    self.ui.m_pIcon:setSpriteFrame(icon)

    local delay = cc.DelayTime:create(showTime or 3)
    local cb = cc.CallFunc:create(function()
        self:flyAway()
    end)
    self.action = cc.Sequence:create(delay, cb)
    self:runAction(self.action)

    local count = PopupViewController:call("getCurrViewCount")
    local goback_count = PopupViewController:call("getGoBackViewCount")

    self.ui.m_pGotoNode:setVisible(count == 0 and goback_count == 0)

    if type == 0 then
        self.ui.m_pDesc:setString(getLang(text))
    elseif type == 1 then
        self:startCountDown(text, ts)
    end

    self.goType = goType
end

function DropDownNotification:onEnter()
    gNotifierCenter:listen("remove_dropdown_notification", self.closeNotification, self)
end

function DropDownNotification:onExit()
    gNotifierCenter:ignore("remove_dropdown_notification", self.closeNotification, self)
end

function DropDownNotification:createRichText(text)
    local label = IFHyperlinkText:call("create", text,cc.size(470, 0), false, false)
    label:setAnchorPoint(0, 1)
    return label
end

function DropDownNotification:updateCountDownInfo(text, deltaTime)
    deltaTime = math.floor(deltaTime)
    self.ui.m_pDesc:removeAllChildren()
    self.ui.m_pDesc:addChild(self:createRichText(getLang(text, deltaTime)))
end

function DropDownNotification:startCountDown(text, ts)
    local now = GlobalData:call("getTimeStamp")
    local deltaTime = ts - now
    if deltaTime <= 0 then
        print("DropDownNotification:startCountDown error, deltaTime < 0", deltaTime, ts, now)
        self:flyAway()
    else
        self:updateCountDownInfo(text, deltaTime)
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
            local deltaTime = ts - GlobalData:call("getTimeStamp")
            if deltaTime <= 0 then
                self:updateCountDownInfo(text, 0)
                self:flyAway()
            else
                self:updateCountDownInfo(text, deltaTime)
            end
        end, 1, false)
    end
end

function DropDownNotification:onCloseClicked()
    self:closeNotification()
end

function DropDownNotification:closeNotification()
    self:stopAction(self.action)
    self:flyAway()
end

function DropDownNotification:onGotoClicked()
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "staff_get_method", self.goType, "para1")
    self:stopAction(self.action)
    self:flyAway()
    if not string.isNilOrEmpty(para1) then
        local vec = string.split(para1, ",")
        CCCommonUtilsForLua.jumpToTarget(tonumber(vec[1]), tostring(vec[2]))
    end
end

function DropDownNotification:flyAway()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    self.m_entryId = nil
    self:removeFromParent()
    gNotifierCenter:trigger("DropDownNotification_flyAway")
end

return DropDownNotification