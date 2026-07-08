local HolyLandYesNoDlg = class("HolyLandYesNoDlg", PopupBaseView)

function HolyLandYesNoDlg:ctor(title, content, yesText, noText, timeoutText, yesCB, noCB, showTime)
    Drequire("game.holyland.ui.HolyLandYesNoDlg_ui"):create(self, 1)

    self.ui.m_pTitleLabel:setString(title)
    self.ui.m_pContentLabel:setString(content)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pYesBtn, yesText)

    self.yesCB = yesCB
    self.noCB = noCB
    self.yesText = yesText
    self.noText = noText
    self.timeoutText = timeoutText

    self.showTime = showTime
    if showTime > 0 then
        local delay = cc.DelayTime:create(showTime)
        local cb = cc.CallFunc:create(function()
            self.showTime = 0
        end)
        self:runAction(cc.Sequence:create(delay, cb))
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pNoBtn, noText)
end

function HolyLandYesNoDlg:onConfirm()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end

    if self.showTime <= 0 then
        if self.timeoutText then
            CCCommonUtilsForLua:call("flyHint", "", "", self.timeoutText)
        end
        self:onCancel()
        return
    end
    if self.yesCB then
        self.yesCB()
    end
    self:closeSelf()
end

function HolyLandYesNoDlg:onCancel()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    if self.noCB then
        self.noCB()
    end
    self:closeSelf()
end

return HolyLandYesNoDlg