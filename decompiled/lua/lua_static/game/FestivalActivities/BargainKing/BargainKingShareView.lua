--[[
    BargainKingShareView
    砍价王-分享
]]

local BargainKingShareView = class("BargainKingShareView", PopupBaseView)

function BargainKingShareView:create(stallUid)
    local view = BargainKingShareView.new()
    Drequire("game.FestivalActivities.BargainKing.BargainKingShareView_ui"):create(view)
    if view:initView(stallUid) then
        return view
    end

    return nil
end

function BargainKingShareView:initView(stallUid)
    registerTouchHandler(self)
    
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
    self.m_info = self.m_control:getBargainKingInfo()
    
    -- 是否放置
    if not self.m_info or not self.m_info.pointId or self.m_info.pointId == 0 then
        return false
    end

    self.m_nextPushKingdomTime = atoi(self.m_info.nextPushKingdomTime)/1000
    self.m_nextPushAllianceTime = atoi(self.m_info.nextPushAllianceTime)/1000
    return true
end

function BargainKingShareView:resetScheduler()
    self:removeScheduler()
    self:onEnterFrame()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1, false)
end

function BargainKingShareView:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function BargainKingShareView:onEnterFrame()
    local now = getTimeStamp()

    -- 王国分享冷却
    local countryCd = self.m_nextPushKingdomTime - now
    if countryCd > 0 then
        self.ui.m_countryBtn:setEnabled(false)
        self.ui.m_countryLabel:setString(format_time(countryCd))
    else
        self.ui.m_countryBtn:setEnabled(true)
        self.ui.m_countryLabel:setString("")
    end

    -- 联盟分享冷却
    local allianceCd = self.m_nextPushAllianceTime - now
    if allianceCd > 0 then
        self.ui.m_allianceBtn:setEnabled(false)
        self.ui.m_allianceLabel:setString(format_time(allianceCd))
    else
        self.ui.m_allianceBtn:setEnabled(true)
        self.ui.m_allianceLabel:setString("")
    end

    -- 两种分享都可以使用
    if countryCd <= 0 and allianceCd <= 0 then
        self:removeScheduler()
    end
end

function BargainKingShareView:onEnter()
    self:resetScheduler()
end

function BargainKingShareView:onExit()
    self:removeScheduler()
end

function BargainKingShareView:onTouchBegan( x,y )
    if not touchInside(self.ui.m_nodeUI, x, y) then
        return true
    end
    return false
end

function BargainKingShareView:onTouchEnded( x,y )
    if not touchInside(self.ui.m_nodeUI, x, y) then
        PopupViewController:call("removePopupView", self)
    end
end

function BargainKingShareView:onClickShareCountry()
    -- 王国求助
    self.ui.m_countryBtn:setEnabled(false)
    self.m_control:sendShareCmd(ChatChannelType.COUNTRY, self.m_info.pointId)
    self:onCloseButtonClick()
end

function BargainKingShareView:onClickShareAlliance()
    -- 联盟求助
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
        PopupViewController:call("removeAllPopupView")
        LuaController:call("openJoinAllianceView")
        return
    end

    self.ui.m_allianceBtn:setEnabled(false)
    self.m_control:sendShareCmd(ChatChannelType.ALLIANCE, self.m_info.pointId)
    self:onCloseButtonClick()
end

function BargainKingShareView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return BargainKingShareView
