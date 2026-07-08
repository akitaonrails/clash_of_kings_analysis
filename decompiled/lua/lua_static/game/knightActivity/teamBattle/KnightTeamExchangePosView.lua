local KnightTeamExchangePosView = class("KnightTeamExchangePosView",PopupBaseView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightTeamExchangePosView:ctor(controller,data)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightTeamExchangePosView.ccbi",0,nil,true,
    {"onClickClose","onClickOK","onClickNO"})
    self.controller = controller
    self.m_data = data
    self:initView()
end

function KnightTeamExchangePosView:initView( )
    self.ui.m_titleLabel:setString(getLang("682055"))
    self.ui.m_tipsLabel:setString(getLang("682056",self.m_data.fromIndex,self.m_data.toIndex))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_OKbtn, getLang("682059"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_noBtn, getLang("682060"))
end

function KnightTeamExchangePosView:onEnter( )
    self:registerBattleUpdate()
    self.timeCount = 5 --5s倒计时
    registerScriptObserver(self,self.onClickClose,KnightActConstData.NOTIFI.battlePlayerUpdate)
end

function KnightTeamExchangePosView:onExit( )
    self:unregisterBattleUpdate()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.battlePlayerUpdate)
end

function KnightTeamExchangePosView:onClickClose( )
    self:call("closeSelf")
end

function KnightTeamExchangePosView:onClickOK( )
    self.controller:doExchangePos(self.m_data.fromUid,self.m_data.toUid,self.m_data.fromIndex,self.m_data.toIndex)
    self:call("closeSelf")
end

function KnightTeamExchangePosView:onClickNO( )
    self:call("closeSelf")
end

function KnightTeamExchangePosView:registerBattleUpdate( )
    if self.m_entryId then
        self:unregisterBattleUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

--销毁定时器
function KnightTeamExchangePosView:unregisterBattleUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function KnightTeamExchangePosView:update(dt)
    self.ui.m_timeLabel:setString(getLang("150889",CC_SECTOA(self.timeCount)))
    self.timeCount = self.timeCount - 1
    if self.timeCount < 0 then
        self:onClickNO()
    end
end

return KnightTeamExchangePosView