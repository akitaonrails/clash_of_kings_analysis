--[[
    PrivacyPolicyViewForTW
    隐私政策界面-台湾
]]

--[[
    同意协议保存
        agreement
        服务器返回:
            agreement(boolean) true同意过，false没有同意过
]]
local PrivacyPolicyCmd = class("PrivacyPolicyCmd", LuaCommandBase)
function PrivacyPolicyCmd.create()
    local ret = PrivacyPolicyCmd.new()
    ret:initWithName("agreement")
    return ret
end

function PrivacyPolicyCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict,true)
    if (type(flag) == "boolean") then
        return flag
    end

    PlayerInfoController:setAgreePolicyTW(true)
    CCSafeNotificationCenter:postNotification("PrivacyPolicyViewForTW:onCloseView")
    return true
end

local PrivacyPolicyViewForTW = class("PrivacyPolicyViewForTW", PopupBaseView)

function PrivacyPolicyViewForTW:create()
    local view = PrivacyPolicyViewForTW.new()
    Drequire("game.CommonPopup.PrivacyPolicyViewForTW_ui"):create(view)
    if view:initView() then
        return view
    end
end

function PrivacyPolicyViewForTW:initView()
    self.m_uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local privacyState = PlayerInfoController:getAgreePolicyTW()
    if privacyState then
        -- 已同意协议
        return false
    end
    
    -- local size1 = self.ui.m_privacyLabel:getContentSize()
    -- self.ui.m_underline1:setPreferredSize(cc.size(size1.width, 3))
    -- local size2 = self.ui.m_userLabel:getContentSize()
    -- self.ui.m_underline2:setPreferredSize(cc.size(size2.width, 3))

    return true
end

function PrivacyPolicyViewForTW:onClickPrivacy()
    self.ui.m_privacySpr:setVisible(not self.ui.m_privacySpr:isVisible())
    self.ui.m_btnOK:setEnabled(self.ui.m_privacySpr:isVisible() and self.ui.m_userSpr:isVisible())
end

function PrivacyPolicyViewForTW:onClickPrivacyDetail()
    FaqHelper:call("showSingleFAQ", "45321")
end

function PrivacyPolicyViewForTW:onClickUser()
    self.ui.m_userSpr:setVisible(not self.ui.m_userSpr:isVisible())
    self.ui.m_btnOK:setEnabled(self.ui.m_privacySpr:isVisible() and self.ui.m_userSpr:isVisible())
end

function PrivacyPolicyViewForTW:onClickUserDetail()
    FaqHelper:call("showSingleFAQ", "45322")
end

function PrivacyPolicyViewForTW:onClickBtnOK()
    if self.ui.m_userSpr:isVisible() and self.ui.m_privacySpr:isVisible() then
        local cmd = PrivacyPolicyCmd.create()
        cmd:send()
    end
end

function PrivacyPolicyViewForTW:onCloseView()
    PopupViewController:call("removePopupView", self)
end

function PrivacyPolicyViewForTW:onEnter()
    registerScriptObserver(self, self.onCloseView, "PrivacyPolicyViewForTW:onCloseView")
end

function PrivacyPolicyViewForTW:onExit()
    unregisterScriptObserver(self, "PrivacyPolicyViewForTW:onCloseView")
end

return PrivacyPolicyViewForTW
