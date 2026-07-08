local SBFMAssistView = class("SBFMAssistView", PopupBaseView)
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

function SBFMAssistView:create(uuid, campId)
    local view = SBFMAssistView.new(uuid, campId)
    Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMAssistView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SBFMAssistView:ctor(uuid, campId)
    self.uuid = uuid
    self.campId = campId
    self.reinforce = 0
end

function SBFMAssistView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    self.ui.m_cancelBtn:setEnabled(true)
    self.ui.m_sendBtn:setEnabled(false)
    registerTouchHandler(self)
    
    self.myCampId = tonumber(skyController.getInstance().myCampId) 

    self.ctrl = SBFMController.getInstance()
    self.ctrl:reinforce(self.uuid)
    return true
end

function SBFMAssistView:refreshView(param)
    local data = dictToLuaTable(param)

    if data.cur and data.max then
        local cur = CC_CMDITOA(atoi(data.cur))
        local max = CC_CMDITOA(atoi(data.max))
        self.ui.m_numTxt:setString(cur .. "/" .. max)

        local playerInfo = GlobalData:call("getPlayerInfo")

        if tostring(self.campId)  ==  tostring(self.myCampId) and atoi(data.cur) < atoi(data.max) then
            self.reinforce = atoi(data.max) - atoi(data.cur)
            self.ui.m_sendBtn:setEnabled(true)
        end
    end
end

function SBFMAssistView:onEnter()
    registerScriptObserver(self, self.refreshView,"SBFM_COMMERCIAL_ASSISTVIEW")
end
 

function SBFMAssistView:onExit()
    unregisterScriptObserver(self, "SBFM_COMMERCIAL_ASSISTVIEW")
end

function SBFMAssistView:onCancelClick()
    self:call("closeSelf")
end

function SBFMAssistView:onSendClick()
    self:call("closeSelf")

    local view = Drequire("game.CommonPopup.BattleView"):createViewForSkyMineEscort(-171, self.uuid, "SBFM_COMMERCIAL_ASSIST", self.reinforce)
    PopupViewController:addPopupInView(view)

    self.ctrl:getMarchTime(self.uuid)
end

function SBFMAssistView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function SBFMAssistView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

return SBFMAssistView