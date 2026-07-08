local SBFEAssistView = class("SBFEAssistView", PopupBaseView)

function SBFEAssistView:create(uuid, ownerId)
    local view = SBFEAssistView.new(uuid, ownerId)
    Drequire("game.SkyBattlefield.SBFEscort.ui.SBFEAssistView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SBFEAssistView:ctor(uuid, ownerId)
    self.uuid = uuid
    self.ownerId = ownerId
    self.reinforce = 0
end

function SBFEAssistView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    self.ui.m_cancelBtn:setEnabled(true)
    self.ui.m_sendBtn:setEnabled(false)
    registerTouchHandler(self)

    self.ctrl = SBFEController.getInstance()
    self.ctrl:reinforce(self.uuid)
    return true
end

function SBFEAssistView:refreshView(param)
    local data = dictToLuaTable(param)

    if data.cur and data.max then
        local cur = CC_CMDITOA(atoi(data.cur))
        local max = CC_CMDITOA(atoi(data.max))
        self.ui.m_numTxt:setString(cur .. "/" .. max)

        local playerInfo = GlobalData:call("getPlayerInfo")
        local mineUid = playerInfo:getProperty("uid")
        if self.ownerId == mineUid and atoi(data.cur) < atoi(data.max) then
            self.reinforce = atoi(data.max) - atoi(data.cur)
            self.ui.m_sendBtn:setEnabled(true)
        end
    end
end

function SBFEAssistView:onEnter()
    registerScriptObserver(self, self.refreshView,"COMMERCIAL_ASSISTVIEW")
end

function SBFEAssistView:onExit()
    unregisterScriptObserver(self, "COMMERCIAL_ASSISTVIEW")
end

function SBFEAssistView:onCancelClick()
    self:call("closeSelf")
end

function SBFEAssistView:onSendClick()
    self:call("closeSelf")
    local view = Drequire("game.CommonPopup.BattleView"):createViewForSkyCommercial(-169, self.uuid, "SBFE_COMMERCIAL_ASSIST", self.reinforce)
    PopupViewController:addPopupInView(view)

    self.ctrl:getMarchTime(self.uuid)
end

function SBFEAssistView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function SBFEAssistView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

return SBFEAssistView