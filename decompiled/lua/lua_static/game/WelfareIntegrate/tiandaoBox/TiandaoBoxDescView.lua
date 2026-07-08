--[[
    TiandaoBoxDescView
    勤劳宝箱活动介绍
]]

local TiandaoBoxDescView = class("TiandaoBoxDescView", PopupBaseView)

function TiandaoBoxDescView:create(box_id)
    local view = TiandaoBoxDescView.new()
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxDescView_ui"):create(view)
    if view:initView(box_id) then
        return view
    end

    return nil
end

function TiandaoBoxDescView:initView(box_id)
    self.ui.m_titleLabel:setString(getLang("165832")) -- 165832=详情
    -- 10200064=活动规则：\n1.活动持续3天，完成每天对应的任务即可领取宝箱\n2.系统时间0时~1时，为结算时间\n3.宝箱必须领主亲自领取才会计入，次日结算后邮件发放宝箱奖励
    self.ui.m_descLabel:setString(getLang("10200064"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("101189")) -- 101189=我知道了
    return true
end

function TiandaoBoxDescView:onEnter()

end

function TiandaoBoxDescView:onExit()

end

function TiandaoBoxDescView:onOKButtonClick()
    PopupViewController:call("removePopupView", self)
end

function TiandaoBoxDescView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return TiandaoBoxDescView